/-!
# Labor Code § 1164.9

Status: **passed**

## The law

Stats. 2002, Ch. 1145, Sec. 2 (SB 1156, 2001-02 session). In force from 2003-01-01.

**P01** No court of this state, except the court of appeal or the Supreme Court, to the extent specified in this article, shall have jurisdiction to review, reverse, correct, or annul any order or decision of the board to suspend or delay the execution or operation thereof, or to enjoin, restrain, or interfere with the board in the performance of its official duties, as provided by law and the rules of court.
-/

/-!
## Choices made where the text is open

- "to suspend or delay the execution or operation thereof" could attach only to "order or decision of the board" (a board order that itself suspends or delays) or be a separate barred action (a court suspending or delaying a board order). I used the header's reading: a separate barred action.
- "as provided by law and the rules of court" is not modelled; should it narrow the bar?
- The extent specified "in this article" is not in this section, so `withinArticleExtent` is taken as given.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says nothing about actions that are not among the three listed. The code returns true (not restricted by this section) for those. That fairly reads 'this section does not bar it', but it does not affirmatively grant jurisdiction.
-/

namespace CaliforniaLaw.LAB.S1164_9

/-- Which court is asked to act (P01). -/
inductive CourtKind where
  /-- The Supreme Court. -/
  | supremeCourt
  /-- A court of appeal. -/
  | courtOfAppeal
  /-- Any other court of this state (superior, municipal, etc.). -/
  | otherCourt
  deriving DecidableEq, Repr

/-- What the court is asked to do regarding the board (P01). -/
inductive Action where
  /-- Review, reverse, correct, or annul an order or decision of the board. -/
  | reviewOrDecision
  /-- Suspend or delay the execution or operation of a board order or decision. -/
  | suspendOrDelay
  /-- Enjoin, restrain, or interfere with the board in performing its official duties. -/
  | enjoinOrInterfere
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- One request made to a court (P01). -/
structure Case where
  /-- The kind of court (P01). -/
  court : CourtKind := CourtKind.otherCourt
  /-- The action sought (P01). -/
  action : Action := Action.other
  /-- True if the Supreme Court or court of appeal is acting to the extent this article specifies (P01). A single yes/no because the article is not in this section. -/
  withinArticleExtent : Bool := false
  deriving DecidableEq, Repr

/-- True if the court has jurisdiction to take the action against the board under P01 (true for action `other`; true for the two higher courts only when `withinArticleExtent`). Does not cover merits or the contents of the article. -/
-- "No court of this state, except the court of appeal or the Supreme Court, to the extent
-- specified in this article, shall have jurisdiction to review, reverse, correct, or annul any
-- order or decision of the board to suspend or delay the execution or operation thereof, or to
-- enjoin, restrain, or interfere with the board in the performance of its official duties"
-- Plainest reading: the three restricted actions are barred to every court except the two
-- higher courts acting within the article's extent; any other action is not restricted.
def hasJurisdiction (c : Case) : Bool :=
  match c.action with
  | Action.other => true
  | _ =>
    match c.court with
    | CourtKind.otherCourt => false
    | _ => c.withinArticleExtent

#guard hasJurisdiction { court := CourtKind.otherCourt, action := Action.reviewOrDecision } == false
#guard hasJurisdiction { court := CourtKind.otherCourt, action := Action.other } == true
#guard hasJurisdiction { court := CourtKind.supremeCourt, action := Action.reviewOrDecision, withinArticleExtent := true } == true
#guard hasJurisdiction { court := CourtKind.supremeCourt, action := Action.reviewOrDecision, withinArticleExtent := false } == false
#guard hasJurisdiction { court := CourtKind.courtOfAppeal, action := Action.suspendOrDelay, withinArticleExtent := true } == true
#guard hasJurisdiction { court := CourtKind.courtOfAppeal, action := Action.enjoinOrInterfere, withinArticleExtent := false } == false
#guard hasJurisdiction { court := CourtKind.otherCourt, action := Action.enjoinOrInterfere, withinArticleExtent := true } == false
#guard hasJurisdiction { court := CourtKind.supremeCourt, action := Action.other } == true
#guard hasJurisdiction { court := CourtKind.otherCourt, action := Action.suspendOrDelay } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- other court reviews board order (P01): no court except appeal/Supreme has jurisdiction to review a board decision
#guard (hasJurisdiction { court := CourtKind.otherCourt, action := Action.reviewOrDecision } == false)

-- other court suspends board order (P01): no other court may suspend or delay a board order
#guard (hasJurisdiction { court := CourtKind.otherCourt, action := Action.suspendOrDelay } == false)

-- other court enjoins board (P01): no other court may enjoin or interfere with the board
#guard (hasJurisdiction { court := CourtKind.otherCourt, action := Action.enjoinOrInterfere } == false)

-- other court, other action (P01): the bar covers only the listed actions
#guard (hasJurisdiction { court := CourtKind.otherCourt, action := Action.other } == true)

-- other court with article-extent flag still barred (P01): exception covers only the court of appeal and the Supreme Court
#guard (hasJurisdiction { court := CourtKind.otherCourt, action := Action.reviewOrDecision, withinArticleExtent := true } == false)

-- Supreme Court reviews within article (P01): excepted court acting to the extent specified
#guard (hasJurisdiction { court := CourtKind.supremeCourt, action := Action.reviewOrDecision, withinArticleExtent := true } == true)

-- Supreme Court reviews outside article (P01): exception only to the extent specified in the article
#guard (hasJurisdiction { court := CourtKind.supremeCourt, action := Action.reviewOrDecision, withinArticleExtent := false } == false)

-- Court of appeal suspends within article (P01): excepted court acting to the extent specified
#guard (hasJurisdiction { court := CourtKind.courtOfAppeal, action := Action.suspendOrDelay, withinArticleExtent := true } == true)

-- Court of appeal suspends outside article (P01): outside the article's extent the bar applies
#guard (hasJurisdiction { court := CourtKind.courtOfAppeal, action := Action.suspendOrDelay, withinArticleExtent := false } == false)

-- Court of appeal enjoins within article (P01): excepted court acting to the extent specified
#guard (hasJurisdiction { court := CourtKind.courtOfAppeal, action := Action.enjoinOrInterfere, withinArticleExtent := true } == true)

-- Supreme Court enjoins outside article (P01): outside the article's extent the bar applies
#guard (hasJurisdiction { court := CourtKind.supremeCourt, action := Action.enjoinOrInterfere, withinArticleExtent := false } == false)

-- Supreme Court other action outside article (P01): unlisted actions are not barred
#guard (hasJurisdiction { court := CourtKind.supremeCourt, action := Action.other, withinArticleExtent := false } == true)

-- Court of appeal other action within article (P01): unlisted actions are not barred
#guard (hasJurisdiction { court := CourtKind.courtOfAppeal, action := Action.other, withinArticleExtent := true } == true)

-- Court of appeal reviews outside article (P01): outside the article's extent the bar applies
#guard (hasJurisdiction { court := CourtKind.courtOfAppeal, action := Action.reviewOrDecision, withinArticleExtent := false } == false)

end CaliforniaLaw.LAB.S1164_9
