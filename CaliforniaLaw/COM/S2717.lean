/-!
# Commercial Code § 2717

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** The buyer on notifying the seller of his intention to do so may deduct all or any part of the damages resulting from any breach of the contract from any part of the price still due under the same contract.
-/

namespace CaliforniaLaw.COM.S2717

/-- One buyer's possible deduction under a contract (COM 2717). -/
structure Case where
  /-- P01: the buyer notified the seller of the intention to deduct. -/
  buyerNotifiedSeller : Bool := false
  /-- P01: the damages result from a breach of the same contract under which the price is still due. -/
  damagesFromSameContract : Bool := false
  /-- P01: damages resulting from the breach, in cents. -/
  damagesCents : Nat := 0
  /-- P01: part of the price still due under the contract, in cents. -/
  priceStillDueCents : Nat := 0
  deriving DecidableEq, Repr

/-- Answer: the largest amount in cents the buyer may deduct from the price still due (P01). Does NOT cover whether the breach is proven or any other remedy. -/
-- "The buyer on notifying the seller of his intention to do so may deduct all or any part of the
-- damages resulting from any breach of the contract from any part of the price still due under the
-- same contract."
-- Maximum = the smaller of the damages and the price still due; 0 without notice or same contract.
def maxDeductionCents (c : Case) : Nat :=
  if c.buyerNotifiedSeller && c.damagesFromSameContract then
    (if Nat.ble c.damagesCents c.priceStillDueCents then c.damagesCents else c.priceStillDueCents)
  else 0

#guard maxDeductionCents {} == 0
#guard maxDeductionCents { buyerNotifiedSeller := true, damagesFromSameContract := true, damagesCents := 500, priceStillDueCents := 1000 } == 500
#guard maxDeductionCents { buyerNotifiedSeller := true, damagesFromSameContract := true, damagesCents := 1000, priceStillDueCents := 1000 } == 1000
#guard maxDeductionCents { buyerNotifiedSeller := true, damagesFromSameContract := true, damagesCents := 1001, priceStillDueCents := 1000 } == 1000
#guard maxDeductionCents { buyerNotifiedSeller := true, damagesFromSameContract := true, damagesCents := 999, priceStillDueCents := 1000 } == 999
#guard maxDeductionCents { damagesFromSameContract := true, damagesCents := 500, priceStillDueCents := 1000 } == 0
#guard maxDeductionCents { buyerNotifiedSeller := true, damagesCents := 500, priceStillDueCents := 1000 } == 0
#guard maxDeductionCents { buyerNotifiedSeller := true, damagesFromSameContract := true, damagesCents := 0, priceStillDueCents := 1000 } == 0
#guard maxDeductionCents { buyerNotifiedSeller := true, damagesFromSameContract := true, damagesCents := 500, priceStillDueCents := 0 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- damages exceed price due (P01): deduct only from price still due
#guard (maxDeductionCents {buyerNotifiedSeller := true, damagesFromSameContract := true, damagesCents := 500, priceStillDueCents := 300} == 300)

-- price exceeds damages (P01): all of the damages
#guard (maxDeductionCents {buyerNotifiedSeller := true, damagesFromSameContract := true, damagesCents := 300, priceStillDueCents := 500} == 300)

-- equal (P01): all damages, all price
#guard (maxDeductionCents {buyerNotifiedSeller := true, damagesFromSameContract := true, damagesCents := 400, priceStillDueCents := 400} == 400)

-- damages one over price (P01): capped at price due
#guard (maxDeductionCents {buyerNotifiedSeller := true, damagesFromSameContract := true, damagesCents := 401, priceStillDueCents := 400} == 400)

-- damages one under price (P01): capped at damages
#guard (maxDeductionCents {buyerNotifiedSeller := true, damagesFromSameContract := true, damagesCents := 399, priceStillDueCents := 400} == 399)

-- no notice (P01): must notify seller
#guard (maxDeductionCents {damagesFromSameContract := true, damagesCents := 500, priceStillDueCents := 500} == 0)

-- different contract (P01): price due under the same contract
#guard (maxDeductionCents {buyerNotifiedSeller := true, damagesCents := 500, priceStillDueCents := 500} == 0)

-- no damages (P01): nothing to deduct
#guard (maxDeductionCents {buyerNotifiedSeller := true, damagesFromSameContract := true, damagesCents := 0, priceStillDueCents := 500} == 0)

-- nothing still due (P01): no price still due
#guard (maxDeductionCents {buyerNotifiedSeller := true, damagesFromSameContract := true, damagesCents := 500, priceStillDueCents := 0} == 0)

-- no notice, different contract (P01): neither condition
#guard (maxDeductionCents {damagesCents := 500, priceStillDueCents := 500} == 0)

-- tiny damages, large price (P01): min of 1 and 1000000
#guard (maxDeductionCents {buyerNotifiedSeller := true, damagesFromSameContract := true, damagesCents := 1, priceStillDueCents := 1000000} == 1)

-- large damages, tiny price (P01): min of 1000000 and 1
#guard (maxDeductionCents {buyerNotifiedSeller := true, damagesFromSameContract := true, damagesCents := 1000000, priceStillDueCents := 1} == 1)

end CaliforniaLaw.COM.S2717
