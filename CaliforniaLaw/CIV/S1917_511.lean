/-!
# Civil Code § 1917.511

Status: **passed**

## The law

Stats. 1984, Ch. 1701, Sec. 1. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** Nothing in this article shall preclude a shared appreciation loan for seniors from providing the borrower with a greater credit for improvements than specified in this article, provided the relevant disclosures required by Article 7 (commencing with Section 1917.710) are appropriately modified to accurately disclose the terms of the credit.
-/

/-!
## Choices made where the text is open

- The section only speaks to loans for seniors. For a loan that is not a senior loan I apply the same test and ignore isSeniorSharedAppreciationLoan. Should a non-senior loan with a greater credit be refused, allowed, or left out?
- "Appropriately modified to accurately disclose" is taken as the single fact disclosuresModifiedAccurately; which disclosures are "relevant" is left to a person.
- Loan that is not a shared appreciation loan for seniors: the section says nothing about whether its credit terms are permitted.
-/

/-!
## Points a checker marked as unclear or missing

- isSeniorSharedAppreciationLoan is ignored, so a non-senior loan with a greater credit and modified disclosures is reported as permitted. The section only speaks to senior shared appreciation loans and says nothing about other loans, so the field is arguably outside its scope rather than a contradiction.
-/

namespace CaliforniaLaw.CIV.S1917_511

/-- Facts about one shared appreciation loan for seniors (P01). -/
structure Case where
  /-- The loan is a shared appreciation loan for seniors under this article (P01). -/
  isSeniorSharedAppreciationLoan : Bool := true
  /-- The loan gives the borrower a greater credit for improvements than the article specifies (P01). -/
  greaterImprovementCredit : Bool := false
  /-- The disclosures required by Article 7 (Section 1917.710 ff.) are modified to accurately disclose the credit terms (P01). -/
  disclosuresModifiedAccurately : Bool := false
  deriving DecidableEq, Repr

/-- Whether the article permits this loan's credit terms (true when the credit is not greater, or it is greater and the disclosures are accurately modified). Does NOT cover other requirements of the article. -/
-- "Nothing in this article shall preclude a shared appreciation loan for seniors from providing the borrower with a greater credit for improvements
-- than specified in this article, provided the relevant disclosures required by Article 7 ... are appropriately modified to accurately disclose the terms of the credit."
-- A greater credit is permitted only with accurately modified disclosures; otherwise nothing is excluded here.
-- isSeniorSharedAppreciationLoan is not used: the section only speaks to senior loans (see the open points above).
def creditTermsPermitted (c : Case) : Bool :=
  !c.greaterImprovementCredit || c.disclosuresModifiedAccurately

#guard creditTermsPermitted {} = true
#guard creditTermsPermitted { greaterImprovementCredit := true } = false
#guard creditTermsPermitted { greaterImprovementCredit := true, disclosuresModifiedAccurately := true } = true
#guard creditTermsPermitted { disclosuresModifiedAccurately := true } = true
#guard creditTermsPermitted { isSeniorSharedAppreciationLoan := false } = true
#guard creditTermsPermitted { isSeniorSharedAppreciationLoan := false, greaterImprovementCredit := true } = false
#guard creditTermsPermitted { isSeniorSharedAppreciationLoan := false, greaterImprovementCredit := true, disclosuresModifiedAccurately := true } = true
#guard creditTermsPermitted { isSeniorSharedAppreciationLoan := true, greaterImprovementCredit := false, disclosuresModifiedAccurately := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- greater credit, disclosures modified (P01): proviso met
#guard (creditTermsPermitted {greaterImprovementCredit := true, disclosuresModifiedAccurately := true} == true)

-- greater credit, disclosures not modified (P01): proviso not met
#guard (creditTermsPermitted {greaterImprovementCredit := true, disclosuresModifiedAccurately := false} == false)

-- not greater, not modified (P01): standard credit needs no modification
#guard (creditTermsPermitted {greaterImprovementCredit := false, disclosuresModifiedAccurately := false} == true)

-- not greater, modified (P01): standard credit
#guard (creditTermsPermitted {greaterImprovementCredit := false, disclosuresModifiedAccurately := true} == true)

-- defaults (P01): no greater credit
#guard (creditTermsPermitted {} == true)

-- explicit senior, greater, modified (P01): proviso met
#guard (creditTermsPermitted {isSeniorSharedAppreciationLoan := true, greaterImprovementCredit := true, disclosuresModifiedAccurately := true} == true)

-- explicit senior, greater, unmodified (P01): disclosures not modified
#guard (creditTermsPermitted {isSeniorSharedAppreciationLoan := true, greaterImprovementCredit := true, disclosuresModifiedAccurately := false} == false)

-- explicit senior, not greater (P01): standard credit
#guard (creditTermsPermitted {isSeniorSharedAppreciationLoan := true, greaterImprovementCredit := false} == true)

-- greater only (P01): disclosures default to unmodified
#guard (creditTermsPermitted {greaterImprovementCredit := true} == false)

-- decide greater modified (P01): proviso met
#guard (decide (creditTermsPermitted {greaterImprovementCredit := true, disclosuresModifiedAccurately := true} = true))

-- decide greater unmodified (P01): proviso not met
#guard (decide (creditTermsPermitted {greaterImprovementCredit := true, disclosuresModifiedAccurately := false} = false))

-- modified only (P01): no greater credit
#guard (creditTermsPermitted {disclosuresModifiedAccurately := true} == true)

end CaliforniaLaw.CIV.S1917_511
