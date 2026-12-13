/-!
# Civil Code § 3318

Status: **passed with doubts**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** The detriment caused by the breach of a warranty of an agent’s authority, is deemed to be the amount which could have been recovered and collected from his principal if the warranty had been complied with, and the reasonable expenses of legal proceedings taken, in good faith, to enforce the act of the agent against his principal.
-/

/-!
## Doubts

- The section counts the reasonable expenses of good-faith proceedings, which is an amount. The facts use one total expense figure and a single yes/no expensesReasonable flag, so a claim with partly reasonable expenses can't be expressed. It comes out as all of the expenses or none of them. Readers would also set the flag differently when only some of the fees are excessive. For example: A third party sues the principal in good faith to enforce the contract the agent signed, spends $10,000 on legal fees, and the court finds $6,000 of that reasonable. The section allows $6,000 of expenses. The facts can only give $10,000 (flag true) or $0 (flag false).
-/

/-!
## Choices made where the text is open

- "in good faith" is read as attaching to the legal proceedings (so expenses count only if the proceedings were in good faith); the recoverable amount does not depend on good faith.
-/

namespace CaliforniaLaw.CIV.S3318

/-- Facts about breach of a warranty of an agent's authority, Civil Code 3318. -/
structure Case where
  /-- Amount, in cents, that could have been recovered AND collected from the principal had the warranty of authority been complied with (P01). -/
  recoverableFromPrincipalCents : Nat := 0
  /-- The legal proceedings to enforce the agent's act against the principal were taken in good faith (P01). -/
  proceedingsInGoodFaith : Bool := false
  /-- The part, in cents, of the expenses of those legal proceedings that is reasonable (excluding any unreasonable part) (P01). -/
  reasonableLegalExpensesCents : Nat := 0
  deriving DecidableEq, Repr

/-- The detriment in cents deemed caused by the breach: the amount recoverable and collectable from the principal plus the reasonable expenses of good-faith legal proceedings to enforce the act against the principal (P01); expenses count only if the proceedings were in good faith. It does NOT cover other damages or interest. -/
-- P01: "the amount which could have been recovered and collected from his principal if the warranty had been complied with, and the reasonable expenses of legal proceedings taken, in good faith, to enforce the act of the agent against his principal."
def detrimentCents (c : Case) : Nat :=
  c.recoverableFromPrincipalCents
    + (if c.proceedingsInGoodFaith then c.reasonableLegalExpensesCents else 0)

#guard detrimentCents {} = 0
#guard detrimentCents { recoverableFromPrincipalCents := 100 } = 100
#guard detrimentCents { recoverableFromPrincipalCents := 100, reasonableLegalExpensesCents := 50 } = 100
#guard detrimentCents { recoverableFromPrincipalCents := 100, proceedingsInGoodFaith := true, reasonableLegalExpensesCents := 50 } = 150
#guard detrimentCents { proceedingsInGoodFaith := true, reasonableLegalExpensesCents := 1 } = 1
#guard detrimentCents { recoverableFromPrincipalCents := 0, proceedingsInGoodFaith := true, reasonableLegalExpensesCents := 0 } = 0
#guard detrimentCents { recoverableFromPrincipalCents := 99, proceedingsInGoodFaith := true, reasonableLegalExpensesCents := 1 } = 100
#guard detrimentCents { recoverableFromPrincipalCents := 1, reasonableLegalExpensesCents := 999 } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- amount plus good-faith expenses (P01): sum of both
#guard (detrimentCents {recoverableFromPrincipalCents := 100000, proceedingsInGoodFaith := true, reasonableLegalExpensesCents := 5000} == 105000)

-- bad-faith proceedings (P01): expenses only for good faith
#guard (detrimentCents {recoverableFromPrincipalCents := 100000, proceedingsInGoodFaith := false, reasonableLegalExpensesCents := 5000} == 100000)

-- nothing recoverable, good faith (P01): expenses only
#guard (detrimentCents {recoverableFromPrincipalCents := 0, proceedingsInGoodFaith := true, reasonableLegalExpensesCents := 5000} == 5000)

-- nothing recoverable, bad faith (P01): no amount, no expenses
#guard (detrimentCents {recoverableFromPrincipalCents := 0, proceedingsInGoodFaith := false, reasonableLegalExpensesCents := 5000} == 0)

-- all zero (P01): nothing
#guard (detrimentCents {} == 0)

-- one cent recoverable (P01): amount only
#guard (detrimentCents {recoverableFromPrincipalCents := 1, proceedingsInGoodFaith := true, reasonableLegalExpensesCents := 0} == 1)

-- one cent expense (P01): 250000 + 1
#guard (detrimentCents {recoverableFromPrincipalCents := 250000, proceedingsInGoodFaith := true, reasonableLegalExpensesCents := 1} == 250001)

-- good faith zero expense (P01): nothing to add
#guard (detrimentCents {recoverableFromPrincipalCents := 0, proceedingsInGoodFaith := true, reasonableLegalExpensesCents := 0} == 0)

-- bad faith large expenses (P01): expenses excluded
#guard (detrimentCents {recoverableFromPrincipalCents := 12345, proceedingsInGoodFaith := false, reasonableLegalExpensesCents := 99999} == 12345)

-- expense only one cent (P01): expense counts
#guard (detrimentCents {recoverableFromPrincipalCents := 0, proceedingsInGoodFaith := true, reasonableLegalExpensesCents := 1} == 1)

-- large amounts (P01): 1000000000 + 2500000
#guard (detrimentCents {recoverableFromPrincipalCents := 1000000000, proceedingsInGoodFaith := true, reasonableLegalExpensesCents := 2500000} == 1002500000)

-- equal parts (P01): 50 + 50
#guard (detrimentCents {recoverableFromPrincipalCents := 50, proceedingsInGoodFaith := true, reasonableLegalExpensesCents := 50} == 100)

end CaliforniaLaw.CIV.S3318
