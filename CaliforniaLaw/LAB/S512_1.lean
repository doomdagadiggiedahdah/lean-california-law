/-!
# Labor Code § 512.1

Status: **passed**

## The law

Stats. 2022, Ch. 845, Sec. 2 (SB 1334, 2021-22 session). In force from 2023-01-01.

**P01** (a) An employee directly employed by an employer shall be entitled to one unpaid 30-minute meal period on shifts over 5 hours and a second unpaid 30-minute meal period on shifts over 10 hours, as provided by Section 512.

**P02** (1) The employee may waive a meal period in accordance with subdivision (a) of Section 512 and paragraph (D) of Section 11 of Wage Order Number 4 or paragraph (D) of Section 11 of Wage Order Number 5 of the Industrial Welfare Commission.

**P03** (2) On-duty meal periods may be provided in accordance with paragraph (A) of Section 11 of Wage Order Number 4 or paragraph (A) of Section 11 of Wage
Order Number 5 of the Industrial Welfare Commission.

**P04** (b) An employee who is directly employed by an employer shall be entitled to a rest period based on the total hours worked daily at the rate of 10 minutes net rest time per 4 hours or major fraction thereof, as provided by Wage Order Number 4 and Wage Order Number 5 of the Industrial Welfare Commission.

**P05** (c) If an employer fails to provide to an employee a meal period or rest period in accordance with this section, the employer shall pay the employee one additional hour of pay
at the employee’s regular rate of compensation for each workday that the meal or rest period is not provided.

**P06** (d) This section does not apply to an employee directly employed by an employer who is covered by a valid collective bargaining agreement that provides for meal and rest periods, and, if the employee does not receive a meal or rest period as required by the agreement, includes a monetary remedy that, at a minimum, is equivalent to one additional hour of pay at the employee’s regular rate of compensation for each workday that the meal or rest period is
not provided.

**P07** (e) As used in this section:

**P08** (1) “Employee” means an employee who provides direct patient care or supports direct patient care in a general acute care hospital, clinic, or public health setting.

**P09** (2) “Employer” means the state, political subdivisions of the state, counties, municipalities, and the Regents of the University of California.

**P10** (3) “General acute care hospital” means a health facility as defined in subdivision (a) of Section 1250 of the Health and Safety Code.
-/

/-!
## Choices made where the text is open

- P04: "10 minutes net rest time per 4 hours or major fraction thereof": I read "major fraction" as more than half of 4 hours (over 120 leftover minutes). So 121 minutes gives 10 minutes, 361 gives 20. The text says wage orders 4 and 5 also apply but they are not in the file. Is that reading right?
- P01: "shifts over 5 hours" is tested on shiftMinutes > 300 and "over 10 hours" on > 600. I do not say whether the unpaid meal time counts inside the shift.
- P05: one hour of pay per workday, even if both a meal period and a rest period were missed. "for each workday that the meal or rest period is not provided" could also mean one hour for each.
- P02: waivers only reduce the required number of meal periods by one each. The conditions for a valid waiver (for example that the second can be waived only if the first was not) are in other sections, not in this file.
- P06: "covered by a valid CBA that provides for meal and rest periods, and ... includes a monetary remedy": I require all three flags (valid CBA, provides meal and rest, equivalent remedy) before the section stops applying.
- P05: the header has no field for whether a meal period was provided at the right time in the shift; only counts are compared.
- P02/P03: an employee waiver when the shift is only just over 5 hours is not limited here (the 6-hour limit is in Section 512, not in this file).
- Rest entitlement for short days (under 3.5 hours, e.g. 121-209 minutes): P04 says "as provided by Wage Order Number 4 and 5", which may bring in exceptions not in the section's words.
- Whether a missed meal and a missed rest period on the same day give one hour or two (P05 "one additional hour ... for each workday").
- Whether a first-meal waiver is valid on shifts over 6 hours, or second-meal waiver when first was waived (rules in Section 512, not in this section).
-/

/-!
## Points a checker marked as unclear or missing

- premiumHoursOwed caps the premium at 1 hour per workday, even when both a meal period and a rest period are missed. P05's 'for each workday that the meal or rest period is not provided' supports that reading, though a separate premium for each is also arguable.
- waiver validity under 512(a) and the wage orders is taken as an input flag (firstMealWaived, secondMealWaived) rather than computed.
-/

namespace CaliforniaLaw.LAB.S512_1

/-- One employee's workday (LAB 512.1). -/
structure Case where
  /-- P08: employee provides direct patient care or supports direct patient care in a general acute care hospital (Health & Safety Code 1250(a) facility), clinic, or public health setting. -/
  isCoveredEmployee : Bool := false
  /-- P01, P04: the employee is directly employed by the employer. -/
  directlyEmployed : Bool := false
  /-- P09: the employer is the state, a political subdivision of the state, a county, a municipality, or the Regents of the University of California. -/
  employerIsListedPublicEntity : Bool := false
  /-- P01: length of the workday shift, in minutes. -/
  shiftMinutes : Nat := 0
  /-- P04: total minutes worked in the day (used for rest periods). -/
  totalMinutesWorkedDaily : Nat := 0
  /-- P01: number of unpaid 30-minute meal periods actually provided that day. -/
  mealPeriodsProvided : Nat := 0
  /-- P02: the employee validly waived the first meal period under the cited wage order rules. -/
  firstMealWaived : Bool := false
  /-- P02: the employee validly waived the second meal period under the cited wage order rules. -/
  secondMealWaived : Bool := false
  /-- P03: number of valid on-duty meal periods provided that day (permitted under paragraph (A) of Section 11 of Wage Order 4 or 5); each counts as a meal period. -/
  onDutyMealPeriodsProvided : Nat := 0
  /-- P04: net rest time actually provided that day, in minutes. -/
  restMinutesProvided : Nat := 0
  /-- P06: the employee is covered by a valid collective bargaining agreement. -/
  hasValidCBA : Bool := false
  /-- P06: that agreement provides for meal and rest periods. -/
  cbaProvidesMealRest : Bool := false
  /-- P06: that agreement gives a monetary remedy at least equal to one additional hour of regular-rate pay per workday of missed meal or rest period. -/
  cbaHasEquivalentRemedy : Bool := false
  deriving DecidableEq, Repr

/-- Number of meal periods (unpaid, 30 minutes) the employee is entitled to for the shift (P01), ignoring waivers. 0 if the section does not apply to the employee (including the P06 CBA exclusion). -/
-- P01: "An employee directly employed by an employer shall be entitled to one unpaid 30-minute meal period on shifts over 5 hours and a second unpaid 30-minute meal period on shifts over 10 hours ..."
-- P06: "This section does not apply to an employee directly employed by an employer who is covered by a valid collective bargaining agreement that provides for meal and rest periods, and, if the employee does not receive a meal or rest period as required by the agreement, includes a monetary remedy ..."
-- P08/P09: definitions of "employee" and "employer".
-- Over 5 hours = more than 300 minutes; over 10 hours = more than 600 minutes.
def mealPeriodsEntitled (c : Case) : Nat :=
  if c.isCoveredEmployee && c.directlyEmployed && c.employerIsListedPublicEntity
      && !(c.hasValidCBA && c.cbaProvidesMealRest && c.cbaHasEquivalentRemedy) then
    (if c.shiftMinutes > 600 then 2 else if c.shiftMinutes > 300 then 1 else 0)
  else 0

/-- Helper: the section applies to this employee and employer (P08, P09, P01, P06). -/
def sectionApplies (c : Case) : Bool :=
  c.isCoveredEmployee && c.directlyEmployed && c.employerIsListedPublicEntity
    && !(c.hasValidCBA && c.cbaProvidesMealRest && c.cbaHasEquivalentRemedy)

/-- Minutes of net rest time the employee is entitled to for the day (P04: 10 minutes per 4 hours or major fraction thereof). 0 if the section does not apply. -/
-- P04: "...entitled to a rest period based on the total hours worked daily at the rate of 10 minutes net rest time per 4 hours or major fraction thereof ..."
-- Plain reading: a "major fraction" of 4 hours is more than half, i.e. more than 120 leftover minutes.
def restMinutesEntitled (c : Case) : Nat :=
  if sectionApplies c then
    10 * (c.totalMinutesWorkedDaily / 240 + (if c.totalMinutesWorkedDaily % 240 > 120 then 1 else 0))
  else 0

/-- Hours of additional pay owed for this workday under P05 (one hour at regular rate if a required meal or rest period was not provided, else 0). Does not cover the dollar amount or any other remedy. -/
-- P05: "If an employer fails to provide to an employee a meal period or rest period in accordance with this section, the employer shall pay the employee one additional hour of pay at the employee's regular rate of compensation for each workday that the meal or rest period is not provided."
-- P02: waivers lower the number of meal periods required. P03: on-duty meal periods count as meal periods.
-- One hour per workday, even if both a meal and a rest period were missed.
def premiumHoursOwed (c : Case) : Nat :=
  if sectionApplies c then
    let entitled := mealPeriodsEntitled c
    let waived := (if c.firstMealWaived && decide (entitled ≥ 1) then 1 else 0)
      + (if c.secondMealWaived && decide (entitled ≥ 2) then 1 else 0)
    let required := entitled - waived
    let provided := c.mealPeriodsProvided + c.onDutyMealPeriodsProvided
    if provided < required ∨ c.restMinutesProvided < restMinutesEntitled c then 1 else 0
  else 0

def tBase : Case :=
  { isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true,
    shiftMinutes := 400, totalMinutesWorkedDaily := 400, mealPeriodsProvided := 1, restMinutesProvided := 20 }

#guard mealPeriodsEntitled { tBase with shiftMinutes := 300 } = 0
#guard mealPeriodsEntitled { tBase with shiftMinutes := 301 } = 1
#guard mealPeriodsEntitled { tBase with shiftMinutes := 600 } = 1
#guard mealPeriodsEntitled { tBase with shiftMinutes := 601 } = 2
#guard mealPeriodsEntitled { tBase with isCoveredEmployee := false } = 0
#guard mealPeriodsEntitled { tBase with employerIsListedPublicEntity := false } = 0
#guard mealPeriodsEntitled { tBase with hasValidCBA := true, cbaProvidesMealRest := true, cbaHasEquivalentRemedy := true } = 0
#guard mealPeriodsEntitled { tBase with hasValidCBA := true, cbaProvidesMealRest := true, cbaHasEquivalentRemedy := false } = 1
#guard restMinutesEntitled { tBase with totalMinutesWorkedDaily := 120 } = 0
#guard restMinutesEntitled { tBase with totalMinutesWorkedDaily := 121 } = 10
#guard restMinutesEntitled { tBase with totalMinutesWorkedDaily := 240 } = 10
#guard restMinutesEntitled { tBase with totalMinutesWorkedDaily := 360 } = 10
#guard restMinutesEntitled { tBase with totalMinutesWorkedDaily := 361 } = 20
#guard restMinutesEntitled { tBase with totalMinutesWorkedDaily := 601 } = 30
#guard restMinutesEntitled { tBase with isCoveredEmployee := false } = 0
#guard premiumHoursOwed tBase = 0
#guard premiumHoursOwed { tBase with mealPeriodsProvided := 0 } = 1
#guard premiumHoursOwed { tBase with mealPeriodsProvided := 0, onDutyMealPeriodsProvided := 1 } = 0
#guard premiumHoursOwed { tBase with mealPeriodsProvided := 0, firstMealWaived := true } = 0
#guard premiumHoursOwed { tBase with restMinutesProvided := 19 } = 1
#guard premiumHoursOwed { tBase with mealPeriodsProvided := 0, restMinutesProvided := 0 } = 1
#guard premiumHoursOwed { tBase with mealPeriodsProvided := 0, isCoveredEmployee := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- shift exactly 5 hours (P01): not over 5 hours
#guard (mealPeriodsEntitled {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true, shiftMinutes := 300} == 0)

-- shift 5 hours 1 minute (P01): over 5 hours
#guard (mealPeriodsEntitled {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true, shiftMinutes := 301} == 1)

-- shift exactly 10 hours (P01): not over 10 hours
#guard (mealPeriodsEntitled {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true, shiftMinutes := 600} == 1)

-- shift 10 hours 1 minute (P01): over 10 hours
#guard (mealPeriodsEntitled {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true, shiftMinutes := 601} == 2)

-- not a covered employee (P08): section does not apply
#guard (mealPeriodsEntitled {isCoveredEmployee := false, directlyEmployed := true, employerIsListedPublicEntity := true, shiftMinutes := 480} == 0)

-- not directly employed (P01): must be directly employed
#guard (mealPeriodsEntitled {isCoveredEmployee := true, directlyEmployed := false, employerIsListedPublicEntity := true, shiftMinutes := 480} == 0)

-- private employer (P09): employer must be listed public entity
#guard (mealPeriodsEntitled {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := false, shiftMinutes := 480} == 0)

-- qualifying CBA excludes (P06): CBA exclusion
#guard (mealPeriodsEntitled {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true, shiftMinutes := 480, hasValidCBA := true, cbaProvidesMealRest := true, cbaHasEquivalentRemedy := true} == 0)

-- CBA lacking equivalent remedy (P06): exclusion needs equivalent remedy
#guard (mealPeriodsEntitled {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true, shiftMinutes := 480, hasValidCBA := true, cbaProvidesMealRest := true, cbaHasEquivalentRemedy := false} == 1)

-- CBA without meal/rest provision (P06): exclusion needs meal/rest provision
#guard (mealPeriodsEntitled {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true, shiftMinutes := 480, hasValidCBA := true, cbaProvidesMealRest := false, cbaHasEquivalentRemedy := true} == 1)

-- rest 4 hours (P04): one 4-hour unit
#guard (restMinutesEntitled {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true, totalMinutesWorkedDaily := 240} == 10)

-- rest 6 hours (P04): 2 extra hours is half, not major fraction
#guard (restMinutesEntitled {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true, totalMinutesWorkedDaily := 360} == 10)

-- rest 6 hours 1 minute (P04): major fraction of second 4 hours
#guard (restMinutesEntitled {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true, totalMinutesWorkedDaily := 361} == 20)

-- rest 8 hours (P04): two units
#guard (restMinutesEntitled {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true, totalMinutesWorkedDaily := 480} == 20)

-- rest 10 hours (P04): 2 extra hours not major fraction
#guard (restMinutesEntitled {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true, totalMinutesWorkedDaily := 600} == 20)

-- rest 10 hours 1 minute (P04): major fraction of third unit
#guard (restMinutesEntitled {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true, totalMinutesWorkedDaily := 601} == 30)

-- rest, CBA exclusion (P06): section does not apply
#guard (restMinutesEntitled {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true, totalMinutesWorkedDaily := 480, hasValidCBA := true, cbaProvidesMealRest := true, cbaHasEquivalentRemedy := true} == 0)

-- all provided, no premium (P05): everything provided
#guard (premiumHoursOwed {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true, shiftMinutes := 480, totalMinutesWorkedDaily := 480, mealPeriodsProvided := 1, restMinutesProvided := 20} == 0)

-- meal missed (P05): one hour for the workday
#guard (premiumHoursOwed {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true, shiftMinutes := 480, totalMinutesWorkedDaily := 480, mealPeriodsProvided := 0, restMinutesProvided := 20} == 1)

-- meal missed but waived (P02 P05): valid waiver
#guard (premiumHoursOwed {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true, shiftMinutes := 480, totalMinutesWorkedDaily := 480, mealPeriodsProvided := 0, firstMealWaived := true, restMinutesProvided := 20} == 0)

-- on-duty meal provided (P03 P05): on-duty meal counts
#guard (premiumHoursOwed {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true, shiftMinutes := 480, totalMinutesWorkedDaily := 480, mealPeriodsProvided := 0, onDutyMealPeriodsProvided := 1, restMinutesProvided := 20} == 0)

-- rest short (P04 P05): 20 minutes required, 10 given
#guard (premiumHoursOwed {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true, shiftMinutes := 480, totalMinutesWorkedDaily := 480, mealPeriodsProvided := 1, restMinutesProvided := 10} == 1)

-- 11-hour shift, one meal (P01 P05): second meal missed
#guard (premiumHoursOwed {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true, shiftMinutes := 660, totalMinutesWorkedDaily := 660, mealPeriodsProvided := 1, restMinutesProvided := 30} == 1)

-- 11-hour shift, second meal waived (P02 P05): second meal waived
#guard (premiumHoursOwed {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true, shiftMinutes := 660, totalMinutesWorkedDaily := 660, mealPeriodsProvided := 1, secondMealWaived := true, restMinutesProvided := 30} == 0)

-- CBA exclusion, nothing provided (P06): section does not apply
#guard (premiumHoursOwed {isCoveredEmployee := true, directlyEmployed := true, employerIsListedPublicEntity := true, shiftMinutes := 480, totalMinutesWorkedDaily := 480, hasValidCBA := true, cbaProvidesMealRest := true, cbaHasEquivalentRemedy := true} == 0)

end CaliforniaLaw.LAB.S512_1
