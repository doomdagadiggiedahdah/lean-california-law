/-!
# Civil Code § 1917.710

Status: **passed**

## The law

Stats. 1984, Ch. 1701, Sec. 1. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** (a) The disclosures made pursuant to this chapter, as required, shall be the only disclosures required to be made pursuant to state law for shared appreciation loans for seniors, notwithstanding any contrary provision applicable to loans not made under this chapter, except those, if any, that may be required by reason of the application of Division 1 (commencing with Section 25000) of the Corporations Code, or Chapter 1 (commencing with Section 11000) of Part 2 of Division 4 of the Business and Professions Code.

**P02** However, a lender shall not be precluded from supplementing the disclosures required by this chapter with additional
disclosures that are not inconsistent with the disclosures required by this chapter.

**P03** (b) Whenever specific language is prescribed by this chapter, substantially the same language shall be utilized if possible, but reasonably equivalent language may be used to the extent necessary or appropriate to achieve a clearer or more accurate disclosure.
-/

/-!
## Choices made where the text is open

- P01 says "except those, if any, that may be required by" the two code provisions. I read this as adding to the allowed disclosures for senior shared appreciation loans. Is that right?
- For loans that are not senior shared appreciation loans, this section does not limit other state law. I count only other-state-law and code-required disclosures for those loans. Confirm.
- P03: how much wording variation is "substantially the same" or "reasonably equivalent" is left to a court. It is not modelled.
- Federal disclosure law is outside this section.
- Loans that are not senior shared appreciation loans under the chapter but where some other state law (or the Corporations/B&P Code provisions) requires a disclosure: the section only governs chapter loans and does not say what the function should return for others.
- A non-senior loan flagged as "required by this chapter": inconsistent facts, the section does not address it.
-/

/-!
## Points a checker marked as unclear or missing

- For loans that are not senior shared appreciation loans, the section says nothing. The code returns requiredByOtherStateLaw || requiredByCorpOrBPCode, which is a reasonable 'section does not limit' reading.
- P02 is not modeled: supplementary disclosures are allowed if they are not inconsistent. P03 is not modeled either: substantially the same language is required if possible, and equivalent language is allowed where needed for clarity or accuracy. The code answers only whether a disclosure is required.
-/

namespace CaliforniaLaw.CIV.S1917_710

/-- A disclosure in connection with a loan (P01-P03). -/
structure Case where
  /-- The loan is a shared appreciation loan for seniors made under this chapter (P01). -/
  isSeniorSharedAppreciationLoan : Bool := false
  /-- The disclosure is required by this chapter (P01). -/
  requiredByThisChapter : Bool := false
  /-- The disclosure is required by Division 1 of the Corporations Code (Sec. 25000 ff.)
  or Chapter 1 of Part 2 of Division 4 of the Business and Professions Code (Sec. 11000 ff.) (P01). -/
  requiredByCorpOrBPCode : Bool := false
  /-- The disclosure is required by some other state law for loans not under this chapter (P01). -/
  requiredByOtherStateLaw : Bool := false
  deriving DecidableEq, Repr

/-- Whether the disclosure is required under state law for this loan (P01): only chapter
disclosures and the two listed code exceptions. Does NOT cover federal law, or whether
extra voluntary disclosures are permitted. -/
/- "The disclosures made pursuant to this chapter, as required, shall be the only disclosures
required to be made pursuant to state law for shared appreciation loans for seniors,
notwithstanding any contrary provision applicable to loans not made under this chapter, except
those, if any, that may be required by reason of the application of Division 1 ... of the
Corporations Code, or Chapter 1 ... of Part 2 of Division 4 of the Business and Professions Code."
Reading: for a senior shared appreciation loan only chapter disclosures and the two code
exceptions are required. For any other loan this section does not limit state law, so the
other-law and code flags count (chapter disclosures do not arise for such loans). -/
def disclosureRequired (c : Case) : Bool :=
  if c.isSeniorSharedAppreciationLoan then
    c.requiredByThisChapter || c.requiredByCorpOrBPCode
  else
    c.requiredByOtherStateLaw || c.requiredByCorpOrBPCode

#guard disclosureRequired { isSeniorSharedAppreciationLoan := true, requiredByThisChapter := true } == true
#guard disclosureRequired { isSeniorSharedAppreciationLoan := true, requiredByCorpOrBPCode := true } == true
#guard disclosureRequired { isSeniorSharedAppreciationLoan := true, requiredByOtherStateLaw := true } == false
#guard disclosureRequired { isSeniorSharedAppreciationLoan := true } == false
#guard disclosureRequired { isSeniorSharedAppreciationLoan := true, requiredByOtherStateLaw := true, requiredByThisChapter := true } == true
#guard disclosureRequired { requiredByOtherStateLaw := true } == true
#guard disclosureRequired { requiredByCorpOrBPCode := true } == true
#guard disclosureRequired {} == false
#guard disclosureRequired { requiredByThisChapter := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- senior loan, chapter disclosure (P01): chapter disclosures are required
#guard (disclosureRequired {isSeniorSharedAppreciationLoan := true, requiredByThisChapter := true} == true)

-- senior loan, Corp/B&P disclosure (P01): listed exception still required
#guard (disclosureRequired {isSeniorSharedAppreciationLoan := true, requiredByCorpOrBPCode := true} == true)

-- senior loan, only other state law (P01): chapter disclosures are the only ones required notwithstanding contrary provisions
#guard (disclosureRequired {isSeniorSharedAppreciationLoan := true, requiredByOtherStateLaw := true} == false)

-- senior loan, nothing requires it (P01): no law requires it
#guard (disclosureRequired {isSeniorSharedAppreciationLoan := true} == false)

-- senior loan, chapter and other law (P01): chapter requires it
#guard (disclosureRequired {isSeniorSharedAppreciationLoan := true, requiredByThisChapter := true, requiredByOtherStateLaw := true} == true)

-- senior loan, Corp/B&P and other law (P01): listed exception requires it
#guard (disclosureRequired {isSeniorSharedAppreciationLoan := true, requiredByCorpOrBPCode := true, requiredByOtherStateLaw := true} == true)

-- senior loan, chapter and Corp/B&P (P01): both sources require it
#guard (disclosureRequired {isSeniorSharedAppreciationLoan := true, requiredByThisChapter := true, requiredByCorpOrBPCode := true} == true)

-- senior loan, all three (P01): chapter requires it
#guard (disclosureRequired {isSeniorSharedAppreciationLoan := true, requiredByThisChapter := true, requiredByCorpOrBPCode := true, requiredByOtherStateLaw := true} == true)

-- non-senior loan, nothing requires it (P01): no law requires it
#guard (disclosureRequired {} == false)

-- senior loan, other law only, via decide (P01): other state law displaced for these loans
#guard (decide (disclosureRequired {isSeniorSharedAppreciationLoan := true, requiredByThisChapter := false, requiredByCorpOrBPCode := false, requiredByOtherStateLaw := true} = false))

-- senior loan, chapter only, explicit falses (P01): chapter disclosures required
#guard (disclosureRequired {isSeniorSharedAppreciationLoan := true, requiredByThisChapter := true, requiredByCorpOrBPCode := false, requiredByOtherStateLaw := false} == true)

-- senior loan, Corp/B&P only, explicit falses (P01): listed exception
#guard (disclosureRequired {isSeniorSharedAppreciationLoan := true, requiredByThisChapter := false, requiredByCorpOrBPCode := true, requiredByOtherStateLaw := false} == true)

end CaliforniaLaw.CIV.S1917_710
