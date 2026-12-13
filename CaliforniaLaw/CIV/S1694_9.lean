/-!
# Civil Code § 1694.9

Status: **passed**

## The law

Stats. 1989, Ch. 138, Sec. 2 (AB 320, 1989-90 session). In force from 1990-01-01.

**P01** (a) Any contract for weight loss services which does not comply with this chapter is void and unenforceable.

**P02** (b) Any contract for weight loss services entered into under willful and fraudulent or misleading information or advertisements of the seller is void and unenforceable.

**P03** (c) Any buyer injured by a violation of this chapter may bring an action for the recovery of damages in a court of competent jurisdiction.

**P04** Judgment may be entered for three times the amount at which the actual damages are assessed
if the violation is willful.

**P05** Reasonable attorney fees may be awarded to the prevailing party.

**P06** (d) Notwithstanding the provisions of any contract to the contrary, whenever the contract price is payable in installments and the buyer is relieved from making further payments or entitled to a refund under this chapter, the buyer shall be entitled to receive a refund or refund credit of that portion of the cash price as is allocable to the services not actually received by the buyer.

**P07** The refund of any finance charge shall be computed according to the “sum of the balance method,” also known as the “Rule of 78.”

**P08** (e) Any waiver by the buyer of this chapter is void and unenforceable.
-/

/-!
## Choices made where the text is open

- P02 "willful and fraudulent or misleading information or advertisements": is it (willful and fraudulent) or misleading, or willful and (fraudulent or misleading)? The header gives one flag, so I do not split it. Please confirm which reading the flag stands for.
- P04 "willful": "if the violation is willful" is read as tripling the whole actual damages, and "may" as the maximum a judgment may reach.
- P06 refund rights apply "under this chapter"; I take the header flag as settled. Finance charge refund also needs the P06 conditions (installments and buyer relieved).
- Rule of 78 rounds down to a whole cent (per the header). If remainingInstallments exceeds totalInstallments the formula is applied as written.
- Attorney fees (P05) are not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P05 (reasonable attorney fees to the prevailing party) is not modelled.
- P06's 'relieved from making further payments or entitled to a refund under this chapter' is an independent input. It is not derived from contractVoid, so a void contract does not automatically trigger the refund functions.
-/

namespace CaliforniaLaw.CIV.S1694_9

/-- A weight loss services contract and the buyer's situation (CIV 1694.9). -/
structure Case where
  /-- The contract does not comply with this chapter (P01). -/
  violatesChapter : Bool := false
  /-- The contract was entered into under willful and fraudulent or misleading information or advertisements of the seller (P02). -/
  inducedByWillfulFraudOrMisleadingAds : Bool := false
  /-- The buyer was injured by a violation of this chapter (P03). -/
  buyerInjuredByViolation : Bool := false
  /-- The violation was willful (P04). -/
  violationWillful : Bool := false
  /-- Actual damages as assessed by the court, in cents (P03, P04). -/
  actualDamagesCents : Nat := 0
  /-- The contract price is payable in installments (P06). -/
  priceInInstallments : Bool := false
  /-- The buyer is relieved from making further payments or is entitled to a refund under this chapter (P06). -/
  buyerRelievedOrEntitledToRefund : Bool := false
  /-- The part of the cash price allocable to services the buyer did not actually receive, in cents (P06). -/
  cashPriceAllocableToUnreceivedServicesCents : Nat := 0
  /-- Total finance charge on the contract, in cents (P07). -/
  totalFinanceChargeCents : Nat := 0
  /-- Total number of scheduled installments (P07). -/
  totalInstallments : Nat := 0
  /-- Number of scheduled installments still unpaid and not yet due when the buyer is relieved (P07). -/
  remainingInstallments : Nat := 0
  /-- The buyer purported to waive this chapter (P08). -/
  buyerWaivedChapter : Bool := false
deriving DecidableEq, Repr

/-- Helper: the P06 conditions: price payable in installments and buyer relieved or entitled to refund. -/
def refundDue (c : Case) : Bool := c.priceInInstallments && c.buyerRelievedOrEntitledToRefund

/-- 1 if the contract is void and unenforceable (it does not comply with the chapter, or was induced by willful fraud or misleading ads; a buyer waiver changes nothing), else 0. -/
-- "(a) Any contract for weight loss services which does not comply with this chapter is void and
-- unenforceable. (b) Any contract ... entered into under willful and fraudulent or misleading
-- information or advertisements of the seller is void and unenforceable."
-- "(e) Any waiver by the buyer of this chapter is void and unenforceable." So buyerWaivedChapter is ignored.
-- The (b) flag is taken as given by the header (one yes/no).
def contractVoid (c : Case) : Nat :=
  if c.violatesChapter || c.inducedByWillfulFraudOrMisleadingAds then 1 else 0

/-- Greatest damages in cents a judgment may be entered for: 0 if the buyer was not injured by a violation; otherwise three times actual damages if the violation was willful, else actual damages. Does NOT cover attorney fees. -/
-- "Judgment may be entered for three times the amount at which the actual damages are assessed if
-- the violation is willful."
def maxDamagesCents (c : Case) : Nat :=
  if !c.buyerInjuredByViolation then 0
  else if c.violationWillful then 3 * c.actualDamagesCents
  else c.actualDamagesCents

/-- Refund or refund credit of cash price in cents the buyer is entitled to under P06: the allocable amount when the price is in installments and the buyer is relieved or entitled to a refund, else 0. Does NOT cover the finance charge refund. -/
-- "the buyer shall be entitled to receive a refund or refund credit of that portion of the cash
-- price as is allocable to the services not actually received by the buyer."
def cashPriceRefundCents (c : Case) : Nat :=
  if refundDue c then c.cashPriceAllocableToUnreceivedServicesCents else 0

/-- Refund of finance charge in cents by the Rule of 78 (sum of the balance): total finance charge times k(k+1) over n(n+1), with k the remaining installments and n the total installments, rounded down; 0 if the P06 conditions are not met or n is 0. -/
-- "The refund of any finance charge shall be computed according to the 'sum of the balance method,'
-- also known as the 'Rule of 78.'"
def financeChargeRefundCents (c : Case) : Nat :=
  if refundDue c && c.totalInstallments != 0 then
    c.totalFinanceChargeCents * (c.remainingInstallments * (c.remainingInstallments + 1))
      / (c.totalInstallments * (c.totalInstallments + 1))
  else 0

#guard contractVoid {} == 0
#guard contractVoid { violatesChapter := true } == 1
#guard contractVoid { inducedByWillfulFraudOrMisleadingAds := true } == 1
#guard contractVoid { violatesChapter := true, buyerWaivedChapter := true } == 1
#guard contractVoid { buyerWaivedChapter := true } == 0
#guard maxDamagesCents { actualDamagesCents := 1000 } == 0
#guard maxDamagesCents { buyerInjuredByViolation := true, actualDamagesCents := 1000 } == 1000
#guard maxDamagesCents { buyerInjuredByViolation := true, violationWillful := true, actualDamagesCents := 1000 } == 3000
#guard maxDamagesCents { violationWillful := true, actualDamagesCents := 1000 } == 0
#guard maxDamagesCents { buyerInjuredByViolation := true, violationWillful := true, actualDamagesCents := 0 } == 0
#guard cashPriceRefundCents { priceInInstallments := true, buyerRelievedOrEntitledToRefund := true, cashPriceAllocableToUnreceivedServicesCents := 5000 } == 5000
#guard cashPriceRefundCents { priceInInstallments := false, buyerRelievedOrEntitledToRefund := true, cashPriceAllocableToUnreceivedServicesCents := 5000 } == 0
#guard cashPriceRefundCents { priceInInstallments := true, buyerRelievedOrEntitledToRefund := false, cashPriceAllocableToUnreceivedServicesCents := 5000 } == 0
#guard financeChargeRefundCents { priceInInstallments := true, buyerRelievedOrEntitledToRefund := true, totalFinanceChargeCents := 1200, totalInstallments := 4, remainingInstallments := 2 } == 360
#guard financeChargeRefundCents { priceInInstallments := true, buyerRelievedOrEntitledToRefund := true, totalFinanceChargeCents := 1200, totalInstallments := 4, remainingInstallments := 4 } == 1200
#guard financeChargeRefundCents { priceInInstallments := true, buyerRelievedOrEntitledToRefund := true, totalFinanceChargeCents := 1200, totalInstallments := 4, remainingInstallments := 0 } == 0
#guard financeChargeRefundCents { priceInInstallments := true, buyerRelievedOrEntitledToRefund := true, totalFinanceChargeCents := 1200, totalInstallments := 0, remainingInstallments := 0 } == 0
#guard financeChargeRefundCents { priceInInstallments := true, buyerRelievedOrEntitledToRefund := true, totalFinanceChargeCents := 100, totalInstallments := 3, remainingInstallments := 1 } == 16
#guard financeChargeRefundCents { priceInInstallments := false, buyerRelievedOrEntitledToRefund := true, totalFinanceChargeCents := 1200, totalInstallments := 4, remainingInstallments := 2 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- noncompliant contract (P01): does not comply with chapter
#guard (contractVoid {violatesChapter := true} == 1)

-- fraud induced (P02): willful fraudulent or misleading info
#guard (contractVoid {inducedByWillfulFraudOrMisleadingAds := true} == 1)

-- compliant contract (P01 P02): no ground
#guard (contractVoid {} == 0)

-- waiver with noncompliance (P01 P08): waiver void
#guard (contractVoid {violatesChapter := true, buyerWaivedChapter := true} == 1)

-- waiver alone (P08): waiver itself does not void contract
#guard (contractVoid {buyerWaivedChapter := true} == 0)

-- willful damages (P03 P04): 3 x 12345
#guard (maxDamagesCents {buyerInjuredByViolation := true, violationWillful := true, actualDamagesCents := 12345} == 37035)

-- non-willful damages (P03): actual damages
#guard (maxDamagesCents {buyerInjuredByViolation := true, violationWillful := false, actualDamagesCents := 12345} == 12345)

-- not injured (P03): only injured buyer may sue
#guard (maxDamagesCents {buyerInjuredByViolation := false, violationWillful := true, actualDamagesCents := 12345} == 0)

-- cash refund installments relieved (P06): portion allocable to unreceived services
#guard (cashPriceRefundCents {priceInInstallments := true, buyerRelievedOrEntitledToRefund := true, cashPriceAllocableToUnreceivedServicesCents := 40000} == 40000)

-- cash refund not installments (P06): requires installments
#guard (cashPriceRefundCents {priceInInstallments := false, buyerRelievedOrEntitledToRefund := true, cashPriceAllocableToUnreceivedServicesCents := 40000} == 0)

-- cash refund not relieved (P06): requires relief or refund entitlement
#guard (cashPriceRefundCents {priceInInstallments := true, buyerRelievedOrEntitledToRefund := false, cashPriceAllocableToUnreceivedServicesCents := 40000} == 0)

-- rule of 78 half term (P06 P07): 7800*42/156 = 2100
#guard (financeChargeRefundCents {priceInInstallments := true, buyerRelievedOrEntitledToRefund := true, totalFinanceChargeCents := 7800, totalInstallments := 12, remainingInstallments := 6} == 2100)

-- rule of 78 rounding (P06 P07): 10000*12/156 = 769.23 down
#guard (financeChargeRefundCents {priceInInstallments := true, buyerRelievedOrEntitledToRefund := true, totalFinanceChargeCents := 10000, totalInstallments := 12, remainingInstallments := 3} == 769)

-- rule of 78 all remaining (P06 P07): full refund
#guard (financeChargeRefundCents {priceInInstallments := true, buyerRelievedOrEntitledToRefund := true, totalFinanceChargeCents := 10000, totalInstallments := 12, remainingInstallments := 12} == 10000)

-- rule of 78 none remaining (P06 P07): k = 0
#guard (financeChargeRefundCents {priceInInstallments := true, buyerRelievedOrEntitledToRefund := true, totalFinanceChargeCents := 10000, totalInstallments := 12, remainingInstallments := 0} == 0)

-- finance refund not relieved (P06 P07): P06 conditions not met
#guard (financeChargeRefundCents {priceInInstallments := true, buyerRelievedOrEntitledToRefund := false, totalFinanceChargeCents := 7800, totalInstallments := 12, remainingInstallments := 6} == 0)

-- finance refund no installments (P06 P07): P06 conditions not met
#guard (financeChargeRefundCents {priceInInstallments := false, buyerRelievedOrEntitledToRefund := true, totalFinanceChargeCents := 7800, totalInstallments := 12, remainingInstallments := 6} == 0)

end CaliforniaLaw.CIV.S1694_9
