/-!
# Code of Civil Procedure § 116.531

Status: **passed**

## The law

Stats. 1990, Ch. 1683, Sec. 5 (AB 3916, 1989-90 session). In force from 1991-01-01.

**P01** Nothing in this article shall prevent a representative of an insurer or other expert in the matter before the small claims court from rendering assistance to a party in the litigation except during the conduct of the hearing, either before or after the commencement of the action, unless otherwise prohibited by law; nor shall anything in this article prevent those individuals from testifying to facts of which they have personal knowledge and about which they are competent to testify.
-/

/-!
## Choices made where the text is open

- Does "unless otherwise prohibited by law" also limit the testimony clause after the semicolon, or only the assistance clause? I applied it only to assistance.
- Is "except during the conduct of the hearing" meant to bar assistance only during the hearing itself? I read it that way (before commencement and after commencement outside the hearing are allowed).
- Does testifying require the person to be an insurer representative or expert ("those individuals")? I required it.
- The section only says what the article does not prevent; for people or situations outside it (non-experts, during the hearing, no personal knowledge) it does not say the article affirmatively prevents them. The false answers above follow the function's design of treating the safe harbor as the test.
-/

/-!
## Points a checker marked as unclear or missing

- 'unless otherwise prohibited by law' appears in the assistance clause. The code does not apply it to testimony, which is a fair reading of the sentence structure.
- The code allows testimony during the hearing even though assistance during the hearing is excluded. This is a fair reading, since testimony is a separate 'nor shall' clause.
-/

namespace CaliforniaLaw.CCP.S116_531

/-- When the assistance is given relative to the small claims hearing (P01). -/
inductive Timing where
  /-- Before the action is commenced. -/
  | beforeAction
  /-- After commencement but outside the conduct of the hearing. -/
  | afterCommencementOutsideHearing
  /-- During the conduct of the hearing. -/
  | duringHearing
  deriving DecidableEq, Repr

structure Case where
  /-- The person is a representative of an insurer or other expert in the matter before the small claims court (P01). -/
  isInsurerRepOrExpert : Bool := false
  /-- When the assistance to a party is rendered (P01). -/
  assistTiming : Timing := Timing.beforeAction
  /-- Some other law prohibits the assistance (P01, "unless otherwise prohibited by law"). -/
  assistProhibitedByOtherLaw : Bool := false
  /-- The person seeks to testify to facts of which they have personal knowledge (P01). -/
  hasPersonalKnowledge : Bool := false
  /-- The person is competent to testify about those facts (P01). -/
  isCompetentToTestify : Bool := false
  deriving DecidableEq, Repr

/-- True if this article does NOT prevent the person from rendering assistance to a party (P01). Does not cover other rules on who may appear at hearings. -/
-- "Nothing in this article shall prevent a representative of an insurer or other expert in the
-- matter before the small claims court from rendering assistance to a party in the litigation
-- except during the conduct of the hearing, either before or after the commencement of the
-- action, unless otherwise prohibited by law"
-- Reading: "unless otherwise prohibited by law" attaches to the assistance clause.
def assistanceNotBarred (c : Case) : Bool :=
  c.isInsurerRepOrExpert && c.assistTiming != Timing.duringHearing && !c.assistProhibitedByOtherLaw

/-- True if this article does NOT prevent the person from testifying (P01). Does not cover admissibility under other rules. -/
-- "nor shall anything in this article prevent those individuals from testifying to facts of which
-- they have personal knowledge and about which they are competent to testify."
-- Reading: "unless otherwise prohibited by law" is NOT applied to testimony.
def testimonyNotBarred (c : Case) : Bool :=
  c.isInsurerRepOrExpert && c.hasPersonalKnowledge && c.isCompetentToTestify

#guard assistanceNotBarred ({ isInsurerRepOrExpert := true } : Case) == true
#guard assistanceNotBarred ({ isInsurerRepOrExpert := true, assistTiming := Timing.afterCommencementOutsideHearing } : Case) == true
#guard assistanceNotBarred ({ isInsurerRepOrExpert := true, assistTiming := Timing.duringHearing } : Case) == false
#guard assistanceNotBarred ({ isInsurerRepOrExpert := true, assistProhibitedByOtherLaw := true } : Case) == false
#guard assistanceNotBarred ({ isInsurerRepOrExpert := false } : Case) == false
#guard testimonyNotBarred ({ isInsurerRepOrExpert := true, hasPersonalKnowledge := true, isCompetentToTestify := true } : Case) == true
#guard testimonyNotBarred ({ isInsurerRepOrExpert := true, hasPersonalKnowledge := false, isCompetentToTestify := true } : Case) == false
#guard testimonyNotBarred ({ isInsurerRepOrExpert := true, hasPersonalKnowledge := true, isCompetentToTestify := false } : Case) == false
#guard testimonyNotBarred ({ isInsurerRepOrExpert := false, hasPersonalKnowledge := true, isCompetentToTestify := true } : Case) == false
#guard testimonyNotBarred ({ isInsurerRepOrExpert := true, assistTiming := Timing.duringHearing, hasPersonalKnowledge := true, isCompetentToTestify := true } : Case) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- expert assists before action (P01): before commencement, not during hearing
#guard (assistanceNotBarred {isInsurerRepOrExpert := true, assistTiming := Timing.beforeAction} == true)

-- expert assists after commencement outside hearing (P01): after commencement, not during hearing
#guard (assistanceNotBarred {isInsurerRepOrExpert := true, assistTiming := Timing.afterCommencementOutsideHearing} == true)

-- expert assists during hearing (P01): except during the conduct of the hearing
#guard (assistanceNotBarred {isInsurerRepOrExpert := true, assistTiming := Timing.duringHearing} == false)

-- assistance prohibited by other law (P01): unless otherwise prohibited by law
#guard (assistanceNotBarred {isInsurerRepOrExpert := true, assistTiming := Timing.beforeAction, assistProhibitedByOtherLaw := true} == false)

-- prohibited and during hearing (P01): both exceptions apply
#guard (assistanceNotBarred {isInsurerRepOrExpert := true, assistTiming := Timing.duringHearing, assistProhibitedByOtherLaw := true} == false)

-- not an insurer rep or expert (P01): protection only for insurer reps or experts
#guard (assistanceNotBarred {isInsurerRepOrExpert := false, assistTiming := Timing.beforeAction} == false)

-- assistance needs no personal knowledge (P01): knowledge and competence only condition testimony
#guard (assistanceNotBarred {isInsurerRepOrExpert := true, assistTiming := Timing.afterCommencementOutsideHearing, hasPersonalKnowledge := false, isCompetentToTestify := false} == true)

-- expert testifies with knowledge and competence (P01): nor shall anything prevent testifying
#guard (testimonyNotBarred {isInsurerRepOrExpert := true, hasPersonalKnowledge := true, isCompetentToTestify := true} == true)

-- no personal knowledge (P01): facts of which they have personal knowledge
#guard (testimonyNotBarred {isInsurerRepOrExpert := true, hasPersonalKnowledge := false, isCompetentToTestify := true} == false)

-- not competent (P01): about which they are competent to testify
#guard (testimonyNotBarred {isInsurerRepOrExpert := true, hasPersonalKnowledge := true, isCompetentToTestify := false} == false)

-- testifier not insurer rep or expert (P01): those individuals refers to insurer reps or experts
#guard (testimonyNotBarred {isInsurerRepOrExpert := false, hasPersonalKnowledge := true, isCompetentToTestify := true} == false)

-- testimony during hearing (P01): hearing exception applies to assistance, not testimony
#guard (testimonyNotBarred {isInsurerRepOrExpert := true, assistTiming := Timing.duringHearing, hasPersonalKnowledge := true, isCompetentToTestify := true} == true)

-- testimony when assistance prohibited by other law (P01): prohibition of assistance does not reach testimony clause
#guard (testimonyNotBarred {isInsurerRepOrExpert := true, assistTiming := Timing.duringHearing, assistProhibitedByOtherLaw := true, hasPersonalKnowledge := true, isCompetentToTestify := true} == true)

end CaliforniaLaw.CCP.S116_531
