/-!
# Civil Code § 1917.002

Status: **passed**

## The law

Stats. 1987, Ch. 652, Sec. 1. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** A shared appreciation loan shall not be subject to any provisions of this code or the Financial Code which limits the interest rate or change of interest rate of variable, adjustable, or renegotiable interest instruments, or which requires particular language or provisions in security instruments securing variable, adjustable, or renegotiable rate obligations or in evidences of such debts except for those specifically imposed by Chapter 4 (commencing with Section 1917.010) or Chapter 7 (commencing with Section 1917.320) for loans subject to those chapters.

**P02** This section is declaratory of existing law.
-/

/-!
## Choices made where the text is open

- A Chapter 4 or 7 provision on a loan not subject to that chapter is treated as exempt (0) since the exception only covers loans subject to those chapters. Confirm.
-/

/-!
## Points a checker marked as unclear or missing

- The CodeSource enum covers only Civil and Financial Code provisions. Provisions from other codes, which this section does not reach, cannot be expressed. That is acceptable because they fall outside the section.
- A single loanSubjectToThatChapter flag is used for the chapter the provision comes from, which is a fair way to model 'for loans subject to those chapters'.
-/

namespace CaliforniaLaw.CIV.S1917_002

/-- Which code a legal provision sits in (CIV 1917.002, P01). -/
inductive CodeSource where
  /-- Civil Code, outside Chapters 4 and 7 of the relevant part. -/
  | civilCodeOther
  /-- Financial Code. -/
  | financialCode
  /-- Imposed by Chapter 4 (from Section 1917.010). -/
  | chapter4
  /-- Imposed by Chapter 7 (from Section 1917.320). -/
  | chapter7
  deriving DecidableEq, Repr

/-- Facts about a loan and a legal provision that might be applied to it (CIV 1917.002). -/
structure Case where
  /-- The loan is a shared appreciation loan (P01). -/
  isSharedAppreciationLoan : Bool := false
  /-- Where the provision comes from (P01). -/
  provisionSource : CodeSource := CodeSource.civilCodeOther
  /-- The provision limits the interest rate or change of interest rate of variable, adjustable, or renegotiable instruments (P01). -/
  limitsRate : Bool := false
  /-- The provision requires particular language or provisions in security instruments, or evidences of debt, for variable, adjustable, or renegotiable rate obligations (P01). -/
  requiresLanguage : Bool := false
  /-- The loan is subject to the chapter (4 or 7) that imposes the provision (P01). -/
  loanSubjectToThatChapter : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the provision applies to the loan under this section, 0 if the loan is exempted from it (P01).
Does NOT cover provisions of other kinds, which this section does not address (treat as 1). -/
/- P01: "A shared appreciation loan shall not be subject to any provisions of this code or the Financial Code which limits the interest rate or change of interest rate of ... or which requires particular language or provisions in security instruments ... except for those specifically imposed by Chapter 4 ... or Chapter 7 ... for loans subject to those chapters."
   The "except" attaches to the exemption: a Chapter 4 or 7 provision still applies when the loan is subject to that chapter. -/
def provision_applies (c : Case) : Nat :=
  if c.isSharedAppreciationLoan && (c.limitsRate || c.requiresLanguage) then
    if (c.provisionSource == CodeSource.chapter4 || c.provisionSource == CodeSource.chapter7)
       && c.loanSubjectToThatChapter then 1 else 0
  else 1

#guard provision_applies { isSharedAppreciationLoan := true, limitsRate := true } = 0
#guard provision_applies { isSharedAppreciationLoan := true, requiresLanguage := true, provisionSource := CodeSource.financialCode } = 0
#guard provision_applies { isSharedAppreciationLoan := true, limitsRate := true, provisionSource := CodeSource.chapter4, loanSubjectToThatChapter := true } = 1
#guard provision_applies { isSharedAppreciationLoan := true, limitsRate := true, provisionSource := CodeSource.chapter4 } = 0
#guard provision_applies { isSharedAppreciationLoan := true, limitsRate := true, provisionSource := CodeSource.chapter7, loanSubjectToThatChapter := true } = 1
#guard provision_applies { isSharedAppreciationLoan := true, limitsRate := true, provisionSource := CodeSource.chapter7 } = 0
#guard provision_applies { limitsRate := true } = 1
#guard provision_applies { isSharedAppreciationLoan := true } = 1
#guard provision_applies { isSharedAppreciationLoan := true, limitsRate := true, loanSubjectToThatChapter := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- SAL, civil code rate limit (P01): SAL not subject to civil code rate limits
#guard (provision_applies {isSharedAppreciationLoan := true, provisionSource := CodeSource.civilCodeOther, limitsRate := true} == 0)

-- SAL, financial code rate limit (P01): SAL not subject to financial code rate limits
#guard (provision_applies {isSharedAppreciationLoan := true, provisionSource := CodeSource.financialCode, limitsRate := true} == 0)

-- SAL, financial code language requirement (P01): SAL not subject to required-language provisions
#guard (provision_applies {isSharedAppreciationLoan := true, provisionSource := CodeSource.financialCode, requiresLanguage := true} == 0)

-- SAL, civil code language requirement (P01): SAL not subject to required-language provisions
#guard (provision_applies {isSharedAppreciationLoan := true, provisionSource := CodeSource.civilCodeOther, requiresLanguage := true} == 0)

-- SAL, financial code both kinds (P01): exempt
#guard (provision_applies {isSharedAppreciationLoan := true, provisionSource := CodeSource.financialCode, limitsRate := true, requiresLanguage := true} == 0)

-- SAL, chapter 4 rate limit, loan subject (P01): exception for Chapter 4 provisions for loans subject to it
#guard (provision_applies {isSharedAppreciationLoan := true, provisionSource := CodeSource.chapter4, limitsRate := true, loanSubjectToThatChapter := true} == 1)

-- SAL, chapter 7 language, loan subject (P01): exception for Chapter 7 provisions for loans subject to it
#guard (provision_applies {isSharedAppreciationLoan := true, provisionSource := CodeSource.chapter7, requiresLanguage := true, loanSubjectToThatChapter := true} == 1)

-- SAL, chapter 4 both kinds, loan subject (P01): exception applies
#guard (provision_applies {isSharedAppreciationLoan := true, provisionSource := CodeSource.chapter4, limitsRate := true, requiresLanguage := true, loanSubjectToThatChapter := true} == 1)

-- SAL, chapter 4 rate limit, loan not subject (P01): exception only for loans subject to that chapter
#guard (provision_applies {isSharedAppreciationLoan := true, provisionSource := CodeSource.chapter4, limitsRate := true, loanSubjectToThatChapter := false} == 0)

-- SAL, chapter 7 rate limit, loan not subject (P01): exception only for loans subject to that chapter
#guard (provision_applies {isSharedAppreciationLoan := true, provisionSource := CodeSource.chapter7, limitsRate := true, loanSubjectToThatChapter := false} == 0)

-- not SAL, civil code rate limit (P01): exemption only for shared appreciation loans
#guard (provision_applies {isSharedAppreciationLoan := false, provisionSource := CodeSource.civilCodeOther, limitsRate := true} == 1)

-- not SAL, financial code language (P01): exemption only for shared appreciation loans
#guard (provision_applies {isSharedAppreciationLoan := false, provisionSource := CodeSource.financialCode, requiresLanguage := true} == 1)

-- SAL, civil code other kind of provision (P01): section addresses only rate-limit and language provisions
#guard (provision_applies {isSharedAppreciationLoan := true, provisionSource := CodeSource.civilCodeOther} == 1)

-- SAL, financial code other kind (P01): section addresses only rate-limit and language provisions
#guard (provision_applies {isSharedAppreciationLoan := true, provisionSource := CodeSource.financialCode} == 1)

end CaliforniaLaw.CIV.S1917_002
