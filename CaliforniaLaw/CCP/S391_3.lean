/-!
# Code of Civil Procedure § 391.3

Status: **passed**

## The law

Stats. 2012, Ch. 417, Sec. 3 (AB 2274, 2011-12 session). In force from 2013-01-01.

**P01** (a) Except as provided in subdivision (b), if, after hearing the evidence upon the motion, the court determines that the plaintiff is a vexatious litigant and that there is no reasonable probability that the plaintiff will prevail in the litigation against the moving defendant, the court shall order the plaintiff to furnish, for the benefit of the moving defendant, security in such amount and within such
time as the court shall fix.

**P02** (b) If, after hearing evidence on the motion, the court determines that the litigation has no merit and has been filed for the purposes of harassment or delay, the court shall order the litigation dismissed.

**P03** This subdivision shall only apply to litigation filed in a court of this state by a vexatious litigant subject to a prefiling order pursuant to Section 391.7 who was represented by counsel at the time the litigation was filed and who became in propria persona after the withdrawal of his or her attorney.

**P04** (c) A defendant may make a motion for relief in the alternative under either subdivision (a) or (b) and shall combine all grounds for relief in one motion.
-/

/-!
## Choices made where the text is open

- "Except as provided in subdivision (b)" in (a): I read it as dismissal winning only when (b) applies and was sought. If (b)'s conditions are met but the defendant moved only under (a), I still order security. Should (b) override (a) even if not sought?
- In (b), the P03 limitation ("vexatious litigant subject to a prefiling order ... represented by counsel ... became in propria persona") is read as requiring all of its conditions, and as applying to the whole of (b) (the P03 sentence follows the P02 sentence and says "This subdivision").
- If the court finds (b)'s dismissal grounds but the P03 conditions fail, and (a) was also sought, I fall through to security under (a) if its conditions hold.
- (c) "shall combine all grounds for relief in one motion" is a procedural duty with no consequence stated; not modelled.
- Whether a subdivision (b) dismissal also needs a finding that the plaintiff is a vexatious litigant is covered only by the prefiling order fact, not by plaintiffIsVexatious.
- Dismissal under (b) when subjectToPrefilingOrder is true but plaintiffIsVexatious is false (inconsistent facts; P03 presupposes a vexatious litigant).
-/

/-!
## Points a checker marked as unclear or missing

- relief is gated on movedUnderA/movedUnderB. The section ties the orders to 'the motion', and P04 allows the alternative, so this gating is fair.
- P04's duty to combine all grounds in one motion is not modeled.
-/

namespace CaliforniaLaw.CCP.S391_3

/-- The order the court must make on the motion. -/
inductive Order where
  /-- The litigation must be dismissed (P02). -/
  | dismiss
  /-- The plaintiff must furnish security (P01). The amount and time are fixed by the court and not covered. -/
  | security
  /-- No order is required by this section. -/
  | none
  deriving DecidableEq, Repr

/-- Facts about one motion by a defendant against a plaintiff (P01-P04). -/
structure Case where
  /-- True if the court determines, after hearing the evidence, that the plaintiff is a vexatious litigant (P01). -/
  plaintiffIsVexatious : Bool := false
  /-- True if the court determines there is no reasonable probability the plaintiff will prevail against the moving defendant (P01). -/
  noReasonableProbability : Bool := false
  /-- True if the court determines the litigation has no merit (P02). -/
  noMerit : Bool := false
  /-- True if the court determines the litigation was filed for harassment or delay (P02). -/
  filedForHarassmentOrDelay : Bool := false
  /-- True if the litigation was filed in a court of this state (P03). -/
  filedInStateCourt : Bool := true
  /-- True if the plaintiff is a vexatious litigant subject to a prefiling order under Section 391.7 (P03). -/
  subjectToPrefilingOrder : Bool := false
  /-- True if the plaintiff was represented by counsel when the litigation was filed (P03). -/
  representedWhenFiled : Bool := false
  /-- True if the plaintiff became in propria persona after the attorney withdrew (P03). -/
  becameProPerAfterWithdrawal : Bool := false
  /-- True if the motion sought relief under subdivision (a) (P04). -/
  movedUnderA : Bool := true
  /-- True if the motion sought relief under subdivision (b) (P04). -/
  movedUnderB : Bool := false
  deriving DecidableEq, Repr

/-- The order the court shall make: dismissal under (b) takes precedence when its conditions (including P03) are met and sought; otherwise security under (a) if its conditions are met and sought; otherwise none. Does not cover the amount of security or its deadline. -/
/- (b) "If, after hearing evidence on the motion, the court determines that the litigation has no
merit and has been filed for the purposes of harassment or delay, the court shall order the
litigation dismissed. This subdivision shall only apply to litigation filed in a court of this state
by a vexatious litigant subject to a prefiling order ... who was represented by counsel at the time
the litigation was filed and who became in propria persona after the withdrawal of his or her attorney."
(a) "Except as provided in subdivision (b), if ... the court determines that the plaintiff is a
vexatious litigant and that there is no reasonable probability that the plaintiff will prevail ...
the court shall order the plaintiff to furnish ... security".
(c) "A defendant may make a motion for relief in the alternative under either subdivision (a) or (b)".
"no merit AND harassment" is a conjunction; the P03 conditions are all required for (b). -/
def dismissConditions (c : Case) : Bool :=
  c.movedUnderB && c.noMerit && c.filedForHarassmentOrDelay
  && c.filedInStateCourt && c.subjectToPrefilingOrder
  && c.representedWhenFiled && c.becameProPerAfterWithdrawal

def securityConditions (c : Case) : Bool :=
  c.movedUnderA && c.plaintiffIsVexatious && c.noReasonableProbability

def requiredOrder (c : Case) : Order :=
  if dismissConditions c then Order.dismiss
  else if securityConditions c then Order.security
  else Order.none

def bCase : Case :=
  { movedUnderA := false, movedUnderB := true, noMerit := true, filedForHarassmentOrDelay := true,
    subjectToPrefilingOrder := true, representedWhenFiled := true, becameProPerAfterWithdrawal := true }

#guard requiredOrder {} = Order.none
#guard requiredOrder { plaintiffIsVexatious := true, noReasonableProbability := true } = Order.security
#guard requiredOrder { plaintiffIsVexatious := true } = Order.none
#guard requiredOrder { noReasonableProbability := true } = Order.none
#guard requiredOrder { plaintiffIsVexatious := true, noReasonableProbability := true, movedUnderA := false } = Order.none
#guard requiredOrder bCase = Order.dismiss
#guard requiredOrder { bCase with noMerit := false } = Order.none
#guard requiredOrder { bCase with filedForHarassmentOrDelay := false } = Order.none
#guard requiredOrder { bCase with representedWhenFiled := false } = Order.none
#guard requiredOrder { bCase with becameProPerAfterWithdrawal := false } = Order.none
#guard requiredOrder { bCase with subjectToPrefilingOrder := false } = Order.none
#guard requiredOrder { bCase with filedInStateCourt := false } = Order.none
#guard requiredOrder { bCase with movedUnderB := false } = Order.none
#guard requiredOrder { bCase with movedUnderA := true, plaintiffIsVexatious := true, noReasonableProbability := true } = Order.dismiss
#guard requiredOrder { bCase with noMerit := false, movedUnderA := true, plaintiffIsVexatious := true, noReasonableProbability := true } = Order.security

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- security under (a) (P01): vexatious, no reasonable probability, moved under (a)
#guard (requiredOrder ({plaintiffIsVexatious := true, noReasonableProbability := true} : Case) == Order.security)

-- vexatious but may prevail (P01): both findings needed
#guard (requiredOrder ({plaintiffIsVexatious := true, noReasonableProbability := false} : Case) == Order.none)

-- not vexatious (P01): must be vexatious litigant
#guard (requiredOrder ({plaintiffIsVexatious := false, noReasonableProbability := true} : Case) == Order.none)

-- (a) met but not sought (P01 P04): relief under (a) not sought
#guard (requiredOrder ({plaintiffIsVexatious := true, noReasonableProbability := true, movedUnderA := false} : Case) == Order.none)

-- dismissal under (b) (P02 P03): all (b) conditions and P03 limits met
#guard (requiredOrder ({plaintiffIsVexatious := true, noMerit := true, filedForHarassmentOrDelay := true, subjectToPrefilingOrder := true, representedWhenFiled := true, becameProPerAfterWithdrawal := true, movedUnderA := false, movedUnderB := true} : Case) == Order.dismiss)

-- alternative motion, both met (P01 P02 P03 P04): (a) is 'except as provided in (b)'
#guard (requiredOrder ({plaintiffIsVexatious := true, noReasonableProbability := true, noMerit := true, filedForHarassmentOrDelay := true, subjectToPrefilingOrder := true, representedWhenFiled := true, becameProPerAfterWithdrawal := true, movedUnderA := true, movedUnderB := true} : Case) == Order.dismiss)

-- (b) facts but never represented (P01 P03): (b) only applies to plaintiff represented when filed; falls back to (a)
#guard (requiredOrder ({plaintiffIsVexatious := true, noReasonableProbability := true, noMerit := true, filedForHarassmentOrDelay := true, subjectToPrefilingOrder := true, representedWhenFiled := false, becameProPerAfterWithdrawal := false, movedUnderA := true, movedUnderB := true} : Case) == Order.security)

-- (b) facts, no prefiling order (P01 P03): (b) requires prefiling order
#guard (requiredOrder ({plaintiffIsVexatious := true, noReasonableProbability := true, noMerit := true, filedForHarassmentOrDelay := true, subjectToPrefilingOrder := false, representedWhenFiled := true, becameProPerAfterWithdrawal := true, movedUnderA := true, movedUnderB := true} : Case) == Order.security)

-- (b) facts, not in state court (P01 P03): (b) only for litigation in a court of this state
#guard (requiredOrder ({plaintiffIsVexatious := true, noReasonableProbability := true, noMerit := true, filedForHarassmentOrDelay := true, filedInStateCourt := false, subjectToPrefilingOrder := true, representedWhenFiled := true, becameProPerAfterWithdrawal := true, movedUnderA := true, movedUnderB := true} : Case) == Order.security)

-- (b) facts, did not become pro per (P03): (b) needs pro per after withdrawal; (a) not sought
#guard (requiredOrder ({plaintiffIsVexatious := true, noMerit := true, filedForHarassmentOrDelay := true, subjectToPrefilingOrder := true, representedWhenFiled := true, becameProPerAfterWithdrawal := false, movedUnderA := false, movedUnderB := true} : Case) == Order.none)

-- no merit but not harassment (P01 P02): (b) requires both no merit and harassment/delay
#guard (requiredOrder ({plaintiffIsVexatious := true, noReasonableProbability := true, noMerit := true, filedForHarassmentOrDelay := false, subjectToPrefilingOrder := true, representedWhenFiled := true, becameProPerAfterWithdrawal := true, movedUnderA := true, movedUnderB := true} : Case) == Order.security)

-- harassment but has merit (P02): (b) requires no merit
#guard (requiredOrder ({plaintiffIsVexatious := true, noMerit := false, filedForHarassmentOrDelay := true, subjectToPrefilingOrder := true, representedWhenFiled := true, becameProPerAfterWithdrawal := true, movedUnderA := false, movedUnderB := true} : Case) == Order.none)

-- (b) met but only (a) sought (P01 P04): dismissal not sought
#guard (requiredOrder ({plaintiffIsVexatious := true, noReasonableProbability := true, noMerit := true, filedForHarassmentOrDelay := true, subjectToPrefilingOrder := true, representedWhenFiled := true, becameProPerAfterWithdrawal := true, movedUnderA := true, movedUnderB := false} : Case) == Order.security)

-- nothing found (P01 P02): no determinations
#guard (requiredOrder ({} : Case) == Order.none)

end CaliforniaLaw.CCP.S391_3
