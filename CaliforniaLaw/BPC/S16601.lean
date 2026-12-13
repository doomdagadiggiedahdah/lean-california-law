/-!
# Business and Professions Code § 16601

Status: **passed**

## The law

Stats. 2006, Ch. 495, Sec. 1 (AB 339, 2005-06 session). In force from 2007-01-01.

**P01** Any person who sells the goodwill of a business, or any owner of a business entity selling or otherwise disposing of all of his or her ownership interest in the business entity, or any owner of a business entity that sells (a) all or substantially all of its operating assets together with the goodwill of the business entity, (b) all or substantially all of the operating assets of a division or a subsidiary of the business entity together with the goodwill of that division or subsidiary, or (c) all of the ownership interest of any subsidiary, may agree with the buyer to refrain from carrying on a similar business within a specified geographic area in which the business so sold, or that of the business entity, division, or subsidiary has been carried on, so long as the buyer, or any person deriving title to the goodwill or ownership interest from the buyer, carries on a like business therein.

**P02** For the purposes of this section, “business entity” means any partnership (including a limited partnership or a limited liability partnership), limited liability company (including a series of a limited liability company formed under the laws of a jurisdiction that recognizes such a series), or corporation.

**P03** For the purposes of this section, “owner of a business entity” means any partner, in the case of a business entity that is a partnership (including a limited partnership or a limited liability partnership), or any member, in the case of a business entity that is a limited liability company (including a series of a limited liability company formed under the laws of a jurisdiction that recognizes such a series), or any owner of capital stock, in the case of a business entity that is a corporation.

**P04** For the purposes of this section, “ownership interest” means a partnership interest, in the case of a business entity that is a partnership (including a limited partnership a limited liability partnership), a membership interest, in the case of a business entity that is a limited liability company (including a series of a limited liability company formed under the laws of a jurisdiction that recognizes such a series), or a capital stockholder, in the case of a business entity that is a corporation.

**P05** For the purposes of this section, “subsidiary” means any business entity over which the selling business entity has voting control or from which the selling business entity has a right to receive a majority share of distributions upon dissolution or other liquidation of the business entity (or has both voting control and a right to receive these distributions.)
-/

/-!
## Choices made where the text is open

- "All or substantially all" of the assets is a judgment (possibly for a court). The Transaction field is taken as given.
- A person who sells goodwill is permitted whether or not they are an entity owner; I did not require an entity.
- For the division asset sale I required only that the selling entity is a partnership, LLC or corporation and the covenantor is an owner. A division need not itself be an entity.
- "Carries on a like business therein" is tested only at the time asked, as the header says.
- "Agreement made with the buyer" is required for every case.
- Whether the section text itself (rather than an earlier version) says anything about agreements made before 2007-01-01; only the in-force date in the header is used.
-/

/-!
## Points a checker marked as unclear or missing

- The code requires an agreement date in 2007 or later, based on the header's in-force date. The section text itself sets no date condition.
- 'all or substantially all' and 'together with the goodwill' are folded into the Transaction enum (with everything else going to 'other'), so a user must classify correctly; no separate fields test them.
-/

namespace CaliforniaLaw.BPC.S16601

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2007
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of business entity (P02). `notAnEntity` covers anything else, such as a trust, sole proprietorship or other form. -/
inductive EntityType where
  | partnership
  | limitedLiabilityCompany
  | corporation
  | notAnEntity
  deriving DecidableEq, Repr

/-- What the covenantor sold or disposed of (P01). -/
inductive Transaction where
  /-- A person sells the goodwill of a business (P01). -/
  | sellGoodwill
  /-- An owner of the business entity sells or disposes of all of their ownership interest in the entity (P01). -/
  | sellAllOwnershipInterest
  /-- The entity sells all or substantially all of its operating assets together with the entity's goodwill; covenantor is an owner of the entity (P01 (a)). -/
  | entitySellsAllAssetsWithGoodwill
  /-- The entity sells all or substantially all operating assets of one of its DIVISIONS together with the division's goodwill (P01 (b)). -/
  | entitySellsDivisionAssets
  /-- The entity sells all or substantially all operating assets of a SUBSIDIARY together with the subsidiary's goodwill (P01 (b), P05). -/
  | entitySellsSubsidiaryAssets
  /-- The entity sells all of the ownership interest of a SUBSIDIARY (P01 (c), P05). -/
  | entitySellsSubsidiaryInterest
  /-- Anything else, for example a partial sale. -/
  | other
  deriving DecidableEq, Repr

/-- One non-compete agreement between a seller and a buyer (P01-P05). -/
structure Case where
  /-- Date the agreement was made. The section is in force only from 2007-01-01 (header). -/
  agreementDate : Date := {}
  /-- Entity type of the business entity whose business, interest or assets are involved (the selling entity, or the entity whose interest is sold) (P02). For a goodwill sale by a person who is not an entity use notAnEntity. -/
  entityType : EntityType := EntityType.notAnEntity
  /-- What was sold (P01). -/
  transaction : Transaction := Transaction.other
  /-- The covenantor is an owner of the entity: a partner, a member, or an owner of capital stock according to the entity type (P03). Not needed for a person selling goodwill. -/
  covenantorIsOwner : Bool := false
  /-- Only for the two subsidiary transactions: the unit sold is itself a partnership, LLC (including a series) or corporation (P02, P05). -/
  subsidiaryIsBusinessEntity : Bool := false
  /-- Only for the two subsidiary transactions: the selling entity has voting control of the subsidiary or a right to a majority share of distributions on dissolution or liquidation, or both (P05). -/
  sellerControlsSubsidiary : Bool := false
  /-- The agreement is made with the buyer (P01). -/
  agreementWithBuyer : Bool := true
  /-- The restriction is limited to a specified geographic area (P01). -/
  geographicAreaSpecified : Bool := false
  /-- The business sold, or that of the entity, division or subsidiary, has been carried on in that area (P01). -/
  businessCarriedOnInArea : Bool := false
  /-- At the time asked, the buyer, or a person deriving title to the goodwill or ownership interest from the buyer, carries on a like business in that area (P01 "so long as"). -/
  buyerCarriesOnLikeBusinessInArea : Bool := false
  deriving DecidableEq, Repr

/-- 1 if, at the time asked, this section permits the agreement to refrain from carrying on a similar business within the specified area (including the "so long as" buyer-continues condition and the in-force date 2007-01-01); else 0. Does NOT cover enforceability on other grounds, or whether the agreement was in fact breached. -/
-- "Any person who sells the goodwill of a business, or any owner of a business entity selling or otherwise
-- disposing of all of his or her ownership interest in the business entity, or any owner of a business
-- entity that sells (a) all or substantially all of its operating assets together with the goodwill of the
-- business entity, (b) all or substantially all of the operating assets of a division or a subsidiary of
-- the business entity together with the goodwill of that division or subsidiary, or (c) all of the
-- ownership interest of any subsidiary, may agree with the buyer to refrain from carrying on a similar
-- business within a specified geographic area in which the business so sold ... has been carried on, so
-- long as the buyer ... carries on a like business therein."
-- "business entity" = partnership, LLC or corporation (P02); owner per P03; "subsidiary" per P05
-- (selling entity has voting control or a majority share of distributions).
-- Any agreement date in 2007 or later is on or after 2007-01-01, so only the year is compared.
def covenantPermitted (c : Case) : Nat :=
  let validEntity := c.entityType != EntityType.notAnEntity
  let subsidiaryOk := c.subsidiaryIsBusinessEntity && c.sellerControlsSubsidiary
  let transactionOk : Bool :=
    match c.transaction with
    | Transaction.sellGoodwill => true
    | Transaction.sellAllOwnershipInterest => validEntity && c.covenantorIsOwner
    | Transaction.entitySellsAllAssetsWithGoodwill => validEntity && c.covenantorIsOwner
    | Transaction.entitySellsDivisionAssets => validEntity && c.covenantorIsOwner
    | Transaction.entitySellsSubsidiaryAssets => validEntity && c.covenantorIsOwner && subsidiaryOk
    | Transaction.entitySellsSubsidiaryInterest => validEntity && c.covenantorIsOwner && subsidiaryOk
    | Transaction.other => false
  if decide (c.agreementDate.year ≥ 2007) && c.agreementWithBuyer && transactionOk &&
      c.geographicAreaSpecified && c.businessCarriedOnInArea && c.buyerCarriesOnLikeBusinessInArea
  then 1 else 0

#guard covenantPermitted { transaction := Transaction.sellGoodwill, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true } = 1
#guard covenantPermitted { transaction := Transaction.sellGoodwill, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true, agreementDate := { year := 2006, month := 12, day := 31 } } = 0
#guard covenantPermitted { transaction := Transaction.sellGoodwill, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true, agreementDate := { year := 2007, month := 1, day := 1 } } = 1
#guard covenantPermitted { transaction := Transaction.sellGoodwill, geographicAreaSpecified := true, businessCarriedOnInArea := true } = 0
#guard covenantPermitted { transaction := Transaction.sellGoodwill, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true } = 0
#guard covenantPermitted { transaction := Transaction.sellGoodwill, geographicAreaSpecified := true, buyerCarriesOnLikeBusinessInArea := true } = 0
#guard covenantPermitted { transaction := Transaction.sellGoodwill, agreementWithBuyer := false, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true } = 0
#guard covenantPermitted { transaction := Transaction.sellAllOwnershipInterest, entityType := EntityType.corporation, covenantorIsOwner := true, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true } = 1
#guard covenantPermitted { transaction := Transaction.sellAllOwnershipInterest, entityType := EntityType.corporation, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true } = 0
#guard covenantPermitted { transaction := Transaction.sellAllOwnershipInterest, entityType := EntityType.notAnEntity, covenantorIsOwner := true, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true } = 0
#guard covenantPermitted { transaction := Transaction.entitySellsDivisionAssets, entityType := EntityType.limitedLiabilityCompany, covenantorIsOwner := true, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true } = 1
#guard covenantPermitted { transaction := Transaction.entitySellsSubsidiaryAssets, entityType := EntityType.partnership, covenantorIsOwner := true, subsidiaryIsBusinessEntity := true, sellerControlsSubsidiary := true, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true } = 1
#guard covenantPermitted { transaction := Transaction.entitySellsSubsidiaryInterest, entityType := EntityType.partnership, covenantorIsOwner := true, subsidiaryIsBusinessEntity := true, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true } = 0
#guard covenantPermitted { transaction := Transaction.other, entityType := EntityType.corporation, covenantorIsOwner := true, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- goodwill sale, all conditions (P01): seller of goodwill may agree with buyer within area
#guard (covenantPermitted {transaction := Transaction.sellGoodwill, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true} == 1)

-- agreement 2006-12-31 (P01): before in-force date per header
#guard (covenantPermitted {agreementDate := {year := 2006, month := 12, day := 31}, transaction := Transaction.sellGoodwill, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true} == 0)

-- agreement 2007-01-01 (P01): on in-force date
#guard (covenantPermitted {agreementDate := {year := 2007, month := 1, day := 1}, transaction := Transaction.sellGoodwill, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true} == 1)

-- buyer no longer carries on like business (P01): only so long as buyer carries on a like business
#guard (covenantPermitted {transaction := Transaction.sellGoodwill, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := false} == 0)

-- agreement not with buyer (P01): may agree with the buyer
#guard (covenantPermitted {transaction := Transaction.sellGoodwill, agreementWithBuyer := false, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true} == 0)

-- no specified area (P01): must be within a specified geographic area
#guard (covenantPermitted {transaction := Transaction.sellGoodwill, geographicAreaSpecified := false, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true} == 0)

-- business not carried on in area (P01): area must be where the business has been carried on
#guard (covenantPermitted {transaction := Transaction.sellGoodwill, geographicAreaSpecified := true, businessCarriedOnInArea := false, buyerCarriesOnLikeBusinessInArea := true} == 0)

-- corporation shareholder sells all interest (P01 P03 P04): owner of business entity disposing of all ownership interest
#guard (covenantPermitted {entityType := EntityType.corporation, transaction := Transaction.sellAllOwnershipInterest, covenantorIsOwner := true, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true} == 1)

-- sale of all interest in a non-entity (P01 P02): business entity means partnership, LLC or corporation only
#guard (covenantPermitted {entityType := EntityType.notAnEntity, transaction := Transaction.sellAllOwnershipInterest, covenantorIsOwner := true, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true} == 0)

-- non-owner sells interest (P01 P03): must be an owner of the business entity
#guard (covenantPermitted {entityType := EntityType.corporation, transaction := Transaction.sellAllOwnershipInterest, covenantorIsOwner := false, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true} == 0)

-- LLC member, entity sells all assets with goodwill (P01 P02 P03): clause (a)
#guard (covenantPermitted {entityType := EntityType.limitedLiabilityCompany, transaction := Transaction.entitySellsAllAssetsWithGoodwill, covenantorIsOwner := true, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true} == 1)

-- partner, partnership sells division assets (P01 P02 P03): clause (b) division
#guard (covenantPermitted {entityType := EntityType.partnership, transaction := Transaction.entitySellsDivisionAssets, covenantorIsOwner := true, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true} == 1)

-- division sale, covenantor not owner (P01 P03): must be an owner of the business entity
#guard (covenantPermitted {entityType := EntityType.partnership, transaction := Transaction.entitySellsDivisionAssets, covenantorIsOwner := false, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true} == 0)

-- subsidiary interest sale, controlled entity subsidiary (P01 P05): clause (c)
#guard (covenantPermitted {entityType := EntityType.corporation, transaction := Transaction.entitySellsSubsidiaryInterest, covenantorIsOwner := true, subsidiaryIsBusinessEntity := true, sellerControlsSubsidiary := true, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true} == 1)

-- subsidiary interest sale, no control (P05): not a subsidiary without voting control or majority distribution right
#guard (covenantPermitted {entityType := EntityType.corporation, transaction := Transaction.entitySellsSubsidiaryInterest, covenantorIsOwner := true, subsidiaryIsBusinessEntity := true, sellerControlsSubsidiary := false, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true} == 0)

-- subsidiary interest sale, unit not a business entity (P02 P05): subsidiary must be a business entity
#guard (covenantPermitted {entityType := EntityType.corporation, transaction := Transaction.entitySellsSubsidiaryInterest, covenantorIsOwner := true, subsidiaryIsBusinessEntity := false, sellerControlsSubsidiary := true, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true} == 0)

-- subsidiary assets sale with goodwill (P01 P05): clause (b) subsidiary
#guard (covenantPermitted {entityType := EntityType.limitedLiabilityCompany, transaction := Transaction.entitySellsSubsidiaryAssets, covenantorIsOwner := true, subsidiaryIsBusinessEntity := true, sellerControlsSubsidiary := true, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true} == 1)

-- other transaction (P01): not a listed sale
#guard (covenantPermitted {entityType := EntityType.corporation, transaction := Transaction.other, covenantorIsOwner := true, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := true} == 0)

-- entity asset sale but buyer stopped (P01): so-long-as condition fails
#guard (covenantPermitted {entityType := EntityType.corporation, transaction := Transaction.entitySellsAllAssetsWithGoodwill, covenantorIsOwner := true, geographicAreaSpecified := true, businessCarriedOnInArea := true, buyerCarriesOnLikeBusinessInArea := false} == 0)

end CaliforniaLaw.BPC.S16601
