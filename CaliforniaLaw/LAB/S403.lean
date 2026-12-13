/-!
# Labor Code § 403

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** If cash is received as a bond it shall be deposited in a savings account in a bank authorized to do business in this State, and may be withdrawn only upon the joint signatures of the employer and the employee or applicant.

**P02** Cash put up as a bond shall be accompanied by an agreement in writing made by the employer and employee or applicant, setting forth the conditions under which the bond is given.
-/

/-!
## Choices made where the text is open

- If no cash was received as a bond, I return true for `cashBondCompliant` (nothing required). Please confirm.
- `withdrawalAllowed` depends only on both signatures; the section says "only upon" joint signatures, which is a necessary condition, not a statement that signatures always suffice.
- "Accompanied by" an agreement (P02) is read as: a written agreement by both parties that states the conditions exists when the cash is put up.
- Results when cash was not received as a bond (cashReceivedAsBond false): the section does not speak to it.
- Whether withdrawal is allowed with both signatures when the cash was never deposited properly.
-/

/-!
## Points a checker marked as unclear or missing

- withdrawalAllowed does not check cashReceivedAsBond. For a non-cash bond the section says nothing, which is harmless.
-/

namespace CaliforniaLaw.LAB.S403

/-- Facts about cash put up as a bond by an employee or applicant (Labor Code 403). -/
structure Case where
  /-- Cash was received as a bond (P01, P02). -/
  cashReceivedAsBond : Bool := true
  /-- The cash has been deposited in a savings account (P01). -/
  depositedInSavingsAccount : Bool := false
  /-- The bank holding the account is authorized to do business in California (P01). -/
  bankAuthorizedInCalifornia : Bool := false
  /-- The employer has signed the withdrawal request (P01). -/
  employerSignedWithdrawal : Bool := false
  /-- The employee or applicant has signed the withdrawal request (P01). -/
  employeeOrApplicantSignedWithdrawal : Bool := false
  /-- A written agreement made by both the employer and the employee or applicant accompanies the cash (P02). -/
  writtenAgreementByBothParties : Bool := false
  /-- That written agreement sets out the conditions under which the bond is given (P02). -/
  agreementSetsConditions : Bool := false
  deriving DecidableEq, Repr

/-- True if the cash bond was handled as the section requires: deposited in a savings account at a California-authorized bank (P01), and accompanied by a written two-party agreement stating the conditions (P02). Says nothing about withdrawals or the return of the bond (see other sections). -/
/- "If cash is received as a bond it shall be deposited in a savings account in a bank authorized to do
   business in this State" and "Cash put up as a bond shall be accompanied by an agreement in writing made
   by the employer and employee or applicant, setting forth the conditions under which the bond is given."
   If no cash was received as a bond the section does not bite, so the result is true. -/
def cashBondCompliant (c : Case) : Bool :=
  !c.cashReceivedAsBond ||
  (c.depositedInSavingsAccount && c.bankAuthorizedInCalifornia &&
   c.writtenAgreementByBothParties && c.agreementSetsConditions)

/-- True if the cash may be withdrawn from the account: only with the joint signatures of the employer and the employee or applicant (P01). Does NOT cover when the bond must be returned. -/
/- "may be withdrawn only upon the joint signatures of the employer and the employee or applicant." -/
def withdrawalAllowed (c : Case) : Bool :=
  c.employerSignedWithdrawal && c.employeeOrApplicantSignedWithdrawal

#guard cashBondCompliant { depositedInSavingsAccount := true, bankAuthorizedInCalifornia := true, writtenAgreementByBothParties := true, agreementSetsConditions := true } == true
#guard cashBondCompliant { bankAuthorizedInCalifornia := true, writtenAgreementByBothParties := true, agreementSetsConditions := true } == false
#guard cashBondCompliant { depositedInSavingsAccount := true, writtenAgreementByBothParties := true, agreementSetsConditions := true } == false
#guard cashBondCompliant { depositedInSavingsAccount := true, bankAuthorizedInCalifornia := true, agreementSetsConditions := true } == false
#guard cashBondCompliant { depositedInSavingsAccount := true, bankAuthorizedInCalifornia := true, writtenAgreementByBothParties := true } == false
#guard cashBondCompliant { cashReceivedAsBond := false } == true
#guard cashBondCompliant {} == false
#guard withdrawalAllowed { employerSignedWithdrawal := true, employeeOrApplicantSignedWithdrawal := true } == true
#guard withdrawalAllowed { employerSignedWithdrawal := true } == false
#guard withdrawalAllowed { employeeOrApplicantSignedWithdrawal := true } == false
#guard withdrawalAllowed {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fully compliant (P01 P02): all requirements
#guard (cashBondCompliant {depositedInSavingsAccount := true, bankAuthorizedInCalifornia := true, writtenAgreementByBothParties := true, agreementSetsConditions := true} == true)

-- not deposited (P01): must be deposited in savings account
#guard (cashBondCompliant {depositedInSavingsAccount := false, bankAuthorizedInCalifornia := true, writtenAgreementByBothParties := true, agreementSetsConditions := true} == false)

-- bank not authorized (P01): bank must be authorized in this State
#guard (cashBondCompliant {depositedInSavingsAccount := true, bankAuthorizedInCalifornia := false, writtenAgreementByBothParties := true, agreementSetsConditions := true} == false)

-- no written agreement (P02): written agreement required
#guard (cashBondCompliant {depositedInSavingsAccount := true, bankAuthorizedInCalifornia := true, writtenAgreementByBothParties := false, agreementSetsConditions := false} == false)

-- agreement without conditions (P02): must set forth conditions
#guard (cashBondCompliant {depositedInSavingsAccount := true, bankAuthorizedInCalifornia := true, writtenAgreementByBothParties := true, agreementSetsConditions := false} == false)

-- agreement but not deposited (P01 P02): deposit required too
#guard (cashBondCompliant {writtenAgreementByBothParties := true, agreementSetsConditions := true} == false)

-- joint signatures (P01): joint signatures
#guard (withdrawalAllowed {depositedInSavingsAccount := true, bankAuthorizedInCalifornia := true, employerSignedWithdrawal := true, employeeOrApplicantSignedWithdrawal := true} == true)

-- employer only (P01): employee must also sign
#guard (withdrawalAllowed {depositedInSavingsAccount := true, bankAuthorizedInCalifornia := true, employerSignedWithdrawal := true, employeeOrApplicantSignedWithdrawal := false} == false)

-- employee only (P01): employer must also sign
#guard (withdrawalAllowed {depositedInSavingsAccount := true, bankAuthorizedInCalifornia := true, employerSignedWithdrawal := false, employeeOrApplicantSignedWithdrawal := true} == false)

-- all failing (P01 P02): nothing done
#guard (cashBondCompliant {} == false)

-- no signatures (P01): joint signatures required
#guard (withdrawalAllowed {depositedInSavingsAccount := true, bankAuthorizedInCalifornia := true} == false)

-- employer only, full compliance otherwise (P01 P02): agreement does not replace joint signatures
#guard (withdrawalAllowed {depositedInSavingsAccount := true, bankAuthorizedInCalifornia := true, writtenAgreementByBothParties := true, agreementSetsConditions := true, employerSignedWithdrawal := true} == false)

end CaliforniaLaw.LAB.S403
