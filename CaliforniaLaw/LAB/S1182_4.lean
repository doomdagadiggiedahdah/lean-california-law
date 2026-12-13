/-!
# Labor Code § 1182.4

Status: **passed**

## The law

Stats. 1980, Ch. 379. In force from between 1980-01-01 and 1982-01-01 (exact day not in files).

**P01** (a) No student employee, camp counselor, or program counselor of an organized camp shall be subject to a minimum wage or maximum hour order of the commission if the student employee, camp counselor, or program counselor receives a weekly salary of at least 85 percent of the minimum wage for a 40-hour week, regardless of the number of hours per week the student employee, camp counselor, or program counselor might work at the organized camp.

**P02** If the student employee, camp counselor, or program counselor works less than 40 hours per week, the student employee, camp counselor, or program counselor shall be paid at least 85 percent of the minimum hourly wage for each hour worked.

**P03** (b) An organized camp may deduct the value of meals and lodging from the salary of a student employee, camp counselor, or program counselor pursuant to appropriate orders of the commission.

**P04** (c) As used in this section, “organized camp” means an organized camp, as defined in Section 18897 of the Health and Safety Code, which meets the standards of the American Camping Association.
-/

/-!
## Choices made where the text is open

- Does "of an organized camp" apply to student employees too, or only to program counselors? I applied it to all three roles.
- Is the 85 percent test applied to the salary before the meals and lodging deduction (what I used), or after it?
- Under 40 hours, how should the 85 percent hourly pay be rounded to cents? I rounded up.
- "Under 40 hours" is measured in minutes; exactly 40 hours (2400 minutes) uses the weekly salary rule. Both rules give the same amount at 40 hours.
- The text says nothing about weeks over 40 hours beyond "regardless of the number of hours"; I used the 40-hour amount.
- Header gap: no field says whether the commission order actually allows the deduction.
- Whether a worker under 40 hours paid at least 85% of the hourly minimum for each hour, but less than 85% of the 40-hour amount (e.g. 30 hours paid 25500 to 33999 at a 1000-cent wage), is exempt: P01 conditions the exemption on the 40-hour amount, while P02 sets a per-hour pay floor.
- How to round when minutes worked are not whole hours, or 85% of the wage is not a whole number of cents.
- Whether the meals and lodging deduction (P03) lowers the salary counted toward the threshold.
-/

/-!
## Points a checker marked as unclear or missing

- P01 conditions the exemption on a weekly salary of at least 85% of minimum wage for a 40-hour week 'regardless of the number of hours'. P02 may be either a prorated alternative for weeks under 40 hours or only a pay floor. The code treats it as the exemption threshold for weeks under 40 hours, which is a fair reconciliation.
- The salary is compared before the meals-and-lodging deduction (P03). The text does not say which figure P01 compares.
- Rounding the prorated amount up to the next cent is a fair way to apply 'at least'.
-/

namespace CaliforniaLaw.LAB.S1182_4

/-- The worker's role (P01). -/
inductive Role where
  /-- Student employee. -/
  | studentEmployee
  /-- Camp counselor. -/
  | campCounselor
  /-- Program counselor of an organized camp. -/
  | programCounselor
  /-- Any other worker. -/
  | other
  deriving DecidableEq, Repr

/-- One worker for one week. Money in cents, time in minutes. -/
structure Case where
  /-- The worker's role (P01). -/
  role : Role := Role.other
  /-- The camp is an organized camp as defined in Health & Safety Code 18897 (P04). -/
  isOrganizedCampPerHSC18897 : Bool := false
  /-- The camp meets the standards of the American Camping Association (P04). -/
  meetsACAStandards : Bool := false
  /-- State minimum hourly wage in cents (P01, P02). -/
  minimumHourlyWageCents : Nat := 0
  /-- Minutes the worker worked that week at the camp (P01, P02). -/
  minutesWorkedPerWeek : Nat := 0
  /-- Weekly salary actually received in cents, before any meals and lodging deduction (P01). -/
  weeklySalaryCents : Nat := 0
  /-- Value of meals and lodging deducted from the salary, in cents, as allowed by commission orders (P03). -/
  mealsLodgingDeductionCents : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: the worker is one of the three roles, at an organized camp per HSC 18897 that meets American Camping Association standards. -/
-- "(c) 'organized camp' means an organized camp, as defined in Section 18897 of the Health and
-- Safety Code, which meets the standards of the American Camping Association."
-- Reading: "of an organized camp" applies to all three roles (see the open points above).
def coveredWorker (c : Case) : Bool :=
  c.role != Role.other && c.isOrganizedCampPerHSC18897 && c.meetsACAStandards

/-- Minimum weekly pay in cents that exempts the worker from minimum wage and maximum hour orders: 85 percent of minimum wage times 40 hours if working 40 or more hours, or 85 percent of the hourly minimum for each hour worked if under 40 (P01, P02). Returns none if the worker is not a covered role at a qualifying organized camp. Does NOT decide whether the deduction is allowed. -/
-- "receives a weekly salary of at least 85 percent of the minimum wage for a 40-hour week,
-- regardless of the number of hours per week ... If [the worker] works less than 40 hours per
-- week, [the worker] shall be paid at least 85 percent of the minimum hourly wage for each hour
-- worked."
-- 40 hours or more: 85 * 40 / 100 = 34 times the hourly wage. Under 40 hours: 85% of the hourly
-- wage times minutes / 60, rounded UP to the next cent so "at least" is met.
def requiredPayCents (c : Case) : Option Nat :=
  if coveredWorker c then
    if c.minutesWorkedPerWeek ≥ 2400 then
      some (34 * c.minimumHourlyWageCents)
    else
      some ((85 * c.minimumHourlyWageCents * c.minutesWorkedPerWeek + 5999) / 6000)
  else none

/-- Whether the worker is exempt from minimum wage and maximum hour orders of the commission (P01). -/
-- "No student employee, camp counselor, or program counselor of an organized camp shall be
-- subject to a minimum wage or maximum hour order of the commission if [the worker] receives ..."
-- The salary received (before the meals and lodging deduction) is compared with the required pay.
def exemptFromOrders (c : Case) : Bool :=
  match requiredPayCents c with
  | none => false
  | some r => c.weeklySalaryCents ≥ r

private def camp : Case :=
  { role := Role.campCounselor, isOrganizedCampPerHSC18897 := true, meetsACAStandards := true,
    minimumHourlyWageCents := 1000 }

#guard requiredPayCents { camp with minutesWorkedPerWeek := 2400 } == some 34000
#guard requiredPayCents { camp with minutesWorkedPerWeek := 3000 } == some 34000
#guard requiredPayCents { camp with minutesWorkedPerWeek := 2399 } == some 33986
#guard requiredPayCents { camp with minutesWorkedPerWeek := 600 } == some 8500
#guard requiredPayCents { camp with minutesWorkedPerWeek := 0 } == some 0
#guard requiredPayCents { camp with role := Role.other, minutesWorkedPerWeek := 2400 } == none
#guard requiredPayCents { camp with meetsACAStandards := false, minutesWorkedPerWeek := 2400 } == none
#guard exemptFromOrders { camp with minutesWorkedPerWeek := 2400, weeklySalaryCents := 34000 } == true
#guard exemptFromOrders { camp with minutesWorkedPerWeek := 2400, weeklySalaryCents := 33999 } == false
#guard exemptFromOrders { camp with minutesWorkedPerWeek := 600, weeklySalaryCents := 8500 } == true
#guard exemptFromOrders { camp with minutesWorkedPerWeek := 600, weeklySalaryCents := 8499 } == false
#guard exemptFromOrders { camp with role := Role.studentEmployee, isOrganizedCampPerHSC18897 := false, minutesWorkedPerWeek := 600, weeklySalaryCents := 99999 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly 40 hours (P01 P04): 85% of 1000 = 850, times 40 = 34000
#guard (requiredPayCents {role := Role.studentEmployee, isOrganizedCampPerHSC18897 := true, meetsACAStandards := true, minimumHourlyWageCents := 1000, minutesWorkedPerWeek := 2400} == some 34000)

-- 39 hours (P02 P04): under 40 hours: 850 per hour times 39 = 33150
#guard (requiredPayCents {role := Role.studentEmployee, isOrganizedCampPerHSC18897 := true, meetsACAStandards := true, minimumHourlyWageCents := 1000, minutesWorkedPerWeek := 2340} == some 33150)

-- 41 hours (P01 P04): regardless of hours over 40, 85% of the 40-hour minimum
#guard (requiredPayCents {role := Role.studentEmployee, isOrganizedCampPerHSC18897 := true, meetsACAStandards := true, minimumHourlyWageCents := 1000, minutesWorkedPerWeek := 2460} == some 34000)

-- 30 hours (P02 P04): 850 times 30 = 25500
#guard (requiredPayCents {role := Role.campCounselor, isOrganizedCampPerHSC18897 := true, meetsACAStandards := true, minimumHourlyWageCents := 1000, minutesWorkedPerWeek := 1800} == some 25500)

-- 60 hours (P01 P04): regardless of the number of hours worked
#guard (requiredPayCents {role := Role.programCounselor, isOrganizedCampPerHSC18897 := true, meetsACAStandards := true, minimumHourlyWageCents := 1000, minutesWorkedPerWeek := 3600} == some 34000)

-- wage 1600 at 40 hours (P01 P04): 85% of 1600 = 1360, times 40 = 54400
#guard (requiredPayCents {role := Role.campCounselor, isOrganizedCampPerHSC18897 := true, meetsACAStandards := true, minimumHourlyWageCents := 1600, minutesWorkedPerWeek := 2400} == some 54400)

-- camp not ACA standard (P04): an organized camp must meet ACA standards
#guard (requiredPayCents {role := Role.studentEmployee, isOrganizedCampPerHSC18897 := true, meetsACAStandards := false, minimumHourlyWageCents := 1000, minutesWorkedPerWeek := 2400} == (none : Option Nat))

-- camp not HSC 18897 (P04): must be an organized camp as defined in HSC 18897
#guard (requiredPayCents {role := Role.studentEmployee, isOrganizedCampPerHSC18897 := false, meetsACAStandards := true, minimumHourlyWageCents := 1000, minutesWorkedPerWeek := 2400} == (none : Option Nat))

-- other role (P01): only student employees, camp counselors, program counselors
#guard (requiredPayCents {role := Role.other, isOrganizedCampPerHSC18897 := true, meetsACAStandards := true, minimumHourlyWageCents := 1000, minutesWorkedPerWeek := 2400} == (none : Option Nat))

-- exempt at exactly 34000 (P01 P04): at least 85% of minimum for 40-hour week
#guard (exemptFromOrders {role := Role.studentEmployee, isOrganizedCampPerHSC18897 := true, meetsACAStandards := true, minimumHourlyWageCents := 1000, minutesWorkedPerWeek := 2400, weeklySalaryCents := 34000} == true)

-- not exempt at 33999 (P01): one cent under 34000
#guard (exemptFromOrders {role := Role.studentEmployee, isOrganizedCampPerHSC18897 := true, meetsACAStandards := true, minimumHourlyWageCents := 1000, minutesWorkedPerWeek := 2400, weeklySalaryCents := 33999} == false)

-- 60 hours at 34000 exempt (P01): regardless of hours worked
#guard (exemptFromOrders {role := Role.campCounselor, isOrganizedCampPerHSC18897 := true, meetsACAStandards := true, minimumHourlyWageCents := 1000, minutesWorkedPerWeek := 3600, weeklySalaryCents := 34000} == true)

-- 60 hours at 34001 exempt (P01): over the threshold
#guard (exemptFromOrders {role := Role.campCounselor, isOrganizedCampPerHSC18897 := true, meetsACAStandards := true, minimumHourlyWageCents := 1000, minutesWorkedPerWeek := 3600, weeklySalaryCents := 34001} == true)

-- 60 hours at 33999 not exempt (P01): under 34000
#guard (exemptFromOrders {role := Role.campCounselor, isOrganizedCampPerHSC18897 := true, meetsACAStandards := true, minimumHourlyWageCents := 1000, minutesWorkedPerWeek := 3600, weeklySalaryCents := 33999} == false)

-- 30 hours paid full 40-hour amount (P01 P02): meets P01 threshold and exceeds 25500 per-hour amount
#guard (exemptFromOrders {role := Role.programCounselor, isOrganizedCampPerHSC18897 := true, meetsACAStandards := true, minimumHourlyWageCents := 1000, minutesWorkedPerWeek := 1800, weeklySalaryCents := 34000} == true)

-- 30 hours paid 25499 (P01 P02): below both 34000 and 850 x 30 = 25500
#guard (exemptFromOrders {role := Role.programCounselor, isOrganizedCampPerHSC18897 := true, meetsACAStandards := true, minimumHourlyWageCents := 1000, minutesWorkedPerWeek := 1800, weeklySalaryCents := 25499} == false)

-- not organized camp, high pay (P04): camp does not meet ACA standards
#guard (exemptFromOrders {role := Role.studentEmployee, isOrganizedCampPerHSC18897 := true, meetsACAStandards := false, minimumHourlyWageCents := 1000, minutesWorkedPerWeek := 2400, weeklySalaryCents := 100000} == false)

-- other role, high pay (P01): role not covered
#guard (exemptFromOrders {role := Role.other, isOrganizedCampPerHSC18897 := true, meetsACAStandards := true, minimumHourlyWageCents := 1000, minutesWorkedPerWeek := 2400, weeklySalaryCents := 100000} == false)

-- 41 hours at 34000 exempt (P01): at least 34000 regardless of hours
#guard (exemptFromOrders {role := Role.programCounselor, isOrganizedCampPerHSC18897 := true, meetsACAStandards := true, minimumHourlyWageCents := 1000, minutesWorkedPerWeek := 2460, weeklySalaryCents := 34000} == true)

end CaliforniaLaw.LAB.S1182_4
