/-!
# Commercial Code § 2702

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Where the seller discovers the buyer to be insolvent he may refuse delivery except for cash including payment for all goods theretofore delivered under the contract, and stop delivery under this division (Section 2705).

**P02** (2) Where the seller discovers that the buyer has received goods on credit while insolvent he may reclaim the goods upon demand made within 10 days after the receipt, but if misrepresentation of solvency has been made to the particular seller in writing within three months before delivery the 10-day limitation does not apply.

**P03** Except as provided in this subdivision the seller may not base a right to reclaim goods on the buyer’s fraudulent or innocent misrepresentation of solvency or of intent to pay.

**P04** (3) The seller’s right to reclaim under subdivision (2) is subject to the rights of a buyer in ordinary course or other good faith purchaser under this division (Section 2403).

**P05** Successful
reclamation of goods excludes all other remedies with respect to them.
-/

/-!
## Choices made where the text is open

- P03 "Except as provided in this subdivision": I read the exception as only removing the 10-day limit when there was a written misrepresentation within three months. Does it also give a right to reclaim on its own, without credit receipt while insolvent?
- "Within 10 days after the receipt": I count day 10 as in time.
- P04: I treat a protected purchaser as a complete bar to reclaiming from those goods.
- P05 (reclamation excludes all other remedies) is not modelled, as no function returns remedies.
- The header has no field for whether the seller's demand is made to the buyer, or for whether the buyer is still insolvent at demand. I assume neither is needed.
- Whether relyOnlyOnMisrepresentation = true blocks reclamation when receivedGoodsOnCreditWhileInsolvent is also true (the fields conflict).
-/

/-!
## Points a checker marked as unclear or missing

- P01 'payment for all goods theretofore delivered' is modeled as the unpaid price of delivered goods, which is a fair reading.
- P05 (successful reclamation excludes other remedies) is not modeled.
-/

namespace CaliforniaLaw.COM.S2702

/-- Facts about a seller dealing with a buyer who may be insolvent (COM 2702). -/
structure Case where
  /-- The seller has discovered that the buyer is insolvent (P01). -/
  sellerDiscoveredBuyerInsolvent : Bool := false
  /-- Cents of price still unpaid for goods already delivered to the buyer under the contract (P01). -/
  unpaidForDeliveredGoodsCents : Nat := 0
  /-- Cents of price for the goods the seller is now asked to deliver (P01). -/
  priceOfGoodsToDeliverCents : Nat := 0
  /-- The buyer received goods on credit while insolvent, and the seller has discovered this (P02). -/
  receivedGoodsOnCreditWhileInsolvent : Bool := false
  /-- The seller has made a demand to reclaim the goods (P02). -/
  demandMade : Bool := false
  /-- Whole days from the buyer's receipt of the goods to the seller's demand (P02). -/
  daysFromReceiptToDemand : Nat := 0
  /-- The buyer made a written misrepresentation of solvency to this particular seller within three months before delivery (P02). -/
  writtenMisrepresentationToThisSellerWithinThreeMonths : Bool := false
  /-- The only basis the seller relies on to reclaim is the buyer's fraudulent or innocent misrepresentation of solvency or of intent to pay, not the credit-while-insolvent right of P02 (P03). -/
  relyOnlyOnMisrepresentation : Bool := false
  /-- The goods are now held by a buyer in ordinary course or other good faith purchaser from the buyer, protected by Section 2403 (P04). One yes/no decided by that section. -/
  goodsWithProtectedPurchaser : Bool := false
  deriving DecidableEq, Repr

/-- Whether the seller may refuse delivery (except for cash) and stop delivery under P01: 1 yes, 0 no. Does NOT cover Section 2705 stoppage details. -/
-- P01: "Where the seller discovers the buyer to be insolvent he may refuse delivery except for cash
-- including payment for all goods theretofore delivered under the contract, and stop delivery"
def mayRefuseDeliveryExceptForCash (c : Case) : Nat :=
  if c.sellerDiscoveredBuyerInsolvent then 1 else 0

/-- Cents of cash the seller may demand before delivering (new goods plus all unpaid delivered goods, P01). `none` if the seller has no right to insist on cash because it has not discovered insolvency. Does NOT cover interest or costs. -/
-- P01: "refuse delivery except for cash including payment for all goods theretofore delivered"
def cashRequiredCents (c : Case) : Option Nat :=
  if c.sellerDiscoveredBuyerInsolvent then
    some (c.priceOfGoodsToDeliverCents + c.unpaidForDeliveredGoodsCents)
  else none

/-- Whether the seller may reclaim the goods from the buyer under P02-P04: 1 yes, 0 no. Does NOT cover other remedies, which successful reclamation excludes (P05). -/
-- P02: "Where the seller discovers that the buyer has received goods on credit while insolvent he may
-- reclaim the goods upon demand made within 10 days after the receipt, but if misrepresentation of
-- solvency has been made to the particular seller in writing within three months before delivery the
-- 10-day limitation does not apply."
-- P03: "Except as provided in this subdivision the seller may not base a right to reclaim goods on the
-- buyer's fraudulent or innocent misrepresentation of solvency or of intent to pay."
-- P04: "The seller's right to reclaim ... is subject to the rights of a buyer in ordinary course or
-- other good faith purchaser under this division (Section 2403)."
-- Reading chosen: the P03 exception only lifts the 10-day limit; reclaiming still needs credit
-- receipt while insolvent. "Within 10 days" includes day 10.
def mayReclaim (c : Case) : Nat :=
  if !c.relyOnlyOnMisrepresentation
      && c.receivedGoodsOnCreditWhileInsolvent
      && c.demandMade
      && (decide (c.daysFromReceiptToDemand ≤ 10)
          || c.writtenMisrepresentationToThisSellerWithinThreeMonths)
      && !c.goodsWithProtectedPurchaser
  then 1 else 0

#guard mayRefuseDeliveryExceptForCash { sellerDiscoveredBuyerInsolvent := true } == 1
#guard mayRefuseDeliveryExceptForCash {} == 0
#guard cashRequiredCents { sellerDiscoveredBuyerInsolvent := true, unpaidForDeliveredGoodsCents := 5000, priceOfGoodsToDeliverCents := 10000 } == some 15000
#guard cashRequiredCents { unpaidForDeliveredGoodsCents := 5000, priceOfGoodsToDeliverCents := 10000 } == none
#guard cashRequiredCents { sellerDiscoveredBuyerInsolvent := true } == some 0
#guard mayReclaim { receivedGoodsOnCreditWhileInsolvent := true, demandMade := true, daysFromReceiptToDemand := 10 } == 1
#guard mayReclaim { receivedGoodsOnCreditWhileInsolvent := true, demandMade := true, daysFromReceiptToDemand := 11 } == 0
#guard mayReclaim { receivedGoodsOnCreditWhileInsolvent := true, demandMade := true, daysFromReceiptToDemand := 9 } == 1
#guard mayReclaim { receivedGoodsOnCreditWhileInsolvent := true, demandMade := true, daysFromReceiptToDemand := 40, writtenMisrepresentationToThisSellerWithinThreeMonths := true } == 1
#guard mayReclaim { receivedGoodsOnCreditWhileInsolvent := true, demandMade := true, daysFromReceiptToDemand := 5, goodsWithProtectedPurchaser := true } == 0
#guard mayReclaim { receivedGoodsOnCreditWhileInsolvent := true, demandMade := true, daysFromReceiptToDemand := 5, relyOnlyOnMisrepresentation := true } == 0
#guard mayReclaim { receivedGoodsOnCreditWhileInsolvent := true, daysFromReceiptToDemand := 5 } == 0
#guard mayReclaim { demandMade := true, daysFromReceiptToDemand := 5 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing discovered: no refusal (P01): P01 applies only where the seller discovers insolvency
#guard (mayRefuseDeliveryExceptForCash {} == 0)

-- insolvency discovered: may refuse except for cash (P01): P01 lets seller refuse delivery except for cash
#guard (mayRefuseDeliveryExceptForCash {sellerDiscoveredBuyerInsolvent := true} == 1)

-- cash = new goods + unpaid delivered goods (P01): cash including payment for all goods theretofore delivered: 1000 + 500 = 1500
#guard (cashRequiredCents {sellerDiscoveredBuyerInsolvent := true, unpaidForDeliveredGoodsCents := 500, priceOfGoodsToDeliverCents := 1000} == some 1500)

-- cash with nothing unpaid (P01): 2000 + 0 = 2000
#guard (cashRequiredCents {sellerDiscoveredBuyerInsolvent := true, unpaidForDeliveredGoodsCents := 0, priceOfGoodsToDeliverCents := 2000} == some 2000)

-- no insolvency discovered: no cash right (P01): P01 right arises only on discovery of insolvency
#guard (cashRequiredCents {unpaidForDeliveredGoodsCents := 500, priceOfGoodsToDeliverCents := 1000} == (none : Option Nat))

-- reclaim demand on day 10 (P02): demand within 10 days after receipt
#guard (mayReclaim {receivedGoodsOnCreditWhileInsolvent := true, demandMade := true, daysFromReceiptToDemand := 10} == 1)

-- reclaim demand on day 9 (P02): within 10 days
#guard (mayReclaim {receivedGoodsOnCreditWhileInsolvent := true, demandMade := true, daysFromReceiptToDemand := 9} == 1)

-- reclaim demand on day 0 (P02): within 10 days
#guard (mayReclaim {receivedGoodsOnCreditWhileInsolvent := true, demandMade := true, daysFromReceiptToDemand := 0} == 1)

-- reclaim demand on day 11 (P02): outside 10 days, no written misrepresentation
#guard (mayReclaim {receivedGoodsOnCreditWhileInsolvent := true, demandMade := true, daysFromReceiptToDemand := 11} == 0)

-- day 11 with written misrepresentation (P02): 10-day limitation does not apply
#guard (mayReclaim {receivedGoodsOnCreditWhileInsolvent := true, demandMade := true, daysFromReceiptToDemand := 11, writtenMisrepresentationToThisSellerWithinThreeMonths := true} == 1)

-- day 90 with written misrepresentation (P02): 10-day limitation does not apply
#guard (mayReclaim {receivedGoodsOnCreditWhileInsolvent := true, demandMade := true, daysFromReceiptToDemand := 90, writtenMisrepresentationToThisSellerWithinThreeMonths := true} == 1)

-- no demand made (P02): reclaim upon demand
#guard (mayReclaim {receivedGoodsOnCreditWhileInsolvent := true, demandMade := false, daysFromReceiptToDemand := 5} == 0)

-- goods with good faith purchaser (P02 P04): right subject to rights of buyer in ordinary course
#guard (mayReclaim {receivedGoodsOnCreditWhileInsolvent := true, demandMade := true, daysFromReceiptToDemand := 5, goodsWithProtectedPurchaser := true} == 0)

-- good faith purchaser beats misrepresentation case (P02 P04): P04 subjects the P02 right to purchaser's rights
#guard (mayReclaim {receivedGoodsOnCreditWhileInsolvent := true, demandMade := true, daysFromReceiptToDemand := 30, writtenMisrepresentationToThisSellerWithinThreeMonths := true, goodsWithProtectedPurchaser := true} == 0)

-- misrepresentation only, no credit while insolvent (P03): may not base reclaim on misrepresentation except as in P02
#guard (mayReclaim {relyOnlyOnMisrepresentation := true, demandMade := true, daysFromReceiptToDemand := 2} == 0)

-- not received on credit while insolvent (P02): P02 condition not met
#guard (mayReclaim {demandMade := true, daysFromReceiptToDemand := 3} == 0)

end CaliforniaLaw.COM.S2702
