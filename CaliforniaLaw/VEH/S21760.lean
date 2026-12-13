/-!
# Vehicle Code § 21760

Status: **passed**

## The law

Stats. 2022, Ch. 343, Sec. 6 (AB 1909, 2021-22 session). In force from 2023-01-01.

**P01** (a) This section shall be known and may be cited as the Three Feet for Safety Act.

**P02** (b) The driver of a motor vehicle overtaking and passing a bicycle that is proceeding in the same direction on a highway shall pass in compliance with the requirements of this article applicable to overtaking and passing a vehicle, and shall do so at a safe distance that does not interfere with the safe operation of the overtaken bicycle, having due regard for the size and speed of the motor vehicle and the bicycle, traffic conditions, weather, visibility, and the surface and width of the highway.

**P03** (c) A driver of a motor vehicle shall not
overtake or pass a bicycle proceeding in the same direction on a highway at a distance of less than three feet between any part of the motor vehicle and any part of the bicycle or its operator.

**P04** The driver of a motor vehicle overtaking or passing a bicycle that is proceeding in the same direction and in the same lane of travel shall, if another lane of traffic proceeding in the same direction is available, make a lane change into another available lane with due regard for safety and traffic conditions, if practicable and not prohibited by law, before overtaking or passing the bicycle.

**P05** (d) If the driver of a motor vehicle is unable to comply with subdivision (c), due to traffic or roadway conditions, the driver shall slow to a speed that is reasonable and prudent, and may pass only when doing so would not endanger the safety of the operator of
the bicycle, taking into account the size and speed of the motor vehicle and bicycle, traffic conditions, weather, visibility, and surface and width of the highway.

**P06** (e) (1) A violation of subdivision (b), (c), or (d) is an infraction punishable by a fine of thirty-five dollars ($35).

**P07** (2) If a collision occurs between a motor vehicle and a bicycle causing bodily injury to the operator of the bicycle, and the driver of the motor vehicle is found to be in violation of subdivision (b), (c), or (d), a two-hundred-twenty-dollar ($220) fine shall be imposed on that driver.
-/

/-!
## Choices made where the text is open

- P07: the $220 fine could be in addition to or instead of the $35 fine; I read it as replacing it (header says 22000).
- P05: when the driver is unable to keep three feet, I treat that as excusing subdivision (c) entirely (including the lane-change duty of P04), leaving (d) as the test. It is unclear whether being "unable" excuses only the three-foot distance. Please confirm.
- P05 says "unable to comply with subdivision (c), due to traffic or roadway conditions"; whether a driver is truly unable is for a court; the header supplies it as a fact.
- P02: "requirements of this article applicable to overtaking and passing a vehicle" refers to other sections; the header supplies compliance as one fact.
- P04: the lane-change duty says "if practicable and not prohibited by law"; I require a lane change only when another lane is available and the change is practicable and not prohibited.
- P07 "is found to be in violation" implies a court finding; I compute violation from the facts instead.
- Driver unable to keep three feet due to traffic/roadway, passes at under 36 inches after slowing and without endangering the operator: (d) may be an excuse from (c) or only an extra duty, so whether (c) is still violated is not settled by the words.
- Driver marked unable to keep three feet but actually passes at 36+ inches without slowing: unclear whether (d) applies at all.
-/

/-!
## Points a checker marked as unclear or missing

- P04/P05: when the driver is unable to keep three feet, the code excuses all of (c), including the lane-change duty. P05 says 'unable to comply with subdivision (c)', which supports this. A narrower reading would excuse only the three-foot distance.
- P06/P07: the $220 fine is treated as replacing the $35 fine, not adding to it. The text does not say which.
- P05: the inability must be 'due to traffic or roadway conditions'. The unableToKeepThreeFeet field does not record the cause, so an inability for any other reason would wrongly trigger (d).
-/

namespace CaliforniaLaw.VEH.S21760

/-- Facts about a motor vehicle passing a bicycle (VEH 21760). -/
structure Case where
  /-- A motor vehicle is overtaking and passing a bicycle proceeding in the same direction on a highway. P02, P03 -/
  isOvertakingBicycle : Bool := false
  /-- The driver passed in compliance with the article's other overtaking and passing requirements. P02 -/
  compliedWithOvertakingRules : Bool := true
  /-- The driver passed at a safe distance not interfering with the safe operation of the bicycle, considering size, speed, traffic, weather, visibility, road surface and width. P02 -/
  passedAtSafeDistance : Bool := true
  /-- Distance in inches between the closest part of the motor vehicle and any part of the bicycle or its operator at passing. P03 -/
  passDistanceInches : Nat := 36
  /-- The bicycle was in the same lane of travel as the motor vehicle. P04 -/
  bicycleInSameLane : Bool := false
  /-- Another lane in the same direction was available. P04 -/
  otherLaneAvailable : Bool := false
  /-- A lane change was practicable. P04 -/
  laneChangePracticable : Bool := false
  /-- A lane change was prohibited by law. P04 -/
  laneChangeProhibited : Bool := false
  /-- The driver changed into the other lane before passing, with due regard for safety. P04 -/
  driverChangedLane : Bool := false
  /-- The driver was unable to keep three feet due to traffic or roadway conditions. P05 -/
  unableToKeepThreeFeet : Bool := false
  /-- The driver slowed to a reasonable and prudent speed. P05 -/
  slowedToReasonableSpeed : Bool := true
  /-- The pass endangered the safety of the bicycle operator. P05 -/
  passEndangeredOperator : Bool := false
  /-- A collision occurred between the motor vehicle and the bicycle causing bodily injury to the bicycle operator. P07 -/
  collisionWithBodilyInjury : Bool := false
  deriving DecidableEq, Repr

/-- Helper: violation of (b). -/
-- P02: "shall pass in compliance with the requirements of this article ..., and shall do so
-- at a safe distance that does not interfere with the safe operation of the overtaken
-- bicycle" -- both are required, so failing either is a violation.
def violatesB (c : Case) : Bool :=
  c.isOvertakingBicycle && (!c.compliedWithOvertakingRules || !c.passedAtSafeDistance)

/-- Helper: a required lane change into an available lane was not made. -/
-- P04: lane change is required if the bicycle is in the same lane, another lane is
-- available, and the change is practicable and not prohibited by law.
def laneChangeRequiredButNotMade (c : Case) : Bool :=
  c.bicycleInSameLane && c.otherLaneAvailable && c.laneChangePracticable
    && !c.laneChangeProhibited && !c.driverChangedLane

/-- Helper: violation of (c). -/
-- P03: "shall not overtake or pass a bicycle ... at a distance of less than three feet"
-- (36 inches; exactly 36 is allowed), plus the lane-change duty of P04 (part of (c)).
-- P05: if the driver is unable to comply with (c) due to traffic or roadway conditions,
-- (d) applies instead of (c); so (c) is not violated when unable. This excuse is applied to
-- the whole of (c), including the lane-change duty. Flagged in the open points above.
def violatesC (c : Case) : Bool :=
  c.isOvertakingBicycle && !c.unableToKeepThreeFeet
    && (decide (c.passDistanceInches < 36) || laneChangeRequiredButNotMade c)

/-- Helper: violation of (d). -/
-- P05: if unable to comply with (c) the driver "shall slow to a speed that is reasonable and
-- prudent, and may pass only when doing so would not endanger the safety of the operator"
-- -- so both the slowing and the no-endangerment must hold.
def violatesD (c : Case) : Bool :=
  c.isOvertakingBicycle && c.unableToKeepThreeFeet
    && (!c.slowedToReasonableSpeed || c.passEndangeredOperator)

/-- Did the driver violate subdivision (b), (c) or (d)? true = violation. Not a finding by a court; computed from the facts. -/
-- P06: "A violation of subdivision (b), (c), or (d) ..."
def isViolation (c : Case) : Bool :=
  violatesB c || violatesC c || violatesD c

/-- Fine in cents imposed: 0 if no violation, 3500 for an infraction, 22000 if violation with a collision causing bodily injury to the bicycle operator. -/
-- P06: "an infraction punishable by a fine of thirty-five dollars ($35)."
-- P07: "If a collision occurs ... causing bodily injury to the operator of the bicycle, and
-- the driver ... is found to be in violation of subdivision (b), (c), or (d), a
-- two-hundred-twenty-dollar ($220) fine shall be imposed" -- read as replacing the $35 fine.
def fineCents (c : Case) : Nat :=
  if !isViolation c then 0
  else if c.collisionWithBodilyInjury then 22000
  else 3500

#guard isViolation {} == false
#guard isViolation { isOvertakingBicycle := true, passDistanceInches := 36 } == false
#guard isViolation { isOvertakingBicycle := true, passDistanceInches := 35 } == true
#guard isViolation { isOvertakingBicycle := true, passDistanceInches := 37 } == false
#guard isViolation { passDistanceInches := 10 } == false
#guard isViolation { isOvertakingBicycle := true, passedAtSafeDistance := false } == true
#guard isViolation { isOvertakingBicycle := true, compliedWithOvertakingRules := false } == true
#guard isViolation { isOvertakingBicycle := true, bicycleInSameLane := true, otherLaneAvailable := true, laneChangePracticable := true } == true
#guard isViolation { isOvertakingBicycle := true, bicycleInSameLane := true, otherLaneAvailable := true, laneChangePracticable := true, laneChangeProhibited := true } == false
#guard isViolation { isOvertakingBicycle := true, bicycleInSameLane := true, otherLaneAvailable := true, laneChangePracticable := true, driverChangedLane := true } == false
#guard isViolation { isOvertakingBicycle := true, passDistanceInches := 24, unableToKeepThreeFeet := true } == false
#guard isViolation { isOvertakingBicycle := true, passDistanceInches := 24, unableToKeepThreeFeet := true, passEndangeredOperator := true } == true
#guard isViolation { isOvertakingBicycle := true, passDistanceInches := 24, unableToKeepThreeFeet := true, slowedToReasonableSpeed := false } == true
#guard fineCents {} == 0
#guard fineCents { isOvertakingBicycle := true, passDistanceInches := 35 } == 3500
#guard fineCents { isOvertakingBicycle := true, passDistanceInches := 35, collisionWithBodilyInjury := true } == 22000
#guard fineCents { isOvertakingBicycle := true, passDistanceInches := 36, collisionWithBodilyInjury := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not overtaking, close distance (P03): section only governs overtaking/passing a bicycle
#guard (isViolation {isOvertakingBicycle := false, passDistanceInches := 10} == false)

-- not overtaking fine (P06): no violation
#guard (fineCents {isOvertakingBicycle := false, passDistanceInches := 10} == 0)

-- exactly three feet (P03): 36 inches is not less than three feet
#guard (isViolation {isOvertakingBicycle := true, passDistanceInches := 36} == false)

-- exactly three feet fine (P03 P06): no violation
#guard (fineCents {isOvertakingBicycle := true, passDistanceInches := 36} == 0)

-- 35 inches (P03 P06): less than three feet
#guard (isViolation {isOvertakingBicycle := true, passDistanceInches := 35} == true)

-- 35 inches fine $35 (P03 P06): infraction fine $35
#guard (fineCents {isOvertakingBicycle := true, passDistanceInches := 35} == 3500)

-- 37 inches (P03): over three feet and other rules complied with
#guard (isViolation {isOvertakingBicycle := true, passDistanceInches := 37} == false)

-- 35 inches with injury collision (P03 P07): violation plus collision with bodily injury: $220
#guard (fineCents {isOvertakingBicycle := true, passDistanceInches := 35, collisionWithBodilyInjury := true} == 22000)

-- collision but no violation (P07): $220 fine needs a violation
#guard (fineCents {isOvertakingBicycle := true, passDistanceInches := 48, collisionWithBodilyInjury := true} == 0)

-- did not comply with overtaking rules (P02 P06): violation of (b)
#guard (fineCents {isOvertakingBicycle := true, passDistanceInches := 48, compliedWithOvertakingRules := false} == 3500)

-- unsafe distance despite 4 feet (P02): (b) requires a safe distance regardless of three feet
#guard (isViolation {isOvertakingBicycle := true, passDistanceInches := 48, passedAtSafeDistance := false} == true)

-- unsafe distance with injury (P02 P07): (b) violation plus injury collision
#guard (fineCents {isOvertakingBicycle := true, passDistanceInches := 48, passedAtSafeDistance := false, collisionWithBodilyInjury := true} == 22000)

-- same lane, lane change required but not made (P04): must change lanes when available, practicable and not prohibited
#guard (isViolation {isOvertakingBicycle := true, passDistanceInches := 48, bicycleInSameLane := true, otherLaneAvailable := true, laneChangePracticable := true, laneChangeProhibited := false, driverChangedLane := false} == true)

-- same lane, lane change prohibited (P04): lane change only if not prohibited by law
#guard (isViolation {isOvertakingBicycle := true, passDistanceInches := 48, bicycleInSameLane := true, otherLaneAvailable := true, laneChangePracticable := true, laneChangeProhibited := true, driverChangedLane := false} == false)

-- same lane, lane change not practicable (P04): lane change only if practicable
#guard (isViolation {isOvertakingBicycle := true, passDistanceInches := 48, bicycleInSameLane := true, otherLaneAvailable := true, laneChangePracticable := false, driverChangedLane := false} == false)

-- same lane, no other lane (P04): duty only if another lane is available
#guard (isViolation {isOvertakingBicycle := true, passDistanceInches := 48, bicycleInSameLane := true, otherLaneAvailable := false, laneChangePracticable := true, driverChangedLane := false} == false)

-- same lane, changed lane (P04): complied with lane change
#guard (isViolation {isOvertakingBicycle := true, passDistanceInches := 48, bicycleInSameLane := true, otherLaneAvailable := true, laneChangePracticable := true, driverChangedLane := true} == false)

-- unable to keep 3 ft and did not slow (P05 P06): (d) requires slowing; violation either way
#guard (fineCents {isOvertakingBicycle := true, passDistanceInches := 24, unableToKeepThreeFeet := true, slowedToReasonableSpeed := false} == 3500)

-- unable to keep 3 ft and endangered operator (P05): may pass only when not endangering the operator
#guard (isViolation {isOvertakingBicycle := true, passDistanceInches := 24, unableToKeepThreeFeet := true, passEndangeredOperator := true} == true)

-- unable, endangered, injury collision (P05 P07): (d) violation with injury collision
#guard (fineCents {isOvertakingBicycle := true, passDistanceInches := 24, unableToKeepThreeFeet := true, passEndangeredOperator := true, collisionWithBodilyInjury := true} == 22000)

end CaliforniaLaw.VEH.S21760
