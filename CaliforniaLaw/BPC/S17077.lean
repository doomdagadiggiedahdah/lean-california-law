/-!
# Business and Professions Code § 17077

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** In any action or prosecution for sales below cost in violation of this chapter, if the defendant acquires his raw materials for a consideration not wholly or definitely computable in money, the cost of the raw materials shall be presumed to be the prevailing market price for similar raw materials in the ordinary channels of trade in the locality or vicinity in which such raw materials were acquired, at the time of the acquisition.
-/

/-!
## Choices made where the text is open

- "Not wholly or definitely computable in money" is taken as a given fact; whether partly-money consideration counts is left to a person.
- "Locality or vicinity" and "similar raw materials" are left to a court; the price is taken as a given fact.
- The text does not say whether the presumption is rebuttable; this is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- 'not wholly or definitely computable in money' is folded into one Bool; any partly-non-money or indefinite consideration must be entered as true. The rebuttable nature of the presumption is not modelled, which the code states.
-/

namespace CaliforniaLaw.BPC.S17077

/-- Facts for the cost of raw materials in a sales-below-cost action (BPC 17077). -/
structure Case where
  /-- The proceeding is an action or prosecution for sales below cost in violation of this chapter (P01). -/
  isBelowCostAction : Bool := true
  /-- The defendant acquired raw materials for a consideration not wholly or definitely computable in money (P01). -/
  considerationNotComputableInMoney : Bool := false
  /-- Prevailing market price, in cents, for similar raw materials in the ordinary channels of trade in the locality or vicinity of acquisition, at the time of acquisition; none if no such price is shown (P01). -/
  prevailingMarketPriceCents : Option Nat := none
  deriving DecidableEq, Repr

-- "In any action or prosecution for sales below cost in violation of this chapter, if the defendant
-- acquires his raw materials for a consideration not wholly or definitely computable in money, the
-- cost of the raw materials shall be presumed to be the prevailing market price for similar raw
-- materials in the ordinary channels of trade in the locality or vicinity in which such raw materials
-- were acquired, at the time of the acquisition."
/-- The presumed cost of the raw materials in cents (P01). None if the presumption does not apply or no prevailing market price is available. Does NOT cover cost when the consideration is computable in money, nor rebuttal of the presumption. -/
def presumedRawMaterialCostCents (c : Case) : Option Nat :=
  if c.isBelowCostAction && c.considerationNotComputableInMoney then
    c.prevailingMarketPriceCents
  else none

#guard presumedRawMaterialCostCents { considerationNotComputableInMoney := true, prevailingMarketPriceCents := some 500 } = some 500
#guard presumedRawMaterialCostCents { considerationNotComputableInMoney := true, prevailingMarketPriceCents := some 0 } = some 0
#guard presumedRawMaterialCostCents { considerationNotComputableInMoney := true, prevailingMarketPriceCents := none } = none
#guard presumedRawMaterialCostCents { considerationNotComputableInMoney := false, prevailingMarketPriceCents := some 500 } = none
#guard presumedRawMaterialCostCents { isBelowCostAction := false, considerationNotComputableInMoney := true, prevailingMarketPriceCents := some 500 } = none
#guard presumedRawMaterialCostCents {} = none
#guard presumedRawMaterialCostCents { considerationNotComputableInMoney := true, prevailingMarketPriceCents := some 1 } = some 1
#guard presumedRawMaterialCostCents { isBelowCostAction := false } = none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- non-money consideration, market price shown (P01): cost presumed to be prevailing market price
#guard (presumedRawMaterialCostCents { considerationNotComputableInMoney := true, prevailingMarketPriceCents := some 500 } == some 500)

-- large market price (P01): presumed cost equals market price
#guard (presumedRawMaterialCostCents { considerationNotComputableInMoney := true, prevailingMarketPriceCents := some 12345678 } == some 12345678)

-- market price one cent (P01): presumed cost equals market price
#guard (presumedRawMaterialCostCents { considerationNotComputableInMoney := true, prevailingMarketPriceCents := some 1 } == some 1)

-- market price zero (P01): presumed cost equals market price even if zero
#guard (presumedRawMaterialCostCents { considerationNotComputableInMoney := true, prevailingMarketPriceCents := some 0 } == some 0)

-- money consideration (P01): presumption only when consideration not computable in money
#guard (presumedRawMaterialCostCents { considerationNotComputableInMoney := false, prevailingMarketPriceCents := some 500 } == none)

-- not a below-cost action (P01): presumption only in below-cost actions
#guard (presumedRawMaterialCostCents { isBelowCostAction := false, considerationNotComputableInMoney := true, prevailingMarketPriceCents := some 500 } == none)

-- no market price shown (P01): no price available
#guard (presumedRawMaterialCostCents { considerationNotComputableInMoney := true, prevailingMarketPriceCents := none } == none)

-- defaults (P01): money consideration, no price
#guard (presumedRawMaterialCostCents {} == none)

-- not action and money consideration (P01): neither condition met
#guard (presumedRawMaterialCostCents { isBelowCostAction := false, considerationNotComputableInMoney := false, prevailingMarketPriceCents := some 700 } == none)

-- not action, no price (P01): not a below-cost action
#guard (presumedRawMaterialCostCents { isBelowCostAction := false, considerationNotComputableInMoney := true } == none)

-- money consideration, no price (P01): presumption does not apply
#guard (presumedRawMaterialCostCents { considerationNotComputableInMoney := false, prevailingMarketPriceCents := none } == none)

-- explicit action true with price 99999 (P01): all conditions met
#guard (presumedRawMaterialCostCents { isBelowCostAction := true, considerationNotComputableInMoney := true, prevailingMarketPriceCents := some 99999 } == some 99999)

end CaliforniaLaw.BPC.S17077
