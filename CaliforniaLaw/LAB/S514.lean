/-!
# Labor Code § 514

Status: **passed**

## The law

Stats. 2001, Ch. 148, Sec. 1 (SB 1208, 2001-02 session). In force from 2002-01-01.

**P01** Sections 510 and 511 do not apply to an employee covered by a valid collective bargaining agreement if the agreement expressly provides for the wages, hours of work, and working conditions of the employees, and if the agreement provides premium wage rates for all overtime hours worked and a regular hourly rate of pay for those employees of not less than 30 percent more than the state minimum wage.
-/

/-!
## Choices made where the text is open

- "not less than 30 percent more than the state minimum wage" is read as regular rate >= 1.30 x minimum wage, with no rounding of cents.
- "premium wage rates for all overtime hours worked" is taken as a single yes/no fact from the header.
- Does "valid" collective bargaining agreement need any further test? Taken as given in the facts.
- Whether "of not less than 30 percent more than the state minimum wage" also modifies the premium overtime rates; only the regular hourly rate is tested against it.
- A state minimum wage of 0 is meaningless and is left out.
-/

namespace CaliforniaLaw.LAB.S514

/-- An employee possibly exempt from Labor Code 510 and 511 overtime (P01). -/
structure Case where
  /-- Employee is covered by a valid collective bargaining agreement (P01). -/
  coveredByValidCBA : Bool := false
  /-- The agreement expressly provides for wages, hours of work and working conditions of the employees (P01). -/
  expresslyProvidesWagesHoursConditions : Bool := false
  /-- The agreement provides premium wage rates for ALL overtime hours worked (P01). -/
  premiumRatesForAllOvertime : Bool := false
  /-- Employees' regular hourly rate of pay under the agreement, in cents (P01). -/
  regularHourlyRateCents : Nat := 0
  /-- State minimum wage per hour at the relevant time, in cents (P01). -/
  stateMinimumWageCents : Nat := 0
  deriving DecidableEq, Repr

/-- True if Sections 510 and 511 do not apply to the employee: valid CBA, express terms, premium overtime rates for
all overtime hours, and regular hourly rate not less than 30 percent above the state minimum wage (P01).
Does not cover other overtime exemptions. -/
-- "Sections 510 and 511 do not apply to an employee covered by a valid collective bargaining agreement
-- if the agreement expressly provides for the wages, hours of work, and working conditions of the
-- employees, and if the agreement provides premium wage rates for all overtime hours worked and a
-- regular hourly rate of pay for those employees of not less than 30 percent more than the state minimum wage."
-- All conditions are conjunctive. Rate >= 130% of minimum, compared as rate*100 >= min*130 (no rounding).
def sections510And511DoNotApply (c : Case) : Bool :=
  c.coveredByValidCBA && c.expresslyProvidesWagesHoursConditions && c.premiumRatesForAllOvertime &&
    decide (c.regularHourlyRateCents * 100 ≥ c.stateMinimumWageCents * 130)

#guard sections510And511DoNotApply { coveredByValidCBA := true, expresslyProvidesWagesHoursConditions := true, premiumRatesForAllOvertime := true, regularHourlyRateCents := 1300, stateMinimumWageCents := 1000 } == true
#guard sections510And511DoNotApply { coveredByValidCBA := true, expresslyProvidesWagesHoursConditions := true, premiumRatesForAllOvertime := true, regularHourlyRateCents := 1299, stateMinimumWageCents := 1000 } == false
#guard sections510And511DoNotApply { coveredByValidCBA := true, expresslyProvidesWagesHoursConditions := true, premiumRatesForAllOvertime := true, regularHourlyRateCents := 1301, stateMinimumWageCents := 1000 } == true
#guard sections510And511DoNotApply { coveredByValidCBA := false, expresslyProvidesWagesHoursConditions := true, premiumRatesForAllOvertime := true, regularHourlyRateCents := 2000, stateMinimumWageCents := 1000 } == false
#guard sections510And511DoNotApply { coveredByValidCBA := true, expresslyProvidesWagesHoursConditions := false, premiumRatesForAllOvertime := true, regularHourlyRateCents := 2000, stateMinimumWageCents := 1000 } == false
#guard sections510And511DoNotApply { coveredByValidCBA := true, expresslyProvidesWagesHoursConditions := true, premiumRatesForAllOvertime := false, regularHourlyRateCents := 2000, stateMinimumWageCents := 1000 } == false
#guard sections510And511DoNotApply { coveredByValidCBA := true, expresslyProvidesWagesHoursConditions := true, premiumRatesForAllOvertime := true, regularHourlyRateCents := 0, stateMinimumWageCents := 0 } == true
#guard sections510And511DoNotApply {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly 30 percent above, 1600 min (P01): 1600 x 1.3 = 2080; not less than
#guard (sections510And511DoNotApply {coveredByValidCBA := true, expresslyProvidesWagesHoursConditions := true, premiumRatesForAllOvertime := true, regularHourlyRateCents := 2080, stateMinimumWageCents := 1600} == true)

-- one cent under 30 percent (P01): 2079 < 2080
#guard (sections510And511DoNotApply {coveredByValidCBA := true, expresslyProvidesWagesHoursConditions := true, premiumRatesForAllOvertime := true, regularHourlyRateCents := 2079, stateMinimumWageCents := 1600} == false)

-- one cent over 30 percent (P01): 2081 > 2080
#guard (sections510And511DoNotApply {coveredByValidCBA := true, expresslyProvidesWagesHoursConditions := true, premiumRatesForAllOvertime := true, regularHourlyRateCents := 2081, stateMinimumWageCents := 1600} == true)

-- fractional threshold, below (P01): 1601 x 1.3 = 2081.3; 2081 is less
#guard (sections510And511DoNotApply {coveredByValidCBA := true, expresslyProvidesWagesHoursConditions := true, premiumRatesForAllOvertime := true, regularHourlyRateCents := 2081, stateMinimumWageCents := 1601} == false)

-- fractional threshold, above (P01): 2082 >= 2081.3
#guard (sections510And511DoNotApply {coveredByValidCBA := true, expresslyProvidesWagesHoursConditions := true, premiumRatesForAllOvertime := true, regularHourlyRateCents := 2082, stateMinimumWageCents := 1601} == true)

-- exactly at, 1000 min (P01): 1000 x 1.3 = 1300
#guard (sections510And511DoNotApply {coveredByValidCBA := true, expresslyProvidesWagesHoursConditions := true, premiumRatesForAllOvertime := true, regularHourlyRateCents := 1300, stateMinimumWageCents := 1000} == true)

-- only 29.9 percent above (P01): 1299 < 1300
#guard (sections510And511DoNotApply {coveredByValidCBA := true, expresslyProvidesWagesHoursConditions := true, premiumRatesForAllOvertime := true, regularHourlyRateCents := 1299, stateMinimumWageCents := 1000} == false)

-- rate equal to minimum wage (P01): not 30 percent more
#guard (sections510And511DoNotApply {coveredByValidCBA := true, expresslyProvidesWagesHoursConditions := true, premiumRatesForAllOvertime := true, regularHourlyRateCents := 1600, stateMinimumWageCents := 1600} == false)

-- no valid CBA (P01): must be covered by valid CBA
#guard (sections510And511DoNotApply {coveredByValidCBA := false, expresslyProvidesWagesHoursConditions := true, premiumRatesForAllOvertime := true, regularHourlyRateCents := 3000, stateMinimumWageCents := 1600} == false)

-- not express terms (P01): agreement must expressly provide wages, hours, conditions
#guard (sections510And511DoNotApply {coveredByValidCBA := true, expresslyProvidesWagesHoursConditions := false, premiumRatesForAllOvertime := true, regularHourlyRateCents := 3000, stateMinimumWageCents := 1600} == false)

-- no premium for all overtime (P01): premium rates for all overtime hours required
#guard (sections510And511DoNotApply {coveredByValidCBA := true, expresslyProvidesWagesHoursConditions := true, premiumRatesForAllOvertime := false, regularHourlyRateCents := 3000, stateMinimumWageCents := 1600} == false)

-- defaults (P01): no CBA
#guard (sections510And511DoNotApply {regularHourlyRateCents := 3000, stateMinimumWageCents := 1600} == false)

-- no premium and rate too low (P01): two conditions fail
#guard (sections510And511DoNotApply {coveredByValidCBA := true, expresslyProvidesWagesHoursConditions := true, premiumRatesForAllOvertime := false, regularHourlyRateCents := 2079, stateMinimumWageCents := 1600} == false)

-- high rate, all met (P01): 1650 x 1.3 = 2145; 5000 above
#guard (sections510And511DoNotApply {coveredByValidCBA := true, expresslyProvidesWagesHoursConditions := true, premiumRatesForAllOvertime := true, regularHourlyRateCents := 5000, stateMinimumWageCents := 1650} == true)

end CaliforniaLaw.LAB.S514
