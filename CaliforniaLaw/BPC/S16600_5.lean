/-!
# Business and Professions Code § 16600.5

Status: **passed**

## The law

Stats. 2023, Ch. 157, Sec. 2 (SB 699, 2023-24 session). In force from 2024-01-01.

**P01** (a) Any contract that is void under this chapter is unenforceable regardless of where and when the contract was signed.

**P02** (b) An employer or former employer shall not attempt to enforce a contract that is void under this chapter regardless of whether the contract was signed and the employment was maintained outside of California.

**P03** (c) An employer shall not enter into a contract with an employee or prospective employee that includes a provision that is void under this chapter.

**P04** (d) An employer that enters into a contract that is void under this
chapter or attempts to enforce a contract that is void under this chapter commits a civil violation.

**P05** (e) (1) An employee, former employee, or prospective employee may bring a private action to enforce this chapter for injunctive relief or the recovery of actual damages, or both.

**P06** (2) In addition to the remedies
described in paragraph (1), a prevailing employee, former employee, or prospective employee in an action based on a violation of this chapter shall be entitled to recover reasonable attorney’s fees and costs.
-/

/-!
## Choices made where the text is open

- (c) bars entering a contract "that includes a provision that is void"; (d) says "a contract that is void". I treat both as the same thing, using the header's single contractVoid fact.
- Fees under (e)(2) depend on "an action based on a violation of this chapter". I rely on the header's claimantPrevailed fact for that and do not separately require a civil violation by the employer. Is that right?
- The header has no fact for whether the action sought injunctive relief or damages, so those remedies in (e)(1) are not modelled.
- A listed claimant flagged as prevailing when the case shows no void contract or no act by the employer: whether fees still follow from the "prevailed" flag alone is not settled.
-/

/-!
## Points a checker marked as unclear or missing

- The P05 right to bring a private action for injunctive relief and/or actual damages, without needing to prevail, is not modelled by any function.
- P01 (unenforceability regardless of where and when the contract was signed) has no output of its own. The 'when signed' aspect, such as signing before the effective date, is not represented.
-/

namespace CaliforniaLaw.BPC.S16600_5

/-- Who the plaintiff is (P05). -/
inductive Claimant where
  | employee
  | formerEmployee
  | prospectiveEmployee
  | other
  deriving DecidableEq, Repr

/-- One employer's dealings with one contract (P01-P06). -/
structure Case where
  /-- The contract (or a provision of it) is void under Chapter 1 of the Business and Professions Code (the chapter containing this section). Whether it is void is decided by that chapter; here it is a given yes/no. (P01) -/
  contractVoid : Bool := false
  /-- The employer or former employer entered into the contract with an employee or prospective employee (P03, P04). -/
  employerEnteredContract : Bool := false
  /-- The employer or former employer attempted to enforce the contract (P02, P04). -/
  employerAttemptedEnforce : Bool := false
  /-- The contract was signed or the employment maintained outside California (P01, P02). This does not change the result. -/
  signedOrWorkedOutsideCalifornia : Bool := false
  /-- Who is bringing a private action (P05). -/
  claimant : Claimant := Claimant.other
  /-- The claimant is a prevailing party in an action based on a violation of this chapter (P06). -/
  claimantPrevailed : Bool := false
  deriving DecidableEq, Repr

/-- Does the employer commit a civil violation under (d)? 1 = yes, 0 = no. Does NOT cover amount of any penalty or damages. -/
-- "(d) An employer that enters into a contract that is void under this chapter or attempts to
-- enforce a contract that is void under this chapter commits a civil violation."
-- Also (b) "shall not attempt to enforce ... regardless of whether the contract was signed and the
-- employment was maintained outside of California" and (c) "shall not enter into a contract ...
-- that includes a provision that is void". Location does not matter.
def civilViolation (c : Case) : Nat :=
  if c.contractVoid && (c.employerEnteredContract || c.employerAttemptedEnforce) then 1 else 0

/-- (e)(1): an "employee, former employee, or prospective employee" may sue. -/
def claimantQualifies (k : Claimant) : Bool :=
  match k with
  | Claimant.other => false
  | _ => true

/-- Is the claimant entitled to recover reasonable attorney's fees and costs under (e)(2)? 1 = yes, 0 = no. Does NOT cover the amount. -/
-- "a prevailing employee, former employee, or prospective employee in an action based on a
-- violation of this chapter shall be entitled to recover reasonable attorney's fees and costs."
def feesEntitled (c : Case) : Nat :=
  if claimantQualifies c.claimant && c.claimantPrevailed then 1 else 0

#guard civilViolation {} == 0
#guard civilViolation { contractVoid := true, employerEnteredContract := true } == 1
#guard civilViolation { contractVoid := true, employerAttemptedEnforce := true } == 1
#guard civilViolation { contractVoid := true } == 0
#guard civilViolation { employerEnteredContract := true, employerAttemptedEnforce := true } == 0
#guard civilViolation { contractVoid := true, employerAttemptedEnforce := true, signedOrWorkedOutsideCalifornia := true } == 1
#guard feesEntitled { claimant := Claimant.employee, claimantPrevailed := true } == 1
#guard feesEntitled { claimant := Claimant.formerEmployee, claimantPrevailed := true } == 1
#guard feesEntitled { claimant := Claimant.prospectiveEmployee, claimantPrevailed := true } == 1
#guard feesEntitled { claimant := Claimant.employee, claimantPrevailed := false } == 0
#guard feesEntitled { claimant := Claimant.other, claimantPrevailed := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing (P04): no void contract, no act
#guard (civilViolation {} == 0)

-- entered void contract (P03 P04): entering into a void contract is a civil violation
#guard (civilViolation {contractVoid := true, employerEnteredContract := true} == 1)

-- attempted to enforce void contract (P02 P04): attempting to enforce a void contract is a civil violation
#guard (civilViolation {contractVoid := true, employerAttemptedEnforce := true} == 1)

-- entered and enforced (P04): violation; result is yes/no
#guard (civilViolation {contractVoid := true, employerEnteredContract := true, employerAttemptedEnforce := true} == 1)

-- valid contract entered and enforced (P04): contract not void
#guard (civilViolation {employerEnteredContract := true, employerAttemptedEnforce := true} == 0)

-- void contract, no act by employer (P04): neither entered nor attempted to enforce
#guard (civilViolation {contractVoid := true} == 0)

-- enforce out-of-state void contract (P01 P02 P04): regardless of where signed or employment maintained
#guard (civilViolation {contractVoid := true, employerAttemptedEnforce := true, signedOrWorkedOutsideCalifornia := true} == 1)

-- entered void contract outside California (P01 P04): location does not change result
#guard (civilViolation {contractVoid := true, employerEnteredContract := true, signedOrWorkedOutsideCalifornia := true} == 1)

-- prevailing employee fees (P06): prevailing employee entitled to fees and costs
#guard (feesEntitled {contractVoid := true, employerEnteredContract := true, claimant := Claimant.employee, claimantPrevailed := true} == 1)

-- prevailing former employee fees (P06): former employee listed
#guard (feesEntitled {contractVoid := true, employerAttemptedEnforce := true, claimant := Claimant.formerEmployee, claimantPrevailed := true} == 1)

-- prevailing prospective employee fees (P06): prospective employee listed
#guard (feesEntitled {contractVoid := true, employerEnteredContract := true, claimant := Claimant.prospectiveEmployee, claimantPrevailed := true} == 1)

-- prevailing other party (P05 P06): only employees, former and prospective employees are entitled
#guard (feesEntitled {contractVoid := true, employerEnteredContract := true, claimant := Claimant.other, claimantPrevailed := true} == 0)

-- employee did not prevail (P06): fees only to a prevailing claimant
#guard (feesEntitled {contractVoid := true, employerEnteredContract := true, claimant := Claimant.employee, claimantPrevailed := false} == 0)

-- prevailing employee out of state (P01 P06): location does not change result
#guard (feesEntitled {contractVoid := true, employerAttemptedEnforce := true, signedOrWorkedOutsideCalifornia := true, claimant := Claimant.employee, claimantPrevailed := true} == 1)

end CaliforniaLaw.BPC.S16600_5
