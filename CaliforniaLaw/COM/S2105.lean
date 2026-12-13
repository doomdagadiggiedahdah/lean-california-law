/-!
# Commercial Code § 2105

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) “Goods” means all things (including specially manufactured goods) which are movable at the time of identification to the contract for sale other than the money in which the price is to be paid, investment securities (Division 8) and things in action. “Goods” also includes the unborn young of animals and growing crops and other identified things attached to realty as described in the section on goods to be severed from realty (Section 2107).

**P02** (2) Goods must be both existing and identified before any interest in them can pass.

**P03** Goods which are not both existing and identified are “future” goods.

**P04** A purported present sale of future goods or of any interest therein operates as a contract to sell.

**P05** (3) There may be a sale of a part interest in existing identified goods.

**P06** (4) An undivided share in an identified bulk of fungible goods is sufficiently identified to be sold although the
quantity of the bulk is not determined.

**P07** Any agreed proportion of such a bulk or any quantity thereof agreed upon by number, weight or other measure may to the extent of the seller’s interest in the bulk be sold to the buyer who then becomes an owner in common.

**P08** (5) “Lot” means a parcel or a single article which is the subject matter of a separate sale or delivery, whether or not it is sufficient to perform the contract.

**P09** (6) “Commercial unit” means such a unit of goods as by commercial usage is a single whole for purposes of sale and division of which materially impairs its character or value on the market or in use.

**P10** A commercial unit may be a single article (as a machine) or a set of articles (as a suite of furniture or an assortment of sizes) or a quantity (as a bale, gross, or carload) or any other unit treated in use or in the relevant market as a single whole.
-/

/-!
## Choices made where the text is open

- P01 "other than the money ... investment securities and things in action": read as limiting only the "movable things" limb, not the "also includes" limb (unborn young, growing crops, attached things).
- If a purported present sale concerns something that is not goods at all, the section does not say what happens; saleEffect returns contractToSell for it because it cannot pass. A person should check this.
- A share of an identified fungible bulk is treated as identified, but it must still exist (the header does not give a separate "bulk exists" fact).
- The header has no fact for whether the thing is "fungible" or for the seller's interest in the bulk (P07 "to the extent of the seller's interest"); isShareOfIdentifiedFungibleBulk is taken as covering that.
- The "specially manufactured goods" wording in P01 is read as adding nothing beyond the movability test.
- P08-P10 (lot, commercial unit) are not modelled, as the header says.
- Whether a share of an identified fungible bulk counts as "existing" when exists_ is false (the bulk is identified, but existence of the share is not addressed).
- What saleEffect should be for a purported present sale of something that is not goods.
-/

/-!
## Points a checker marked as unclear or missing

- saleEffect returns noPresentSale for a purported present sale of something that is not goods. The section is silent on non-goods, so this is a fair choice, but the label suggests no sale was purported.
- an identified share of a fungible bulk is treated as 'identified' for P03/P04 (future goods). This is consistent with P06's 'sufficiently identified to be sold'.
- P07 lets an agreed proportion or quantity of a fungible bulk be sold only to the extent of the seller's interest in the bulk. The facts have no field for the seller's interest, so interestCanPass returns true for the whole share even when the seller owns less of the bulk.
- P05 (part interests), P08 (lot) and P09-P10 (commercial unit) are not modeled.
-/

namespace CaliforniaLaw.COM.S2105

/-- What a purported sale of a thing is, per P04 (P04). -/
inductive SaleEffect where
  /-- It operates as a present sale (interest can pass). -/
  | presentSale
  /-- It operates only as a contract to sell. -/
  | contractToSell
  /-- No purported present sale was made. -/
  | noPresentSale
  deriving DecidableEq, Repr

/-- Facts about one thing in a sale contract (COM 2105). -/
structure Case where
  /-- The thing is movable at the time of identification to the contract for sale (P01). -/
  movableAtIdentification : Bool := false
  /-- The thing is the money in which the price is to be paid (P01). -/
  isPriceMoney : Bool := false
  /-- The thing is an investment security (Division 8) (P01). -/
  isInvestmentSecurity : Bool := false
  /-- The thing is a thing in action (P01). -/
  isThingInAction : Bool := false
  /-- The thing is the unborn young of animals (P01). -/
  isUnbornAnimalYoung : Bool := false
  /-- The thing is growing crops (P01). -/
  isGrowingCrop : Bool := false
  /-- The thing is another identified thing attached to realty as described in Section 2107 (goods to be severed) (P01). -/
  isAttachedIdentifiedThing2107 : Bool := false
  /-- The thing exists (P02). -/
  exists_ : Bool := false
  /-- The thing is identified directly to the contract (P02). -/
  identifiedDirectly : Bool := false
  /-- The thing is an undivided share, or an agreed proportion or quantity, of an identified bulk of fungible goods, even if the bulk's quantity is not determined (P06, P07). -/
  isShareOfIdentifiedFungibleBulk : Bool := false
  /-- The parties made a purported present sale of it or of an interest in it (P04). -/
  purportedPresentSale : Bool := false
  deriving DecidableEq, Repr

/-- Whether the thing is "goods" (P01): movable at identification and not price money, investment securities or things in action; or unborn young of animals, growing crops, or other identified things attached to realty under Section 2107. Does NOT cover whether it exists or is identified. -/
-- "'Goods' means all things (including specially manufactured goods) which are movable at the time of
-- identification to the contract for sale other than the money in which the price is to be paid, investment
-- securities (Division 8) and things in action. 'Goods' also includes the unborn young of animals and
-- growing crops and other identified things attached to realty ..."
def isGoods (c : Case) : Bool :=
  (c.movableAtIdentification && !c.isPriceMoney && !c.isInvestmentSecurity && !c.isThingInAction) ||
  c.isUnbornAnimalYoung || c.isGrowingCrop || c.isAttachedIdentifiedThing2107

/-- Whether an interest in the goods can pass (P02, P06): true only if it is goods that exist and are identified (directly or as a share of an identified fungible bulk). Does NOT cover "lot" or "commercial unit" definitions (P08-P10), which are not modeled. -/
-- "Goods must be both existing and identified before any interest in them can pass."
-- "An undivided share in an identified bulk of fungible goods is sufficiently identified to be sold
-- although the quantity of the bulk is not determined."
def interestCanPass (c : Case) : Bool :=
  isGoods c && c.exists_ && (c.identifiedDirectly || c.isShareOfIdentifiedFungibleBulk)

/-- The effect of a purported present sale (P03, P04): presentSale if the goods exist and are identified; contractToSell if they are future goods (not both existing and identified); noPresentSale if no purported present sale was made. -/
-- "Goods which are not both existing and identified are 'future' goods. A purported present sale of future
-- goods or of any interest therein operates as a contract to sell."
-- A thing that is not goods at all is outside the section; I return noPresentSale for it (see questions).
def saleEffect (c : Case) : SaleEffect :=
  if !c.purportedPresentSale || !isGoods c then SaleEffect.noPresentSale
  else if interestCanPass c then SaleEffect.presentSale
  else SaleEffect.contractToSell

#guard isGoods { movableAtIdentification := true } = true
#guard isGoods { movableAtIdentification := true, isPriceMoney := true } = false
#guard isGoods { movableAtIdentification := true, isInvestmentSecurity := true } = false
#guard isGoods { movableAtIdentification := true, isThingInAction := true } = false
#guard isGoods { isGrowingCrop := true } = true
#guard isGoods { isUnbornAnimalYoung := true } = true
#guard isGoods { isAttachedIdentifiedThing2107 := true } = true
#guard isGoods {} = false
#guard interestCanPass { movableAtIdentification := true, exists_ := true, identifiedDirectly := true } = true
#guard interestCanPass { movableAtIdentification := true, exists_ := true } = false
#guard interestCanPass { movableAtIdentification := true, identifiedDirectly := true } = false
#guard interestCanPass { movableAtIdentification := true, exists_ := true, isShareOfIdentifiedFungibleBulk := true } = true
#guard saleEffect { movableAtIdentification := true, exists_ := true, identifiedDirectly := true, purportedPresentSale := true } = SaleEffect.presentSale
#guard saleEffect { movableAtIdentification := true, exists_ := true, purportedPresentSale := true } = SaleEffect.contractToSell
#guard saleEffect { movableAtIdentification := true, exists_ := true, identifiedDirectly := true } = SaleEffect.noPresentSale
#guard saleEffect { isGrowingCrop := true, purportedPresentSale := true } = SaleEffect.contractToSell

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- movable thing is goods (P01): movable at identification
#guard (isGoods {movableAtIdentification := true} == true)

-- price money not goods (P01): money of the price excluded
#guard (isGoods {movableAtIdentification := true, isPriceMoney := true} == false)

-- investment security not goods (P01): excluded
#guard (isGoods {movableAtIdentification := true, isInvestmentSecurity := true} == false)

-- thing in action not goods (P01): excluded
#guard (isGoods {movableAtIdentification := true, isThingInAction := true} == false)

-- not movable not goods (P01): not movable and no inclusion
#guard (isGoods ({} : Case) == false)

-- unborn young (P01): expressly included
#guard (isGoods {isUnbornAnimalYoung := true} == true)

-- growing crops (P01): expressly included
#guard (isGoods {isGrowingCrop := true} == true)

-- attached thing under 2107 (P01): expressly included
#guard (isGoods {isAttachedIdentifiedThing2107 := true} == true)

-- existing identified goods: interest passes (P02): existing and identified
#guard (interestCanPass {movableAtIdentification := true, exists_ := true, identifiedDirectly := true} == true)

-- existing unidentified: no (P02): must be identified
#guard (interestCanPass {movableAtIdentification := true, exists_ := true} == false)

-- identified not existing: no (P02): must exist
#guard (interestCanPass {movableAtIdentification := true, identifiedDirectly := true} == false)

-- share of fungible bulk (P02 P06): sufficiently identified
#guard (interestCanPass {movableAtIdentification := true, exists_ := true, isShareOfIdentifiedFungibleBulk := true} == true)

-- not goods: interest under this rule no (P02): not goods
#guard (interestCanPass {isPriceMoney := true, movableAtIdentification := true, exists_ := true, identifiedDirectly := true} == false)

-- present sale of existing identified goods (P02 P04): not future goods
#guard (saleEffect {movableAtIdentification := true, exists_ := true, identifiedDirectly := true, purportedPresentSale := true} == SaleEffect.presentSale)

-- present sale of non-existing goods (P03 P04): future goods
#guard (saleEffect {movableAtIdentification := true, identifiedDirectly := true, purportedPresentSale := true} == SaleEffect.contractToSell)

-- present sale of unidentified goods (P03 P04): future goods
#guard (saleEffect {movableAtIdentification := true, exists_ := true, purportedPresentSale := true} == SaleEffect.contractToSell)

-- neither existing nor identified (P03 P04): future goods
#guard (saleEffect {movableAtIdentification := true, purportedPresentSale := true} == SaleEffect.contractToSell)

-- no purported present sale (P04): no purported present sale
#guard (saleEffect {movableAtIdentification := true, exists_ := true, identifiedDirectly := true} == SaleEffect.noPresentSale)

-- present sale of bulk share (P04 P06 P07): sufficiently identified to be sold
#guard (saleEffect {movableAtIdentification := true, exists_ := true, isShareOfIdentifiedFungibleBulk := true, purportedPresentSale := true} == SaleEffect.presentSale)

-- audit 1 case 0 (whole section): An investment security is excluded from 'goods' in (1), so it cannot be 'future goods'. P04 only turns a purported present sale of future goods into a contract to sell. It also exists and is identified, so on no reading does P04 make it a contract to sell.
#guard (saleEffect { movableAtIdentification := true, isInvestmentSecurity := true, exists_ := true, identifiedDirectly := true, purportedPresentSale := true } != SaleEffect.contractToSell)

end CaliforniaLaw.COM.S2105
