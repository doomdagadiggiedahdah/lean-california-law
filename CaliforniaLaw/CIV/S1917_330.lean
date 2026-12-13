/-!
# Civil Code § 1917.330

Status: **passed**

## The law

Stats. 1988, Ch. 1406, Sec. 2. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** Lenders may make shared appreciation loans for seniors pursuant to this chapter for the refinancing of real property improved with one- to four-dwelling units, including structures ancillary to such dwelling units and including attached single-family dwelling units, single-family mobilehome units, residential condominium units, and dwelling units within a planned unit development.

**P02** Shared appreciation loans shall be made to refinance only owner-occupied dwelling units, but in the case of two- to four-unit dwellings financed under this chapter, only one of the units need be owner-occupied.

**P03** A dwelling unit shall be conclusively deemed to be
owner-occupied for purposes of this chapter with respect to initial qualification for participation in the loan program if a borrower certifies in writing to the lender at the time the loan is made that he or she will occupy the property.

**P04** Nothing contained herein shall be deemed or interpreted to restrict a lender from providing a shared appreciation loan based solely upon the value of the real property upon which the borrower’s dwelling is situated, secured only by that real property and not by the improvements thereon.

**P05** In that case, the lender’s actual contingent interest, and any other necessary calculations, shall be based upon the land value alone, not taking into account any improvements thereon.

**P06** This paragraph is declaratory of existing law.
-/

/-!
## Choices made where the text is open

- The written certification is "conclusive" only for "initial qualification"; I treat it as satisfying owner-occupancy for the permission test and model nothing later.
- For a one-unit property I required that unit to be owner-occupied; for two to four units at least one.
- I also required dwellingUnits to be between 1 and 4, matching "one- to four-dwelling units", in addition to the property kind flag.
- P04 (land-only loan) adds no extra condition; a land-only loan still needs qualifying property, refinance and owner-occupancy.
- When the loan is not land-only, the section is silent on the calculation base; I assumed the total value.
- Whether a land-only loan (P04) must still meet the refinance and owner-occupancy requirements.
- Qualifying property with dwellingUnits of 0 or more than 4 (inconsistent with the kind).
-/

/-!
## Points a checker marked as unclear or missing

- P03 makes the certification conclusive only 'with respect to initial qualification'. loanPermitted models whether the loan may be made, so treating certification as sufficient is a fair reading. Owner occupancy after closing is not modeled.
- The section is silent on the calculation base for loans that are not land-only. The code assumes total value, which the section neither supports nor contradicts. For land-only loans the code uses land value, matching P05.
-/

namespace CaliforniaLaw.CIV.S1917_330

/-- Kind of real property securing the loan (P01). -/
inductive PropertyKind where
  /-- Improved with one to four dwelling units, including ancillary structures, attached single-family units, single-family mobilehome units, residential condominium units, or units in a planned unit development (P01). -/
  | qualifying
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a proposed shared appreciation loan for seniors. -/
structure Case where
  /-- Kind of property (P01). -/
  propertyKind : PropertyKind := PropertyKind.other
  /-- Number of dwelling units on the property (P01, P02). -/
  dwellingUnits : Nat := 1
  /-- The loan is to refinance (P01, P02). -/
  isRefinance : Bool := true
  /-- Number of dwelling units actually owner-occupied (P02). -/
  ownerOccupiedUnits : Nat := 0
  /-- At the time the loan is made the borrower certified in writing to the lender that he or she will occupy the property (P03). -/
  borrowerCertifiedWillOccupy : Bool := false
  /-- The loan is based solely on the value of the land, secured only by the land and not the improvements (P04). -/
  landOnlyLoan : Bool := false
  /-- Value of the land alone, in cents (P05). -/
  landValueCents : Nat := 0
  /-- Value of the land with improvements, in cents (P05). -/
  totalValueCents : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: owner-occupancy is satisfied: the borrower's written certification (conclusive for initial qualification, P03),
or at least one unit owner-occupied (enough even for two to four units, P02). -/
def ownerOccupancyOk (c : Case) : Bool :=
  c.borrowerCertifiedWillOccupy || decide (c.ownerOccupiedUnits ≥ 1)

/-- True when the lender may make this loan under the section: qualifying property, a refinance, and owner-occupancy satisfied
(for two to four units one owner-occupied unit suffices; for initial qualification the borrower's written certification is conclusive). Does NOT cover other requirements of the chapter. -/
/- P01: "Lenders may make shared appreciation loans for seniors pursuant to this chapter for the refinancing of real property improved with one- to four-dwelling units ..."
   P02: "Shared appreciation loans shall be made to refinance only owner-occupied dwelling units, but in the case of two- to four-unit dwellings ... only one of the units need be owner-occupied."
   P03: "A dwelling unit shall be conclusively deemed to be owner-occupied ... with respect to initial qualification ... if a borrower certifies in writing to the lender at the time the loan is made that he or she will occupy the property."
   P04: "Nothing contained herein shall be deemed or interpreted to restrict a lender from providing a shared appreciation loan based solely upon the value of the real property ..." (no extra condition) -/
def loanPermitted (c : Case) : Bool :=
  c.propertyKind == PropertyKind.qualifying &&
  decide (1 ≤ c.dwellingUnits ∧ c.dwellingUnits ≤ 4) &&
  c.isRefinance && ownerOccupancyOk c

/-- Value in cents on which the lender's contingent interest and other calculations are based: land value alone for a land-only loan (P05); otherwise the total value (the section is silent, assumed total). -/
/- P05: "the lender's actual contingent interest, and any other necessary calculations, shall be based upon the land value alone, not taking into account any improvements thereon." -/
def calculationBaseCents (c : Case) : Nat :=
  if c.landOnlyLoan then c.landValueCents else c.totalValueCents

#guard loanPermitted { propertyKind := PropertyKind.qualifying, borrowerCertifiedWillOccupy := true } = true
#guard loanPermitted { propertyKind := PropertyKind.qualifying } = false
#guard loanPermitted { propertyKind := PropertyKind.qualifying, ownerOccupiedUnits := 1 } = true
#guard loanPermitted { propertyKind := PropertyKind.qualifying, dwellingUnits := 4, ownerOccupiedUnits := 1 } = true
#guard loanPermitted { propertyKind := PropertyKind.qualifying, dwellingUnits := 4, ownerOccupiedUnits := 0 } = false
#guard loanPermitted { propertyKind := PropertyKind.qualifying, dwellingUnits := 5, ownerOccupiedUnits := 1 } = false
#guard loanPermitted { propertyKind := PropertyKind.qualifying, ownerOccupiedUnits := 1, isRefinance := false } = false
#guard loanPermitted { propertyKind := PropertyKind.other, ownerOccupiedUnits := 1 } = false
#guard loanPermitted { propertyKind := PropertyKind.qualifying, ownerOccupiedUnits := 1, landOnlyLoan := true } = true
#guard calculationBaseCents { landOnlyLoan := true, landValueCents := 100, totalValueCents := 300 } = 100
#guard calculationBaseCents { landOnlyLoan := false, landValueCents := 100, totalValueCents := 300 } = 300

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 1 unit, occupied, refinance (P01 P02): qualifying owner-occupied refinance
#guard (loanPermitted {propertyKind := PropertyKind.qualifying, dwellingUnits := 1, isRefinance := true, ownerOccupiedUnits := 1} == true)

-- 1 unit, not occupied, no certification (P02 P03): only owner-occupied units
#guard (loanPermitted {propertyKind := PropertyKind.qualifying, dwellingUnits := 1, isRefinance := true, ownerOccupiedUnits := 0, borrowerCertifiedWillOccupy := false} == false)

-- 1 unit, certification (P03): written certification conclusive
#guard (loanPermitted {propertyKind := PropertyKind.qualifying, dwellingUnits := 1, isRefinance := true, ownerOccupiedUnits := 0, borrowerCertifiedWillOccupy := true} == true)

-- 2 units, 1 occupied (P02): only one unit need be occupied
#guard (loanPermitted {propertyKind := PropertyKind.qualifying, dwellingUnits := 2, isRefinance := true, ownerOccupiedUnits := 1} == true)

-- 2 units, 2 occupied (P02): occupied
#guard (loanPermitted {propertyKind := PropertyKind.qualifying, dwellingUnits := 2, isRefinance := true, ownerOccupiedUnits := 2} == true)

-- 4 units, 1 occupied (P01 P02): only one of the units need be owner-occupied
#guard (loanPermitted {propertyKind := PropertyKind.qualifying, dwellingUnits := 4, isRefinance := true, ownerOccupiedUnits := 1} == true)

-- 3 units, none occupied, no cert (P02): at least one unit must be owner-occupied
#guard (loanPermitted {propertyKind := PropertyKind.qualifying, dwellingUnits := 3, isRefinance := true, ownerOccupiedUnits := 0, borrowerCertifiedWillOccupy := false} == false)

-- 4 units, certification (P02 P03): certification conclusive
#guard (loanPermitted {propertyKind := PropertyKind.qualifying, dwellingUnits := 4, isRefinance := true, ownerOccupiedUnits := 0, borrowerCertifiedWillOccupy := true} == true)

-- non-qualifying property (P01): property must be improved with 1-4 dwelling units
#guard (loanPermitted {propertyKind := PropertyKind.other, dwellingUnits := 1, isRefinance := true, ownerOccupiedUnits := 1} == false)

-- non-qualifying property with cert (P01 P03): property not qualifying
#guard (loanPermitted {propertyKind := PropertyKind.other, dwellingUnits := 1, isRefinance := true, borrowerCertifiedWillOccupy := true} == false)

-- not a refinance (P01 P02): only for refinancing
#guard (loanPermitted {propertyKind := PropertyKind.qualifying, dwellingUnits := 1, isRefinance := false, ownerOccupiedUnits := 1} == false)

-- not a refinance, cert (P02 P03): only for refinancing
#guard (loanPermitted {propertyKind := PropertyKind.qualifying, dwellingUnits := 2, isRefinance := false, borrowerCertifiedWillOccupy := true} == false)

-- land-only base (P04 P05): land value alone
#guard (calculationBaseCents {landOnlyLoan := true, landValueCents := 5000000, totalValueCents := 20000000} == 5000000)

-- ordinary loan base (P05): total value (header default)
#guard (calculationBaseCents {landOnlyLoan := false, landValueCents := 5000000, totalValueCents := 20000000} == 20000000)

-- land-only, land 0 (P05): improvements not taken into account
#guard (calculationBaseCents {landOnlyLoan := true, landValueCents := 0, totalValueCents := 100} == 0)

end CaliforniaLaw.CIV.S1917_330
