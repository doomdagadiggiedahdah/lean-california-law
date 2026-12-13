/-!
# Civil Code § 1689.11

Status: **passed**

## The law

Stats. 1973, Ch. 554. In force from between 1973-01-01 and 1975-01-01 (exact day not in files).

**P01** (a) Except as provided in subdivision (c) of Section 1689.10, within 20 days after a home solicitation contract or offer has been canceled, the buyer, upon demand, must tender to the seller any goods delivered by the seller pursuant to the sale or offer, but he is not obligated to tender at any place other than his own address.

**P02** If the seller fails to demand possession of goods within 20 days after cancellation, the goods become the property of the buyer without obligation to pay for them.

**P03** (b) The buyer has a duty to take reasonable care of the goods in his possession both prior to
cancellation and during the 20-day period following.

**P04** During the 20-day period after cancellation, except for the buyer’s duty of care, the goods are at the seller’s risk.

**P05** (c) If the seller has performed any services pursuant to a home solicitation contract or offer prior to its cancellation, the seller is entitled to no compensation.

**P06** If the seller’s services result in the alteration of property of the buyer, the seller shall restore the property to substantially as good condition as it was at the time the services were rendered.
-/

/-!
## Choices made where the text is open

- P01: the tender duty is read as arising only from a seller demand made on or before day 20; I did not also require that the date asked about is within 20 days. Whether a late tender after a timely demand still matters is not decided.
- P01: "Except as provided in subdivision (c) of Section 1689.10" is read through the header field sellerHasComplied (duty exists only if true). Section 1689.10 is not in the files.
- P02: "fails to demand within 20 days" is read as no demand, or a demand after day 20, and more than 20 days have passed.
- P04: "at the seller's risk" is read as: seller bears loss during days 0-20 unless the buyer failed in reasonable care. goodsLostOrDamaged is not required by sellerBearsLoss (header text describes it only by period and care).
- P03: the duty of care before cancellation is not modelled separately; risk before cancellation is not stated in the text.
- P05: "entitled to no compensation" is read as 0 cents regardless of the value of services.
- Whether the P02 property transfer also needs the seller to have complied (1689.10(c)) is unclear.
- Whether the 1689.10(c) exception removes the tender duty whenever sellerHasComplied is false; the content of 1689.10(c) is not in this section.
- Whether the duty to tender persists after day 20 when the seller demanded within 20 days but the buyer has not yet tendered.
- Whether the seller bears loss on day 0 (the day of cancellation itself) or for goods not lost or damaged.
- Whether P05 limits compensation when the contract was never canceled.
-/

/-!
## Points a checker marked as unclear or missing

- in P01, 'within 20 days' could limit when the demand must be made or when the tender must happen. The code uses the demand-timing reading, which is consistent with P02.
- the content of the 1689.10(c) exception is not in the section's text. The code models it as sellerHasComplied (defaulting to false, meaning the buyer need not tender). Its meaning comes from outside this section and cannot be checked against these words.
- P06's duty to restore altered property, and P01's limit that tender is owed only at the buyer's address, are not computed.
-/

namespace CaliforniaLaw.CIV.S1689_11

/-- A canceled home solicitation contract or offer (CIV 1689.11). -/
structure Case where
  /-- The contract or offer has been canceled (P01). -/
  canceled : Bool := false
  /-- Whole days since cancellation, as of the date asked about (P01, P02, P04). -/
  daysSinceCancellation : Nat := 0
  /-- The seller delivered goods under the sale or offer (P01). -/
  goodsDelivered : Bool := false
  /-- Days after cancellation on which the seller demanded possession; none if never demanded (P01, P02). -/
  sellerDemandDay : Option Nat := none
  /-- The seller has complied with its obligations under Sections 1689.7 to 1689.11, so the buyer may not keep the goods under 1689.10(c) (P01). -/
  sellerHasComplied : Bool := false
  /-- The seller performed services before cancellation (P05). -/
  servicesPerformed : Bool := false
  /-- Value of those services in cents (P05). -/
  servicesValueCents : Nat := 0
  /-- Cause of loss: the buyer failed to take reasonable care of the goods (P03, P04). -/
  buyerFailedReasonableCare : Bool := false
  /-- The goods were lost, damaged or destroyed at the time asked about (P04). -/
  goodsLostOrDamaged : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the seller demanded possession on a day within 20 days after cancellation. -/
def demandedWithin20 (c : Case) : Bool :=
  match c.sellerDemandDay with
  | some d => decide (d ≤ 20)
  | none => false

/- "Except as provided in subdivision (c) of Section 1689.10, within 20 days after a home solicitation
contract or offer has been canceled, the buyer, upon demand, must tender to the seller any goods
delivered by the seller pursuant to the sale or offer". The 1689.10(c) exception is the field
sellerHasComplied (false means the buyer may keep the goods). Demand is required; a demand on day 20
is in time. Plainest reading: the duty arises from a timely demand. -/
/-- True when the buyer must, upon demand, tender the goods to the seller (at the buyer's own address) (P01). Does not say where. -/
def buyerMustTenderGoods (c : Case) : Bool :=
  c.canceled && c.goodsDelivered && c.sellerHasComplied && demandedWithin20 c

/- "If the seller fails to demand possession of goods within 20 days after cancellation, the goods
become the property of the buyer without obligation to pay for them." Day 20 is still within 20 days. -/
/-- True when the goods have become the buyer's property without obligation to pay, because the seller did not demand them within 20 days after cancellation (P02). -/
def goodsBecomeBuyersProperty (c : Case) : Bool :=
  c.canceled && c.goodsDelivered && decide (20 < c.daysSinceCancellation) && !demandedWithin20 c

/- "During the 20-day period after cancellation, except for the buyer's duty of care, the goods are
at the seller's risk." and "The buyer has a duty to take reasonable care of the goods". -/
/-- True when the seller bears the loss of the goods, i.e. within 20 days after cancellation and the buyer did not fail in the duty of care (P03, P04). -/
def sellerBearsLoss (c : Case) : Bool :=
  c.canceled && decide (c.daysSinceCancellation ≤ 20) && !c.buyerFailedReasonableCare

/- "If the seller has performed any services pursuant to a home solicitation contract or offer prior
to its cancellation, the seller is entitled to no compensation." -/
/-- Compensation in cents the seller is entitled to for services performed before cancellation (P05). Does not cover restoring altered property (P06). -/
def sellerServicesCompensationCents (c : Case) : Nat :=
  0

#guard buyerMustTenderGoods { canceled := true, goodsDelivered := true, sellerHasComplied := true, sellerDemandDay := some 20 } = true
#guard buyerMustTenderGoods { canceled := true, goodsDelivered := true, sellerHasComplied := true, sellerDemandDay := some 21 } = false
#guard buyerMustTenderGoods { canceled := true, goodsDelivered := true, sellerHasComplied := true, sellerDemandDay := none } = false
#guard buyerMustTenderGoods { canceled := true, goodsDelivered := true, sellerHasComplied := false, sellerDemandDay := some 5 } = false
#guard buyerMustTenderGoods { canceled := false, goodsDelivered := true, sellerHasComplied := true, sellerDemandDay := some 5 } = false
#guard goodsBecomeBuyersProperty { canceled := true, goodsDelivered := true, daysSinceCancellation := 21 } = true
#guard goodsBecomeBuyersProperty { canceled := true, goodsDelivered := true, daysSinceCancellation := 20 } = false
#guard goodsBecomeBuyersProperty { canceled := true, goodsDelivered := true, daysSinceCancellation := 30, sellerDemandDay := some 20 } = false
#guard goodsBecomeBuyersProperty { canceled := true, goodsDelivered := true, daysSinceCancellation := 30, sellerDemandDay := some 25 } = true
#guard sellerBearsLoss { canceled := true, daysSinceCancellation := 20 } = true
#guard sellerBearsLoss { canceled := true, daysSinceCancellation := 21 } = false
#guard sellerBearsLoss { canceled := true, daysSinceCancellation := 5, buyerFailedReasonableCare := true } = false
#guard sellerServicesCompensationCents { servicesPerformed := true, servicesValueCents := 5000 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- demand on day 10 (P01): demand within 20 days
#guard (buyerMustTenderGoods {canceled := true, daysSinceCancellation := 10, goodsDelivered := true, sellerDemandDay := some 10, sellerHasComplied := true} == true)

-- demand on day 20 (P01): exactly at 20 days
#guard (buyerMustTenderGoods {canceled := true, daysSinceCancellation := 20, goodsDelivered := true, sellerDemandDay := some 20, sellerHasComplied := true} == true)

-- demand on day 19 (P01): one under 20
#guard (buyerMustTenderGoods {canceled := true, daysSinceCancellation := 19, goodsDelivered := true, sellerDemandDay := some 19, sellerHasComplied := true} == true)

-- demand on day 21 (P01 P02): too late; goods are buyer's
#guard (buyerMustTenderGoods {canceled := true, daysSinceCancellation := 21, goodsDelivered := true, sellerDemandDay := some 21, sellerHasComplied := true} == false)

-- no demand (P01): duty only upon demand
#guard (buyerMustTenderGoods {canceled := true, daysSinceCancellation := 5, goodsDelivered := true, sellerDemandDay := none, sellerHasComplied := true} == false)

-- not canceled (P01): applies after cancellation
#guard (buyerMustTenderGoods {canceled := false, daysSinceCancellation := 5, goodsDelivered := true, sellerDemandDay := some 5, sellerHasComplied := true} == false)

-- no goods delivered (P01): nothing to tender
#guard (buyerMustTenderGoods {canceled := true, daysSinceCancellation := 5, goodsDelivered := false, sellerDemandDay := some 5, sellerHasComplied := true} == false)

-- property: day 21 no demand (P02): 20 days passed without demand
#guard (goodsBecomeBuyersProperty {canceled := true, daysSinceCancellation := 21, goodsDelivered := true, sellerDemandDay := none, sellerHasComplied := true} == true)

-- property: day 20 no demand (P02): seller still within 20 days
#guard (goodsBecomeBuyersProperty {canceled := true, daysSinceCancellation := 20, goodsDelivered := true, sellerDemandDay := none, sellerHasComplied := true} == false)

-- property: day 19 no demand (P02): within 20 days
#guard (goodsBecomeBuyersProperty {canceled := true, daysSinceCancellation := 19, goodsDelivered := true, sellerDemandDay := none, sellerHasComplied := true} == false)

-- property: demand day 20, now day 30 (P02): seller demanded within 20 days
#guard (goodsBecomeBuyersProperty {canceled := true, daysSinceCancellation := 30, goodsDelivered := true, sellerDemandDay := some 20, sellerHasComplied := true} == false)

-- property: demand day 21, now day 30 (P02): demand came too late
#guard (goodsBecomeBuyersProperty {canceled := true, daysSinceCancellation := 30, goodsDelivered := true, sellerDemandDay := some 21, sellerHasComplied := true} == true)

-- property: demand day 5, now day 30 (P02): timely demand
#guard (goodsBecomeBuyersProperty {canceled := true, daysSinceCancellation := 30, goodsDelivered := true, sellerDemandDay := some 5, sellerHasComplied := true} == false)

-- property: not canceled (P02): no cancellation
#guard (goodsBecomeBuyersProperty {canceled := false, daysSinceCancellation := 30, goodsDelivered := true, sellerDemandDay := none, sellerHasComplied := true} == false)

-- risk: day 10 (P04): within 20-day period
#guard (sellerBearsLoss {canceled := true, daysSinceCancellation := 10, goodsDelivered := true, sellerHasComplied := true, goodsLostOrDamaged := true} == true)

-- risk: day 20 (P04): last day of period
#guard (sellerBearsLoss {canceled := true, daysSinceCancellation := 20, goodsDelivered := true, sellerHasComplied := true, goodsLostOrDamaged := true} == true)

-- risk: day 21 (P04): period over
#guard (sellerBearsLoss {canceled := true, daysSinceCancellation := 21, goodsDelivered := true, sellerHasComplied := true, goodsLostOrDamaged := true} == false)

-- risk: buyer careless (P03 P04): except buyer's duty of care
#guard (sellerBearsLoss {canceled := true, daysSinceCancellation := 10, goodsDelivered := true, sellerHasComplied := true, goodsLostOrDamaged := true, buyerFailedReasonableCare := true} == false)

-- risk: careless on day 20 (P03 P04): duty of care during 20-day period
#guard (sellerBearsLoss {canceled := true, daysSinceCancellation := 20, goodsDelivered := true, sellerHasComplied := true, goodsLostOrDamaged := true, buyerFailedReasonableCare := true} == false)

-- risk: not canceled (P04): no post-cancellation period
#guard (sellerBearsLoss {canceled := false, daysSinceCancellation := 0, goodsDelivered := true, sellerHasComplied := true, goodsLostOrDamaged := true} == false)

-- services: no compensation (P05): seller entitled to no compensation
#guard (sellerServicesCompensationCents {canceled := true, daysSinceCancellation := 3, servicesPerformed := true, servicesValueCents := 50000} == 0)

-- services: small value (P05): no compensation
#guard (sellerServicesCompensationCents {canceled := true, daysSinceCancellation := 25, servicesPerformed := true, servicesValueCents := 1} == 0)

end CaliforniaLaw.CIV.S1689_11
