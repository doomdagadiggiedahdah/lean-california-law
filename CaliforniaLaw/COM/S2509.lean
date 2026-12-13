/-!
# Commercial Code § 2509

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 41 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (1) Where the contract requires or authorizes the seller to ship the goods by carrier

**P02** (a) If it does not require him to deliver them at a particular destination, the risk of loss passes to the buyer when the goods are duly delivered to the carrier even though the shipment is under reservation (Section 2505); but

**P03** (b) If it does require him to deliver them at a particular destination and the goods are there duly
tendered while in the possession of the carrier, the risk of loss passes to the buyer when the goods are there duly so tendered as to enable the buyer to take delivery.

**P04** (2) Where the goods are held by a bailee to be delivered without being moved, the risk of loss passes to the buyer

**P05** (a) On his receipt of possession or control of a negotiable document of title covering the goods; or

**P06** (b) On acknowledgment by the bailee of the buyer’s right to possession of the goods; or

**P07** (c) After his receipt of possession or control of a nonnegotiable document of title or other direction to deliver in a record, as provided in subdivision (4)(b) of Section 2503.

**P08** (3) In any case not within subdivision (1) or
(2), the risk of loss passes to the buyer on his receipt of the goods if the seller is a merchant; otherwise the risk passes to the buyer on tender of delivery.

**P09** (4) The provisions of this section are subject to contrary agreement of the parties and to the provisions of this division on sale on approval (Section 2327) and on effect of breach on risk of loss (Section 2510).
-/

/-!
## Choices made where the text is open

- Subdivision (2)(a)-(c) are joined by "or"; I read them as alternatives (any one passes the risk).
- Subdivision (3) applies to any case not in (1) or (2); I treat a carrier shipment where the delivery/tender condition is not yet met as still within (1), so it is notPassed and does not fall to (3).
- If contrary agreement, sale on approval, or the breach rule applies, I return governedElsewhere without checking further; a person must decide whether a partial contrary agreement leaves other parts of this section in force.
- Non-merchant seller where the buyer received the goods but no tender of delivery is recorded: receipt may or may not imply tender.
- Destination not required but goods tendered at destination without a recorded delivery to the carrier: inconsistent facts.
- Destination required and tendered at destination but deliveredToCarrier false: whether "while in the possession of the carrier" presumes delivery to carrier.
-/

/-!
## Points a checker marked as unclear or missing

- P09 makes the section 'subject to' a contrary agreement, Section 2327 and Section 2510. The code returns governedElsewhere instead of computing a result. That is a reasonable way to model 'subject to'.
- P07's timing ('after ... as provided in subdivision (4)(b) of Section 2503') is folded into one fact, buyerHasNonnegotiableDocumentAndTimePassed.
- If both shipByCarrier and heldByBailee are true, the code gives subdivision (1) priority. The section does not address the overlap.
-/

namespace CaliforniaLaw.COM.S2509

/-- Facts about one sale of goods whose risk of loss is in question. -/
structure Case where
  /-- The contract requires or authorizes the seller to ship the goods by carrier (P01). -/
  shipByCarrier : Bool := false
  /-- The contract requires the seller to deliver at a particular destination (P02, P03). -/
  destinationRequired : Bool := false
  /-- The goods were duly delivered to the carrier, even if under reservation (P02). -/
  deliveredToCarrier : Bool := false
  /-- The goods were duly tendered at the destination while in the carrier's possession, so as to enable the buyer to take delivery (P03). -/
  tenderedAtDestination : Bool := false
  /-- The goods are held by a bailee to be delivered without being moved (P04). -/
  heldByBailee : Bool := false
  /-- The buyer received possession or control of a negotiable document of title covering the goods (P05). -/
  buyerHasNegotiableDocument : Bool := false
  /-- The bailee acknowledged the buyer's right to possession of the goods (P06). -/
  baileeAcknowledged : Bool := false
  /-- The buyer received possession or control of a nonnegotiable document of title or other direction to deliver in a record, and the time under Section 2503(4)(b) has passed (P07). -/
  buyerHasNonnegotiableDocumentAndTimePassed : Bool := false
  /-- The seller is a merchant (P08). -/
  sellerIsMerchant : Bool := false
  /-- The buyer received the goods (P08). -/
  buyerReceivedGoods : Bool := false
  /-- The seller tendered delivery (P08). -/
  tenderOfDelivery : Bool := false
  /-- The parties have a contrary agreement about risk of loss (P09). -/
  contraryAgreement : Bool := false
  /-- The sale is on approval, Section 2327 (P09). -/
  saleOnApproval : Bool := false
  /-- Section 2510 (effect of breach on risk of loss) applies (P09). -/
  breachRuleApplies : Bool := false
  deriving DecidableEq, Repr

/-- Result of the risk-of-loss question. -/
inductive RiskResult where
  /-- Risk of loss has passed to the buyer. -/
  | passed
  /-- Risk of loss has not (yet) passed to the buyer under this section. -/
  | notPassed
  /-- Governed by contrary agreement, Section 2327 or Section 2510, not this section (P09). -/
  | governedElsewhere
  deriving DecidableEq, Repr

/-- Helper: turn a Bool into a RiskResult. -/
def toRisk (b : Bool) : RiskResult := if b then RiskResult.passed else RiskResult.notPassed

/-- Whether risk of loss has passed to the buyer under this section (P01-P09). Subdivision (1) applies if shipping by carrier; else (2) if held by bailee; else (3). Does NOT compute the outcome under a contrary agreement, Section 2327 or Section 2510. -/
-- (4) "The provisions of this section are subject to contrary agreement of the parties and to the provisions of this division on sale on approval (Section 2327) and on effect of breach on risk of loss (Section 2510)."
-- (1)(a) "If it does not require him to deliver them at a particular destination, the risk of loss passes to the buyer when the goods are duly delivered to the carrier"
-- (1)(b) "If it does require him to deliver them at a particular destination and the goods are there duly tendered while in the possession of the carrier, the risk of loss passes ... when the goods are there duly so tendered"
-- (2) "(a) On his receipt of possession or control of a negotiable document of title ...; or (b) On acknowledgment by the bailee ...; or (c) After his receipt of ... a nonnegotiable document of title or other direction to deliver"
-- (3) "In any case not within subdivision (1) or (2), the risk of loss passes to the buyer on his receipt of the goods if the seller is a merchant; otherwise the risk passes to the buyer on tender of delivery."
-- Reading: (2)(a)-(c) are alternatives; any one passes the risk.
def riskOfLoss (c : Case) : RiskResult :=
  if c.contraryAgreement || c.saleOnApproval || c.breachRuleApplies then
    RiskResult.governedElsewhere
  else if c.shipByCarrier then
    if c.destinationRequired then toRisk c.tenderedAtDestination
    else toRisk c.deliveredToCarrier
  else if c.heldByBailee then
    toRisk (c.buyerHasNegotiableDocument || c.baileeAcknowledged
            || c.buyerHasNonnegotiableDocumentAndTimePassed)
  else if c.sellerIsMerchant then toRisk c.buyerReceivedGoods
  else toRisk c.tenderOfDelivery

#guard riskOfLoss { shipByCarrier := true, deliveredToCarrier := true } == RiskResult.passed
#guard riskOfLoss { shipByCarrier := true } == RiskResult.notPassed
#guard riskOfLoss { shipByCarrier := true, destinationRequired := true, deliveredToCarrier := true } == RiskResult.notPassed
#guard riskOfLoss { shipByCarrier := true, destinationRequired := true, tenderedAtDestination := true } == RiskResult.passed
#guard riskOfLoss { heldByBailee := true, baileeAcknowledged := true } == RiskResult.passed
#guard riskOfLoss { heldByBailee := true } == RiskResult.notPassed
#guard riskOfLoss { heldByBailee := true, buyerHasNonnegotiableDocumentAndTimePassed := true } == RiskResult.passed
#guard riskOfLoss { sellerIsMerchant := true, buyerReceivedGoods := true } == RiskResult.passed
#guard riskOfLoss { sellerIsMerchant := true, tenderOfDelivery := true } == RiskResult.notPassed
#guard riskOfLoss { tenderOfDelivery := true } == RiskResult.passed
#guard riskOfLoss { contraryAgreement := true, shipByCarrier := true, deliveredToCarrier := true } == RiskResult.governedElsewhere

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- shipment contract, delivered to carrier (P01 P02): no destination required; passes on delivery to carrier
#guard (riskOfLoss {shipByCarrier := true, deliveredToCarrier := true} == RiskResult.passed)

-- shipment contract, not yet delivered to carrier (P01 P02): not yet delivered to carrier
#guard (riskOfLoss {shipByCarrier := true} == RiskResult.notPassed)

-- destination contract, tendered there (P01 P03): duly tendered at destination
#guard (riskOfLoss {shipByCarrier := true, destinationRequired := true, deliveredToCarrier := true, tenderedAtDestination := true} == RiskResult.passed)

-- destination contract, only delivered to carrier (P01 P03): must be tendered at destination
#guard (riskOfLoss {shipByCarrier := true, destinationRequired := true, deliveredToCarrier := true} == RiskResult.notPassed)

-- carrier case ignores buyer receipt by merchant (P01 P02 P08): within (1), so (3) does not apply; not delivered to carrier
#guard (riskOfLoss {shipByCarrier := true, sellerIsMerchant := true, buyerReceivedGoods := true, tenderOfDelivery := true} == RiskResult.notPassed)

-- bailee, negotiable document (P04 P05): receipt of negotiable document
#guard (riskOfLoss {heldByBailee := true, buyerHasNegotiableDocument := true} == RiskResult.passed)

-- bailee, acknowledgment (P04 P06): bailee acknowledged buyer's right
#guard (riskOfLoss {heldByBailee := true, baileeAcknowledged := true} == RiskResult.passed)

-- bailee, nonnegotiable document and time passed (P04 P07): nonnegotiable document per 2503(4)(b)
#guard (riskOfLoss {heldByBailee := true, buyerHasNonnegotiableDocumentAndTimePassed := true} == RiskResult.passed)

-- bailee, nothing yet (P04): none of (a)-(c)
#guard (riskOfLoss {heldByBailee := true} == RiskResult.notPassed)

-- bailee, merchant tender only (P04 P08): within (2), so (3) tender rule does not apply
#guard (riskOfLoss {heldByBailee := true, sellerIsMerchant := false, tenderOfDelivery := true} == RiskResult.notPassed)

-- residual, merchant, buyer received (P08): merchant: on receipt
#guard (riskOfLoss {sellerIsMerchant := true, buyerReceivedGoods := true, tenderOfDelivery := true} == RiskResult.passed)

-- residual, merchant, only tender (P08): merchant seller: needs receipt
#guard (riskOfLoss {sellerIsMerchant := true, tenderOfDelivery := true} == RiskResult.notPassed)

-- residual, non-merchant, tender (P08): non-merchant: on tender
#guard (riskOfLoss {sellerIsMerchant := false, tenderOfDelivery := true} == RiskResult.passed)

-- residual, non-merchant, no tender (P08): no tender
#guard (riskOfLoss {sellerIsMerchant := false} == RiskResult.notPassed)

-- residual, non-merchant, tender and receipt (P08): tender suffices
#guard (riskOfLoss {tenderOfDelivery := true, buyerReceivedGoods := true} == RiskResult.passed)

-- contrary agreement (P09): subject to contrary agreement
#guard (riskOfLoss {shipByCarrier := true, deliveredToCarrier := true, contraryAgreement := true} == RiskResult.governedElsewhere)

-- sale on approval (P09): subject to Section 2327
#guard (riskOfLoss {sellerIsMerchant := true, buyerReceivedGoods := true, saleOnApproval := true} == RiskResult.governedElsewhere)

-- breach rule (P09): subject to Section 2510
#guard (riskOfLoss {heldByBailee := true, baileeAcknowledged := true, breachRuleApplies := true} == RiskResult.governedElsewhere)

-- contrary agreement, nothing else (P09): subject to contrary agreement
#guard (riskOfLoss {contraryAgreement := true} == RiskResult.governedElsewhere)

-- carrier takes priority over bailee (P01 P02 P04): subdivision (1) applies when shipping by carrier
#guard (riskOfLoss {shipByCarrier := true, deliveredToCarrier := true, heldByBailee := true} == RiskResult.passed)

end CaliforniaLaw.COM.S2509
