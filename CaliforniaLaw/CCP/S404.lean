/-!
# Code of Civil Procedure § 404

Status: **passed**

## The law

Stats. 2002, Ch. 784, Sec. 57 (SB 1316, 2001-02 session). In force from 2003-01-01.

**P01** When civil actions sharing a common question of fact or law are pending in different courts, a petition for coordination may be submitted to the Chairperson of the Judicial Council, by the presiding judge of any such court, or by any party to one of the actions after obtaining permission from the presiding judge, or by all of the parties plaintiff or defendant in any such action.

**P02** A petition for coordination, or a motion for permission to submit a petition, shall be supported by a declaration stating facts showing that the actions are complex, as defined by the
Judicial Council and that the actions meet the standards specified in Section 404.1.

**P03** On receipt of a petition for coordination, the Chairperson of the Judicial Council may assign a judge to determine whether the actions are complex, and if so, whether coordination of the actions is appropriate, or the Chairperson of the Judicial Council may authorize the presiding judge of a court to assign the matter to judicial officers of the court to make the determination in the same manner as assignments are made in other civil cases.
-/

/-!
## Choices made where the text is open

- P01 "by all of the parties plaintiff or defendant in any such action": it could mean all plaintiffs, or all defendants, or both together. I followed the header (all parties on one side).
- P02 "complex, as defined by the Judicial Council": the definition is outside this section, so the header takes it as a fact about the declaration.
- P02: for a party seeking permission, the declaration supports the motion for permission. I treat one declaration flag as covering both cases. The header may be missing a separate fact for the motion stage.
- P02 "shall be supported" does not say what follows if the declaration is missing. I treated it as not properly submitted.
-/

/-!
## Points a checker marked as unclear or missing

- P01 does not say which presiding judge must give a party permission; the code takes permission as a single input.
- P03 (the Chairperson assigning a judge or authorizing a presiding judge to assign) is not modelled.
-/

namespace CaliforniaLaw.CCP.S404

/-- Who submits the petition for coordination (P01). -/
inductive Submitter where
  /-- The presiding judge of one of the courts where the actions are pending. -/
  | presidingJudge
  /-- A party to one of the actions, with permission from the presiding judge. -/
  | partyWithPermission
  /-- A party to one of the actions without that permission. -/
  | partyWithoutPermission
  /-- All of the parties plaintiff or defendant in one of the actions together. -/
  | allPartiesOnOneSide
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a petition for coordination (CCP 404). -/
structure Case where
  /-- P01: civil actions sharing a common question of fact or law are pending in different courts. -/
  actionsPendingInDifferentCourts : Bool := true
  /-- P01: who submits the petition to the Chairperson of the Judicial Council. -/
  submitter : Submitter := Submitter.presidingJudge
  /-- P02: a supporting declaration is filed with the petition (or with the motion for permission). -/
  declarationFiled : Bool := false
  /-- P02: the declaration states facts showing the actions are complex, as defined by the Judicial Council. -/
  declarationShowsComplex : Bool := false
  /-- P02: the declaration states facts showing the actions meet the standards in Section 404.1. -/
  declarationShowsStandards : Bool := false
  deriving DecidableEq, Repr

/-- Helper. "a petition for coordination may be submitted to the Chairperson of the Judicial Council, by the presiding judge of any such court, or by any party to one of the actions after obtaining permission from the presiding judge, or by all of the parties plaintiff or defendant in any such action." -/
def submitterAllowed (s : Submitter) : Bool :=
  match s with
  | Submitter.presidingJudge => true
  | Submitter.partyWithPermission => true
  | Submitter.allPartiesOnOneSide => true
  | _ => false

/-- True if the petition for coordination is properly submitted under P01 and P02: actions with a common question are pending in different courts, the submitter is a presiding judge, a party with permission, or all parties on one side, and the supporting declaration is filed and shows both complexity and the 404.1 standards. Does NOT cover whether the actions are in fact complex or coordination is appropriate (decided by the assigned judge, P03).
"A petition for coordination ... shall be supported by a declaration stating facts showing that the actions are complex, as defined by the Judicial Council and that the actions meet the standards specified in Section 404.1." -/
def petitionProperlySubmitted (c : Case) : Bool :=
  c.actionsPendingInDifferentCourts && submitterAllowed c.submitter &&
    c.declarationFiled && c.declarationShowsComplex && c.declarationShowsStandards

def ok : Case := { declarationFiled := true, declarationShowsComplex := true, declarationShowsStandards := true }

#guard petitionProperlySubmitted ok = true
#guard petitionProperlySubmitted { ok with submitter := Submitter.partyWithPermission } = true
#guard petitionProperlySubmitted { ok with submitter := Submitter.allPartiesOnOneSide } = true
#guard petitionProperlySubmitted { ok with submitter := Submitter.partyWithoutPermission } = false
#guard petitionProperlySubmitted { ok with submitter := Submitter.other } = false
#guard petitionProperlySubmitted { ok with declarationFiled := false } = false
#guard petitionProperlySubmitted { ok with declarationShowsComplex := false } = false
#guard petitionProperlySubmitted { ok with declarationShowsStandards := false } = false
#guard petitionProperlySubmitted { ok with actionsPendingInDifferentCourts := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- presiding judge, full declaration (P01 P02): all met
#guard (petitionProperlySubmitted {submitter := Submitter.presidingJudge, declarationFiled := true, declarationShowsComplex := true, declarationShowsStandards := true} == true)

-- party with permission (P01 P02): party after permission
#guard (petitionProperlySubmitted {submitter := Submitter.partyWithPermission, declarationFiled := true, declarationShowsComplex := true, declarationShowsStandards := true} == true)

-- party without permission (P01): permission required
#guard (petitionProperlySubmitted {submitter := Submitter.partyWithoutPermission, declarationFiled := true, declarationShowsComplex := true, declarationShowsStandards := true} == false)

-- all parties on one side (P01 P02): all plaintiffs or defendants
#guard (petitionProperlySubmitted {submitter := Submitter.allPartiesOnOneSide, declarationFiled := true, declarationShowsComplex := true, declarationShowsStandards := true} == true)

-- other submitter (P01): not listed
#guard (petitionProperlySubmitted {submitter := Submitter.other, declarationFiled := true, declarationShowsComplex := true, declarationShowsStandards := true} == false)

-- no declaration (P02): must be supported by declaration
#guard (petitionProperlySubmitted {submitter := Submitter.presidingJudge, declarationFiled := false, declarationShowsComplex := true, declarationShowsStandards := true} == false)

-- declaration not showing complex (P02): must show complex
#guard (petitionProperlySubmitted {submitter := Submitter.presidingJudge, declarationFiled := true, declarationShowsComplex := false, declarationShowsStandards := true} == false)

-- declaration not showing 404.1 standards (P02): must show standards
#guard (petitionProperlySubmitted {submitter := Submitter.presidingJudge, declarationFiled := true, declarationShowsComplex := true, declarationShowsStandards := false} == false)

-- actions not pending in different courts (P01): precondition
#guard (petitionProperlySubmitted {actionsPendingInDifferentCourts := false, submitter := Submitter.presidingJudge, declarationFiled := true, declarationShowsComplex := true, declarationShowsStandards := true} == false)

-- defaults (P02): no declaration
#guard (petitionProperlySubmitted {} == false)

-- party without permission, no declaration (P01 P02): both fail
#guard (petitionProperlySubmitted {submitter := Submitter.partyWithoutPermission} == false)

-- all parties, missing standards (P02): standards missing
#guard (petitionProperlySubmitted {submitter := Submitter.allPartiesOnOneSide, declarationFiled := true, declarationShowsComplex := true} == false)

end CaliforniaLaw.CCP.S404
