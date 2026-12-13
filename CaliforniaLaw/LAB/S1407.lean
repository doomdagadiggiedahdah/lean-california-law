/-!
# Labor Code § 1407

Status: **passed**

## The law

Stats. 2002, Ch. 780, Sec. 1 (AB 2957, 2001-02 session). In force from 2003-01-01.

**P01** (a) Payments to a person under subdivision (a) of Section 1402 by an employer who has failed to provide the advance notice of facility closure required by this chapter or the federal Worker Adjustment and Retraining Notification Act (29 U.S.C.

**P02** Sec. 2101 et seq.) may not be construed as wages or compensation for personal services under Article 2 (commencing with Section 926) of Chapter 4 of Part 1 of Division 1 of the Unemployment Insurance Code.

**P03** (b) Benefits payable under Chapter 5
(commencing with Section 1251) of Part 1 of Division 1 of the Unemployment Insurance Code may not be denied or reduced because of the receipt of payments related to an employer’s violation of this chapter or the federal Worker Adjustment and Retraining Notification Act (29 U.S.C.

**P04** Sec. 2101 et seq.).
-/

/-!
## Choices made where the text is open

- paymentRelatedToViolation is a separate fact from paidUnder1402a and employerFailedAdvanceNotice; I did not infer one from the other. Should a 1402(a) payment after a failed notice count as "related to" the violation for (b)?
- Subdivision (a) does not say whether payments are wages for other purposes (for example tax); the function returns none outside the stated case.
- Subdivision (b) bars denial or reduction "because of" the payment; reduction for other reasons is not modelled, so the result is some 0 only for the payment-based reduction.
- A 1402(a) payment by an employer who failed to give notice, but with paymentRelatedToViolation false: such a payment would seem to be related to the violation by its nature, so whether (b) applies is unclear; left out.
-/

namespace CaliforniaLaw.LAB.S1407

/-- Facts about a payment by an employer and an unemployment insurance claim. -/
structure Case where
  /-- The payment is made to a person under Labor Code 1402(a) (P01). -/
  paidUnder1402a : Bool := false
  /-- The employer failed to give the advance notice of facility closure required by this chapter or the federal WARN Act (P01). -/
  employerFailedAdvanceNotice : Bool := false
  /-- Amount of the payment in cents. -/
  paymentCents : Nat := 0
  /-- Weekly unemployment benefit in cents payable under Chapter 5 of the Unemployment Insurance Code before considering the payment. -/
  weeklyBenefitCents : Nat := 0
  /-- The payment is related to an employer's violation of this chapter or the federal WARN Act (P03). -/
  paymentRelatedToViolation : Bool := false
  deriving DecidableEq, Repr

/-- Part of the payment, in cents, that is treated as wages or compensation for personal services under UI Code Article 2 (Section 926 et seq.): some 0 when paidUnder1402a and employerFailedAdvanceNotice (P01-P02); none when this section does not decide. -/
-- "(a) Payments to a person under subdivision (a) of Section 1402 by an employer who has failed
-- to provide the advance notice of facility closure ... may not be construed as wages or
-- compensation for personal services under Article 2 ..."
-- Both conditions (paid under 1402(a) AND notice failed) attach to the payment; otherwise none.
def paymentTreatedAsWagesCents (c : Case) : Option Nat :=
  if c.paidUnder1402a && c.employerFailedAdvanceNotice then some 0 else none

/-- Amount in cents by which the weekly UI benefit may be reduced or denied because of the payment: some 0 when the payment is related to the violation (P03-P04); none when this section does not decide. -/
-- "(b) Benefits payable under Chapter 5 ... may not be denied or reduced because of the receipt
-- of payments related to an employer's violation of this chapter or the federal [WARN Act]."
def benefitReductionCents (c : Case) : Option Nat :=
  if c.paymentRelatedToViolation then some 0 else none

-- Tests
#guard paymentTreatedAsWagesCents { paidUnder1402a := true, employerFailedAdvanceNotice := true } == some 0
#guard paymentTreatedAsWagesCents { paidUnder1402a := true, employerFailedAdvanceNotice := true,
                                    paymentCents := 100000 } == some 0
#guard paymentTreatedAsWagesCents { paidUnder1402a := true } == none
#guard paymentTreatedAsWagesCents { employerFailedAdvanceNotice := true } == none
#guard paymentTreatedAsWagesCents {} == none
#guard benefitReductionCents { paymentRelatedToViolation := true } == some 0
#guard benefitReductionCents { paymentRelatedToViolation := true, paymentCents := 50000,
                               weeklyBenefitCents := 45000 } == some 0
#guard benefitReductionCents {} == none
#guard benefitReductionCents { paidUnder1402a := true, employerFailedAdvanceNotice := true } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 1402a payment, no notice (P01 P02): may not be construed as wages
#guard (paymentTreatedAsWagesCents {paidUnder1402a := true, employerFailedAdvanceNotice := true, paymentCents := 500000} == some 0)

-- 1402a payment zero, no notice (P01 P02): same rule
#guard (paymentTreatedAsWagesCents {paidUnder1402a := true, employerFailedAdvanceNotice := true, paymentCents := 0} == some 0)

-- 1402a payment, huge (P01 P02): no part is wages
#guard (paymentTreatedAsWagesCents {paidUnder1402a := true, employerFailedAdvanceNotice := true, paymentCents := 99999999} == some 0)

-- 1402a payment, notice given (P01): condition of failed notice not met
#guard (paymentTreatedAsWagesCents {paidUnder1402a := true, employerFailedAdvanceNotice := false, paymentCents := 500000} == (none : Option Nat))

-- not 1402a, notice failed (P01): not a 1402(a) payment
#guard (paymentTreatedAsWagesCents {paidUnder1402a := false, employerFailedAdvanceNotice := true, paymentCents := 500000} == (none : Option Nat))

-- neither (P01): section does not decide
#guard (paymentTreatedAsWagesCents {paymentCents := 500000} == (none : Option Nat))

-- related to violation only, wages (P01): (a) requires 1402(a) payment and failed notice
#guard (paymentTreatedAsWagesCents {paymentRelatedToViolation := true, paymentCents := 500000} == (none : Option Nat))

-- all true, wages (P01 P02): (a) applies
#guard (paymentTreatedAsWagesCents {paidUnder1402a := true, employerFailedAdvanceNotice := true, paymentRelatedToViolation := true, paymentCents := 100000, weeklyBenefitCents := 45000} == some 0)

-- benefit, related payment (P03 P04): may not be denied or reduced
#guard (benefitReductionCents {paymentRelatedToViolation := true, paymentCents := 100000, weeklyBenefitCents := 45000} == some 0)

-- benefit, related payment larger than benefit (P03 P04): no reduction regardless of size
#guard (benefitReductionCents {paymentRelatedToViolation := true, paymentCents := 1000000, weeklyBenefitCents := 30000} == some 0)

-- benefit, not related (P03): section does not decide
#guard (benefitReductionCents {paymentRelatedToViolation := false, paymentCents := 100000, weeklyBenefitCents := 45000} == (none : Option Nat))

-- benefit, related and 1402a no notice (P01 P03): (b) applies
#guard (benefitReductionCents {paidUnder1402a := true, employerFailedAdvanceNotice := true, paymentRelatedToViolation := true, paymentCents := 100000, weeklyBenefitCents := 45000} == some 0)

-- benefit, related but not 1402a (P03): (b) not limited to 1402(a) payments
#guard (benefitReductionCents {paidUnder1402a := false, paymentRelatedToViolation := true, paymentCents := 20000, weeklyBenefitCents := 45000} == some 0)

end CaliforniaLaw.LAB.S1407
