/-!
# Commercial Code § 2712

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) After a breach within the preceding section the buyer may “cover” by making in good faith and without unreasonable delay any reasonable purchase of or contract to purchase goods in substitution for those due from the seller.

**P02** (2) The buyer may recover from the seller as damages the difference between the cost of cover and the contract price together with any incidental or consequential damages as hereinafter defined (Section 2715), but less expenses saved in consequence of the seller’s breach.

**P03** (3) Failure of the buyer to effect cover within this section does not bar him from any other remedy.
-/

/-!
## Choices made where the text is open

- Whether a net negative figure (cover cheaper than the contract price, or savings above the loss) is a "recovery" at all; the section speaks only of recovering the difference. Only one negative case is included, following the header's statement that the result is signed.
-/

/-!
## Points a checker marked as unclear or missing

- coverDamagesCents is signed and can be negative (cover cheaper than the contract price, or large expenses saved). P02 says the buyer 'may recover' the difference. A negative figure is not money the buyer recovers, but the code's doc states the choice and P02 does not say to floor at zero.
- P03 (failing to cover does not bar other remedies) is not modeled; it falls outside this function.
-/

namespace CaliforniaLaw.COM.S2712

/-- Facts about a buyer's cover purchase after seller breach. -/
structure Case where
  /-- The seller breached in a way described in the preceding section (P01). -/
  sellerBreachedPrecedingSection : Bool := true
  /-- The buyer purchased or contracted to purchase substitute goods (P01). -/
  buyerCovered : Bool := false
  /-- The cover was made in good faith (P01). -/
  inGoodFaith : Bool := true
  /-- The cover was made without unreasonable delay (P01). -/
  withoutUnreasonableDelay : Bool := true
  /-- The purchase was reasonable (P01). -/
  reasonablePurchase : Bool := true
  /-- Cost of cover in cents (P02). -/
  costOfCoverCents : Nat := 0
  /-- Contract price in cents (P02). -/
  contractPriceCents : Nat := 0
  /-- Incidental damages in cents under Sec. 2715 (P02). -/
  incidentalDamagesCents : Nat := 0
  /-- Consequential damages in cents under Sec. 2715 (P02). -/
  consequentialDamagesCents : Nat := 0
  /-- Expenses the buyer saved because of the breach, in cents (P02). -/
  expensesSavedCents : Nat := 0
  deriving DecidableEq, Repr

-- "After a breach within the preceding section the buyer may 'cover' by making in good faith and
-- without unreasonable delay any reasonable purchase of or contract to purchase goods in
-- substitution for those due from the seller."
def coverMade (c : Case) : Bool :=
  c.sellerBreachedPrecedingSection && c.buyerCovered && c.inGoodFaith
    && c.withoutUnreasonableDelay && c.reasonablePurchase

/-- Damages in cents recoverable from the seller by cover: (cost of cover - contract price) + incidental + consequential - expenses saved (P02). Signed, not clamped at zero; 0 if cover requirements (P01) were not met. Does NOT cover other remedies (P03). -/
-- "The buyer may recover from the seller as damages the difference between the cost of cover and
-- the contract price together with any incidental or consequential damages ... but less expenses
-- saved in consequence of the seller's breach."
def coverDamagesCents (c : Case) : Int :=
  if coverMade c then
    (Int.ofNat c.costOfCoverCents - Int.ofNat c.contractPriceCents)
      + Int.ofNat c.incidentalDamagesCents + Int.ofNat c.consequentialDamagesCents
      - Int.ofNat c.expensesSavedCents
  else 0

#guard coverDamagesCents {} = 0
#guard coverDamagesCents { buyerCovered := true, costOfCoverCents := 12000, contractPriceCents := 10000 } = 2000
#guard coverDamagesCents { buyerCovered := true, costOfCoverCents := 12000, contractPriceCents := 10000, incidentalDamagesCents := 300, consequentialDamagesCents := 200, expensesSavedCents := 100 } = 2400
#guard coverDamagesCents { buyerCovered := true, costOfCoverCents := 9500, contractPriceCents := 10000 } = -500
#guard coverDamagesCents { buyerCovered := true, costOfCoverCents := 10000, contractPriceCents := 10000 } = 0
#guard coverDamagesCents { buyerCovered := true, inGoodFaith := false, costOfCoverCents := 12000, contractPriceCents := 10000 } = 0
#guard coverDamagesCents { buyerCovered := true, withoutUnreasonableDelay := false, costOfCoverCents := 12000, contractPriceCents := 10000 } = 0
#guard coverDamagesCents { buyerCovered := true, reasonablePurchase := false, costOfCoverCents := 12000, contractPriceCents := 10000 } = 0
#guard coverDamagesCents { buyerCovered := true, sellerBreachedPrecedingSection := false, costOfCoverCents := 12000, contractPriceCents := 10000 } = 0
#guard coverDamagesCents { buyerCovered := true, contractPriceCents := 10000, expensesSavedCents := 50 , costOfCoverCents := 10000 } = -50

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- full formula (P01 P02): 20000 + 5000 + 3000 - 2000
#guard (coverDamagesCents {buyerCovered := true, costOfCoverCents := 120000, contractPriceCents := 100000, incidentalDamagesCents := 5000, consequentialDamagesCents := 3000, expensesSavedCents := 2000} == 26000)

-- difference only (P02): cost minus price
#guard (coverDamagesCents {buyerCovered := true, costOfCoverCents := 150000, contractPriceCents := 100000} == 50000)

-- equal cost and price (P02): no difference
#guard (coverDamagesCents {buyerCovered := true, costOfCoverCents := 100000, contractPriceCents := 100000} == 0)

-- incidental only (P02): plus incidental
#guard (coverDamagesCents {buyerCovered := true, costOfCoverCents := 100000, contractPriceCents := 100000, incidentalDamagesCents := 1500} == 1500)

-- consequential only (P02): plus consequential
#guard (coverDamagesCents {buyerCovered := true, costOfCoverCents := 100000, contractPriceCents := 100000, consequentialDamagesCents := 2500} == 2500)

-- cheaper cover, signed (P02): signed per header
#guard (coverDamagesCents {buyerCovered := true, costOfCoverCents := 90000, contractPriceCents := 100000} == -10000)

-- no cover (P01 P03): no cover purchase
#guard (coverDamagesCents {buyerCovered := false, costOfCoverCents := 120000, contractPriceCents := 100000} == 0)

-- bad faith (P01): must be in good faith
#guard (coverDamagesCents {buyerCovered := true, inGoodFaith := false, costOfCoverCents := 120000, contractPriceCents := 100000} == 0)

-- unreasonable delay (P01): must be without unreasonable delay
#guard (coverDamagesCents {buyerCovered := true, withoutUnreasonableDelay := false, costOfCoverCents := 120000, contractPriceCents := 100000} == 0)

-- unreasonable purchase (P01): must be reasonable
#guard (coverDamagesCents {buyerCovered := true, reasonablePurchase := false, costOfCoverCents := 120000, contractPriceCents := 100000} == 0)

-- no qualifying breach (P01): requires breach within preceding section
#guard (coverDamagesCents {sellerBreachedPrecedingSection := false, buyerCovered := true, costOfCoverCents := 120000, contractPriceCents := 100000} == 0)

-- defaults (P01): no cover
#guard (coverDamagesCents {} == 0)

-- expenses saved reduce (P02): 10000 - 4000
#guard (coverDamagesCents {buyerCovered := true, costOfCoverCents := 110000, contractPriceCents := 100000, expensesSavedCents := 4000} == 6000)

-- all components large (P02): 250000 + 12345 + 50000 - 345
#guard (coverDamagesCents {buyerCovered := true, costOfCoverCents := 1000000, contractPriceCents := 750000, incidentalDamagesCents := 12345, consequentialDamagesCents := 50000, expensesSavedCents := 345} == 312000)

end CaliforniaLaw.COM.S2712
