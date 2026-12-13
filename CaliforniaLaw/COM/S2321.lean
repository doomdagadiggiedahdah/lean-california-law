/-!
# Commercial Code § 2321

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** Under a contract containing a term C.I.F. or C. & F.

**P02** (1) Where the price is based on or is to be adjusted according to “net landed weights,” “delivered weights,” “out turn” quantity or quality or the like, unless otherwise agreed the seller must reasonably estimate the price.

**P03** The payment due on tender of the documents called for by the contract is the amount so estimated, but after final adjustment of the price a settlement must be made with commercial promptness.

**P04** (2) An agreement described in subdivision (1) or any warranty of quality or condition of the goods on arrival places upon the seller the risk of ordinary deterioration, shrinkage and the like in transportation but has no effect on the place or time of identification to the contract for sale or delivery or on the passing of the risk of loss.

**P05** (3) Unless otherwise agreed where the contract provides for payment on or after arrival of the goods
the seller must before payment allow such preliminary inspection as is feasible; but if the goods are lost delivery of the documents and payment are due when the goods should have arrived.
-/

/-!
## Choices made where the text is open

- Whether "or the like" in P02 covers other arrival-based price measures is left to the caller (modelled by the priceBasedOnArrivalMeasure flag).
- P04 says "an agreement described in subdivision (1)": read as a price based on arrival measures, without the "unless otherwise agreed" carve-out of (1), so agreedOtherwiseOnEstimate does not affect risk allocation.
- The final settlement "with commercial promptness" (P03) and the "no effect on identification or risk of loss" part of P04 are not modelled; "commercial promptness" is a court question.
- P05 "if the goods are lost": modelled only as removing the inspection duty; payment timing is not modelled in the header.
- Header has no fact for whether the seller's estimate was actually "reasonable"; assumed true.
- Arrival-adjusted price where the parties agreed otherwise on the estimate, with no arrival warranty: whether that is still "an agreement described in subdivision (1)" that puts deterioration risk on the seller.
-/

/-!
## Points a checker marked as unclear or missing

- P04 treats any arrival-measure price as 'an agreement described in subdivision (1)' even if the parties agreed otherwise on estimation; that is a fair reading.
- P05 second clause (when goods are lost, delivery of documents and payment fall due when the goods should have arrived) is not modelled; the code only turns off the inspection duty.
- P03 settlement with commercial promptness after final adjustment is not modelled.
-/

namespace CaliforniaLaw.COM.S2321

/-- Shipment term of the contract (P01). -/
inductive ShipTerm where
  /-- Contract contains the term C.I.F. -/
  | cif
  /-- Contract contains the term C. & F. -/
  | cAndF
  /-- Any other term. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a C.I.F. or C. & F. contract (Commercial Code 2321). -/
structure Case where
  /-- The shipment term of the contract (P01). -/
  term : ShipTerm := ShipTerm.cif
  /-- Price is based on or adjusted by "net landed weights," "delivered weights," "out turn" quantity or quality, or the like (P02). -/
  priceBasedOnArrivalMeasure : Bool := false
  /-- The parties agreed otherwise about the seller estimating the price (P02). -/
  agreedOtherwiseOnEstimate : Bool := false
  /-- The seller's reasonable estimate of the price, in cents (P02, P03). -/
  sellerEstimateCents : Nat := 0
  /-- The contract has a warranty of quality or condition of the goods on arrival (P04). -/
  hasArrivalWarranty : Bool := false
  /-- The contract provides for payment on or after arrival of the goods (P05). -/
  paymentOnOrAfterArrival : Bool := false
  /-- The parties agreed otherwise about preliminary inspection before payment (P05). -/
  agreedOtherwiseOnInspection : Bool := false
  /-- The goods are lost (P05). -/
  goodsLost : Bool := false
  deriving DecidableEq, Repr

-- P01: "Under a contract containing a term C.I.F. or C. & F."
def isCifOrCAndF (c : Case) : Bool :=
  c.term == ShipTerm.cif || c.term == ShipTerm.cAndF

/-- Amount in cents due on tender of the documents: the seller's estimate when the price is arrival-adjusted and nothing else was agreed (P02, P03); otherwise 0 here, meaning this section does not set it. Does not cover the later final settlement. -/
-- P02: "Where the price is based on or is to be adjusted according to 'net landed weights,'
-- 'delivered weights,' 'out turn' quantity or quality or the like, unless otherwise agreed the
-- seller must reasonably estimate the price."
-- P03: "The payment due on tender of the documents called for by the contract is the amount so estimated"
def paymentDueOnTenderCents (c : Case) : Nat :=
  if isCifOrCAndF c && c.priceBasedOnArrivalMeasure && !c.agreedOtherwiseOnEstimate
  then c.sellerEstimateCents else 0

/-- True if the seller bears the risk of ordinary deterioration, shrinkage and the like in transportation (P04). Does not cover place or time of identification or passing of risk of loss. -/
-- P04: "An agreement described in subdivision (1) or any warranty of quality or condition of the
-- goods on arrival places upon the seller the risk of ordinary deterioration, shrinkage and the like"
-- Plainest reading: the "agreement described in (1)" is a price based on arrival measures (the
-- "unless otherwise agreed" in (1) is not repeated in (2)).
def sellerBearsOrdinaryDeterioration (c : Case) : Bool :=
  isCifOrCAndF c && (c.priceBasedOnArrivalMeasure || c.hasArrivalWarranty)

/-- True if the seller must allow feasible preliminary inspection before payment (P05). False when the goods are lost or this section does not require it. -/
-- P05: "Unless otherwise agreed where the contract provides for payment on or after arrival of the
-- goods the seller must before payment allow such preliminary inspection as is feasible; but if
-- the goods are lost delivery of the documents and payment are due when the goods should have arrived."
def mustAllowInspectionBeforePayment (c : Case) : Bool :=
  isCifOrCAndF c && c.paymentOnOrAfterArrival && !c.agreedOtherwiseOnInspection && !c.goodsLost

#guard paymentDueOnTenderCents ({ priceBasedOnArrivalMeasure := true, sellerEstimateCents := 500 } : Case) == 500
#guard paymentDueOnTenderCents ({ priceBasedOnArrivalMeasure := true, sellerEstimateCents := 0 } : Case) == 0
#guard paymentDueOnTenderCents ({ priceBasedOnArrivalMeasure := true, agreedOtherwiseOnEstimate := true, sellerEstimateCents := 500 } : Case) == 0
#guard paymentDueOnTenderCents ({ sellerEstimateCents := 500 } : Case) == 0
#guard paymentDueOnTenderCents ({ term := ShipTerm.cAndF, priceBasedOnArrivalMeasure := true, sellerEstimateCents := 1 } : Case) == 1
#guard paymentDueOnTenderCents ({ term := ShipTerm.other, priceBasedOnArrivalMeasure := true, sellerEstimateCents := 500 } : Case) == 0
#guard sellerBearsOrdinaryDeterioration ({ hasArrivalWarranty := true } : Case) == true
#guard sellerBearsOrdinaryDeterioration ({ priceBasedOnArrivalMeasure := true } : Case) == true
#guard sellerBearsOrdinaryDeterioration ({} : Case) == false
#guard mustAllowInspectionBeforePayment ({ paymentOnOrAfterArrival := true } : Case) == true
#guard mustAllowInspectionBeforePayment ({ paymentOnOrAfterArrival := true, goodsLost := true } : Case) == false
#guard mustAllowInspectionBeforePayment ({ paymentOnOrAfterArrival := true, agreedOtherwiseOnInspection := true } : Case) == false
#guard mustAllowInspectionBeforePayment ({} : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- payment: CIF arrival-weight price (P02 P03): payment due is the estimated amount
#guard (paymentDueOnTenderCents {term := .cif, priceBasedOnArrivalMeasure := true, sellerEstimateCents := 150000} == 150000)

-- payment: C&F arrival-weight price (P01 P02 P03): C&F covered
#guard (paymentDueOnTenderCents {term := .cAndF, priceBasedOnArrivalMeasure := true, sellerEstimateCents := 150000} == 150000)

-- payment: other term (P01): section covers only CIF or C&F
#guard (paymentDueOnTenderCents {term := .other, priceBasedOnArrivalMeasure := true, sellerEstimateCents := 150000} == 0)

-- payment: agreed otherwise (P02): unless otherwise agreed
#guard (paymentDueOnTenderCents {term := .cif, priceBasedOnArrivalMeasure := true, agreedOtherwiseOnEstimate := true, sellerEstimateCents := 150000} == 0)

-- payment: price not arrival-based (P02): estimate rule only for arrival-adjusted price
#guard (paymentDueOnTenderCents {term := .cif, priceBasedOnArrivalMeasure := false, sellerEstimateCents := 150000} == 0)

-- deterioration: arrival-weight agreement (P04): agreement in subdivision (1) places risk on seller
#guard (sellerBearsOrdinaryDeterioration {term := .cif, priceBasedOnArrivalMeasure := true} == true)

-- deterioration: arrival warranty only (P04): warranty of condition on arrival
#guard (sellerBearsOrdinaryDeterioration {term := .cif, hasArrivalWarranty := true} == true)

-- deterioration: C&F warranty (P01 P04): C&F covered
#guard (sellerBearsOrdinaryDeterioration {term := .cAndF, hasArrivalWarranty := true} == true)

-- deterioration: neither (P04): no agreement or warranty
#guard (sellerBearsOrdinaryDeterioration {term := .cif} == false)

-- deterioration: other term with warranty (P01): section covers only CIF or C&F
#guard (sellerBearsOrdinaryDeterioration {term := .other, hasArrivalWarranty := true} == false)

-- deterioration: other term arrival price (P01): section covers only CIF or C&F
#guard (sellerBearsOrdinaryDeterioration {term := .other, priceBasedOnArrivalMeasure := true} == false)

-- inspection: payment on arrival (P05): must allow preliminary inspection
#guard (mustAllowInspectionBeforePayment {term := .cif, paymentOnOrAfterArrival := true} == true)

-- inspection: C&F (P01 P05): C&F covered
#guard (mustAllowInspectionBeforePayment {term := .cAndF, paymentOnOrAfterArrival := true} == true)

-- inspection: agreed otherwise (P05): unless otherwise agreed
#guard (mustAllowInspectionBeforePayment {term := .cif, paymentOnOrAfterArrival := true, agreedOtherwiseOnInspection := true} == false)

-- inspection: goods lost (P05): if lost, payment due when goods should have arrived
#guard (mustAllowInspectionBeforePayment {term := .cif, paymentOnOrAfterArrival := true, goodsLost := true} == false)

-- inspection: payment not on arrival (P05): only where payment on or after arrival
#guard (mustAllowInspectionBeforePayment {term := .cif, paymentOnOrAfterArrival := false} == false)

-- inspection: other term (P01): section covers only CIF or C&F
#guard (mustAllowInspectionBeforePayment {term := .other, paymentOnOrAfterArrival := true} == false)

end CaliforniaLaw.COM.S2321
