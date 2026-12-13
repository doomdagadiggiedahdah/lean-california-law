/-!
# Code of Civil Procedure § 391.2

Status: **passed**

## The law

Stats. 2012, Ch. 417, Sec. 2 (AB 2274, 2011-12 session). In force from 2013-01-01.

**P01** At the hearing upon the motion the court shall consider any evidence, written or oral, by witnesses or affidavit, as may be material to the ground of the motion.

**P02** Except for an order dismissing the litigation pursuant to subdivision (b) of Section 391.3, no determination made by the court in determining or ruling upon the motion shall be or be deemed to be a determination of any issue in the litigation or of the merits
thereof.
-/

/-!
## Choices made where the text is open

- P02 "Except for an order dismissing the litigation under 391.3(b)": the text only lifts the protection for that order. It does not say the order IS a merits determination. I returned 1 for it, which is the plainest reading. Please confirm.
-/

/-!
## Points a checker marked as unclear or missing

- P02 only takes a 391.3(b) dismissal order out of the 'not a merits determination' rule. It does not say such an order IS a merits determination, yet the code returns 1 for it. That is a fair reading of the exception.
- P01 (the court must consider material evidence, written or oral) is not modelled.
-/

namespace CaliforniaLaw.CCP.S391_2

/-- Kind of determination the court made on a vexatious-litigant motion (P02). -/
inductive Ruling where
  /-- An order dismissing the litigation under Section 391.3(b). -/
  | dismissalUnder3913b
  /-- Any other determination or ruling made in deciding the motion. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one determination made in ruling on the motion (P02). -/
structure Case where
  /-- The kind of determination made. -/
  ruling : Ruling := Ruling.other
  deriving DecidableEq, Repr

/-- 1 if the determination counts as a determination of an issue in the litigation or its merits, 0 if it does not (P02). Does not cover what evidence the court considers (P01). -/
-- P02: "Except for an order dismissing the litigation pursuant to subdivision (b) of Section 391.3, no
-- determination made by the court in determining or ruling upon the motion shall be or be deemed to be a
-- determination of any issue in the litigation or of the merits thereof."
-- Reading: the dismissal order is outside the protection, so it counts (1); all others do not (0).
def isMeritsDetermination (c : Case) : Nat :=
  match c.ruling with
  | Ruling.dismissalUnder3913b => 1
  | Ruling.other => 0

#guard isMeritsDetermination { ruling := Ruling.dismissalUnder3913b } == 1
#guard isMeritsDetermination { ruling := Ruling.other } == 0
#guard isMeritsDetermination {} == 0
#guard isMeritsDetermination { ruling := Ruling.other } != 1
#guard isMeritsDetermination { ruling := Ruling.dismissalUnder3913b } != 0
#guard (isMeritsDetermination { ruling := Ruling.dismissalUnder3913b } + isMeritsDetermination {}) == 1
#guard isMeritsDetermination ({ ruling := Ruling.other } : Case) == isMeritsDetermination ({} : Case)
#guard isMeritsDetermination { ruling := Ruling.dismissalUnder3913b } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- other ruling (P02): no determination on the motion is a determination of any issue
#guard (isMeritsDetermination {ruling := Ruling.other} == 0)

-- other ruling default (P02): default ruling is other
#guard (isMeritsDetermination {} == 0)

-- other ruling anonymous constructor (P02): not a merits determination
#guard (isMeritsDetermination ⟨Ruling.other⟩ == 0)

-- other ruling decide (P02): not a merits determination
#guard (decide (isMeritsDetermination {ruling := Ruling.other} = 0))

-- other ruling not 1 (P02): not a merits determination
#guard (isMeritsDetermination {ruling := Ruling.other} != 1)

-- dismissal order (P02): excepted: dismissal under 391.3(b)
#guard (isMeritsDetermination {ruling := Ruling.dismissalUnder3913b} == 1)

-- dismissal anonymous constructor (P02): excepted dismissal
#guard (isMeritsDetermination ⟨Ruling.dismissalUnder3913b⟩ == 1)

-- dismissal decide (P02): excepted dismissal
#guard (decide (isMeritsDetermination {ruling := Ruling.dismissalUnder3913b} = 1))

-- dismissal not 0 (P02): excepted dismissal
#guard (isMeritsDetermination {ruling := Ruling.dismissalUnder3913b} != 0)

-- sum of both (P02): only the dismissal counts
#guard (isMeritsDetermination {ruling := Ruling.dismissalUnder3913b} + isMeritsDetermination {ruling := Ruling.other} == 1)

-- dismissal greater than other (P02): dismissal 1, other 0
#guard (decide (isMeritsDetermination {ruling := Ruling.other} < isMeritsDetermination {ruling := Ruling.dismissalUnder3913b}))

-- other times dismissal (P02): other is 0
#guard (isMeritsDetermination {ruling := Ruling.other} * isMeritsDetermination {ruling := Ruling.dismissalUnder3913b} == 0)

end CaliforniaLaw.CCP.S391_2
