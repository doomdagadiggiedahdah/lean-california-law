/-!
# Labor Code § 886

Status: **passed**

## The law

Added November 6, 2018, by initiative Proposition 11, Sec. 1. Effective December 19, 2018.. In force from 2018-12-19.

**P01** Staffing for Meal Periods.

**P02** (a) (1) An emergency ambulance provider shall not require an emergency ambulance employee to take a meal period during the first or last hour of a work shift and must allow an emergency ambulance employee to space multiple meal periods during a work shift at least two hours apart.

**P03** (2) An emergency ambulance provider shall manage staffing at levels sufficient to provide enough inactivity in a work shift for emergency ambulance employees to meet the requirements of this subdivision.

**P04** (b) Any meal period that does not comply with paragraph (1) of subdivision (a) shall not be counted towards the
meal periods an employee is entitled to during his or her work shift.
-/

/-!
## Choices made where the text is open

- "Previous meal period" for the two-hour gap is taken as the previous one in the list, whether or not that one counted.
- The two-hour gap is measured from the end of one meal period to the start of the next, as the header says; the text ("space ... at least two hours apart") could also mean start to start.
- A meal period "during" the first or last hour is read as one that starts before minute 60 or ends after the last 60 minutes of the shift (touching the boundary exactly is allowed).
- P03 (the staffing duty) has no fact in the header and is not modelled.
- Paragraph (b) refers only to paragraph (1) of (a); the staffing duty in (2) has no effect on counting.
- A provider-imposed meal that begins exactly at minute 60 or ends exactly at the start of the last hour: whether it is "during" the first or last hour when it only touches the boundary is not settled by the words.
- Whether a provider-imposed meal that does not count still serves as the "previous" meal from which the two-hour spacing of the next meal is measured.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'at least two hours apart' is measured from the end of one meal to the start of the next; measuring start-to-start is another possible reading.
- P03 staffing sufficiency and the number of meal periods owed are not modelled.
-/

namespace CaliforniaLaw.LAB.S886

/-- One meal period taken during a shift (P02). -/
structure MealPeriod where
  /-- Minutes after shift start at which the meal period begins (P02). -/
  startMin : Nat := 0
  /-- Minutes after shift start at which the meal period ends (P02). -/
  endMin : Nat := 0
  /-- P02: the timing of this meal period was imposed by the provider: the provider required the employee to take it then (in the first or last hour) or did not allow the employee to space it at least two hours from the previous meal period. False if the employee chose the timing freely. -/
  timingImposedByProvider : Bool := false
  deriving DecidableEq, Repr

/-- Facts about one emergency ambulance employee's work shift (LAB 886). -/
structure Case where
  /-- P02: the employer is an emergency ambulance provider and the worker is an emergency ambulance employee. -/
  coveredEmployment : Bool := true
  /-- P02: length of the work shift in minutes. -/
  shiftLengthMinutes : Nat := 0
  /-- P02, P04: the meal periods in the shift, in time order. -/
  mealPeriods : List MealPeriod := []
  deriving DecidableEq, Repr

/- Helper: counts meal periods that comply, walking the list and remembering the end of the
   previous meal period. A non-complying period is one whose timing was imposed by the provider
   and that starts in the first 60 minutes, ends in the last 60 minutes, or starts less than 120
   minutes after the previous meal period ended. -/
def mealCounts (shift : Nat) (prevEnd : Option Nat) : List MealPeriod → Nat
  | [] => 0
  | m :: rest =>
    let inFirstHour := m.startMin < 60
    let inLastHour := m.endMin > shift - 60
    let tooClose :=
      match prevEnd with
      | none => false
      | some e => m.startMin < e + 120
    let bad := m.timingImposedByProvider && (inFirstHour || inLastHour || tooClose)
    (if bad then 0 else 1) + mealCounts shift (some m.endMin) rest

/-- Number of the listed meal periods that count towards the meal periods the employee is entitled to (P04). A meal period does not count if `timingImposedByProvider` is true and either it overlaps the first 60 minutes or the last 60 minutes of the shift, or it starts less than 120 minutes after the end of the previous meal period in the list (gap measured from end of one meal to start of the next). Every other meal period counts, as do all if coveredEmployment is false. Does NOT cover whether staffing was sufficient (P03) or how many meal periods are owed. -/
/- P02: "shall not require an emergency ambulance employee to take a meal period during the first
   or last hour of a work shift and must allow an emergency ambulance employee to space multiple
   meal periods during a work shift at least two hours apart."
   P04: "Any meal period that does not comply with paragraph (1) of subdivision (a) shall not be
   counted towards the meal periods an employee is entitled to". -/
def countedMealPeriods (c : Case) : Nat :=
  if c.coveredEmployment then mealCounts c.shiftLengthMinutes none c.mealPeriods
  else c.mealPeriods.length

#guard countedMealPeriods {} = 0
#guard countedMealPeriods { shiftLengthMinutes := 480, mealPeriods := [{ startMin := 240, endMin := 270, timingImposedByProvider := true }] } = 1
#guard countedMealPeriods { shiftLengthMinutes := 480, mealPeriods := [{ startMin := 59, endMin := 89, timingImposedByProvider := true }] } = 0
#guard countedMealPeriods { shiftLengthMinutes := 480, mealPeriods := [{ startMin := 60, endMin := 90, timingImposedByProvider := true }] } = 1
#guard countedMealPeriods { shiftLengthMinutes := 480, mealPeriods := [{ startMin := 390, endMin := 420, timingImposedByProvider := true }] } = 1
#guard countedMealPeriods { shiftLengthMinutes := 480, mealPeriods := [{ startMin := 391, endMin := 421, timingImposedByProvider := true }] } = 0
#guard countedMealPeriods { shiftLengthMinutes := 480, mealPeriods := [{ startMin := 10, endMin := 40 }] } = 1
#guard countedMealPeriods { shiftLengthMinutes := 480, mealPeriods := [{ startMin := 120, endMin := 150 }, { startMin := 269, endMin := 300, timingImposedByProvider := true }] } = 1
#guard countedMealPeriods { shiftLengthMinutes := 480, mealPeriods := [{ startMin := 120, endMin := 150 }, { startMin := 270, endMin := 300, timingImposedByProvider := true }] } = 2
#guard countedMealPeriods { shiftLengthMinutes := 480, mealPeriods := [{ startMin := 120, endMin := 150 }, { startMin := 200, endMin := 230 }] } = 2
#guard countedMealPeriods { coveredEmployment := false, shiftLengthMinutes := 480, mealPeriods := [{ startMin := 10, endMin := 40, timingImposedByProvider := true }] } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no meals (P04): nothing listed
#guard (countedMealPeriods {shiftLengthMinutes := 600} == 0)

-- imposed meal in first hour (P02 P04): required during first hour, not counted
#guard (countedMealPeriods {shiftLengthMinutes := 600, mealPeriods := [{startMin := 30, endMin := 60, timingImposedByProvider := true}]} == 0)

-- imposed meal starting minute 59 (P02 P04): overlaps first hour
#guard (countedMealPeriods {shiftLengthMinutes := 600, mealPeriods := [{startMin := 59, endMin := 89, timingImposedByProvider := true}]} == 0)

-- imposed meal starting minute 61 (P02 P04): after first hour
#guard (countedMealPeriods {shiftLengthMinutes := 600, mealPeriods := [{startMin := 61, endMin := 91, timingImposedByProvider := true}]} == 1)

-- imposed meal in last hour (P02 P04): required during last hour
#guard (countedMealPeriods {shiftLengthMinutes := 600, mealPeriods := [{startMin := 550, endMin := 580, timingImposedByProvider := true}]} == 0)

-- imposed meal ending minute 541 of 600 (P02 P04): overlaps last hour
#guard (countedMealPeriods {shiftLengthMinutes := 600, mealPeriods := [{startMin := 511, endMin := 541, timingImposedByProvider := true}]} == 0)

-- imposed meal ending minute 539 of 600 (P02 P04): before last hour
#guard (countedMealPeriods {shiftLengthMinutes := 600, mealPeriods := [{startMin := 509, endMin := 539, timingImposedByProvider := true}]} == 1)

-- employee-chosen meal in first hour (P02 P04): provider did not require it
#guard (countedMealPeriods {shiftLengthMinutes := 600, mealPeriods := [{startMin := 10, endMin := 40, timingImposedByProvider := false}]} == 1)

-- two imposed meals 120 minutes apart (P02 P04): exactly two hours apart
#guard (countedMealPeriods {shiftLengthMinutes := 600, mealPeriods := [{startMin := 120, endMin := 150, timingImposedByProvider := true}, {startMin := 270, endMin := 300, timingImposedByProvider := true}]} == 2)

-- two imposed meals 119 minutes apart (P02 P04): less than two hours
#guard (countedMealPeriods {shiftLengthMinutes := 600, mealPeriods := [{startMin := 120, endMin := 150, timingImposedByProvider := true}, {startMin := 269, endMin := 299, timingImposedByProvider := true}]} == 1)

-- two imposed meals 121 minutes apart (P02 P04): more than two hours
#guard (countedMealPeriods {shiftLengthMinutes := 600, mealPeriods := [{startMin := 120, endMin := 150, timingImposedByProvider := true}, {startMin := 271, endMin := 301, timingImposedByProvider := true}]} == 2)

-- close meals employee-chosen (P02 P04): provider did not impose spacing
#guard (countedMealPeriods {shiftLengthMinutes := 600, mealPeriods := [{startMin := 120, endMin := 150}, {startMin := 180, endMin := 210}]} == 2)

-- not covered employment (P02): section applies only to ambulance providers and employees
#guard (countedMealPeriods {coveredEmployment := false, shiftLengthMinutes := 600, mealPeriods := [{startMin := 0, endMin := 30, timingImposedByProvider := true}]} == 1)

-- three meals, middle too close (P02 P04): second gap 50, third gap 170
#guard (countedMealPeriods {shiftLengthMinutes := 720, mealPeriods := [{startMin := 120, endMin := 150, timingImposedByProvider := true}, {startMin := 200, endMin := 230, timingImposedByProvider := true}, {startMin := 400, endMin := 430, timingImposedByProvider := true}]} == 2)

end CaliforniaLaw.LAB.S886
