/-!
# Vehicle Code § 22100

Status: **passed**

## The law

Stats. 2004, Ch. 183, Sec. 353 (AB 3082, 2003-04 session). In force from 2005-01-01.

**P01** Except as provided in Section 22100.5 or 22101, the driver of any vehicle intending to turn upon a highway shall do so as follows:

**P02** (a) Right Turns. Both the approach for a right-hand turn and a right-hand turn shall be made as close as practicable to the right-hand curb or edge of the roadway except:

**P03** (1) Upon a highway having three marked lanes for traffic moving in one direction that terminates at an intersecting highway accommodating
traffic in both directions, the driver of a vehicle in the middle lane may turn right into any lane lawfully available to traffic moving in that direction upon the roadway being entered.

**P04** (2) If a right-hand turn is made from a one-way highway at an intersection, a driver shall approach the turn as provided in this subdivision and shall complete the turn in any lane lawfully available to traffic moving in that direction upon the roadway being entered.

**P05** (3) Upon a highway having an additional lane or lanes marked for a right turn by appropriate signs or markings, the driver of a vehicle may turn right from any lane designated and marked for that turning movement.

**P06** (b) Left Turns. The approach for a left turn shall be made as close as practicable to the left-hand edge of the extreme left-hand lane or portion of the
roadway lawfully available to traffic moving in the direction of travel of the vehicle and, when turning at an intersection, the left turn shall not be made before entering the intersection.

**P07** After entering the intersection, the left turn shall be made so as to leave the intersection in a lane lawfully available to traffic moving in that direction upon the roadway being entered, except that upon a highway having three marked lanes for traffic moving in one direction that terminates at an intersecting highway accommodating traffic in both directions, the driver of a vehicle in the middle lane may turn left into any lane lawfully available to traffic moving in that direction upon the roadway being entered.
-/

/-!
## Choices made where the text is open

- "Three marked lanes" read as exactly three (P03, P07); a highway with four or more lanes does not get the middle-lane exception. Please confirm.
- P05 exception read as needing both a marked right-turn lane on the highway and the vehicle being in it. Please confirm.
- P04 says the driver "shall approach the turn as provided in this subdivision"; read as the curb approach rule of (a) still applying (as the list of facts also says). P04 also does not say whether the P03/P05 approach exceptions still apply on a one-way highway; I let them apply.
- P03 and P04 both say "any lane lawfully available"; the lane-count facts are not in the header, so "lawfully available" is left to the driver and not modelled.
- P07 middle-lane exception for left turns is applied only at an intersection, as the header says; P07 has no equivalent wording for turns elsewhere.
- P06 (left-turn approach position and the rule against turning before entering the intersection) has no header function, so it is not modelled (marked out in coverage.csv). Also the first part of P07 (leave the intersection in a lawful lane) is not modelled; only its middle-lane exception is.
- Four or more marked lanes in one direction (P03, P07): "having three marked lanes" could mean exactly three or at least three, and with four lanes there is no single "middle lane". Left out.
- P04 combined with P03 or P05, approach position: P04 says to "approach the turn as provided in this subdivision", and that subdivision includes the P03 and P05 exceptions. So whether the approach must still be near the curb is not settled by the words. Left out.
- P07 left turn not at an intersection: P07 opens with "After entering the intersection", but the header says the function gives 0. The section does not say whether the middle-lane exception reaches non-intersection turns. Left out.
- P03 right turn not at an intersection (atIntersection false, but the highway terminates at a two-way highway): the section does not say. Left out.
- P05 with inMarkedRightTurnLane true but hasMarkedRightTurnLane false: these facts contradict each other. Left out.
-/

/-!
## Points a checker marked as unclear or missing

- P03/P07 'three marked lanes' is coded as exactly 3 (markedLanesSameDirection == 3). 'At least three' is another possible reading, but nothing in the text makes it the required one. With four lanes there is no single 'middle lane', which supports the exact reading.
- The P03 right-turn middle-lane exception does not require atIntersection, but the P07 left-turn exception does. P07 says 'After entering the intersection', so requiring it there is grounded in the text. P03 never says 'at the intersection', although 'terminates at an intersecting highway' and 'the roadway being entered' suggest the turn is onto that intersecting highway. Under the code, a mid-block right turn from the middle lane (atIntersection := false) is freed from the curb rules. That matches the literal words but probably not the context.
- The P05 marked-right-turn-lane exception sets rightTurnNearCurbRequired to 0 (the completion is freed), not just the approach. P05 only says the driver 'may turn right from any lane designated'. That relaxes where the turn starts, while P03 and P04 explicitly free the completion ('into any lane'). Another reading keeps the completion bound by 'as close as practicable'. P02's 'except:' covers both the approach and the turn, so the code's choice is defensible.
- P01 'Except as provided in Section 22100.5 or 22101' is coded as switching off the whole section (governedByOtherSection zeroes every output). The phrase could instead displace only the specific requirements those sections address. Their content is not in the section's text.
- The P06 left-turn approach rule (as close as practicable to the left-hand edge of the extreme left lane) and the rule against starting the left turn before entering the intersection have no function. The general P07 rule (leave the intersection in a lawfully available lane) is also not output. Only the P07 middle-lane exception is modeled, so questions about those requirements cannot be answered from this code.
- P01 limits the section to a driver 'intending to turn upon a highway'. No fact captures whether the turn is upon a highway. Every case is assumed to be one, so a turn not upon a highway would still get 1 from the curb-requirement functions.
- 'lane lawfully available to traffic moving in that direction' is not modeled. The code only says the driver may end in any such lane, which matches the text, but it cannot tell whether a particular lane qualifies.
- The facts allow inconsistent inputs, e.g. inMarkedRightTurnLane := true with hasMarkedRightTurnLane := false, or inMiddleLane := true with markedLanesSameDirection := 1. The code handles these conservatively: the exception does not apply.
-/

namespace CaliforniaLaw.VEH.S22100

/-- Direction of the turn the driver intends to make (P01). -/
inductive TurnDirection where
  | right
  | left
  deriving DecidableEq, Repr

/-- Facts about one vehicle's intended turn upon a highway (VEH 22100). -/
structure Case where
  /-- Direction of the intended turn (P02, P06). -/
  direction : TurnDirection := TurnDirection.right
  /-- True if Section 22100.5 or Section 22101 governs this turn instead of 22100 (P01). The content of those sections is not in this file. -/
  governedByOtherSection : Bool := false
  /-- True if the turn is made at an intersection (P04, P06). False if it is made elsewhere, e.g. into a driveway. -/
  atIntersection : Bool := true
  /-- True if the highway the vehicle is turning from is one-way (P04). -/
  fromOneWayHighway : Bool := false
  /-- Number of marked lanes for traffic moving in the vehicle's direction on the highway it is turning from (P03, P07). -/
  markedLanesSameDirection : Nat := 1
  /-- True if the highway the vehicle is on terminates at an intersecting highway that accommodates traffic in both directions (P03, P07). -/
  terminatesAtTwoWayHighway : Bool := false
  /-- True if the vehicle is in the middle lane of the three marked lanes (P03, P07). False if not in a middle lane. -/
  inMiddleLane : Bool := false
  /-- True if the highway has an additional lane or lanes marked for a right turn by appropriate signs or markings (P05). -/
  hasMarkedRightTurnLane : Bool := false
  /-- True if the vehicle is in a lane designated and marked for the right turn (P05). -/
  inMarkedRightTurnLane : Bool := false
  deriving DecidableEq, Repr

-- P03 / P07: "a highway having three marked lanes for traffic moving in one direction that
-- terminates at an intersecting highway accommodating traffic in both directions, the driver
-- of a vehicle in the middle lane may turn ..."
-- Reading: exactly three marked lanes (plainest reading of "three").
def middleLaneException (c : Case) : Bool :=
  c.markedLanesSameDirection == 3 && c.terminatesAtTwoWayHighway && c.inMiddleLane

-- P04: "If a right-hand turn is made from a one-way highway at an intersection"
def oneWayException (c : Case) : Bool :=
  c.fromOneWayHighway && c.atIntersection

-- P05: "a highway having an additional lane or lanes marked for a right turn ... the driver of
-- a vehicle may turn right from any lane designated and marked for that turning movement."
-- Reading: needs both the marked lane to exist and the vehicle to be in it.
def markedRightLaneException (c : Case) : Bool :=
  c.hasMarkedRightTurnLane && c.inMarkedRightTurnLane

def isRightUnderThisSection (c : Case) : Bool :=
  c.direction == TurnDirection.right && !c.governedByOtherSection

/-- Answer: 1 if the driver must make the APPROACH to a right turn as close as practicable to the right-hand curb or edge of the roadway (P02); 0 if not. Gives 0 when it is not a right turn, when Section 22100.5 or 22101 governs, when the P03 middle-lane exception applies (three marked lanes, highway terminates at a two-way intersecting highway, vehicle in the middle lane), or when the P05 exception applies (vehicle in a lane marked for the right turn). The P04 one-way exception does NOT make this 0: on a one-way highway at an intersection the approach is still bound to the curb (answer 1). Says nothing about where the turn is completed. -/
-- P02: "Both the approach for a right-hand turn and a right-hand turn shall be made as close as
-- practicable to the right-hand curb or edge of the roadway except:" P03, P04, P05.
-- P04: "a driver shall approach the turn as provided in this subdivision" (so approach stays bound).
def rightApproachNearCurbRequired (c : Case) : Nat :=
  if isRightUnderThisSection c && !middleLaneException c && !markedRightLaneException c then 1 else 0

/-- Answer: 1 if the driver must make the right turn ITSELF (its completion) as close as practicable to the right-hand curb or edge of the roadway (P02); 0 if not. Gives 0 when it is not a right turn, when Section 22100.5 or 22101 governs, or when any exception applies: P03 (middle lane), P04 (one-way highway at an intersection), or P05 (vehicle in a lane marked for the right turn). Says nothing about the approach (see rightApproachNearCurbRequired). -/
-- P02: "a right-hand turn shall be made as close as practicable to the right-hand curb ... except"
def rightTurnNearCurbRequired (c : Case) : Nat :=
  if isRightUnderThisSection c && !middleLaneException c && !oneWayException c
      && !markedRightLaneException c then 1 else 0

/-- Answer: 1 if the driver may complete a right turn in any lane lawfully available to traffic moving in that direction on the roadway being entered, by the P03 middle-lane exception or the P04 one-way-at-an-intersection exception; 0 otherwise (including left turns, when another section governs, or when neither exception applies). Does NOT cover which lane the driver may start from or approach in. -/
-- P03: "may turn right into any lane lawfully available to traffic moving in that direction"
-- P04: "shall complete the turn in any lane lawfully available to traffic moving in that direction"
def rightTurnMayEndInAnyLawfulLane (c : Case) : Nat :=
  if isRightUnderThisSection c && (middleLaneException c || oneWayException c) then 1 else 0

/-- Answer: 1 if the driver making a left turn at an intersection may leave the intersection in any lane lawfully available to traffic moving in that direction, by the P07 middle-lane exception (three marked lanes, highway terminates at a two-way intersecting highway, vehicle in the middle lane); 0 otherwise, including right turns, left turns not at an intersection, and when Section 22100.5 or 22101 governs. A 0 does not mean the turn is forbidden; it only means the exception does not apply. Does NOT cover the left-turn approach position or the rule against turning before entering the intersection. -/
-- P07: "the driver of a vehicle in the middle lane may turn left into any lane lawfully available
-- to traffic moving in that direction upon the roadway being entered."
def leftTurnMayEndInAnyLawfulLane (c : Case) : Nat :=
  if c.direction == TurnDirection.left && !c.governedByOtherSection && c.atIntersection
      && middleLaneException c then 1 else 0

-- Tests
#guard rightApproachNearCurbRequired {} = 1
#guard rightTurnNearCurbRequired {} = 1
#guard rightTurnNearCurbRequired { direction := .left } = 0
#guard rightApproachNearCurbRequired { governedByOtherSection := true } = 0
-- middle lane: exactly three lanes, one under, one over
#guard rightTurnMayEndInAnyLawfulLane { markedLanesSameDirection := 3, terminatesAtTwoWayHighway := true, inMiddleLane := true } = 1
#guard rightTurnMayEndInAnyLawfulLane { markedLanesSameDirection := 2, terminatesAtTwoWayHighway := true, inMiddleLane := true } = 0
#guard rightTurnMayEndInAnyLawfulLane { markedLanesSameDirection := 4, terminatesAtTwoWayHighway := true, inMiddleLane := true } = 0
#guard rightApproachNearCurbRequired { markedLanesSameDirection := 3, terminatesAtTwoWayHighway := true, inMiddleLane := true } = 0
-- one-way: approach still bound, turn free
#guard rightApproachNearCurbRequired { fromOneWayHighway := true } = 1
#guard rightTurnNearCurbRequired { fromOneWayHighway := true } = 0
#guard rightTurnMayEndInAnyLawfulLane { fromOneWayHighway := true } = 1
#guard rightTurnMayEndInAnyLawfulLane { fromOneWayHighway := true, atIntersection := false } = 0
-- marked right-turn lane
#guard rightApproachNearCurbRequired { hasMarkedRightTurnLane := true, inMarkedRightTurnLane := true } = 0
#guard rightApproachNearCurbRequired { hasMarkedRightTurnLane := true, inMarkedRightTurnLane := false } = 1
-- left turns
#guard leftTurnMayEndInAnyLawfulLane { direction := .left, markedLanesSameDirection := 3, terminatesAtTwoWayHighway := true, inMiddleLane := true } = 1
#guard leftTurnMayEndInAnyLawfulLane { direction := .left, atIntersection := false, markedLanesSameDirection := 3, terminatesAtTwoWayHighway := true, inMiddleLane := true } = 0
#guard leftTurnMayEndInAnyLawfulLane { markedLanesSameDirection := 3, terminatesAtTwoWayHighway := true, inMiddleLane := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain right turn: approach near curb (P01 P02): P02: approach for a right turn shall be as close as practicable to the right curb; no exception applies
#guard (rightApproachNearCurbRequired {} == 1)

-- plain right turn: turn near curb (P01 P02): P02: the right turn itself shall be close to the right curb; no exception applies
#guard (rightTurnNearCurbRequired {} == 1)

-- plain right turn: no free choice of ending lane (P02 P03 P04): neither P03 nor P04 applies
#guard (rightTurnMayEndInAnyLawfulLane {} == 0)

-- plain right turn: left-turn function is 0 (P07): not a left turn
#guard (leftTurnMayEndInAnyLawfulLane {} == 0)

-- other section governs right turn (P01): P01: except as provided in 22100.5 or 22101
#guard (rightApproachNearCurbRequired {governedByOtherSection := true} == 0 && rightTurnNearCurbRequired {governedByOtherSection := true} == 0)

-- other section governs, middle-lane left turn (P01 P07): P01: 22100 does not govern, so its exception is not the source
#guard (leftTurnMayEndInAnyLawfulLane {direction := TurnDirection.left, governedByOtherSection := true, markedLanesSameDirection := 3, terminatesAtTwoWayHighway := true, inMiddleLane := true} == 0)

-- other section governs, one-way right turn (P01 P04): P01: 22100 does not govern
#guard (rightTurnMayEndInAnyLawfulLane {governedByOtherSection := true, fromOneWayHighway := true} == 0)

-- left turn: right-turn functions are 0 (P02 P06): P02 covers right turns only
#guard (rightApproachNearCurbRequired {direction := TurnDirection.left} == 0 && rightTurnNearCurbRequired {direction := TurnDirection.left} == 0 && rightTurnMayEndInAnyLawfulLane {direction := TurnDirection.left} == 0)

-- P03 right turn from middle of exactly 3 lanes (P02 P03): P03: three marked lanes, terminates at two-way highway, middle lane: may turn right into any lawful lane
#guard (rightTurnMayEndInAnyLawfulLane {markedLanesSameDirection := 3, terminatesAtTwoWayHighway := true, inMiddleLane := true} == 1 && rightTurnNearCurbRequired {markedLanesSameDirection := 3, terminatesAtTwoWayHighway := true, inMiddleLane := true} == 0 && rightApproachNearCurbRequired {markedLanesSameDirection := 3, terminatesAtTwoWayHighway := true, inMiddleLane := true} == 0)

-- P03 one under: 2 lanes (P02 P03): P03 requires three marked lanes
#guard (rightTurnMayEndInAnyLawfulLane {markedLanesSameDirection := 2, terminatesAtTwoWayHighway := true, inMiddleLane := true} == 0 && rightTurnNearCurbRequired {markedLanesSameDirection := 2, terminatesAtTwoWayHighway := true, inMiddleLane := true} == 1 && rightApproachNearCurbRequired {markedLanesSameDirection := 2, terminatesAtTwoWayHighway := true, inMiddleLane := true} == 1)

-- P03 not terminating at two-way highway (P02 P03): P03 requires the highway to terminate at a two-way intersecting highway
#guard (rightTurnMayEndInAnyLawfulLane {markedLanesSameDirection := 3, terminatesAtTwoWayHighway := false, inMiddleLane := true} == 0 && rightTurnNearCurbRequired {markedLanesSameDirection := 3, terminatesAtTwoWayHighway := false, inMiddleLane := true} == 1 && rightApproachNearCurbRequired {markedLanesSameDirection := 3, terminatesAtTwoWayHighway := false, inMiddleLane := true} == 1)

-- P03 not in middle lane (P02 P03): P03 applies only to the driver in the middle lane
#guard (rightTurnMayEndInAnyLawfulLane {markedLanesSameDirection := 3, terminatesAtTwoWayHighway := true, inMiddleLane := false} == 0 && rightTurnNearCurbRequired {markedLanesSameDirection := 3, terminatesAtTwoWayHighway := true, inMiddleLane := false} == 1 && rightApproachNearCurbRequired {markedLanesSameDirection := 3, terminatesAtTwoWayHighway := true, inMiddleLane := false} == 1)

-- P04 one-way at intersection (P02 P04): P04: approach as provided in this subdivision (near curb), complete in any lawful lane
#guard (rightApproachNearCurbRequired {fromOneWayHighway := true} == 1 && rightTurnNearCurbRequired {fromOneWayHighway := true} == 0 && rightTurnMayEndInAnyLawfulLane {fromOneWayHighway := true} == 1)

-- one-way, not at intersection (P02 P04): P04 requires the turn to be at an intersection; P02 applies in full
#guard (rightApproachNearCurbRequired {fromOneWayHighway := true, atIntersection := false} == 1 && rightTurnNearCurbRequired {fromOneWayHighway := true, atIntersection := false} == 1 && rightTurnMayEndInAnyLawfulLane {fromOneWayHighway := true, atIntersection := false} == 0)

-- two-way, not at intersection (P02): P02 applies to right turns anywhere upon a highway
#guard (rightApproachNearCurbRequired {atIntersection := false} == 1 && rightTurnNearCurbRequired {atIntersection := false} == 1)

-- P05 in marked right-turn lane (P02 P05): P05: may turn right from a marked lane; P05 does not grant any-lane completion
#guard (rightApproachNearCurbRequired {hasMarkedRightTurnLane := true, inMarkedRightTurnLane := true} == 0 && rightTurnNearCurbRequired {hasMarkedRightTurnLane := true, inMarkedRightTurnLane := true} == 0 && rightTurnMayEndInAnyLawfulLane {hasMarkedRightTurnLane := true, inMarkedRightTurnLane := true} == 0)

-- P05 marked lanes exist but vehicle not in one (P02 P05): P05 applies only from a lane designated and marked for the turn
#guard (rightApproachNearCurbRequired {hasMarkedRightTurnLane := true, inMarkedRightTurnLane := false} == 1 && rightTurnNearCurbRequired {hasMarkedRightTurnLane := true, inMarkedRightTurnLane := false} == 1)

-- P03 and P05 together (P03 P05): both exceptions excuse the curb rule; P03 gives any-lane completion
#guard (rightApproachNearCurbRequired {markedLanesSameDirection := 3, terminatesAtTwoWayHighway := true, inMiddleLane := true, hasMarkedRightTurnLane := true, inMarkedRightTurnLane := true} == 0 && rightTurnNearCurbRequired {markedLanesSameDirection := 3, terminatesAtTwoWayHighway := true, inMiddleLane := true, hasMarkedRightTurnLane := true, inMarkedRightTurnLane := true} == 0 && rightTurnMayEndInAnyLawfulLane {markedLanesSameDirection := 3, terminatesAtTwoWayHighway := true, inMiddleLane := true, hasMarkedRightTurnLane := true, inMarkedRightTurnLane := true} == 1)

-- P04 and P05 together: turn and end lane (P04 P05): P04 applies (one-way, intersection), so completion in any lawful lane
#guard (rightTurnNearCurbRequired {fromOneWayHighway := true, hasMarkedRightTurnLane := true, inMarkedRightTurnLane := true} == 0 && rightTurnMayEndInAnyLawfulLane {fromOneWayHighway := true, hasMarkedRightTurnLane := true, inMarkedRightTurnLane := true} == 1)

-- P07 left turn from middle of exactly 3 lanes (P06 P07): P07 exception: middle lane may turn left into any lawful lane
#guard (leftTurnMayEndInAnyLawfulLane {direction := TurnDirection.left, markedLanesSameDirection := 3, terminatesAtTwoWayHighway := true, inMiddleLane := true} == 1)

-- P07 one under: 2 lanes (P07): P07 requires three marked lanes
#guard (leftTurnMayEndInAnyLawfulLane {direction := TurnDirection.left, markedLanesSameDirection := 2, terminatesAtTwoWayHighway := true, inMiddleLane := true} == 0)

-- P07 not terminating at two-way highway (P07): P07 requires termination at a two-way highway
#guard (leftTurnMayEndInAnyLawfulLane {direction := TurnDirection.left, markedLanesSameDirection := 3, terminatesAtTwoWayHighway := false, inMiddleLane := true} == 0)

-- P07 not in middle lane (P07): P07 applies only to the middle lane
#guard (leftTurnMayEndInAnyLawfulLane {direction := TurnDirection.left, markedLanesSameDirection := 3, terminatesAtTwoWayHighway := true, inMiddleLane := false} == 0)

-- P07 conditions but right turn (P07): P07 covers left turns only
#guard (leftTurnMayEndInAnyLawfulLane {direction := TurnDirection.right, markedLanesSameDirection := 3, terminatesAtTwoWayHighway := true, inMiddleLane := true} == 0)

end CaliforniaLaw.VEH.S22100
