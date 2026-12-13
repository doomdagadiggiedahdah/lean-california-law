/-!
# Civil Code § 1679

Status: **passed**

## The law

Stats. 1977, Ch. 198. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** This chapter applies only to a provision for liquidated damages to the seller if the buyer fails to complete the purchase of real property.

**P02** The validity of any other provision for liquidated damages in a contract to purchase and sell real property shall be determined under Section 1671.
-/

/-!
## Choices made where the text is open

- P01 does not say the provision must be in a contract to purchase and sell real property, but P02 does. If a seller-payable liquidated damages provision for buyer's failure to complete appears outside such a contract, I return NotAddressed. Should this chapter apply anyway?
- Seller's LD provision for buyer's failure to complete a real property purchase, but not in a contract to purchase and sell real property (P01 does not mention the contract; facts are inconsistent).
-/

/-!
## Points a checker marked as unclear or missing

- The code assigns P01's chapter scope only to provisions inside a contract to purchase and sell real property. A seller's liquidated-damages provision for a buyer's failure to complete a real-property purchase will in practice sit in such a contract, so this is a fair reading.
-/

namespace CaliforniaLaw.CIV.S1679

/-- Facts about one contract provision for liquidated damages (P01, P02). -/
structure Case where
  /-- The provision is in a contract to purchase and sell real property (P02). -/
  inRealPropertySaleContract : Bool := true
  /-- The provision is a provision for liquidated damages (P01, P02). -/
  isLiquidatedDamagesProvision : Bool := true
  /-- The liquidated damages are payable to the seller (P01). -/
  payableToSeller : Bool := true
  /-- The damages are triggered by the buyer's failure to complete the purchase of the real property (P01). -/
  triggeredByBuyerFailingToComplete : Bool := true
  deriving DecidableEq, Repr

/-- Which rule decides the validity of the provision. -/
inductive Governing where
  /-- This chapter (Civil Code 1675 ff.) applies (P01). -/
  | ThisChapter
  /-- Validity is determined under Section 1671 (P02). -/
  | Section1671
  /-- The section says nothing about this provision (not a liquidated damages provision in a real property sale contract). -/
  | NotAddressed
  deriving DecidableEq, Repr

/-- Which rule governs the validity of the provision: this chapter, or Section 1671.
Does NOT say whether the provision is actually valid. -/
-- "This chapter applies only to a provision for liquidated damages to the seller if the
-- buyer fails to complete the purchase of real property." / "The validity of any other
-- provision for liquidated damages in a contract to purchase and sell real property shall be
-- determined under Section 1671."
-- Reading: P01 covers a liquidated damages provision to the seller triggered by the buyer's
-- failure to complete; P02's "other" provisions in a real property sale contract go to 1671.
-- P01 is applied to a provision in a real property sale contract.
def governing (c : Case) : Governing :=
  if c.isLiquidatedDamagesProvision && c.inRealPropertySaleContract then
    if c.payableToSeller && c.triggeredByBuyerFailingToComplete then Governing.ThisChapter
    else Governing.Section1671
  else Governing.NotAddressed

#guard governing {} == Governing.ThisChapter
#guard governing { payableToSeller := false } == Governing.Section1671
#guard governing { triggeredByBuyerFailingToComplete := false } == Governing.Section1671
#guard governing { payableToSeller := false, triggeredByBuyerFailingToComplete := false } == Governing.Section1671
#guard governing { isLiquidatedDamagesProvision := false } == Governing.NotAddressed
#guard governing { inRealPropertySaleContract := false } == Governing.NotAddressed
#guard governing { inRealPropertySaleContract := false, isLiquidatedDamagesProvision := false } == Governing.NotAddressed
#guard governing { inRealPropertySaleContract := false, payableToSeller := false } == Governing.NotAddressed

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- seller LD for buyer failing to complete (P01): exactly the provision this chapter applies to
#guard (governing {} == Governing.ThisChapter)

-- explicit all true (P01): chapter applies
#guard (governing {inRealPropertySaleContract := true, isLiquidatedDamagesProvision := true, payableToSeller := true, triggeredByBuyerFailingToComplete := true} == Governing.ThisChapter)

-- LD payable to buyer (P01 P02): other LD provision in real property sale contract: Section 1671
#guard (governing {payableToSeller := false} == Governing.Section1671)

-- LD not triggered by buyer failure (P01 P02): other LD provision: Section 1671
#guard (governing {triggeredByBuyerFailingToComplete := false} == Governing.Section1671)

-- LD neither to seller nor buyer failure (P02): other LD provision: Section 1671
#guard (governing {payableToSeller := false, triggeredByBuyerFailingToComplete := false} == Governing.Section1671)

-- not LD provision (P01 P02): section addresses only liquidated damages provisions
#guard (governing {isLiquidatedDamagesProvision := false} == Governing.NotAddressed)

-- not LD, not to seller (P02): not liquidated damages
#guard (governing {isLiquidatedDamagesProvision := false, payableToSeller := false} == Governing.NotAddressed)

-- not LD, not triggered (P02): not liquidated damages
#guard (governing {isLiquidatedDamagesProvision := false, triggeredByBuyerFailingToComplete := false} == Governing.NotAddressed)

-- not real property contract, not to seller (P01 P02): P01 not met; P02 limited to real property sale contracts
#guard (governing {inRealPropertySaleContract := false, payableToSeller := false} == Governing.NotAddressed)

-- not real property contract, not triggered (P01 P02): P01 not met; P02 limited to real property sale contracts
#guard (governing {inRealPropertySaleContract := false, triggeredByBuyerFailingToComplete := false} == Governing.NotAddressed)

-- not real property contract, not LD (P02): neither paragraph reaches it
#guard (governing {inRealPropertySaleContract := false, isLiquidatedDamagesProvision := false} == Governing.NotAddressed)

-- all false (P01 P02): nothing applies
#guard (governing {inRealPropertySaleContract := false, isLiquidatedDamagesProvision := false, payableToSeller := false, triggeredByBuyerFailingToComplete := false} == Governing.NotAddressed)

end CaliforniaLaw.CIV.S1679
