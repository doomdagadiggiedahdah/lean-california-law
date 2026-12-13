/-!
# Commercial Code § 2324

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** Under a term “no arrival, no sale” or terms of like meaning, unless otherwise agreed,

**P02** (a) The seller must properly ship conforming goods and if they arrive by any means he must tender them on arrival but he assumes no obligation that the goods will arrive unless he has caused the nonarrival; and

**P03** (b) Where without fault of the seller the goods are in part lost or have so deteriorated as no longer to conform to the contract or arrive after the contract time, the buyer may proceed as if there had been casualty to identified goods (Section 2613).
-/

/-!
## Choices made where the text is open

- "No obligation that the goods will arrive unless he has caused the nonarrival": I read a seller who caused nonarrival as not having performed (result 0). The text does not say what the seller owes in that case.
- "Properly ship conforming goods" is read as the single fact sellerShippedProperly.
- "Terms of like meaning" is left to whoever fills in hasNoArrivalNoSaleTerm.
- P03 "arrive after the contract time" counts as a trigger even though the goods did arrive. It is read as one combined fact in the header.
- P03 says "may proceed as if casualty" but Section 2613 is outside this section, so the buyer's actual options are not modelled.
- Whether the seller has performed when goods were properly shipped but the seller caused the nonarrival.
- Whether the buyer's casualty remedy is lost when the parties "otherwise agreed" (the agreement's content is unknown).
- Whether the buyer's casualty remedy depends on the seller having properly shipped conforming goods.
-/

/-!
## Points a checker marked as unclear or missing

- P03 joins three different events in one boolean, partLostDeterioratedOrLate; this does not change any answer.
-/

namespace CaliforniaLaw.COM.S2324

/-- Facts about one "no arrival, no sale" contract (P01-P03). -/
structure Case where
  /-- True if the contract has a "no arrival, no sale" term or one of like meaning (P01). -/
  hasNoArrivalNoSaleTerm : Bool := true
  /-- True if the parties otherwise agreed, displacing the default rules (P01). -/
  otherwiseAgreed : Bool := false
  /-- True if the seller properly shipped conforming goods (P02). -/
  sellerShippedProperly : Bool := false
  /-- True if the goods arrived by any means (P02). -/
  goodsArrived : Bool := false
  /-- True if the seller tendered the goods on arrival (P02). -/
  sellerTendered : Bool := false
  /-- True if the seller caused the nonarrival (P02). -/
  sellerCausedNonarrival : Bool := false
  /-- True if the goods are in part lost, or deteriorated so as no longer to conform, or arrived after the contract time (P03). -/
  partLostDeterioratedOrLate : Bool := false
  /-- True if that happened without fault of the seller (P03). -/
  withoutSellerFault : Bool := true
  deriving DecidableEq, Repr

/-- 1 if the seller has performed the seller's obligations under (a) (properly shipped, and tendered on arrival if the goods arrived), and 0 otherwise. Returns 0 if the term does not apply or the parties otherwise agreed. Does not cover remedies. -/
-- P01: "Under a term 'no arrival, no sale' ... unless otherwise agreed,"
-- P02: "The seller must properly ship conforming goods and if they arrive by any means he must tender them
-- on arrival but he assumes no obligation that the goods will arrive unless he has caused the nonarrival"
-- Reading: performed = shipped properly, and tendered if arrived, and did not cause nonarrival.
def sellerPerformed (c : Case) : Nat :=
  if c.hasNoArrivalNoSaleTerm && !c.otherwiseAgreed && c.sellerShippedProperly
      && (!c.goodsArrived || c.sellerTendered) && !c.sellerCausedNonarrival then 1 else 0

/-- 1 if the buyer may proceed as if there had been casualty to identified goods (Section 2613) under (b), else 0. -/
-- P03: "Where without fault of the seller the goods are in part lost or have so deteriorated as no longer
-- to conform to the contract or arrive after the contract time, the buyer may proceed as if there had been
-- casualty to identified goods (Section 2613)."
def buyerMayTreatAsCasualty (c : Case) : Nat :=
  if c.hasNoArrivalNoSaleTerm && !c.otherwiseAgreed && c.partLostDeterioratedOrLate && c.withoutSellerFault
  then 1 else 0

#guard sellerPerformed { sellerShippedProperly := true, goodsArrived := true, sellerTendered := true } == 1
#guard sellerPerformed { sellerShippedProperly := true, goodsArrived := true, sellerTendered := false } == 0
#guard sellerPerformed { sellerShippedProperly := true } == 1
#guard sellerPerformed { sellerShippedProperly := true, sellerCausedNonarrival := true } == 0
#guard sellerPerformed { sellerShippedProperly := false } == 0
#guard sellerPerformed { sellerShippedProperly := true, otherwiseAgreed := true } == 0
#guard sellerPerformed { sellerShippedProperly := true, hasNoArrivalNoSaleTerm := false } == 0
#guard buyerMayTreatAsCasualty { partLostDeterioratedOrLate := true } == 1
#guard buyerMayTreatAsCasualty { partLostDeterioratedOrLate := true, withoutSellerFault := false } == 0
#guard buyerMayTreatAsCasualty { partLostDeterioratedOrLate := false } == 0
#guard buyerMayTreatAsCasualty { partLostDeterioratedOrLate := true, otherwiseAgreed := true } == 0
#guard buyerMayTreatAsCasualty { partLostDeterioratedOrLate := true, hasNoArrivalNoSaleTerm := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- shipped, arrived, tendered (P02): shipped and tendered on arrival
#guard (sellerPerformed {sellerShippedProperly := true, goodsArrived := true, sellerTendered := true} == 1)

-- shipped, arrived, not tendered (P02): must tender on arrival
#guard (sellerPerformed {sellerShippedProperly := true, goodsArrived := true, sellerTendered := false} == 0)

-- shipped, not arrived, not caused by seller (P02): no obligation that goods arrive
#guard (sellerPerformed {sellerShippedProperly := true, goodsArrived := false, sellerCausedNonarrival := false} == 1)

-- not shipped properly (P02): must properly ship conforming goods
#guard (sellerPerformed {sellerShippedProperly := false} == 0)

-- not shipped properly though tendered (P02): proper shipment required
#guard (sellerPerformed {sellerShippedProperly := false, goodsArrived := true, sellerTendered := true} == 0)

-- otherwise agreed (P01): header: 0 if otherwise agreed
#guard (sellerPerformed {otherwiseAgreed := true, sellerShippedProperly := true, goodsArrived := true, sellerTendered := true} == 0)

-- no such term (P01): term does not apply
#guard (sellerPerformed {hasNoArrivalNoSaleTerm := false, sellerShippedProperly := true, goodsArrived := true, sellerTendered := true} == 0)

-- part lost without fault (P03): buyer may proceed under 2613
#guard (buyerMayTreatAsCasualty {sellerShippedProperly := true, goodsArrived := true, partLostDeterioratedOrLate := true, withoutSellerFault := true} == 1)

-- late without fault, not arrived flag (P03): part lost, deteriorated or late without seller fault
#guard (buyerMayTreatAsCasualty {sellerShippedProperly := true, partLostDeterioratedOrLate := true} == 1)

-- part lost with seller fault (P03): must be without fault of seller
#guard (buyerMayTreatAsCasualty {sellerShippedProperly := true, goodsArrived := true, partLostDeterioratedOrLate := true, withoutSellerFault := false} == 0)

-- no loss or deterioration (P03): no triggering event
#guard (buyerMayTreatAsCasualty {sellerShippedProperly := true, goodsArrived := true, partLostDeterioratedOrLate := false} == 0)

-- no loss and with fault (P03): no triggering event
#guard (buyerMayTreatAsCasualty {partLostDeterioratedOrLate := false, withoutSellerFault := false} == 0)

-- no such term, buyer (P01 P03): rule applies only under the term
#guard (buyerMayTreatAsCasualty {hasNoArrivalNoSaleTerm := false, sellerShippedProperly := true, partLostDeterioratedOrLate := true} == 0)

end CaliforniaLaw.COM.S2324
