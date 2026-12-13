/-!
# Civil Code § 1917.616

Status: **passed**

## The law

Stats. 1984, Ch. 1701, Sec. 1. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** A shared appreciation loan for seniors which bears a fixed interest rate complying with the usury provisions of Article XV of the California Constitution shall not be deemed to become usurious by reason of the payment of actual contingent interest pursuant to this chapter; provided, however, that in no event may the amount of actual contingent interest received by the lender, plus the stated interest received by the lender, result in an annual percentage rate in excess of 1.5 times the applicable usury rate calculated pursuant to Article XV of the California Constitution, when all of such interest is applied over the actual term of the
loan.
-/

/-!
## Choices made where the text is open

- Is the 1.5x cap a condition of the protection (loan loses protection if exceeded) or only a separate ceiling on what the lender may receive? I treated exceeding the cap as losing protection, as the header describes.
- Rounding of 1.5 times the usury rate: header says round down; the statute is silent.
- The effective date of the section is only known to the year range 1984-1986; not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- The cap is computed as floor(usury*3/2) in whole basis points; because combinedAprBasisPoints is also a whole number, 'not in excess of 1.5x' gives the same result for every integer input (e.g. usury 1001: 1501 allowed, 1502 not).
- APRs that fall between whole basis points cannot be entered; this could only matter at the exact cap boundary.
-/

namespace CaliforniaLaw.CIV.S1917_616

/-- Facts about a shared appreciation loan for seniors (CIV 1917.616). -/
structure Case where
  /-- The loan is a shared appreciation loan for seniors under this chapter (P01). -/
  isSharedAppreciationLoanForSeniors : Bool := false
  /-- The loan bears a fixed interest rate that complies with the usury provisions of Article XV of the California Constitution (P01). -/
  fixedRateCompliesWithUsury : Bool := false
  /-- Applicable usury rate calculated under Article XV, as an annual percentage in basis points (1% = 100) (P01). -/
  usuryRateBasisPoints : Nat := 0
  /-- Annual percentage rate, in basis points, produced by the stated interest plus actual contingent interest received by the lender, with all of that interest applied over the actual term of the loan (P01). -/
  combinedAprBasisPoints : Nat := 0
  deriving DecidableEq, Repr

/-- Highest allowed combined annual percentage rate in basis points: 1.5 times the applicable usury rate, i.e. usuryRateBasisPoints * 3 / 2 rounded down (P01). -/
-- "in no event may the amount of actual contingent interest received by the lender, plus the stated interest
--   received by the lender, result in an annual percentage rate in excess of 1.5 times the applicable usury rate"
def max_combined_apr_basis_points (c : Case) : Nat :=
  c.usuryRateBasisPoints * 3 / 2

/-- 1 if the loan is NOT deemed usurious by reason of paying actual contingent interest, else 0. Requires a shared appreciation loan for seniors with a compliant fixed rate and combined APR not above the cap (P01).
Does NOT cover whether the loan is usurious for other reasons. -/
-- "A shared appreciation loan for seniors which bears a fixed interest rate complying with the usury provisions
--   ... shall not be deemed to become usurious by reason of the payment of actual contingent interest ...;
--   provided, however, that in no event may [the combined rate] ... exceed 1.5 times the applicable usury rate"
-- Reading: exactly at the cap is allowed ("in excess of" means strictly above).
def protected_from_usury (c : Case) : Nat :=
  if c.isSharedAppreciationLoanForSeniors && c.fixedRateCompliesWithUsury
      && decide (c.combinedAprBasisPoints ≤ max_combined_apr_basis_points c) then 1 else 0

-- Tests
#guard max_combined_apr_basis_points ({ usuryRateBasisPoints := 1000 } : Case) = 1500
#guard max_combined_apr_basis_points ({ usuryRateBasisPoints := 1001 } : Case) = 1501
#guard max_combined_apr_basis_points ({ usuryRateBasisPoints := 0 } : Case) = 0
#guard protected_from_usury ({ isSharedAppreciationLoanForSeniors := true, fixedRateCompliesWithUsury := true, usuryRateBasisPoints := 1000, combinedAprBasisPoints := 1500 } : Case) = 1
#guard protected_from_usury ({ isSharedAppreciationLoanForSeniors := true, fixedRateCompliesWithUsury := true, usuryRateBasisPoints := 1000, combinedAprBasisPoints := 1501 } : Case) = 0
#guard protected_from_usury ({ isSharedAppreciationLoanForSeniors := true, fixedRateCompliesWithUsury := true, usuryRateBasisPoints := 1000, combinedAprBasisPoints := 1499 } : Case) = 1
#guard protected_from_usury ({ isSharedAppreciationLoanForSeniors := false, fixedRateCompliesWithUsury := true, usuryRateBasisPoints := 1000, combinedAprBasisPoints := 100 } : Case) = 0
#guard protected_from_usury ({ isSharedAppreciationLoanForSeniors := true, fixedRateCompliesWithUsury := false, usuryRateBasisPoints := 1000, combinedAprBasisPoints := 100 } : Case) = 0
#guard protected_from_usury ({ isSharedAppreciationLoanForSeniors := true, fixedRateCompliesWithUsury := true, usuryRateBasisPoints := 1001, combinedAprBasisPoints := 1501 } : Case) = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- cap of 10 percent (P01): 1.5 x 1000
#guard (max_combined_apr_basis_points {usuryRateBasisPoints := 1000} == 1500)

-- cap odd rate (P01): 3003/2 rounded down
#guard (max_combined_apr_basis_points {usuryRateBasisPoints := 1001} == 1501)

-- cap zero (P01): 0
#guard (max_combined_apr_basis_points {} == 0)

-- cap 8 percent (P01): 1.5 x 800
#guard (max_combined_apr_basis_points {usuryRateBasisPoints := 800} == 1200)

-- at cap (P01): not in excess
#guard (protected_from_usury {isSharedAppreciationLoanForSeniors := true, fixedRateCompliesWithUsury := true, usuryRateBasisPoints := 1000, combinedAprBasisPoints := 1500} == 1)

-- one over cap (P01): in excess of 1.5 times
#guard (protected_from_usury {isSharedAppreciationLoanForSeniors := true, fixedRateCompliesWithUsury := true, usuryRateBasisPoints := 1000, combinedAprBasisPoints := 1501} == 0)

-- one under cap (P01): under
#guard (protected_from_usury {isSharedAppreciationLoanForSeniors := true, fixedRateCompliesWithUsury := true, usuryRateBasisPoints := 1000, combinedAprBasisPoints := 1499} == 1)

-- odd rate, 1501 (P01): 1501 below 1501.5
#guard (protected_from_usury {isSharedAppreciationLoanForSeniors := true, fixedRateCompliesWithUsury := true, usuryRateBasisPoints := 1001, combinedAprBasisPoints := 1501} == 1)

-- odd rate, 1502 (P01): 1502 above 1501.5
#guard (protected_from_usury {isSharedAppreciationLoanForSeniors := true, fixedRateCompliesWithUsury := true, usuryRateBasisPoints := 1001, combinedAprBasisPoints := 1502} == 0)

-- not a SAL for seniors (P01): only such loans
#guard (protected_from_usury {isSharedAppreciationLoanForSeniors := false, fixedRateCompliesWithUsury := true, usuryRateBasisPoints := 1000, combinedAprBasisPoints := 1200} == 0)

-- fixed rate not compliant (P01): fixed rate must comply
#guard (protected_from_usury {isSharedAppreciationLoanForSeniors := true, fixedRateCompliesWithUsury := false, usuryRateBasisPoints := 1000, combinedAprBasisPoints := 1200} == 0)

-- well under cap (P01): 900 below 1200
#guard (protected_from_usury {isSharedAppreciationLoanForSeniors := true, fixedRateCompliesWithUsury := true, usuryRateBasisPoints := 800, combinedAprBasisPoints := 900} == 1)

end CaliforniaLaw.CIV.S1917_616
