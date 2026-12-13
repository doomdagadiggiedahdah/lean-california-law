/-!
# Code of Civil Procedure § 1174.21

Status: **passed**

## The law

Stats. 2003, Ch. 109, Sec. 2 (AB 647, 2003-04 session). In force from 2004-01-01.

**P01** A landlord who institutes an unlawful detainer proceeding based upon a tenant’s nonpayment of rent, and who is liable for a violation of Section 1942.4 of the Civil Code, shall be liable to the tenant or lessee for reasonable attorneys’ fees and costs of the suit, in an amount to be fixed by the court.
-/

/-!
## Choices made where the text is open

- Reading chosen: the 1942.4 violation need not be tied to the same tenant or unit as the proceeding. The text does not link them.
- The amount of fees and costs is fixed by the court and is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- whether the landlord is liable under Civil Code 1942.4 is decided outside this section and is taken as an input fact.
-/

namespace CaliforniaLaw.CCP.S1174_21

/-- Facts about one unlawful detainer proceeding. -/
structure Case where
  /-- The landlord instituted an unlawful detainer proceeding (P01). -/
  landlordInstitutedUnlawfulDetainer : Bool := false
  /-- The proceeding is based upon the tenant's nonpayment of rent (P01). -/
  basedOnNonpaymentOfRent : Bool := false
  /-- The landlord is liable for a violation of Civil Code 1942.4. Decided under that section (P01). -/
  liableUnderCivil1942_4 : Bool := false
  deriving DecidableEq, Repr

/-- Whether the landlord is liable to the tenant for reasonable attorneys' fees and costs of the suit (P01).
Does NOT give the amount, which the court fixes. -/
/- "A landlord who institutes an unlawful detainer proceeding based upon a tenant's nonpayment of rent, and who is liable for a violation of
   Section 1942.4 of the Civil Code, shall be liable to the tenant or lessee for reasonable attorneys' fees and costs of the suit, in an amount to be fixed by the court."
   All three conditions are required. -/
def landlordLiableForFees (c : Case) : Bool :=
  c.landlordInstitutedUnlawfulDetainer && c.basedOnNonpaymentOfRent && c.liableUnderCivil1942_4

#guard landlordLiableForFees { landlordInstitutedUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, liableUnderCivil1942_4 := true } = true
#guard landlordLiableForFees { landlordInstitutedUnlawfulDetainer := true, basedOnNonpaymentOfRent := true } = false
#guard landlordLiableForFees { landlordInstitutedUnlawfulDetainer := true, liableUnderCivil1942_4 := true } = false
#guard landlordLiableForFees { basedOnNonpaymentOfRent := true, liableUnderCivil1942_4 := true } = false
#guard landlordLiableForFees { } = false
#guard landlordLiableForFees { landlordInstitutedUnlawfulDetainer := true } = false
#guard landlordLiableForFees { basedOnNonpaymentOfRent := true } = false
#guard landlordLiableForFees { liableUnderCivil1942_4 := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all three conditions met (P01): landlord brought UD for nonpayment and is liable under 1942.4
#guard (landlordLiableForFees {landlordInstitutedUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, liableUnderCivil1942_4 := true} == true)

-- not liable under 1942.4 (P01): liability under 1942.4 is required
#guard (landlordLiableForFees {landlordInstitutedUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, liableUnderCivil1942_4 := false} == false)

-- UD not based on nonpayment (P01): proceeding must be based on nonpayment of rent
#guard (landlordLiableForFees {landlordInstitutedUnlawfulDetainer := true, basedOnNonpaymentOfRent := false, liableUnderCivil1942_4 := true} == false)

-- no UD instituted (P01): landlord must institute an unlawful detainer
#guard (landlordLiableForFees {landlordInstitutedUnlawfulDetainer := false, basedOnNonpaymentOfRent := true, liableUnderCivil1942_4 := true} == false)

-- only UD instituted (P01): missing nonpayment basis and 1942.4 liability
#guard (landlordLiableForFees {landlordInstitutedUnlawfulDetainer := true} == false)

-- only nonpayment basis (P01): missing UD and 1942.4 liability
#guard (landlordLiableForFees {basedOnNonpaymentOfRent := true} == false)

-- only 1942.4 liability (P01): 1942.4 liability alone without a UD for nonpayment is not enough
#guard (landlordLiableForFees {liableUnderCivil1942_4 := true} == false)

-- nothing (P01): no conditions met
#guard (landlordLiableForFees {} == false)

-- all met, decide form (P01): all conditions met
#guard (decide (landlordLiableForFees {landlordInstitutedUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, liableUnderCivil1942_4 := true} = true))

-- UD and nonpayment but no 1942.4, negated (P01): 1942.4 liability is required
#guard (!(landlordLiableForFees {landlordInstitutedUnlawfulDetainer := true, basedOnNonpaymentOfRent := true}))

-- nonpayment and 1942.4 but no UD, decide form (P01): landlord must have instituted the UD
#guard (decide (landlordLiableForFees {basedOnNonpaymentOfRent := true, liableUnderCivil1942_4 := true} = false))

-- UD and 1942.4 but not nonpayment, negated (P01): UD must be based on nonpayment of rent
#guard (!(landlordLiableForFees {landlordInstitutedUnlawfulDetainer := true, liableUnderCivil1942_4 := true}))

end CaliforniaLaw.CCP.S1174_21
