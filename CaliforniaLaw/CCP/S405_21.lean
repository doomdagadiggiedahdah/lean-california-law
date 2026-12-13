/-!
# Code of Civil Procedure § 405.21

Status: **passed**

## The law

Stats. 1994, Ch. 146, Sec. 20 (AB 3601, 1993-94 session). In force from 1995-01-01.

**P01** An attorney of record in an action may sign a notice of pendency of action.

**P02** Alternatively, a judge of the court in which an action that includes a real property claim is pending may, upon request of a party thereto, approve a notice of pendency of action.

**P03** A notice of pendency of action shall not be recorded unless (a) it has been signed by the attorney of record, (b) it is signed by a party acting in propria persona and approved by a judge as provided in this section, or (c) the action is subject to Section 405.6.
-/

/-!
## Choices made where the text is open

- P03(b): I read "approved by a judge" as requiring both the party's signature and judge approval; approval alone is not enough.
- "Shall not be recorded unless" gives a necessary condition; I treat any one of (a), (b), (c) as enough under this section.
-/

namespace CaliforniaLaw.CCP.S405_21

/-- Facts about whether a notice of pendency of action may be recorded. -/
structure Case where
  /-- The notice has been signed by the attorney of record in the action (P01, P03(a)). -/
  signedByAttorneyOfRecord : Bool := false
  /-- The notice is signed by a party acting in propria persona (P03(b)). -/
  signedByPartyInPropria : Bool := false
  /-- A judge of the court where the action with a real property claim is pending approved the notice on a party's request (P02, P03(b)). -/
  approvedByJudge : Bool := false
  /-- The action is subject to Section 405.6 (P03(c)). -/
  subjectTo405_6 : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the notice may be recorded under this section, 0 if not (P03). Does NOT cover contents of the notice or who may record it under other sections. -/
-- "A notice of pendency of action shall not be recorded unless (a) it has been signed by the attorney of record, (b) it is signed by a party acting in propria persona and approved by a judge as provided in this section, or (c) the action is subject to Section 405.6."
-- Reading chosen: judge approval counts only together with the party's own signature.
def mayRecord (c : Case) : Nat :=
  if c.signedByAttorneyOfRecord
     || (c.signedByPartyInPropria && c.approvedByJudge)
     || c.subjectTo405_6 then 1 else 0

#guard mayRecord {} = 0
#guard mayRecord { signedByAttorneyOfRecord := true } = 1
#guard mayRecord { signedByPartyInPropria := true } = 0
#guard mayRecord { approvedByJudge := true } = 0
#guard mayRecord { signedByPartyInPropria := true, approvedByJudge := true } = 1
#guard mayRecord { subjectTo405_6 := true } = 1
#guard mayRecord { signedByAttorneyOfRecord := true, approvedByJudge := true } = 1
#guard mayRecord { signedByPartyInPropria := true, subjectTo405_6 := true } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- attorney signed (P01 P03): (a)
#guard (mayRecord {signedByAttorneyOfRecord := true} == 1)

-- propria plus judge (P02 P03): (b)
#guard (mayRecord {signedByPartyInPropria := true, approvedByJudge := true} == 1)

-- propria only (P03): (b) needs judge approval
#guard (mayRecord {signedByPartyInPropria := true} == 0)

-- judge only (P03): (b) needs in propria signature
#guard (mayRecord {approvedByJudge := true} == 0)

-- subject to 405.6 (P03): (c)
#guard (mayRecord {subjectTo405_6 := true} == 1)

-- nothing (P03): none of (a)-(c)
#guard (mayRecord ({} : Case) == 0)

-- attorney and 405.6 (P03): (a) or (c)
#guard (mayRecord {signedByAttorneyOfRecord := true, subjectTo405_6 := true} == 1)

-- propria and 405.6 (P03): (c)
#guard (mayRecord {signedByPartyInPropria := true, subjectTo405_6 := true} == 1)

-- judge and 405.6 (P03): (c)
#guard (mayRecord {approvedByJudge := true, subjectTo405_6 := true} == 1)

-- attorney and judge (P03): (a)
#guard (mayRecord {signedByAttorneyOfRecord := true, approvedByJudge := true} == 1)

-- all true (P03): all paths
#guard (mayRecord {signedByAttorneyOfRecord := true, signedByPartyInPropria := true, approvedByJudge := true, subjectTo405_6 := true} == 1)

-- attorney and propria no judge (P03): (a) satisfied
#guard (mayRecord {signedByAttorneyOfRecord := true, signedByPartyInPropria := true} == 1)

end CaliforniaLaw.CCP.S405_21
