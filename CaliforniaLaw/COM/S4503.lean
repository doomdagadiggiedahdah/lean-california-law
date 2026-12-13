/-!
# Commercial Code § 4503

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 49 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** Unless otherwise instructed and except as provided in Division 5 (commencing with Section 5101), a bank presenting a documentary draft:

**P02** (a) Shall deliver the documents to the drawee on acceptance of the draft if it is payable more than three days after presentment; otherwise, only on payment.

**P03** (b) Upon dishonor, either in the case of presentment for acceptance or presentment for payment, may seek and follow instructions from any referee in case of need designated in the draft or, if the presenting bank does not choose to utilize the referee’s services, it shall use diligence and good faith to ascertain the reason for dishonor, shall notify its transferor of the dishonor and of the results of its effort to ascertain the reasons therefor, and shall request instructions.

**P04** However, the presenting bank is under no obligation with
respect to goods represented by the documents except to follow any reasonable instructions seasonably received; it has a right to reimbursement for any expense incurred in following instructions and to prepayment of or indemnity for those expenses.
-/

/-!
## Choices made where the text is open

- "Unless otherwise instructed": the instruction could cover only delivery, or anything. I treat any instruction about delivery as taking the case out of the section (notGoverned).
- "Except as provided in Division 5": whether Division 5 actually governs is a header fact; whether it overrides only part of the rule is not modelled.
- Dishonor duties (P03, P04) are not modelled, since the header has no function for them.
-/

namespace CaliforniaLaw.COM.S4503

/-- Facts about a bank presenting a documentary draft (COM 4503). -/
structure Case where
  /-- Days after presentment that the draft is payable (0 for a sight draft) (P02). -/
  daysPayableAfterPresentment : Nat := 0
  /-- The bank has been otherwise instructed about delivery of the documents (P01). -/
  otherwiseInstructed : Bool := false
  /-- Division 5 (commencing with Section 5101) provides otherwise for this transaction (P01). -/
  division5Governs : Bool := false
  deriving DecidableEq, Repr

/-- When the presenting bank delivers the documents to the drawee. -/
inductive DeliveryRule where
  /-- Deliver on acceptance of the draft (P02). -/
  | onAcceptance
  /-- Deliver only on payment (P02). -/
  | onPayment
  /-- This section does not decide: instructions or Division 5 control (P01). -/
  | notGoverned
  deriving DecidableEq, Repr

/-- When the presenting bank must deliver the documents (P01, P02): on acceptance if payable more than three days after presentment, otherwise only on payment, unless instructed otherwise or Division 5 governs. Does NOT cover dishonor duties (P03, P04). -/
-- "Unless otherwise instructed and except as provided in Division 5 ..., a bank presenting a documentary draft: (a) Shall deliver the documents to the drawee on acceptance of the draft if it is payable more than three days after presentment; otherwise, only on payment."
-- More than three days means 4 or more; exactly 3 is "otherwise", so on payment.
def deliveryRule (c : Case) : DeliveryRule :=
  if c.otherwiseInstructed || c.division5Governs then DeliveryRule.notGoverned
  else if c.daysPayableAfterPresentment > 3 then DeliveryRule.onAcceptance
  else DeliveryRule.onPayment

#guard deliveryRule { daysPayableAfterPresentment := 4 } = DeliveryRule.onAcceptance
#guard deliveryRule { daysPayableAfterPresentment := 3 } = DeliveryRule.onPayment
#guard deliveryRule { daysPayableAfterPresentment := 2 } = DeliveryRule.onPayment
#guard deliveryRule { daysPayableAfterPresentment := 0 } = DeliveryRule.onPayment
#guard deliveryRule { daysPayableAfterPresentment := 30 } = DeliveryRule.onAcceptance
#guard deliveryRule { daysPayableAfterPresentment := 30, otherwiseInstructed := true } = DeliveryRule.notGoverned
#guard deliveryRule { daysPayableAfterPresentment := 0, division5Governs := true } = DeliveryRule.notGoverned
#guard deliveryRule { daysPayableAfterPresentment := 4, otherwiseInstructed := true, division5Governs := true } = DeliveryRule.notGoverned

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sight draft (P02): not more than three days
#guard (deliveryRule {daysPayableAfterPresentment := 0} == DeliveryRule.onPayment)

-- 1 day (P02): not more than three days
#guard (deliveryRule {daysPayableAfterPresentment := 1} == DeliveryRule.onPayment)

-- 2 days (P02): one under limit
#guard (deliveryRule {daysPayableAfterPresentment := 2} == DeliveryRule.onPayment)

-- exactly 3 days (P02): must be more than three
#guard (deliveryRule {daysPayableAfterPresentment := 3} == DeliveryRule.onPayment)

-- 4 days (P02): more than three days
#guard (deliveryRule {daysPayableAfterPresentment := 4} == DeliveryRule.onAcceptance)

-- 30 days (P02): more than three days
#guard (deliveryRule {daysPayableAfterPresentment := 30} == DeliveryRule.onAcceptance)

-- 100 days (P02): more than three days
#guard (deliveryRule {daysPayableAfterPresentment := 100} == DeliveryRule.onAcceptance)

-- instructed, sight (P01): unless otherwise instructed
#guard (deliveryRule {otherwiseInstructed := true} == DeliveryRule.notGoverned)

-- instructed, 4 days (P01): instructions control
#guard (deliveryRule {daysPayableAfterPresentment := 4, otherwiseInstructed := true} == DeliveryRule.notGoverned)

-- Division 5, sight (P01): except as provided in Division 5
#guard (deliveryRule {division5Governs := true} == DeliveryRule.notGoverned)

-- Division 5, 10 days (P01): Division 5 controls
#guard (deliveryRule {daysPayableAfterPresentment := 10, division5Governs := true} == DeliveryRule.notGoverned)

-- both instructed and Division 5 (P01): section does not decide
#guard (deliveryRule {daysPayableAfterPresentment := 3, otherwiseInstructed := true, division5Governs := true} == DeliveryRule.notGoverned)

end CaliforniaLaw.COM.S4503
