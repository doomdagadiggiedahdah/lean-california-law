/-!
# Labor Code § 515.6

Status: **passed**

## The law

Stats. 2012, Ch. 46, Sec. 90 (SB 1038, 2011-12 session). In force from 2012-06-27.

**P01** (a) Section 510 shall not apply to any employee who is a licensed physician or surgeon, who is primarily engaged in duties that require licensure pursuant to Chapter 5 (commencing with Section 2000) of Division 2 of the Business and Professions Code, and whose hourly rate of pay is equal to or greater than fifty-five dollars ($55.00).

**P02** The department shall adjust this threshold rate of pay each October 1, to be effective the following January 1, by an amount equal to the percentage increase in the California Consumer Price Index for Urban Wage Earners and Clerical Workers.

**P03** (b) The exemption provided in subdivision (a) shall not apply to an employee employed in a medical internship or
resident program or to a physician employee covered by a valid collective bargaining agreement pursuant to Section 514.
-/

/-!
## Choices made where the text is open

- P03: "a physician employee covered by a valid collective bargaining agreement pursuant to Section 514" is read as the header flag coveredByValidCBA; whether Section 514 coverage needs more than a valid agreement is not stated.
- P02: the adjusted threshold is supplied by the caller in thresholdRateCents; the CPI calculation and rounding are not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P02 CPI adjustment. The threshold is an input (thresholdRateCents), so the code does not compute the adjusted rate for a given date and does not enforce that the threshold can only go up (P02 adjusts by the 'percentage increase'). A caller who supplies the wrong threshold gets the wrong answer.
-/

namespace CaliforniaLaw.LAB.S515_6

/-- Facts about one employee, for the overtime (Section 510) exemption of physicians. -/
structure Case where
  /-- P01: the employee is a licensed physician or surgeon. -/
  isLicensedPhysician : Bool := false
  /-- P01: the employee is primarily engaged in duties that require licensure under Chapter 5 (commencing with Section 2000) of Division 2 of the Business and Professions Code. -/
  primarilyLicensedDuties : Bool := false
  /-- P01: the employee's hourly rate of pay, in cents. -/
  hourlyRateCents : Nat := 0
  /-- P01, P02: the threshold hourly rate in force on the date asked about, in cents. It starts at 5500 ($55.00) and is adjusted each January 1 by the department under P02. -/
  thresholdRateCents : Nat := 5500
  /-- P03: the employee is employed in a medical internship or resident program. -/
  inInternshipOrResidency : Bool := false
  /-- P03: the employee is a physician covered by a valid collective bargaining agreement pursuant to Section 514. -/
  coveredByValidCBA : Bool := false
  deriving DecidableEq, Repr

/-- Whether Section 510 (overtime) does NOT apply to this employee because of this section's exemption (true = exempt from Section 510). It does not say whether the employee is exempt under any other law. -/
/- (a) "Section 510 shall not apply to any employee who is a licensed physician or surgeon, who is primarily engaged in duties that require licensure ..., and whose hourly rate of pay is equal to or greater than fifty-five dollars ($55.00)."
   (b) "The exemption ... shall not apply to an employee employed in a medical internship or resident program or to a physician employee covered by a valid collective bargaining agreement pursuant to Section 514." -/
def exemptFrom510 (c : Case) : Bool :=
  c.isLicensedPhysician && c.primarilyLicensedDuties
    && decide (c.thresholdRateCents ≤ c.hourlyRateCents)
    && !c.inInternshipOrResidency && !c.coveredByValidCBA

def base : Case :=
  { isLicensedPhysician := true, primarilyLicensedDuties := true, hourlyRateCents := 5500 }

#guard exemptFrom510 base == true
#guard exemptFrom510 { base with hourlyRateCents := 5499 } == false
#guard exemptFrom510 { base with hourlyRateCents := 5501 } == true
#guard exemptFrom510 { base with inInternshipOrResidency := true } == false
#guard exemptFrom510 { base with coveredByValidCBA := true } == false
#guard exemptFrom510 { base with isLicensedPhysician := false } == false
#guard exemptFrom510 { base with primarilyLicensedDuties := false } == false
#guard exemptFrom510 { base with thresholdRateCents := 5600 } == false
#guard exemptFrom510 { base with thresholdRateCents := 5600, hourlyRateCents := 5600 } == true
#guard exemptFrom510 {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- at $55.00 (P01): equal to threshold
#guard (exemptFrom510 {isLicensedPhysician := true, primarilyLicensedDuties := true, hourlyRateCents := 5500} == true)

-- at $54.99 (P01): below threshold
#guard (exemptFrom510 {isLicensedPhysician := true, primarilyLicensedDuties := true, hourlyRateCents := 5499} == false)

-- at $55.01 (P01): above threshold
#guard (exemptFrom510 {isLicensedPhysician := true, primarilyLicensedDuties := true, hourlyRateCents := 5501} == true)

-- adjusted threshold met exactly (P01 P02): equal to adjusted threshold
#guard (exemptFrom510 {isLicensedPhysician := true, primarilyLicensedDuties := true, hourlyRateCents := 7000, thresholdRateCents := 7000} == true)

-- adjusted threshold one cent short (P01 P02): below adjusted threshold
#guard (exemptFrom510 {isLicensedPhysician := true, primarilyLicensedDuties := true, hourlyRateCents := 6999, thresholdRateCents := 7000} == false)

-- adjusted threshold one cent over (P01 P02): above adjusted threshold
#guard (exemptFrom510 {isLicensedPhysician := true, primarilyLicensedDuties := true, hourlyRateCents := 7001, thresholdRateCents := 7000} == true)

-- $55 under adjusted threshold (P02): threshold in force governs
#guard (exemptFrom510 {isLicensedPhysician := true, primarilyLicensedDuties := true, hourlyRateCents := 5500, thresholdRateCents := 7000} == false)

-- not licensed (P01): must be licensed physician
#guard (exemptFrom510 {isLicensedPhysician := false, primarilyLicensedDuties := true, hourlyRateCents := 10000} == false)

-- not primarily licensed duties (P01): must primarily do licensed duties
#guard (exemptFrom510 {isLicensedPhysician := true, primarilyLicensedDuties := false, hourlyRateCents := 10000} == false)

-- intern (P03): exemption does not apply to internship/residency
#guard (exemptFrom510 {isLicensedPhysician := true, primarilyLicensedDuties := true, hourlyRateCents := 10000, inInternshipOrResidency := true} == false)

-- CBA (P03): exemption does not apply under CBA
#guard (exemptFrom510 {isLicensedPhysician := true, primarilyLicensedDuties := true, hourlyRateCents := 10000, coveredByValidCBA := true} == false)

-- intern and CBA (P03): both exclusions
#guard (exemptFrom510 {isLicensedPhysician := true, primarilyLicensedDuties := true, hourlyRateCents := 10000, inInternshipOrResidency := true, coveredByValidCBA := true} == false)

-- intern below rate (P01 P03): fails both
#guard (exemptFrom510 {isLicensedPhysician := true, primarilyLicensedDuties := true, hourlyRateCents := 5000, inInternshipOrResidency := true} == false)

-- default (P01): not a physician
#guard (exemptFrom510 {} == false)

end CaliforniaLaw.LAB.S515_6
