/-!
# Code of Civil Procedure § 1169

Status: **passed**

## The law

Stats. 2007, Ch. 263, Sec. 13 (AB 310, 2007-08 session). In force from 2008-01-01.

**P01** If, at the time appointed, any defendant served with a summons does not appear and defend, the clerk, upon written application of the plaintiff and proof of the service of summons and complaint, shall enter the default of any defendant so served, and, if requested by the plaintiff, immediately shall enter judgment for restitution of the premises and shall issue a writ of execution thereon.

**P02** The application for default judgment and the default judgment shall include a place to indicate that the judgment includes tenants, subtenants, if any, named claimants, if
any, and any other occupants of the premises.

**P03** Thereafter, the plaintiff may apply to the court for any other relief demanded in the complaint, including the costs, against the defendant, or defendants, or against one or more of the defendants.
-/

/-!
## Choices made where the text is open

- "Proof of the service" is read per defendant (each defendant needs proof of service on them); the text could mean one proof for the whole action.
- The written application is treated as one application covering all defendants.
- The request for judgment is treated as covering all defaulted defendants.
- A defendant marked not served but with proof of service filed is contradictory; not tested.
-/

/-!
## Points a checker marked as unclear or missing

- 'does not appear and defend' — a defendant who appears but does not defend is collapsed into the single appearedAndDefended flag; the code's per-flag reading is a fair one.
-/

namespace CaliforniaLaw.CCP.S1169

/-- One defendant in an unlawful detainer (eviction) action (P01). -/
structure Defendant where
  /-- The defendant was served with a summons (P01). -/
  served : Bool := false
  /-- Proof of service of the summons and complaint on this defendant has been given to the clerk (P01). -/
  proofOfServiceFiled : Bool := false
  /-- At the time appointed, the defendant appeared and defended (P01). -/
  appearedAndDefended : Bool := false
  deriving DecidableEq, Repr

/-- The facts of a case (CCP 1169). -/
structure Case where
  /-- All defendants in the action (P01, P03). -/
  defendants : List Defendant := []
  /-- The plaintiff made a written application for entry of default (P01). -/
  writtenApplication : Bool := false
  /-- The plaintiff requested that judgment for restitution of the premises be entered (P01). -/
  judgmentRequested : Bool := false
  deriving DecidableEq, Repr

/-- Helper: a defendant whose default qualifies for entry (served, proof filed, did not appear). -/
def defaultable (d : Defendant) : Bool :=
  d.served && d.proofOfServiceFiled && !d.appearedAndDefended

/-- Number of defendants whose default the clerk must enter (P01): served, no appearance, with written application and proof of service. Does not cover other relief or costs (P03), which need a court application. -/
-- "If, at the time appointed, any defendant served with a summons does not appear and defend, the
-- clerk, upon written application of the plaintiff and proof of the service of summons and complaint,
-- shall enter the default of any defendant so served"
def defaultsToEnter (c : Case) : Nat :=
  if c.writtenApplication then c.defendants.countP defaultable else 0

/-- Number of defendants against whom the clerk must immediately enter judgment for restitution of the premises and issue a writ of execution (P01); requires default entered and plaintiff's request. Does not cover other relief or costs. -/
-- "and, if requested by the plaintiff, immediately shall enter judgment for restitution of the
-- premises and shall issue a writ of execution thereon."
-- Reading: one judgment per defaulted defendant, only if the plaintiff requested it.
def restitutionJudgments (c : Case) : Nat :=
  if c.judgmentRequested then defaultsToEnter c else 0

#guard defaultsToEnter {} = 0
#guard defaultsToEnter { defendants := [{ served := true, proofOfServiceFiled := true }], writtenApplication := true } = 1
#guard defaultsToEnter { defendants := [{ served := true, proofOfServiceFiled := true }], writtenApplication := false } = 0
#guard defaultsToEnter { defendants := [{ served := true, proofOfServiceFiled := true, appearedAndDefended := true }], writtenApplication := true } = 0
#guard defaultsToEnter { defendants := [{ served := false, proofOfServiceFiled := true }], writtenApplication := true } = 0
#guard defaultsToEnter { defendants := [{ served := true, proofOfServiceFiled := false }], writtenApplication := true } = 0
#guard defaultsToEnter { defendants := [{ served := true, proofOfServiceFiled := true }, { served := true, proofOfServiceFiled := true, appearedAndDefended := true }, { served := true, proofOfServiceFiled := true }], writtenApplication := true } = 2
#guard restitutionJudgments { defendants := [{ served := true, proofOfServiceFiled := true }], writtenApplication := true, judgmentRequested := true } = 1
#guard restitutionJudgments { defendants := [{ served := true, proofOfServiceFiled := true }], writtenApplication := true, judgmentRequested := false } = 0
#guard restitutionJudgments { defendants := [{ served := true, proofOfServiceFiled := true }], writtenApplication := false, judgmentRequested := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no defendants (P01): nobody to default
#guard (defaultsToEnter {writtenApplication := true, judgmentRequested := true} == 0)

-- one qualifying defendant (P01): served, no appearance, application, proof
#guard (defaultsToEnter {defendants := [{served := true, proofOfServiceFiled := true, appearedAndDefended := false}], writtenApplication := true} == 1)

-- no written application (P01): written application required
#guard (defaultsToEnter {defendants := [{served := true, proofOfServiceFiled := true}], writtenApplication := false} == 0)

-- defendant appeared (P01): appeared and defended
#guard (defaultsToEnter {defendants := [{served := true, proofOfServiceFiled := true, appearedAndDefended := true}], writtenApplication := true} == 0)

-- no proof of service (P01): proof of service required
#guard (defaultsToEnter {defendants := [{served := true, proofOfServiceFiled := false}], writtenApplication := true} == 0)

-- not served (P01): only defendants so served
#guard (defaultsToEnter {defendants := [{served := false, proofOfServiceFiled := false}], writtenApplication := true} == 0)

-- three defendants, one appeared (P01): two in default
#guard (defaultsToEnter {defendants := [{served := true, proofOfServiceFiled := true}, {served := true, proofOfServiceFiled := true, appearedAndDefended := true}, {served := true, proofOfServiceFiled := true}], writtenApplication := true} == 2)

-- mixed four defendants (P01): first and last qualify
#guard (defaultsToEnter {defendants := [{served := true, proofOfServiceFiled := true}, {served := false}, {served := true, proofOfServiceFiled := false}, {served := true, proofOfServiceFiled := true}], writtenApplication := true, judgmentRequested := true} == 2)

-- judgment requested, one default (P01): default plus request
#guard (restitutionJudgments {defendants := [{served := true, proofOfServiceFiled := true}], writtenApplication := true, judgmentRequested := true} == 1)

-- judgment not requested (P01): only if requested by plaintiff
#guard (restitutionJudgments {defendants := [{served := true, proofOfServiceFiled := true}], writtenApplication := true, judgmentRequested := false} == 0)

-- requested but no application (P01): no default entered
#guard (restitutionJudgments {defendants := [{served := true, proofOfServiceFiled := true}], writtenApplication := false, judgmentRequested := true} == 0)

-- requested, defendant appeared (P01): no default
#guard (restitutionJudgments {defendants := [{served := true, proofOfServiceFiled := true, appearedAndDefended := true}], writtenApplication := true, judgmentRequested := true} == 0)

-- requested, three defendants, one appeared (P01): judgment against each defaulted defendant
#guard (restitutionJudgments {defendants := [{served := true, proofOfServiceFiled := true}, {served := true, proofOfServiceFiled := true, appearedAndDefended := true}, {served := true, proofOfServiceFiled := true}], writtenApplication := true, judgmentRequested := true} == 2)

-- requested, no defendants (P01): nobody in default
#guard (restitutionJudgments {judgmentRequested := true, writtenApplication := true} == 0)

-- requested, no proof (P01): no default without proof of service
#guard (restitutionJudgments {defendants := [{served := true}], writtenApplication := true, judgmentRequested := true} == 0)

end CaliforniaLaw.CCP.S1169
