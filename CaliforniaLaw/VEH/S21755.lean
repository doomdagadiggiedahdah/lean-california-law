/-!
# Vehicle Code § 21755

Status: **passed**

## The law

Stats. 2010, Ch. 491, Sec. 40 (SB 1318, 2009-10 session). In force from 2011-01-01.

**P01** (a) The driver of a vehicle may overtake and pass another vehicle upon the right only under conditions permitting that movement in safety.

**P02** In no event shall that movement be made by driving off the paved or main-traveled portion of the roadway.

**P03** (b) This section does not prohibit the use of a bicycle in a bicycle lane or on a
shoulder.
-/

/-!
## Choices made where the text is open

- P02 says "that movement"; I read it as passing on the right, so driving off the paved portion is only prohibited when passing on the right. Confirm.
- P03: I let the bicycle exception override both P01 and P02 (a bicycle in a bike lane or on a shoulder is never prohibited by this section). Confirm.
- Whether a bicycle in a bicycle lane or on a shoulder that passes on the right when conditions do not permit it in safety is prohibited; P03 says only that use of the lane or shoulder is not prohibited.
-/

/-!
## Points a checker marked as unclear or missing

- P03 says 'this section does not prohibit' a bicycle in a bike lane or on a shoulder; the code lets this override both the safety condition (P01) and the off-pavement ban (P02). That is a fair reading of 'this section'.
- P02 is read as applying only to passing on the right ('that movement'), which matches the text.
-/

namespace CaliforniaLaw.VEH.S21755

/-- Facts about one movement of passing another vehicle (P01-P03). -/
structure Case where
  /-- The driver overtakes and passes another vehicle on the right (P01). -/
  passingOnRight : Bool := true
  /-- The conditions permit the movement to be made in safety (P01). -/
  conditionsPermitSafety : Bool := true
  /-- The movement is made by driving off the paved or main-traveled portion of the roadway (P02). -/
  drivesOffPavedOrMainTraveledPortion : Bool := false
  /-- The vehicle is a bicycle in a bicycle lane or on a shoulder (P03). -/
  bicycleInLaneOrOnShoulder : Bool := false
  deriving DecidableEq, Repr

/-- Whether this section prohibits the movement: true if passing on the right without safe conditions, or by driving off the paved or main-traveled portion; false for a bicycle in a bicycle lane or on a shoulder (P01-P03). Does NOT cover other Vehicle Code sections. -/
-- P01: "The driver of a vehicle may overtake and pass another vehicle upon the right only under conditions permitting that movement in safety."
-- P02: "In no event shall that movement be made by driving off the paved or main-traveled portion of the roadway."
--   "that movement" = passing on the right, so P02 is read as applying only when passing on the right.
-- P03: "This section does not prohibit the use of a bicycle in a bicycle lane or on a shoulder."
--   Plainest reading: the bicycle exception overrides both P01 and P02.
def prohibited (c : Case) : Bool :=
  if c.bicycleInLaneOrOnShoulder then false
  else c.passingOnRight && (!c.conditionsPermitSafety || c.drivesOffPavedOrMainTraveledPortion)

#guard prohibited {} == false
#guard prohibited { conditionsPermitSafety := false } == true
#guard prohibited { drivesOffPavedOrMainTraveledPortion := true } == true
#guard prohibited { conditionsPermitSafety := false, drivesOffPavedOrMainTraveledPortion := true } == true
#guard prohibited { passingOnRight := false, conditionsPermitSafety := false } == false
#guard prohibited { passingOnRight := false, drivesOffPavedOrMainTraveledPortion := true } == false
#guard prohibited { bicycleInLaneOrOnShoulder := true, conditionsPermitSafety := false } == false
#guard prohibited { bicycleInLaneOrOnShoulder := true, drivesOffPavedOrMainTraveledPortion := true } == false
#guard prohibited { bicycleInLaneOrOnShoulder := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- safe pass on right on pavement (P01 P02): permitted under safe conditions
#guard (prohibited {passingOnRight := true, conditionsPermitSafety := true, drivesOffPavedOrMainTraveledPortion := false} == false)

-- unsafe pass on right (P01): only under conditions permitting safety
#guard (prohibited {passingOnRight := true, conditionsPermitSafety := false, drivesOffPavedOrMainTraveledPortion := false} == true)

-- safe pass on right off pavement (P02): in no event off the paved portion
#guard (prohibited {passingOnRight := true, conditionsPermitSafety := true, drivesOffPavedOrMainTraveledPortion := true} == true)

-- unsafe pass off pavement (P01 P02): both violated
#guard (prohibited {passingOnRight := true, conditionsPermitSafety := false, drivesOffPavedOrMainTraveledPortion := true} == true)

-- bicycle on shoulder passing on right (P02 P03): bicycle on shoulder not prohibited
#guard (prohibited {passingOnRight := true, conditionsPermitSafety := true, drivesOffPavedOrMainTraveledPortion := true, bicycleInLaneOrOnShoulder := true} == false)

-- bicycle in lane, safe, on pavement (P01 P03): not prohibited
#guard (prohibited {passingOnRight := true, conditionsPermitSafety := true, bicycleInLaneOrOnShoulder := true} == false)

-- not passing on right, unsafe (P01): section governs passing on the right only
#guard (prohibited {passingOnRight := false, conditionsPermitSafety := false} == false)

-- not passing on right, off pavement (P02): 'that movement' is passing on right
#guard (prohibited {passingOnRight := false, drivesOffPavedOrMainTraveledPortion := true} == false)

-- not passing on right, normal (P01): no movement covered
#guard (prohibited {passingOnRight := false} == false)

-- bicycle not passing (P03): not prohibited
#guard (prohibited {passingOnRight := false, bicycleInLaneOrOnShoulder := true} == false)

-- bicycle on shoulder not passing (P03): not prohibited
#guard (prohibited {passingOnRight := false, drivesOffPavedOrMainTraveledPortion := true, bicycleInLaneOrOnShoulder := true} == false)

-- default facts (P01): safe right pass on pavement
#guard (prohibited {} == false)

end CaliforniaLaw.VEH.S21755
