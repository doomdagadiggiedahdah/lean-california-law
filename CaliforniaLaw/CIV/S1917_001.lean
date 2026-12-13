/-!
# Civil Code § 1917.001

Status: **passed**

## The law

Stats. 1987, Ch. 652, Sec. 1. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** The relationship of the borrower and the lender in a shared appreciation loan transaction is that of debtor and creditor and shall not be, or be construed to be, a joint venture, equity venture, partnership, or other relationship.
-/

/-!
## Choices made where the text is open

- "Shared appreciation loan transaction" is not defined in this section; it is taken as a given fact.
-/

namespace CaliforniaLaw.CIV.S1917_001

/-- Legal relationship between borrower and lender. -/
inductive Relationship where
  /-- Debtor and creditor only (P01). -/
  | debtorCreditorOnly
  /-- The section does not decide the relationship. -/
  | notDecidedBySection
  deriving DecidableEq, Repr

/-- Facts about a transaction (CIV 1917.001). -/
structure Case where
  /-- True if the transaction is a shared appreciation loan transaction (P01). -/
  sharedAppreciationLoan : Bool := false
  deriving DecidableEq, Repr

/-- The borrower-lender relationship fixed by this section: debtor and creditor only (not joint venture, equity venture, partnership, etc.) for a shared appreciation loan; otherwise not decided. -/
-- "The relationship of the borrower and the lender in a shared appreciation loan transaction is
-- that of debtor and creditor and shall not be, or be construed to be, a joint venture, equity
-- venture, partnership, or other relationship."
def relationship (c : Case) : Relationship :=
  if c.sharedAppreciationLoan then Relationship.debtorCreditorOnly
  else Relationship.notDecidedBySection

#guard relationship { sharedAppreciationLoan := true } == Relationship.debtorCreditorOnly
#guard relationship { sharedAppreciationLoan := false } == Relationship.notDecidedBySection
#guard relationship {} == Relationship.notDecidedBySection
#guard relationship { sharedAppreciationLoan := true } != Relationship.notDecidedBySection
#guard relationship {} != Relationship.debtorCreditorOnly
#guard relationship { sharedAppreciationLoan := true } == relationship { sharedAppreciationLoan := true }
#guard relationship { sharedAppreciationLoan := false } == relationship {}
#guard relationship { sharedAppreciationLoan := true } != relationship {}

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- shared appreciation loan (P01): debtor and creditor
#guard (decide (relationship {sharedAppreciationLoan := true} = Relationship.debtorCreditorOnly))

-- shared appreciation loan not undecided (P01): section decides it
#guard (decide (relationship {sharedAppreciationLoan := true} ≠ Relationship.notDecidedBySection))

-- shared appreciation loan via == (P01): debtor and creditor, not joint venture
#guard (relationship {sharedAppreciationLoan := true} == Relationship.debtorCreditorOnly)

-- shared appreciation loan not partnership (not undecided via ==) (P01): relationship is fixed
#guard ((relationship {sharedAppreciationLoan := true} == Relationship.notDecidedBySection) == false)

-- other loan (P01): section only covers shared appreciation loans
#guard (decide (relationship {sharedAppreciationLoan := false} = Relationship.notDecidedBySection))

-- default case (P01): default is not a shared appreciation loan
#guard (decide (relationship {} = Relationship.notDecidedBySection))

-- other loan not debtor-creditor by this section (P01): section silent
#guard (decide (relationship {sharedAppreciationLoan := false} ≠ Relationship.debtorCreditorOnly))

-- other loan via == (P01): section silent
#guard (relationship {sharedAppreciationLoan := false} == Relationship.notDecidedBySection)

-- default via == (P01): section silent
#guard ((relationship {} == Relationship.debtorCreditorOnly) == false)

-- the two cases differ (P01): only shared appreciation loans are fixed
#guard (decide (relationship {sharedAppreciationLoan := true} ≠ relationship {sharedAppreciationLoan := false}))

-- explicit structure true (P01): debtor and creditor
#guard (decide (relationship (⟨true⟩ : Case) = Relationship.debtorCreditorOnly))

-- explicit structure false (P01): not decided
#guard (decide (relationship (⟨false⟩ : Case) = Relationship.notDecidedBySection))

end CaliforniaLaw.CIV.S1917_001
