/-!
# Code of Civil Procedure § 481.100

Status: **passed**

## The law

Stats. 1974, Ch. 1516. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** “Equipment” means tangible personal property in the possession of the defendant and used or bought for use primarily in the defendant’s trade, business, or profession if it is not included in the definitions of inventory or farm products.
-/

/-!
## Choices made where the text is open

- "Not included in the definitions of inventory or farm products": I read it as excluded if it falls in either one. The definitions are elsewhere, so the header gives them as two facts.
- "Used or bought for use primarily in": one yes/no fact covers both "used" and "bought for use", as in the header.
-/

/-!
## Points a checker marked as unclear or missing

- The 'used or bought for use' alternatives and 'primarily' are folded into a single flag, primarilyForTradeBusinessProfession.
-/

namespace CaliforniaLaw.CCP.S481_100

/-- A piece of property asked about as "equipment" (P01). -/
structure Case where
  /-- It is tangible personal property (P01). -/
  isTangiblePersonalProperty : Bool := false
  /-- It is in the defendant's possession (P01). -/
  inDefendantPossession : Bool := false
  /-- It is used or bought for use primarily in the defendant's trade, business, or profession (P01). -/
  primarilyForTradeBusinessProfession : Bool := false
  /-- It is included in the definition of inventory (defined elsewhere) (P01). -/
  isInventory : Bool := false
  /-- It is included in the definition of farm products (defined elsewhere) (P01). -/
  isFarmProducts : Bool := false
  deriving DecidableEq, Repr

/-- Whether the property is "equipment" under P01. -/
/- "'Equipment' means tangible personal property in the possession of the defendant and used or bought
   for use primarily in the defendant's trade, business, or profession if it is not included in the
   definitions of inventory or farm products."
   The "if it is not included" condition covers both inventory and farm products (neither may apply). -/
def isEquipment (c : Case) : Bool :=
  c.isTangiblePersonalProperty && c.inDefendantPossession &&
  c.primarilyForTradeBusinessProfession && !c.isInventory && !c.isFarmProducts

/- Tests -/
def equipC : Case :=
  { isTangiblePersonalProperty := true, inDefendantPossession := true,
    primarilyForTradeBusinessProfession := true }

#guard isEquipment equipC = true
#guard isEquipment {} = false
#guard isEquipment { equipC with isTangiblePersonalProperty := false } = false
#guard isEquipment { equipC with inDefendantPossession := false } = false
#guard isEquipment { equipC with primarilyForTradeBusinessProfession := false } = false
#guard isEquipment { equipC with isInventory := true } = false
#guard isEquipment { equipC with isFarmProducts := true } = false
#guard isEquipment { equipC with isInventory := true, isFarmProducts := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements met (P01): tangible, possessed, used primarily in business, not inventory or farm products
#guard (isEquipment {isTangiblePersonalProperty := true, inDefendantPossession := true, primarilyForTradeBusinessProfession := true} == true)

-- not tangible (P01): must be tangible personal property
#guard (isEquipment {isTangiblePersonalProperty := false, inDefendantPossession := true, primarilyForTradeBusinessProfession := true} == false)

-- not in defendant's possession (P01): must be in the defendant's possession
#guard (isEquipment {isTangiblePersonalProperty := true, inDefendantPossession := false, primarilyForTradeBusinessProfession := true} == false)

-- not primarily for business (P01): must be used or bought for use primarily in trade, business, or profession
#guard (isEquipment {isTangiblePersonalProperty := true, inDefendantPossession := true, primarilyForTradeBusinessProfession := false} == false)

-- is inventory (P01): excluded if included in definition of inventory
#guard (isEquipment {isTangiblePersonalProperty := true, inDefendantPossession := true, primarilyForTradeBusinessProfession := true, isInventory := true} == false)

-- is farm products (P01): excluded if included in definition of farm products
#guard (isEquipment {isTangiblePersonalProperty := true, inDefendantPossession := true, primarilyForTradeBusinessProfession := true, isFarmProducts := true} == false)

-- both inventory and farm products (P01): excluded
#guard (isEquipment {isTangiblePersonalProperty := true, inDefendantPossession := true, primarilyForTradeBusinessProfession := true, isInventory := true, isFarmProducts := true} == false)

-- nothing true (P01): no element met
#guard (isEquipment {} == false)

-- only tangible and possessed (P01): missing primary business use
#guard (isEquipment {isTangiblePersonalProperty := true, inDefendantPossession := true} == false)

-- only business use (P01): missing tangible and possession
#guard (isEquipment {primarilyForTradeBusinessProfession := true} == false)

-- inventory and not tangible (P01): fails two requirements
#guard (isEquipment {inDefendantPossession := true, primarilyForTradeBusinessProfession := true, isInventory := true} == false)

-- tangible and business use but not possessed, farm (P01): not possessed and farm products
#guard (isEquipment {isTangiblePersonalProperty := true, primarilyForTradeBusinessProfession := true, isFarmProducts := true} == false)

end CaliforniaLaw.CCP.S481_100
