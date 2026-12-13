/-!
# Commercial Code § 2716

Status: **passed**

## The law

Stats. 1999, Ch. 991, Sec. 28.4 (SB 45, 1999-00 session). In force from 2001-07-01.

**P01** (1) Specific performance may be decreed where the goods are unique or in other proper circumstances.

**P02** (2) The decree for specific performance may include such terms and conditions as to payment of the price, damages, or other relief as the court may deem just.

**P03** (3) The buyer has a right of replevin for goods identified to the contract if after reasonable effort he or she is unable to effect cover for such goods or the circumstances reasonably indicate that such effort will be unavailing or if the goods have been shipped under reservation and satisfaction of the security interest in them has been made or tendered.

**P04** In the case of goods bought for personal, family, or household purposes, the buyer’s right of replevin vests upon acquisition of a special property, even if the seller had not then repudiated or failed to deliver.
-/

/-!
## Choices made where the text is open

- P04: for consumer goods, is the right of replevin a separate route (special property alone is enough), or must a P03 condition (cover unavailable, or shipped under reservation and security satisfied) also be met? I took the separate route.
- P04: must the goods also be identified to the contract for the consumer route? I did not require it, as special property normally arises on identification.
- The list of facts: the field `sellerRepudiatedOrFailed` is not used by any rule, as P04 says it does not matter.
- Consumer goods (P04) with special property acquired but no cover failure and no shipment under reservation: unclear whether P04 alone gives the right or only removes a repudiation requirement.
- Whether P03 requires the seller to have repudiated or failed to deliver outside consumer goods (P04's "even if" implies it may, but P03 does not say so).
- Goods shipped under reservation with security satisfied but not identified to the contract: unclear whether "identified" governs the second branch.
-/

/-!
## Points a checker marked as unclear or missing

- P04 is modeled as an independent route (consumer goods AND special property acquired), without also requiring identification or any P03 condition, and ignoring seller repudiation. That fits 'vests upon acquisition of a special property, even if the seller had not then repudiated'.
- the section does not say when a special property arises; the code treats it as an input fact.
-/

namespace CaliforniaLaw.COM.S2716

/-- Facts about one buyer's claim to goods (COM 2716). -/
structure Case where
  /-- The goods are unique (P01). -/
  goodsUnique : Bool := false
  /-- Other proper circumstances exist for specific performance; left to the court (P01). -/
  otherProperCircumstances : Bool := false
  /-- The goods are identified to the contract (P03). -/
  goodsIdentified : Bool := false
  /-- The buyer made reasonable effort to cover but was unable to (P03). -/
  unableToCoverAfterEffort : Bool := false
  /-- Circumstances reasonably indicate that effort to cover would be unavailing (P03). -/
  coverEffortUnavailing : Bool := false
  /-- The goods have been shipped under reservation (P03). -/
  shippedUnderReservation : Bool := false
  /-- Satisfaction of the security interest in the goods has been made or tendered (P03). -/
  securityInterestSatisfiedOrTendered : Bool := false
  /-- The goods were bought for personal, family or household purposes (P04). -/
  consumerGoods : Bool := false
  /-- The buyer has acquired a special property in the goods (P04). -/
  specialPropertyAcquired : Bool := false
  /-- The seller has repudiated or failed to deliver (P04). -/
  sellerRepudiatedOrFailed : Bool := false
  deriving DecidableEq, Repr

/-- 1 if a court may decree specific performance (P01), else 0. Does NOT cover the terms of the decree
(P02) or whether the court will in fact do so. -/
-- "Specific performance may be decreed where the goods are unique or in other proper circumstances."
def specificPerformanceAvailable (c : Case) : Nat :=
  if c.goodsUnique || c.otherProperCircumstances then 1 else 0

/-- 1 if the buyer has a right of replevin for the goods now (P03, P04), else 0. Does NOT cover
procedure or other remedies. -/
-- "The buyer has a right of replevin for goods identified to the contract if after reasonable effort
-- he or she is unable to effect cover ... or the circumstances reasonably indicate that such effort
-- will be unavailing or if the goods have been shipped under reservation and satisfaction of the
-- security interest in them has been made or tendered."
-- Reading: identified AND ((unable OR unavailing) OR (shipped AND satisfied)).
-- "In the case of goods bought for personal, family, or household purposes, the buyer's right of
-- replevin vests upon acquisition of a special property, even if the seller had not then repudiated
-- or failed to deliver."
-- Plainest reading (see the open points above): consumer goods + special property is a separate route;
-- seller repudiation is irrelevant.
def replevinRightExists (c : Case) : Nat :=
  if (c.consumerGoods && c.specialPropertyAcquired) ||
     (c.goodsIdentified &&
       (c.unableToCoverAfterEffort || c.coverEffortUnavailing ||
         (c.shippedUnderReservation && c.securityInterestSatisfiedOrTendered))) then 1 else 0

#guard specificPerformanceAvailable {} == 0
#guard specificPerformanceAvailable { goodsUnique := true } == 1
#guard specificPerformanceAvailable { otherProperCircumstances := true } == 1
#guard replevinRightExists {} == 0
#guard replevinRightExists { goodsIdentified := true } == 0
#guard replevinRightExists { goodsIdentified := true, unableToCoverAfterEffort := true } == 1
#guard replevinRightExists { goodsIdentified := true, coverEffortUnavailing := true } == 1
#guard replevinRightExists { unableToCoverAfterEffort := true } == 0
#guard replevinRightExists { goodsIdentified := true, shippedUnderReservation := true } == 0
#guard replevinRightExists { goodsIdentified := true, securityInterestSatisfiedOrTendered := true } == 0
#guard replevinRightExists { goodsIdentified := true, shippedUnderReservation := true, securityInterestSatisfiedOrTendered := true } == 1
#guard replevinRightExists { consumerGoods := true, specialPropertyAcquired := true } == 1
#guard replevinRightExists { consumerGoods := true } == 0
#guard replevinRightExists { specialPropertyAcquired := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no facts, no specific performance (P01): neither unique goods nor other proper circumstances
#guard (specificPerformanceAvailable {} == 0)

-- unique goods (P01): may be decreed where goods are unique
#guard (specificPerformanceAvailable {goodsUnique := true} == 1)

-- other proper circumstances (P01): or in other proper circumstances
#guard (specificPerformanceAvailable {otherProperCircumstances := true} == 1)

-- unique and other circumstances (P01): either suffices
#guard (specificPerformanceAvailable {goodsUnique := true, otherProperCircumstances := true} == 1)

-- replevin facts alone do not give specific performance (P01 P03): P01 needs unique goods or other proper circumstances
#guard (specificPerformanceAvailable {goodsIdentified := true, unableToCoverAfterEffort := true, sellerRepudiatedOrFailed := true} == 0)

-- no facts, no replevin (P03): no condition of P03 met
#guard (replevinRightExists {} == 0)

-- identified, unable to cover (P03): after reasonable effort unable to effect cover
#guard (replevinRightExists {goodsIdentified := true, unableToCoverAfterEffort := true, sellerRepudiatedOrFailed := true} == 1)

-- identified, cover effort would be unavailing (P03): circumstances reasonably indicate effort will be unavailing
#guard (replevinRightExists {goodsIdentified := true, coverEffortUnavailing := true, sellerRepudiatedOrFailed := true} == 1)

-- identified, no cover problem (P03): no cover failure and no shipment under reservation
#guard (replevinRightExists {goodsIdentified := true, sellerRepudiatedOrFailed := true} == 0)

-- not identified, unable to cover (P03): right is for goods identified to the contract
#guard (replevinRightExists {unableToCoverAfterEffort := true, sellerRepudiatedOrFailed := true} == 0)

-- identified, shipped under reservation, security satisfied (P03): shipped under reservation and satisfaction made or tendered
#guard (replevinRightExists {goodsIdentified := true, shippedUnderReservation := true, securityInterestSatisfiedOrTendered := true, sellerRepudiatedOrFailed := true} == 1)

-- shipped under reservation, security not satisfied (P03): satisfaction of security interest needed
#guard (replevinRightExists {goodsIdentified := true, shippedUnderReservation := true, sellerRepudiatedOrFailed := true} == 0)

-- security satisfied but not shipped under reservation (P03): both shipment under reservation and satisfaction needed
#guard (replevinRightExists {goodsIdentified := true, securityInterestSatisfiedOrTendered := true, sellerRepudiatedOrFailed := true} == 0)

-- unique goods alone do not give replevin (P01 P03): P03 conditions not met
#guard (replevinRightExists {goodsIdentified := true, goodsUnique := true, sellerRepudiatedOrFailed := true} == 0)

-- consumer goods, special property, no repudiation, cannot cover (P03 P04): P03 met and P04 vests right even without repudiation
#guard (replevinRightExists {goodsIdentified := true, unableToCoverAfterEffort := true, consumerGoods := true, specialPropertyAcquired := true} == 1)

end CaliforniaLaw.COM.S2716
