/-!
# Labor Code § 204.2

Status: **passed**

## The law

Stats. 1970, Ch. 1237. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** Salaries of executive, administrative, and professional employees of employers covered by the Fair Labor Standards Act, as set forth pursuant to Section 13(a)(1) of the Fair Labor Standards Act of 1938, as amended through March 1, 1969, (Title 29, Section 213(a)(1), United States Code) in Part 541 of Title 29 of the Code of Federal Regulations, as that part now reads, earned for labor performed in excess of 40 hours in a calendar week are due and payable on or before the 26th day of the calendar month immediately following the month in which such labor was performed.

**P02** However, when such employees are covered by a collective bargaining agreement that provides different pay arrangements, those arrangements will apply to the covered employees.
-/

/-!
## Choices made where the text is open

- A calendar week can fall in two months. The header has no field for which month the labor was performed in, so the rule always says day 26 of the next month. Header gap: a field for the month of the work (or the week's start and end dates) is missing.
- Does "labor performed in excess of 40 hours" mean strictly more than 40 hours? I used strictly more (over 2400 minutes).
- Does a collective bargaining agreement override only when the employee is otherwise covered by P01? I assumed yes: below 40 hours the result is "not covered" even with an agreement.
- Whether the employee counts as executive, administrative or professional under the old federal rules is left to the header flag.
- Covered employee with a CBA providing different pay arrangements who worked 40 hours or less: underCBA or notCovered both readable.
-/

namespace CaliforniaLaw.LAB.S204_2

/-- Facts about one salaried employee's work in one calendar week. -/
structure Case where
  /-- P01: the employer is covered by the Fair Labor Standards Act. -/
  employerCoveredByFLSA : Bool := false
  /-- P01: the employee is an executive, administrative or professional employee as set out in Part 541 of 29 CFR (as it read when this section was enacted). -/
  isExecAdminProfessional : Bool := false
  /-- P01: hours worked in the calendar week, in minutes. -/
  weeklyMinutesWorked : Nat := 0
  /-- P02: the employee is covered by a collective bargaining agreement that provides different pay arrangements. -/
  cbaWithDifferentPayArrangements : Bool := false
  deriving DecidableEq, Repr

/-- When salary earned for work over 40 hours in a week is due. -/
inductive Due where
  /-- This section does not apply. -/
  | notCovered
  /-- The collective bargaining agreement's pay arrangements apply (P02). -/
  | underCBA
  /-- Due on or before this day of the calendar month following the month the labor was performed (P01). -/
  | byDayOfNextMonth (day : Nat)
  deriving DecidableEq, Repr

/- P01 "Salaries of executive, administrative, and professional employees of employers covered by the
Fair Labor Standards Act ... earned for labor performed in excess of 40 hours in a calendar week are due
and payable on or before the 26th day of the calendar month immediately following the month in which
such labor was performed." Over 40 hours means more than 2400 minutes.
P02 "However, when such employees are covered by a collective bargaining agreement that provides
different pay arrangements, those arrangements will apply to the covered employees." -/
/-- When the salary for the hours over 40 in the week is due. It does not cover pay for the first 40 hours or overtime rates. -/
def dueDate (c : Case) : Due :=
  if c.employerCoveredByFLSA && c.isExecAdminProfessional && decide (c.weeklyMinutesWorked > 2400) then
    if c.cbaWithDifferentPayArrangements then Due.underCBA else Due.byDayOfNextMonth 26
  else Due.notCovered

-- Tests
#guard dueDate { employerCoveredByFLSA := true, isExecAdminProfessional := true, weeklyMinutesWorked := 2401 } == Due.byDayOfNextMonth 26
#guard dueDate { employerCoveredByFLSA := true, isExecAdminProfessional := true, weeklyMinutesWorked := 2400 } == Due.notCovered
#guard dueDate { employerCoveredByFLSA := true, isExecAdminProfessional := true, weeklyMinutesWorked := 2399 } == Due.notCovered
#guard dueDate { employerCoveredByFLSA := false, isExecAdminProfessional := true, weeklyMinutesWorked := 3000 } == Due.notCovered
#guard dueDate { employerCoveredByFLSA := true, isExecAdminProfessional := false, weeklyMinutesWorked := 3000 } == Due.notCovered
#guard dueDate { employerCoveredByFLSA := true, isExecAdminProfessional := true, weeklyMinutesWorked := 3000, cbaWithDifferentPayArrangements := true } == Due.underCBA
#guard dueDate { employerCoveredByFLSA := true, isExecAdminProfessional := true, weeklyMinutesWorked := 2400, cbaWithDifferentPayArrangements := true } == Due.notCovered
#guard dueDate { cbaWithDifferentPayArrangements := true, weeklyMinutesWorked := 3000 } == Due.notCovered
#guard dueDate {} == Due.notCovered

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 41 hours, covered (P01): over 40 hours: due by the 26th of next month
#guard (decide (dueDate {employerCoveredByFLSA := true, isExecAdminProfessional := true, weeklyMinutesWorked := 2460} = Due.byDayOfNextMonth 26))

-- 40 hours 1 minute (P01): one minute over 40 hours
#guard (decide (dueDate {employerCoveredByFLSA := true, isExecAdminProfessional := true, weeklyMinutesWorked := 2401} = Due.byDayOfNextMonth 26))

-- exactly 40 hours (P01): no labor in excess of 40 hours
#guard (decide (dueDate {employerCoveredByFLSA := true, isExecAdminProfessional := true, weeklyMinutesWorked := 2400} = Due.notCovered))

-- 39 hours 59 minutes (P01): under 40 hours
#guard (decide (dueDate {employerCoveredByFLSA := true, isExecAdminProfessional := true, weeklyMinutesWorked := 2399} = Due.notCovered))

-- 60 hours (P01): over 40 hours
#guard (decide (dueDate {employerCoveredByFLSA := true, isExecAdminProfessional := true, weeklyMinutesWorked := 3600} = Due.byDayOfNextMonth 26))

-- employer not FLSA covered (P01): only FLSA-covered employers
#guard (decide (dueDate {employerCoveredByFLSA := false, isExecAdminProfessional := true, weeklyMinutesWorked := 3000} = Due.notCovered))

-- not exec/admin/prof (P01): only exempt categories
#guard (decide (dueDate {employerCoveredByFLSA := true, isExecAdminProfessional := false, weeklyMinutesWorked := 3000} = Due.notCovered))

-- CBA, over 40, covered (P01 P02): CBA arrangements apply
#guard (decide (dueDate {employerCoveredByFLSA := true, isExecAdminProfessional := true, weeklyMinutesWorked := 3000, cbaWithDifferentPayArrangements := true} = Due.underCBA))

-- CBA, 40h 1min (P01 P02): CBA arrangements apply
#guard (decide (dueDate {employerCoveredByFLSA := true, isExecAdminProfessional := true, weeklyMinutesWorked := 2401, cbaWithDifferentPayArrangements := true} = Due.underCBA))

-- CBA but employer not covered (P01 P02): P02 refers to 'such employees' of P01
#guard (decide (dueDate {employerCoveredByFLSA := false, isExecAdminProfessional := true, weeklyMinutesWorked := 3000, cbaWithDifferentPayArrangements := true} = Due.notCovered))

-- CBA but not exempt category (P01 P02): not 'such employees'
#guard (decide (dueDate {employerCoveredByFLSA := true, isExecAdminProfessional := false, weeklyMinutesWorked := 3000, cbaWithDifferentPayArrangements := true} = Due.notCovered))

-- default case (P01): nothing applies
#guard (decide (dueDate {} = Due.notCovered))

-- not day 25 (P01): day is the 26th
#guard (dueDate {employerCoveredByFLSA := true, isExecAdminProfessional := true, weeklyMinutesWorked := 2500} != Due.byDayOfNextMonth 25)

end CaliforniaLaw.LAB.S204_2
