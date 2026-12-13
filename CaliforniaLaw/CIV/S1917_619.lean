/-!
# Civil Code § 1917.619

Status: **passed**

## The law

Stats. 1984, Ch. 1701, Sec. 1. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** Pursuant to the authority contained in Section 1 of Article XV of the California Constitution, the restrictions upon rates of interest contained in Section 1 of Article XV of the California Constitution shall not apply to any obligation of any loan made by any lender pursuant to this chapter.

**P02** This section creates and authorizes lenders under this chapter as an exempt class of persons pursuant to Section 1 of Article XV of the Constitution.
-/

/-!
## Choices made where the text is open

- P02 makes lenders under the chapter an exempt class, which could mean every loan by such a lender is exempt, even one not made pursuant to the chapter. P01 speaks of loans made pursuant to the chapter. Both are required here, as the header says.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says 'any loan made by any lender pursuant to this chapter', and P02 makes 'lenders under this chapter' the exempt class. The code requires both the lender-under-chapter fact and the loan-pursuant-to-chapter fact. Grammatically, P01 might need only the loan to be made under the chapter, but a loan made under the chapter by a lender not under it is hardly coherent. P02 supports the code's conjunction.
-/

namespace CaliforniaLaw.CIV.S1917_619

/-- Facts about a loan (CIV 1917.619). -/
structure Case where
  /-- P01, P02: the lender is a lender under this chapter. -/
  lenderUnderThisChapter : Bool := false
  /-- P01: the loan was made pursuant to this chapter. -/
  loanMadePursuantToChapter : Bool := false
  deriving DecidableEq, Repr

/-- Whether the interest-rate restrictions of Article XV, Section 1 of the California Constitution apply to the loan: false (exempt) when the lender is under this chapter and the loan was made pursuant to it; true otherwise. Does NOT say what rate is allowed. -/
/- P01: "the restrictions upon rates of interest contained in Section 1 of Article XV of the California
Constitution shall not apply to any obligation of any loan made by any lender pursuant to this chapter."
P02: "This section creates and authorizes lenders under this chapter as an exempt class of persons".
Exempt only when both the lender and the loan are under the chapter. -/
def constitutionalRateLimitApplies (c : Case) : Bool :=
  !(c.lenderUnderThisChapter && c.loanMadePursuantToChapter)

#guard constitutionalRateLimitApplies { lenderUnderThisChapter := true, loanMadePursuantToChapter := true } == false
#guard constitutionalRateLimitApplies { lenderUnderThisChapter := true, loanMadePursuantToChapter := false } == true
#guard constitutionalRateLimitApplies { lenderUnderThisChapter := false, loanMadePursuantToChapter := true } == true
#guard constitutionalRateLimitApplies { lenderUnderThisChapter := false, loanMadePursuantToChapter := false } == true
#guard constitutionalRateLimitApplies {} == true
#guard constitutionalRateLimitApplies { lenderUnderThisChapter := true } == true
#guard constitutionalRateLimitApplies { loanMadePursuantToChapter := true } == true
#guard !(constitutionalRateLimitApplies { lenderUnderThisChapter := true, loanMadePursuantToChapter := true })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- chapter lender, loan under chapter: exempt (P01 P02): restrictions shall not apply to any obligation of any loan made by any lender pursuant to this chapter
#guard (constitutionalRateLimitApplies {lenderUnderThisChapter := true, loanMadePursuantToChapter := true} == false)

-- chapter lender, loan not under chapter (P01): exemption only covers loans made pursuant to this chapter
#guard (constitutionalRateLimitApplies {lenderUnderThisChapter := true, loanMadePursuantToChapter := false} == true)

-- non-chapter lender, loan said to be under chapter (P01 P02): exempt class is lenders under this chapter
#guard (constitutionalRateLimitApplies {lenderUnderThisChapter := false, loanMadePursuantToChapter := true} == true)

-- neither (P01): no exemption; restrictions apply
#guard (constitutionalRateLimitApplies {lenderUnderThisChapter := false, loanMadePursuantToChapter := false} == true)

-- default facts (P01): defaults are false; no exemption
#guard (constitutionalRateLimitApplies {} == true)

-- exempt via decide (P01 P02): both conditions met, restrictions do not apply
#guard (decide (constitutionalRateLimitApplies {lenderUnderThisChapter := true, loanMadePursuantToChapter := true} = false))

-- exempt negated (P01): both conditions met, field order irrelevant
#guard (!(constitutionalRateLimitApplies {loanMadePursuantToChapter := true, lenderUnderThisChapter := true}))

-- only loan flag via decide (P01): lender not under chapter
#guard (decide (constitutionalRateLimitApplies {loanMadePursuantToChapter := true} = true))

-- only lender flag via decide (P01): loan not made pursuant to chapter
#guard (decide (constitutionalRateLimitApplies {lenderUnderThisChapter := true} = true))

-- exempt and non-exempt differ (P01): removing the loan condition changes the result
#guard (constitutionalRateLimitApplies {lenderUnderThisChapter := true, loanMadePursuantToChapter := true} != constitutionalRateLimitApplies {lenderUnderThisChapter := true})

-- lender flag matters (P02): exempt class is lenders under this chapter
#guard (constitutionalRateLimitApplies {lenderUnderThisChapter := true, loanMadePursuantToChapter := true} != constitutionalRateLimitApplies {loanMadePursuantToChapter := true})

-- only full exemption gives false (P01 P02): all partial cases leave the restrictions in place
#guard ((constitutionalRateLimitApplies {} && constitutionalRateLimitApplies {lenderUnderThisChapter := true} && constitutionalRateLimitApplies {loanMadePursuantToChapter := true}) == true)

end CaliforniaLaw.CIV.S1917_619
