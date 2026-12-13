/-!
# Commercial Code § 3306

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** A person taking an instrument, other than a person having rights of a holder in due course, is subject to a claim of a property or possessory right in the instrument or its proceeds, including a claim to rescind a negotiation and to recover the instrument or its proceeds.

**P02** A person having rights of a holder in due course takes free of the claim to the instrument.
-/

/-!
## Choices made where the text is open

- P02 says a holder in due course takes free of "the claim to the instrument" while P01 also mentions claims to proceeds; read as the holder in due course being free of the claim entirely (including proceeds). Please confirm.
- Non-holder-in-due-course taker when no claim is asserted: whether "subject to a claim" yields 1 (exposed in principle) or 0 (no claim to be subject to).
-/

/-!
## Points a checker marked as unclear or missing

- The field is named takerIsHolderInDueCourse, but its description says 'has the rights of a holder in due course', which matches the statutory wording.
-/

namespace CaliforniaLaw.COM.S3306

/-- Facts about one person taking an instrument (P01-P02). -/
structure Case where
  /-- P01-P02: the person taking the instrument has the rights of a holder in due course. -/
  takerIsHolderInDueCourse : Bool := false
  /-- P01: someone asserts a claim of a property or possessory right in the instrument or its proceeds, including a claim to rescind a negotiation and recover it. -/
  claimOfPropertyOrPossessoryRight : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the taker is subject to the claim to the instrument or its proceeds, else 0. Does NOT cover whether the claim is valid. -/
-- P01: "A person taking an instrument, other than a person having rights of a holder in due course,
-- is subject to a claim of a property or possessory right in the instrument or its proceeds".
-- P02: "A person having rights of a holder in due course takes free of the claim to the instrument."
def takerSubjectToClaim (c : Case) : Nat :=
  if !c.takerIsHolderInDueCourse && c.claimOfPropertyOrPossessoryRight then 1 else 0

#guard takerSubjectToClaim { claimOfPropertyOrPossessoryRight := true } == 1
#guard takerSubjectToClaim { claimOfPropertyOrPossessoryRight := true, takerIsHolderInDueCourse := true } == 0
#guard takerSubjectToClaim {} == 0
#guard takerSubjectToClaim { takerIsHolderInDueCourse := true } == 0
#guard takerSubjectToClaim { takerIsHolderInDueCourse := false, claimOfPropertyOrPossessoryRight := false } == 0
#guard takerSubjectToClaim { takerIsHolderInDueCourse := true, claimOfPropertyOrPossessoryRight := false } == 0
#guard takerSubjectToClaim { takerIsHolderInDueCourse := false, claimOfPropertyOrPossessoryRight := true } == 1
#guard takerSubjectToClaim { takerIsHolderInDueCourse := true, claimOfPropertyOrPossessoryRight := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- non-HDC with claim (P01): non-HDC is subject to the claim
#guard (takerSubjectToClaim {takerIsHolderInDueCourse := false, claimOfPropertyOrPossessoryRight := true} == 1)

-- non-HDC with claim (decide) (P01): non-HDC is subject to the claim
#guard (decide (takerSubjectToClaim {takerIsHolderInDueCourse := false, claimOfPropertyOrPossessoryRight := true} = 1))

-- non-HDC with claim, default HDC flag (P01): default taker is not HDC
#guard (takerSubjectToClaim {claimOfPropertyOrPossessoryRight := true} == 1)

-- non-HDC with claim is not 0 (P01): subject to claim
#guard (takerSubjectToClaim {claimOfPropertyOrPossessoryRight := true} != 0)

-- HDC with claim (P02): HDC takes free of the claim
#guard (takerSubjectToClaim {takerIsHolderInDueCourse := true, claimOfPropertyOrPossessoryRight := true} == 0)

-- HDC with claim (decide) (P02): HDC takes free
#guard (decide (takerSubjectToClaim {takerIsHolderInDueCourse := true, claimOfPropertyOrPossessoryRight := true} = 0))

-- HDC with claim is not 1 (P02): HDC takes free
#guard (takerSubjectToClaim {takerIsHolderInDueCourse := true, claimOfPropertyOrPossessoryRight := true} != 1)

-- HDC, no claim (P02): HDC never subject
#guard (takerSubjectToClaim {takerIsHolderInDueCourse := true, claimOfPropertyOrPossessoryRight := false} == 0)

-- HDC, no claim, default claim flag (P02): HDC never subject
#guard (takerSubjectToClaim {takerIsHolderInDueCourse := true} == 0)

-- HDC vs non-HDC differ (P01 P02): HDC status decides the outcome
#guard (takerSubjectToClaim {takerIsHolderInDueCourse := false, claimOfPropertyOrPossessoryRight := true} != takerSubjectToClaim {takerIsHolderInDueCourse := true, claimOfPropertyOrPossessoryRight := true})

-- HDC with claim (decide not 1) (P02): HDC takes free
#guard (decide (takerSubjectToClaim {takerIsHolderInDueCourse := true, claimOfPropertyOrPossessoryRight := true} ≠ 1))

-- non-HDC with claim (decide not 0) (P01): non-HDC subject
#guard (decide (takerSubjectToClaim {takerIsHolderInDueCourse := false, claimOfPropertyOrPossessoryRight := true} ≠ 0))

end CaliforniaLaw.COM.S3306
