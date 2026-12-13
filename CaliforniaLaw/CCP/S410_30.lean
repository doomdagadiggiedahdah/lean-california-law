/-!
# Code of Civil Procedure § 410.30

Status: **passed**

## The law

Stats. 1972, Ch. 601. In force from between 1972-01-01 and 1974-01-01 (exact day not in files).

**P01** (a) When a court upon motion of a party or its own motion finds that in the interest of substantial justice an action should be heard in a forum outside this state, the court shall stay or dismiss the action in whole or in part on any conditions that may be just.

**P02** (b) The provisions of Section 418.10 do not apply to a motion to stay or dismiss the action by a defendant who has made a general appearance.
-/

/-!
## Choices made where the text is open

- P02 only says Section 418.10 does not apply to a general-appearing defendant's motion. We return true (applies) for every other motion, though the text does not say so. Please confirm.
- P01 "stay or dismiss" and "any conditions that may be just" are left to the court; the rule only models the duty that follows the finding.
- Whether Section 418.10 applies to a motion by a defendant who has NOT made a general appearance; P02 only says when it does not apply.
- Whether 418.10 applies to a motion by a non-defendant; P02 is silent.
-/

/-!
## Points a checker marked as unclear or missing

- for motions other than one by a generally-appearing defendant, section418_10Applies returns true. P02 is silent on those motions, so 'true' is an inference, not something the text states.
-/

namespace CaliforniaLaw.CCP.S410_30

/-- Facts about a motion or court finding to stay or dismiss an action in favor of a forum outside California. -/
structure Case where
  /-- The court finds, on a party's motion or its own motion, that in the interest of substantial justice the action should be heard in a forum outside this state. This is the court's judgment, entered as one yes/no field (P01). -/
  courtFindsOutsideForumJustified : Bool := false
  /-- The motion to stay or dismiss is made by a defendant (P02). -/
  motionByDefendant : Bool := false
  /-- That defendant has made a general appearance (P02). -/
  defendantMadeGeneralAppearance : Bool := false
  deriving DecidableEq, Repr

/-- True if the court is required to stay or dismiss the action, in whole or in part, because of the finding (P01). Does not cover which conditions the court imposes, or whether to stay or dismiss. -/
/- "When a court upon motion of a party or its own motion finds that in the interest of substantial justice an action should be heard in a forum outside this state, the court shall stay or dismiss the action in whole or in part on any conditions that may be just." -/
def mustStayOrDismiss (c : Case) : Bool :=
  c.courtFindsOutsideForumJustified

/-- True if Section 418.10 (its procedure for motions) applies to this motion to stay or dismiss; false for a defendant who has made a general appearance (P02). Does not cover motions by someone other than a defendant, to which P02 says nothing. -/
/- "The provisions of Section 418.10 do not apply to a motion to stay or dismiss the action by a defendant who has made a general appearance."
   Plainest reading: for any other motion we return true (P02 says nothing; see the open points above). -/
def section418_10Applies (c : Case) : Bool :=
  !(c.motionByDefendant && c.defendantMadeGeneralAppearance)

#guard mustStayOrDismiss { courtFindsOutsideForumJustified := true } == true
#guard mustStayOrDismiss {} == false
#guard mustStayOrDismiss { motionByDefendant := true, defendantMadeGeneralAppearance := true } == false
#guard section418_10Applies { motionByDefendant := true, defendantMadeGeneralAppearance := true } == false
#guard section418_10Applies { motionByDefendant := true, defendantMadeGeneralAppearance := false } == true
#guard section418_10Applies { motionByDefendant := false, defendantMadeGeneralAppearance := true } == true
#guard section418_10Applies {} == true
#guard section418_10Applies { courtFindsOutsideForumJustified := true, motionByDefendant := true, defendantMadeGeneralAppearance := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- finding made (P01): court shall stay or dismiss
#guard (mustStayOrDismiss {courtFindsOutsideForumJustified := true} == true)

-- no finding (P01): duty arises only on the finding
#guard (mustStayOrDismiss {courtFindsOutsideForumJustified := false} == false)

-- finding, defendant with general appearance (P01 P02): general appearance does not bar 410.30 relief
#guard (mustStayOrDismiss {courtFindsOutsideForumJustified := true, motionByDefendant := true, defendantMadeGeneralAppearance := true} == true)

-- finding, defendant motion (P01): motion of a party
#guard (mustStayOrDismiss {courtFindsOutsideForumJustified := true, motionByDefendant := true} == true)

-- no finding, defendant with general appearance (P01): no finding
#guard (mustStayOrDismiss {courtFindsOutsideForumJustified := false, motionByDefendant := true, defendantMadeGeneralAppearance := true} == false)

-- no finding, defendant motion (P01): no finding
#guard (mustStayOrDismiss {courtFindsOutsideForumJustified := false, motionByDefendant := true} == false)

-- finding, general appearance flag only (P01): finding suffices
#guard (mustStayOrDismiss {courtFindsOutsideForumJustified := true, defendantMadeGeneralAppearance := true} == true)

-- no finding, general appearance flag only (P01): no finding
#guard (mustStayOrDismiss {courtFindsOutsideForumJustified := false, defendantMadeGeneralAppearance := true} == false)

-- 418.10 general appearance (P02): 418.10 does not apply to defendant who generally appeared
#guard (section418_10Applies {motionByDefendant := true, defendantMadeGeneralAppearance := true} == false)

-- 418.10 general appearance with finding (P02): finding does not change P02
#guard (section418_10Applies {courtFindsOutsideForumJustified := true, motionByDefendant := true, defendantMadeGeneralAppearance := true} == false)

-- combined: must dismiss but 418.10 inapplicable (P01 P02): both rules apply together
#guard ((mustStayOrDismiss {courtFindsOutsideForumJustified := true, motionByDefendant := true, defendantMadeGeneralAppearance := true} && !section418_10Applies {courtFindsOutsideForumJustified := true, motionByDefendant := true, defendantMadeGeneralAppearance := true}) == true)

-- combined: no finding, 418.10 inapplicable (P01 P02): no finding and general appearance
#guard ((mustStayOrDismiss {motionByDefendant := true, defendantMadeGeneralAppearance := true} || section418_10Applies {motionByDefendant := true, defendantMadeGeneralAppearance := true}) == false)

end CaliforniaLaw.CCP.S410_30
