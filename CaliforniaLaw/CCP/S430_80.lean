/-!
# Code of Civil Procedure § 430.80

Status: **passed**

## The law

Stats. 1983, Ch. 1167, Sec. 2. In force from between 1983-01-01 and 1985-01-01 (exact day not in files).

**P01** (a) If the party against whom a complaint or cross-complaint has been filed fails to object to the pleading, either by demurrer or answer, that party is deemed to have waived the objection unless it is an objection that the court has no jurisdiction of the subject of the cause of action alleged in the pleading or an objection that the pleading does not state facts sufficient to constitute a cause of action.

**P02** (b) If the party against whom an answer has been filed fails to demur thereto, that party is deemed to have waived the objection unless it is an objection that
the answer does not state facts sufficient to constitute a defense.
-/

/-!
## Choices made where the text is open

- For an answer (b), the preserved ground is only "no facts sufficient to constitute a defense". Subject-matter jurisdiction and no-cause-of-action objections against an answer are treated as waived if not demurred to; the section does not preserve them there.
- A timely objection (the objected flag) is taken as given by the caller; whether the objection was in the proper form or time is not decided here.
- Complaint with ground `noDefense` and no objection: a "no defense" objection does not fit a complaint; whether it is treated as an ordinary waivable objection is not clear.
- Answer with ground `noSubjectMatterJurisdiction` or `noCauseOfAction` and no demurrer: P02 excepts only the no-defense objection, but these grounds are P01 grounds aimed at the complaint; whether they are waivable as to an answer is not clear.
-/

namespace CaliforniaLaw.CCP.S430_80

/-- Which pleading is being objected to (P01, P02). -/
inductive Pleading where
  /-- A complaint or cross-complaint (P01). -/
  | complaintOrCrossComplaint
  /-- An answer (P02). -/
  | answer
  deriving DecidableEq, Repr

/-- The ground of the objection. -/
inductive Ground where
  /-- Court has no jurisdiction of the subject of the cause of action (P01). -/
  | noSubjectMatterJurisdiction
  /-- Pleading does not state facts sufficient to constitute a cause of action (P01). -/
  | noCauseOfAction
  /-- Answer does not state facts sufficient to constitute a defense (P02). -/
  | noDefense
  /-- Any other objection. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about an objection to a pleading. -/
structure Case where
  /-- The pleading objected to. -/
  pleading : Pleading := Pleading.complaintOrCrossComplaint
  /-- The ground of the objection. -/
  ground : Ground := Ground.other
  /-- The party timely objected: for a complaint/cross-complaint by demurrer or answer; for an answer by demurrer (P01, P02). -/
  objected : Bool := false
  deriving DecidableEq, Repr

/-- True if the objection is deemed waived under this section. Does NOT cover other waiver rules or whether the objection is meritorious. -/
-- (a) "If the party against whom a complaint or cross-complaint has been filed fails to object to the
-- pleading, either by demurrer or answer, that party is deemed to have waived the objection unless it
-- is an objection that the court has no jurisdiction of the subject of the cause of action ... or an
-- objection that the pleading does not state facts sufficient to constitute a cause of action."
-- (b) "If the party against whom an answer has been filed fails to demur thereto, that party is deemed
-- to have waived the objection unless it is an objection that the answer does not state facts
-- sufficient to constitute a defense."
-- Each "unless" attaches to its own subdivision only: for an answer, only noDefense is preserved;
-- for a complaint, only the two named grounds are preserved.
def objectionWaived (c : Case) : Bool :=
  if c.objected then false
  else
    match c.pleading with
    | Pleading.complaintOrCrossComplaint =>
        !(c.ground == Ground.noSubjectMatterJurisdiction || c.ground == Ground.noCauseOfAction)
    | Pleading.answer => !(c.ground == Ground.noDefense)

#guard objectionWaived {} = true
#guard objectionWaived { objected := true } = false
#guard objectionWaived { ground := Ground.noSubjectMatterJurisdiction } = false
#guard objectionWaived { ground := Ground.noCauseOfAction } = false
#guard objectionWaived { ground := Ground.noDefense } = true
#guard objectionWaived { pleading := Pleading.answer } = true
#guard objectionWaived { pleading := Pleading.answer, ground := Ground.noDefense } = false
#guard objectionWaived { pleading := Pleading.answer, ground := Ground.noCauseOfAction } = true
#guard objectionWaived { pleading := Pleading.answer, ground := Ground.noSubjectMatterJurisdiction } = true
#guard objectionWaived { pleading := Pleading.answer, objected := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- complaint, other ground, no objection (P01): failed to object; not an excepted ground
#guard (objectionWaived {pleading := Pleading.complaintOrCrossComplaint, ground := Ground.other, objected := false} == true)

-- complaint, other ground, objected (P01): objected by demurrer or answer
#guard (objectionWaived {pleading := Pleading.complaintOrCrossComplaint, ground := Ground.other, objected := true} == false)

-- complaint, jurisdiction, no objection (P01): jurisdiction objection excepted
#guard (objectionWaived {pleading := Pleading.complaintOrCrossComplaint, ground := Ground.noSubjectMatterJurisdiction, objected := false} == false)

-- complaint, no cause of action, no objection (P01): failure to state cause of action excepted
#guard (objectionWaived {pleading := Pleading.complaintOrCrossComplaint, ground := Ground.noCauseOfAction, objected := false} == false)

-- complaint, jurisdiction, objected (P01): objected and excepted
#guard (objectionWaived {pleading := Pleading.complaintOrCrossComplaint, ground := Ground.noSubjectMatterJurisdiction, objected := true} == false)

-- complaint, no cause of action, objected (P01): objected
#guard (objectionWaived {pleading := Pleading.complaintOrCrossComplaint, ground := Ground.noCauseOfAction, objected := true} == false)

-- defaults (P01): complaint, other ground, no objection
#guard (objectionWaived {} == true)

-- answer, other ground, no demurrer (P02): failed to demur to answer
#guard (objectionWaived {pleading := Pleading.answer, ground := Ground.other, objected := false} == true)

-- answer, other ground, demurred (P02): demurred
#guard (objectionWaived {pleading := Pleading.answer, ground := Ground.other, objected := true} == false)

-- answer, no defense, no demurrer (P02): failure to state defense excepted
#guard (objectionWaived {pleading := Pleading.answer, ground := Ground.noDefense, objected := false} == false)

-- answer, no defense, demurred (P02): demurred
#guard (objectionWaived {pleading := Pleading.answer, ground := Ground.noDefense, objected := true} == false)

-- complaint vs answer other ground same result (P01 P02): both waived when no objection on other ground
#guard (objectionWaived {pleading := Pleading.answer} == objectionWaived {pleading := Pleading.complaintOrCrossComplaint})

end CaliforniaLaw.CCP.S430_80
