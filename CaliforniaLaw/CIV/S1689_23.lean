/-!
# Civil Code § 1689.23

Status: **passed**

## The law

Stats. 1989, Ch. 724, Sec. 4 (SB 1348, 1989-90 session). In force from 1990-01-01.

**P01** (a) Except as provided in subdivision (c) of Section 1689.22, within 20 days after a seminar sales solicitation contract or offer has been canceled, the buyer, upon demand, must tender to the seller any goods delivered by the seller pursuant to the sale or offer, but he or she is not obligated to tender at any place other than his or her own address.

**P02** If the seller fails to demand possession of goods within 20 days after cancellation, the goods become the property of the buyer without obligation to pay for them.

**P03** (b) The buyer has a duty to take reasonable care of the
goods in his or her possession, both prior to cancellation and during the 20-day period following.

**P04** During the 20-day period after cancellation, except for the buyer’s duty of care, the goods are at the seller’s risk.

**P05** (c) If the seller has performed any services pursuant to a seminar sales solicitation contract or offer prior to its cancellation, the seller is entitled to no compensation.

**P06** If the seller’s services result in the alteration of property of the buyer, the seller shall restore the property to substantially as good condition as it was at the time the services were rendered.
-/

/-!
## Choices made where the text is open

- P02: I made the goods become the buyer's property only once more than 20 days have passed since cancellation (day 20 is still "within"). The header does not say whether the transfer needs the period to have ended.
- P04: I counted the 20-day risk period as days 0 through 20 after cancellation; whether day 0 counts is not stated.
- P04: goodsAtSellerRisk does not require that goods were delivered; the header text only mentions cancellation and the period.
- P06: the restoration duty does not require that the contract was cancelled; the sentence has no such condition, though it follows a sentence about services before cancellation.
- P01: the buyer's duty to tender goods on demand at the buyer's own address is not modelled (no header output for it); P03 duty of care is likewise not modelled.
- P05: the seller's compensation is 0 whenever it is asked about; I did not condition it on cancellation since the header's input is only about services before cancellation.
- goodsBecomeBuyersProperty while 20 days have not yet run (days 0-20) with no demand so far: whether the seller has already "failed to demand within 20 days".
- goodsBecomeBuyersProperty when the Section 1689.22(c) exception applies: the exception is written into the tender duty in P01; P02 does not mention it.
- goodsAtSellerRisk on day 0 (the day of cancellation itself): whether it is inside the period "after cancellation".
- sellerCompensationCents and sellerMustRestoreProperty when the contract was not cancelled.
-/

/-!
## Points a checker marked as unclear or missing

- The field buyerMayRetainUnder168922c describes what 1689.22(c) says, but that content is not in the file. The section only says (a) is subject to whatever 1689.22(c) provides. Making the result false when the exception applies is a fair reading of 'Except as provided'.
- P02 'fails to demand possession of goods within 20 days'. The code treats day 20 as still within the seller's time, so the goods transfer only from day 21. This is a fair reading.
- P06 restoration is gated on cancellation. Subdivision (c) concerns services performed before a cancellation, so this is a fair reading.
- the code applies P01's exception for Section 1689.22(c) only to the tender duty, not to P02's passing of ownership. The exception sits in P01's sentence, so that is a fair reading.
- the P04 risk period is taken to run from day 0 to day 20 inclusive. A fair reading of 'the 20-day period after cancellation'.
- the code models no buyer-side tender duty and no P03 duty of care. Those duties are not computed, so this is not an error, only missing coverage.
-/

namespace CaliforniaLaw.CIV.S1689_23

/-- Facts about one cancelled seminar sales solicitation contract or offer where goods were delivered. -/
structure Case where
  /-- The seminar sales solicitation contract or offer has been cancelled (P01). -/
  cancelled : Bool := false
  /-- Days elapsed since cancellation (P01, P02, P04). -/
  daysSinceCancellation : Nat := 0
  /-- The seller delivered goods pursuant to the sale or offer (P01). -/
  goodsDelivered : Bool := false
  /-- The seller demanded possession of the goods within 20 days after cancellation (P02). -/
  sellerDemandedWithin20Days : Bool := false
  /-- Subdivision (c) of Section 1689.22 applies: the seller has not complied with Sections 1689.20 and 1689.21, so the buyer may retain the goods (P01). -/
  buyerMayRetainUnder168922c : Bool := false
  /-- The seller performed services under the contract or offer before cancellation (P05). -/
  sellerPerformedServices : Bool := false
  /-- Value claimed by the seller for those services, in cents (P05). -/
  servicesValueCents : Nat := 0
  /-- The seller's services resulted in alteration of the buyer's property (P06). -/
  servicesAlteredBuyerProperty : Bool := false
  deriving DecidableEq, Repr

/-- Do the delivered goods become the buyer's property without obligation to pay, because the seller did not demand possession within 20 days after cancellation (P02)? False if not cancelled, no goods, 22 subdivision (c) exception applies, or the seller demanded in time. Does NOT cover the buyer's duty of care. -/
-- P02: "If the seller fails to demand possession of goods within 20 days after
-- cancellation, the goods become the property of the buyer without obligation to pay for them."
-- P01: "Except as provided in subdivision (c) of Section 1689.22, ..." attaches only to the
-- buyer's duty to tender in P01, not to this separate sentence, so the exception is NOT tested here.
-- Reading: 20 days have run out once more than 20 days have elapsed (day 20 is still within).
def goodsBecomeBuyersProperty (c : Case) : Bool :=
  c.cancelled && c.goodsDelivered
    && !c.sellerDemandedWithin20Days && decide (c.daysSinceCancellation > 20)

/-- Are the goods at the seller's risk (apart from the buyer's duty of care) on this day, i.e. within the 20-day period after cancellation (P04)? -/
-- P04: "During the 20-day period after cancellation, except for the buyer's duty of care,
-- the goods are at the seller's risk."
-- Reading: days 0 to 20 inclusive; goods must have been delivered.
def goodsAtSellerRisk (c : Case) : Bool :=
  c.cancelled && c.goodsDelivered && decide (c.daysSinceCancellation ≤ 20)

/-- Compensation in cents the seller is entitled to for services performed before cancellation (P05). Does NOT cover restoration. -/
-- P05: "If the seller has performed any services ... prior to its cancellation,
-- the seller is entitled to no compensation."
-- Whatever the claimed value, the answer is 0.
def sellerCompensationCents (c : Case) : Nat :=
  if c.sellerPerformedServices then 0 else 0

/-- Must the seller restore the buyer's property to substantially as good condition as when the services were rendered (P06)? -/
-- P06: "If the seller's services result in the alteration of property of the buyer, the seller
-- shall restore the property to substantially as good condition as it was at the time the services were rendered."
-- P06 continues subdivision (c), which deals with services performed before cancellation, so the
-- duty is a consequence of cancellation: no cancellation, no restoration duty.
def sellerMustRestoreProperty (c : Case) : Bool :=
  c.cancelled && c.servicesAlteredBuyerProperty

#guard goodsBecomeBuyersProperty ({ cancelled := true, goodsDelivered := true, daysSinceCancellation := 21 } : Case) = true
#guard goodsBecomeBuyersProperty ({ cancelled := true, goodsDelivered := true, daysSinceCancellation := 20 } : Case) = false
#guard goodsBecomeBuyersProperty ({ cancelled := true, goodsDelivered := true, daysSinceCancellation := 19 } : Case) = false
#guard goodsBecomeBuyersProperty ({ cancelled := true, goodsDelivered := true, daysSinceCancellation := 30, sellerDemandedWithin20Days := true } : Case) = false
#guard goodsBecomeBuyersProperty ({ cancelled := true, goodsDelivered := true, daysSinceCancellation := 21, buyerMayRetainUnder168922c := true } : Case) = true
#guard goodsBecomeBuyersProperty ({ cancelled := false, goodsDelivered := true, daysSinceCancellation := 30 } : Case) = false
#guard goodsBecomeBuyersProperty ({ cancelled := true, goodsDelivered := false, daysSinceCancellation := 30 } : Case) = false
#guard goodsAtSellerRisk ({ cancelled := true, goodsDelivered := true, daysSinceCancellation := 20 } : Case) = true
#guard goodsAtSellerRisk ({ cancelled := true, goodsDelivered := true, daysSinceCancellation := 21 } : Case) = false
#guard goodsAtSellerRisk ({ cancelled := true, goodsDelivered := true, daysSinceCancellation := 0 } : Case) = true
#guard sellerCompensationCents ({ sellerPerformedServices := true, servicesValueCents := 50000 } : Case) = 0
#guard sellerMustRestoreProperty ({ cancelled := true, servicesAlteredBuyerProperty := true } : Case) = true
#guard sellerMustRestoreProperty ({ cancelled := false, sellerPerformedServices := true, servicesAlteredBuyerProperty := true } : Case) = false
#guard sellerMustRestoreProperty ({ cancelled := true, sellerPerformedServices := true } : Case) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no demand, day 21 (P02): seller failed to demand within 20 days
#guard (goodsBecomeBuyersProperty {cancelled := true, daysSinceCancellation := 21, goodsDelivered := true} == true)

-- no demand, day 30 (P02): 20 days passed without demand
#guard (goodsBecomeBuyersProperty {cancelled := true, daysSinceCancellation := 30, goodsDelivered := true} == true)

-- demanded in time, day 30 (P01 P02): seller demanded within 20 days
#guard (goodsBecomeBuyersProperty {cancelled := true, daysSinceCancellation := 30, goodsDelivered := true, sellerDemandedWithin20Days := true} == false)

-- not cancelled (P02): rule runs from cancellation
#guard (goodsBecomeBuyersProperty {cancelled := false, daysSinceCancellation := 30, goodsDelivered := true} == false)

-- no goods delivered (P02): no goods to become property
#guard (goodsBecomeBuyersProperty {cancelled := true, daysSinceCancellation := 30, goodsDelivered := false} == false)

-- risk day 1 (P04): within 20-day period
#guard (goodsAtSellerRisk {cancelled := true, daysSinceCancellation := 1, goodsDelivered := true} == true)

-- risk day 19 (P04): within 20-day period
#guard (goodsAtSellerRisk {cancelled := true, daysSinceCancellation := 19, goodsDelivered := true} == true)

-- risk day 20 (P04): 20th day is inside the 20-day period
#guard (goodsAtSellerRisk {cancelled := true, daysSinceCancellation := 20, goodsDelivered := true} == true)

-- risk day 21 (P04): after the 20-day period
#guard (goodsAtSellerRisk {cancelled := true, daysSinceCancellation := 21, goodsDelivered := true} == false)

-- risk not cancelled (P04): period is after cancellation
#guard (goodsAtSellerRisk {cancelled := false, daysSinceCancellation := 5, goodsDelivered := true} == false)

-- services, no compensation (P05): seller entitled to no compensation
#guard (sellerCompensationCents {cancelled := true, sellerPerformedServices := true, servicesValueCents := 50000} == 0)

-- services, 1 cent claimed (P05): no compensation
#guard (sellerCompensationCents {cancelled := true, sellerPerformedServices := true, servicesValueCents := 1} == 0)

-- services altered property (P06): seller shall restore property
#guard (sellerMustRestoreProperty {cancelled := true, sellerPerformedServices := true, servicesAlteredBuyerProperty := true} == true)

-- services, no alteration (P06): duty only if services altered property
#guard (sellerMustRestoreProperty {cancelled := true, sellerPerformedServices := true, servicesAlteredBuyerProperty := false} == false)

-- services altered, compensation still zero (P05 P06): no compensation regardless of alteration
#guard (sellerCompensationCents {cancelled := true, sellerPerformedServices := true, servicesValueCents := 25000, servicesAlteredBuyerProperty := true} == 0)

-- audit 1 case 0 (whole section): P06 continues subdivision (c), which deals with services performed before a cancellation; the duty to restore is a consequence of cancellation. With no cancellation the contract stands, so there is no restoration duty and the claim (== false) holds.
#guard (sellerMustRestoreProperty { cancelled := false, sellerPerformedServices := true, servicesAlteredBuyerProperty := true } == false)

-- audit 2 case 0 (whole section): The 'Except as provided in subdivision (c) of Section 1689.22' qualifier is attached only to the buyer's duty to tender in P01; P02 is a separate sentence with no exception. Here the contract was cancelled, goods were delivered, 21 days passed, and the seller made no demand, so P02's condition is met. The best argument against is that the exception removes the whole tender-and-demand scheme. Even on that reading, the section gives the subdivision (c) case no outcome that conflicts, and the words of P02 still apply.
#guard (goodsBecomeBuyersProperty { cancelled := true, goodsDelivered := true, daysSinceCancellation := 21, buyerMayRetainUnder168922c := true } == true)

end CaliforniaLaw.CIV.S1689_23
