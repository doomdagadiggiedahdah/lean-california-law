/-!
# Vehicle Code § 22522

Status: **passed**

## The law

Stats. 1999, Ch. 1007, Sec. 22 (SB 532, 1999-00 session). In force from 2000-01-01.

**P01** No person shall park a vehicle within three feet of any sidewalk access ramp constructed at, or adjacent to, a crosswalk or at any other location on a sidewalk so as to be accessible to and usable by the physically disabled, if the area adjoining the ramp is designated by either a sign or red paint.
-/

/-!
## Choices made where the text is open

- "Within three feet": I include exactly 36 inches as within. Please confirm.
- Where the distance is measured from (ramp edge vs. vehicle part) is not stated; the header gives a single distance.
-/

/-!
## Points a checker marked as unclear or missing

- distance is whole inches; fractional distances (e.g. 36.5 inches, which is more than three feet) cannot be expressed exactly and depend on how the user rounds.
-/

namespace CaliforniaLaw.VEH.S22522

/-- Facts about a parked vehicle near a sidewalk access ramp. -/
structure Case where
  /-- P01: the vehicle is parked (not merely stopped/driving). -/
  vehicleParked : Bool := true
  /-- P01: the ramp is a sidewalk access ramp constructed at or adjacent to a crosswalk, or at another sidewalk location so as to be accessible to and usable by the physically disabled. -/
  isAccessRamp : Bool := true
  /-- Distance in inches between the vehicle and the ramp (P01: "within three feet" = 36 inches). -/
  distanceInches : Nat := 0
  /-- P01: the area adjoining the ramp is designated by a sign. -/
  designatedBySign : Bool := false
  /-- P01: the area adjoining the ramp is designated by red paint. -/
  designatedByRedPaint : Bool := false
  deriving DecidableEq, Repr

/- "No person shall park a vehicle within three feet of any sidewalk access ramp ... if the area
   adjoining the ramp is designated by either a sign or red paint."
   Reading: "within three feet" includes exactly 36 inches; "either ... or" means one designation suffices. -/
/-- Whether parking the vehicle as described violates this section (P01). Does NOT cover penalties or other parking rules. -/
def parkingProhibited (c : Case) : Bool :=
  c.vehicleParked && c.isAccessRamp && decide (c.distanceInches ≤ 36)
    && (c.designatedBySign || c.designatedByRedPaint)

#guard parkingProhibited ({ designatedBySign := true } : Case) == true
#guard parkingProhibited ({ designatedByRedPaint := true } : Case) == true
#guard parkingProhibited ({ designatedByRedPaint := true, designatedBySign := true } : Case) == true
#guard parkingProhibited ({} : Case) == false
#guard parkingProhibited ({ designatedBySign := true, distanceInches := 36 } : Case) == true
#guard parkingProhibited ({ designatedBySign := true, distanceInches := 37 } : Case) == false
#guard parkingProhibited ({ designatedBySign := true, distanceInches := 35 } : Case) == true
#guard parkingProhibited ({ designatedBySign := true, vehicleParked := false } : Case) == false
#guard parkingProhibited ({ designatedBySign := true, isAccessRamp := false } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly three feet, sign (P01): within three feet includes 36 inches
#guard (parkingProhibited {distanceInches := 36, designatedBySign := true} == true)

-- 35 inches, sign (P01): within three feet
#guard (parkingProhibited {distanceInches := 35, designatedBySign := true} == true)

-- 37 inches, sign (P01): beyond three feet
#guard (parkingProhibited {distanceInches := 37, designatedBySign := true} == false)

-- 0 inches, sign (P01): within three feet
#guard (parkingProhibited {distanceInches := 0, designatedBySign := true} == true)

-- red paint only (P01): either sign or red paint
#guard (parkingProhibited {distanceInches := 20, designatedByRedPaint := true} == true)

-- sign and paint (P01): designated
#guard (parkingProhibited {distanceInches := 20, designatedBySign := true, designatedByRedPaint := true} == true)

-- no designation (P01): requires sign or red paint
#guard (parkingProhibited {distanceInches := 20} == false)

-- not parked (P01): only parking prohibited
#guard (parkingProhibited {vehicleParked := false, distanceInches := 20, designatedBySign := true} == false)

-- not an access ramp (P01): must be sidewalk access ramp
#guard (parkingProhibited {isAccessRamp := false, distanceInches := 20, designatedBySign := true} == false)

-- red paint 37 inches (P01): beyond three feet
#guard (parkingProhibited {distanceInches := 37, designatedByRedPaint := true} == false)

-- no designation 0 inches (P01): requires designation
#guard (parkingProhibited {distanceInches := 0} == false)

-- red paint 36 inches (P01): within three feet
#guard (parkingProhibited {distanceInches := 36, designatedByRedPaint := true} == true)

-- sign 120 inches (P01): ten feet away
#guard (parkingProhibited {distanceInches := 120, designatedBySign := true} == false)

end CaliforniaLaw.VEH.S22522
