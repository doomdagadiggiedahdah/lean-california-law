/-!
# Vehicle Code § 21758

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** In the event any vehicle is being operated on any grade outside of a business or residence district at a speed of less than 20 miles per hour, no person operating any other motor vehicle shall attempt to overtake and pass such slow moving vehicle unless the overtaking vehicle is operated at a speed of at least 10 miles per hour in excess of the speed of the overtaken vehicle, nor unless the passing movement is completed within a total distance not greater than one-quarter of a mile.
-/

/-!
## Choices made where the text is open

- "nor unless the passing movement is completed within ...": I read the two exceptions as cumulative (the overtaker needs both the 10 mph margin and completion within a quarter mile). Please confirm.
- The rule applies when the slow vehicle goes strictly under 20 mph; exactly 20 mph is outside it. Please confirm.
- The distance condition is about completion of the pass, which cannot be known when the attempt starts; the header supplies the distance as a fact (actual or expected). Who decides which is for a person to say.
- "Any other motor vehicle" is for the overtaker only; the overtaken vehicle may be any vehicle. I did not model vehicle types.
- Overtaken vehicle at 0 mph (stopped): whether it is "being operated ... at a speed of less than 20 miles per hour".
-/

/-!
## Points a checker marked as unclear or missing

- speeds are whole mph (Nat), so fractional speeds such as 19.5 mph or a 9.5 mph difference cannot be expressed.
- that the passer is operating a motor vehicle is not a field; assumed.
-/

namespace CaliforniaLaw.VEH.S21758

/-- One attempt to overtake and pass a slow vehicle. Speeds in miles per hour, distance in feet. -/
structure Case where
  /-- The overtaken vehicle is on a grade (P01). -/
  onGrade : Bool := false
  /-- The place is outside a business or residence district (P01). -/
  outsideBusinessOrResidenceDistrict : Bool := true
  /-- Speed of the overtaken vehicle, mph (P01). -/
  overtakenSpeedMph : Nat := 0
  /-- Speed of the overtaking motor vehicle, mph (P01). -/
  overtakingSpeedMph : Nat := 0
  /-- Total distance in feet within which the passing movement is (or would be) completed (P01). A quarter mile is 1320 feet. -/
  passingDistanceFeet : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the driver of the overtaking motor vehicle may attempt to pass under this section. `false` means this section forbids the attempt: a vehicle on a grade outside a business or residence district is going under 20 mph, and the overtaker is not going at least 10 mph faster or does not finish within a quarter mile (P01). Does NOT cover other passing rules. -/
-- P01: "In the event any vehicle is being operated on any grade outside of a business or
-- residence district at a speed of less than 20 miles per hour, no person operating any other
-- motor vehicle shall attempt to overtake and pass such slow moving vehicle unless the
-- overtaking vehicle is operated at a speed of at least 10 miles per hour in excess of the
-- speed of the overtaken vehicle, nor unless the passing movement is completed within a total
-- distance not greater than one-quarter of a mile."
-- "nor unless" means BOTH exceptions must be met: speed >= overtaken + 10 AND distance <= 1320.
def mayAttemptPass (c : Case) : Bool :=
  let slowOnGrade :=
    c.onGrade && c.outsideBusinessOrResidenceDistrict && decide (c.overtakenSpeedMph < 20)
  let bothMet :=
    decide (c.overtakingSpeedMph ≥ c.overtakenSpeedMph + 10)
      && decide (c.passingDistanceFeet ≤ 1320)
  !slowOnGrade || bothMet

#guard mayAttemptPass { onGrade := true, overtakenSpeedMph := 19, overtakingSpeedMph := 29, passingDistanceFeet := 1320 } == true
#guard mayAttemptPass { onGrade := true, overtakenSpeedMph := 19, overtakingSpeedMph := 28, passingDistanceFeet := 1320 } == false
#guard mayAttemptPass { onGrade := true, overtakenSpeedMph := 19, overtakingSpeedMph := 29, passingDistanceFeet := 1321 } == false
#guard mayAttemptPass { onGrade := true, overtakenSpeedMph := 20, overtakingSpeedMph := 20, passingDistanceFeet := 5000 } == true
#guard mayAttemptPass { onGrade := false, overtakenSpeedMph := 10, overtakingSpeedMph := 10, passingDistanceFeet := 5000 } == true
#guard mayAttemptPass { onGrade := true, outsideBusinessOrResidenceDistrict := false, overtakenSpeedMph := 10, overtakingSpeedMph := 10, passingDistanceFeet := 5000 } == true
#guard mayAttemptPass { onGrade := true, overtakenSpeedMph := 0, overtakingSpeedMph := 10, passingDistanceFeet := 0 } == true
#guard mayAttemptPass { onGrade := true, overtakenSpeedMph := 10, overtakingSpeedMph := 40, passingDistanceFeet := 1400 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 19 mph, 10 faster, quarter mile (P01): at least 10 faster, not greater than 1320 ft
#guard (mayAttemptPass {onGrade := true, overtakenSpeedMph := 19, overtakingSpeedMph := 29, passingDistanceFeet := 1320} == true)

-- 19 mph, 9 faster (P01): less than 10 mph faster
#guard (mayAttemptPass {onGrade := true, overtakenSpeedMph := 19, overtakingSpeedMph := 28, passingDistanceFeet := 1000} == false)

-- 19 mph, 11 faster (P01): more than 10 faster
#guard (mayAttemptPass {onGrade := true, overtakenSpeedMph := 19, overtakingSpeedMph := 30, passingDistanceFeet := 1000} == true)

-- distance 1321 ft (P01): greater than a quarter mile
#guard (mayAttemptPass {onGrade := true, overtakenSpeedMph := 19, overtakingSpeedMph := 35, passingDistanceFeet := 1321} == false)

-- distance 1319 ft (P01): within quarter mile
#guard (mayAttemptPass {onGrade := true, overtakenSpeedMph := 19, overtakingSpeedMph := 35, passingDistanceFeet := 1319} == true)

-- overtaken at 20 mph (P01): 20 is not less than 20; section not triggered
#guard (mayAttemptPass {onGrade := true, overtakenSpeedMph := 20, overtakingSpeedMph := 21, passingDistanceFeet := 5000} == true)

-- overtaken 21 mph (P01): not slow moving
#guard (mayAttemptPass {onGrade := true, overtakenSpeedMph := 21, overtakingSpeedMph := 22, passingDistanceFeet := 5000} == true)

-- not on grade (P01): applies only on a grade
#guard (mayAttemptPass {onGrade := false, overtakenSpeedMph := 10, overtakingSpeedMph := 12, passingDistanceFeet := 5000} == true)

-- inside district (P01): applies only outside business/residence district
#guard (mayAttemptPass {onGrade := true, outsideBusinessOrResidenceDistrict := false, overtakenSpeedMph := 10, overtakingSpeedMph := 12, passingDistanceFeet := 5000} == true)

-- 10 mph, overtaker 20 (P01): exactly 10 faster, short distance
#guard (mayAttemptPass {onGrade := true, overtakenSpeedMph := 10, overtakingSpeedMph := 20, passingDistanceFeet := 800} == true)

-- 10 mph, overtaker 19 (P01): only 9 faster
#guard (mayAttemptPass {onGrade := true, overtakenSpeedMph := 10, overtakingSpeedMph := 19, passingDistanceFeet := 800} == false)

-- both conditions fail (P01): 5 faster and over 1320 ft
#guard (mayAttemptPass {onGrade := true, overtakenSpeedMph := 15, overtakingSpeedMph := 20, passingDistanceFeet := 2000} == false)

-- speed ok, distance exactly 1320, edge speed (P01): both limits met exactly
#guard (mayAttemptPass {onGrade := true, overtakenSpeedMph := 15, overtakingSpeedMph := 25, passingDistanceFeet := 1320} == true)

-- speed ok, 1321 ft at edge speed (P01): distance one foot over
#guard (mayAttemptPass {onGrade := true, overtakenSpeedMph := 15, overtakingSpeedMph := 25, passingDistanceFeet := 1321} == false)

end CaliforniaLaw.VEH.S21758
