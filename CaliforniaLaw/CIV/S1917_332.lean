/-!
# Civil Code § 1917.332

Status: **passed**

## The law

Stats. 1984, Ch. 1701, Sec. 1. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** Any provision in any loan made pursuant to this chapter for the discontinuation or termination of a monthly annuity other than upon the occurrence of a maturity event is void and unenforceable.
-/

/-!
## Choices made where the text is open

- "Maturity event" is defined elsewhere, so it is taken as a yes/no fact. A person must decide whether it applies.
- If a provision allows discontinuation both on a maturity event and on another ground, I treated it as void (the flag onlyUponMaturityEvent is false). Is that the intended reading?
-/

namespace CaliforniaLaw.CIV.S1917_332

/-- A loan provision about a monthly annuity. -/
structure Case where
  /-- The loan was made under this chapter (P01). -/
  loanMadeUnderChapter : Bool := true
  /-- The provision discontinues or terminates a monthly annuity (P01). -/
  providesDiscontinuationOfMonthlyAnnuity : Bool := false
  /-- The provision allows discontinuation or termination only upon the occurrence of a maturity event (P01). A yes/no on a term defined elsewhere. -/
  onlyUponMaturityEvent : Bool := false
  deriving DecidableEq, Repr

/-- True if the provision is void and unenforceable under this section. Does NOT cover any other ground of invalidity. -/
-- "Any provision in any loan made pursuant to this chapter for the discontinuation or termination of a monthly
-- annuity other than upon the occurrence of a maturity event is void and unenforceable."
-- Reading: "other than upon ..." attaches to the provision: a provision that allows discontinuation on any ground
-- besides a maturity event is void. One allowing it only upon a maturity event is not.
def provisionVoid (c : Case) : Bool :=
  c.loanMadeUnderChapter && c.providesDiscontinuationOfMonthlyAnnuity && !c.onlyUponMaturityEvent

#guard provisionVoid { providesDiscontinuationOfMonthlyAnnuity := true } = true
#guard provisionVoid { providesDiscontinuationOfMonthlyAnnuity := true, onlyUponMaturityEvent := true } = false
#guard provisionVoid { providesDiscontinuationOfMonthlyAnnuity := false } = false
#guard provisionVoid { loanMadeUnderChapter := false, providesDiscontinuationOfMonthlyAnnuity := true } = false
#guard provisionVoid { providesDiscontinuationOfMonthlyAnnuity := false, onlyUponMaturityEvent := true } = false
#guard provisionVoid { loanMadeUnderChapter := false } = false
#guard provisionVoid { providesDiscontinuationOfMonthlyAnnuity := true, onlyUponMaturityEvent := false } = true
#guard provisionVoid { loanMadeUnderChapter := false, providesDiscontinuationOfMonthlyAnnuity := true, onlyUponMaturityEvent := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- termination not on maturity event (P01): termination other than on a maturity event is void
#guard (provisionVoid {providesDiscontinuationOfMonthlyAnnuity := true} == true)

-- termination only on maturity event (P01): maturity-event termination is allowed
#guard (provisionVoid {providesDiscontinuationOfMonthlyAnnuity := true, onlyUponMaturityEvent := true} == false)

-- no termination provision (P01): provision does not discontinue the annuity
#guard (provisionVoid {} == false)

-- no termination, maturity flag set (P01): no discontinuation provision
#guard (provisionVoid {onlyUponMaturityEvent := true} == false)

-- loan not under chapter (P01): section covers only loans made under this chapter
#guard (provisionVoid {loanMadeUnderChapter := false, providesDiscontinuationOfMonthlyAnnuity := true} == false)

-- not under chapter, maturity event (P01): neither condition met
#guard (provisionVoid {loanMadeUnderChapter := false, providesDiscontinuationOfMonthlyAnnuity := true, onlyUponMaturityEvent := true} == false)

-- not under chapter, nothing (P01): no provision and not covered
#guard (provisionVoid {loanMadeUnderChapter := false} == false)

-- not under chapter, maturity flag only (P01): not covered
#guard (provisionVoid {loanMadeUnderChapter := false, onlyUponMaturityEvent := true} == false)

-- explicit all fields void (P01): covered loan, non-maturity termination
#guard (provisionVoid {loanMadeUnderChapter := true, providesDiscontinuationOfMonthlyAnnuity := true, onlyUponMaturityEvent := false} == true)

-- void negated check (P01): same as void case
#guard (!(provisionVoid {providesDiscontinuationOfMonthlyAnnuity := true}) == false)

-- maturity negated check (P01): maturity event termination not void
#guard (!(provisionVoid {providesDiscontinuationOfMonthlyAnnuity := true, onlyUponMaturityEvent := true}) == true)

-- decide form (P01): void and unenforceable
#guard (decide (provisionVoid {providesDiscontinuationOfMonthlyAnnuity := true} = true))

end CaliforniaLaw.CIV.S1917_332
