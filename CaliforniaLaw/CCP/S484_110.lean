/-!
# Code of Civil Procedure § 484.110

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 35. In force from 1983-07-01.

**P01** (a) Neither the failure of the defendant to oppose the issuance of a right to attach order under this chapter nor the defendant’s failure to rebut any evidence produced by the plaintiff in connection with proceedings under this chapter shall constitute a waiver of any defense to the plaintiff’s claim in the action or any other action or have any effect on the right of the defendant to produce or exclude evidence at the trial of any such action.

**P02** (b) Neither the failure of the plaintiff to oppose the issuance of an order reducing the amount to be secured by the
attachment under this chapter nor the plaintiff’s failure to rebut any evidence produced by the defendant in connection with proceedings under this chapter shall constitute a waiver of any defense to the defendant’s claim in the action or any other action or have any effect on the right of the plaintiff to produce or exclude evidence at the trial of any such action.
-/

namespace CaliforniaLaw.CCP.S484_110

/-- Which party failed to act (P01 defendant, P02 plaintiff). -/
inductive Party where
  /-- The defendant (P01). -/
  | defendant
  /-- The plaintiff (P02). -/
  | plaintiff
  deriving DecidableEq, Repr

structure Case where
  /-- The party whose failure to act is being asked about (P01, P02). -/
  failingParty : Party := Party.defendant
  /-- The defendant failed to oppose issuance of a right to attach order, or the plaintiff failed to oppose an order reducing the amount to be secured by the attachment, in proceedings under this chapter (P01, P02). -/
  failedToOppose : Bool := false
  /-- The party failed to rebut evidence produced by the opposing party in proceedings under this chapter (P01, P02). -/
  failedToRebut : Bool := false
  deriving DecidableEq, Repr

/-- True if the failure (to oppose or to rebut) in the chapter's proceedings counts as a waiver of any defense to the opposing party's claim in this or any other action. Does not cover waivers arising from other conduct. -/
/- P01: "Neither the failure of the defendant to oppose the issuance of a right to attach order under this chapter nor the defendant’s failure to rebut any evidence produced by the plaintiff in connection with proceedings under this chapter shall constitute a waiver of any defense to the plaintiff’s claim in the action or any other action"
   P02: the same for the plaintiff's failure to oppose a reduction order or rebut the defendant's evidence.
   Neither kind of failure is ever a waiver, for either party. -/
def constitutesWaiver (c : Case) : Bool :=
  match c.failingParty with
  | Party.defendant => false
  | Party.plaintiff => false

/-- True if the failure has any effect on the failing party's right to produce or exclude evidence at trial of this or any such action. Does not cover other evidence rules. -/
/- P01/P02: "... or have any effect on the right of the defendant [plaintiff] to produce or exclude evidence at the trial of any such action." -/
def affectsEvidenceRights (c : Case) : Bool :=
  match c.failingParty with
  | Party.defendant => false
  | Party.plaintiff => false

#guard constitutesWaiver {} = false
#guard constitutesWaiver { failedToOppose := true } = false
#guard constitutesWaiver { failedToRebut := true } = false
#guard constitutesWaiver { failingParty := Party.plaintiff, failedToOppose := true } = false
#guard constitutesWaiver { failingParty := Party.plaintiff, failedToRebut := true } = false
#guard affectsEvidenceRights { failedToOppose := true } = false
#guard affectsEvidenceRights { failedToRebut := true } = false
#guard affectsEvidenceRights { failingParty := Party.plaintiff, failedToOppose := true, failedToRebut := true } = false
#guard affectsEvidenceRights {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- defendant fails to oppose: no waiver (P01): failing to oppose doesn't waive any defense
#guard (constitutesWaiver {failingParty := Party.defendant, failedToOppose := true} == false)

-- defendant fails to oppose: no evidence effect (P01): it has no effect on the right to produce or exclude evidence
#guard (affectsEvidenceRights {failingParty := Party.defendant, failedToOppose := true} == false)

-- defendant fails to rebut: no waiver (P01): failing to rebut doesn't waive any defense
#guard (constitutesWaiver {failingParty := Party.defendant, failedToRebut := true} == false)

-- defendant fails to rebut: no evidence effect (P01): no effect on evidence at trial
#guard (affectsEvidenceRights {failingParty := Party.defendant, failedToRebut := true} == false)

-- defendant fails both: no waiver (P01): neither failure is a waiver
#guard (constitutesWaiver {failingParty := Party.defendant, failedToOppose := true, failedToRebut := true} == false)

-- defendant fails both: no evidence effect (P01): neither failure affects evidence rights
#guard (affectsEvidenceRights {failingParty := Party.defendant, failedToOppose := true, failedToRebut := true} == false)

-- plaintiff fails to oppose reduction: no waiver (P02): plaintiff's failure to oppose a reduction order doesn't waive any defense
#guard (constitutesWaiver {failingParty := Party.plaintiff, failedToOppose := true} == false)

-- plaintiff fails to oppose reduction: no evidence effect (P02): no effect on the plaintiff's evidence rights
#guard (affectsEvidenceRights {failingParty := Party.plaintiff, failedToOppose := true} == false)

-- plaintiff fails to rebut: no waiver (P02): failing to rebut doesn't waive any defense
#guard (constitutesWaiver {failingParty := Party.plaintiff, failedToRebut := true} == false)

-- plaintiff fails to rebut: no evidence effect (P02): no effect on evidence
#guard (affectsEvidenceRights {failingParty := Party.plaintiff, failedToRebut := true} == false)

-- plaintiff fails both: no waiver (P02): neither failure is a waiver
#guard (constitutesWaiver {failingParty := Party.plaintiff, failedToOppose := true, failedToRebut := true} == false)

-- plaintiff fails both: no evidence effect (P02): neither failure affects evidence rights
#guard (affectsEvidenceRights {failingParty := Party.plaintiff, failedToOppose := true, failedToRebut := true} == false)

end CaliforniaLaw.CCP.S484_110
