/-!
# Civil Code § 1917.614

Status: **passed**

## The law

Stats. 1984, Ch. 1701, Sec. 1. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** The lien of a deed of trust securing a shared appreciation loan for seniors shall include and secure the total loan obligation of the shared appreciation loan for seniors.
-/

/-!
## Choices made where the text is open

- The section does not define "total loan obligation". I take it as principal + interest + shared appreciation + other obligation, as the header lists. A person should confirm what counts (fees, advances).
-/

/-!
## Points a checker marked as unclear or missing

- Whether the instrument is a deed of trust, as opposed to another security, is folded into the single flag.
-/

namespace CaliforniaLaw.CIV.S1917_614

/-- One deed of trust (CIV 1917.614). All money in cents. -/
structure Case where
  /-- P01: the deed of trust secures a shared appreciation loan for seniors. -/
  securesSeniorSharedAppreciationLoan : Bool := false
  /-- P01: principal of the loan, in cents. -/
  principalCents : Nat := 0
  /-- P01: interest owed on the loan, in cents. -/
  interestCents : Nat := 0
  /-- P01: shared appreciation amount owed under the loan, in cents. -/
  sharedAppreciationCents : Nat := 0
  /-- P01: any other amounts that are part of the total loan obligation, in cents. -/
  otherObligationCents : Nat := 0
  deriving DecidableEq, Repr

/-- Amount in cents secured by the deed of trust's lien: none if the section does not apply;
    otherwise the total loan obligation (principal, interest, shared appreciation and other
    obligation). Does NOT cover priority of the lien. -/
-- "The lien of a deed of trust securing a shared appreciation loan for seniors shall include
-- and secure the total loan obligation of the shared appreciation loan for seniors."
def securedAmount (c : Case) : Option Nat :=
  if c.securesSeniorSharedAppreciationLoan then
    some (c.principalCents + c.interestCents + c.sharedAppreciationCents + c.otherObligationCents)
  else
    none

#guard securedAmount {} = none
#guard securedAmount { principalCents := 100 } = none
#guard securedAmount { securesSeniorSharedAppreciationLoan := true } = some 0
#guard securedAmount { securesSeniorSharedAppreciationLoan := true, principalCents := 100 } = some 100
#guard securedAmount { securesSeniorSharedAppreciationLoan := true, principalCents := 100, interestCents := 10, sharedAppreciationCents := 5, otherObligationCents := 1 } = some 116
#guard securedAmount { securesSeniorSharedAppreciationLoan := true, sharedAppreciationCents := 7 } = some 7
#guard securedAmount { securesSeniorSharedAppreciationLoan := true, interestCents := 3 } = some 3
#guard securedAmount { securesSeniorSharedAppreciationLoan := true, otherObligationCents := 9 } = some 9

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all components (P01): 10000000+250000+1500000+5000 = 11755000
#guard (securedAmount {securesSeniorSharedAppreciationLoan := true, principalCents := 10000000, interestCents := 250000, sharedAppreciationCents := 1500000, otherObligationCents := 5000} == some 11755000)

-- not a senior shared appreciation loan (P01): section does not apply
#guard (securedAmount {securesSeniorSharedAppreciationLoan := false, principalCents := 10000000, interestCents := 250000} == (none : Option Nat))

-- principal only (P01): total is principal
#guard (securedAmount {securesSeniorSharedAppreciationLoan := true, principalCents := 5000000} == some 5000000)

-- interest only (P01): interest is part of total obligation
#guard (securedAmount {securesSeniorSharedAppreciationLoan := true, interestCents := 1234} == some 1234)

-- shared appreciation only (P01): shared appreciation is part of total
#guard (securedAmount {securesSeniorSharedAppreciationLoan := true, sharedAppreciationCents := 98765} == some 98765)

-- other obligation only (P01): other obligation is part of total
#guard (securedAmount {securesSeniorSharedAppreciationLoan := true, otherObligationCents := 42} == some 42)

-- all zero, applies (P01): total of zero
#guard (securedAmount {securesSeniorSharedAppreciationLoan := true} == some 0)

-- defaults, not applicable (P01): not a senior shared appreciation loan
#guard (securedAmount {} == (none : Option Nat))

-- principal plus appreciation (P01): 20000000 + 3000000
#guard (securedAmount {securesSeniorSharedAppreciationLoan := true, principalCents := 20000000, sharedAppreciationCents := 3000000} == some 23000000)

-- principal plus interest (P01): 100 + 1
#guard (securedAmount {securesSeniorSharedAppreciationLoan := true, principalCents := 100, interestCents := 1} == some 101)

-- not applicable, all components (P01): section does not apply
#guard (securedAmount {securesSeniorSharedAppreciationLoan := false, principalCents := 1, interestCents := 2, sharedAppreciationCents := 3, otherObligationCents := 4} == (none : Option Nat))

-- small all components (P01): 1+2+3+4 = 10
#guard (securedAmount {securesSeniorSharedAppreciationLoan := true, principalCents := 1, interestCents := 2, sharedAppreciationCents := 3, otherObligationCents := 4} == some 10)

-- interest plus other (P01): 999 + 1
#guard (securedAmount {securesSeniorSharedAppreciationLoan := true, interestCents := 999, otherObligationCents := 1} == some 1000)

end CaliforniaLaw.CIV.S1917_614
