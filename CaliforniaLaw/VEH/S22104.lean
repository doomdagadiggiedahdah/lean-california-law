/-!
# Vehicle Code § 22104

Status: **passed**

## The law

Stats. 1970, Ch. 620. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** No person shall make a U-turn in front of the driveway entrance or approaches to a fire station.

**P02** No person shall use the driveway entrance or approaches to a fire station for the purpose of turning a vehicle so as to proceed in the opposite direction.
-/

/-!
## Choices made where the text is open

- Are P01 and P02 two separate violations when one movement breaks both, or one? Counted separately as the header says.
- What counts as the "approaches" to a fire station (distance)? Left to the input flags.
-/

/-!
## Points a checker marked as unclear or missing

- Both inputs carry the fire-station element inside them, so a non-fire-station driveway can only be entered by setting both to false. That gives the correct answer.
-/

namespace CaliforniaLaw.VEH.S22104

/-- One vehicle movement near a fire station (VEH 22104). -/
structure Case where
  /-- The person made a U-turn in front of the driveway entrance or approaches to a fire station (P01). -/
  uTurnInFrontOfFireStationDriveway : Bool := false
  /-- The person used the driveway entrance or approaches to a fire station to turn a vehicle so as to
  proceed in the opposite direction (P02). -/
  usedDrivewayToTurnAround : Bool := false
  deriving DecidableEq, Repr

/-- Number of the section's prohibitions the person violated (0, 1 or 2): P01 and P02 counted separately.
Does NOT cover penalties. -/
-- P01: "No person shall make a U-turn in front of the driveway entrance or approaches to a fire station."
-- P02: "No person shall use the driveway entrance or approaches to a fire station for the purpose of
-- turning a vehicle so as to proceed in the opposite direction."
def prohibitionsViolated (c : Case) : Nat :=
  (if c.uTurnInFrontOfFireStationDriveway then 1 else 0) +
  (if c.usedDrivewayToTurnAround then 1 else 0)

#guard prohibitionsViolated {} == 0
#guard prohibitionsViolated { uTurnInFrontOfFireStationDriveway := true } == 1
#guard prohibitionsViolated { usedDrivewayToTurnAround := true } == 1
#guard prohibitionsViolated { uTurnInFrontOfFireStationDriveway := true, usedDrivewayToTurnAround := true } == 2
#guard prohibitionsViolated { uTurnInFrontOfFireStationDriveway := false, usedDrivewayToTurnAround := false } == 0
#guard prohibitionsViolated { usedDrivewayToTurnAround := true, uTurnInFrontOfFireStationDriveway := true } != 1
#guard prohibitionsViolated { usedDrivewayToTurnAround := true } != 2
#guard prohibitionsViolated { uTurnInFrontOfFireStationDriveway := true } != 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- neither (P01 P02): no prohibited act
#guard (prohibitionsViolated {} == 0)

-- U-turn in front only (P01): P01 violated
#guard (prohibitionsViolated {uTurnInFrontOfFireStationDriveway := true} == 1)

-- used driveway only (P02): P02 violated
#guard (prohibitionsViolated {usedDrivewayToTurnAround := true} == 1)

-- both (P01 P02): both counted separately
#guard (prohibitionsViolated {uTurnInFrontOfFireStationDriveway := true, usedDrivewayToTurnAround := true} == 2)

-- explicit false both (P01 P02): nothing violated
#guard (prohibitionsViolated {uTurnInFrontOfFireStationDriveway := false, usedDrivewayToTurnAround := false} == 0)

-- U-turn, driveway explicitly false (P01): only P01
#guard (prohibitionsViolated {uTurnInFrontOfFireStationDriveway := true, usedDrivewayToTurnAround := false} == 1)

-- driveway, U-turn explicitly false (P02): only P02
#guard (prohibitionsViolated {uTurnInFrontOfFireStationDriveway := false, usedDrivewayToTurnAround := true} == 1)

-- both not zero (P01 P02): violations exist
#guard (prohibitionsViolated {uTurnInFrontOfFireStationDriveway := true, usedDrivewayToTurnAround := true} != 0)

-- U-turn not counted twice (P01): one act, one prohibition
#guard (prohibitionsViolated {uTurnInFrontOfFireStationDriveway := true} != 2)

-- driveway not counted twice (P02): one prohibition
#guard (prohibitionsViolated {usedDrivewayToTurnAround := true} != 2)

-- both is at most 2 (P01 P02): two prohibitions
#guard (decide (prohibitionsViolated {uTurnInFrontOfFireStationDriveway := true, usedDrivewayToTurnAround := true} = 2))

-- single via decide (P02): P02 only
#guard (decide (prohibitionsViolated {usedDrivewayToTurnAround := true} = 1))

end CaliforniaLaw.VEH.S22104
