/-!
# Civil Code § 1785.34

Status: **passed**

## The law

Stats. 1976, Ch. 666. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** (a) Any consumer credit reporting agency or user of information against whom an action brought pursuant to Section 1681n or 1681o of Title 15 of the United States Code is pending shall not be subject to suit for the same act or omission under Section 1785.31.

**P02** (b) The entry of a final judgment against a consumer credit reporting agency or user of information in an action brought pursuant to the provisions of Section 1681n or 1681o of Title 15 of the United States Code shall be a bar to the maintenance of any action based on the same act or omission which might be brought under this
chapter.
-/

/-!
## Choices made where the text is open

- "Same act or omission" and whether the federal action is truly pending are taken as given in the Bool fields. A court decides them.
- Does "pending" cover an action that is on appeal after judgment? I treat judgment and pending as separate inputs.
-/

namespace CaliforniaLaw.CIV.S1785_34

/-- One new action against a consumer credit reporting agency or user of information (CIV 1785.34). -/
structure Case where
  /-- The defendant is a consumer credit reporting agency or user of information (P01, P02). -/
  defendantIsAgencyOrUser : Bool := false
  /-- The new action is brought under Section 1785.31 (P01). If false, it is some other action under this chapter (P02). -/
  newActionUnderSection1785_31 : Bool := false
  /-- An action under 15 U.S.C. 1681n or 1681o against the defendant, based on the same act or omission, is pending (P01). -/
  federalActionPending : Bool := false
  /-- A final judgment was entered against the defendant in an action under 15 U.S.C. 1681n or 1681o based on the same act or omission (P02). -/
  federalFinalJudgmentEntered : Bool := false
  deriving DecidableEq, Repr

/-- True if the new action cannot be maintained: under Section 1785.31, barred while such a federal action is pending or after a final judgment in it; under any other action of this chapter, barred only after a final federal judgment. Does NOT cover other defenses. -/
/-
  "(a) Any consumer credit reporting agency or user of information against whom an action
  brought pursuant to Section 1681n or 1681o ... is pending shall not be subject to suit for
  the same act or omission under Section 1785.31."
  "(b) The entry of a final judgment against a consumer credit reporting agency or user of
  information in an action brought pursuant to ... Section 1681n or 1681o ... shall be a bar to
  the maintenance of any action based on the same act or omission which might be brought under
  this chapter."
  A final judgment bars every action under the chapter (including 1785.31); a pending action
  bars only a 1785.31 suit.
-/
def actionBarred (c : Case) : Bool :=
  c.defendantIsAgencyOrUser &&
    (c.federalFinalJudgmentEntered || (c.newActionUnderSection1785_31 && c.federalActionPending))

#guard actionBarred { defendantIsAgencyOrUser := true, newActionUnderSection1785_31 := true, federalActionPending := true }
#guard !actionBarred { defendantIsAgencyOrUser := true, newActionUnderSection1785_31 := false, federalActionPending := true }
#guard actionBarred { defendantIsAgencyOrUser := true, newActionUnderSection1785_31 := false, federalFinalJudgmentEntered := true }
#guard actionBarred { defendantIsAgencyOrUser := true, newActionUnderSection1785_31 := true, federalFinalJudgmentEntered := true }
#guard !actionBarred { defendantIsAgencyOrUser := true, newActionUnderSection1785_31 := true }
#guard !actionBarred { defendantIsAgencyOrUser := false, newActionUnderSection1785_31 := true, federalActionPending := true, federalFinalJudgmentEntered := true }
#guard !actionBarred {}
#guard actionBarred { defendantIsAgencyOrUser := true, federalFinalJudgmentEntered := true, federalActionPending := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 1785.31 suit while federal pending (P01): not subject to suit under 1785.31 while federal action pending
#guard (actionBarred {defendantIsAgencyOrUser := true, newActionUnderSection1785_31 := true, federalActionPending := true} == true)

-- 1785.31 suit, nothing federal (P01 P02): no pending action or judgment
#guard (actionBarred {defendantIsAgencyOrUser := true, newActionUnderSection1785_31 := true} == false)

-- 1785.31 suit after final judgment (P02): judgment bars any action under this chapter
#guard (actionBarred {defendantIsAgencyOrUser := true, newActionUnderSection1785_31 := true, federalFinalJudgmentEntered := true} == true)

-- other chapter action while pending (P01): P01 bars only 1785.31 suits
#guard (actionBarred {defendantIsAgencyOrUser := true, newActionUnderSection1785_31 := false, federalActionPending := true} == false)

-- other chapter action after judgment (P02): final judgment bars any chapter action
#guard (actionBarred {defendantIsAgencyOrUser := true, newActionUnderSection1785_31 := false, federalFinalJudgmentEntered := true} == true)

-- other chapter action, nothing federal (P02): no bar
#guard (actionBarred {defendantIsAgencyOrUser := true, newActionUnderSection1785_31 := false} == false)

-- 1785.31, pending and judgment (P01 P02): either bar applies
#guard (actionBarred {defendantIsAgencyOrUser := true, newActionUnderSection1785_31 := true, federalActionPending := true, federalFinalJudgmentEntered := true} == true)

-- other action, pending and judgment (P02): judgment bars
#guard (actionBarred {defendantIsAgencyOrUser := true, newActionUnderSection1785_31 := false, federalActionPending := true, federalFinalJudgmentEntered := true} == true)

-- not agency or user, pending (P01): section covers only agencies or users
#guard (actionBarred {defendantIsAgencyOrUser := false, newActionUnderSection1785_31 := true, federalActionPending := true} == false)

-- not agency or user, judgment (P02): section covers only agencies or users
#guard (actionBarred {defendantIsAgencyOrUser := false, newActionUnderSection1785_31 := false, federalFinalJudgmentEntered := true} == false)

-- default case (P01 P02): no conditions
#guard (actionBarred {} == false)

-- agency only, no federal action (P01): no federal action
#guard (decide (actionBarred {defendantIsAgencyOrUser := true} = false))

end CaliforniaLaw.CIV.S1785_34
