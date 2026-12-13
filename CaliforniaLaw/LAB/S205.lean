/-!
# Labor Code § 205

Status: **passed**

## The law

Stats. 1976, Ch. 1041. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** In agricultural, viticultural, and horticultural pursuits, in stock or poultry raising, and in household domestic service, when the employees in such employments are boarded and lodged by the employer, the wages due any employee remaining in such employment shall become due and payable once in each calendar month on a day designated in advance by the employer as the regular payday.

**P02** No two successive paydays shall be more than 31 days apart, and the payment shall include all wages up to the regular payday.

**P03** Notwithstanding the provisions of this section, wages of workers employed by a farm labor contractor shall be paid on payroll periods at least once every week on a business day designated in advance by the farm labor contractor.

**P04** Payment on such payday shall include all wages earned up to and including the fourth day before such payday.
-/

/-!
## Choices made where the text is open

- "Once in each calendar month" is read as exactly one regular payday in each month listed (each entry must equal 1).
- "At least once every week" for farm labor contractor workers is read as every gap between paydays being at most 7 days.
- The farm labor contractor rule is taken to override the monthly rule for any worker employed by a contractor, even if boarded and lodged ("notwithstanding").
- The business-day requirement is applied only to farm labor contractor paydays; the monthly rule does not mention business days.
- "Regular payday designated in advance" is checked as a single flag; how far in advance is not stated.
- "Fourth day before such payday" inclusive is read as wages through payday minus 4 days.
- The header has no field for whether a monthly employee is actually paid all wages up to the payday, so P02's "payment shall include all wages up to the regular payday" is not checked (header may be missing such a fact).
- A boarded/lodged covered employee paid more than once in a calendar month (e.g. twice a month, gaps of 15 days): "once in each calendar month" may mean exactly once or at least once.
- An empty schedule (no paydays or gaps listed) for a covered or farm-labor-contractor employee.
-/

/-!
## Points a checker marked as unclear or missing

- P04 ('such payday ... up to and including the fourth day before') follows P03. The code attaches it only to farm labor contractor paydays and returns 0 for the monthly boarded/lodged payday, consistent with P02's 'all wages up to the regular payday'. Reading 'such payday' as the regular monthly payday of P01/P02 would give 4 for boarded/lodged employees. The code's choice avoids conflicting with P02 and is a fair reading.
- P03 applies to 'workers employed by a farm labor contractor' with no limit to the P01 pursuits. The code applies the weekly rule to every FLC worker, which is a fair reading of 'notwithstanding'.
-/

namespace CaliforniaLaw.LAB.S205

/-- Facts about an employee's payday schedule (LAB 205). -/
structure Case where
  /-- Employee works in agriculture, viticulture, horticulture, stock or poultry raising, or household domestic service, and is boarded and lodged by the employer (P01). -/
  boardedLodgedCoveredEmployee : Bool := false
  /-- Employee is employed by a farm labor contractor (P03). -/
  employedByFarmLaborContractor : Bool := false
  /-- Days between each pair of successive regular paydays, in order (P02, P03). -/
  gapsBetweenPaydays : List Nat := []
  /-- Number of regular paydays in each calendar month, one entry per month (P01). -/
  paydaysPerMonth : List Nat := []
  /-- Regular payday was designated in advance by the employer or contractor (P01, P03). -/
  designatedInAdvance : Bool := true
  /-- The regular payday is a business day (P03). -/
  paydayIsBusinessDay : Bool := true
  deriving DecidableEq, Repr

/-- Does the payday schedule comply with this section? true = yes. For farm labor contractor employees: at least weekly (every gap at most 7 days), business day, designated in advance. For boarded/lodged covered employees: once per calendar month, designated in advance, no gap over 31 days. Other employees: not covered, true. -/
-- "wages due any employee remaining in such employment shall become due and payable once in each
-- calendar month on a day designated in advance by the employer as the regular payday. No two
-- successive paydays shall be more than 31 days apart ... Notwithstanding the provisions of this
-- section, wages of workers employed by a farm labor contractor shall be paid on payroll periods at
-- least once every week on a business day designated in advance by the farm labor contractor."
-- The farm labor contractor rule overrides the monthly rule ("notwithstanding"), even if the
-- worker is also boarded and lodged.
def scheduleComplies (c : Case) : Bool :=
  if c.employedByFarmLaborContractor then
    c.designatedInAdvance && c.paydayIsBusinessDay
      && c.gapsBetweenPaydays.all (fun g => decide (g ≤ 7))
  else if c.boardedLodgedCoveredEmployee then
    c.designatedInAdvance
      && c.paydaysPerMonth.all (fun n => decide (n = 1))
      && c.gapsBetweenPaydays.all (fun g => decide (g ≤ 31))
  else true

/-- For farm labor contractor employees, number of days before payday through which wages earned must be included (P04: 4, inclusive). For other employees, 0 (monthly payment includes all wages up to the payday itself). -/
-- "Payment on such payday shall include all wages earned up to and including the fourth day before such payday."
def wagesIncludedDaysBeforePayday (c : Case) : Nat :=
  if c.employedByFarmLaborContractor then 4 else 0

#guard scheduleComplies {}
#guard scheduleComplies { employedByFarmLaborContractor := true, gapsBetweenPaydays := [7, 7, 7] }
#guard !(scheduleComplies { employedByFarmLaborContractor := true, gapsBetweenPaydays := [7, 8] })
#guard !(scheduleComplies { employedByFarmLaborContractor := true, gapsBetweenPaydays := [7], paydayIsBusinessDay := false })
#guard !(scheduleComplies { employedByFarmLaborContractor := true, gapsBetweenPaydays := [7], designatedInAdvance := false })
#guard scheduleComplies { boardedLodgedCoveredEmployee := true, gapsBetweenPaydays := [31, 30], paydaysPerMonth := [1, 1, 1] }
#guard !(scheduleComplies { boardedLodgedCoveredEmployee := true, gapsBetweenPaydays := [32], paydaysPerMonth := [1, 1] })
#guard !(scheduleComplies { boardedLodgedCoveredEmployee := true, gapsBetweenPaydays := [31], paydaysPerMonth := [1, 0] })
#guard !(scheduleComplies { boardedLodgedCoveredEmployee := true, paydaysPerMonth := [2] })
#guard !(scheduleComplies { boardedLodgedCoveredEmployee := true, designatedInAdvance := false })
#guard scheduleComplies { boardedLodgedCoveredEmployee := true, employedByFarmLaborContractor := true, gapsBetweenPaydays := [7], paydaysPerMonth := [4] }
#guard wagesIncludedDaysBeforePayday { employedByFarmLaborContractor := true } == 4
#guard wagesIncludedDaysBeforePayday {} == 0
#guard wagesIncludedDaysBeforePayday { boardedLodgedCoveredEmployee := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- covered, monthly, gaps 31 (P01 P02): once a month, no gap over 31
#guard (scheduleComplies {boardedLodgedCoveredEmployee := true, gapsBetweenPaydays := [31, 30], paydaysPerMonth := [1, 1, 1]} == true)

-- covered, gap 32 (P02): more than 31 days apart
#guard (scheduleComplies {boardedLodgedCoveredEmployee := true, gapsBetweenPaydays := [32], paydaysPerMonth := [1, 1]} == false)

-- covered, gap 30 (P02): under 31
#guard (scheduleComplies {boardedLodgedCoveredEmployee := true, gapsBetweenPaydays := [30], paydaysPerMonth := [1, 1]} == true)

-- covered, month without payday (P01): must be paid once in each calendar month
#guard (scheduleComplies {boardedLodgedCoveredEmployee := true, gapsBetweenPaydays := [29], paydaysPerMonth := [1, 0, 1]} == false)

-- covered, not designated in advance (P01): payday must be designated in advance
#guard (scheduleComplies {boardedLodgedCoveredEmployee := true, gapsBetweenPaydays := [30], paydaysPerMonth := [1, 1], designatedInAdvance := false} == false)

-- covered, payday not business day (P01 P02): business-day rule is only for farm labor contractors
#guard (scheduleComplies {boardedLodgedCoveredEmployee := true, gapsBetweenPaydays := [30], paydaysPerMonth := [1, 1], paydayIsBusinessDay := false} == true)

-- FLC weekly (P03): at least once every week
#guard (scheduleComplies {employedByFarmLaborContractor := true, gapsBetweenPaydays := [7, 7, 7]} == true)

-- FLC gap 8 (P03): more than a week
#guard (scheduleComplies {employedByFarmLaborContractor := true, gapsBetweenPaydays := [7, 8]} == false)

-- FLC gap 6 (P03): within a week
#guard (scheduleComplies {employedByFarmLaborContractor := true, gapsBetweenPaydays := [6, 7]} == true)

-- FLC not business day (P03): must be a business day
#guard (scheduleComplies {employedByFarmLaborContractor := true, gapsBetweenPaydays := [7], paydayIsBusinessDay := false} == false)

-- FLC not designated (P03): designated in advance by contractor
#guard (scheduleComplies {employedByFarmLaborContractor := true, gapsBetweenPaydays := [7], designatedInAdvance := false} == false)

-- FLC and boarded, monthly only (P01 P03): notwithstanding: weekly rule governs FLC workers
#guard (scheduleComplies {boardedLodgedCoveredEmployee := true, employedByFarmLaborContractor := true, gapsBetweenPaydays := [30], paydaysPerMonth := [1, 1]} == false)

-- FLC and boarded, weekly (P01 P03): notwithstanding monthly rule, weekly pay complies
#guard (scheduleComplies {boardedLodgedCoveredEmployee := true, employedByFarmLaborContractor := true, gapsBetweenPaydays := [7, 7, 7], paydaysPerMonth := [4, 4]} == true)

-- not covered (P01): section does not cover other employees
#guard (scheduleComplies {gapsBetweenPaydays := [60], paydaysPerMonth := [0, 1], designatedInAdvance := false} == true)

-- FLC include 4 days (P04): up to and including fourth day before payday
#guard (wagesIncludedDaysBeforePayday {employedByFarmLaborContractor := true} == 4)

-- FLC and boarded include 4 days (P03 P04): FLC rule governs
#guard (wagesIncludedDaysBeforePayday {employedByFarmLaborContractor := true, boardedLodgedCoveredEmployee := true} == 4)

-- covered monthly include up to payday (P02): all wages up to the regular payday
#guard (wagesIncludedDaysBeforePayday {boardedLodgedCoveredEmployee := true} == 0)

-- other employee 0 (P01): header: other employees 0
#guard (wagesIncludedDaysBeforePayday {} == 0)

end CaliforniaLaw.LAB.S205
