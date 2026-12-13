/-!
# Civil Code § 1917.003

Status: **passed**

## The law

Stats. 1989, Ch. 1416, Sec. 5 (AB 157, 1989-90 session). In force from 1990-01-01.

**P01** The lien or liens of a deed or deeds of trust securing a shared appreciation loan shall include and secure the principal amount of the shared appreciation loan, and all interest, whether accrued or to be accrued, including all amounts of contingent deferred interest.
-/

/-!
## Choices made where the text is open

- Does "including all amounts of contingent deferred interest" add to the interest (modelled: all added) or only clarify what "all interest" already covers? Adding is the same unless a caller double counts it in the other interest fields.
- Fees and costs (otherAmountsCents) are not secured by this section; whether other law secures them is outside this section.
-/

/-!
## Points a checker marked as unclear or missing

- returning 0 for a non-shared-appreciation loan means 'this section secures nothing', not that the lien secures nothing under other law.
-/

namespace CaliforniaLaw.CIV.S1917_003

/-- A deed of trust securing a shared appreciation loan (P01). -/
structure Case where
  /-- The loan is a shared appreciation loan secured by the deed or deeds of trust (P01). -/
  isSharedAppreciationLoan : Bool := true
  /-- Principal amount of the loan, in cents (P01). -/
  principalCents : Nat := 0
  /-- Interest already accrued, in cents (P01). -/
  accruedInterestCents : Nat := 0
  /-- Interest to be accrued in the future, in cents (P01). -/
  futureInterestCents : Nat := 0
  /-- Contingent deferred interest, in cents (P01). -/
  contingentDeferredInterestCents : Nat := 0
  /-- Any other amount (fees, costs), in cents; not stated as secured by this section. -/
  otherAmountsCents : Nat := 0
  deriving DecidableEq, Repr

/-- Total amount in cents that the lien secures under this section: principal plus all interest, accrued or to be
accrued, including contingent deferred interest. Does not cover other amounts. 0 if not a shared appreciation loan. -/
/- P01: "The lien or liens of a deed or deeds of trust securing a shared appreciation loan shall
   include and secure the principal amount of the shared appreciation loan, and all interest, whether
   accrued or to be accrued, including all amounts of contingent deferred interest."
   otherAmountsCents is not included. -/
def securedAmountCents (c : Case) : Nat :=
  if c.isSharedAppreciationLoan then
    c.principalCents + c.accruedInterestCents + c.futureInterestCents + c.contingentDeferredInterestCents
  else 0

#guard securedAmountCents ({ principalCents := 100000 } : Case) = 100000
#guard securedAmountCents ({ principalCents := 100000, accruedInterestCents := 500 } : Case) = 100500
#guard securedAmountCents ({ principalCents := 100000, futureInterestCents := 700 } : Case) = 100700
#guard securedAmountCents ({ principalCents := 100000, contingentDeferredInterestCents := 2000 } : Case) = 102000
#guard securedAmountCents ({ principalCents := 100000, accruedInterestCents := 1, futureInterestCents := 2, contingentDeferredInterestCents := 3 } : Case) = 100006
#guard securedAmountCents ({ principalCents := 100000, otherAmountsCents := 999 } : Case) = 100000
#guard securedAmountCents ({ isSharedAppreciationLoan := false, principalCents := 100000 } : Case) = 0
#guard securedAmountCents ({} : Case) = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- principal only (P01): principal secured
#guard (securedAmountCents {principalCents := 1000000} == 1000000)

-- principal plus accrued (P01): accrued interest secured
#guard (securedAmountCents {principalCents := 1000000, accruedInterestCents := 5000} == 1005000)

-- future interest (P01): interest to be accrued secured
#guard (securedAmountCents {principalCents := 1000000, futureInterestCents := 20000} == 1020000)

-- contingent deferred interest (P01): contingent deferred interest secured
#guard (securedAmountCents {principalCents := 1000000, contingentDeferredInterestCents := 300000} == 1300000)

-- all four components (P01): 100+20+3+4000=4123
#guard (securedAmountCents {principalCents := 100, accruedInterestCents := 20, futureInterestCents := 3, contingentDeferredInterestCents := 4000} == 4123)

-- other amounts excluded (P01): other amounts not secured by this section
#guard (securedAmountCents {principalCents := 100, accruedInterestCents := 20, futureInterestCents := 3, contingentDeferredInterestCents := 4000, otherAmountsCents := 99999} == 4123)

-- only other amounts (P01): fees not covered
#guard (securedAmountCents {otherAmountsCents := 5000} == 0)

-- all zero (P01): nothing to secure
#guard (securedAmountCents {} == 0)

-- not a shared appreciation loan (P01): section only covers shared appreciation loans
#guard (securedAmountCents {isSharedAppreciationLoan := false, principalCents := 1000000, accruedInterestCents := 5000} == 0)

-- not SAL with contingent interest (P01): section does not apply
#guard (securedAmountCents {isSharedAppreciationLoan := false, contingentDeferredInterestCents := 7000} == 0)

-- interest only, no principal (P01): 1+2+3=6
#guard (securedAmountCents {accruedInterestCents := 1, futureInterestCents := 2, contingentDeferredInterestCents := 3} == 6)

-- large sum (P01): 50,000,000+1,250,000+3,750,000+10,000,000=65,000,000
#guard (securedAmountCents {principalCents := 50000000, accruedInterestCents := 1250000, futureInterestCents := 3750000, contingentDeferredInterestCents := 10000000} == 65000000)

end CaliforniaLaw.CIV.S1917_003
