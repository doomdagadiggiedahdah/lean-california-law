/-!
# Labor Code § 1404

Status: **passed**

## The law

Stats. 2002, Ch. 780, Sec. 1 (AB 2957, 2001-02 session). In force from 2003-01-01.

**P01** A person, including a local government or an employee representative, seeking to establish liability against an employer may bring a civil action on behalf of the person, other persons similarly situated, or both, in any court of competent jurisdiction.

**P02** The court may award reasonable attorney’s fees as part of costs to any plaintiff who prevails in a civil action brought under this chapter.
-/

/-!
## Choices made where the text is open

- "Brought under this chapter" appears only in the fees sentence (P02). I did not require it for mayBringAction (P01). Should the right to sue also be limited to actions under this chapter?
- "Plaintiff who prevails": no rule on partial success is modelled; plaintiffPrevailed is taken as a given fact.
- Whether fees under P02 depend on the action meeting P01 (against an employer, competent court) when it was brought under the chapter and the plaintiff prevailed.
-/

namespace CaliforniaLaw.LAB.S1404

/-- Facts about one civil action under LAB 1404. -/
structure Case where
  /-- The plaintiff (a person, local government or employee representative) seeks to establish liability against an employer (P01). -/
  seeksLiabilityAgainstEmployer : Bool := false
  /-- The action is brought in a court of competent jurisdiction (P01). -/
  courtOfCompetentJurisdiction : Bool := false
  /-- The action is brought under this chapter (P02). -/
  broughtUnderChapter : Bool := false
  /-- The plaintiff prevailed in the action (P02). -/
  plaintiffPrevailed : Bool := false
  deriving DecidableEq, Repr

/-- True if the plaintiff may bring the civil action (on their own behalf, for others similarly situated, or both) (P01). Does NOT cover whether the claim succeeds. -/
-- "A person, including a local government or an employee representative, seeking to establish
-- liability against an employer may bring a civil action on behalf of the person, other persons
-- similarly situated, or both, in any court of competent jurisdiction."
def mayBringAction (c : Case) : Bool :=
  c.seeksLiabilityAgainstEmployer && c.courtOfCompetentJurisdiction

/-- True if the court is allowed (not required) to award reasonable attorney's fees as costs to the plaintiff (P02). Does NOT cover the amount or whether the court chooses to. -/
-- "The court may award reasonable attorney's fees as part of costs to any plaintiff who prevails
-- in a civil action brought under this chapter."
def courtMayAwardFees (c : Case) : Bool :=
  c.broughtUnderChapter && c.plaintiffPrevailed

-- Tests
#guard mayBringAction { seeksLiabilityAgainstEmployer := true, courtOfCompetentJurisdiction := true }
#guard !mayBringAction { seeksLiabilityAgainstEmployer := true }
#guard !mayBringAction { courtOfCompetentJurisdiction := true }
#guard !mayBringAction {}
#guard courtMayAwardFees { broughtUnderChapter := true, plaintiffPrevailed := true }
#guard !courtMayAwardFees { broughtUnderChapter := true }
#guard !courtMayAwardFees { plaintiffPrevailed := true }
#guard !courtMayAwardFees {}
#guard courtMayAwardFees { broughtUnderChapter := true, plaintiffPrevailed := true, seeksLiabilityAgainstEmployer := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- may bring (P01): against employer in competent court
#guard (mayBringAction {seeksLiabilityAgainstEmployer := true, courtOfCompetentJurisdiction := true} == true)

-- may bring, also under chapter and prevailed (P01): outcome irrelevant to bringing
#guard (mayBringAction {seeksLiabilityAgainstEmployer := true, courtOfCompetentJurisdiction := true, broughtUnderChapter := true, plaintiffPrevailed := true} == true)

-- not against employer (P01): must seek employer liability
#guard (mayBringAction {courtOfCompetentJurisdiction := true} == false)

-- incompetent court (P01): court of competent jurisdiction required
#guard (mayBringAction {seeksLiabilityAgainstEmployer := true} == false)

-- incompetent court even if under chapter (P01): court of competent jurisdiction required
#guard (mayBringAction {seeksLiabilityAgainstEmployer := true, broughtUnderChapter := true} == false)

-- nothing (P01): no facts
#guard (mayBringAction {} == false)

-- fees: prevailing under chapter (P02): prevailing plaintiff under chapter
#guard (courtMayAwardFees {seeksLiabilityAgainstEmployer := true, courtOfCompetentJurisdiction := true, broughtUnderChapter := true, plaintiffPrevailed := true} == true)

-- fees: did not prevail (P02): must prevail
#guard (courtMayAwardFees {seeksLiabilityAgainstEmployer := true, courtOfCompetentJurisdiction := true, broughtUnderChapter := true} == false)

-- fees: not under chapter (P02): action must be under this chapter
#guard (courtMayAwardFees {seeksLiabilityAgainstEmployer := true, courtOfCompetentJurisdiction := true, plaintiffPrevailed := true} == false)

-- fees: neither (P02): neither prevailed nor under chapter
#guard (courtMayAwardFees {seeksLiabilityAgainstEmployer := true, courtOfCompetentJurisdiction := true} == false)

-- fees: nothing (P02): no facts
#guard (courtMayAwardFees {} == false)

-- fees: prevailed only (P02): action must be under this chapter
#guard (courtMayAwardFees {plaintiffPrevailed := true} == false)

end CaliforniaLaw.LAB.S1404
