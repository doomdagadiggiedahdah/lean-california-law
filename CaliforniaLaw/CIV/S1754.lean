/-!
# Civil Code § 1754

Status: **passed**

## The law

Stats. 1970, Ch. 1550. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** The provisions of this title shall not apply to any transaction which provides for the construction, sale, or construction and sale of an entire residence or all or part of a structure designed for commercial or industrial occupancy, with or without a parcel of real property or an interest therein, or for the sale of a lot or parcel of real property, including any site preparation incidental to such sale.
-/

/-!
## Choices made where the text is open

- "for the sale of a lot or parcel": I excluded only a plain sale. A construction-and-sale deal whose subject is only a lot or parcel is not excluded under my reading. Is that right?
- "all or part of a structure designed for commercial or industrial occupancy": "all or part" is taken to apply only to the commercial or industrial structure, while a residence must be "entire". The header already has these as separate yes/no facts.
- Header gap: none that I can see, but "this title" is not identified in the section text.
- Construction only (no sale) of a lot or parcel: the lot exclusion speaks of "sale of a lot", so whether construction/site work alone on a lot is excluded is not clear.
- Construction-and-sale transaction whose subject is only a lot or parcel: whether this counts as "the sale of a lot" is not clear.
- Construction or sale of only part of a residence (not an entire residence): field models entire residence only; left out.
-/

/-!
## Points a checker marked as unclear or missing

- Construction of a lot or parcel, or site preparation alone, is not excluded. The code limits the lot/parcel exclusion to a sale, including site preparation incidental to that sale. This follows the text.
- isLotOrParcel combines the lot with 'site preparation incidental to such sale'. Site preparation that is not incidental to a sale cannot be described separately, but in that case the title applies either way.
-/

namespace CaliforniaLaw.CIV.S1754

/-- What the transaction provides for (P01). -/
inductive Dealing where
  /-- Construction only. -/
  | construction
  /-- Sale only. -/
  | sale
  /-- Construction and sale. -/
  | constructionAndSale
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a transaction (CIV 1754, P01). -/
structure Case where
  /-- What the transaction provides for (P01). -/
  dealing : Dealing := Dealing.other
  /-- The subject is an entire residence (with or without land or an interest in land) (P01). -/
  isEntireResidence : Bool := false
  /-- The subject is all or part of a structure designed for commercial or industrial occupancy (with or without land) (P01). -/
  isCommercialOrIndustrialStructure : Bool := false
  /-- The subject is a lot or parcel of real property, including incidental site preparation (P01). -/
  isLotOrParcel : Bool := false
  deriving DecidableEq, Repr

/-- Whether the provisions of this title apply to the transaction (false when the transaction falls in
the exclusion: construction/sale/both of an entire residence or commercial/industrial structure, or sale
of a lot or parcel). Does NOT cover whether other law applies. -/
-- Law: "shall not apply to any transaction which provides for the construction, sale, or construction and sale of an entire residence or all or part of a structure designed for commercial or industrial occupancy, ... or for the sale of a lot or parcel of real property, including any site preparation incidental to such sale."
-- Plainest reading: construction, sale or both applies to the residence/commercial structure; only a plain sale applies to the lot or parcel.
def titleApplies (c : Case) : Bool :=
  let structureDeal :=
    (c.dealing == Dealing.construction || c.dealing == Dealing.sale
      || c.dealing == Dealing.constructionAndSale)
      && (c.isEntireResidence || c.isCommercialOrIndustrialStructure)
  let lotDeal := c.dealing == Dealing.sale && c.isLotOrParcel
  !(structureDeal || lotDeal)

#guard titleApplies {}
#guard !(titleApplies { dealing := Dealing.construction, isEntireResidence := true })
#guard !(titleApplies { dealing := Dealing.sale, isEntireResidence := true })
#guard !(titleApplies { dealing := Dealing.constructionAndSale, isEntireResidence := true })
#guard !(titleApplies { dealing := Dealing.construction, isCommercialOrIndustrialStructure := true })
#guard !(titleApplies { dealing := Dealing.sale, isLotOrParcel := true })
#guard titleApplies { dealing := Dealing.construction, isLotOrParcel := true }
#guard titleApplies { dealing := Dealing.other, isEntireResidence := true }
#guard titleApplies { dealing := Dealing.sale }
#guard titleApplies { dealing := Dealing.other, isLotOrParcel := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing in the exclusion (P01): other dealing, no excluded subject: exclusion does not reach it
#guard (titleApplies {} == true)

-- construction of entire residence (P01): construction of an entire residence is excluded
#guard (titleApplies {dealing := Dealing.construction, isEntireResidence := true} == false)

-- sale of entire residence (P01): sale of an entire residence is excluded
#guard (titleApplies {dealing := Dealing.sale, isEntireResidence := true} == false)

-- construction and sale of entire residence (P01): construction and sale of an entire residence is excluded
#guard (titleApplies {dealing := Dealing.constructionAndSale, isEntireResidence := true} == false)

-- construction of commercial structure (P01): construction of all or part of a commercial/industrial structure is excluded
#guard (titleApplies {dealing := Dealing.construction, isCommercialOrIndustrialStructure := true} == false)

-- sale of commercial structure (P01): sale of commercial/industrial structure is excluded
#guard (titleApplies {dealing := Dealing.sale, isCommercialOrIndustrialStructure := true} == false)

-- construction and sale of commercial structure (P01): construction and sale of commercial/industrial structure is excluded
#guard (titleApplies {dealing := Dealing.constructionAndSale, isCommercialOrIndustrialStructure := true} == false)

-- sale of a lot (P01): sale of a lot or parcel is excluded
#guard (titleApplies {dealing := Dealing.sale, isLotOrParcel := true} == false)

-- other dealing with residence (P01): not construction or sale, so not excluded
#guard (titleApplies {dealing := Dealing.other, isEntireResidence := true} == true)

-- other dealing with commercial structure (P01): not construction or sale, so not excluded
#guard (titleApplies {dealing := Dealing.other, isCommercialOrIndustrialStructure := true} == true)

-- other dealing with lot (P01): only the sale of a lot is excluded
#guard (titleApplies {dealing := Dealing.other, isLotOrParcel := true} == true)

-- construction of non-listed subject (P01): subject is neither entire residence, commercial structure, nor lot
#guard (titleApplies {dealing := Dealing.construction} == true)

-- sale of non-listed subject (P01): subject is not within the exclusion
#guard (titleApplies {dealing := Dealing.sale} == true)

-- construction of residence also on a lot (P01): construction of entire residence is excluded regardless of land
#guard (titleApplies {dealing := Dealing.construction, isEntireResidence := true, isLotOrParcel := true} == false)

end CaliforniaLaw.CIV.S1754
