/-!
# Code of Civil Procedure § 484.100

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 34. In force from 1983-07-01.

**P01** The court’s determinations under this chapter shall have no effect on the determination of any issues in the action other than issues relevant to proceedings under this chapter nor shall they affect the rights of the plaintiff or defendant in any other action arising out of the same claim of the plaintiff or defendant.

**P02** The court’s determinations under this chapter shall not be given in evidence nor referred to at the trial of any such action.
-/

/-!
## Choices made where the text is open

- If an issue is relevant to chapter proceedings but the question is about rights in another action on the same claim, the bar on other actions is read as winning (no effect). Please confirm.
- A determination not made under this chapter is outside this section. determinationHasEffect returns false for it, and mayBeGivenInEvidence returns true (not barred by this section).
- "Any such action" in P02 is read as the action in which the chapter's determinations were made, or one on the same claim. The header has a single flag for this.
- An issue that is relevant to chapter proceedings but arises in another action on the same claim: P01 allows one and bars the other.
- A determination not made under this chapter: the section says nothing about its effect or use in evidence.
- Use of the determination other than at trial: P02 only bars evidence or reference at trial; whether the function should return true is not settled.
- A chapter-relevant issue at the trial itself: whether the P02 evidence bar limits the P01 effect.
-/

/-!
## Points a checker marked as unclear or missing

- When an issue is relevant to chapter proceedings but arises in another action on the same claim, the code gives the determination no effect. That is a fair reconciliation of the two clauses of P01.
-/

namespace CaliforniaLaw.CCP.S484_100

/-- Facts about the effect of a court's determination under the attachment chapter, under CCP 484.100. -/
structure Case where
  /-- The determination was made by the court under this chapter (P01, P02). -/
  determinationUnderThisChapter : Bool := true
  /-- The issue to be decided is relevant to proceedings under this chapter (P01). -/
  issueRelevantToChapterProceedings : Bool := false
  /-- The other proceeding is an action arising out of the same claim of the plaintiff or defendant, and the question is about the rights of plaintiff or defendant there (P01). -/
  otherActionOnSameClaim : Bool := false
  /-- The question concerns giving the determination in evidence or referring to it at the trial of such an action (P02). -/
  atTrialOfSuchAction : Bool := false
  deriving DecidableEq, Repr

/-- True if the determination has any effect on the issue or rights in question (P01): only on issues relevant to proceedings under this chapter. False for other issues in the action and rights in any other action on the same claim. -/
-- "The court's determinations under this chapter shall have no effect on the determination
-- of any issues in the action other than issues relevant to proceedings under this chapter
-- nor shall they affect the rights of the plaintiff or defendant in any other action arising
-- out of the same claim"
-- Reading: if both flags are set, the "nor" bar on other actions wins (no effect).
def determinationHasEffect (c : Case) : Bool :=
  c.determinationUnderThisChapter && c.issueRelevantToChapterProceedings && !c.otherActionOnSameClaim

/-- True if the determination may be given in evidence or referred to at the trial (P02). Does NOT cover other uses. -/
-- "The court's determinations under this chapter shall not be given in evidence nor
-- referred to at the trial of any such action."
def mayBeGivenInEvidence (c : Case) : Bool :=
  !(c.determinationUnderThisChapter && c.atTrialOfSuchAction)

#guard determinationHasEffect { issueRelevantToChapterProceedings := true } == true
#guard determinationHasEffect {} == false
#guard determinationHasEffect { issueRelevantToChapterProceedings := true, otherActionOnSameClaim := true } == false
#guard determinationHasEffect { otherActionOnSameClaim := true } == false
#guard determinationHasEffect { determinationUnderThisChapter := false, issueRelevantToChapterProceedings := true } == false
#guard mayBeGivenInEvidence { atTrialOfSuchAction := true } == false
#guard mayBeGivenInEvidence { atTrialOfSuchAction := false } == true
#guard mayBeGivenInEvidence { determinationUnderThisChapter := false, atTrialOfSuchAction := true } == true
#guard mayBeGivenInEvidence {} == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- issue relevant to chapter proceedings (P01): effect allowed on issues relevant to chapter proceedings
#guard (determinationHasEffect {determinationUnderThisChapter := true, issueRelevantToChapterProceedings := true, otherActionOnSameClaim := false, atTrialOfSuchAction := false} == true)

-- other issue in the action (P01): no effect on other issues
#guard (determinationHasEffect {determinationUnderThisChapter := true, issueRelevantToChapterProceedings := false, otherActionOnSameClaim := false, atTrialOfSuchAction := false} == false)

-- rights in other action on same claim (P01): shall not affect rights in other action
#guard (determinationHasEffect {determinationUnderThisChapter := true, issueRelevantToChapterProceedings := false, otherActionOnSameClaim := true, atTrialOfSuchAction := false} == false)

-- other action at trial (P01): no effect
#guard (determinationHasEffect {determinationUnderThisChapter := true, issueRelevantToChapterProceedings := false, otherActionOnSameClaim := true, atTrialOfSuchAction := true} == false)

-- other issue at trial (P01): no effect on non-chapter issues
#guard (determinationHasEffect {determinationUnderThisChapter := true, issueRelevantToChapterProceedings := false, otherActionOnSameClaim := false, atTrialOfSuchAction := true} == false)

-- evidence at trial of the action (P02): not given in evidence at trial
#guard (mayBeGivenInEvidence {determinationUnderThisChapter := true, issueRelevantToChapterProceedings := false, otherActionOnSameClaim := false, atTrialOfSuchAction := true} == false)

-- evidence at trial, chapter-relevant issue (P02): not given in evidence at trial
#guard (mayBeGivenInEvidence {determinationUnderThisChapter := true, issueRelevantToChapterProceedings := true, otherActionOnSameClaim := false, atTrialOfSuchAction := true} == false)

-- evidence at trial of other action (P02): any such action
#guard (mayBeGivenInEvidence {determinationUnderThisChapter := true, issueRelevantToChapterProceedings := false, otherActionOnSameClaim := true, atTrialOfSuchAction := true} == false)

-- evidence at trial, both flags (P02): not referred to at trial
#guard (mayBeGivenInEvidence {determinationUnderThisChapter := true, issueRelevantToChapterProceedings := true, otherActionOnSameClaim := true, atTrialOfSuchAction := true} == false)

-- effect yes but no trial evidence (P01 P02): chapter-relevant effect; still barred at trial
#guard (determinationHasEffect {issueRelevantToChapterProceedings := true} == true && mayBeGivenInEvidence {issueRelevantToChapterProceedings := true, atTrialOfSuchAction := true} == false)

-- other action: no effect and no evidence (P01 P02): both bars
#guard (determinationHasEffect {otherActionOnSameClaim := true} == false && mayBeGivenInEvidence {otherActionOnSameClaim := true, atTrialOfSuchAction := true} == false)

-- default case no effect (P01): issue not relevant to chapter proceedings
#guard (determinationHasEffect {} == false)

end CaliforniaLaw.CCP.S484_100
