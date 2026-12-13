/-!
# Commercial Code § 2501

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) The buyer obtains a special property and an insurable interest in goods by identification of existing goods as goods to which the contract refers even though the goods so identified are nonconforming and he has an option to return or reject them.

**P02** Such identification can be made at any time and in any manner explicitly agreed to by the parties.

**P03** In the absence of explicit agreement identification occurs

**P04** (a) When the contract is made if it is for the sale of goods already existing and identified;

**P05** (b) If the contract is for the
sale of future goods other than those described in paragraph (c), when goods are shipped, marked or otherwise designated by the seller as goods to which the contract refers;

**P06** (c) If the contract is for the sale of unborn young or future crops, when the crops are planted or otherwise become growing crops or the young are conceived.

**P07** (2) The seller retains an insurable interest in goods so long as title to or any security interest in the goods remains in him and where the identification is by the seller alone he may until default or insolvency or notification to the buyer that the identification is final substitute other goods for those identified.

**P08** (3) Nothing in this section impairs any insurable interest recognized under any other statute or rule of law.
-/

/-!
## Choices made where the text is open

- P07: must the seller still hold title or a security interest to substitute goods? I read the substitution clause as independent of that.
- P07: "until default or insolvency or notification": I end the right at any one of the three. The text does not say whose insolvency or default; I take the seller's.
- P02/P03: if the parties explicitly agree on identification, I apply only that agreement and ignore the default events (a) to (c). Is that right?
- P01: identification needs existing goods, so buyerHasInterest is false when goodsExisting is false, even for crops or young the default events cover. Is that intended?
- P04: the default event is the contract being made; I do not check the goods are in fact identified beyond the kind given.
- P01: the buyer's option to return or reject nonconforming goods does not change the result and is not modelled.
- Explicit agreement exists but agreed identification has not happened, while the default rule (P04-P06) would be met: P02 says identification "can be made" as agreed (permissive), so whether the default rules are wholly displaced is not certain.
- goodsExisting = false: P01 speaks of "existing goods", but P05/P06 identify future goods, unborn young and crops; how the flag interacts with them is unclear.
- Whether the seller's right to substitute (P07) also requires that title or a security interest remain in the seller.
- Seller substitution when not identified at all, or when the contract is not yet made.
-/

/-!
## Points a checker marked as unclear or missing

- P07 says 'until default or insolvency' without saying whose default or insolvency. The code uses the seller's (sellerDefaulted, sellerInsolvent). If the words mean the buyer's, there is no fact for that. Both readings are possible from the text alone.
- P08 keeps insurable interests that exist under other law. No fact represents such an interest, so sellerHasInsurableInterest and buyerHasInterest can return false where another statute gives an interest. The docstrings disclaim P08.
- P01's point that nonconformity and an option to return or reject do not defeat the buyer's interest has no fields. The code is consistent with it, because nothing reduces the interest.
-/

namespace CaliforniaLaw.COM.S2501

/-- How the goods stand when the contract is made (P04-P06). -/
inductive GoodsKind where
  /-- Goods already existing and identified when the contract is made (P04). -/
  | existingIdentified
  /-- Other existing goods, or future goods not unborn young or future crops (P05). -/
  | otherFuture
  /-- Unborn young or future crops (P06). -/
  | unbornOrCrops
  deriving DecidableEq, Repr

/-- Facts about a sale of goods. -/
structure Case where
  /-- Kind of goods under the contract (P04-P06). -/
  kind : GoodsKind := GoodsKind.existingIdentified
  /-- The parties explicitly agreed on a time or manner of identification (P02). -/
  explicitAgreement : Bool := false
  /-- If explicitly agreed (P02), the agreed identification has happened. -/
  agreedIdentificationDone : Bool := false
  /-- The contract has been made (P04). -/
  contractMade : Bool := true
  /-- Goods have been shipped, marked or otherwise designated by the seller as the contract goods (P05). -/
  shippedMarkedOrDesignated : Bool := false
  /-- Crops have been planted/become growing, or the young have been conceived (P06). -/
  cropsGrowingOrYoungConceived : Bool := false
  /-- Goods are existing goods (P01). -/
  goodsExisting : Bool := true
  /-- Seller still holds title to the goods (P07). -/
  sellerHoldsTitle : Bool := false
  /-- Seller still holds a security interest in the goods (P07). -/
  sellerHoldsSecurityInterest : Bool := false
  /-- Identification was made by the seller alone (P07). -/
  identifiedBySellerAlone : Bool := false
  /-- Seller has defaulted (P07). -/
  sellerDefaulted : Bool := false
  /-- Seller is insolvent (P07). -/
  sellerInsolvent : Bool := false
  /-- Seller has notified the buyer that the identification is final (P07). -/
  notifiedFinal : Bool := false
  deriving DecidableEq, Repr

/-- True if identification of the goods has occurred (P01-P06), so the buyer has a special
property and insurable interest. Does NOT cover insurable interests under other law (P08). -/
-- P01: "The buyer obtains a special property and an insurable interest in goods by
-- identification of existing goods as goods to which the contract refers".
-- P02: "Such identification can be made at any time and in any manner explicitly agreed to by
-- the parties." P03: "In the absence of explicit agreement identification occurs" (a) when the
-- contract is made for existing identified goods; (b) for other future goods, when shipped,
-- marked or otherwise designated by the seller; (c) for unborn young or future crops, when
-- planted or growing, or the young conceived.
-- Reading: with an explicit agreement only the agreed identification counts; the default
-- events apply only without one. Identification needs existing goods (P01).
def buyerHasInterest (c : Case) : Bool :=
  c.goodsExisting &&
    (if c.explicitAgreement then c.agreedIdentificationDone
     else
       match c.kind with
       | GoodsKind.existingIdentified => c.contractMade
       | GoodsKind.otherFuture => c.shippedMarkedOrDesignated
       | GoodsKind.unbornOrCrops => c.cropsGrowingOrYoungConceived)

/-- True if the seller has an insurable interest (P07 only: title or security interest remains
in the seller). Does NOT cover interests under other law (P08). -/
-- "The seller retains an insurable interest in goods so long as title to or any security
-- interest in the goods remains in him".
def sellerHasInsurableInterest (c : Case) : Bool :=
  c.sellerHoldsTitle || c.sellerHoldsSecurityInterest

/-- True if the seller may substitute other goods for those identified (P07). -/
-- "where the identification is by the seller alone he may until default or insolvency or
-- notification to the buyer that the identification is final substitute other goods for those
-- identified."
-- Reading: needs identification by seller alone; ends at any one of default, insolvency or
-- notice of finality. Not tied to the seller still holding title or a security interest.
def sellerMaySubstitute (c : Case) : Bool :=
  c.identifiedBySellerAlone && !c.sellerDefaulted && !c.sellerInsolvent && !c.notifiedFinal

#guard buyerHasInterest {} = true
#guard buyerHasInterest { contractMade := false } = false
#guard buyerHasInterest { kind := GoodsKind.otherFuture } = false
#guard buyerHasInterest { kind := GoodsKind.otherFuture, shippedMarkedOrDesignated := true } = true
#guard buyerHasInterest { kind := GoodsKind.unbornOrCrops } = false
#guard buyerHasInterest { kind := GoodsKind.unbornOrCrops, cropsGrowingOrYoungConceived := true } = true
#guard buyerHasInterest { explicitAgreement := true, agreedIdentificationDone := false } = false
#guard buyerHasInterest { explicitAgreement := true, agreedIdentificationDone := true, kind := GoodsKind.otherFuture } = true
#guard buyerHasInterest { kind := GoodsKind.otherFuture, explicitAgreement := true, shippedMarkedOrDesignated := true } = false
#guard buyerHasInterest { goodsExisting := false } = false
#guard sellerHasInsurableInterest {} = false
#guard sellerHasInsurableInterest { sellerHoldsTitle := true } = true
#guard sellerHasInsurableInterest { sellerHoldsSecurityInterest := true } = true
#guard sellerMaySubstitute { identifiedBySellerAlone := true } = true
#guard sellerMaySubstitute { identifiedBySellerAlone := false } = false
#guard sellerMaySubstitute { identifiedBySellerAlone := true, sellerDefaulted := true } = false
#guard sellerMaySubstitute { identifiedBySellerAlone := true, sellerInsolvent := true } = false
#guard sellerMaySubstitute { identifiedBySellerAlone := true, notifiedFinal := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- existing identified, contract made (P01 P03 P04): identification when contract is made
#guard (buyerHasInterest {kind := GoodsKind.existingIdentified, contractMade := true} == true)

-- existing identified, no contract yet (P03 P04): identification occurs when contract is made
#guard (buyerHasInterest {kind := GoodsKind.existingIdentified, contractMade := false} == false)

-- future goods not designated (P03 P05): not yet shipped, marked or designated
#guard (buyerHasInterest {kind := GoodsKind.otherFuture} == false)

-- future goods shipped (P01 P03 P05): designated by seller
#guard (buyerHasInterest {kind := GoodsKind.otherFuture, shippedMarkedOrDesignated := true} == true)

-- crops not planted (P03 P06): not yet growing/conceived
#guard (buyerHasInterest {kind := GoodsKind.unbornOrCrops} == false)

-- crops growing (P01 P03 P06): crops planted/growing
#guard (buyerHasInterest {kind := GoodsKind.unbornOrCrops, cropsGrowingOrYoungConceived := true} == true)

-- crops marked but not planted (P05 P06): (b) excludes goods in (c); (c) needs growing
#guard (buyerHasInterest {kind := GoodsKind.unbornOrCrops, shippedMarkedOrDesignated := true} == false)

-- explicit agreement done (P01 P02): identification as explicitly agreed
#guard (buyerHasInterest {kind := GoodsKind.otherFuture, explicitAgreement := true, agreedIdentificationDone := true} == true)

-- seller holds title (P07): title remains in seller
#guard (sellerHasInsurableInterest {sellerHoldsTitle := true} == true)

-- seller holds security interest (P07): security interest remains
#guard (sellerHasInsurableInterest {sellerHoldsSecurityInterest := true} == true)

-- seller holds both (P07): title and security interest
#guard (sellerHasInsurableInterest {sellerHoldsTitle := true, sellerHoldsSecurityInterest := true} == true)

-- seller holds neither (P07): nothing remains in seller
#guard (sellerHasInsurableInterest {} == false)

-- seller alone may substitute (P07): seller-alone identification, before default/insolvency/notice
#guard (sellerMaySubstitute {kind := GoodsKind.otherFuture, shippedMarkedOrDesignated := true, identifiedBySellerAlone := true, sellerHoldsTitle := true} == true)

-- substitute after default (P07): only until default
#guard (sellerMaySubstitute {kind := GoodsKind.otherFuture, shippedMarkedOrDesignated := true, identifiedBySellerAlone := true, sellerHoldsTitle := true, sellerDefaulted := true} == false)

-- substitute after insolvency (P07): only until insolvency
#guard (sellerMaySubstitute {kind := GoodsKind.otherFuture, shippedMarkedOrDesignated := true, identifiedBySellerAlone := true, sellerHoldsTitle := true, sellerInsolvent := true} == false)

-- substitute after final notice (P07): only until notification identification is final
#guard (sellerMaySubstitute {kind := GoodsKind.otherFuture, shippedMarkedOrDesignated := true, identifiedBySellerAlone := true, sellerHoldsTitle := true, notifiedFinal := true} == false)

-- not identified by seller alone (P07): right only where identification by seller alone
#guard (sellerMaySubstitute {kind := GoodsKind.otherFuture, shippedMarkedOrDesignated := true, identifiedBySellerAlone := false, sellerHoldsTitle := true} == false)

end CaliforniaLaw.COM.S2501
