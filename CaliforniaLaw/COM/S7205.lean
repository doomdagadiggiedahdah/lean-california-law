/-!
# Commercial Code § 7205

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** A buyer in ordinary course of business of fungible goods sold and delivered by a warehouse that is also in the business of buying and selling such goods takes the goods free of any claim under a warehouse receipt even if the receipt is negotiable and has been duly negotiated.
-/

/-!
## Points a checker marked as unclear or missing

- When a condition fails, P01 does not say the receipt claim prevails; it only stops cutting the claim off. The function returns false in that case, which fits if false is read as 'P01 does not give the buyer this protection'.
-/

namespace CaliforniaLaw.COM.S7205

/-- Facts about one purchase of goods from a warehouse. -/
structure Case where
  /-- P01: the purchaser is a buyer in ordinary course of business (a yes/no left to the definition elsewhere). -/
  buyerInOrdinaryCourse : Bool := false
  /-- P01: the goods are fungible goods. -/
  goodsFungible : Bool := false
  /-- P01: the goods were sold AND delivered to the buyer by a warehouse (the seller is the warehouse). -/
  soldAndDeliveredByWarehouse : Bool := false
  /-- P01: that warehouse is also in the business of buying and selling such goods. -/
  warehouseAlsoBuysAndSellsSuchGoods : Bool := false
  /-- P01: a warehouse receipt covers the goods and has been negotiable and duly negotiated. Does not change the answer under P01. -/
  receiptNegotiableAndDulyNegotiated : Bool := false
  deriving DecidableEq, Repr

/-- True when the buyer takes the goods free of any claim under the warehouse receipt (P01). Does NOT cover claims other than under the receipt, or whether the buyer is in ordinary course (taken as given by the field). -/
-- "A buyer in ordinary course of business of fungible goods sold and delivered by a warehouse that is also in the business of buying and selling such goods takes the goods free of any claim under a warehouse receipt even if the receipt is negotiable and has been duly negotiated."
-- "even if" means the receipt field does not matter.
def takesFreeOfReceiptClaim (c : Case) : Bool :=
  c.buyerInOrdinaryCourse && c.goodsFungible && c.soldAndDeliveredByWarehouse && c.warehouseAlsoBuysAndSellsSuchGoods

#guard takesFreeOfReceiptClaim {} = false
#guard takesFreeOfReceiptClaim { buyerInOrdinaryCourse := true, goodsFungible := true, soldAndDeliveredByWarehouse := true, warehouseAlsoBuysAndSellsSuchGoods := true } = true
#guard takesFreeOfReceiptClaim { buyerInOrdinaryCourse := true, goodsFungible := true, soldAndDeliveredByWarehouse := true, warehouseAlsoBuysAndSellsSuchGoods := true, receiptNegotiableAndDulyNegotiated := true } = true
#guard takesFreeOfReceiptClaim { buyerInOrdinaryCourse := false, goodsFungible := true, soldAndDeliveredByWarehouse := true, warehouseAlsoBuysAndSellsSuchGoods := true } = false
#guard takesFreeOfReceiptClaim { buyerInOrdinaryCourse := true, goodsFungible := false, soldAndDeliveredByWarehouse := true, warehouseAlsoBuysAndSellsSuchGoods := true } = false
#guard takesFreeOfReceiptClaim { buyerInOrdinaryCourse := true, goodsFungible := true, soldAndDeliveredByWarehouse := false, warehouseAlsoBuysAndSellsSuchGoods := true } = false
#guard takesFreeOfReceiptClaim { buyerInOrdinaryCourse := true, goodsFungible := true, soldAndDeliveredByWarehouse := true, warehouseAlsoBuysAndSellsSuchGoods := false } = false
#guard takesFreeOfReceiptClaim { buyerInOrdinaryCourse := true, goodsFungible := true, soldAndDeliveredByWarehouse := true, warehouseAlsoBuysAndSellsSuchGoods := true, receiptNegotiableAndDulyNegotiated := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): all elements met
#guard (takesFreeOfReceiptClaim {buyerInOrdinaryCourse := true, goodsFungible := true, soldAndDeliveredByWarehouse := true, warehouseAlsoBuysAndSellsSuchGoods := true} == true)

-- all met, receipt duly negotiated (P01): even if negotiable and duly negotiated
#guard (takesFreeOfReceiptClaim {buyerInOrdinaryCourse := true, goodsFungible := true, soldAndDeliveredByWarehouse := true, warehouseAlsoBuysAndSellsSuchGoods := true, receiptNegotiableAndDulyNegotiated := true} == true)

-- not buyer in ordinary course (P01): must be buyer in ordinary course
#guard (takesFreeOfReceiptClaim {buyerInOrdinaryCourse := false, goodsFungible := true, soldAndDeliveredByWarehouse := true, warehouseAlsoBuysAndSellsSuchGoods := true} == false)

-- goods not fungible (P01): must be fungible
#guard (takesFreeOfReceiptClaim {buyerInOrdinaryCourse := true, goodsFungible := false, soldAndDeliveredByWarehouse := true, warehouseAlsoBuysAndSellsSuchGoods := true} == false)

-- not sold and delivered by warehouse (P01): must be sold and delivered by warehouse
#guard (takesFreeOfReceiptClaim {buyerInOrdinaryCourse := true, goodsFungible := true, soldAndDeliveredByWarehouse := false, warehouseAlsoBuysAndSellsSuchGoods := true} == false)

-- warehouse not in buying/selling business (P01): warehouse must also deal in such goods
#guard (takesFreeOfReceiptClaim {buyerInOrdinaryCourse := true, goodsFungible := true, soldAndDeliveredByWarehouse := true, warehouseAlsoBuysAndSellsSuchGoods := false} == false)

-- nothing (P01): no element met
#guard (takesFreeOfReceiptClaim {} == false)

-- not fungible, receipt negotiated (P01): must be fungible
#guard (takesFreeOfReceiptClaim {buyerInOrdinaryCourse := true, goodsFungible := false, soldAndDeliveredByWarehouse := true, warehouseAlsoBuysAndSellsSuchGoods := true, receiptNegotiableAndDulyNegotiated := true} == false)

-- not buyer in ordinary course, receipt negotiated (P01): must be buyer in ordinary course
#guard (takesFreeOfReceiptClaim {buyerInOrdinaryCourse := false, goodsFungible := true, soldAndDeliveredByWarehouse := true, warehouseAlsoBuysAndSellsSuchGoods := true, receiptNegotiableAndDulyNegotiated := true} == false)

-- warehouse not dealer, receipt negotiated (P01): warehouse must deal in such goods
#guard (takesFreeOfReceiptClaim {buyerInOrdinaryCourse := true, goodsFungible := true, soldAndDeliveredByWarehouse := true, warehouseAlsoBuysAndSellsSuchGoods := false, receiptNegotiableAndDulyNegotiated := true} == false)

-- only buyer and fungible (P01): warehouse elements missing
#guard (takesFreeOfReceiptClaim {buyerInOrdinaryCourse := true, goodsFungible := true} == false)

-- only warehouse elements (P01): buyer and goods elements missing
#guard (takesFreeOfReceiptClaim {soldAndDeliveredByWarehouse := true, warehouseAlsoBuysAndSellsSuchGoods := true} == false)

end CaliforniaLaw.COM.S7205
