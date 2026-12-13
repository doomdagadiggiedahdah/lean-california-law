/-!
# Labor Code § 1164.11

Status: **passed**

## The law

Stats. 2002, Ch. 1146, Sec. 3 (AB 2596, 2001-02 session). In force from 2003-01-01.

**P01** A demand made pursuant to paragraph (1) of subdivision (a) of Section 1164 may be made only in cases which meet all of the following criteria: (a) the parties have failed to reach agreement for at least one year after the date on which the labor organization made its initial request to bargain, (b) the employer has committed an unfair labor practice, and (c) the parties have not previously had a binding contract between them.
-/

/-!
## Points a checker marked as unclear or missing

- daysWithoutAgreement counts up to the date of the demand. The section says 'failed to reach agreement for at least one year after' the request. Measuring at the time of the demand is a reasonable reading.
- The code counts 'one year' (P01(a)) as a fixed 365 days. When the period includes February 29, one year after the initial request is 366 days. In that case 365 days is short of one year, but the code allows the demand. The facts do not record calendar dates, so this case cannot be written as an expression.
-/

namespace CaliforniaLaw.LAB.S1164_11

/-- Facts about a demand under Labor Code 1164(a)(1) (LAB 1164.11). -/
structure Case where
  /-- P01(a): days from the labor organization's initial request to bargain until the date of the demand, during which the parties had failed to reach agreement. -/
  daysWithoutAgreement : Nat := 0
  /-- P01(b): the employer has committed an unfair labor practice. -/
  employerCommittedULP : Bool := false
  /-- P01(c): the parties have previously had a binding contract between them. -/
  hadPriorBindingContract : Bool := false
  deriving DecidableEq, Repr

/-- P01: whether the demand may be made (true only if all three criteria are met; "one year" is taken as 365 days). Does not cover the merits of the demand. -/
-- "may be made only in cases which meet all of the following criteria: (a) the parties have
-- failed to reach agreement for at least one year after the date on which the labor organization
-- made its initial request to bargain, (b) the employer has committed an unfair labor practice,
-- and (c) the parties have not previously had a binding contract between them."
def demandMayBeMade (c : Case) : Bool :=
  decide (c.daysWithoutAgreement ≥ 365) && c.employerCommittedULP && !c.hadPriorBindingContract

#guard demandMayBeMade { daysWithoutAgreement := 365, employerCommittedULP := true } = true
#guard demandMayBeMade { daysWithoutAgreement := 364, employerCommittedULP := true } = false
#guard demandMayBeMade { daysWithoutAgreement := 366, employerCommittedULP := true } = true
#guard demandMayBeMade { daysWithoutAgreement := 365 } = false
#guard demandMayBeMade { daysWithoutAgreement := 365, employerCommittedULP := true, hadPriorBindingContract := true } = false
#guard demandMayBeMade {} = false
#guard demandMayBeMade { daysWithoutAgreement := 1000, employerCommittedULP := true } = true
#guard demandMayBeMade { daysWithoutAgreement := 0, employerCommittedULP := true } = false
#guard demandMayBeMade { daysWithoutAgreement := 400, hadPriorBindingContract := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly one year, ULP, no prior contract (P01): all three criteria met
#guard (demandMayBeMade {daysWithoutAgreement := 365, employerCommittedULP := true} == true)

-- 364 days (P01): less than one year
#guard (demandMayBeMade {daysWithoutAgreement := 364, employerCommittedULP := true} == false)

-- 366 days (P01): over one year
#guard (demandMayBeMade {daysWithoutAgreement := 366, employerCommittedULP := true} == true)

-- 730 days (P01): at least one year
#guard (demandMayBeMade {daysWithoutAgreement := 730, employerCommittedULP := true} == true)

-- long time, no ULP (P01): criterion (b) unmet
#guard (demandMayBeMade {daysWithoutAgreement := 1000} == false)

-- long time, ULP, prior contract (P01): criterion (c) unmet
#guard (demandMayBeMade {daysWithoutAgreement := 1000, employerCommittedULP := true, hadPriorBindingContract := true} == false)

-- one year, ULP, prior contract (P01): criterion (c) unmet
#guard (demandMayBeMade {daysWithoutAgreement := 365, employerCommittedULP := true, hadPriorBindingContract := true} == false)

-- one year, no ULP, prior contract (P01): (b) and (c) unmet
#guard (demandMayBeMade {daysWithoutAgreement := 365, hadPriorBindingContract := true} == false)

-- 0 days, ULP (P01): criterion (a) unmet
#guard (demandMayBeMade {daysWithoutAgreement := 0, employerCommittedULP := true} == false)

-- 364 days, ULP, prior contract (P01): (a) and (c) unmet
#guard (demandMayBeMade {daysWithoutAgreement := 364, employerCommittedULP := true, hadPriorBindingContract := true} == false)

-- 366 days, no ULP (P01): criterion (b) unmet
#guard (demandMayBeMade {daysWithoutAgreement := 366} == false)

-- all defaults (P01): 0 days and no ULP
#guard (demandMayBeMade {} == false)

end CaliforniaLaw.LAB.S1164_11
