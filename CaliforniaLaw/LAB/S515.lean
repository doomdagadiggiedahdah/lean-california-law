/-!
# Labor Code § 515

Status: **passed**

## The law

Stats. 2012, Ch. 820, Sec. 2 (AB 2103, 2011-12 session). In force from 2013-01-01.

**P01** (a) The Industrial Welfare Commission may establish exemptions from the requirement that an overtime rate of compensation be paid pursuant to Sections 510 and 511 for executive, administrative, and professional employees, if the employee is primarily engaged in the duties that meet the test of the exemption, customarily and regularly exercises discretion and independent judgment in performing those duties, and earns a monthly salary equivalent to no less than two times the state minimum wage for full-time employment.

**P02** The commission shall conduct a review of the duties that meet the test of the exemption.

**P03** The commission may, based upon this review, convene a public hearing to adopt or modify regulations at that hearing pertaining to duties that meet the test of the exemption without convening
wage boards.

**P04** Any hearing conducted pursuant to this subdivision shall be concluded not later than July 1, 2000.

**P05** (b) Except as otherwise provided in this section and in subdivision (g) of Section 511, nothing in this section requires the commission to alter an exemption from provisions regulating hours of work that was contained in a valid wage order in effect in 1997.

**P06** Except as otherwise provided in this division, the commission may review, retain, or eliminate an exemption from provisions regulating hours of work that was contained in a valid wage order in effect in 1997.

**P07** (c) For the purposes of subdivision (a), “full-time employment” means employment in which an employee is employed for 40 hours
per week.

**P08** (d) (1) For the purpose of computing the overtime rate of compensation required to be paid to a nonexempt full-time salaried employee, the employee’s regular hourly rate shall be 1 40 th of the employee’s weekly salary.

**P09** (2) Payment of a fixed salary to a nonexempt employee shall be deemed to provide compensation only for the employee’s regular, nonovertime hours, notwithstanding any private agreement to the contrary.

**P10** (e) For the purposes of this section, “primarily” means more than one-half of the employee’s worktime.

**P11** (f) (1) In addition to the requirements of subdivision (a), a registered
nurse employed to engage in the practice of nursing shall not be exempted from coverage under the orders of the Industrial Welfare Commission, unless he or she individually meets the criteria for exemptions established for executive or administrative employees.

**P12** (2) This subdivision does not apply to any of the following:

**P13** (A) A certified nurse midwife who is primarily engaged in performing duties for which certification is required pursuant to Article 2.5 (commencing with Section 2746) of Chapter 6 of Division 2 of the Business and Professions Code.

**P14** (B) A certified nurse anesthetist who is primarily engaged in performing duties for which certification is required pursuant to Article 7 (commencing with Section 2825) of Chapter 6 of Division 2 of the Business and Professions Code.

**P15** (C) A certified nurse practitioner who is primarily engaged in performing duties for which certification is required pursuant to Article 8 (commencing with Section 2834) of Chapter 6 of Division 2 of the Business and Professions Code.

**P16** (D) Nothing in this paragraph shall exempt the occupations set forth in subparagraphs (A), (B), and (C) from meeting the requirements of subdivision (a).
-/

/-!
## Choices made where the text is open

- The salary test uses the header's conversion (monthly = weekly x 52 / 12, 40 hours a week), compared exactly as monthly x 12 >= wage x 4160 with no rounding.
- A certified nurse (midwife, anesthetist, practitioner) who is not primarily doing certified duties is still treated as a registered nurse under (f)(1); this is the plain reading of (f)(2).
- (f)(1) is read as an extra requirement on top of (a): a nurse meeting executive or administrative criteria must still pass every test in (a).
- regularHourlyRateCents returns 0 when the employee is not a nonexempt full-time salaried employee; the section gives no rate for others.
- Whether "worktime" in (e) is measured per day, week or other period is not stated; the header supplies one period.
- How to round when 2 x min wage x 40 x 52 / 12 is not a whole number of cents (whether to compare exactly or after rounding).
- Whether an employee with zero total worktime can be "primarily" engaged.
- What regularHourlyRateCents returns for an employee who is not a nonexempt full-time salaried employee.
-/

/-!
## Points a checker marked as unclear or missing

- P08 regularHourlyRateCents rounds weekly/40 down to whole cents. The text gives an exact 1/40th, so this is a rounding choice.
- P02-P06 (the commission's review and hearing duties, the 2000-07-01 deadline, 1997 wage orders) and P09 are not modeled.
-/

namespace CaliforniaLaw.LAB.S515

/-- Certified nurse category in P13-P15. -/
inductive NurseCert where
  | none
  | midwife
  | anesthetist
  | practitioner
  deriving DecidableEq, Repr

/-- Facts about one employee (P01-P16). -/
structure Case where
  /-- The Industrial Welfare Commission has established an overtime exemption covering this employee's executive, administrative, or professional occupation (P01). -/
  commissionExemptionEstablished : Bool := false
  /-- Minutes of the employee's worktime spent primarily on duties meeting the exemption test (P01, P10). -/
  exemptDutyMinutes : Nat := 0
  /-- Total worktime minutes in the same period (P10). -/
  totalWorkMinutes : Nat := 0
  /-- Employee customarily and regularly exercises discretion and independent judgment in those duties (P01). -/
  exercisesDiscretion : Bool := false
  /-- Employee's monthly salary in cents (P01). -/
  monthlySalaryCents : Nat := 0
  /-- State minimum wage in cents per hour (P01). -/
  stateMinWageCentsPerHour : Nat := 0
  /-- Employee is a registered nurse employed to engage in the practice of nursing (P11). -/
  isRegisteredNurse : Bool := false
  /-- Nurse individually meets the criteria for exemption as an executive or administrative employee (P11). -/
  nurseMeetsExecOrAdminCriteria : Bool := false
  /-- Certified nurse category, if any (P13-P15). -/
  nurseCert : NurseCert := NurseCert.none
  /-- Certified nurse is primarily engaged in duties for which that certification is required (P13-P15). -/
  primarilyCertifiedDuties : Bool := false
  /-- Employee is a nonexempt full-time salaried employee (P08). -/
  nonexemptFullTimeSalaried : Bool := false
  /-- Employee's fixed weekly salary in cents (P08). -/
  weeklySalaryCents : Nat := 0
  deriving DecidableEq, Repr

/-- "Primarily" means more than one-half of worktime (P10). -/
/- (e) "For the purposes of this section, 'primarily' means more than one-half of the employee's
   worktime." -/
def primarilyExemptDuties (c : Case) : Bool :=
  decide (c.totalWorkMinutes < 2 * c.exemptDutyMinutes)

/-- Monthly salary at least two times the state minimum wage for full-time employment.
Full-time = 40 hours per week (P07); monthly = weekly x 52 / 12. So the test is
monthly >= 2 * wage * 40 * 52 / 12, i.e. monthly * 12 >= wage * 4160 (exact, no rounding). -/
/- (a) "earns a monthly salary equivalent to no less than two times the state minimum wage for
   full-time employment."  (c) "'full-time employment' means employment in which an employee is
   employed for 40 hours per week." -/
def salaryTestMet (c : Case) : Bool :=
  decide (c.stateMinWageCentsPerHour * 4160 ≤ c.monthlySalaryCents * 12)

/-- Certified nurse midwife, anesthetist or practitioner primarily engaged in certified duties. -/
/- (f)(2) "This subdivision does not apply to any of the following: (A) A certified nurse
   midwife who is primarily engaged in performing duties for which certification is required ...
   (B) ... nurse anesthetist ... (C) ... nurse practitioner ..." -/
def certifiedNurseCarveOut (c : Case) : Bool :=
  (match c.nurseCert with
   | NurseCert.none => false
   | NurseCert.midwife => true
   | NurseCert.anesthetist => true
   | NurseCert.practitioner => true) && c.primarilyCertifiedDuties

/-- Registered nurse rule: an RN is not exempt unless meeting exec or admin criteria; the carve-out
removes this extra rule but (D) keeps subdivision (a) fully applicable. -/
/- (f)(1) "In addition to the requirements of subdivision (a), a registered nurse employed to
   engage in the practice of nursing shall not be exempted ... unless he or she individually
   meets the criteria for exemptions established for executive or administrative employees."
   (f)(2)(D) "Nothing in this paragraph shall exempt the occupations set forth in subparagraphs
   (A), (B), and (C) from meeting the requirements of subdivision (a)." -/
def nurseRuleOk (c : Case) : Bool :=
  !c.isRegisteredNurse || c.nurseMeetsExecOrAdminCriteria || certifiedNurseCarveOut c

/-- True if the employee is exempt from the overtime rate requirement of Sections 510 and 511 under this section: an established exemption, primarily (more than half of worktime) exempt duties, discretion, monthly salary at least two times the state minimum wage for 40 hours/week full-time (monthly = weekly x 52 / 12), and the registered nurse rule in P11-P16. Does not cover exemptions from hours-of-work provisions. -/
/- (a) "The Industrial Welfare Commission may establish exemptions from the requirement that an
   overtime rate of compensation be paid ... for executive, administrative, and professional
   employees, if the employee is primarily engaged in the duties that meet the test of the
   exemption, customarily and regularly exercises discretion and independent judgment in
   performing those duties, and earns a monthly salary equivalent to no less than two times the
   state minimum wage for full-time employment." -/
def exemptFromOvertime (c : Case) : Bool :=
  c.commissionExemptionEstablished && primarilyExemptDuties c && c.exercisesDiscretion &&
    salaryTestMet c && nurseRuleOk c

/-- Regular hourly rate in cents for a nonexempt full-time salaried employee: weekly salary divided by 40, rounded down (P08). A fixed salary covers only nonovertime hours (P09). -/
/- (d)(1) "the employee's regular hourly rate shall be 1/40th of the employee's weekly salary."
   Returns 0 for anyone who is not a nonexempt full-time salaried employee (rule does not apply). -/
def regularHourlyRateCents (c : Case) : Nat :=
  if c.nonexemptFullTimeSalaried then c.weeklySalaryCents / 40 else 0

/-- Helper for tests: an employee who meets every test, with minimum wage 1000 cents. -/
def baseCase : Case :=
  { commissionExemptionEstablished := true, exemptDutyMinutes := 51, totalWorkMinutes := 100,
    exercisesDiscretion := true, monthlySalaryCents := 346667, stateMinWageCentsPerHour := 1000 }

-- Tests
#guard exemptFromOvertime baseCase == true
-- exactly one-half of worktime is not "primarily"
#guard exemptFromOvertime { baseCase with exemptDutyMinutes := 50 } == false
#guard exemptFromOvertime { baseCase with exemptDutyMinutes := 51, totalWorkMinutes := 101 } == true
-- salary boundary: 1000 * 4160 / 12 = 346666.67 cents
#guard exemptFromOvertime { baseCase with monthlySalaryCents := 346666 } == false
#guard exemptFromOvertime { baseCase with monthlySalaryCents := 346667 } == true
#guard exemptFromOvertime { baseCase with exercisesDiscretion := false } == false
#guard exemptFromOvertime { baseCase with commissionExemptionEstablished := false } == false
-- registered nurse
#guard exemptFromOvertime { baseCase with isRegisteredNurse := true } == false
#guard exemptFromOvertime { baseCase with isRegisteredNurse := true, nurseMeetsExecOrAdminCriteria := true } == true
#guard exemptFromOvertime { baseCase with isRegisteredNurse := true, nurseCert := NurseCert.practitioner, primarilyCertifiedDuties := true } == true
#guard exemptFromOvertime { baseCase with isRegisteredNurse := true, nurseCert := NurseCert.midwife, primarilyCertifiedDuties := false } == false
#guard exemptFromOvertime { baseCase with isRegisteredNurse := true, nurseCert := NurseCert.anesthetist, primarilyCertifiedDuties := true, monthlySalaryCents := 346666 } == false
-- hourly rate
#guard regularHourlyRateCents { nonexemptFullTimeSalaried := true, weeklySalaryCents := 100000 } == 2500
#guard regularHourlyRateCents { nonexemptFullTimeSalaried := true, weeklySalaryCents := 100039 } == 2500
#guard regularHourlyRateCents { nonexemptFullTimeSalaried := true, weeklySalaryCents := 100040 } == 2501
#guard regularHourlyRateCents { nonexemptFullTimeSalaried := false, weeklySalaryCents := 100000 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- salary exactly at threshold (P01 P07): 2 x 1650 x 40 x 52 / 12 = 572000; no less than
#guard (exemptFromOvertime {commissionExemptionEstablished := true, exemptDutyMinutes := 1500, totalWorkMinutes := 2400, exercisesDiscretion := true, monthlySalaryCents := 572000, stateMinWageCentsPerHour := 1650} == true)

-- salary one cent under (P01 P07): below two times minimum wage
#guard (exemptFromOvertime {commissionExemptionEstablished := true, exemptDutyMinutes := 1500, totalWorkMinutes := 2400, exercisesDiscretion := true, monthlySalaryCents := 571999, stateMinWageCentsPerHour := 1650} == false)

-- salary one cent over (P01 P07): above threshold
#guard (exemptFromOvertime {commissionExemptionEstablished := true, exemptDutyMinutes := 1500, totalWorkMinutes := 2400, exercisesDiscretion := true, monthlySalaryCents := 572001, stateMinWageCentsPerHour := 1650} == true)

-- exactly half exempt duties (P01 P10): primarily means more than one-half
#guard (exemptFromOvertime {commissionExemptionEstablished := true, exemptDutyMinutes := 1200, totalWorkMinutes := 2400, exercisesDiscretion := true, monthlySalaryCents := 600000, stateMinWageCentsPerHour := 1650} == false)

-- one minute over half (P01 P10): more than half
#guard (exemptFromOvertime {commissionExemptionEstablished := true, exemptDutyMinutes := 1201, totalWorkMinutes := 2400, exercisesDiscretion := true, monthlySalaryCents := 600000, stateMinWageCentsPerHour := 1650} == true)

-- odd total, 1201 of 2401 (P10): 1201 > 1200.5
#guard (exemptFromOvertime {commissionExemptionEstablished := true, exemptDutyMinutes := 1201, totalWorkMinutes := 2401, exercisesDiscretion := true, monthlySalaryCents := 600000, stateMinWageCentsPerHour := 1650} == true)

-- odd total, 1200 of 2401 (P10): 1200 < 1200.5
#guard (exemptFromOvertime {commissionExemptionEstablished := true, exemptDutyMinutes := 1200, totalWorkMinutes := 2401, exercisesDiscretion := true, monthlySalaryCents := 600000, stateMinWageCentsPerHour := 1650} == false)

-- no discretion (P01): discretion required
#guard (exemptFromOvertime {commissionExemptionEstablished := true, exemptDutyMinutes := 1500, totalWorkMinutes := 2400, exercisesDiscretion := false, monthlySalaryCents := 600000, stateMinWageCentsPerHour := 1650} == false)

-- no established exemption (P01): commission must establish exemption
#guard (exemptFromOvertime {commissionExemptionEstablished := false, exemptDutyMinutes := 1500, totalWorkMinutes := 2400, exercisesDiscretion := true, monthlySalaryCents := 600000, stateMinWageCentsPerHour := 1650} == false)

-- RN not exec/admin (P11): RN not exempt unless meets exec/admin criteria
#guard (exemptFromOvertime {commissionExemptionEstablished := true, exemptDutyMinutes := 1500, totalWorkMinutes := 2400, exercisesDiscretion := true, monthlySalaryCents := 600000, stateMinWageCentsPerHour := 1650, isRegisteredNurse := true} == false)

-- RN meets exec/admin (P11): meets exec/admin and (a)
#guard (exemptFromOvertime {commissionExemptionEstablished := true, exemptDutyMinutes := 1500, totalWorkMinutes := 2400, exercisesDiscretion := true, monthlySalaryCents := 600000, stateMinWageCentsPerHour := 1650, isRegisteredNurse := true, nurseMeetsExecOrAdminCriteria := true} == true)

-- RN meets exec/admin but low salary (P01 P11): in addition to requirements of (a)
#guard (exemptFromOvertime {commissionExemptionEstablished := true, exemptDutyMinutes := 1500, totalWorkMinutes := 2400, exercisesDiscretion := true, monthlySalaryCents := 500000, stateMinWageCentsPerHour := 1650, isRegisteredNurse := true, nurseMeetsExecOrAdminCriteria := true} == false)

-- nurse practitioner primarily certified (P12 P15): RN rule does not apply; (a) met
#guard (exemptFromOvertime {commissionExemptionEstablished := true, exemptDutyMinutes := 1500, totalWorkMinutes := 2400, exercisesDiscretion := true, monthlySalaryCents := 600000, stateMinWageCentsPerHour := 1650, isRegisteredNurse := true, nurseCert := NurseCert.practitioner, primarilyCertifiedDuties := true} == true)

-- nurse midwife primarily certified (P12 P13): RN rule does not apply
#guard (exemptFromOvertime {commissionExemptionEstablished := true, exemptDutyMinutes := 1500, totalWorkMinutes := 2400, exercisesDiscretion := true, monthlySalaryCents := 600000, stateMinWageCentsPerHour := 1650, isRegisteredNurse := true, nurseCert := NurseCert.midwife, primarilyCertifiedDuties := true} == true)

-- nurse anesthetist, low salary (P14 P16): must still meet (a)
#guard (exemptFromOvertime {commissionExemptionEstablished := true, exemptDutyMinutes := 1500, totalWorkMinutes := 2400, exercisesDiscretion := true, monthlySalaryCents := 571999, stateMinWageCentsPerHour := 1650, isRegisteredNurse := true, nurseCert := NurseCert.anesthetist, primarilyCertifiedDuties := true} == false)

-- midwife not primarily certified duties (P11 P13): carve-out needs primarily certified duties; RN rule applies
#guard (exemptFromOvertime {commissionExemptionEstablished := true, exemptDutyMinutes := 1500, totalWorkMinutes := 2400, exercisesDiscretion := true, monthlySalaryCents := 600000, stateMinWageCentsPerHour := 1650, isRegisteredNurse := true, nurseCert := NurseCert.midwife, primarilyCertifiedDuties := false} == false)

-- hourly rate 100000/40 (P08): 1/40 of weekly salary
#guard (regularHourlyRateCents {nonexemptFullTimeSalaried := true, weeklySalaryCents := 100000} == 2500)

-- hourly rate 100039/40 (P08): 2500.975 rounded down
#guard (regularHourlyRateCents {nonexemptFullTimeSalaried := true, weeklySalaryCents := 100039} == 2500)

-- hourly rate 100040/40 (P08): exact 2501
#guard (regularHourlyRateCents {nonexemptFullTimeSalaried := true, weeklySalaryCents := 100040} == 2501)

end CaliforniaLaw.LAB.S515
