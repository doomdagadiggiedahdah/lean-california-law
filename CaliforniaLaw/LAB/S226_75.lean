/-!
# Labor Code § 226.75

Status: **passed**

## The law

Stats. 2025, Ch. 42, Sec. 1 (AB 751, 2025-26 session). In force from 2026-01-01.

**P01** (a) Notwithstanding any provision of this code or of Industrial Welfare Commission Wage Order No. 1, the requirement that employees be relieved of all duties during rest periods shall not apply with respect to an employee holding a safety-sensitive position at a petroleum facility or other refinery to the extent that the employee is required to carry and monitor a communication device, such as a radio, pager, or other form of instant communication, and to respond to emergencies, or is required to remain on employer premises to monitor the premises and respond to emergencies.

**P02** (b) If a nonexempt
employee covered by this section is affirmatively required to interrupt that employee’s rest period to address an emergency, another rest period shall be authorized and permitted reasonably promptly after the circumstances that led to the interruption have passed.

**P03** If circumstances do not allow for the employee to take such a rest period, the employer shall pay the employee one hour of pay at the employee’s regular rate of pay for the rest period that was not provided.

**P04** (c) An employer that operates a petroleum facility or other refinery shall include, as part of the itemized statement that the employer is required to furnish pursuant to subdivision (a) of Section 226, the total hours or pay owed to an employee, as described in subdivision (a), on account
of a rest period that was not authorized or permitted for the reasons described in subdivision (b) or any other reason.

**P05** (d) As used in this section:

**P06** (1) “Petroleum facilities” means petroleum refineries, marine and onshore terminals handling crude oil and petroleum products, bulk marketing terminals, asphalt plants, gas plants, catalyst plants, carbon plants, and any other facility involved in the processing, refining, transport, or storage of crude oil or petroleum products.

**P07** (2) “Other refinery” means an establishment that produces fuel through the processing of alternative feedstock as described in subdivision (c) of Section 7853.

**P08** (3) “Safety-sensitive position” means a job in which the employee’s job duties reasonably include responding to emergencies at a petroleum facility or other refinery.

**P09** (4) “Emergency” means a situation or event requiring prompt or immediate intervention to
prevent or respond to a disruption in normal operations, which could cause harm to employees, equipment, the environment, or the community.

**P10** (e) This section shall apply only to employees subject to Industrial Welfare Commission Wage Order No. 1.

**P11** (f) This section also only applies to an employee specified in
subdivision (a) if both of the following conditions are satisfied:

**P12** (1) The employee is covered by a valid collective bargaining agreement.

**P13** (2) The valid collective bargaining agreement expressly provides for the wages, hours of work, and working conditions of employees, and expressly provides for rest periods for those employees, final and binding arbitration of disputes concerning application of its rest period provisions, premium wage rates for all overtime hours worked, and a regular hourly rate of pay of not less than 30 percent more than the state minimum wage rate.

**P14** (g) This section shall not apply to existing cases filed before the effective date of this section.
-/

/-!
## Choices made where the text is open

- P13: "expressly provides for the wages, hours ..., and expressly provides for rest periods ..., final and binding arbitration ..., premium wage rates ..., and a regular hourly rate ..." could be read as requiring every item (my reading) or only some; I require all.
- P13: "regular hourly rate of pay of not less than 30 percent more than the state minimum wage rate": I compare the agreement's rate to 1.3 times the minimum wage; whether this means the employee's actual rate is not stated (I use the agreement's rate).
- P02/P03: "reasonably promptly" and "circumstances do not allow" are given as a count of unreplaced interrupted rest periods; deciding whether a replacement was reasonably prompt is for a person or court.
- P03: one hour of pay per unreplaced rest period (not one hour in total per day) is my reading of "for the rest period that was not provided".
- P14: "existing cases filed before the effective date" is taken as the caseFiledBeforeEffectiveDate flag; the effective date is 2026-01-01.
- P01: "to the extent that" may mean partial relief only for the time actually required to monitor; I model it all-or-nothing.
- P04: the itemized wage statement duty (and the "or any other reason" wording) is not modelled; the header has no field for it.
- P07: "other refinery" depends on Section 7853(c), outside this section; taken as part of the safety-sensitive fact.
- P01: the "notwithstanding any provision of this code or Wage Order No. 1" is read as an override of the relieved-of-duties rule only.
- Which rate P03 uses when the employee's regular rate differs from the CBA regular hourly rate; answers use equal values.
-/

/-!
## Points a checker marked as unclear or missing

- P01 has two alternatives: carry and monitor a device and respond, or remain on premises to monitor and respond. The code merges them into one flag, requiredToMonitorAndRespond, whose documentation states the 'or'. That is acceptable.
- The P02 conditions ('affirmatively required', 'emergency', replacement not possible) are folded into the count interruptedRestPeriodsNotReplaced. The premium is one hour at the regular rate per such period, which matches P03.
- A state minimum wage of 0 makes cbaRateOk true for any rate. That is a degenerate input, not a realistic case.
- P04 (the itemized wage-statement requirement for any unprovided rest period) is not modelled.
-/

namespace CaliforniaLaw.LAB.S226_75

/-- Facts about an employee's rest periods at a petroleum facility or refinery. Money in cents. -/
structure Case where
  /-- P01, P08: the employee holds a safety-sensitive position (job duties reasonably include responding to emergencies) at a petroleum facility or other refinery (P06, P07). -/
  safetySensitiveAtPetroleumFacilityOrRefinery : Bool := false
  /-- P01: the employee is required to carry and monitor a communication device and respond to emergencies, or is required to remain on employer premises to monitor and respond to emergencies. -/
  requiredToMonitorAndRespond : Bool := false
  /-- P10: the employee is subject to Industrial Welfare Commission Wage Order No. 1. -/
  subjectToWageOrder1 : Bool := false
  /-- P12: the employee is covered by a valid collective bargaining agreement. -/
  coveredByValidCba : Bool := false
  /-- P13: the agreement expressly provides for wages, hours of work and working conditions. -/
  cbaProvidesWagesHoursConditions : Bool := false
  /-- P13: the agreement expressly provides for rest periods. -/
  cbaProvidesRestPeriods : Bool := false
  /-- P13: the agreement provides for final and binding arbitration of disputes about its rest period provisions. -/
  cbaProvidesBindingArbitration : Bool := false
  /-- P13: the agreement provides premium wage rates for all overtime hours worked. -/
  cbaProvidesOvertimePremium : Bool := false
  /-- P13: the agreement's regular hourly rate of pay, in cents. -/
  cbaRegularHourlyRateCents : Nat := 0
  /-- P13: the state minimum wage rate per hour, in cents. -/
  stateMinimumWageCents : Nat := 0
  /-- P14: the case was filed before the effective date of this section (2026-01-01). -/
  caseFiledBeforeEffectiveDate : Bool := false
  /-- P02: the employee is nonexempt. -/
  nonexempt : Bool := true
  /-- P02: number of rest periods the employee was affirmatively required to interrupt to address an emergency, for which no replacement rest period was authorized and permitted reasonably promptly because circumstances did not allow it. -/
  interruptedRestPeriodsNotReplaced : Nat := 0
  /-- P03: the employee's regular rate of pay, per hour, in cents. -/
  employeeRegularRateCents : Nat := 0
  deriving DecidableEq, Repr

-- (f)(2) "... and a regular hourly rate of pay of not less than 30 percent more than the state
-- minimum wage rate." Helper: rate >= 1.3 x minimum, done in whole cents as rate*100 >= min*130.
def cbaRateOk (c : Case) : Bool :=
  decide (c.stateMinimumWageCents * 130 ≤ c.cbaRegularHourlyRateCents * 100)

-- (f)(1) "The employee is covered by a valid collective bargaining agreement."
-- (f)(2) the agreement "expressly provides for the wages, hours of work, and working conditions
-- of employees, and expressly provides for rest periods for those employees, final and binding
-- arbitration of disputes concerning application of its rest period provisions, premium wage
-- rates for all overtime hours worked, and a regular hourly rate of pay of not less than 30
-- percent more than the state minimum wage rate."  (All items are required: the list is joined by "and".)
def cbaQualifies (c : Case) : Bool :=
  c.coveredByValidCba && c.cbaProvidesWagesHoursConditions && c.cbaProvidesRestPeriods &&
    c.cbaProvidesBindingArbitration && c.cbaProvidesOvertimePremium && cbaRateOk c

/-- True if this section applies to the employee, so that the requirement to be relieved of all duties during rest periods does not apply: every condition in (a), (e), (f) holds and the case is not an existing case filed before the effective date. Does NOT cover whether rest periods were otherwise given. -/
-- (a) "the requirement that employees be relieved of all duties during rest periods shall not
-- apply with respect to an employee holding a safety-sensitive position at a petroleum facility
-- or other refinery to the extent that the employee is required to carry and monitor a
-- communication device ... and to respond to emergencies, or is required to remain on employer
-- premises to monitor the premises and respond to emergencies."
-- (e) "This section shall apply only to employees subject to Industrial Welfare Commission Wage Order No. 1."
-- (f) "This section also only applies to an employee specified in subdivision (a) if both of the
-- following conditions are satisfied"
-- (g) "This section shall not apply to existing cases filed before the effective date of this section."
def relievedOfDutiesNotRequired (c : Case) : Bool :=
  c.safetySensitiveAtPetroleumFacilityOrRefinery && c.requiredToMonitorAndRespond &&
    c.subjectToWageOrder1 && cbaQualifies c && !c.caseFiledBeforeEffectiveDate

/-- Total pay in cents owed to the employee under (b) for rest periods not provided after emergency interruption: one hour at the regular rate for each unreplaced interrupted rest period; 0 if the section does not apply or the employee is exempt. Does NOT cover other rest period premiums. -/
-- (b) "If a nonexempt employee covered by this section is affirmatively required to interrupt
-- that employee's rest period to address an emergency, another rest period shall be authorized
-- and permitted reasonably promptly ... If circumstances do not allow for the employee to take
-- such a rest period, the employer shall pay the employee one hour of pay at the employee's
-- regular rate of pay for the rest period that was not provided."
def restPeriodPremiumCents (c : Case) : Nat :=
  if relievedOfDutiesNotRequired c && c.nonexempt
  then c.interruptedRestPeriodsNotReplaced * c.employeeRegularRateCents
  else 0

-- Tests (base: a fully qualifying employee)
#guard relievedOfDutiesNotRequired ({ safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 2080, stateMinimumWageCents := 1600 } : Case) = true
#guard relievedOfDutiesNotRequired ({ safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 2079, stateMinimumWageCents := 1600 } : Case) = false
#guard relievedOfDutiesNotRequired ({ safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 2081, stateMinimumWageCents := 1600 } : Case) = true
#guard relievedOfDutiesNotRequired ({ safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := false, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 2080, stateMinimumWageCents := 1600 } : Case) = false
#guard relievedOfDutiesNotRequired ({ safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := false, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 2080, stateMinimumWageCents := 1600 } : Case) = false
#guard relievedOfDutiesNotRequired ({ safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 2080, stateMinimumWageCents := 1600, caseFiledBeforeEffectiveDate := true } : Case) = false
#guard relievedOfDutiesNotRequired ({ safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := false, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 2080, stateMinimumWageCents := 1600 } : Case) = false
#guard relievedOfDutiesNotRequired ({} : Case) = false
#guard restPeriodPremiumCents ({ safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 2080, stateMinimumWageCents := 1600, interruptedRestPeriodsNotReplaced := 2, employeeRegularRateCents := 2500 } : Case) = 5000
#guard restPeriodPremiumCents ({ safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 2080, stateMinimumWageCents := 1600, interruptedRestPeriodsNotReplaced := 2, employeeRegularRateCents := 2500, nonexempt := false } : Case) = 0
#guard restPeriodPremiumCents ({ interruptedRestPeriodsNotReplaced := 2, employeeRegularRateCents := 2500 } : Case) = 0
#guard restPeriodPremiumCents ({ safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 2080, stateMinimumWageCents := 1600, interruptedRestPeriodsNotReplaced := 0, employeeRegularRateCents := 2500 } : Case) = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions, CBA rate exactly 130% of minimum (P01 P10 P11 P12 P13 P14): 1650 x 1.3 = 2145, not less than 30 percent more
#guard (relievedOfDutiesNotRequired {safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 2145, stateMinimumWageCents := 1650} == true)

-- CBA rate one cent under 130% (P13): less than 30 percent more than minimum
#guard (relievedOfDutiesNotRequired {safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 2144, stateMinimumWageCents := 1650} == false)

-- CBA rate one cent over 130% (P13): above threshold
#guard (relievedOfDutiesNotRequired {safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 2146, stateMinimumWageCents := 1650} == true)

-- not safety-sensitive (P01 P08): must hold safety-sensitive position at petroleum facility or refinery
#guard (relievedOfDutiesNotRequired {requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 4000, stateMinimumWageCents := 1650} == false)

-- not required to monitor and respond (P01): only to the extent required to carry device or remain on premises
#guard (relievedOfDutiesNotRequired {safetySensitiveAtPetroleumFacilityOrRefinery := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 4000, stateMinimumWageCents := 1650} == false)

-- not under Wage Order 1 (P10): applies only to Wage Order 1 employees
#guard (relievedOfDutiesNotRequired {safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 4000, stateMinimumWageCents := 1650} == false)

-- no CBA (P12): must be covered by valid CBA
#guard (relievedOfDutiesNotRequired {safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 4000, stateMinimumWageCents := 1650} == false)

-- CBA lacks wages/hours/conditions (P13): required term missing
#guard (relievedOfDutiesNotRequired {safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 4000, stateMinimumWageCents := 1650} == false)

-- CBA lacks rest periods (P13): required term missing
#guard (relievedOfDutiesNotRequired {safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 4000, stateMinimumWageCents := 1650} == false)

-- CBA lacks binding arbitration (P13): required term missing
#guard (relievedOfDutiesNotRequired {safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 4000, stateMinimumWageCents := 1650} == false)

-- CBA lacks overtime premium (P13): required term missing
#guard (relievedOfDutiesNotRequired {safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaRegularHourlyRateCents := 4000, stateMinimumWageCents := 1650} == false)

-- existing case filed before effective date (P14): does not apply to existing cases
#guard (relievedOfDutiesNotRequired {safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 4000, stateMinimumWageCents := 1650, caseFiledBeforeEffectiveDate := true} == false)

-- premium for three unreplaced rest periods (P02 P03): one hour at 4000 each, 3 x 4000
#guard (restPeriodPremiumCents {safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 4000, stateMinimumWageCents := 1650, interruptedRestPeriodsNotReplaced := 3, employeeRegularRateCents := 4000} == 12000)

-- premium for one unreplaced rest period (P03): one hour of pay
#guard (restPeriodPremiumCents {safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 2500, stateMinimumWageCents := 1650, interruptedRestPeriodsNotReplaced := 1, employeeRegularRateCents := 2500} == 2500)

-- no unreplaced rest periods (P02 P03): nothing owed
#guard (restPeriodPremiumCents {safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 4000, stateMinimumWageCents := 1650, interruptedRestPeriodsNotReplaced := 0, employeeRegularRateCents := 4000} == 0)

-- exempt employee, no premium (P02): (b) covers nonexempt employees
#guard (restPeriodPremiumCents {safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 4000, stateMinimumWageCents := 1650, interruptedRestPeriodsNotReplaced := 3, employeeRegularRateCents := 4000, nonexempt := false} == 0)

-- section does not apply, no premium (P13 P02): not an employee covered by this section
#guard (restPeriodPremiumCents {safetySensitiveAtPetroleumFacilityOrRefinery := true, requiredToMonitorAndRespond := true, subjectToWageOrder1 := true, coveredByValidCba := true, cbaProvidesWagesHoursConditions := true, cbaProvidesRestPeriods := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRegularHourlyRateCents := 2144, stateMinimumWageCents := 1650, interruptedRestPeriodsNotReplaced := 2, employeeRegularRateCents := 4000} == 0)

end CaliforniaLaw.LAB.S226_75
