/-!
# Code of Civil Procedure § 116.630

Status: **passed**

## The law

Stats. 1990, Ch. 1305, Sec. 3 (SB 2627, 1989-90 session). In force from 1991-01-01.

**P01** The court may, at any time after judgment, for good cause, upon motion by a party and notice by the clerk to all affected parties at their last known address, amend the name of any party to include both the correct legal name and the actually used name or names of that party.
-/

/-!
## Choices made where the text is open

- "Good cause" is left to the court; the rule takes it as a yes/no fact from the header.
- Clerk notice to all affected parties is read as a condition of the court's power to amend (not just a procedural step).
- The requirement that the amended name include both the legal and the used name is read as a condition on the amendment itself.
-/

namespace CaliforniaLaw.CCP.S116_630

/-- A motion to amend a party's name in a small claims case (P01). -/
structure Case where
  /-- Judgment has already been entered (P01). -/
  afterJudgment : Bool := true
  /-- The court finds good cause (P01). Left to the court; one yes/no. -/
  goodCause : Bool := false
  /-- The motion was made by a party (P01). -/
  motionByParty : Bool := true
  /-- The clerk gave notice to all affected parties at their last known address (P01). -/
  clerkNoticeToAllAffected : Bool := false
  /-- The amended name includes both the correct legal name and the actually used name or names (P01). -/
  amendedNameIncludesBoth : Bool := true
  deriving DecidableEq, Repr

/-- Whether the court may amend the party's name under this section (1 = may, 0 = may not). It is discretionary; 1 means the conditions are met, not that the court must. -/
/- "The court may, at any time after judgment, for good cause, upon motion by a party and notice
   by the clerk to all affected parties at their last known address, amend the name of any party
   to include both the correct legal name and the actually used name or names of that party."
   All conditions are cumulative. -/
def courtMayAmend (c : Case) : Nat :=
  if c.afterJudgment && c.goodCause && c.motionByParty && c.clerkNoticeToAllAffected && c.amendedNameIncludesBoth then 1 else 0

#guard courtMayAmend ({ goodCause := true, clerkNoticeToAllAffected := true } : Case) == 1
#guard courtMayAmend ({ goodCause := false, clerkNoticeToAllAffected := true } : Case) == 0
#guard courtMayAmend ({ goodCause := true, clerkNoticeToAllAffected := false } : Case) == 0
#guard courtMayAmend ({ goodCause := true, clerkNoticeToAllAffected := true, afterJudgment := false } : Case) == 0
#guard courtMayAmend ({ goodCause := true, clerkNoticeToAllAffected := true, motionByParty := false } : Case) == 0
#guard courtMayAmend ({ goodCause := true, clerkNoticeToAllAffected := true, amendedNameIncludesBoth := false } : Case) == 0
#guard courtMayAmend ({} : Case) == 0
#guard courtMayAmend ({ goodCause := true, clerkNoticeToAllAffected := true, afterJudgment := true, motionByParty := true, amendedNameIncludesBoth := true } : Case) == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): after judgment, good cause, party motion, notice, both names
#guard (courtMayAmend {goodCause := true, clerkNoticeToAllAffected := true} == 1)

-- all explicit true (P01): all conditions
#guard (courtMayAmend {afterJudgment := true, goodCause := true, motionByParty := true, clerkNoticeToAllAffected := true, amendedNameIncludesBoth := true} == 1)

-- before judgment (P01): section allows only after judgment
#guard (courtMayAmend {afterJudgment := false, goodCause := true, clerkNoticeToAllAffected := true} == 0)

-- no good cause (P01): requires good cause
#guard (courtMayAmend {goodCause := false, clerkNoticeToAllAffected := true} == 0)

-- not on motion by party (P01): requires motion by a party
#guard (courtMayAmend {motionByParty := false, goodCause := true, clerkNoticeToAllAffected := true} == 0)

-- no clerk notice (P01): requires notice to all affected parties
#guard (courtMayAmend {goodCause := true, clerkNoticeToAllAffected := false} == 0)

-- amended name lacks both (P01): amendment must include both names
#guard (courtMayAmend {goodCause := true, clerkNoticeToAllAffected := true, amendedNameIncludesBoth := false} == 0)

-- default (P01): no good cause, no notice
#guard (courtMayAmend {} == 0)

-- all false (P01): nothing met
#guard (courtMayAmend {afterJudgment := false, goodCause := false, motionByParty := false, clerkNoticeToAllAffected := false, amendedNameIncludesBoth := false} == 0)

-- good cause only, no notice (P01): notice missing
#guard (courtMayAmend {goodCause := true} == 0)

-- notice only, no good cause (P01): good cause missing
#guard (courtMayAmend {clerkNoticeToAllAffected := true} == 0)

-- before judgment and no motion (P01): two failures
#guard (courtMayAmend {afterJudgment := false, motionByParty := false, goodCause := true, clerkNoticeToAllAffected := true} == 0)

end CaliforniaLaw.CCP.S116_630
