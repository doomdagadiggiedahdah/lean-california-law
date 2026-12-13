/-!
# Vehicle Code § 21368

Status: **passed**

## The law

Stats. 1976, Ch. 232. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** Whenever a marked pedestrian crosswalk has been established in a roadway contiguous to a school building or the grounds thereof, it shall be painted or marked in yellow as shall be all the marked pedestrian crosswalks at an intersection in case any one of the crosswalks is required to be marked in yellow.

**P02** Other established marked pedestrian crosswalks may be painted or marked in yellow if either (a) the nearest point of the crosswalk is not more than 600 feet from a school building or the grounds thereof, or (b) the nearest point of the crosswalk is not more than 2,800 feet from a school building or the grounds thereof, there are no
intervening crosswalks other than those contiguous to the school grounds, and it appears that the facts and circumstances require special painting or marking of the crosswalks for the protection and safety of persons attending the school.

**P03** There shall be painted or marked in yellow on each side of the street in the lane or lanes leading to all yellow marked crosswalks the following words, “SLOW—SCHOOL XING,” except that such words shall not be painted or marked in any lane leading to a crosswalk at an intersection controlled by stop signs, traffic signals, or yield right-of-way signs.

**P04** A crosswalk shall not be painted or marked yellow at any location other than as required or permitted in this section.
-/

/-!
## Choices made where the text is open

- "it appears that the facts and circumstances require special painting" (P02(b)) is left to a yes/no field; who decides it (the local authority or a court) is for a person.
- A crosswalk that is not an established marked crosswalk is treated as "prohibited" from yellow; the section does not say.
- If a school-contiguous crosswalk is also within 600 feet, it is "required" (P01 takes priority over P02's "may").
- Yellow marking at an intersection where another crosswalk is required yellow is read as required (P01 "as shall be all the marked pedestrian crosswalks at an intersection").
- P03's words are required on "each side of the street"; the model gives only one yes/no for all lanes leading to the crosswalk.
- The exception in P03 for controlled intersections is read as overriding the requirement even for school-contiguous crosswalks.
- A crosswalk that is not an established marked crosswalk (isMarkedCrosswalk false): the section does not say what status to give it.
- SLOW—SCHOOL XING for a crosswalk where yellow is only permitted or prohibited: the header says "assuming it is marked yellow", but whether the function should depend on the yellow status is not settled by the text.
-/

/-!
## Points a checker marked as unclear or missing

- slowSchoolXingRequired returns 0 at controlled intersections. P03 actually prohibits the words there; the code gives 'not required' without separating that from prohibited. It also returns 1 for crosswalks that are not yellow, but its docstring limits it to yellow crosswalks.
- treating a crosswalk that is not an established marked crosswalk as 'prohibited' is a fair reading of P04 ('any location other than as required or permitted').
-/

namespace CaliforniaLaw.VEH.S21368

/-- One marked pedestrian crosswalk (VEH 21368). -/
structure Case where
  /-- P01: the crosswalk is an established marked pedestrian crosswalk. -/
  isMarkedCrosswalk : Bool := true
  /-- P01: it is in a roadway contiguous to a school building or its grounds. -/
  contiguousToSchool : Bool := false
  /-- P01: it is at an intersection where another crosswalk is required to be yellow. -/
  atIntersectionWithRequiredYellow : Bool := false
  /-- P02: distance in feet from the nearest point of the crosswalk to a school building or grounds. -/
  feetToSchool : Nat := 0
  /-- P02(b): there are intervening crosswalks other than those contiguous to the school grounds. -/
  hasInterveningCrosswalks : Bool := false
  /-- P02(b): it appears that facts and circumstances require special marking for the protection and safety of persons attending the school. -/
  circumstancesRequireSpecialMarking : Bool := false
  /-- P03: the lane leads to a crosswalk at an intersection controlled by stop signs, traffic signals, or yield right-of-way signs. -/
  intersectionControlled : Bool := false
  deriving DecidableEq, Repr

/-- Yellow marking status (P01, P02, P04). -/
inductive YellowStatus where
  /-- Must be yellow. -/
  | required
  /-- May be yellow but need not be. -/
  | permitted
  /-- Must not be yellow. -/
  | prohibited
  deriving DecidableEq, Repr

/-- Answer 1: whether the crosswalk must, may, or must not be marked yellow. -/
-- P01: "Whenever a marked pedestrian crosswalk has been established in a roadway contiguous to
-- a school building or the grounds thereof, it shall be painted or marked in yellow as shall be
-- all the marked pedestrian crosswalks at an intersection in case any one of the crosswalks is
-- required to be marked in yellow."
-- P02: "Other established marked pedestrian crosswalks may be painted or marked in yellow if
-- either (a) the nearest point of the crosswalk is not more than 600 feet from a school building
-- or the grounds thereof, or (b) the nearest point ... is not more than 2,800 feet ..., there are
-- no intervening crosswalks other than those contiguous to the school grounds, and it appears
-- that the facts and circumstances require special painting ..."
-- P04: "A crosswalk shall not be painted or marked yellow at any location other than as required
-- or permitted in this section."
-- In (b) the "and" joins all three conditions; (a) and (b) are alternatives.
-- A crosswalk that is not an established marked crosswalk is treated as prohibited.
def yellowStatus (c : Case) : YellowStatus :=
  if !c.isMarkedCrosswalk then YellowStatus.prohibited
  else if c.contiguousToSchool || c.atIntersectionWithRequiredYellow then YellowStatus.required
  else if decide (c.feetToSchool ≤ 600)
      || (decide (c.feetToSchool ≤ 2800) && !c.hasInterveningCrosswalks
          && c.circumstancesRequireSpecialMarking) then YellowStatus.permitted
  else YellowStatus.prohibited

/-- Answer 2 (1 = "SLOW—SCHOOL XING" must be marked in the lanes leading to the crosswalk on each side, assuming it is marked yellow; 0 = not required) (P03). Does NOT cover whether it is yellow. -/
-- P03: "There shall be painted or marked in yellow on each side of the street in the lane or
-- lanes leading to all yellow marked crosswalks the following words, 'SLOW—SCHOOL XING,' except
-- that such words shall not be painted or marked in any lane leading to a crosswalk at an
-- intersection controlled by stop signs, traffic signals, or yield right-of-way signs."
def slowSchoolXingRequired (c : Case) : Nat :=
  if c.intersectionControlled then 0 else 1

#guard yellowStatus { contiguousToSchool := true } = YellowStatus.required
#guard yellowStatus { atIntersectionWithRequiredYellow := true } = YellowStatus.required
#guard yellowStatus { feetToSchool := 600 } = YellowStatus.permitted
#guard yellowStatus { feetToSchool := 601 } = YellowStatus.prohibited
#guard yellowStatus { feetToSchool := 601, circumstancesRequireSpecialMarking := true } = YellowStatus.permitted
#guard yellowStatus { feetToSchool := 2800, circumstancesRequireSpecialMarking := true } = YellowStatus.permitted
#guard yellowStatus { feetToSchool := 2801, circumstancesRequireSpecialMarking := true } = YellowStatus.prohibited
#guard yellowStatus { feetToSchool := 2800, circumstancesRequireSpecialMarking := true, hasInterveningCrosswalks := true } = YellowStatus.prohibited
#guard yellowStatus { feetToSchool := 2800 } = YellowStatus.prohibited
#guard yellowStatus { isMarkedCrosswalk := false } = YellowStatus.prohibited
#guard slowSchoolXingRequired {} = 1
#guard slowSchoolXingRequired { intersectionControlled := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- contiguous to school (P01): shall be yellow
#guard (decide (yellowStatus {contiguousToSchool := true} = YellowStatus.required))

-- intersection with required yellow, far away (P01): all crosswalks at the intersection
#guard (decide (yellowStatus {atIntersectionWithRequiredYellow := true, feetToSchool := 5000} = YellowStatus.required))

-- contiguous with far distance field (P01): P01 requires yellow regardless
#guard (decide (yellowStatus {contiguousToSchool := true, feetToSchool := 5000, hasInterveningCrosswalks := true} = YellowStatus.required))

-- exactly 600 feet (P02): not more than 600 feet
#guard (decide (yellowStatus {feetToSchool := 600} = YellowStatus.permitted))

-- 599 feet (P02): within 600 feet
#guard (decide (yellowStatus {feetToSchool := 599} = YellowStatus.permitted))

-- 601 feet, no (b) facts (P02 P04): over 600 and (b) not met
#guard (decide (yellowStatus {feetToSchool := 601} = YellowStatus.prohibited))

-- 601 feet with (b) facts (P02): (b) met
#guard (decide (yellowStatus {feetToSchool := 601, circumstancesRequireSpecialMarking := true} = YellowStatus.permitted))

-- 2800 feet with (b) facts (P02): not more than 2,800 feet
#guard (decide (yellowStatus {feetToSchool := 2800, circumstancesRequireSpecialMarking := true} = YellowStatus.permitted))

-- 2799 feet with (b) facts (P02): within 2,800
#guard (decide (yellowStatus {feetToSchool := 2799, circumstancesRequireSpecialMarking := true} = YellowStatus.permitted))

-- 2801 feet with (b) facts (P02 P04): over 2,800
#guard (decide (yellowStatus {feetToSchool := 2801, circumstancesRequireSpecialMarking := true} = YellowStatus.prohibited))

-- 2800 feet with intervening crosswalks (P02 P04): (b) needs no intervening crosswalks
#guard (decide (yellowStatus {feetToSchool := 2800, hasInterveningCrosswalks := true, circumstancesRequireSpecialMarking := true} = YellowStatus.prohibited))

-- 2800 feet without special circumstances (P02 P04): (b) needs circumstances
#guard (decide (yellowStatus {feetToSchool := 2800} = YellowStatus.prohibited))

-- 500 feet with intervening crosswalks (P02): (a) has no intervening-crosswalk condition
#guard (decide (yellowStatus {feetToSchool := 500, hasInterveningCrosswalks := true} = YellowStatus.permitted))

-- 5000 feet (P04): neither required nor permitted
#guard (decide (yellowStatus {feetToSchool := 5000, circumstancesRequireSpecialMarking := true} = YellowStatus.prohibited))

-- SLOW SCHOOL XING, contiguous, uncontrolled (P03): words required in lanes leading to yellow crosswalks
#guard (slowSchoolXingRequired {contiguousToSchool := true} == 1)

-- SLOW SCHOOL XING, contiguous, controlled intersection (P03): exception for stop signs, signals, yield signs
#guard (slowSchoolXingRequired {contiguousToSchool := true, intersectionControlled := true} == 0)

-- SLOW SCHOOL XING, intersection required yellow, controlled (P03): exception
#guard (slowSchoolXingRequired {atIntersectionWithRequiredYellow := true, intersectionControlled := true} == 0)

-- SLOW SCHOOL XING, intersection required yellow, uncontrolled (P03): yellow crosswalk, no exception
#guard (slowSchoolXingRequired {atIntersectionWithRequiredYellow := true} == 1)

end CaliforniaLaw.VEH.S21368
