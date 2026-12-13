/-!
# Code of Civil Procedure § 404.4

Status: **passed**

## The law

Stats. 1996, Ch. 713, Sec. 6 (SB 1726, 1995-96 session). In force from 1996-09-23.

**P01** The presiding judge of any court in which there is pending an action sharing a common question of fact or law with actions coordinated pursuant to Section 404, on the court’s own motion or the motion of any party supported by an affidavit stating facts showing that the action meets the standards specified in Section 404.1, or all the parties plaintiff or defendant in any such action, supported by an affidavit stating facts showing that the action meets the standards specified in Section 404.1, may request the judge assigned to hear the coordinated actions for
an order coordinating the action.

**P02** Coordination of the action shall be determined under the standards specified in Section 404.1.
-/

/-!
## Choices made where the text is open

- P01 affidavit scope: I read "supported by an affidavit" as applying to a party's motion and to the joint request by all parties, but not to the court's own motion. It could be read as applying to all three.
- P01 "any party" vs "all the parties": one party's supported motion is enough; a joint request by all parties is a separate path.
- Court's own motion without an affidavit: unclear whether "supported by an affidavit" modifies only the party motion or also the court's own motion.
-/

/-!
## Points a checker marked as unclear or missing

- 'all the parties plaintiff or defendant' is read as a third kind of motion that needs an affidavit. Under the code this route is redundant with 'any party', which is harmless.
-/

namespace CaliforniaLaw.CCP.S404_4

/-- Facts about a request to coordinate an additional action (P01, P02). -/
structure Case where
  /-- The action is pending in the court whose presiding judge would make the request (P01). -/
  pendingInCourt : Bool := false
  /-- The action shares a common question of fact or law with actions coordinated under Section 404 (P01). -/
  sharesCommonQuestion : Bool := false
  /-- The request is made by the presiding judge on the court's own motion (P01). -/
  ownMotion : Bool := false
  /-- The request follows a motion of a party (P01). -/
  motionOfParty : Bool := false
  /-- The request follows a joint request by all the parties plaintiff or defendant in the action (P01). -/
  allPartiesJoin : Bool := false
  /-- An affidavit states facts showing the action meets the Section 404.1 standards (P01). -/
  affidavitShowingStandards : Bool := false
  deriving DecidableEq, Repr

/-- True if the presiding judge may request the judge assigned to the coordinated actions for an order coordinating the action (P01). Does not cover whether coordination is granted, which is decided under Section 404.1 standards (P02). -/
-- P01: "The presiding judge of any court in which there is pending an action sharing a
-- common question of fact or law with actions coordinated pursuant to Section 404, on the
-- court's own motion or the motion of any party supported by an affidavit stating facts
-- showing that the action meets the standards specified in Section 404.1, or all the
-- parties plaintiff or defendant in any such action, supported by an affidavit ..., may
-- request the judge assigned to hear the coordinated actions for an order coordinating
-- the action."
-- Reading: the affidavit is needed for a party motion or a joint request, not for the
-- court's own motion.
def mayRequestCoordination (c : Case) : Bool :=
  c.pendingInCourt && c.sharesCommonQuestion
    && (c.ownMotion || ((c.motionOfParty || c.allPartiesJoin) && c.affidavitShowingStandards))

#guard mayRequestCoordination { pendingInCourt := true, sharesCommonQuestion := true, ownMotion := true } == true
#guard mayRequestCoordination { pendingInCourt := true, sharesCommonQuestion := true, motionOfParty := true, affidavitShowingStandards := true } == true
#guard mayRequestCoordination { pendingInCourt := true, sharesCommonQuestion := true, motionOfParty := true } == false
#guard mayRequestCoordination { pendingInCourt := true, sharesCommonQuestion := true, allPartiesJoin := true, affidavitShowingStandards := true } == true
#guard mayRequestCoordination { pendingInCourt := true, sharesCommonQuestion := true, allPartiesJoin := true } == false
#guard mayRequestCoordination { pendingInCourt := true, sharesCommonQuestion := true } == false
#guard mayRequestCoordination { pendingInCourt := false, sharesCommonQuestion := true, ownMotion := true } == false
#guard mayRequestCoordination { pendingInCourt := true, sharesCommonQuestion := false, ownMotion := true } == false
#guard mayRequestCoordination { pendingInCourt := true, sharesCommonQuestion := true, affidavitShowingStandards := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- own motion with affidavit (P01): court's own motion
#guard (mayRequestCoordination {pendingInCourt := true, sharesCommonQuestion := true, ownMotion := true, affidavitShowingStandards := true} == true)

-- party motion with affidavit (P01): party motion supported by affidavit
#guard (mayRequestCoordination {pendingInCourt := true, sharesCommonQuestion := true, motionOfParty := true, affidavitShowingStandards := true} == true)

-- party motion without affidavit (P01): party motion must be supported by affidavit
#guard (mayRequestCoordination {pendingInCourt := true, sharesCommonQuestion := true, motionOfParty := true} == false)

-- all parties with affidavit (P01): all parties plaintiff or defendant with affidavit
#guard (mayRequestCoordination {pendingInCourt := true, sharesCommonQuestion := true, allPartiesJoin := true, affidavitShowingStandards := true} == true)

-- all parties without affidavit (P01): affidavit required
#guard (mayRequestCoordination {pendingInCourt := true, sharesCommonQuestion := true, allPartiesJoin := true} == false)

-- no common question (P01): must share common question with coordinated actions
#guard (mayRequestCoordination {pendingInCourt := true, sharesCommonQuestion := false, motionOfParty := true, affidavitShowingStandards := true} == false)

-- not pending (P01): action must be pending in the court
#guard (mayRequestCoordination {pendingInCourt := false, sharesCommonQuestion := true, motionOfParty := true, affidavitShowingStandards := true} == false)

-- no motion at all (P01): no own motion, party motion, or joint request
#guard (mayRequestCoordination {pendingInCourt := true, sharesCommonQuestion := true, affidavitShowingStandards := true} == false)

-- own motion not pending (P01): not pending
#guard (mayRequestCoordination {pendingInCourt := false, sharesCommonQuestion := true, ownMotion := true, affidavitShowingStandards := true} == false)

-- own motion no common question (P01): no common question
#guard (mayRequestCoordination {pendingInCourt := true, sharesCommonQuestion := false, ownMotion := true, affidavitShowingStandards := true} == false)

-- all routes with affidavit (P01): any route suffices
#guard (mayRequestCoordination {pendingInCourt := true, sharesCommonQuestion := true, ownMotion := true, motionOfParty := true, allPartiesJoin := true, affidavitShowingStandards := true} == true)

-- all false (P01): nothing met
#guard (mayRequestCoordination {} == false)

end CaliforniaLaw.CCP.S404_4
