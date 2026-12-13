/-!
# Code of Civil Procedure § 1167.3

Status: **passed**

## The law

Stats. 1999, Ch. 344, Sec. 19 (SB 210, 1999-00 session). In force from 1999-09-07.

**P01** In any action under this chapter, unless otherwise ordered by the court for good cause shown, the time allowed the defendant to answer the complaint, answer the complaint, if amended, or amend the answer under paragraph (2), (3), (5), (6), or (7) of subdivision (a) of Section 586 shall not exceed five days.
-/

/-!
## Choices made where the text is open

- "Five days" is read as a plain count of days with no rule on weekends or court holidays; whether court days or calendar days is not stated in this section.
- When the court orders otherwise for good cause, this section sets no cap at all (none); the section does not say what limit then applies.
-/

/-!
## Points a checker marked as unclear or missing

- a court order for good cause could set a shorter time, not just a longer one. The code returns none (no cap from this section) in either case, which is a fair reading of 'unless otherwise ordered'.
-/

namespace CaliforniaLaw.CCP.S1167_3

/-- Facts about the defendant's time to respond in an unlawful detainer action. -/
structure Case where
  /-- P01: the action is under this chapter. -/
  actionUnderChapter : Bool := true
  /-- P01: the time at issue is the time to answer, to answer an amended complaint, or to amend the answer under paragraph (2), (3), (5), (6) or (7) of Section 586(a). -/
  isListedParagraph : Bool := true
  /-- P01: the court has ordered a different time, for good cause shown. -/
  courtOrderedOtherwiseForGoodCause : Bool := false
  deriving DecidableEq, Repr

/-- The cap, in days, on the time allowed to the defendant. `none` means this section sets no cap (not applicable, or the court ordered otherwise for good cause). -/
-- P01: "In any action under this chapter, unless otherwise ordered by the court for good cause shown, the time allowed the defendant to answer the complaint, answer the complaint, if amended, or amend the answer under paragraph (2), (3), (5), (6), or (7) of subdivision (a) of Section 586 shall not exceed five days."
-- The "unless" attaches to the whole cap: a court order for good cause removes it.
def maxDaysAllowed (c : Case) : Option Nat :=
  if c.actionUnderChapter && c.isListedParagraph && !c.courtOrderedOtherwiseForGoodCause then
    some 5
  else none

#guard maxDaysAllowed {} == some 5
#guard maxDaysAllowed { courtOrderedOtherwiseForGoodCause := true } == none
#guard maxDaysAllowed { actionUnderChapter := false } == none
#guard maxDaysAllowed { isListedParagraph := false } == none
#guard maxDaysAllowed { actionUnderChapter := false, isListedParagraph := false } == none
#guard maxDaysAllowed { isListedParagraph := false, courtOrderedOtherwiseForGoodCause := true } == none
#guard maxDaysAllowed { actionUnderChapter := true, isListedParagraph := true, courtOrderedOtherwiseForGoodCause := false } == some 5
#guard (maxDaysAllowed {}).isSome == true
#guard (maxDaysAllowed { courtOrderedOtherwiseForGoodCause := true }).isNone == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default listed answer, no order (P01): time shall not exceed five days
#guard (maxDaysAllowed {} == some 5)

-- cap is not 6 (P01): cap is five days, not more
#guard (maxDaysAllowed {} != some 6)

-- cap is not 4 (P01): cap is exactly five days
#guard (maxDaysAllowed {} != some 4)

-- cap exists (P01): section applies to a listed response in a chapter action
#guard ((maxDaysAllowed {}).isSome)

-- good cause order (P01): unless otherwise ordered by the court for good cause
#guard (maxDaysAllowed {courtOrderedOtherwiseForGoodCause := true} == (none : Option Nat))

-- not under chapter (P01): applies only in actions under this chapter
#guard (maxDaysAllowed {actionUnderChapter := false} == (none : Option Nat))

-- not listed paragraph (P01): applies only to the listed paragraphs of 586(a)
#guard (maxDaysAllowed {isListedParagraph := false} == (none : Option Nat))

-- not chapter and good cause (P01): neither condition met
#guard (maxDaysAllowed {actionUnderChapter := false, courtOrderedOtherwiseForGoodCause := true} == (none : Option Nat))

-- not listed and good cause (P01): not covered and court ordered otherwise
#guard (maxDaysAllowed {isListedParagraph := false, courtOrderedOtherwiseForGoodCause := true} == (none : Option Nat))

-- not chapter and not listed (P01): section does not apply
#guard (maxDaysAllowed {actionUnderChapter := false, isListedParagraph := false} == (none : Option Nat))

-- all conditions fail (P01): section does not apply
#guard (maxDaysAllowed {actionUnderChapter := false, isListedParagraph := false, courtOrderedOtherwiseForGoodCause := true} == (none : Option Nat))

-- explicit all true no order (P01): five day cap applies
#guard (maxDaysAllowed {actionUnderChapter := true, isListedParagraph := true, courtOrderedOtherwiseForGoodCause := false} == some 5)

end CaliforniaLaw.CCP.S1167_3
