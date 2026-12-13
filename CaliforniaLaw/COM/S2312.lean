/-!
# Commercial Code § 2312

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Subject to subdivision (2) there is in a contract for sale a warranty by the seller that

**P02** (a) The title conveyed shall be good, and its transfer rightful; and

**P03** (b) The goods shall be delivered free from any security interest or other lien or encumbrance of which the buyer at the time of contracting has no knowledge.

**P04** (2) A warranty under subdivision (1) will be excluded or modified only by specific language or by circumstances which give the buyer reason to know that the person selling does not claim title in himself or that he is purporting to sell only such right or title as he or a third person may have.

**P05** (3) Unless otherwise agreed a seller who is a merchant regularly dealing in goods of the kind warrants that the goods shall be delivered free of the rightful claim of any third person by way of infringement or the like but a buyer who furnishes
specifications to the seller must hold the seller harmless against any such claim which arises out of compliance with the specifications.
-/

/-!
## Choices made where the text is open

- P04: "specific language or circumstances" is read as excluding the whole subdivision (1) warranty (both title and encumbrance parts) when either route is met.
- P05: the buyer's hold-harmless duty could apply only to merchant sellers and only to rightful claims, and "unless otherwise agreed" might reach it; the header's simpler definition is followed.
- Header may lack a fact: whether the encumbrance buyer-knowledge test applies to the title-defect branch; read as applying only to encumbrances.
- Whether the infringement warranty can also be excluded by P04-type language is not stated; only "otherwise agreed" is used.
- Whether the buyer's hold-harmless duty applies when the seller is not a merchant or when the parties "otherwise agreed"; it sits inside the merchant-warranty sentence.
- Whether the infringement warranty applies outside a contract for sale (isContractForSale false).
- A claim flagged as arising from specifications when the buyer did not furnish specifications.
-/

/-!
## Points a checker marked as unclear or missing

- P04 says 'excluded or modified'. The code treats either route as removing the whole title warranty; a modification could cover only part of it.
- buyerMustHoldSellerHarmless does not require a merchant seller or a rightful claim. 'Any such claim' in P05 could be read to require both.
- the scope of 'specific language' is all-or-nothing. A disclaimer that excludes only (a) or only (b) cannot be expressed.
-/

namespace CaliforniaLaw.COM.S2312

/-- One contract for sale and the seller's title and infringement warranties (P01-P05). -/
structure Case where
  /-- The transaction is a contract for sale (P01). -/
  isContractForSale : Bool := true
  /-- The title conveyed is not good, or its transfer is not rightful (P02). -/
  titleDefectiveOrTransferWrongful : Bool := false
  /-- The goods were delivered subject to a security interest, lien or encumbrance (P03). -/
  goodsEncumbered : Bool := false
  /-- The buyer, at the time of contracting, knew of the security interest, lien or encumbrance (P03). -/
  buyerKnewOfEncumbrance : Bool := false
  /-- The title warranty was excluded or modified by specific language (P04). -/
  excludedBySpecificLanguage : Bool := false
  /-- Circumstances give the buyer reason to know the seller does not claim title in himself or purports to sell only such right or title as he or a third person may have (P04). -/
  circumstancesGiveBuyerReasonToKnow : Bool := false
  /-- The seller is a merchant regularly dealing in goods of the kind (P05). -/
  sellerIsMerchantInKind : Bool := false
  /-- The parties otherwise agreed to displace the infringement warranty (P05). -/
  otherwiseAgreedNoInfringementWarranty : Bool := false
  /-- A third person has a rightful claim against the goods by way of infringement or the like (P05). -/
  rightfulThirdPartyInfringementClaim : Bool := false
  /-- The buyer furnished specifications to the seller (P05). -/
  buyerFurnishedSpecifications : Bool := false
  /-- The infringement claim arises out of compliance with the buyer's specifications (P05). -/
  claimArisesFromSpecifications : Bool := false
  deriving DecidableEq, Repr

/-- True if the seller breached the title warranty of subdivision (1): the warranty was not excluded or modified (P04), and either title was defective/transfer wrongful or goods were encumbered and the buyer did not know (P02, P03). Does not cover remedies. -/
-- "(a) The title conveyed shall be good, and its transfer rightful; and (b) The goods shall be
-- delivered free from any security interest or other lien or encumbrance of which the buyer at the
-- time of contracting has no knowledge." "A warranty under subdivision (1) will be excluded or
-- modified only by specific language or by circumstances which give the buyer reason to know ..."
-- Reading: either exclusion route removes the whole warranty.
def titleWarrantyBreached (c : Case) : Bool :=
  c.isContractForSale &&
  !(c.excludedBySpecificLanguage || c.circumstancesGiveBuyerReasonToKnow) &&
  (c.titleDefectiveOrTransferWrongful || (c.goodsEncumbered && !c.buyerKnewOfEncumbrance))

/-- True if the seller breached the infringement warranty of subdivision (3): merchant, not otherwise agreed, rightful third-party claim, and the claim does not arise out of buyer-furnished specifications (P05). -/
-- "Unless otherwise agreed a seller who is a merchant regularly dealing in goods of the kind warrants
-- that the goods shall be delivered free of the rightful claim of any third person by way of
-- infringement or the like but a buyer who furnishes specifications to the seller must hold the
-- seller harmless against any such claim which arises out of compliance with the specifications."
def infringementWarrantyBreached (c : Case) : Bool :=
  c.isContractForSale && c.sellerIsMerchantInKind && !c.otherwiseAgreedNoInfringementWarranty &&
  c.rightfulThirdPartyInfringementClaim &&
  !(c.buyerFurnishedSpecifications && c.claimArisesFromSpecifications)

/-- True if the buyer must hold the seller harmless against the infringement claim: buyer furnished specifications and the claim arises from compliance with them (P05). -/
-- Follows the header: no merchant, agreement or rightful-claim condition is added.
def buyerMustHoldSellerHarmless (c : Case) : Bool :=
  c.isContractForSale && c.buyerFurnishedSpecifications && c.claimArisesFromSpecifications

#guard titleWarrantyBreached { titleDefectiveOrTransferWrongful := true } == true
#guard titleWarrantyBreached {} == false
#guard titleWarrantyBreached { goodsEncumbered := true } == true
#guard titleWarrantyBreached { goodsEncumbered := true, buyerKnewOfEncumbrance := true } == false
#guard titleWarrantyBreached { titleDefectiveOrTransferWrongful := true, excludedBySpecificLanguage := true } == false
#guard titleWarrantyBreached { titleDefectiveOrTransferWrongful := true, circumstancesGiveBuyerReasonToKnow := true } == false
#guard titleWarrantyBreached { titleDefectiveOrTransferWrongful := true, goodsEncumbered := true, buyerKnewOfEncumbrance := true } == true
#guard titleWarrantyBreached { isContractForSale := false, titleDefectiveOrTransferWrongful := true } == false
#guard infringementWarrantyBreached { sellerIsMerchantInKind := true, rightfulThirdPartyInfringementClaim := true } == true
#guard infringementWarrantyBreached { rightfulThirdPartyInfringementClaim := true } == false
#guard infringementWarrantyBreached { sellerIsMerchantInKind := true, rightfulThirdPartyInfringementClaim := true, otherwiseAgreedNoInfringementWarranty := true } == false
#guard infringementWarrantyBreached { sellerIsMerchantInKind := true } == false
#guard infringementWarrantyBreached { sellerIsMerchantInKind := true, rightfulThirdPartyInfringementClaim := true, buyerFurnishedSpecifications := true, claimArisesFromSpecifications := true } == false
#guard infringementWarrantyBreached { sellerIsMerchantInKind := true, rightfulThirdPartyInfringementClaim := true, buyerFurnishedSpecifications := true } == true
#guard buyerMustHoldSellerHarmless { buyerFurnishedSpecifications := true, claimArisesFromSpecifications := true } == true
#guard buyerMustHoldSellerHarmless { buyerFurnishedSpecifications := true } == false
#guard buyerMustHoldSellerHarmless { claimArisesFromSpecifications := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- clean title (P01 P02 P03): no defect
#guard (titleWarrantyBreached {} == false)

-- defective title (P02): title must be good
#guard (titleWarrantyBreached {titleDefectiveOrTransferWrongful := true} == true)

-- defective title, excluded by specific language (P04): excluded
#guard (titleWarrantyBreached {titleDefectiveOrTransferWrongful := true, excludedBySpecificLanguage := true} == false)

-- defective title, circumstances (P04): excluded by circumstances
#guard (titleWarrantyBreached {titleDefectiveOrTransferWrongful := true, circumstancesGiveBuyerReasonToKnow := true} == false)

-- unknown encumbrance (P03): free from encumbrance buyer did not know
#guard (titleWarrantyBreached {goodsEncumbered := true} == true)

-- known encumbrance (P03): buyer knew at contracting
#guard (titleWarrantyBreached {goodsEncumbered := true, buyerKnewOfEncumbrance := true} == false)

-- known encumbrance plus defective title (P02 P03): title warranty still breached
#guard (titleWarrantyBreached {titleDefectiveOrTransferWrongful := true, goodsEncumbered := true, buyerKnewOfEncumbrance := true} == true)

-- not a contract for sale (P01): warranty is in a contract for sale
#guard (titleWarrantyBreached {isContractForSale := false, titleDefectiveOrTransferWrongful := true} == false)

-- unknown encumbrance excluded (P04): excluded
#guard (titleWarrantyBreached {goodsEncumbered := true, excludedBySpecificLanguage := true} == false)

-- merchant, infringement claim (P05): merchant warrants against infringement
#guard (infringementWarrantyBreached {sellerIsMerchantInKind := true, rightfulThirdPartyInfringementClaim := true} == true)

-- non-merchant, infringement claim (P05): only merchants warrant
#guard (infringementWarrantyBreached {rightfulThirdPartyInfringementClaim := true} == false)

-- merchant, otherwise agreed (P05): unless otherwise agreed
#guard (infringementWarrantyBreached {sellerIsMerchantInKind := true, rightfulThirdPartyInfringementClaim := true, otherwiseAgreedNoInfringementWarranty := true} == false)

-- merchant, no claim (P05): no claim
#guard (infringementWarrantyBreached {sellerIsMerchantInKind := true} == false)

-- merchant, claim from buyer specs (P05): buyer must hold seller harmless
#guard (infringementWarrantyBreached {sellerIsMerchantInKind := true, rightfulThirdPartyInfringementClaim := true, buyerFurnishedSpecifications := true, claimArisesFromSpecifications := true} == false)

-- merchant, buyer specs but claim unrelated (P05): claim not from compliance with specs
#guard (infringementWarrantyBreached {sellerIsMerchantInKind := true, rightfulThirdPartyInfringementClaim := true, buyerFurnishedSpecifications := true, claimArisesFromSpecifications := false} == true)

-- hold harmless applies (P05): claim arises from buyer's specs
#guard (buyerMustHoldSellerHarmless {sellerIsMerchantInKind := true, rightfulThirdPartyInfringementClaim := true, buyerFurnishedSpecifications := true, claimArisesFromSpecifications := true} == true)

-- hold harmless, claim unrelated to specs (P05): only claims arising out of compliance
#guard (buyerMustHoldSellerHarmless {sellerIsMerchantInKind := true, rightfulThirdPartyInfringementClaim := true, buyerFurnishedSpecifications := true, claimArisesFromSpecifications := false} == false)

-- hold harmless, no specs (P05): buyer furnished no specs
#guard (buyerMustHoldSellerHarmless {sellerIsMerchantInKind := true, rightfulThirdPartyInfringementClaim := true} == false)

end CaliforniaLaw.COM.S2312
