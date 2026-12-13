/-!
# Code of Civil Procedure § 116.725

Status: **passed**

## The law

Stats. 2005, Ch. 706, Sec. 7 (AB 1742, 2005-06 session). In force from 2006-01-01.

**P01** (a) A motion to correct a clerical error in a judgment or to set aside and vacate a judgment on the ground of an incorrect or erroneous legal basis for the decision may be made as follows:

**P02** (1) By the court on its own motion at any time.

**P03** (2) By a party within 30 days after the clerk mails notice of entry of judgment to the parties.

**P04** (b) Each party
may file only one motion to correct a clerical error or to set aside and vacate the judgment on the ground of an incorrect or erroneous legal basis for the decision.
-/

/-!
## Choices made where the text is open

- P03: "within 30 days after the clerk mails notice" is read as inclusive: day 30 is allowed, day 31 is not.
- P04: "only one motion to correct ... or to set aside" is read as one motion in total per party (both kinds counted together), so any prior motion by the party blocks a new one. The text could also mean one of each kind; the header has a single counter.
- P04: The one-motion limit is applied only to parties; the court's own motion is not counted or limited.
- Header: the one-motion limit has no fact separating motions that were denied or withdrawn; every prior motion is counted.
-/

/-!
## Points a checker marked as unclear or missing

- the code counts motions of both kinds (clerical error, incorrect legal basis) against one per-party limit. That is a fair reading of P04's 'only one motion to correct ... or to set aside'.
- the model doesn't check whether the motion's ground is one of the two covered by P01.
-/

namespace CaliforniaLaw.CCP.S116_725

/-- Who is making the motion (P02, P03). -/
inductive Mover where
  /-- The court on its own motion (P02). -/
  | court
  /-- A party to the case (P03). -/
  | party
  deriving DecidableEq, Repr

/-- Facts about a motion to correct a clerical error in, or set aside and vacate, a small claims judgment on the ground of incorrect legal basis (P01-P04). -/
structure Case where
  /-- Who makes the motion (P02-P03). -/
  mover : Mover := Mover.party
  /-- Days elapsed from the clerk's mailing of notice of entry of judgment to the motion (P03). -/
  daysSinceNoticeMailed : Nat := 0
  /-- Number of such motions this party has already filed in the case (P04). -/
  priorMotionsByThisParty : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the motion may be made: 1 if allowed, 0 if not. Court: any time. Party: within 30 days after notice mailed and only if the party has filed no prior such motion. Does not cover whether the motion succeeds. -/
/- P02: "By the court on its own motion at any time."
   P03: "By a party within 30 days after the clerk mails notice of entry of judgment to the parties."
   P04: "Each party may file only one motion to correct a clerical error or to set aside and vacate the
   judgment on the ground of an incorrect or erroneous legal basis for the decision." -/
def motionAllowed (c : Case) : Nat :=
  match c.mover with
  | Mover.court => 1
  | Mover.party =>
    if c.daysSinceNoticeMailed ≤ 30 && c.priorMotionsByThisParty = 0 then 1 else 0

#guard motionAllowed { mover := Mover.court, daysSinceNoticeMailed := 500 } == 1
#guard motionAllowed { mover := Mover.court, daysSinceNoticeMailed := 500, priorMotionsByThisParty := 3 } == 1
#guard motionAllowed { mover := Mover.party, daysSinceNoticeMailed := 30 } == 1
#guard motionAllowed { mover := Mover.party, daysSinceNoticeMailed := 31 } == 0
#guard motionAllowed { mover := Mover.party, daysSinceNoticeMailed := 0 } == 1
#guard motionAllowed { mover := Mover.party, daysSinceNoticeMailed := 10, priorMotionsByThisParty := 1 } == 0
#guard motionAllowed { mover := Mover.party, daysSinceNoticeMailed := 29, priorMotionsByThisParty := 0 } == 1
#guard motionAllowed { mover := Mover.party, daysSinceNoticeMailed := 31, priorMotionsByThisParty := 1 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- court any time (P02): court on its own motion at any time
#guard (motionAllowed {mover := Mover.court, daysSinceNoticeMailed := 365} == 1)

-- court, prior motions irrelevant (P02 P04): one-motion limit is on parties
#guard (motionAllowed {mover := Mover.court, daysSinceNoticeMailed := 100, priorMotionsByThisParty := 1} == 1)

-- party day 30 (P03): within 30 days
#guard (motionAllowed {mover := Mover.party, daysSinceNoticeMailed := 30} == 1)

-- party day 31 (P03): late
#guard (motionAllowed {mover := Mover.party, daysSinceNoticeMailed := 31} == 0)

-- party day 29 (P03): within 30 days
#guard (motionAllowed {mover := Mover.party, daysSinceNoticeMailed := 29} == 1)

-- party day 0 (P03): within 30 days
#guard (motionAllowed {mover := Mover.party, daysSinceNoticeMailed := 0} == 1)

-- party second motion (P04): only one motion per party
#guard (motionAllowed {mover := Mover.party, daysSinceNoticeMailed := 10, priorMotionsByThisParty := 1} == 0)

-- party second motion and late (P03 P04): both bars
#guard (motionAllowed {mover := Mover.party, daysSinceNoticeMailed := 31, priorMotionsByThisParty := 1} == 0)

-- party third motion (P04): only one motion
#guard (motionAllowed {mover := Mover.party, daysSinceNoticeMailed := 5, priorMotionsByThisParty := 2} == 0)

-- default party (P03): party, day 0, no prior
#guard (motionAllowed {} == 1)

-- party day 30 with prior (P03 P04): only one motion
#guard (motionAllowed {mover := Mover.party, daysSinceNoticeMailed := 30, priorMotionsByThisParty := 1} == 0)

-- court day 0 (P02): any time
#guard (motionAllowed {mover := Mover.court} == 1)

end CaliforniaLaw.CCP.S116_725
