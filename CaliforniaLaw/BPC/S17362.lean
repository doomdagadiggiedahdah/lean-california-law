/-!
# Business and Professions Code § 17362

Status: **passed**

## The law

Stats. 1983, Ch. 738, Sec. 2. In force from 1983-11-01.

**P01** A retailer of telephone equipment shall give clear and conspicuous notice, both on the sale premises and in advertising and catalogs for telephone equipment, except point-of-sale advertising, of the person or persons responsible for repair of the equipment.
-/

/-!
## Choices made where the text is open

- "except point-of-sale advertising" could modify only "advertising" or both advertising and catalogs; the header's Place type makes the two the same in effect. I excepted point-of-sale advertising only.
- Whether advertising must be "for telephone equipment" is assumed true by the Place value.
- Whether the "for telephone equipment" qualifier limits advertising as well as catalogs (advertising by the retailer for other goods); the Place type does not separate these, so it is assumed Place.advertising means advertising for telephone equipment.
-/

/-!
## Points a checker marked as unclear or missing

- The model only answers whether notice is required at a place. It cannot judge whether a notice given was clear and conspicuous, or whether it names the right repair person(s).
- Place.catalog is assumed to be a catalog for telephone equipment, and Place.advertising is assumed to be advertising for telephone equipment that is not point-of-sale. Advertising for other goods has no separate value and would have to be encoded as 'other'.
-/

namespace CaliforniaLaw.BPC.S17362

/-- Where the notice would appear (P01). -/
inductive Place where
  /-- The sale premises. -/
  | salePremises
  /-- Advertising other than point-of-sale advertising. -/
  | advertising
  /-- A catalog for telephone equipment. -/
  | catalog
  /-- Point-of-sale advertising. -/
  | pointOfSaleAd
  /-- Anywhere else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a telephone equipment seller (BPC 17362). -/
structure Case where
  /-- The person is a retailer of telephone equipment (P01). -/
  isRetailer : Bool := false
  /-- The place where the question about notice is asked (P01). -/
  place : Place := Place.other
  deriving DecidableEq, Repr

/-- True if the retailer must give clear and conspicuous notice at this place of who is responsible for repair of the equipment (P01). Does NOT cover whether a notice given is clear. -/
-- "A retailer of telephone equipment shall give clear and conspicuous notice, both on the sale
-- premises and in advertising and catalogs for telephone equipment, except point-of-sale
-- advertising, of the person or persons responsible for repair of the equipment."
-- Plainest reading: required on premises, in advertising and in catalogs; point-of-sale
-- advertising is excepted.
def mustGiveRepairNotice (c : Case) : Bool :=
  c.isRetailer &&
    (match c.place with
     | Place.salePremises => true
     | Place.advertising => true
     | Place.catalog => true
     | Place.pointOfSaleAd => false
     | Place.other => false)

#guard mustGiveRepairNotice { isRetailer := true, place := Place.salePremises } == true
#guard mustGiveRepairNotice { isRetailer := true, place := Place.advertising } == true
#guard mustGiveRepairNotice { isRetailer := true, place := Place.catalog } == true
#guard mustGiveRepairNotice { isRetailer := true, place := Place.pointOfSaleAd } == false
#guard mustGiveRepairNotice { isRetailer := true, place := Place.other } == false
#guard mustGiveRepairNotice { isRetailer := false, place := Place.salePremises } == false
#guard mustGiveRepairNotice { isRetailer := false, place := Place.catalog } == false
#guard mustGiveRepairNotice {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- retailer, sale premises (P01): notice required on the sale premises
#guard (mustGiveRepairNotice {isRetailer := true, place := Place.salePremises} == true)

-- retailer, advertising (P01): notice required in advertising
#guard (mustGiveRepairNotice {isRetailer := true, place := Place.advertising} == true)

-- retailer, catalog (P01): notice required in catalogs for telephone equipment
#guard (mustGiveRepairNotice {isRetailer := true, place := Place.catalog} == true)

-- retailer, point-of-sale ad (P01): except point-of-sale advertising
#guard (mustGiveRepairNotice {isRetailer := true, place := Place.pointOfSaleAd} == false)

-- retailer, other place (P01): only premises, advertising and catalogs are named
#guard (mustGiveRepairNotice {isRetailer := true, place := Place.other} == false)

-- retailer, default place (P01): default place is other
#guard (mustGiveRepairNotice {isRetailer := true} == false)

-- non-retailer, sale premises (P01): duty applies only to a retailer of telephone equipment
#guard (mustGiveRepairNotice {isRetailer := false, place := Place.salePremises} == false)

-- non-retailer, advertising (P01): duty applies only to a retailer
#guard (mustGiveRepairNotice {place := Place.advertising} == false)

-- non-retailer, catalog (P01): duty applies only to a retailer
#guard (mustGiveRepairNotice {place := Place.catalog} == false)

-- non-retailer, point-of-sale ad (P01): not a retailer and excepted place
#guard (mustGiveRepairNotice {place := Place.pointOfSaleAd} == false)

-- non-retailer, other (P01): not a retailer, unnamed place
#guard (mustGiveRepairNotice {place := Place.other} == false)

-- all defaults (P01): not a retailer, place other
#guard (mustGiveRepairNotice {} == false)

end CaliforniaLaw.BPC.S17362
