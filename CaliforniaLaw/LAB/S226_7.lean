/-!
# Labor Code § 226.7

Status: **passed**

## The law

Stats. 2020, Ch. 343, Sec. 2 (AB 1512, 2019-20 session). In force from 2020-09-30 until 2027-01-01.

**P01** (a) As used in this section, “recovery period” means a cooldown period afforded an employee to prevent heat illness.

**P02** (b) An employer shall not require an employee to work during a meal or rest or recovery period mandated pursuant to an applicable statute, or applicable regulation, standard, or order of the Industrial Welfare Commission, the Occupational Safety and Health Standards Board, or the Division of Occupational Safety and Health.

**P03** (c) If an employer fails to provide an employee a meal or rest or recovery period in accordance with a state law, including, but not limited to, an applicable statute or applicable
regulation, standard, or order of the Industrial Welfare Commission, the Occupational Safety and Health Standards Board, or the Division of Occupational Safety and Health, the employer shall pay the employee one additional hour of pay at the employee’s regular rate of compensation for each workday that the meal or rest or recovery period is not provided.

**P04** (d) A rest or recovery period mandated pursuant to a state law, including, but not limited to, an applicable statute, or applicable regulation, standard, or order of the Industrial Welfare Commission, the Occupational Safety and Health Standards Board, or the Division of Occupational Safety and Health, shall be counted as hours worked, for which there shall be no deduction from wages.

**P05** This subdivision is declaratory of existing law.

**P06** (e) This section shall not apply to an employee who is exempt from meal or rest or recovery period requirements pursuant to other state laws, including, but not limited to, a statute or
regulation, standard, or order of the Industrial Welfare Commission.

**P07** (f) (1) An employee employed in the security services industry as a security officer who is registered pursuant to the Private Security Services Act (Chapter 11.5 (commencing with Section 7580) of Division 3 of the Business and Professions Code) and who is employed by a private patrol operator registered pursuant to that chapter, may be required to remain on the premises during rest periods and to remain on call, and carry and monitor a communication device during rest periods.

**P08** If a security officer’s rest period is interrupted, the security officer shall be permitted to restart the rest period anew as soon as practicable.

**P09** The security officer’s employer satisfies that rest period obligation if the security officer is then able to take
an uninterrupted rest period.

**P10** If on any workday a security officer is not permitted to take an uninterrupted rest period of at least 10 minutes for every four hours worked or major fraction thereof, then the security officer shall be paid one additional hour of pay at the employee’s regular base hourly rate of compensation.

**P11** (2) For purposes of this subdivision, the term “interrupted” means any time a security officer is called upon to return to performing the active duties of the security officer’s post prior to completing the rest period, and does not include simply being on the premises, remaining on call and alert, monitoring a radio or other communication device, or all of these actions.

**P12** (3) This subdivision only applies to an employee specified in paragraph (1) if both of
the following conditions are satisfied:

**P13** (A) The employee is covered by a valid collective bargaining agreement.

**P14** (B) The valid collective bargaining agreement expressly provides for the wages, hours of work, and working conditions of employees, and expressly provides for rest periods for those employees, final and binding arbitration of disputes concerning application of its rest period provisions, premium wage rates for all overtime hours worked, and a regular hourly rate of pay of not less than one dollar more than the state minimum wage rate.

**P15** (4) This subdivision does not apply to existing cases filed before January 1, 2021.

**P16** (5) In enacting the legislation
adding this subdivision, it is the intent of the Legislature to abrogate, for the security services industry only, the California Supreme Court’s decision in Augustus v.

**P17** ABM Security Services, Inc. (2016) 2 Cal.5th 257, to the extent that decision is in conflict with this subdivision.

**P18** (g) This section shall remain in effect only until January 1, 2027, and as of that date is repealed.
-/

/-!
## Choices made where the text is open

- If one workday has a meal or recovery failure and also a security officer rest failure under (f), I charge one hour at the regular rate (P03). The text does not say which rate wins. Please confirm.
- When (f) applies, I ignore restNotProvided and use only securityRestUninterrupted for rest periods. Meal and recovery failures still count under P03.
- When (f) does not apply (for example the CBA conditions fail), I treat the security officer like any other employee, using restNotProvided and the regular rate.
- P14 "not less than one dollar more than the state minimum wage": I read it as cbaRegularHourlyRateCents >= stateMinimumWageCents + 100.
- P14 lists the CBA requirements with "and"; I require all four express terms plus the wage floor, and P13 (valid CBA).
- P15 "existing cases filed before January 1, 2021": I read it as caseFiledBefore2021 turning off (f) only.
- Workdays dated outside 2020-09-30 up to 2026-12-31 are not counted, since the section is in force only in that period. Please confirm the repeal date is exclusive (2027-01-01 is not covered).
- The exemption in P06 (exemptUnderOtherLaw) is applied to the whole case, not workday by workday.
- Header: the Case has no per-workday exemption or per-workday rate. I assume one rate per case applies to all its workdays.
- Security officer under (f) whose same workday has both an interrupted rest period (P10, base hourly rate) and a missed meal or recovery period (P03, regular rate): one hour per day, but the section does not say which rate applies.
- Employee exempt from only one kind of period (e.g. meal) under other law: P06 says the section "shall not apply" to an employee exempt from "meal or rest or recovery period requirements"; unclear whether that removes premiums for the other, non-exempt periods. (The header models exemption as a single flag, so not tested.)
- Workdays before 2021-01-01 in a security officer case filed on or after 2021-01-01: P15 excludes only existing cases filed before 2021; whether (f) reaches workdays in late 2020 for later-filed cases is not settled by the words.
- "Not less than one dollar more than the state minimum wage rate" (P14): which minimum wage (state rate at the time of the workday vs. at CBA signing) is not stated; tests use a single given rate only.
-/

/-!
## Points a checker marked as unclear or missing

- P02 (no requiring work during a mandated period) and P04/P05 (rest/recovery counted as hours worked, no deduction) are not modeled; the code computes only the P03/P10 premium. No premium answer depends on them as written.
- P10's 'at least 10 minutes for every four hours worked or major fraction thereof' and P08/P09/P11 (restart, meaning of 'interrupted') are folded into the single input securityRestUninterrupted; hours worked are not a fact, so the code cannot check the 10-minutes-per-4-hours threshold itself. Correctness depends on that field being filled in correctly.
-/

namespace CaliforniaLaw.LAB.S226_7

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2021. -/
  year : Nat := 2020
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month, 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- One workday of the employee (P03, P10). -/
structure Workday where
  /-- The calendar date of this workday. The section is in force only from 2020-09-30
  until it is repealed on 2027-01-01 (header, P18). -/
  date : Date := {}
  /-- True if the employer failed to provide a MEAL period on this day in accordance with a state law
  (statute, or regulation, standard or order of the IWC, OSHSB or DOSH) that mandates it (P02, P03).
  False if none was mandated or it was provided. -/
  mealNotProvided : Bool := false
  /-- True if the employer failed to provide a REST period on this day in accordance with a state law
  that mandates it (P02, P03). For a security officer to whom subdivision (f) applies,
  this field is ignored and `securityRestUninterrupted` is used instead (P07-P10). -/
  restNotProvided : Bool := false
  /-- True if the employer failed to provide a RECOVERY period (a cooldown period to prevent
  heat illness, P01) on this day in accordance with a state law that mandates it (P02, P03). -/
  recoveryNotProvided : Bool := false
  /-- Only for security officers (P10, P11): True if on this day the officer was permitted to take an
  uninterrupted rest period of at least 10 minutes for every four hours worked or major fraction
  thereof (including a restarted period, P08, P09). "Interrupted" means called back to the active
  duties of the post before finishing the rest; merely staying on the premises, on call, or monitoring a
  radio or communication device is NOT an interruption (P11). Ignored for other employees. -/
  securityRestUninterrupted : Bool := true
  deriving DecidableEq, Repr

/-- The facts of one employee's case. -/
structure Case where
  /-- The employee's workdays to be considered together. Each workday yields at most one
  additional hour of pay in total (P03, P10). -/
  workdays : List Workday := []
  /-- True if the employee is exempt from meal, rest or recovery period requirements under other
  state law (statute, or IWC regulation, standard or order) (P06). -/
  exemptUnderOtherLaw : Bool := false
  /-- Regular rate of compensation, in cents per hour (P03). -/
  regularRateCents : Nat := 0
  /-- Regular base hourly rate of compensation, in cents per hour (P10). -/
  regularBaseHourlyRateCents : Nat := 0
  /-- True if the employee works in the security services industry as a security officer
  registered under the Private Security Services Act (P07). -/
  isRegisteredSecurityOfficer : Bool := false
  /-- True if the employer is a private patrol operator registered under that Act's chapter (P07). -/
  employerIsRegisteredPatrolOperator : Bool := false
  /-- True if the employee is covered by a valid collective bargaining agreement (P13). -/
  coveredByValidCBA : Bool := false
  /-- True if the CBA expressly provides for wages, hours of work and working conditions (P14). -/
  cbaExpressWagesHoursConditions : Bool := false
  /-- True if the CBA expressly provides for rest periods (P14). -/
  cbaExpressRestPeriods : Bool := false
  /-- True if the CBA expressly provides final and binding arbitration of disputes about
  application of its rest period provisions (P14). -/
  cbaBindingArbitration : Bool := false
  /-- True if the CBA expressly provides premium wage rates for all overtime hours worked (P14). -/
  cbaOvertimePremiums : Bool := false
  /-- The regular hourly rate of pay under the CBA, in cents per hour (P14). -/
  cbaRegularHourlyRateCents : Nat := 0
  /-- The state minimum wage rate in force, in cents per hour (P14). -/
  stateMinimumWageCents : Nat := 0
  /-- True if the claim is an existing case filed before 2021-01-01 (P15). This matters only for
  the security officer subdivision (f). -/
  caseFiledBefore2021 : Bool := false
  deriving DecidableEq, Repr

-- Helper: a date as a number YYYYMMDD, so dates compare in order.
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

-- (g) "This section shall remain in effect only until January 1, 2027, and as of that date is repealed."
-- Header: in force from 2020-09-30. Plainest reading: 2027-01-01 itself is NOT covered.
def inForce (d : Date) : Bool :=
  decide (20200930 ≤ dateKey d) && decide (dateKey d < 20270101)

-- (f)(1) "An employee employed in the security services industry as a security officer who is
-- registered ... and who is employed by a private patrol operator registered ..."
-- (f)(3) "This subdivision only applies ... if both of the following conditions are satisfied:
-- (A) The employee is covered by a valid collective bargaining agreement. (B) The valid collective
-- bargaining agreement expressly provides for the wages, hours of work, and working conditions ...
-- and expressly provides for rest periods ..., final and binding arbitration ..., premium wage rates
-- for all overtime hours worked, and a regular hourly rate of pay of not less than one dollar more
-- than the state minimum wage rate."
-- (f)(4) "This subdivision does not apply to existing cases filed before January 1, 2021."
-- Reading: all conditions needed; "one dollar more" = 100 cents more.
def secOfficerRuleApplies (c : Case) : Bool :=
  c.isRegisteredSecurityOfficer && c.employerIsRegisteredPatrolOperator
    && c.coveredByValidCBA && c.cbaExpressWagesHoursConditions && c.cbaExpressRestPeriods
    && c.cbaBindingArbitration && c.cbaOvertimePremiums
    && decide (c.stateMinimumWageCents + 100 ≤ c.cbaRegularHourlyRateCents)
    && !c.caseFiledBefore2021

-- (c) "the employer shall pay the employee one additional hour of pay ... for each workday that the
-- meal or rest or recovery period is not provided."
-- (f)(1) "If on any workday a security officer is not permitted to take an uninterrupted rest period
-- ... then the security officer shall be paid one additional hour of pay"; a restarted, uninterrupted
-- period satisfies the obligation (the field already reflects this).
-- When (f) applies, rest failure is judged only by securityRestUninterrupted.
def dayOwes (c : Case) (w : Workday) : Bool :=
  inForce w.date &&
    (w.mealNotProvided || w.recoveryNotProvided ||
      (if secOfficerRuleApplies c then !w.securityRestUninterrupted else w.restNotProvided))

-- (c) "at the employee's regular rate of compensation"; (f) "at the employee's regular base hourly
-- rate of compensation" for the security officer rest failure. Assumption: if a meal or recovery
-- failure also happened that day, the regular rate is used (one hour only per day).
def dayRateCents (c : Case) (w : Workday) : Nat :=
  if secOfficerRuleApplies c && !(w.mealNotProvided || w.recoveryNotProvided) then
    c.regularBaseHourlyRateCents
  else
    c.regularRateCents

/-- Number of workdays in the case on which the employer owes one additional hour of pay under
this section. Counts a day once even if several periods were missed. Does NOT cover amounts,
wages for the rest period itself (P04), or other remedies. -/
-- (e) "This section shall not apply to an employee who is exempt from meal or rest or recovery
-- period requirements pursuant to other state laws" -> zero days.
def premiumDays (c : Case) : Nat :=
  if c.exemptUnderOtherLaw then 0 else (c.workdays.filter (dayOwes c)).length

/-- Total additional pay owed under this section for all workdays in the case, in cents: one hour
of pay per owing workday, at the regular rate (P03), or at the regular base hourly rate for
security officer rest failures under subdivision (f) (P10). Does NOT cover ordinary wages,
overtime, interest, penalties or any other remedy. -/
-- (c) "one additional hour of pay at the employee's regular rate of compensation for each workday";
-- exempt employees (e) get nothing.
def premiumPayCents (c : Case) : Nat :=
  if c.exemptUnderOtherLaw then 0
  else c.workdays.foldl (fun acc w => if dayOwes c w then acc + dayRateCents c w else acc) 0

-- Test fixtures
def d2021 : Date := { year := 2021, month := 6, day := 15 }

def secBase : Case :=
  { isRegisteredSecurityOfficer := true, employerIsRegisteredPatrolOperator := true,
    coveredByValidCBA := true, cbaExpressWagesHoursConditions := true,
    cbaExpressRestPeriods := true, cbaBindingArbitration := true, cbaOvertimePremiums := true,
    cbaRegularHourlyRateCents := 1600, stateMinimumWageCents := 1500,
    regularRateCents := 2000, regularBaseHourlyRateCents := 1800,
    workdays := [{ date := d2021, securityRestUninterrupted := false }] }

-- empty case
#guard premiumDays {} == 0
-- one meal failure
#guard premiumPayCents { workdays := [{ date := d2021, mealNotProvided := true }], regularRateCents := 2000 } == 2000
-- several failures on one day count once
#guard premiumDays { workdays := [{ date := d2021, mealNotProvided := true, restNotProvided := true, recoveryNotProvided := true }] } == 1
-- one day before the section is in force, and the first day in force
#guard premiumDays { workdays := [{ date := { year := 2020, month := 9, day := 29 }, mealNotProvided := true }] } == 0
#guard premiumDays { workdays := [{ date := { year := 2020, month := 9, day := 30 }, mealNotProvided := true }] } == 1
-- last day in force, and repeal date
#guard premiumDays { workdays := [{ date := { year := 2026, month := 12, day := 31 }, mealNotProvided := true }] } == 1
#guard premiumDays { workdays := [{ date := { year := 2027, month := 1, day := 1 }, mealNotProvided := true }] } == 0
-- exempt employee
#guard premiumDays { workdays := [{ date := d2021, mealNotProvided := true }], exemptUnderOtherLaw := true } == 0
-- security officer, all conditions met: base rate for interrupted rest
#guard premiumPayCents secBase == 1800
-- CBA wage exactly 100 cents over minimum qualifies; 99 over does not (then restNotProvided=false, so 0 days)
#guard premiumDays { secBase with cbaRegularHourlyRateCents := 1599 } == 0
-- when (f) applies, restNotProvided alone is ignored
#guard premiumDays { secBase with workdays := [{ date := d2021, restNotProvided := true }] } == 0
-- case filed before 2021: (f) does not apply, ordinary rest rule and regular rate
#guard premiumPayCents { secBase with caseFiledBefore2021 := true, workdays := [{ date := d2021, restNotProvided := true }] } == 2000
-- missing arbitration term: (f) does not apply
#guard premiumDays { secBase with cbaBindingArbitration := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no period missed (P03): nothing failed, nothing owed
#guard (let c : Case := {workdays := [{date := {year := 2021, month := 6, day := 1}}], regularRateCents := 2000}; premiumDays c == 0 && premiumPayCents c == 0)

-- meal missed one day (P03): one hour at regular rate
#guard (let c : Case := {workdays := [{date := {year := 2021, month := 6, day := 1}, mealNotProvided := true}], regularRateCents := 2000}; premiumDays c == 1 && premiumPayCents c == 2000)

-- rest missed one day (P03): one hour at regular rate
#guard (let c : Case := {workdays := [{date := {year := 2021, month := 6, day := 1}, restNotProvided := true}], regularRateCents := 2000}; premiumDays c == 1 && premiumPayCents c == 2000)

-- recovery missed one day (P01 P03): one hour at regular rate
#guard (let c : Case := {workdays := [{date := {year := 2021, month := 6, day := 1}, recoveryNotProvided := true}], regularRateCents := 2000}; premiumDays c == 1 && premiumPayCents c == 2000)

-- all three missed same day (P03): one additional hour for each workday, not per period
#guard (let c : Case := {workdays := [{date := {year := 2021, month := 6, day := 1}, mealNotProvided := true, restNotProvided := true, recoveryNotProvided := true}], regularRateCents := 2000}; premiumDays c == 1 && premiumPayCents c == 2000)

-- two failing days and one clean day (P03): 2 days x 2000 = 4000
#guard (let c : Case := {workdays := [{date := {year := 2021, month := 6, day := 1}, mealNotProvided := true}, {date := {year := 2021, month := 6, day := 2}}, {date := {year := 2021, month := 6, day := 3}, restNotProvided := true}], regularRateCents := 2000}; premiumDays c == 2 && premiumPayCents c == 4000)

-- exempt employee (P06): section does not apply to exempt employee
#guard (let c : Case := {workdays := [{date := {year := 2021, month := 6, day := 1}, mealNotProvided := true, restNotProvided := true}], regularRateCents := 2000, exemptUnderOtherLaw := true}; premiumDays c == 0 && premiumPayCents c == 0)

-- first day in force 2020-09-30 (P03 P18): in force from 2020-09-30
#guard (let c : Case := {workdays := [{date := {year := 2020, month := 9, day := 30}, mealNotProvided := true}], regularRateCents := 2000}; premiumDays c == 1 && premiumPayCents c == 2000)

-- day before in force 2020-09-29 (P03 P18): section version not yet in force
#guard (let c : Case := {workdays := [{date := {year := 2020, month := 9, day := 29}, mealNotProvided := true}], regularRateCents := 2000}; premiumDays c == 0 && premiumPayCents c == 0)

-- last day in force 2026-12-31 (P03 P18): still in effect until January 1, 2027
#guard (let c : Case := {workdays := [{date := {year := 2026, month := 12, day := 31}, restNotProvided := true}], regularRateCents := 2000}; premiumDays c == 1 && premiumPayCents c == 2000)

-- repeal date 2027-01-01 (P18): repealed as of 2027-01-01
#guard (let c : Case := {workdays := [{date := {year := 2027, month := 1, day := 1}, restNotProvided := true}], regularRateCents := 2000}; premiumDays c == 0 && premiumPayCents c == 0)

-- security officer (f) rest interrupted (P07 P10 P12 P13 P14): CBA rate exactly $1 over minimum; paid at regular base hourly rate
#guard (let c : Case := {workdays := [{date := {year := 2021, month := 6, day := 1}, securityRestUninterrupted := false}], isRegisteredSecurityOfficer := true, employerIsRegisteredPatrolOperator := true, coveredByValidCBA := true, cbaExpressWagesHoursConditions := true, cbaExpressRestPeriods := true, cbaBindingArbitration := true, cbaOvertimePremiums := true, cbaRegularHourlyRateCents := 1600, stateMinimumWageCents := 1500, regularRateCents := 2000, regularBaseHourlyRateCents := 1800}; premiumDays c == 1 && premiumPayCents c == 1800)

-- security officer (f) uninterrupted rest, restNotProvided ignored (P07 P09 P10 P11): on-premises/on-call rest is satisfied under (f)
#guard (let c : Case := {workdays := [{date := {year := 2021, month := 6, day := 1}, restNotProvided := true, securityRestUninterrupted := true}], isRegisteredSecurityOfficer := true, employerIsRegisteredPatrolOperator := true, coveredByValidCBA := true, cbaExpressWagesHoursConditions := true, cbaExpressRestPeriods := true, cbaBindingArbitration := true, cbaOvertimePremiums := true, cbaRegularHourlyRateCents := 1600, stateMinimumWageCents := 1500, regularRateCents := 2000, regularBaseHourlyRateCents := 1800}; premiumDays c == 0 && premiumPayCents c == 0)

-- security officer CBA rate 1 cent short (P07 P12 P14 P03): 1599 < 1500+100, (f) does not apply; (c) at regular rate
#guard (let c : Case := {workdays := [{date := {year := 2021, month := 6, day := 1}, restNotProvided := true, securityRestUninterrupted := true}], isRegisteredSecurityOfficer := true, employerIsRegisteredPatrolOperator := true, coveredByValidCBA := true, cbaExpressWagesHoursConditions := true, cbaExpressRestPeriods := true, cbaBindingArbitration := true, cbaOvertimePremiums := true, cbaRegularHourlyRateCents := 1599, stateMinimumWageCents := 1500, regularRateCents := 2000, regularBaseHourlyRateCents := 1800}; premiumDays c == 1 && premiumPayCents c == 2000)

-- security officer CBA rate 1 cent short, only security flag false (P12 P14): (f) does not apply so securityRestUninterrupted is ignored; no (c) failure
#guard (let c : Case := {workdays := [{date := {year := 2021, month := 6, day := 1}, securityRestUninterrupted := false}], isRegisteredSecurityOfficer := true, employerIsRegisteredPatrolOperator := true, coveredByValidCBA := true, cbaExpressWagesHoursConditions := true, cbaExpressRestPeriods := true, cbaBindingArbitration := true, cbaOvertimePremiums := true, cbaRegularHourlyRateCents := 1599, stateMinimumWageCents := 1500, regularRateCents := 2000, regularBaseHourlyRateCents := 1800}; premiumDays c == 0 && premiumPayCents c == 0)

-- security officer CBA rate 1 cent over (P10 P14): (f) applies, base hourly rate
#guard (let c : Case := {workdays := [{date := {year := 2021, month := 6, day := 1}, securityRestUninterrupted := false}], isRegisteredSecurityOfficer := true, employerIsRegisteredPatrolOperator := true, coveredByValidCBA := true, cbaExpressWagesHoursConditions := true, cbaExpressRestPeriods := true, cbaBindingArbitration := true, cbaOvertimePremiums := true, cbaRegularHourlyRateCents := 1601, stateMinimumWageCents := 1500, regularRateCents := 2000, regularBaseHourlyRateCents := 1800}; premiumDays c == 1 && premiumPayCents c == 1800)

-- security officer case filed before 2021 (P15 P03): (f) does not apply to existing cases; (c) applies
#guard (let c : Case := {workdays := [{date := {year := 2020, month := 11, day := 1}, restNotProvided := true, securityRestUninterrupted := true}], isRegisteredSecurityOfficer := true, employerIsRegisteredPatrolOperator := true, coveredByValidCBA := true, cbaExpressWagesHoursConditions := true, cbaExpressRestPeriods := true, cbaBindingArbitration := true, cbaOvertimePremiums := true, cbaRegularHourlyRateCents := 1600, stateMinimumWageCents := 1500, regularRateCents := 2000, regularBaseHourlyRateCents := 1800, caseFiledBefore2021 := true}; premiumDays c == 1 && premiumPayCents c == 2000)

-- security officer not covered by CBA (P13 P03): condition (A) fails; (c) at regular rate
#guard (let c : Case := {workdays := [{date := {year := 2021, month := 6, day := 1}, restNotProvided := true}], isRegisteredSecurityOfficer := true, employerIsRegisteredPatrolOperator := true, coveredByValidCBA := false, cbaRegularHourlyRateCents := 1600, stateMinimumWageCents := 1500, regularRateCents := 2000, regularBaseHourlyRateCents := 1800}; premiumDays c == 1 && premiumPayCents c == 2000)

-- security officer CBA lacks binding arbitration (P14): condition (B) fails so (f) does not apply; no (c) failure recorded
#guard (let c : Case := {workdays := [{date := {year := 2021, month := 6, day := 1}, securityRestUninterrupted := false}], isRegisteredSecurityOfficer := true, employerIsRegisteredPatrolOperator := true, coveredByValidCBA := true, cbaExpressWagesHoursConditions := true, cbaExpressRestPeriods := true, cbaBindingArbitration := false, cbaOvertimePremiums := true, cbaRegularHourlyRateCents := 1600, stateMinimumWageCents := 1500, regularRateCents := 2000, regularBaseHourlyRateCents := 1800}; premiumDays c == 0 && premiumPayCents c == 0)

-- employer not registered patrol operator (P07 P03): not a (f) employee; (c) at regular rate
#guard (let c : Case := {workdays := [{date := {year := 2021, month := 6, day := 1}, restNotProvided := true}], isRegisteredSecurityOfficer := true, employerIsRegisteredPatrolOperator := false, coveredByValidCBA := true, cbaExpressWagesHoursConditions := true, cbaExpressRestPeriods := true, cbaBindingArbitration := true, cbaOvertimePremiums := true, cbaRegularHourlyRateCents := 1600, stateMinimumWageCents := 1500, regularRateCents := 2000, regularBaseHourlyRateCents := 1800}; premiumDays c == 1 && premiumPayCents c == 2000)

-- security officer (f) meal missed (P03 P07): (f) only changes rest periods; meal under (c) at regular rate
#guard (let c : Case := {workdays := [{date := {year := 2021, month := 6, day := 1}, mealNotProvided := true}], isRegisteredSecurityOfficer := true, employerIsRegisteredPatrolOperator := true, coveredByValidCBA := true, cbaExpressWagesHoursConditions := true, cbaExpressRestPeriods := true, cbaBindingArbitration := true, cbaOvertimePremiums := true, cbaRegularHourlyRateCents := 1600, stateMinimumWageCents := 1500, regularRateCents := 2000, regularBaseHourlyRateCents := 1800}; premiumDays c == 1 && premiumPayCents c == 2000)

-- security officer (f) rest day plus meal day (P03 P10): 1800 + 2000 = 3800
#guard (let c : Case := {workdays := [{date := {year := 2021, month := 6, day := 1}, securityRestUninterrupted := false}, {date := {year := 2021, month := 6, day := 2}, mealNotProvided := true}], isRegisteredSecurityOfficer := true, employerIsRegisteredPatrolOperator := true, coveredByValidCBA := true, cbaExpressWagesHoursConditions := true, cbaExpressRestPeriods := true, cbaBindingArbitration := true, cbaOvertimePremiums := true, cbaRegularHourlyRateCents := 1600, stateMinimumWageCents := 1500, regularRateCents := 2000, regularBaseHourlyRateCents := 1800}; premiumDays c == 2 && premiumPayCents c == 3800)

-- exempt security officer under (f) (P06): this section, including (f), does not apply
#guard (let c : Case := {workdays := [{date := {year := 2021, month := 6, day := 1}, securityRestUninterrupted := false}], exemptUnderOtherLaw := true, isRegisteredSecurityOfficer := true, employerIsRegisteredPatrolOperator := true, coveredByValidCBA := true, cbaExpressWagesHoursConditions := true, cbaExpressRestPeriods := true, cbaBindingArbitration := true, cbaOvertimePremiums := true, cbaRegularHourlyRateCents := 1600, stateMinimumWageCents := 1500, regularRateCents := 2000, regularBaseHourlyRateCents := 1800}; premiumDays c == 0 && premiumPayCents c == 0)

end CaliforniaLaw.LAB.S226_7
