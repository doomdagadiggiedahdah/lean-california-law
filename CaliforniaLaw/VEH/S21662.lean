/-!
# Vehicle Code § 21662

Status: **passed**

## The law

Stats. 1984, Ch. 462, Sec. 2. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** The driver of a motor vehicle traveling through defiles or canyons or upon mountain highways shall hold the motor vehicle under control at all times and shall do the following when applicable:

**P02** (a) If the roadway has no marked centerline, the driver shall drive as near the right-hand edge of the roadway as is reasonably possible.

**P03** (b) If the roadway has insufficient width to permit a motor vehicle to be driven entirely to the right of the center of the roadway, the driver shall give audible warning with the horn of the motor vehicle upon approaching any curve where the view is obstructed within a distance of 200 feet along the highway.
-/

/-!
## Choices made where the text is open

- P03 "view is obstructed within a distance of 200 feet": read as the view is blocked at less than 200 feet from the driver along the highway; the header gives one fact, used as given.
- P03 "upon approaching any curve": how close counts as approaching is not stated and is not modelled.
- P02 "as near ... as is reasonably possible" is a standard left to a court; only the duty is modelled, not whether it was met.
- P01 duty to hold the vehicle under control is not modelled (header says it always applies).
- P02 and P03 are read as independent "when applicable" duties; a road with a marked centerline can still be too narrow, and the horn rule is applied whether or not there is a centerline.
-/

/-!
## Points a checker marked as unclear or missing

- P01's duty to hold the vehicle under control at all times is not modeled (documented as out of scope).
-/

namespace CaliforniaLaw.VEH.S21662

/-- One driver on a mountain road (Veh. Code 21662). -/
structure Case where
  /-- True if the driver of a motor vehicle is traveling through defiles or canyons or upon mountain highways (P01). -/
  inDefileCanyonOrMountainHighway : Bool := true
  /-- True if the roadway has a marked centerline (P02). -/
  hasMarkedCenterline : Bool := true
  /-- True if the roadway has insufficient width to permit a motor vehicle to be driven entirely to the right of the center of the roadway (P03). -/
  insufficientWidthToStayRightOfCenter : Bool := false
  /-- True if the driver is approaching a curve (P03). -/
  approachingCurve : Bool := false
  /-- True if the view is obstructed within a distance of 200 feet along the highway at that curve (P03). -/
  viewObstructedWithin200Feet : Bool := false
  deriving DecidableEq, Repr

/-- True if the driver must drive as near the right-hand edge of the roadway as is reasonably possible (P02). Does NOT cover keeping the vehicle under control (P01), which always applies in these places. -/
/- P01 "The driver of a motor vehicle traveling through defiles or canyons or upon mountain highways shall ... do the following when applicable:"
   P02 "If the roadway has no marked centerline, the driver shall drive as near the right-hand edge of the roadway as is reasonably possible." -/
def mustDriveNearRightEdge (c : Case) : Bool :=
  c.inDefileCanyonOrMountainHighway && !c.hasMarkedCenterline

/-- True if the driver must give audible warning with the horn (P03). -/
/- P03 "If the roadway has insufficient width to permit a motor vehicle to be driven entirely to the right of the center of the roadway, the driver shall give audible warning with the horn of the motor vehicle upon approaching any curve where the view is obstructed within a distance of 200 feet along the highway." -/
def mustSoundHorn (c : Case) : Bool :=
  c.inDefileCanyonOrMountainHighway &&
  c.insufficientWidthToStayRightOfCenter &&
  c.approachingCurve &&
  c.viewObstructedWithin200Feet

#guard !mustDriveNearRightEdge { }
#guard mustDriveNearRightEdge { hasMarkedCenterline := false }
#guard !mustDriveNearRightEdge { hasMarkedCenterline := false, inDefileCanyonOrMountainHighway := false }
#guard !mustSoundHorn { }
#guard mustSoundHorn { insufficientWidthToStayRightOfCenter := true, approachingCurve := true, viewObstructedWithin200Feet := true }
#guard !mustSoundHorn { insufficientWidthToStayRightOfCenter := true, approachingCurve := true }
#guard !mustSoundHorn { insufficientWidthToStayRightOfCenter := true, viewObstructedWithin200Feet := true }
#guard !mustSoundHorn { approachingCurve := true, viewObstructedWithin200Feet := true }
#guard !mustSoundHorn { insufficientWidthToStayRightOfCenter := true, approachingCurve := true, viewObstructedWithin200Feet := true, inDefileCanyonOrMountainHighway := false }
#guard mustSoundHorn { insufficientWidthToStayRightOfCenter := true, approachingCurve := true, viewObstructedWithin200Feet := true, hasMarkedCenterline := false }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no centerline, mountain (P01 P02): no marked centerline
#guard (mustDriveNearRightEdge { hasMarkedCenterline := false } == true)

-- marked centerline (P02): rule applies only without centerline
#guard (mustDriveNearRightEdge { hasMarkedCenterline := true } == false)

-- no centerline, not mountain (P01 P02): section only covers defiles, canyons, mountain highways
#guard (mustDriveNearRightEdge { inDefileCanyonOrMountainHighway := false, hasMarkedCenterline := false } == false)

-- centerline but narrow road (P02): right-edge rule depends only on centerline
#guard (mustDriveNearRightEdge { hasMarkedCenterline := true, insufficientWidthToStayRightOfCenter := true } == false)

-- horn: all conditions (P03): narrow, curve, obstructed view
#guard (mustSoundHorn { insufficientWidthToStayRightOfCenter := true, approachingCurve := true, viewObstructedWithin200Feet := true } == true)

-- horn: road wide enough (P03): width sufficient
#guard (mustSoundHorn { insufficientWidthToStayRightOfCenter := false, approachingCurve := true, viewObstructedWithin200Feet := true } == false)

-- horn: no curve (P03): not approaching a curve
#guard (mustSoundHorn { insufficientWidthToStayRightOfCenter := true, approachingCurve := false, viewObstructedWithin200Feet := true } == false)

-- horn: view not obstructed (P03): view not obstructed within 200 feet
#guard (mustSoundHorn { insufficientWidthToStayRightOfCenter := true, approachingCurve := true, viewObstructedWithin200Feet := false } == false)

-- horn: not mountain (P01 P03): outside the places covered
#guard (mustSoundHorn { inDefileCanyonOrMountainHighway := false, insufficientWidthToStayRightOfCenter := true, approachingCurve := true, viewObstructedWithin200Feet := true } == false)

-- horn with centerline (P03): horn rule does not depend on centerline
#guard (mustSoundHorn { hasMarkedCenterline := true, insufficientWidthToStayRightOfCenter := true, approachingCurve := true, viewObstructedWithin200Feet := true } == true)

-- both duties at once: right edge (P02 P03): no centerline
#guard (mustDriveNearRightEdge { hasMarkedCenterline := false, insufficientWidthToStayRightOfCenter := true, approachingCurve := true, viewObstructedWithin200Feet := true } == true)

-- both duties at once: horn (P02 P03): narrow, curve, obstructed
#guard (mustSoundHorn { hasMarkedCenterline := false, insufficientWidthToStayRightOfCenter := true, approachingCurve := true, viewObstructedWithin200Feet := true } == true)

-- default: no horn (P03): road wide enough, no curve
#guard (mustSoundHorn {} == false)

end CaliforniaLaw.VEH.S21662
