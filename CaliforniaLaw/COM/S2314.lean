/-!
# Commercial Code § 2314

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Unless excluded or modified (Section 2316), a warranty that the goods shall be merchantable is implied in a contract for their sale if the seller is a merchant with respect to goods of that kind.

**P02** Under this section the serving for value of food or drink to be consumed either on the premises or elsewhere is a sale.

**P03** (2) Goods to be merchantable must be at least such as

**P04** (a) Pass without objection in the trade under the contract description; and

**P05** (b) In the case of fungible goods, are of fair average quality within the description; and

**P06** (c) Are fit for the ordinary purposes for which such goods are used; and

**P07** (d) Run, within the variations permitted by the agreement, of even kind, quality and quantity within each unit and among all units involved; and

**P08** (e) Are adequately contained, packaged, and labeled
as the agreement may require; and

**P09** (f) Conform to the promises or affirmations of fact made on the container or label if any.

**P10** (3) Unless excluded or modified (Section 2316) other implied warranties may arise from course of dealing or usage of trade.
-/

/-!
## Choices made where the text is open

- "at least such as" in P03 is read as a minimum list that must all be met; whether other standards could also apply is not decided.
- Whether the (b) fair-average-quality test is skipped for non-fungible goods is read as yes ("In the case of fungible goods").
-/

/-!
## Points a checker marked as unclear or missing

- P03 'at least such as' makes (a)-(f) minimum standards. goodsMerchantable treats them as sufficient, which is fair because there are no facts for any further standard.
- P10 (other implied warranties from course of dealing or usage of trade) is not modelled. The docstring says so openly.
-/

namespace CaliforniaLaw.COM.S2314

/-- Facts about a sale of goods (Commercial Code 2314). -/
structure Case where
  /-- True if there is a contract for sale of the goods, including serving food or drink for value to be consumed on the premises or elsewhere (P01, P02). -/
  isSaleContract : Bool := true
  /-- True if the seller is a merchant with respect to goods of that kind (P01). -/
  sellerIsMerchant : Bool := false
  /-- True if the warranty of merchantability was excluded or modified under Section 2316 (P01). -/
  excludedOrModified : Bool := false
  /-- True if the goods pass without objection in the trade under the contract description (P04). -/
  passesInTrade : Bool := true
  /-- True if the goods are fungible (P05). -/
  goodsFungible : Bool := false
  /-- True if the goods are of fair average quality within the description (P05; matters only if fungible). -/
  fairAverageQuality : Bool := true
  /-- True if the goods are fit for the ordinary purposes for which such goods are used (P06). -/
  fitForOrdinaryPurposes : Bool := true
  /-- True if goods run, within variations the agreement permits, of even kind, quality and quantity within each unit and among all units (P07). -/
  evenKindQualityQuantity : Bool := true
  /-- True if the goods are adequately contained, packaged and labeled as the agreement may require (P08). -/
  adequatelyPackagedLabeled : Bool := true
  /-- True if the goods conform to promises or affirmations of fact on the container or label, if any (P09). True if there are none. -/
  conformsToLabelPromises : Bool := true
  deriving DecidableEq, Repr

/-- Whether a warranty of merchantability is implied in the contract (P01, P02). Does not cover other implied warranties from course of dealing or usage of trade (P10). -/
-- "Unless excluded or modified (Section 2316), a warranty that the goods shall be merchantable is
-- implied in a contract for their sale if the seller is a merchant with respect to goods of that kind."
-- "the serving for value of food or drink to be consumed either on the premises or elsewhere is a sale."
def impliedWarrantyArises (c : Case) : Bool :=
  c.isSaleContract && c.sellerIsMerchant && !c.excludedOrModified

/-- Whether the goods meet all the minimum standards of merchantability in P03-P09. Does not say whether a warranty applies. -/
-- "Goods to be merchantable must be at least such as (a) Pass without objection ...; and
-- (b) In the case of fungible goods, are of fair average quality ...; and (c) Are fit for the ordinary
-- purposes ...; and (d) Run ... of even kind, quality and quantity ...; and (e) Are adequately
-- contained, packaged, and labeled ...; and (f) Conform to the promises or affirmations of fact ..."
-- All items are joined by "and", so all must hold; (b) only bites for fungible goods.
def goodsMerchantable (c : Case) : Bool :=
  c.passesInTrade && (!c.goodsFungible || c.fairAverageQuality) && c.fitForOrdinaryPurposes &&
  c.evenKindQualityQuantity && c.adequatelyPackagedLabeled && c.conformsToLabelPromises

#guard impliedWarrantyArises { sellerIsMerchant := true } == true
#guard impliedWarrantyArises {} == false
#guard impliedWarrantyArises { sellerIsMerchant := true, excludedOrModified := true } == false
#guard impliedWarrantyArises { sellerIsMerchant := true, isSaleContract := false } == false
#guard goodsMerchantable {} == true
#guard goodsMerchantable { passesInTrade := false } == false
#guard goodsMerchantable { goodsFungible := true, fairAverageQuality := false } == false
#guard goodsMerchantable { goodsFungible := false, fairAverageQuality := false } == true
#guard goodsMerchantable { fitForOrdinaryPurposes := false } == false
#guard goodsMerchantable { evenKindQualityQuantity := false } == false
#guard goodsMerchantable { adequatelyPackagedLabeled := false } == false
#guard goodsMerchantable { conformsToLabelPromises := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- non-merchant seller (P01): warranty implied only if seller is a merchant
#guard (impliedWarrantyArises {} == false)

-- merchant seller, sale (P01): merchant seller in contract for sale
#guard (impliedWarrantyArises {sellerIsMerchant := true} == true)

-- merchant, excluded under 2316 (P01): unless excluded or modified
#guard (impliedWarrantyArises {sellerIsMerchant := true, excludedOrModified := true} == false)

-- merchant, no sale contract (P01): implied in a contract for their sale
#guard (impliedWarrantyArises {isSaleContract := false, sellerIsMerchant := true} == false)

-- non-merchant, excluded (P01): no merchant, no warranty
#guard (impliedWarrantyArises {excludedOrModified := true} == false)

-- all standards met (P03-P09): all standards met
#guard (goodsMerchantable {} == true)

-- objection in trade (P04): must pass without objection
#guard (goodsMerchantable {passesInTrade := false} == false)

-- fungible, not fair average (P05): fungible goods must be fair average quality
#guard (goodsMerchantable {goodsFungible := true, fairAverageQuality := false} == false)

-- non-fungible, not fair average (P05): (b) applies only in the case of fungible goods
#guard (goodsMerchantable {goodsFungible := false, fairAverageQuality := false} == true)

-- fungible, fair average (P05): condition met
#guard (goodsMerchantable {goodsFungible := true, fairAverageQuality := true} == true)

-- unfit for ordinary purposes (P06): (c) fails
#guard (goodsMerchantable {fitForOrdinaryPurposes := false} == false)

-- uneven units (P07): (d) fails
#guard (goodsMerchantable {evenKindQualityQuantity := false} == false)

-- inadequately packaged (P08): (e) fails
#guard (goodsMerchantable {adequatelyPackagedLabeled := false} == false)

-- fails label promise (P09): (f) fails
#guard (goodsMerchantable {conformsToLabelPromises := false} == false)

-- merchantability independent of warranty (P03): standards concern the goods only
#guard (goodsMerchantable {sellerIsMerchant := false, excludedOrModified := true} == true)

end CaliforniaLaw.COM.S2314
