/-!
# Labor Code § 404

Status: **passed**

## The law

Stats. 1982, Ch. 497, Sec. 133. In force from 1983-07-01.

**P01** Any money put up as a bond under Sections 401, 402 and 403:

**P02** (a) Is not subject to enforcement of a money judgment except in an action between the employer and the employee or applicant, or their successors or assigns.

**P03** (b) Shall be returned to the employee or applicant together with accrued interest thereon, immediately upon the return of the money or property entrusted to the employee or applicant and upon the fulfillment of the agreement, subject only to the deduction necessary to balance accounts between the employer and employee or applicant.
-/

/-!
## Choices made where the text is open

- P03: both the return of the entrusted items and fulfilment of the agreement are required ("and"); I did not allow either alone.
- If money is not a bond under Sections 401-403, section 404 says nothing; I return false and 0 rather than a legal answer for such money.
- P03: "subject only to the deduction necessary to balance accounts" is taken as the header's balancing amount, with no check that it is really necessary.
- Money that was not put up as a bond under Sections 401 to 403: the section says nothing about it, so neither function's result is forced.
-/

/-!
## Points a checker marked as unclear or missing

- When the balancing deduction exceeds bond plus interest, the result is floored at 0. The section does not address the excess; that is a fair reading.
-/

namespace CaliforniaLaw.LAB.S404

/-- Facts about money put up as a bond under Labor Code 401, 402 or 403 (Labor Code 404). -/
structure Case where
  /-- The money was put up as a bond under Sections 401, 402 or 403 (P01). -/
  isBondUnder401To403 : Bool := true
  /-- The proceeding seeking to enforce a money judgment against the bond is an action between the employer and the employee or applicant, or their successors or assigns (P02). -/
  actionBetweenEmployerAndEmployeeOrSuccessors : Bool := false
  /-- The money or property entrusted to the employee or applicant has been returned (P03). -/
  entrustedItemsReturned : Bool := false
  /-- The agreement has been fulfilled (P03). -/
  agreementFulfilled : Bool := false
  /-- Principal of the bond, in cents (P03). -/
  bondCents : Nat := 0
  /-- Interest accrued on the bond, in cents (P03). -/
  accruedInterestCents : Nat := 0
  /-- Amount necessary to deduct to balance accounts between employer and employee or applicant, in cents (P03). -/
  balancingDeductionCents : Nat := 0
  deriving DecidableEq, Repr

/-- True if the bond money is subject to enforcement of a money judgment (only in an action between the employer and the employee or applicant, or their successors or assigns) (P02). -/
-- P02: "Is not subject to enforcement of a money judgment except in an action between the employer and the employee or applicant, or their successors or assigns."
-- Not a bond under 401-403: the section does not apply, and I return false (it is not "bond money").
def subjectToMoneyJudgmentEnforcement (c : Case) : Bool :=
  c.isBondUnder401To403 && c.actionBetweenEmployerAndEmployeeOrSuccessors

/-- Cents that must be returned immediately to the employee or applicant: bond plus accrued interest minus the balancing deduction (not below 0), if the entrusted items were returned and the agreement fulfilled; otherwise 0 (P03). Does NOT say when it is due beyond "immediately". -/
-- P03: "Shall be returned to the employee or applicant together with accrued interest thereon, immediately upon the return of the money or property entrusted ... and upon the fulfillment of the agreement, subject only to the deduction necessary to balance accounts"
def amountToReturnCents (c : Case) : Nat :=
  if c.isBondUnder401To403 && c.entrustedItemsReturned && c.agreementFulfilled then
    (c.bondCents + c.accruedInterestCents) - c.balancingDeductionCents
  else 0

#guard subjectToMoneyJudgmentEnforcement { actionBetweenEmployerAndEmployeeOrSuccessors := true }
#guard !subjectToMoneyJudgmentEnforcement {}
#guard !subjectToMoneyJudgmentEnforcement { isBondUnder401To403 := false, actionBetweenEmployerAndEmployeeOrSuccessors := true }
#guard amountToReturnCents { entrustedItemsReturned := true, agreementFulfilled := true, bondCents := 10000, accruedInterestCents := 500, balancingDeductionCents := 2000 } == 8500
#guard amountToReturnCents { entrustedItemsReturned := true, agreementFulfilled := true, bondCents := 10000, accruedInterestCents := 500 } == 10500
#guard amountToReturnCents { entrustedItemsReturned := true, agreementFulfilled := true, bondCents := 10000, accruedInterestCents := 500, balancingDeductionCents := 10500 } == 0
#guard amountToReturnCents { entrustedItemsReturned := true, agreementFulfilled := true, bondCents := 10000, accruedInterestCents := 500, balancingDeductionCents := 10501 } == 0
#guard amountToReturnCents { entrustedItemsReturned := true, agreementFulfilled := true, bondCents := 10000, accruedInterestCents := 500, balancingDeductionCents := 10499 } == 1
#guard amountToReturnCents { entrustedItemsReturned := true, agreementFulfilled := false, bondCents := 10000 } == 0
#guard amountToReturnCents { entrustedItemsReturned := false, agreementFulfilled := true, bondCents := 10000 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- third-party enforcement (P01 P02): not an action between employer and employee
#guard (subjectToMoneyJudgmentEnforcement {} == false)

-- employer-employee action (P02): the one exception
#guard (subjectToMoneyJudgmentEnforcement {actionBetweenEmployerAndEmployeeOrSuccessors := true} == true)

-- return with interest and deduction (P03): 10000 + 500 - 2000
#guard (amountToReturnCents {entrustedItemsReturned := true, agreementFulfilled := true, bondCents := 10000, accruedInterestCents := 500, balancingDeductionCents := 2000} == 8500)

-- return full, no deduction (P03): bond plus interest
#guard (amountToReturnCents {entrustedItemsReturned := true, agreementFulfilled := true, bondCents := 10000, accruedInterestCents := 500} == 10500)

-- items not returned (P03): both conditions required
#guard (amountToReturnCents {entrustedItemsReturned := false, agreementFulfilled := true, bondCents := 10000, accruedInterestCents := 500} == 0)

-- agreement not fulfilled (P03): both conditions required
#guard (amountToReturnCents {entrustedItemsReturned := true, agreementFulfilled := false, bondCents := 10000, accruedInterestCents := 500} == 0)

-- neither condition (P03): both conditions required
#guard (amountToReturnCents {bondCents := 10000, accruedInterestCents := 500} == 0)

-- deduction equals total (P03): 10500 - 10500
#guard (amountToReturnCents {entrustedItemsReturned := true, agreementFulfilled := true, bondCents := 10000, accruedInterestCents := 500, balancingDeductionCents := 10500} == 0)

-- deduction one under total (P03): 10500 - 10499
#guard (amountToReturnCents {entrustedItemsReturned := true, agreementFulfilled := true, bondCents := 10000, accruedInterestCents := 500, balancingDeductionCents := 10499} == 1)

-- deduction over total (P03): not below zero
#guard (amountToReturnCents {entrustedItemsReturned := true, agreementFulfilled := true, bondCents := 10000, accruedInterestCents := 500, balancingDeductionCents := 10501} == 0)

-- zero interest (P03): 7500 - 2500
#guard (amountToReturnCents {entrustedItemsReturned := true, agreementFulfilled := true, bondCents := 7500, balancingDeductionCents := 2500} == 5000)

-- enforcement action and return together (P02 P03): exception does not depend on return
#guard (subjectToMoneyJudgmentEnforcement {actionBetweenEmployerAndEmployeeOrSuccessors := true, entrustedItemsReturned := true, agreementFulfilled := true, bondCents := 10000} == true)

end CaliforniaLaw.LAB.S404
