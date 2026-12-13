/-!
# Civil Code § 1689.10

Status: **passed**

## The law

Stats. 1973, Ch. 554. In force from between 1973-01-01 and 1975-01-01 (exact day not in files).

**P01** (a) Except as provided in Sections 1689.6 to 1689.11, inclusive, within 10 days after a home solicitation contract or offer has been canceled, the seller must tender to the buyer any payments made by the buyer and any note or other evidence of indebtedness.

**P02** (b) If the downpayment includes goods traded in, the goods must be tendered in substantially as good condition as when received.

**P03** (c) Until the seller has complied with the obligations imposed by Sections 1689.7 to 1689.11, inclusive, the buyer may retain possession
of goods delivered to him by the seller and has a lien on the goods for any recovery to which he is entitled.
-/

/-!
## Choices made where the text is open

- Does the P03 right to keep goods and hold a lien apply only after cancellation? The text does not say so, so the rule does not require `canceled`.
- The 10-day tender deadline and payments rules ignore `otherSectionProvidesException` details; what Sections 1689.6 to 1689.11 displace is left to the caller's yes/no fact.
- The rules do not model the condition of traded-in goods (P02) or the tender of a note; the header has no fact or function for them.
- Whether payments still "must be tendered" (paymentsToTenderCents) once more than 10 days have passed since cancellation, or the function should report 0 after the deadline.
- Whether the buyer's retention right and lien (P03) exist when the contract was not canceled, since the obligations of 1689.7 to 1689.11 may not yet have arisen.
- Whether the P01 "except as provided" exception also affects the buyer's P03 retention right.
-/

/-!
## Points a checker marked as unclear or missing

- buyerMayRetainGoodsWithLien does not check for cancellation. P03 says nothing about cancellation, so this is a fair reading.
- P01's duty to tender back any note or other evidence of indebtedness has no output. noteOrIndebtednessGiven is never used.
- P02's rule that traded-in goods must be returned in substantially as good condition is not modeled. downpaymentIncludesTradeIn is never used.
- daysSinceCancellation is never used, so the code cannot say whether the seller is late under the 10-day limit.
-/

namespace CaliforniaLaw.CIV.S1689_10

/-- A canceled home solicitation contract or offer (CIV 1689.10). -/
structure Case where
  /-- The home solicitation contract or offer has been canceled (P01). -/
  canceled : Bool := false
  /-- Whole days since the cancellation, as of the date asked about (P01). -/
  daysSinceCancellation : Nat := 0
  /-- Total payments made by the buyer, in cents, not counting traded-in goods (P01). -/
  paymentsMadeCents : Nat := 0
  /-- The buyer gave a note or other evidence of indebtedness (P01). -/
  noteOrIndebtednessGiven : Bool := false
  /-- The downpayment included goods traded in (P02). -/
  downpaymentIncludesTradeIn : Bool := false
  /-- The seller has complied with all obligations under Sections 1689.7 to 1689.11 (P03). -/
  sellerHasComplied : Bool := false
  /-- The seller delivered goods to the buyer and the buyer still has them (P03). -/
  buyerHoldsDeliveredGoods : Bool := false
  /-- Sections 1689.6 to 1689.11 provide a different rule that displaces the P01 tender duty here. One yes/no left to those sections (P01). -/
  otherSectionProvidesException : Bool := false
  deriving DecidableEq, Repr

-- Helper: the P01 tender duty applies when canceled and no other section displaces it.
def tenderDutyApplies (c : Case) : Bool :=
  c.canceled && !c.otherSectionProvidesException

/-- Number of days after cancellation within which the seller must tender payments and notes (P01): 10 if the P01 duty applies, else 0. Says nothing about whether the deadline has passed. -/
-- "Except as provided in Sections 1689.6 to 1689.11, inclusive, within 10 days after a home
-- solicitation contract or offer has been canceled, the seller must tender to the buyer any
-- payments made by the buyer and any note or other evidence of indebtedness."
def tenderDeadlineDays (c : Case) : Nat :=
  if tenderDutyApplies c then 10 else 0

/-- Cents of payments the seller must tender back to the buyer (P01); 0 if the duty does not apply. Does not value traded-in goods or a note. -/
-- Same quote as above: "must tender to the buyer any payments made by the buyer".
def paymentsToTenderCents (c : Case) : Nat :=
  if tenderDutyApplies c then c.paymentsMadeCents else 0

/-- True when the buyer may keep the delivered goods and has a lien on them for any recovery owed (P03). -/
-- "Until the seller has complied with the obligations imposed by Sections 1689.7 to 1689.11,
-- inclusive, the buyer may retain possession of goods delivered to him by the seller and has a
-- lien on the goods for any recovery to which he is entitled."
-- Plainest reading: P03 text does not itself require cancellation, so `canceled` is not checked.
def buyerMayRetainGoodsWithLien (c : Case) : Bool :=
  !c.sellerHasComplied && c.buyerHoldsDeliveredGoods

#guard tenderDeadlineDays { canceled := true } = 10
#guard tenderDeadlineDays {} = 0
#guard tenderDeadlineDays { canceled := true, otherSectionProvidesException := true } = 0
#guard tenderDeadlineDays { canceled := true, daysSinceCancellation := 11 } = 10
#guard paymentsToTenderCents { canceled := true, paymentsMadeCents := 5000 } = 5000
#guard paymentsToTenderCents { paymentsMadeCents := 5000 } = 0
#guard paymentsToTenderCents { canceled := true, paymentsMadeCents := 5000, otherSectionProvidesException := true } = 0
#guard paymentsToTenderCents { canceled := true } = 0
#guard buyerMayRetainGoodsWithLien { buyerHoldsDeliveredGoods := true } = true
#guard buyerMayRetainGoodsWithLien { buyerHoldsDeliveredGoods := true, sellerHasComplied := true } = false
#guard buyerMayRetainGoodsWithLien { sellerHasComplied := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- canceled, deadline 10 days (P01): within 10 days after cancellation
#guard (tenderDeadlineDays {canceled := true, paymentsMadeCents := 50000} == 10)

-- not canceled, no deadline (P01): duty arises only after cancellation
#guard (tenderDeadlineDays {canceled := false, paymentsMadeCents := 50000} == 0)

-- canceled but other section displaces (P01): except as provided in 1689.6 to 1689.11
#guard (tenderDeadlineDays {canceled := true, paymentsMadeCents := 50000, otherSectionProvidesException := true} == 0)

-- deadline on day 9 (P01): the period is 10 days regardless of the day asked
#guard (tenderDeadlineDays {canceled := true, daysSinceCancellation := 9} == 10)

-- deadline on day 10 (P01): the period is 10 days
#guard (tenderDeadlineDays {canceled := true, daysSinceCancellation := 10} == 10)

-- deadline on day 11 (P01): function only states the period length
#guard (tenderDeadlineDays {canceled := true, daysSinceCancellation := 11} == 10)

-- tender all payments (P01): must tender any payments made
#guard (paymentsToTenderCents {canceled := true, paymentsMadeCents := 50000} == 50000)

-- not canceled, nothing to tender (P01): no cancellation
#guard (paymentsToTenderCents {canceled := false, paymentsMadeCents := 50000} == 0)

-- exception, nothing to tender (P01): excepted by other sections
#guard (paymentsToTenderCents {canceled := true, paymentsMadeCents := 50000, otherSectionProvidesException := true} == 0)

-- trade-in does not change cash payments (P01 P02): trade-in goods tendered separately; payments still returned
#guard (paymentsToTenderCents {canceled := true, paymentsMadeCents := 30000, downpaymentIncludesTradeIn := true} == 30000)

-- only a note, zero payments (P01): note is returned but has no cash value here
#guard (paymentsToTenderCents {canceled := true, paymentsMadeCents := 0, noteOrIndebtednessGiven := true} == 0)

-- one cent on day 10 (P01): any payments made
#guard (paymentsToTenderCents {canceled := true, paymentsMadeCents := 1, daysSinceCancellation := 10} == 1)

-- buyer keeps goods until seller complies (P03): until seller complied buyer may retain with lien
#guard (buyerMayRetainGoodsWithLien {canceled := true, sellerHasComplied := false, buyerHoldsDeliveredGoods := true} == true)

-- seller complied (P03): right lasts only until compliance
#guard (buyerMayRetainGoodsWithLien {canceled := true, sellerHasComplied := true, buyerHoldsDeliveredGoods := true} == false)

-- buyer holds no goods (P03): nothing delivered to retain
#guard (buyerMayRetainGoodsWithLien {canceled := true, sellerHasComplied := false, buyerHoldsDeliveredGoods := false} == false)

-- retain with payments outstanding (P01 P03): seller has not yet complied
#guard (buyerMayRetainGoodsWithLien {canceled := true, paymentsMadeCents := 20000, daysSinceCancellation := 5, buyerHoldsDeliveredGoods := true} == true)

end CaliforniaLaw.CIV.S1689_10
