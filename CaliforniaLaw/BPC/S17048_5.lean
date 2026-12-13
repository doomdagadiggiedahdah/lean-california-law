/-!
# Business and Professions Code § 17048.5

Status: **passed**

## The law

Stats. 1977, Ch. 787. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** It is unlawful for any manufacturer, wholesaler, distributor, jobber, contractor, broker, retailer, or other vendor, or any agent of any such person, to enter into a contract with any service or repair agency for the performance of warranty service and repair for products manufactured, distributed, or sold by such person, below the cost to such service or repair agency of performing the warranty service or repair.
-/

/-!
## Choices made where the text is open

- "below the cost ... of performing the warranty service": what counts as the agency's cost (direct only, or overhead and labour too) is left to a court; the header supplies one cost figure.
- Does "below the cost" compare the whole contract payment with total cost, or each service or repair separately? Read as the single figures in the header.
-/

/-!
## Points a checker marked as unclear or missing

- 'below the cost' is read strictly, so payment equal to cost is lawful. This matches the words.
- withServiceAgency combines 'contract with a service or repair agency' and 'for warranty service and repair' into one boolean, so non-warranty work cannot be distinguished separately.
-/

namespace CaliforniaLaw.BPC.S17048_5

/-- Facts about a warranty service contract (P01). -/
structure Case where
  /-- The person is a manufacturer, wholesaler, distributor, jobber, contractor, broker, retailer, or other vendor, or an agent of any such person (P01). -/
  isCoveredPerson : Bool := true
  /-- The contract is with a service or repair agency for performing warranty service and repair (P01). -/
  withServiceAgency : Bool := true
  /-- The products covered were manufactured, distributed, or sold by this person (P01). -/
  productsOfThisPerson : Bool := true
  /-- Amount the contract pays the agency for the warranty service or repair, in cents (P01). -/
  paymentCents : Nat := 0
  /-- The agency's cost of performing that warranty service or repair, in cents (P01). -/
  agencyCostCents : Nat := 0
  deriving DecidableEq, Repr

/-- Answer 1 if entering the contract is unlawful under P01 (covered person, contract with service agency for warranty work on own products, and payment strictly below the agency's cost), else 0. Does NOT cover penalties. -/
-- "It is unlawful for any manufacturer, wholesaler, distributor, jobber, contractor, broker,
-- retailer, or other vendor, or any agent of any such person, to enter into a contract with
-- any service or repair agency for the performance of warranty service and repair for
-- products manufactured, distributed, or sold by such person, below the cost to such service
-- or repair agency of performing the warranty service or repair."
-- "below the cost" is strict: payment equal to cost is lawful.
def isUnlawful (c : Case) : Nat :=
  if c.isCoveredPerson && c.withServiceAgency && c.productsOfThisPerson
      && decide (c.paymentCents < c.agencyCostCents)
  then 1 else 0

#guard isUnlawful { paymentCents := 99, agencyCostCents := 100 } == 1
#guard isUnlawful { paymentCents := 100, agencyCostCents := 100 } == 0
#guard isUnlawful { paymentCents := 101, agencyCostCents := 100 } == 0
#guard isUnlawful { paymentCents := 0, agencyCostCents := 1 } == 1
#guard isUnlawful { paymentCents := 0, agencyCostCents := 0 } == 0
#guard isUnlawful { paymentCents := 50, agencyCostCents := 100, isCoveredPerson := false } == 0
#guard isUnlawful { paymentCents := 50, agencyCostCents := 100, withServiceAgency := false } == 0
#guard isUnlawful { paymentCents := 50, agencyCostCents := 100, productsOfThisPerson := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- payment one cent below cost (P01): below cost
#guard (isUnlawful {paymentCents := 9999, agencyCostCents := 10000} == 1)

-- payment equal to cost (P01): not below cost
#guard (isUnlawful {paymentCents := 10000, agencyCostCents := 10000} == 0)

-- payment one cent above cost (P01): above cost
#guard (isUnlawful {paymentCents := 10001, agencyCostCents := 10000} == 0)

-- payment far below cost (P01): below cost
#guard (isUnlawful {paymentCents := 0, agencyCostCents := 5000} == 1)

-- both zero (P01): 0 is not below 0
#guard (isUnlawful {} == 0)

-- not a covered person (P01): only listed persons or their agents
#guard (isUnlawful {isCoveredPerson := false, paymentCents := 100, agencyCostCents := 5000} == 0)

-- not with service agency (P01): contract must be with a service or repair agency for warranty work
#guard (isUnlawful {withServiceAgency := false, paymentCents := 100, agencyCostCents := 5000} == 0)

-- not own products (P01): products manufactured, distributed or sold by such person
#guard (isUnlawful {productsOfThisPerson := false, paymentCents := 100, agencyCostCents := 5000} == 0)

-- not own products, at cost (P01): neither condition met
#guard (isUnlawful {productsOfThisPerson := false, paymentCents := 5000, agencyCostCents := 5000} == 0)

-- not covered and at cost (P01): neither condition met
#guard (isUnlawful {isCoveredPerson := false, paymentCents := 5000, agencyCostCents := 5000} == 0)

-- one cent cost, zero pay (P01): below cost
#guard (isUnlawful {paymentCents := 0, agencyCostCents := 1} == 1)

-- pay well above cost (P01): not below cost
#guard (isUnlawful {paymentCents := 20000, agencyCostCents := 10000} == 0)

end CaliforniaLaw.BPC.S17048_5
