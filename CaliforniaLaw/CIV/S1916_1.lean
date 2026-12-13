/-!
# Civil Code § 1916.1

Status: **passed**

## The law

Stats. 2024, Ch. 601, Sec. 1 (SB 1146, 2023-24 session). In force from 2025-01-01.

**P01** The restrictions upon rates of interest contained in Section 1 of Article XV of the California Constitution shall not apply to any loan, or any forbearance, extension, or modification of a loan, made or arranged by any person licensed as a real estate broker by the State of California, and secured, directly or collaterally, in whole or in part by liens on real property.

**P02** For purposes of this section, a loan, or forbearance, extension, or modification of a loan, is arranged by a person licensed as a real estate broker when a broker (1) acts for compensation or in expectation of compensation for soliciting, negotiating, or arranging the loan, or forbearance, extension, or modification of the loan, for another, (2) acts for
compensation or in expectation of compensation for selling, buying, leasing, exchanging, or negotiating the sale, purchase, lease, or exchange of real property or a business for another and (A) arranges a loan to pay all or any portion of the purchase price of, or of an improvement to, that property or business or (B) arranges a forbearance, extension, modification, or refinancing of any loan in connection with that sale, purchase, lease, exchange of, or an improvement to, real property or a business, or (3) arranges or negotiates for another a forbearance, extension, modification, or refinancing of any loan secured by real property in connection with a past transaction in which a broker had acted for compensation or in expectation of compensation for selling, buying, leasing, exchanging, or negotiating the sale, purchase, lease, or exchange of real property or a business.

**P03** The term “made or
arranged” includes any loan, or any forbearance, extension, or modification of a loan, made by a person licensed as a real estate broker as a principal or as an agent for others, and whether or not the person is acting within the course and scope of such license.
-/

/-!
## Choices made where the text is open

- The real-property-lien security requirement is read as applying to both loans made and loans arranged by a broker. Confirm.
- The arrangement flags (clauses 1, 2A, 2B, 3) are assumed to be true only when the arranger is a licensed broker; the header has no separate "arranger is licensed" fact. Consider adding one.
- Clause 2 ("... for another and (A) ... or (B) ...") is read as: compensated sale-type activity AND (A or B), already folded into the header flags.
-/

/-!
## Points a checker marked as unclear or missing

- The compound conditions of P02 (compensation, 'for another', the past transaction) are folded into Bool inputs, so they cannot be checked individually.
-/

namespace CaliforniaLaw.CIV.S1916_1

/-- A loan or loan modification (CIV 1916.1). -/
structure Case where
  /-- P01, P03: the loan/forbearance/extension/modification was made by a person licensed as a real estate broker (as principal or agent, within the scope of the license or not). -/
  madeByLicensedBroker : Bool := false
  /-- P02: a licensed broker arranged it, acting for compensation or in expectation of it, by soliciting, negotiating or arranging it for another (clause 1). -/
  arrangedForAnotherForCompensation : Bool := false
  /-- P02: broker acted for compensation on a sale, purchase, lease or exchange of real property or a business for another AND arranged a loan to pay part of the price or of an improvement (clause 2A). -/
  arrangedPurchaseOrImprovementLoan : Bool := false
  /-- P02: broker acted for compensation on such a sale/lease/exchange for another AND arranged a forbearance, extension, modification, or refinancing in connection with it (clause 2B). -/
  arrangedForbearanceOrRefinanceInConnection : Bool := false
  /-- P02: broker arranged for another a forbearance, extension, modification or refinancing of a real-property-secured loan in connection with a past transaction where the broker acted for compensation (clause 3). -/
  arrangedRefinanceForPastTransaction : Bool := false
  /-- P01: the loan is secured, directly or collaterally, in whole or in part, by liens on real property. -/
  securedByRealPropertyLiens : Bool := false
  deriving DecidableEq, Repr

-- P02: "a loan ... is arranged by a person licensed as a real estate broker when a broker (1) acts
-- for compensation or in expectation of compensation for soliciting, negotiating, or arranging the
-- loan ... for another, (2) acts for compensation ... for selling, buying, leasing, exchanging ...
-- for another and (A) arranges a loan ... or (B) arranges a forbearance ..., or (3) arranges or
-- negotiates for another a forbearance ... in connection with a past transaction ..."
-- The "and" in (2) is already folded into the 2A / 2B inputs; clauses 1, 2A, 2B, 3 are alternatives.
def arrangedByBroker (c : Case) : Bool :=
  c.arrangedForAnotherForCompensation || c.arrangedPurchaseOrImprovementLoan ||
  c.arrangedForbearanceOrRefinanceInConnection || c.arrangedRefinanceForPastTransaction

/-- True if the California Constitution Article XV, Section 1 interest-rate restrictions do NOT apply to this loan (P01-P03). Does not cover other usury law. -/
-- P01: "The restrictions upon rates of interest ... shall not apply to any loan, or any
-- forbearance, extension, or modification of a loan, made or arranged by any person licensed as a
-- real estate broker ..., and secured, directly or collaterally, in whole or in part, by liens on
-- real property."
-- P03: "made or arranged" includes made by a licensed broker as principal or agent, within the
-- scope of the license or not.
-- The security requirement is read as applying to both "made" and "arranged".
def constitutionalRateLimitDoesNotApply (c : Case) : Bool :=
  (c.madeByLicensedBroker || arrangedByBroker c) && c.securedByRealPropertyLiens

#guard constitutionalRateLimitDoesNotApply { madeByLicensedBroker := true, securedByRealPropertyLiens := true } == true
#guard constitutionalRateLimitDoesNotApply { madeByLicensedBroker := true, securedByRealPropertyLiens := false } == false
#guard constitutionalRateLimitDoesNotApply { arrangedForAnotherForCompensation := true, securedByRealPropertyLiens := true } == true
#guard constitutionalRateLimitDoesNotApply { arrangedPurchaseOrImprovementLoan := true, securedByRealPropertyLiens := true } == true
#guard constitutionalRateLimitDoesNotApply { arrangedForbearanceOrRefinanceInConnection := true, securedByRealPropertyLiens := true } == true
#guard constitutionalRateLimitDoesNotApply { arrangedRefinanceForPastTransaction := true, securedByRealPropertyLiens := true } == true
#guard constitutionalRateLimitDoesNotApply { securedByRealPropertyLiens := true } == false
#guard constitutionalRateLimitDoesNotApply {} == false
#guard constitutionalRateLimitDoesNotApply { arrangedRefinanceForPastTransaction := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing (P01): no broker involvement, no real property lien
#guard (constitutionalRateLimitDoesNotApply {} == false)

-- made by broker, secured (P01 P03): made by licensed broker and secured by real property liens
#guard (constitutionalRateLimitDoesNotApply {madeByLicensedBroker := true, securedByRealPropertyLiens := true} == true)

-- made by broker, unsecured (P01): must be secured by liens on real property
#guard (constitutionalRateLimitDoesNotApply {madeByLicensedBroker := true} == false)

-- secured only (P01): must be made or arranged by a licensed broker
#guard (constitutionalRateLimitDoesNotApply {securedByRealPropertyLiens := true} == false)

-- clause 1 arranged, secured (P01 P02): arranged under P02(1)
#guard (constitutionalRateLimitDoesNotApply {arrangedForAnotherForCompensation := true, securedByRealPropertyLiens := true} == true)

-- clause 1 arranged, unsecured (P01 P02): not secured by real property
#guard (constitutionalRateLimitDoesNotApply {arrangedForAnotherForCompensation := true} == false)

-- clause 2A, secured (P01 P02): arranged under P02(2)(A)
#guard (constitutionalRateLimitDoesNotApply {arrangedPurchaseOrImprovementLoan := true, securedByRealPropertyLiens := true} == true)

-- clause 2A, unsecured (P01 P02): not secured by real property
#guard (constitutionalRateLimitDoesNotApply {arrangedPurchaseOrImprovementLoan := true} == false)

-- clause 2B, secured (P01 P02): arranged under P02(2)(B)
#guard (constitutionalRateLimitDoesNotApply {arrangedForbearanceOrRefinanceInConnection := true, securedByRealPropertyLiens := true} == true)

-- clause 3, secured (P01 P02): arranged under P02(3)
#guard (constitutionalRateLimitDoesNotApply {arrangedRefinanceForPastTransaction := true, securedByRealPropertyLiens := true} == true)

-- clause 3, unsecured flag (P01 P02): P01 requires security by real property liens
#guard (constitutionalRateLimitDoesNotApply {arrangedRefinanceForPastTransaction := true} == false)

-- made and arranged, secured (P01 P02 P03): both routes satisfied
#guard (constitutionalRateLimitDoesNotApply {madeByLicensedBroker := true, arrangedForAnotherForCompensation := true, securedByRealPropertyLiens := true} == true)

end CaliforniaLaw.CIV.S1916_1
