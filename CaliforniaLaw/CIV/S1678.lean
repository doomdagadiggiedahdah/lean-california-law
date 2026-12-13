/-!
# Civil Code § 1678

Status: **passed**

## The law

Stats. 1977, Ch. 198. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** If more than one payment made by the buyer is to constitute liquidated damages under Section 1675, the amount of any payment after the first payment is valid as liquidated damages only if (1) the total of all such payments satisfies the requirements of Section 1675 and (2) a separate liquidated damages provision satisfying the requirements of Section 1677 is separately signed or initialed by each party to the contract for each such subsequent payment.
-/

/-!
## Choices made where the text is open

- "Each party to the contract" is read as buyer and seller only, as the header fields do. If the contract has other parties, the header has no field for them.
- "The total of all such payments" in (1) is read as including the first payment; the header gives it as one yes/no answer from Section 1675.
- The rule is applied only to payments after the first. Validity of the first payment is left to Section 1675 and not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- 'each party to the contract' is modeled as buyer and seller only. A contract with more parties (for example, co-buyers) cannot be expressed, and their missing signatures would not invalidate a payment.
-/

namespace CaliforniaLaw.CIV.S1678

/-- One payment by the buyer that is to constitute liquidated damages (CIV 1678). -/
structure Payment where
  /-- P01: the amount of the payment, in cents. -/
  amountCents : Nat := 0
  /-- P01: a separate liquidated damages provision for this payment is signed or initialed by the buyer. -/
  signedByBuyer : Bool := false
  /-- P01: that separate provision is signed or initialed by the seller. -/
  signedBySeller : Bool := false
  /-- P01: that separate provision satisfies the requirements of Section 1677 (a question left to that section). -/
  satisfiesSection1677 : Bool := false
  deriving DecidableEq, Repr

/-- Facts about several payments intended as liquidated damages (CIV 1678). -/
structure Case where
  /-- P01: the payments that are to constitute liquidated damages, in order; the first element is the first payment. Applies when there is more than one. -/
  payments : List Payment := []
  /-- P01(1): the total of all such payments satisfies the requirements of Section 1675 (a question left to that section). -/
  totalSatisfiesSection1675 : Bool := false
  deriving DecidableEq, Repr

/- P01: "the amount of any payment after the first payment is valid as liquidated damages only if
   (1) the total of all such payments satisfies the requirements of Section 1675 and (2) a separate
   liquidated damages provision satisfying the requirements of Section 1677 is separately signed or
   initialed by each party to the contract for each such subsequent payment."
   Both (1) and (2) are needed; "each party" is read as buyer and seller. -/
def subsequentValid (c : Case) (p : Payment) : Bool :=
  c.totalSatisfiesSection1675 && p.satisfiesSection1677 && p.signedByBuyer && p.signedBySeller

/-- Total amount in cents of payments after the first that are valid as liquidated damages (P01): each counts only if the total satisfies Section 1675 and its own separate provision satisfying Section 1677 is signed or initialed by both parties. Does NOT decide the validity of the first payment. -/
def validSubsequentCents (c : Case) : Nat :=
  (c.payments.drop 1).foldl (fun acc p => if subsequentValid c p then acc + p.amountCents else acc) 0

/-- True if every payment after the first is valid as liquidated damages under P01 (true if there are none). -/
def allSubsequentValid (c : Case) : Bool :=
  (c.payments.drop 1).all (fun p => subsequentValid c p)

/-- Helper test payment: fully valid subsequent payment of n cents. -/
def vp (n : Nat) : Payment :=
  { amountCents := n, signedByBuyer := true, signedBySeller := true, satisfiesSection1677 := true }

#guard validSubsequentCents { payments := [vp 500, vp 100, vp 200], totalSatisfiesSection1675 := true } = 300
#guard allSubsequentValid { payments := [vp 500, vp 100, vp 200], totalSatisfiesSection1675 := true }
#guard validSubsequentCents { payments := [vp 500, vp 100, vp 200], totalSatisfiesSection1675 := false } = 0
#guard !allSubsequentValid { payments := [vp 500, vp 100], totalSatisfiesSection1675 := false }
#guard validSubsequentCents { payments := [vp 500], totalSatisfiesSection1675 := true } = 0
#guard allSubsequentValid { payments := [vp 500], totalSatisfiesSection1675 := false }
#guard allSubsequentValid { }
#guard validSubsequentCents { payments := [vp 500, vp 100, { vp 200 with signedBySeller := false }], totalSatisfiesSection1675 := true } = 100
#guard !allSubsequentValid { payments := [vp 500, vp 100, { vp 200 with signedByBuyer := false }], totalSatisfiesSection1675 := true }
#guard validSubsequentCents { payments := [{ amountCents := 500 }, vp 100], totalSatisfiesSection1675 := true } = 100
#guard validSubsequentCents { payments := [vp 500, { vp 100 with satisfiesSection1677 := false }], totalSatisfiesSection1675 := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- two payments, second valid (P01): total ok, separate 1677 provision signed by each party
#guard (validSubsequentCents {payments := [{amountCents := 100}, {amountCents := 200, signedByBuyer := true, signedBySeller := true, satisfiesSection1677 := true}], totalSatisfiesSection1675 := true} == 200)

-- total fails 1675 (P01): condition (1) fails
#guard (validSubsequentCents {payments := [{amountCents := 100}, {amountCents := 200, signedByBuyer := true, signedBySeller := true, satisfiesSection1677 := true}], totalSatisfiesSection1675 := false} == 0)

-- second signed by buyer only (P01): must be signed or initialed by each party
#guard (validSubsequentCents {payments := [{amountCents := 100}, {amountCents := 200, signedByBuyer := true, signedBySeller := false, satisfiesSection1677 := true}], totalSatisfiesSection1675 := true} == 0)

-- second signed by seller only (P01): must be signed by each party
#guard (validSubsequentCents {payments := [{amountCents := 100}, {amountCents := 200, signedByBuyer := false, signedBySeller := true, satisfiesSection1677 := true}], totalSatisfiesSection1675 := true} == 0)

-- second provision fails 1677 (P01): separate provision must satisfy 1677
#guard (validSubsequentCents {payments := [{amountCents := 100}, {amountCents := 200, signedByBuyer := true, signedBySeller := true, satisfiesSection1677 := false}], totalSatisfiesSection1675 := true} == 0)

-- three payments, third invalid (P01): each subsequent payment needs its own provision
#guard (validSubsequentCents {payments := [{amountCents := 100}, {amountCents := 200, signedByBuyer := true, signedBySeller := true, satisfiesSection1677 := true}, {amountCents := 300, signedByBuyer := true}], totalSatisfiesSection1675 := true} == 200)

-- three payments both valid (P01): 200 + 300
#guard (validSubsequentCents {payments := [{amountCents := 100}, {amountCents := 200, signedByBuyer := true, signedBySeller := true, satisfiesSection1677 := true}, {amountCents := 300, signedByBuyer := true, signedBySeller := true, satisfiesSection1677 := true}], totalSatisfiesSection1675 := true} == 500)

-- first payment's own signing irrelevant (P01): first payment is never counted; second lacks its provision
#guard (validSubsequentCents {payments := [{amountCents := 999, signedByBuyer := true, signedBySeller := true, satisfiesSection1677 := true}, {amountCents := 200}], totalSatisfiesSection1675 := true} == 0)

-- single payment (P01): no payment after the first
#guard (validSubsequentCents {payments := [{amountCents := 100}], totalSatisfiesSection1675 := true} == 0)

-- all valid: none after first (P01): true if there are none
#guard (allSubsequentValid {payments := [{amountCents := 100}], totalSatisfiesSection1675 := false} == true)

-- all valid: empty list (P01): no subsequent payments
#guard (allSubsequentValid {payments := []} == true)

-- all valid: second valid (P01): only subsequent payment is valid
#guard (allSubsequentValid {payments := [{amountCents := 100}, {amountCents := 200, signedByBuyer := true, signedBySeller := true, satisfiesSection1677 := true}], totalSatisfiesSection1675 := true} == true)

-- all valid: third invalid (P01): third provision does not satisfy 1677
#guard (allSubsequentValid {payments := [{amountCents := 100}, {amountCents := 200, signedByBuyer := true, signedBySeller := true, satisfiesSection1677 := true}, {amountCents := 300, signedByBuyer := true, signedBySeller := true}], totalSatisfiesSection1675 := true} == false)

-- all valid: total fails (P01): condition (1) fails
#guard (allSubsequentValid {payments := [{amountCents := 100}, {amountCents := 200, signedByBuyer := true, signedBySeller := true, satisfiesSection1677 := true}], totalSatisfiesSection1675 := false} == false)

end CaliforniaLaw.CIV.S1678
