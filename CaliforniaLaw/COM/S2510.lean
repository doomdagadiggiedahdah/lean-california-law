/-!
# Commercial Code § 2510

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Where a tender or delivery of goods so fails to conform to the contract as to give a right of rejection the risk of their loss remains on the seller until cure or acceptance.

**P02** (2) Where the buyer rightfully revokes acceptance he may to the extent of any deficiency in his effective insurance coverage treat the risk of loss as having rested on the seller from the beginning.

**P03** (3) Where the buyer as to conforming goods already identified to the contract for sale repudiates or is otherwise in breach before risk of their loss has
passed to him, the seller may to the extent of any deficiency in his effective insurance coverage treat the risk of loss as resting on the buyer for a commercially reasonable time.
-/

/-!
## Choices made where the text is open

- P02: "from the beginning" is read as covering the whole loss up to the buyer's insurance deficiency; the text does not say whether the loss must have occurred before revocation.
- P03: "for a commercially reasonable time" is read as a yes/no on whether the loss fell in that time; what is reasonable is for a court.
- P01: "until cure or acceptance" read as ending seller risk once either has occurred.
- Nonconforming tender with no cure/acceptance and also a rightful revocation of acceptance at the same time: whether P01 (whole loss) or P02 (limited to deficiency) governs.
-/

/-!
## Points a checker marked as unclear or missing

- P02 and P03 say a party 'may' treat the risk as shifted. The code returns the maximum amount that may be shifted, which is a fair reading of an optional right.
- P03 says risk rests on the buyer 'for a commercially reasonable time'. The code models this as one Bool saying whether the loss fell within that time. That is a fair reading.
- P01 puts risk on the seller 'until cure or acceptance'. The Case has one Bool, cureOrAcceptanceOccurred, and no time ordering, so it cannot say whether the loss happened before or after the cure or acceptance. The result depends on how the user fills in that field.
-/

namespace CaliforniaLaw.COM.S2510

/-- Facts about a sale of goods and a loss of the goods (P01-P03). Money in cents. -/
structure Case where
  /-- Amount of the loss of the goods, in cents (P01-P03). -/
  lossCents : Nat := 0
  /-- A tender or delivery of goods fails to conform to the contract so as to give a right of rejection (P01). -/
  nonconformingTenderGivingRightOfRejection : Bool := false
  /-- The seller has cured the nonconformity or the buyer has accepted the goods (P01). -/
  cureOrAcceptanceOccurred : Bool := false
  /-- The buyer rightfully revoked acceptance (P02). -/
  buyerRightfullyRevokedAcceptance : Bool := false
  /-- Deficiency in the buyer's effective insurance coverage of the loss, in cents (P02). -/
  buyerInsuranceDeficiencyCents : Nat := 0
  /-- The goods are conforming and already identified to the contract for sale (P03). -/
  goodsConformingAndIdentified : Bool := false
  /-- The buyer repudiated or is otherwise in breach (P03). -/
  buyerRepudiatedOrInBreach : Bool := false
  /-- Risk of loss had not yet passed to the buyer when the buyer repudiated or breached (P03). -/
  riskNotYetPassedToBuyer : Bool := false
  /-- Deficiency in the seller's effective insurance coverage of the loss, in cents (P03). -/
  sellerInsuranceDeficiencyCents : Nat := 0
  /-- The loss occurred within a commercially reasonable time after the breach (one yes/no) (P03). -/
  lossWithinCommerciallyReasonableTime : Bool := false
  deriving DecidableEq, Repr

/-- Cents of the loss that the seller bears under this section: all of it under P01 (nonconforming tender, no cure or acceptance yet); under P02 up to the buyer's insurance deficiency, not above the loss. 0 otherwise. Does not cover who bears risk under other sections. -/
/- "(1) Where a tender or delivery of goods so fails to conform to the contract as to give a right
   of rejection the risk of their loss remains on the seller until cure or acceptance.
   (2) Where the buyer rightfully revokes acceptance he may to the extent of any deficiency in his
   effective insurance coverage treat the risk of loss as having rested on the seller from the
   beginning." -/
def lossOnSellerCents (c : Case) : Nat :=
  if c.nonconformingTenderGivingRightOfRejection && !c.cureOrAcceptanceOccurred then
    c.lossCents
  else if c.buyerRightfullyRevokedAcceptance then
    Nat.min c.lossCents c.buyerInsuranceDeficiencyCents
  else 0

/-- Cents of the loss that the seller may treat as resting on the buyer under P03: up to the seller's insurance deficiency, not above the loss, only if the goods are conforming and identified, the buyer is in breach, risk had not passed, and the loss was within a commercially reasonable time. 0 otherwise. -/
/- "(3) Where the buyer as to conforming goods already identified to the contract for sale
   repudiates or is otherwise in breach before risk of their loss has passed to him, the seller may
   to the extent of any deficiency in his effective insurance coverage treat the risk of loss as
   resting on the buyer for a commercially reasonable time." -/
def lossSellerMayShiftToBuyerCents (c : Case) : Nat :=
  if c.goodsConformingAndIdentified && c.buyerRepudiatedOrInBreach
      && c.riskNotYetPassedToBuyer && c.lossWithinCommerciallyReasonableTime then
    Nat.min c.lossCents c.sellerInsuranceDeficiencyCents
  else 0

#guard lossOnSellerCents { lossCents := 1000, nonconformingTenderGivingRightOfRejection := true } = 1000
#guard lossOnSellerCents { lossCents := 1000, nonconformingTenderGivingRightOfRejection := true, cureOrAcceptanceOccurred := true } = 0
#guard lossOnSellerCents { lossCents := 1000 } = 0
#guard lossOnSellerCents { lossCents := 1000, buyerRightfullyRevokedAcceptance := true, buyerInsuranceDeficiencyCents := 400 } = 400
#guard lossOnSellerCents { lossCents := 1000, buyerRightfullyRevokedAcceptance := true, buyerInsuranceDeficiencyCents := 1000 } = 1000
#guard lossOnSellerCents { lossCents := 1000, buyerRightfullyRevokedAcceptance := true, buyerInsuranceDeficiencyCents := 1500 } = 1000
#guard lossOnSellerCents { lossCents := 1000, buyerInsuranceDeficiencyCents := 400 } = 0
#guard lossSellerMayShiftToBuyerCents { lossCents := 1000, goodsConformingAndIdentified := true, buyerRepudiatedOrInBreach := true, riskNotYetPassedToBuyer := true, lossWithinCommerciallyReasonableTime := true, sellerInsuranceDeficiencyCents := 300 } = 300
#guard lossSellerMayShiftToBuyerCents { lossCents := 1000, goodsConformingAndIdentified := true, buyerRepudiatedOrInBreach := true, riskNotYetPassedToBuyer := true, lossWithinCommerciallyReasonableTime := true, sellerInsuranceDeficiencyCents := 2000 } = 1000
#guard lossSellerMayShiftToBuyerCents { lossCents := 1000, goodsConformingAndIdentified := true, buyerRepudiatedOrInBreach := true, riskNotYetPassedToBuyer := false, lossWithinCommerciallyReasonableTime := true, sellerInsuranceDeficiencyCents := 300 } = 0
#guard lossSellerMayShiftToBuyerCents { lossCents := 1000, goodsConformingAndIdentified := true, buyerRepudiatedOrInBreach := true, riskNotYetPassedToBuyer := true, lossWithinCommerciallyReasonableTime := false, sellerInsuranceDeficiencyCents := 300 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Nonconforming tender, no cure or acceptance (P01): risk remains on seller until cure or acceptance
#guard (lossOnSellerCents { lossCents := 1000, nonconformingTenderGivingRightOfRejection := true } == 1000)

-- Nonconforming tender, cured (P01): after cure or acceptance P01 no longer applies
#guard (lossOnSellerCents { lossCents := 1000, nonconformingTenderGivingRightOfRejection := true, cureOrAcceptanceOccurred := true } == 0)

-- Revocation, deficiency below loss (P02): only to the extent of the deficiency
#guard (lossOnSellerCents { lossCents := 1000, cureOrAcceptanceOccurred := true, buyerRightfullyRevokedAcceptance := true, buyerInsuranceDeficiencyCents := 300 } == 300)

-- Revocation, deficiency equals loss (P02): deficiency covers the whole loss
#guard (lossOnSellerCents { lossCents := 1000, cureOrAcceptanceOccurred := true, buyerRightfullyRevokedAcceptance := true, buyerInsuranceDeficiencyCents := 1000 } == 1000)

-- Revocation, deficiency above loss (P02): cannot exceed the loss
#guard (lossOnSellerCents { lossCents := 1000, cureOrAcceptanceOccurred := true, buyerRightfullyRevokedAcceptance := true, buyerInsuranceDeficiencyCents := 1500 } == 1000)

-- Revocation, fully insured (P02): no deficiency, nothing shifted
#guard (lossOnSellerCents { lossCents := 1000, cureOrAcceptanceOccurred := true, buyerRightfullyRevokedAcceptance := true } == 0)

-- No triggering facts (P01 P02): neither P01 nor P02 applies
#guard (lossOnSellerCents { lossCents := 1000, buyerInsuranceDeficiencyCents := 1000 } == 0)

-- Buyer breach, seller deficiency below loss (P03): to the extent of seller's deficiency
#guard (lossSellerMayShiftToBuyerCents { lossCents := 1000, goodsConformingAndIdentified := true, buyerRepudiatedOrInBreach := true, riskNotYetPassedToBuyer := true, sellerInsuranceDeficiencyCents := 400, lossWithinCommerciallyReasonableTime := true } == 400)

-- Buyer breach, deficiency one under loss (P03): limited by deficiency
#guard (lossSellerMayShiftToBuyerCents { lossCents := 1000, goodsConformingAndIdentified := true, buyerRepudiatedOrInBreach := true, riskNotYetPassedToBuyer := true, sellerInsuranceDeficiencyCents := 999, lossWithinCommerciallyReasonableTime := true } == 999)

-- Buyer breach, deficiency above loss (P03): cannot exceed the loss
#guard (lossSellerMayShiftToBuyerCents { lossCents := 1000, goodsConformingAndIdentified := true, buyerRepudiatedOrInBreach := true, riskNotYetPassedToBuyer := true, sellerInsuranceDeficiencyCents := 2000, lossWithinCommerciallyReasonableTime := true } == 1000)

-- Loss after commercially reasonable time (P03): only for a commercially reasonable time
#guard (lossSellerMayShiftToBuyerCents { lossCents := 1000, goodsConformingAndIdentified := true, buyerRepudiatedOrInBreach := true, riskNotYetPassedToBuyer := true, sellerInsuranceDeficiencyCents := 400 } == 0)

-- Risk already passed to buyer (P03): P03 applies only before risk passed
#guard (lossSellerMayShiftToBuyerCents { lossCents := 1000, goodsConformingAndIdentified := true, buyerRepudiatedOrInBreach := true, sellerInsuranceDeficiencyCents := 400, lossWithinCommerciallyReasonableTime := true } == 0)

-- Goods not conforming/identified (P03): requires conforming identified goods
#guard (lossSellerMayShiftToBuyerCents { lossCents := 1000, buyerRepudiatedOrInBreach := true, riskNotYetPassedToBuyer := true, sellerInsuranceDeficiencyCents := 400, lossWithinCommerciallyReasonableTime := true } == 0)

-- No buyer breach (P03): requires repudiation or breach
#guard (lossSellerMayShiftToBuyerCents { lossCents := 1000, goodsConformingAndIdentified := true, riskNotYetPassedToBuyer := true, sellerInsuranceDeficiencyCents := 400, lossWithinCommerciallyReasonableTime := true } == 0)

end CaliforniaLaw.COM.S2510
