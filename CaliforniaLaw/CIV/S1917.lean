/-!
# Civil Code § 1917

Status: **passed**

## The law

Stats. 1987, Ch. 652, Sec. 1. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** For purposes of this chapter:

**P02** (a) “Contingent deferred interest” means the sum a borrower is obligated to pay to a lender pursuant to the documentation of a shared appreciation loan as a share of (1) the appreciation in the value of the security property (2) rents and profits attributable to the subject property, or (3) both.

**P03** (b) A “shared appreciation loan” means any loan made upon the security of an interest in real property which additionally obligates the borrower to pay to the lender contingent deferred interest pursuant
to the loan documentation. “Shared appreciation loan” does not include any loan made upon the security of an interest in real property containing one to four residential units at least one of which at the time the loan is made is or is to be occupied by the borrower.
-/

/-!
## Choices made where the text is open

- P03: for the exclusion, "one to four residential units" is read as the property having 1 to 4 units (inclusive). A property with 0 residential units, or with mixed residential and commercial use, is not clearly addressed.
- P03: "is or is to be occupied by the borrower" is taken as a single given fact (header field), including the timing "at the time the loan is made".
- A property with 0 residential units marked as borrower-occupied is self-contradictory; left out.
-/

/-!
## Points a checker marked as unclear or missing

- contingent deferred interest (share of appreciation, rents/profits, or both) is a single Bool obligatesContingentDeferredInterest; its three branches are not modeled separately.
- occupancy must be judged 'at the time the loan is made'; the model has no timing field, so later-arising occupancy has to be excluded by the caller.
-/

namespace CaliforniaLaw.CIV.S1917

/-- A loan examined under the definitions in Civil Code 1917 (P01-P03). -/
structure Case where
  /-- The loan is made upon the security of an interest in real property (P03). -/
  securedByRealProperty : Bool := false
  /-- Loan documentation obliges the borrower to pay the lender a sum as a share of appreciation in the security property's value,
  of rents and profits attributable to the property, or both ("contingent deferred interest") (P02-P03). -/
  obligatesContingentDeferredInterest : Bool := false
  /-- Number of residential units in the real property securing the loan (P03). -/
  residentialUnits : Nat := 0
  /-- At least one unit is, or at the time the loan is made is to be, occupied by the borrower (P03). -/
  borrowerOccupiesOrWillOccupyAUnit : Bool := false
  deriving DecidableEq, Repr

/-- True if the loan is a "shared appreciation loan": secured by real property, carries contingent deferred interest,
and is not a loan on property of one to four residential units at least one of which is or will be borrower-occupied (P03). -/
/- (b) "A 'shared appreciation loan' means any loan made upon the security of an interest in real property which additionally obligates the borrower to pay to the lender contingent deferred interest pursuant to the loan documentation. 'Shared appreciation loan' does not include any loan made upon the security of an interest in real property containing one to four residential units at least one of which at the time the loan is made is or is to be occupied by the borrower."
   (a) "Contingent deferred interest" means a share of appreciation, of rents and profits, or both: the header fact obligatesContingentDeferredInterest carries this.
   The exclusion needs both: 1 to 4 units (inclusive) AND borrower occupancy. -/
def isSharedAppreciationLoan (c : Case) : Bool :=
  c.securedByRealProperty && c.obligatesContingentDeferredInterest
    && !(decide (c.residentialUnits ≥ 1) && decide (c.residentialUnits ≤ 4)
         && c.borrowerOccupiesOrWillOccupyAUnit)

#guard isSharedAppreciationLoan { securedByRealProperty := true, obligatesContingentDeferredInterest := true, residentialUnits := 5 } == true
#guard isSharedAppreciationLoan { securedByRealProperty := true, obligatesContingentDeferredInterest := true, residentialUnits := 4, borrowerOccupiesOrWillOccupyAUnit := true } == false
#guard isSharedAppreciationLoan { securedByRealProperty := true, obligatesContingentDeferredInterest := true, residentialUnits := 1, borrowerOccupiesOrWillOccupyAUnit := true } == false
#guard isSharedAppreciationLoan { securedByRealProperty := true, obligatesContingentDeferredInterest := true, residentialUnits := 4, borrowerOccupiesOrWillOccupyAUnit := false } == true
#guard isSharedAppreciationLoan { securedByRealProperty := true, obligatesContingentDeferredInterest := true, residentialUnits := 0, borrowerOccupiesOrWillOccupyAUnit := true } == true
#guard isSharedAppreciationLoan { securedByRealProperty := true, obligatesContingentDeferredInterest := true, residentialUnits := 5, borrowerOccupiesOrWillOccupyAUnit := true } == true
#guard isSharedAppreciationLoan { securedByRealProperty := false, obligatesContingentDeferredInterest := true, residentialUnits := 5 } == false
#guard isSharedAppreciationLoan { securedByRealProperty := true, obligatesContingentDeferredInterest := false, residentialUnits := 5 } == false
#guard isSharedAppreciationLoan {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- commercial property, contingent interest (P02 P03): secured by real property and obligates contingent deferred interest; no residential units so exclusion does not apply
#guard (isSharedAppreciationLoan {securedByRealProperty := true, obligatesContingentDeferredInterest := true, residentialUnits := 0} == true)

-- not secured by real property (P03): must be made upon security of an interest in real property
#guard (isSharedAppreciationLoan {securedByRealProperty := false, obligatesContingentDeferredInterest := true, residentialUnits := 0} == false)

-- no contingent deferred interest (P02 P03): must additionally obligate borrower to pay contingent deferred interest
#guard (isSharedAppreciationLoan {securedByRealProperty := true, obligatesContingentDeferredInterest := false, residentialUnits := 0} == false)

-- neither element (P03): neither secured nor contingent interest
#guard (isSharedAppreciationLoan {} == false)

-- 1 unit, borrower occupied (P03): one to four units with borrower occupancy excluded; lower edge
#guard (isSharedAppreciationLoan {securedByRealProperty := true, obligatesContingentDeferredInterest := true, residentialUnits := 1, borrowerOccupiesOrWillOccupyAUnit := true} == false)

-- 3 units, borrower occupied (P03): within one to four, borrower occupied
#guard (isSharedAppreciationLoan {securedByRealProperty := true, obligatesContingentDeferredInterest := true, residentialUnits := 3, borrowerOccupiesOrWillOccupyAUnit := true} == false)

-- 4 units, borrower occupied (P03): four is at the upper limit of the exclusion
#guard (isSharedAppreciationLoan {securedByRealProperty := true, obligatesContingentDeferredInterest := true, residentialUnits := 4, borrowerOccupiesOrWillOccupyAUnit := true} == false)

-- 5 units, borrower occupied (P03): five units is over four so exclusion does not apply
#guard (isSharedAppreciationLoan {securedByRealProperty := true, obligatesContingentDeferredInterest := true, residentialUnits := 5, borrowerOccupiesOrWillOccupyAUnit := true} == true)

-- 4 units, not borrower occupied (P03): exclusion requires at least one unit occupied by borrower
#guard (isSharedAppreciationLoan {securedByRealProperty := true, obligatesContingentDeferredInterest := true, residentialUnits := 4, borrowerOccupiesOrWillOccupyAUnit := false} == true)

-- 1 unit, not borrower occupied (P03): no borrower occupancy, so not excluded
#guard (isSharedAppreciationLoan {securedByRealProperty := true, obligatesContingentDeferredInterest := true, residentialUnits := 1, borrowerOccupiesOrWillOccupyAUnit := false} == true)

-- 2 units occupied but no contingent interest (P03): fails base definition and is also excluded
#guard (isSharedAppreciationLoan {securedByRealProperty := true, obligatesContingentDeferredInterest := false, residentialUnits := 2, borrowerOccupiesOrWillOccupyAUnit := true} == false)

-- 10 units occupied, not secured (P03): not secured by real property
#guard (isSharedAppreciationLoan {securedByRealProperty := false, obligatesContingentDeferredInterest := true, residentialUnits := 10, borrowerOccupiesOrWillOccupyAUnit := true} == false)

end CaliforniaLaw.CIV.S1917
