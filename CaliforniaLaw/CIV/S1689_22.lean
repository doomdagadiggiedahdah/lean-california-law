/-!
# Civil Code § 1689.22

Status: **passed**

## The law

Stats. 1989, Ch. 724, Sec. 3 (SB 1348, 1989-90 session). In force from 1990-01-01.

**P01** (a) Except as provided in Sections 1689.20 and 1689.21, within 10 days after a seminar sales solicitation contract or offer has been cancelled, the seller must tender to the buyer any payments made by the buyer and any note or other evidence of indebtedness.

**P02** (b) If the downpayment includes goods traded in, the goods must be tendered in substantially as good condition as when received.

**P03** (c) Until the seller has complied with the obligations imposed by Sections 1689.20 and 1689.21, the buyer may retain
possession of goods delivered to him or her by the seller and has a lien on the goods for any recovery to which he or she is entitled.
-/

/-!
## Choices made where the text is open

- The header has no function for the return of notes or evidence of indebtedness (P01) or traded-in goods in substantially as good condition (P02). Should functions for these be added to the header?
- P03: does the buyer's right to keep goods and hold a lien need the contract to have been cancelled? I did not require it.
- Whether the buyer's "recovery to which he or she is entitled" (the lien amount) needs a function is not covered by the header.
- Whether sections 1689.20 and 1689.21 "provide otherwise" is taken as an input fact (`otherSectionProvidesOtherwise`).
- Whether the amount to tender changes once more than 10 days have passed since cancellation (the duty is stated as "within 10 days"; the section is silent on what happens after).
- Whether the buyer may retain goods under subdivision (c) when the contract has not been cancelled.
-/

/-!
## Points a checker marked as unclear or missing

- Retaining goods does not require a cancellation in the code. P03's text conditions it only on the seller's noncompliance.
- The P02 duty to return trade-in goods in substantially as good condition is not modeled by any function. Neither is the tender of the note or evidence of indebtedness.
-/

namespace CaliforniaLaw.CIV.S1689_22

/-- Facts about one cancelled seminar sales solicitation contract or offer. -/
structure Case where
  /-- The contract or offer is a seminar sales solicitation contract or offer and has been cancelled (P01). -/
  cancelled : Bool := false
  /-- Days elapsed since cancellation (P01). -/
  daysSinceCancellation : Nat := 0
  /-- Cash payments made by the buyer, in cents (P01). -/
  paymentsCents : Nat := 0
  /-- A note or other evidence of indebtedness was given by the buyer (P01). -/
  buyerGaveNote : Bool := false
  /-- Section 1689.20 or 1689.21 provides otherwise for the refund (the "except as provided" clause) (P01). -/
  otherSectionProvidesOtherwise : Bool := false
  /-- The downpayment includes goods traded in (P02). -/
  downpaymentIncludesTradeIn : Bool := false
  /-- The seller has complied with the obligations imposed by Sections 1689.20 and 1689.21 (P03). -/
  sellerComplied : Bool := false
  /-- The seller delivered goods to the buyer and the buyer holds them (P03). -/
  buyerHoldsDeliveredGoods : Bool := false
  deriving DecidableEq, Repr

/-- Cents of buyer payments the seller must tender back under subdivision (a) (P01). 0 if not cancelled or another section controls. Does NOT cover traded goods or notes. -/
/- P01: "Except as provided in Sections 1689.20 and 1689.21, within 10 days after a seminar sales solicitation contract or offer has been cancelled, the seller must tender to the buyer any payments made by the buyer and any note or other evidence of indebtedness."
   The "except" attaches to the whole duty. -/
def paymentsToTenderCents (c : Case) : Nat :=
  if c.cancelled && !c.otherSectionProvidesOtherwise then c.paymentsCents else 0

/-- Number of days after cancellation within which the seller must tender (P01). 0 if subdivision (a) does not apply. -/
def tenderDeadlineDays (c : Case) : Nat :=
  if c.cancelled && !c.otherSectionProvidesOtherwise then 10 else 0

/-- May the buyer retain possession of delivered goods and hold a lien on them (P03)? -/
/- P03: "Until the seller has complied with the obligations imposed by Sections 1689.20 and 1689.21, the buyer may retain possession of goods delivered to him or her by the seller and has a lien on the goods for any recovery to which he or she is entitled."
   Reading: true while the seller has not complied and the buyer holds delivered goods; cancellation is not separately required (see the open points above). -/
def buyerMayRetainGoods (c : Case) : Bool :=
  c.buyerHoldsDeliveredGoods && !c.sellerComplied

#guard paymentsToTenderCents { cancelled := true, paymentsCents := 5000 } == 5000
#guard paymentsToTenderCents { paymentsCents := 5000 } == 0
#guard paymentsToTenderCents { cancelled := true, paymentsCents := 5000, otherSectionProvidesOtherwise := true } == 0
#guard paymentsToTenderCents { cancelled := true } == 0
#guard tenderDeadlineDays { cancelled := true } == 10
#guard tenderDeadlineDays {} == 0
#guard tenderDeadlineDays { cancelled := true, otherSectionProvidesOtherwise := true } == 0
#guard tenderDeadlineDays { cancelled := true, daysSinceCancellation := 11 } == 10
#guard buyerMayRetainGoods { buyerHoldsDeliveredGoods := true } == true
#guard buyerMayRetainGoods { buyerHoldsDeliveredGoods := true, sellerComplied := true } == false
#guard buyerMayRetainGoods { sellerComplied := false } == false
#guard buyerMayRetainGoods { buyerHoldsDeliveredGoods := true, cancelled := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- cancelled, payments 50000 (P01): tender any payments made
#guard (paymentsToTenderCents {cancelled := true, paymentsCents := 50000} == 50000)

-- not cancelled (P01): applies only after cancellation
#guard (paymentsToTenderCents {cancelled := false, paymentsCents := 50000} == 0)

-- other section controls (P01): except as provided in 1689.20 and 1689.21
#guard (paymentsToTenderCents {cancelled := true, paymentsCents := 50000, otherSectionProvidesOtherwise := true} == 0)

-- cancelled, with note (P01): notes are separate from payments
#guard (paymentsToTenderCents {cancelled := true, paymentsCents := 2500, buyerGaveNote := true} == 2500)

-- cancelled, zero payments (P01): nothing paid
#guard (paymentsToTenderCents {cancelled := true, paymentsCents := 0} == 0)

-- cancelled, trade-in (P01 P02): cash payments still tendered
#guard (paymentsToTenderCents {cancelled := true, paymentsCents := 1000, downpaymentIncludesTradeIn := true} == 1000)

-- cancelled, day 10 (P01): within 10 days
#guard (paymentsToTenderCents {cancelled := true, paymentsCents := 3000, daysSinceCancellation := 10} == 3000)

-- deadline when cancelled (P01): within 10 days
#guard (tenderDeadlineDays {cancelled := true} == 10)

-- deadline not cancelled (P01): subdivision (a) does not apply
#guard (tenderDeadlineDays {cancelled := false} == 0)

-- deadline other section (P01): except clause
#guard (tenderDeadlineDays {cancelled := true, otherSectionProvidesOtherwise := true} == 0)

-- deadline fixed regardless of days elapsed (P01): the deadline is 10 days
#guard (tenderDeadlineDays {cancelled := true, daysSinceCancellation := 11} == 10)

-- retain goods, seller not complied (P03): until the seller has complied
#guard (buyerMayRetainGoods {cancelled := true, sellerComplied := false, buyerHoldsDeliveredGoods := true} == true)

-- seller complied (P03): right ends once seller complies
#guard (buyerMayRetainGoods {cancelled := true, sellerComplied := true, buyerHoldsDeliveredGoods := true} == false)

-- buyer holds no goods (P03): no delivered goods to retain
#guard (buyerMayRetainGoods {cancelled := true, sellerComplied := false, buyerHoldsDeliveredGoods := false} == false)

end CaliforniaLaw.CIV.S1689_22
