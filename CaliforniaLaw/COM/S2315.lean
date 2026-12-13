/-!
# Commercial Code § 2315

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** Where the seller at the time of contracting has reason to know any particular purpose for which the goods are required and that the buyer is relying on the seller’s skill or judgment to select or furnish suitable goods, there is unless excluded or modified under the next section an implied warranty that the goods shall be fit for such purpose.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'and that the buyer is relying' is modelled as the seller having reason to know of reliance (not proof of actual reliance). The sentence structure ('has reason to know ... and that the buyer is relying') supports this reading.
- whether an exclusion or modification is valid is decided under Section 2316; here it is a single input Bool.
-/

namespace CaliforniaLaw.COM.S2315

/-- Facts about a sale of goods. -/
structure Case where
  /-- True if, at the time of contracting, the seller had reason to know the particular purpose for which the goods are required (P01). -/
  sellerKnewPurpose : Bool := false
  /-- True if, at the time of contracting, the seller had reason to know the buyer is relying on the seller's skill or judgment to select or furnish suitable goods (P01). -/
  sellerKnewBuyerRelies : Bool := false
  /-- True if the fitness warranty was entirely excluded under the next section (Section 2316). Whether that is valid is decided there; one yes/no field (P01). -/
  warrantyExcluded : Bool := false
  /-- True if the fitness warranty was modified (limited but not excluded) under Section 2316, e.g. limited in duration. Whether that is valid is decided there; one yes/no field (P01). Ignored if `warrantyExcluded` is true. -/
  warrantyModified : Bool := false
  deriving DecidableEq, Repr

/-- Result: whether an implied warranty of fitness for particular purpose arises. -/
inductive Warranty where
  /-- No fitness warranty arises (conditions unmet, or validly excluded). -/
  | none
  /-- The fitness warranty arises unmodified. -/
  | arises
  /-- The fitness warranty arises but in modified form (modified, not excluded). -/
  | arisesAsModified
  deriving DecidableEq, Repr

/-- Whether an implied warranty that the goods are fit for the buyer's particular purpose arises (P01), and whether it is modified.
    Does NOT cover the content of any modification, remedies, damages, or the warranty of merchantability. -/
-- "Where the seller at the time of contracting has reason to know any particular
-- purpose for which the goods are required and that the buyer is relying on the
-- seller's skill or judgment to select or furnish suitable goods, there is unless
-- excluded or modified under the next section an implied warranty that the goods
-- shall be fit for such purpose."
-- Both knowledge conditions are required ("and"). Exclusion beats modification.
def impliedFitnessWarranty (c : Case) : Warranty :=
  if c.sellerKnewPurpose && c.sellerKnewBuyerRelies then
    if c.warrantyExcluded then Warranty.none
    else if c.warrantyModified then Warranty.arisesAsModified
    else Warranty.arises
  else Warranty.none

#guard impliedFitnessWarranty ({ sellerKnewPurpose := true, sellerKnewBuyerRelies := true } : Case) == Warranty.arises
#guard impliedFitnessWarranty ({ sellerKnewPurpose := true } : Case) == Warranty.none
#guard impliedFitnessWarranty ({ sellerKnewBuyerRelies := true } : Case) == Warranty.none
#guard impliedFitnessWarranty ({} : Case) == Warranty.none
#guard impliedFitnessWarranty ({ sellerKnewPurpose := true, sellerKnewBuyerRelies := true, warrantyExcluded := true } : Case) == Warranty.none
#guard impliedFitnessWarranty ({ sellerKnewPurpose := true, sellerKnewBuyerRelies := true, warrantyModified := true } : Case) == Warranty.arisesAsModified
#guard impliedFitnessWarranty ({ sellerKnewPurpose := true, sellerKnewBuyerRelies := true, warrantyExcluded := true, warrantyModified := true } : Case) == Warranty.none
#guard impliedFitnessWarranty ({ warrantyModified := true } : Case) == Warranty.none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- both known, not excluded (P01): both conditions met
#guard (impliedFitnessWarranty {sellerKnewPurpose := true, sellerKnewBuyerRelies := true} == Warranty.arises)

-- only purpose known (P01): reliance also required
#guard (impliedFitnessWarranty {sellerKnewPurpose := true} == Warranty.none)

-- only reliance known (P01): purpose also required
#guard (impliedFitnessWarranty {sellerKnewBuyerRelies := true} == Warranty.none)

-- neither (P01): no conditions
#guard (impliedFitnessWarranty {} == Warranty.none)

-- both known, excluded (P01): unless excluded
#guard (impliedFitnessWarranty {sellerKnewPurpose := true, sellerKnewBuyerRelies := true, warrantyExcluded := true} == Warranty.none)

-- both known, modified (P01): unless modified
#guard (impliedFitnessWarranty {sellerKnewPurpose := true, sellerKnewBuyerRelies := true, warrantyModified := true} == Warranty.arisesAsModified)

-- both known, excluded and modified (P01): exclusion overrides
#guard (impliedFitnessWarranty {sellerKnewPurpose := true, sellerKnewBuyerRelies := true, warrantyExcluded := true, warrantyModified := true} == Warranty.none)

-- only purpose, modified (P01): warranty never arose
#guard (impliedFitnessWarranty {sellerKnewPurpose := true, warrantyModified := true} == Warranty.none)

-- only reliance, modified (P01): warranty never arose
#guard (impliedFitnessWarranty {sellerKnewBuyerRelies := true, warrantyModified := true} == Warranty.none)

-- neither, excluded (P01): nothing to exclude
#guard (impliedFitnessWarranty {warrantyExcluded := true} == Warranty.none)

-- neither, modified (P01): no warranty
#guard (impliedFitnessWarranty {warrantyModified := true} == Warranty.none)

-- only purpose, excluded (P01): no warranty
#guard (impliedFitnessWarranty {sellerKnewPurpose := true, warrantyExcluded := true} == Warranty.none)

end CaliforniaLaw.COM.S2315
