/-!
# Vehicle Code § 21115.1

Status: **passed**

## The law

Stats. 1999, Ch. 140, Sec. 5 (SB 186, 1999-00 session). In force from 2000-01-01.

**P01** (a) Notwithstanding Section 21115, a local authority may, by ordinance or resolution, establish crossing zones, for use by golf carts at any time other than during darkness, on any street, other than a state highway, that has a posted speed limit of 45 miles per hour or less and that is immediately adjacent to a golf course.

**P02** The crossing zones shall be at an angle of approximately 90 degrees to the direction of the roadway.

**P03** The ordinance or resolution shall not become effective until submitted to the law enforcement agency having primary jurisdiction over the street, the law enforcement agency finds and determines that the conditions pertaining to that street, with the addition of proper signs, markers, or lighting, or any combination of those, will permit the establishment of a golf cart crossing with reasonable safety, and the signs, markers, or lighting specified by the law enforcement agency are in place.

**P04** (b) Subdivision (a) does not constitute precedent for the operation of golf carts on any street or highway other than in a crossing zone established pursuant to subdivision (a).

**P05** (c) For purposes of this section, a “golf cart” includes a low-speed vehicle.
-/

/-!
## Choices made where the text is open

- How close to 90 degrees is "approximately 90 degrees"? Left to whoever sets approximatelyRightAngle; a court may decide.
- Does "shall be at an angle of approximately 90 degrees" make the angle a condition for validity, or only a design instruction? The rule treats it as a condition.
- What counts as "immediately adjacent" to a golf course? Left to adjacentToGolfCourse.
- The list of facts has no fact for who the local authority is, or whether the vehicle is a golf cart or low-speed vehicle (P05); not modelled.
-/

namespace CaliforniaLaw.VEH.S21115_1

/-- Facts about a proposed golf cart crossing zone (VEH 21115.1). -/
structure Case where
  /-- The street is a state highway (P01). -/
  isStateHighway : Bool := false
  /-- Posted speed limit of the street in miles per hour (P01). -/
  postedSpeedMph : Nat := 0
  /-- The street is immediately adjacent to a golf course (P01). -/
  adjacentToGolfCourse : Bool := false
  /-- The zone is established by a local authority by ordinance or resolution (P01). -/
  establishedByLocalOrdinanceOrResolution : Bool := false
  /-- The zone is for use only at times other than during darkness (P01). -/
  limitedToNonDarkness : Bool := false
  /-- The zone crosses the roadway at approximately 90 degrees to its direction (P02). -/
  approximatelyRightAngle : Bool := false
  /-- The ordinance or resolution was submitted to the law enforcement agency with primary jurisdiction over the street (P03). -/
  submittedToLawEnforcement : Bool := false
  /-- That agency found that, with proper signs, markers or lighting, the crossing is reasonably safe (P03). -/
  agencyFoundReasonablySafe : Bool := false
  /-- The signs, markers or lighting specified by the agency are in place (P03). -/
  specifiedSafetyDevicesInPlace : Bool := false
  deriving DecidableEq, Repr

/-- Whether a valid, effective golf cart crossing zone exists under subdivision (a) and P02-P03 (all requirements met).
Does NOT cover golf cart operation elsewhere on streets (P04). -/
-- "a local authority may, by ordinance or resolution, establish crossing zones, for use by golf
-- carts at any time other than during darkness, on any street, other than a state highway, that
-- has a posted speed limit of 45 miles per hour or less and that is immediately adjacent to a
-- golf course. The crossing zones shall be at an angle of approximately 90 degrees ... The
-- ordinance or resolution shall not become effective until submitted to the law enforcement
-- agency ..., the law enforcement agency finds and determines that [conditions] will permit the
-- establishment of a golf cart crossing with reasonable safety, and the signs, markers, or
-- lighting specified by the law enforcement agency are in place."
def crossingZoneEffective (c : Case) : Bool :=
  c.establishedByLocalOrdinanceOrResolution
    && c.limitedToNonDarkness
    && !c.isStateHighway
    && decide (c.postedSpeedMph ≤ 45)
    && c.adjacentToGolfCourse
    && c.approximatelyRightAngle
    && c.submittedToLawEnforcement
    && c.agencyFoundReasonablySafe
    && c.specifiedSafetyDevicesInPlace

def goodZone : Case :=
  { isStateHighway := false, postedSpeedMph := 45, adjacentToGolfCourse := true,
    establishedByLocalOrdinanceOrResolution := true, limitedToNonDarkness := true,
    approximatelyRightAngle := true, submittedToLawEnforcement := true,
    agencyFoundReasonablySafe := true, specifiedSafetyDevicesInPlace := true }

#guard crossingZoneEffective goodZone == true
#guard crossingZoneEffective { goodZone with postedSpeedMph := 46 } == false
#guard crossingZoneEffective { goodZone with postedSpeedMph := 44 } == true
#guard crossingZoneEffective { goodZone with postedSpeedMph := 0 } == true
#guard crossingZoneEffective { goodZone with isStateHighway := true } == false
#guard crossingZoneEffective { goodZone with adjacentToGolfCourse := false } == false
#guard crossingZoneEffective { goodZone with establishedByLocalOrdinanceOrResolution := false } == false
#guard crossingZoneEffective { goodZone with limitedToNonDarkness := false } == false
#guard crossingZoneEffective { goodZone with approximatelyRightAngle := false } == false
#guard crossingZoneEffective { goodZone with submittedToLawEnforcement := false } == false
#guard crossingZoneEffective { goodZone with agencyFoundReasonablySafe := false } == false
#guard crossingZoneEffective { goodZone with specifiedSafetyDevicesInPlace := false } == false
#guard crossingZoneEffective {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met, 45 mph (P01 P02 P03): 45 mph or less, every requirement met
#guard (crossingZoneEffective {isStateHighway := false, postedSpeedMph := 45, adjacentToGolfCourse := true, establishedByLocalOrdinanceOrResolution := true, limitedToNonDarkness := true, approximatelyRightAngle := true, submittedToLawEnforcement := true, agencyFoundReasonablySafe := true, specifiedSafetyDevicesInPlace := true} == true)

-- all met, 44 mph (P01 P02 P03): under 45 mph
#guard (crossingZoneEffective {isStateHighway := false, postedSpeedMph := 44, adjacentToGolfCourse := true, establishedByLocalOrdinanceOrResolution := true, limitedToNonDarkness := true, approximatelyRightAngle := true, submittedToLawEnforcement := true, agencyFoundReasonablySafe := true, specifiedSafetyDevicesInPlace := true} == true)

-- 46 mph (P01): posted limit over 45
#guard (crossingZoneEffective {isStateHighway := false, postedSpeedMph := 46, adjacentToGolfCourse := true, establishedByLocalOrdinanceOrResolution := true, limitedToNonDarkness := true, approximatelyRightAngle := true, submittedToLawEnforcement := true, agencyFoundReasonablySafe := true, specifiedSafetyDevicesInPlace := true} == false)

-- state highway (P01): state highways excluded
#guard (crossingZoneEffective {isStateHighway := true, postedSpeedMph := 45, adjacentToGolfCourse := true, establishedByLocalOrdinanceOrResolution := true, limitedToNonDarkness := true, approximatelyRightAngle := true, submittedToLawEnforcement := true, agencyFoundReasonablySafe := true, specifiedSafetyDevicesInPlace := true} == false)

-- state highway and 46 mph (P01): two failures
#guard (crossingZoneEffective {isStateHighway := true, postedSpeedMph := 46, adjacentToGolfCourse := true, establishedByLocalOrdinanceOrResolution := true, limitedToNonDarkness := true, approximatelyRightAngle := true, submittedToLawEnforcement := true, agencyFoundReasonablySafe := true, specifiedSafetyDevicesInPlace := true} == false)

-- not adjacent to golf course (P01): must be immediately adjacent to a golf course
#guard (crossingZoneEffective {isStateHighway := false, postedSpeedMph := 45, adjacentToGolfCourse := false, establishedByLocalOrdinanceOrResolution := true, limitedToNonDarkness := true, approximatelyRightAngle := true, submittedToLawEnforcement := true, agencyFoundReasonablySafe := true, specifiedSafetyDevicesInPlace := true} == false)

-- no ordinance or resolution (P01): established only by ordinance or resolution
#guard (crossingZoneEffective {isStateHighway := false, postedSpeedMph := 45, adjacentToGolfCourse := true, establishedByLocalOrdinanceOrResolution := false, limitedToNonDarkness := true, approximatelyRightAngle := true, submittedToLawEnforcement := true, agencyFoundReasonablySafe := true, specifiedSafetyDevicesInPlace := true} == false)

-- use during darkness (P01): zones only for use other than during darkness
#guard (crossingZoneEffective {isStateHighway := false, postedSpeedMph := 45, adjacentToGolfCourse := true, establishedByLocalOrdinanceOrResolution := true, limitedToNonDarkness := false, approximatelyRightAngle := true, submittedToLawEnforcement := true, agencyFoundReasonablySafe := true, specifiedSafetyDevicesInPlace := true} == false)

-- not about 90 degrees (P02): shall be approximately 90 degrees
#guard (crossingZoneEffective {isStateHighway := false, postedSpeedMph := 45, adjacentToGolfCourse := true, establishedByLocalOrdinanceOrResolution := true, limitedToNonDarkness := true, approximatelyRightAngle := false, submittedToLawEnforcement := true, agencyFoundReasonablySafe := true, specifiedSafetyDevicesInPlace := true} == false)

-- not submitted (P03): not effective until submitted
#guard (crossingZoneEffective {isStateHighway := false, postedSpeedMph := 45, adjacentToGolfCourse := true, establishedByLocalOrdinanceOrResolution := true, limitedToNonDarkness := true, approximatelyRightAngle := true, submittedToLawEnforcement := false, agencyFoundReasonablySafe := true, specifiedSafetyDevicesInPlace := true} == false)

-- no safety finding (P03): agency must find reasonable safety
#guard (crossingZoneEffective {isStateHighway := false, postedSpeedMph := 45, adjacentToGolfCourse := true, establishedByLocalOrdinanceOrResolution := true, limitedToNonDarkness := true, approximatelyRightAngle := true, submittedToLawEnforcement := true, agencyFoundReasonablySafe := false, specifiedSafetyDevicesInPlace := true} == false)

-- devices not in place (P03): specified signs etc. must be in place
#guard (crossingZoneEffective {isStateHighway := false, postedSpeedMph := 45, adjacentToGolfCourse := true, establishedByLocalOrdinanceOrResolution := true, limitedToNonDarkness := true, approximatelyRightAngle := true, submittedToLawEnforcement := true, agencyFoundReasonablySafe := true, specifiedSafetyDevicesInPlace := false} == false)

-- submitted only, nothing else in P03 (P03): all three P03 steps needed
#guard (crossingZoneEffective {isStateHighway := false, postedSpeedMph := 30, adjacentToGolfCourse := true, establishedByLocalOrdinanceOrResolution := true, limitedToNonDarkness := true, approximatelyRightAngle := true, submittedToLawEnforcement := true, agencyFoundReasonablySafe := false, specifiedSafetyDevicesInPlace := false} == false)

end CaliforniaLaw.VEH.S21115_1
