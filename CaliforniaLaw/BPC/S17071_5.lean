/-!
# Business and Professions Code § 17071.5

Status: **passed**

## The law

Stats. 1961, Ch. 1347. In force from between 1961-01-01 and 1963-01-01 (exact day not in files).

**P01** In all actions brought under this chapter proof of limitation of the quantity of any article or product sold or offered for sale to any one customer to a quantity less than the entire supply thereof owned or possessed by the seller or which he is otherwise authorized to sell at the place of such sale or offering for sale, together with proof that the price at which the article or product is so sold or offered for sale is in fact below its invoice or replacement cost, whichever is lower, raises a presumption of the purpose or intent to injure competitors or destroy competition.

**P02** This section applies only to sales by persons conducting a retail business the principal part of
which involves the resale to consumers of commodities purchased or acquired for that purpose, as distinguished from persons principally engaged in the sale to consumers of commodities of their own production or manufacture.
-/

/-!
## Choices made where the text is open

- "Below its invoice or replacement cost, whichever is lower" is read as strictly below the lower of the two. A price equal to the lower cost does not raise the presumption.
- Whether the seller's "principal part" of business is retail resale is a judgment. The header gives one yes/no field, and I use it.
- The section says "proof" of both facts. The header's quantity field is already marked as proven. The price comparison is computed from the numbers given.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says the section 'applies only to sales'. P01 covers goods 'sold or offered for sale'. The code applies the retail-reseller test to offers as well as sales. That is a fair reading.
- P02 sets a principal-business test. A seller whose business is mixed, with neither resale nor own manufacture clearly principal, is folded into the single flag sellerIsRetailReseller. The code leaves that factual call to the user, which is acceptable.
- The 'entire supply' test (what the seller owns, possesses, or is otherwise authorized to sell at the place of sale) is collapsed into a single proven Bool. Supply quantities and the limit cannot be checked against each other. This is not a misreading, but the comparison cannot be computed from the facts given.
-/

namespace CaliforniaLaw.BPC.S17071_5

/-- Facts about a sale in an action brought under this chapter. -/
structure Case where
  /-- The action is brought under this chapter (P01). -/
  actionUnderThisChapter : Bool := true
  /-- The seller conducts a retail business the principal part of which is resale to consumers of commodities purchased or acquired for resale; false if principally selling goods of own production or manufacture (P02). -/
  sellerIsRetailReseller : Bool := true
  /-- Proven: the sale or offer limited the quantity sold to any one customer to less than the entire supply the seller owns or possesses or is otherwise authorized to sell at that place (P01). -/
  quantityLimitedBelowEntireSupply : Bool := false
  /-- Selling or offering price of the article, in cents (P01). -/
  priceCents : Nat := 0
  /-- Invoice cost of the article, in cents (P01). -/
  invoiceCostCents : Nat := 0
  /-- Replacement cost of the article, in cents (P01). -/
  replacementCostCents : Nat := 0
  deriving DecidableEq, Repr

/-- True if the section raises a presumption of purpose or intent to injure competitors or destroy competition: action under this chapter, retail reseller, quantity limited below entire supply, and price strictly below the lower of invoice cost and replacement cost (P01, P02).
    False means the presumption is not raised, not that intent is disproved. -/
/- "proof of limitation of the quantity ... to a quantity less than the entire supply ..., together with proof that
   the price ... is in fact below its invoice or replacement cost, whichever is lower, raises a presumption of the
   purpose or intent to injure competitors or destroy competition."
   "This section applies only to sales by persons conducting a retail business the principal part of which involves
   the resale to consumers of commodities purchased or acquired for that purpose". -/
def presumptionRaised (c : Case) : Bool :=
  c.actionUnderThisChapter && c.sellerIsRetailReseller && c.quantityLimitedBelowEntireSupply
  && decide (c.priceCents < Nat.min c.invoiceCostCents c.replacementCostCents)

#guard presumptionRaised {} == false
#guard presumptionRaised { quantityLimitedBelowEntireSupply := true, priceCents := 99, invoiceCostCents := 100, replacementCostCents := 120 } == true
#guard presumptionRaised { quantityLimitedBelowEntireSupply := true, priceCents := 100, invoiceCostCents := 100, replacementCostCents := 120 } == false
#guard presumptionRaised { quantityLimitedBelowEntireSupply := true, priceCents := 99, invoiceCostCents := 120, replacementCostCents := 100 } == true
#guard presumptionRaised { quantityLimitedBelowEntireSupply := true, priceCents := 100, invoiceCostCents := 120, replacementCostCents := 100 } == false
#guard presumptionRaised { quantityLimitedBelowEntireSupply := true, priceCents := 110, invoiceCostCents := 100, replacementCostCents := 120 } == false
#guard presumptionRaised { quantityLimitedBelowEntireSupply := false, priceCents := 99, invoiceCostCents := 100, replacementCostCents := 100 } == false
#guard presumptionRaised { sellerIsRetailReseller := false, quantityLimitedBelowEntireSupply := true, priceCents := 99, invoiceCostCents := 100, replacementCostCents := 100 } == false
#guard presumptionRaised { actionUnderThisChapter := false, quantityLimitedBelowEntireSupply := true, priceCents := 99, invoiceCostCents := 100, replacementCostCents := 100 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- price 1 below replacement (lower) (P01 P02): 79 < min(100,80)=80
#guard (presumptionRaised {quantityLimitedBelowEntireSupply := true, priceCents := 79, invoiceCostCents := 100, replacementCostCents := 80} == true)

-- price equals lower cost (P01): not below 80
#guard (presumptionRaised {quantityLimitedBelowEntireSupply := true, priceCents := 80, invoiceCostCents := 100, replacementCostCents := 80} == false)

-- price below invoice but above replacement (P01): must be below the lower
#guard (presumptionRaised {quantityLimitedBelowEntireSupply := true, priceCents := 81, invoiceCostCents := 100, replacementCostCents := 80} == false)

-- invoice lower, price 1 below (P01): 79 < 80
#guard (presumptionRaised {quantityLimitedBelowEntireSupply := true, priceCents := 79, invoiceCostCents := 80, replacementCostCents := 100} == true)

-- invoice lower, price at invoice (P01): not below 80
#guard (presumptionRaised {quantityLimitedBelowEntireSupply := true, priceCents := 80, invoiceCostCents := 80, replacementCostCents := 100} == false)

-- invoice lower, price between (P01): below replacement only
#guard (presumptionRaised {quantityLimitedBelowEntireSupply := true, priceCents := 90, invoiceCostCents := 80, replacementCostCents := 100} == false)

-- equal costs, 1 below (P01): 99 < 100
#guard (presumptionRaised {quantityLimitedBelowEntireSupply := true, priceCents := 99, invoiceCostCents := 100, replacementCostCents := 100} == true)

-- equal costs, price at cost (P01): not below
#guard (presumptionRaised {quantityLimitedBelowEntireSupply := true, priceCents := 100, invoiceCostCents := 100, replacementCostCents := 100} == false)

-- price above both (P01): not below cost
#guard (presumptionRaised {quantityLimitedBelowEntireSupply := true, priceCents := 150, invoiceCostCents := 100, replacementCostCents := 120} == false)

-- giveaway price 0 (P01): 0 < 100
#guard (presumptionRaised {quantityLimitedBelowEntireSupply := true, priceCents := 0, invoiceCostCents := 100, replacementCostCents := 100} == true)

-- no quantity limit (P01): quantity limitation must be proved
#guard (presumptionRaised {quantityLimitedBelowEntireSupply := false, priceCents := 50, invoiceCostCents := 100, replacementCostCents := 100} == false)

-- manufacturer seller (P02): applies only to retail resellers
#guard (presumptionRaised {sellerIsRetailReseller := false, quantityLimitedBelowEntireSupply := true, priceCents := 50, invoiceCostCents := 100, replacementCostCents := 100} == false)

-- not under this chapter (P01): only actions under this chapter
#guard (presumptionRaised {actionUnderThisChapter := false, quantityLimitedBelowEntireSupply := true, priceCents := 50, invoiceCostCents := 100, replacementCostCents := 100} == false)

-- manufacturer, no limit (P01 P02): two elements missing
#guard (presumptionRaised {sellerIsRetailReseller := false, quantityLimitedBelowEntireSupply := false, priceCents := 50, invoiceCostCents := 100, replacementCostCents := 100} == false)

-- all defaults (P01): no quantity limit, price 0 not below cost 0
#guard (presumptionRaised {} == false)

end CaliforniaLaw.BPC.S17071_5
