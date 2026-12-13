/-!
# Code of Civil Procedure § 391.1

Status: **passed**

## The law

Stats. 2022, Ch. 84, Sec. 2 (AB 2391, 2021-22 session). In force from 2023-01-01.

**P01** (a) In any litigation pending in any court of this state, at any time until final judgment is entered, a defendant may move the court, upon notice and hearing, for an order requiring the plaintiff to furnish security or for an order dismissing the litigation pursuant to subdivision (b) of Section 391.3.

**P02** The motion for an order requiring the plaintiff to furnish security shall be based upon the ground, and supported by a showing, that the plaintiff is a vexatious litigant and that there is not a reasonable probability that
they will prevail in the litigation against the moving defendant.

**P03** (b) A motion pursuant to subdivision (a) on the grounds that plaintiff is a vexatious litigant pursuant to paragraph (5) of subdivision (b) of Section 391 may be brought only by a person protected by the restraining order.

**P04** A person filing a motion as described in this subdivision shall not be required to pay a filing fee.
-/

/-!
## Choices made where the text is open

- Should the fee waiver in P04 also require that the motion is otherwise available (pending case, defendant, grounds shown)? I only required the paragraph (5) ground and a protected movant, as the header says.
- The alternative motion for dismissal under Section 391.3(b) is not modelled, since the header only covers security.
- Whether the fee waiver depends on the other conditions of the motion (pending litigation, no final judgment, vexatious finding) being met.
-/

/-!
## Points a checker marked as unclear or missing

- the alternative motion for dismissal under 391.3(b) (P01) is not modelled, nor are the notice and hearing requirements.
-/

namespace CaliforniaLaw.CCP.S391_1

/-- Facts about a motion for security against a vexatious litigant. -/
structure Case where
  /-- Litigation is pending in a California court (P01). -/
  litigationPending : Bool := true
  /-- Final judgment has been entered (P01). -/
  finalJudgmentEntered : Bool := false
  /-- The movant is a defendant against whom the plaintiff litigates (P01). -/
  movantIsDefendant : Bool := true
  /-- The plaintiff is a vexatious litigant (decided by the court, other sections) (P02). -/
  plaintiffIsVexatious : Bool := false
  /-- There is no reasonable probability the plaintiff will prevail against the moving defendant (court's decision) (P02). -/
  noReasonableProbabilityOfPrevailing : Bool := false
  /-- The vexatious ground is paragraph (5) of subdivision (b) of Section 391 (restraining order) (P03). -/
  groundIsSection391b5 : Bool := false
  /-- The movant is a person protected by that restraining order (P03). -/
  movantProtectedByRestrainingOrder : Bool := false
  deriving DecidableEq, Repr

/-- Whether the defendant may bring the motion for an order requiring security and the grounds are met. Does NOT cover whether the court grants it. -/
/- "In any litigation pending in any court of this state, at any time until final judgment is entered, a defendant may move the court ... for an order requiring the plaintiff to furnish security"
   "The motion ... shall be based upon the ground, and supported by a showing, that the plaintiff is a vexatious litigant and that there is not a reasonable probability that they will prevail"
   "A motion pursuant to subdivision (a) on the grounds that plaintiff is a vexatious litigant pursuant to paragraph (5) of subdivision (b) of Section 391 may be brought only by a person protected by the restraining order."
   The alternative dismissal order under Section 391.3 is not modelled. -/
def motionForSecurityAvailable (c : Case) : Bool :=
  c.litigationPending && !c.finalJudgmentEntered && c.movantIsDefendant
    && c.plaintiffIsVexatious && c.noReasonableProbabilityOfPrevailing
    && (!c.groundIsSection391b5 || c.movantProtectedByRestrainingOrder)

/-- True if the movant is not required to pay a filing fee for this motion (P04: motion brought under P03 by a person protected by the restraining order). False means this section does not waive the fee; it does not say what fee is owed. -/
/- "A person filing a motion as described in this subdivision shall not be required to pay a filing fee." -/
def feeWaived (c : Case) : Bool :=
  c.groundIsSection391b5 && c.movantProtectedByRestrainingOrder

def ok : Case :=
  { plaintiffIsVexatious := true, noReasonableProbabilityOfPrevailing := true }

#guard motionForSecurityAvailable ok == true
#guard motionForSecurityAvailable {} == false
#guard motionForSecurityAvailable { ok with litigationPending := false } == false
#guard motionForSecurityAvailable { ok with finalJudgmentEntered := true } == false
#guard motionForSecurityAvailable { ok with movantIsDefendant := false } == false
#guard motionForSecurityAvailable { ok with plaintiffIsVexatious := false } == false
#guard motionForSecurityAvailable { ok with noReasonableProbabilityOfPrevailing := false } == false
#guard motionForSecurityAvailable { ok with groundIsSection391b5 := true } == false
#guard motionForSecurityAvailable { ok with groundIsSection391b5 := true, movantProtectedByRestrainingOrder := true } == true
#guard motionForSecurityAvailable { ok with movantProtectedByRestrainingOrder := true } == true
#guard feeWaived { groundIsSection391b5 := true, movantProtectedByRestrainingOrder := true } == true
#guard feeWaived { groundIsSection391b5 := true } == false
#guard feeWaived { movantProtectedByRestrainingOrder := true } == false
#guard feeWaived {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- basic motion available (P01 P02): pending, defendant, vexatious, no reasonable probability
#guard (motionForSecurityAvailable {plaintiffIsVexatious := true, noReasonableProbabilityOfPrevailing := true} == true)

-- after final judgment (P01): only until final judgment is entered
#guard (motionForSecurityAvailable {plaintiffIsVexatious := true, noReasonableProbabilityOfPrevailing := true, finalJudgmentEntered := true} == false)

-- no pending litigation (P01): litigation must be pending
#guard (motionForSecurityAvailable {plaintiffIsVexatious := true, noReasonableProbabilityOfPrevailing := true, litigationPending := false} == false)

-- movant not defendant (P01): a defendant may move
#guard (motionForSecurityAvailable {plaintiffIsVexatious := true, noReasonableProbabilityOfPrevailing := true, movantIsDefendant := false} == false)

-- plaintiff not vexatious (P02): ground requires vexatious litigant
#guard (motionForSecurityAvailable {plaintiffIsVexatious := false, noReasonableProbabilityOfPrevailing := true} == false)

-- reasonable probability of prevailing (P02): ground requires no reasonable probability
#guard (motionForSecurityAvailable {plaintiffIsVexatious := true, noReasonableProbabilityOfPrevailing := false} == false)

-- 391(b)(5) ground, not protected (P03): only a person protected by the restraining order
#guard (motionForSecurityAvailable {plaintiffIsVexatious := true, noReasonableProbabilityOfPrevailing := true, groundIsSection391b5 := true, movantProtectedByRestrainingOrder := false} == false)

-- 391(b)(5) ground, protected (P03): protected person may bring it
#guard (motionForSecurityAvailable {plaintiffIsVexatious := true, noReasonableProbabilityOfPrevailing := true, groundIsSection391b5 := true, movantProtectedByRestrainingOrder := true} == true)

-- protected but other ground (P01 P02): P03 limit does not apply
#guard (motionForSecurityAvailable {plaintiffIsVexatious := true, noReasonableProbabilityOfPrevailing := true, movantProtectedByRestrainingOrder := true} == true)

-- fee waived: 391(b)(5), protected (P03 P04): motion described in subdivision (b), no filing fee
#guard (feeWaived {plaintiffIsVexatious := true, noReasonableProbabilityOfPrevailing := true, groundIsSection391b5 := true, movantProtectedByRestrainingOrder := true} == true)

-- fee: 391(b)(5), not protected (P03 P04): not a motion as described in subdivision (b)
#guard (feeWaived {plaintiffIsVexatious := true, noReasonableProbabilityOfPrevailing := true, groundIsSection391b5 := true, movantProtectedByRestrainingOrder := false} == false)

-- fee: other ground (P04): not under subdivision (b)
#guard (feeWaived {plaintiffIsVexatious := true, noReasonableProbabilityOfPrevailing := true} == false)

-- fee: protected, other ground (P04): motion not on 391(b)(5) ground
#guard (feeWaived {plaintiffIsVexatious := true, noReasonableProbabilityOfPrevailing := true, movantProtectedByRestrainingOrder := true} == false)

end CaliforniaLaw.CCP.S391_1
