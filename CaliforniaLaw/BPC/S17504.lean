/-!
# Business and Professions Code § 17504

Status: **passed**

## The law

Stats. 1987, Ch. 439, Sec. 1. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** (a) Any person, partnership, corporation, firm, joint stock company, association, or organization engaged in business in this state as a retail seller who sells any consumer good or service which is sold only in multiple units and which is advertised by price shall advertise those goods or services at the price of the minimum multiple unit in which they are offered.

**P02** (b) Nothing contained in subdivision (a) shall prohibit a retail seller from advertising any consumer good or service for sale at a single unit price where the goods or services are sold only in multiple units
and not in single units as long as the advertisement also discloses, at least as prominently, the price of the minimum multiple unit in which they are offered.

**P03** (c) For purposes of subdivisions (a) and (b), “consumer good” means any article which is used or bought for use primarily for personal, family, or household purposes, but does not include any food item.

**P04** (d) For the purposes of subdivisions (a) and (b), “consumer service” means any service which is obtained for use primarily for personal, family, or household purposes.

**P05** (e) For purposes of subdivisions (a) and (b), “retail seller” means an individual, firm, partnership, corporation, joint stock company, association, organization, or other legal relationship which engages in the business of selling consumer goods or services to retail buyers.
-/

/-!
## Choices made where the text is open

- Any advertised price other than the minimum multiple unit price is treated as a "single unit price" needing the equally prominent disclosure. A price between the single and minimum-multiple prices, or a per-unit price, is not distinguished.
- The food exclusion applies only to goods (as the text says); services are never excluded as food.
- "Engaged in business in this state" is folded into isRetailSeller as the header says.
- "At least as prominently" is a given fact, not computed.
- A service (isGood false) flagged as a food item: the food exclusion is stated only for consumer goods.
- An advertised price that is neither a single-unit price nor the minimum multiple unit price, with the disclosure: P02 speaks only of single-unit prices.
-/

/-!
## Points a checker marked as unclear or missing

- If the advertised price differs from the minimum-multiple-unit price, the code treats it as a single-unit price, and equality counts as compliance with (a). An advertised price that is neither the single-unit price nor the minimum-multiple price (for example, a larger multiple) is then compliant only if the disclosure flag is set. That is a fair reading.
- 'Engaged in business in this state' is folded into `isRetailSeller`. 'At least as prominently' is a single flag.
-/

namespace CaliforniaLaw.BPC.S17504

/-- Facts about one advertisement by a seller (BPC 17504). -/
structure Case where
  /-- True if the seller is engaged in business in California as a retail seller, i.e. sells consumer goods or services to retail buyers (P01, P05). -/
  isRetailSeller : Bool := false
  /-- True if the item is a good; false if it is a service (P03, P04). -/
  isGood : Bool := true
  /-- True if the good is used or bought, or the service obtained, primarily for personal, family, or household purposes (P03, P04). -/
  primarilyPersonalFamilyHousehold : Bool := false
  /-- True if the good is a food item (excluded from "consumer good") (P03). -/
  isFoodItem : Bool := false
  /-- True if the item is sold only in multiple units and not in single units (P01, P02). -/
  soldOnlyInMultipleUnits : Bool := false
  /-- True if the item is advertised by price (P01). -/
  advertisedByPrice : Bool := false
  /-- Price in cents of the minimum multiple unit in which the item is offered (P01). -/
  minMultipleUnitPriceCents : Nat := 0
  /-- Price in cents stated in the advertisement as the headline price (P01). -/
  advertisedPriceCents : Nat := 0
  /-- True if the advertisement also discloses the price of the minimum multiple unit at least as prominently as any single-unit price (P02). -/
  discloseMinMultiplePriceAsProminently : Bool := false
  deriving DecidableEq, Repr

/- Helper. "'consumer good' means any article which is used or bought for use primarily for personal, family, or household purposes, but does not include any food item." "'consumer service' means any service which is obtained for use primarily for personal, family, or household purposes." "'retail seller' means ... which engages in the business of selling consumer goods or services to retail buyers." -/
def inScope (c : Case) : Bool :=
  c.isRetailSeller && c.primarilyPersonalFamilyHousehold && (!c.isGood || !c.isFoodItem)
    && c.soldOnlyInMultipleUnits && c.advertisedByPrice

/-- True if the advertisement complies with this section: either the item is outside its scope (not a retail seller, not a consumer good/service, or not sold only in multiple units, or not advertised by price), or it advertises the minimum multiple unit price, or a single-unit price is accompanied by an equally prominent disclosure of the minimum multiple unit price (P01-P05). Does not cover penalties. -/
/- "(a) ... shall advertise those goods or services at the price of the minimum multiple unit in which they are offered.
   (b) Nothing contained in subdivision (a) shall prohibit a retail seller from advertising any consumer good or service for sale at a single unit price where the goods or services are sold only in multiple units and not in single units as long as the advertisement also discloses, at least as prominently, the price of the minimum multiple unit in which they are offered."
   An advertised price different from the minimum multiple unit price is treated as a single-unit price. -/
def advertisementCompliant (c : Case) : Bool :=
  !inScope c
    || c.advertisedPriceCents == c.minMultipleUnitPriceCents
    || c.discloseMinMultiplePriceAsProminently

#guard advertisementCompliant {} == true
#guard advertisementCompliant { isRetailSeller := true, primarilyPersonalFamilyHousehold := true, soldOnlyInMultipleUnits := true, advertisedByPrice := true, minMultipleUnitPriceCents := 1000, advertisedPriceCents := 500 } == false
#guard advertisementCompliant { isRetailSeller := true, primarilyPersonalFamilyHousehold := true, soldOnlyInMultipleUnits := true, advertisedByPrice := true, minMultipleUnitPriceCents := 1000, advertisedPriceCents := 1000 } == true
#guard advertisementCompliant { isRetailSeller := true, primarilyPersonalFamilyHousehold := true, soldOnlyInMultipleUnits := true, advertisedByPrice := true, minMultipleUnitPriceCents := 1000, advertisedPriceCents := 500, discloseMinMultiplePriceAsProminently := true } == true
#guard advertisementCompliant { isRetailSeller := true, primarilyPersonalFamilyHousehold := true, soldOnlyInMultipleUnits := true, advertisedByPrice := true, minMultipleUnitPriceCents := 1000, advertisedPriceCents := 1001 } == false
#guard advertisementCompliant { isRetailSeller := true, primarilyPersonalFamilyHousehold := true, isFoodItem := true, soldOnlyInMultipleUnits := true, advertisedByPrice := true, minMultipleUnitPriceCents := 1000, advertisedPriceCents := 500 } == true
#guard advertisementCompliant { isRetailSeller := true, isGood := false, primarilyPersonalFamilyHousehold := true, isFoodItem := true, soldOnlyInMultipleUnits := true, advertisedByPrice := true, minMultipleUnitPriceCents := 1000, advertisedPriceCents := 500 } == false
#guard advertisementCompliant { isRetailSeller := false, primarilyPersonalFamilyHousehold := true, soldOnlyInMultipleUnits := true, advertisedByPrice := true, minMultipleUnitPriceCents := 1000, advertisedPriceCents := 500 } == true
#guard advertisementCompliant { isRetailSeller := true, primarilyPersonalFamilyHousehold := false, soldOnlyInMultipleUnits := true, advertisedByPrice := true, minMultipleUnitPriceCents := 1000, advertisedPriceCents := 500 } == true
#guard advertisementCompliant { isRetailSeller := true, primarilyPersonalFamilyHousehold := true, soldOnlyInMultipleUnits := false, advertisedByPrice := true, minMultipleUnitPriceCents := 1000, advertisedPriceCents := 500 } == true
#guard advertisementCompliant { isRetailSeller := true, primarilyPersonalFamilyHousehold := true, soldOnlyInMultipleUnits := true, advertisedByPrice := false, minMultipleUnitPriceCents := 1000, advertisedPriceCents := 500 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- in scope, advertises min multiple price (P01): advertised at price of minimum multiple unit
#guard (advertisementCompliant {isRetailSeller := true, primarilyPersonalFamilyHousehold := true, soldOnlyInMultipleUnits := true, advertisedByPrice := true, minMultipleUnitPriceCents := 1000, advertisedPriceCents := 1000} == true)

-- in scope, single unit price, no disclosure (P01 P02): must advertise min multiple unit price or disclose it
#guard (advertisementCompliant {isRetailSeller := true, primarilyPersonalFamilyHousehold := true, soldOnlyInMultipleUnits := true, advertisedByPrice := true, minMultipleUnitPriceCents := 1000, advertisedPriceCents := 250} == false)

-- in scope, single unit price with prominent disclosure (P02): single unit price allowed with equally prominent disclosure
#guard (advertisementCompliant {isRetailSeller := true, primarilyPersonalFamilyHousehold := true, soldOnlyInMultipleUnits := true, advertisedByPrice := true, minMultipleUnitPriceCents := 1000, advertisedPriceCents := 250, discloseMinMultiplePriceAsProminently := true} == true)

-- one cent over min multiple price, no disclosure (P01): not the min multiple unit price
#guard (advertisementCompliant {isRetailSeller := true, primarilyPersonalFamilyHousehold := true, soldOnlyInMultipleUnits := true, advertisedByPrice := true, minMultipleUnitPriceCents := 1000, advertisedPriceCents := 1001} == false)

-- one cent under min multiple price, no disclosure (P01): not the min multiple unit price
#guard (advertisementCompliant {isRetailSeller := true, primarilyPersonalFamilyHousehold := true, soldOnlyInMultipleUnits := true, advertisedByPrice := true, minMultipleUnitPriceCents := 1000, advertisedPriceCents := 999} == false)

-- food item excluded (P03): consumer good does not include food item
#guard (advertisementCompliant {isRetailSeller := true, primarilyPersonalFamilyHousehold := true, isFoodItem := true, soldOnlyInMultipleUnits := true, advertisedByPrice := true, minMultipleUnitPriceCents := 1000, advertisedPriceCents := 250} == true)

-- not a retail seller (P01 P05): applies only to retail sellers
#guard (advertisementCompliant {primarilyPersonalFamilyHousehold := true, soldOnlyInMultipleUnits := true, advertisedByPrice := true, minMultipleUnitPriceCents := 1000, advertisedPriceCents := 250} == true)

-- not primarily personal use (P03): not a consumer good
#guard (advertisementCompliant {isRetailSeller := true, soldOnlyInMultipleUnits := true, advertisedByPrice := true, minMultipleUnitPriceCents := 1000, advertisedPriceCents := 250} == true)

-- sold in single units too (P01): applies only to items sold only in multiple units
#guard (advertisementCompliant {isRetailSeller := true, primarilyPersonalFamilyHousehold := true, advertisedByPrice := true, minMultipleUnitPriceCents := 1000, advertisedPriceCents := 250} == true)

-- not advertised by price (P01): applies only to items advertised by price
#guard (advertisementCompliant {isRetailSeller := true, primarilyPersonalFamilyHousehold := true, soldOnlyInMultipleUnits := true, minMultipleUnitPriceCents := 1000, advertisedPriceCents := 250} == true)

-- consumer service, single price no disclosure (P01 P04): consumer services covered too
#guard (advertisementCompliant {isRetailSeller := true, isGood := false, primarilyPersonalFamilyHousehold := true, soldOnlyInMultipleUnits := true, advertisedByPrice := true, minMultipleUnitPriceCents := 5000, advertisedPriceCents := 1000} == false)

-- consumer service, single price with disclosure (P02 P04): disclosure saves it
#guard (advertisementCompliant {isRetailSeller := true, isGood := false, primarilyPersonalFamilyHousehold := true, soldOnlyInMultipleUnits := true, advertisedByPrice := true, minMultipleUnitPriceCents := 5000, advertisedPriceCents := 1000, discloseMinMultiplePriceAsProminently := true} == true)

-- service not primarily personal (P04): not a consumer service
#guard (advertisementCompliant {isRetailSeller := true, isGood := false, soldOnlyInMultipleUnits := true, advertisedByPrice := true, minMultipleUnitPriceCents := 5000, advertisedPriceCents := 1000} == true)

-- min multiple price plus disclosure (P01 P02): complies both ways
#guard (advertisementCompliant {isRetailSeller := true, primarilyPersonalFamilyHousehold := true, soldOnlyInMultipleUnits := true, advertisedByPrice := true, minMultipleUnitPriceCents := 1000, advertisedPriceCents := 1000, discloseMinMultiplePriceAsProminently := true} == true)

end CaliforniaLaw.BPC.S17504
