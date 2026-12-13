/-!
# Code of Civil Procedure § 405.30

Status: **passed**

## The law

Stats. 1992, Ch. 883, Sec. 2 (AB 3620, 1991-92 session). In force from 1993-01-01.

**P01** At any time after notice of pendency of action has been recorded, any party, or any nonparty with an interest in the real property affected thereby, may apply to the court in which the action is pending to expunge the notice.

**P02** However, a person who is not a party to the action shall obtain leave to intervene from the court at or before the time the party brings the motion to expunge the notice.

**P03** Evidence or declarations may be filed with the motion to expunge the notice.

**P04** The court may permit evidence to be received in the form of oral testimony, and may make any orders it deems just to provide for discovery by any party affected by a motion to expunge the
notice.

**P05** The claimant shall have the burden of proof under Sections 405.31 and 405.32.
-/

/-!
## Choices made where the text is open

- The leave-to-intervene sentence says "a person who is not a party". I applied it to every nonparty applicant. I assumed a nonparty with an interest still needs leave. Please confirm.
- `isParty` and `nonpartyHasInterestInProperty` both true is contradictory; left out.
-/

/-!
## Points a checker marked as unclear or missing

- P03-P05 (evidence, oral testimony, discovery orders, claimant's burden of proof) are not modelled; the function is limited to who may apply.
-/

namespace CaliforniaLaw.CCP.S405_30

/-- Facts about one application to expunge a recorded notice of pendency of action (CCP 405.30). -/
structure Case where
  /-- P01: a notice of pendency of action has been recorded, and the application is made after that. -/
  noticeRecorded : Bool := true
  /-- P01: the applicant is a party to the pending action. -/
  isParty : Bool := false
  /-- P01: the applicant is not a party but has an interest in the real property affected by the notice. -/
  nonpartyHasInterestInProperty : Bool := false
  /-- P02: the applicant, if not a party, obtained leave to intervene from the court at or before the time the motion to expunge is brought. Ignored for parties. -/
  leaveToIntervene : Bool := false
  deriving DecidableEq, Repr

/-- True if the applicant may apply to the court in which the action is pending to expunge the notice (P01, P02). Does NOT cover whether the court grants the motion, evidence, discovery, or burden of proof. -/
-- "At any time after notice of pendency of action has been recorded, any party, or any nonparty
-- with an interest in the real property affected thereby, may apply to the court ... to expunge
-- the notice. However, a person who is not a party to the action shall obtain leave to intervene
-- from the court at or before the time the party brings the motion to expunge the notice."
def mayApplyToExpunge (c : Case) : Bool :=
  c.noticeRecorded && (c.isParty || (c.nonpartyHasInterestInProperty && c.leaveToIntervene))

#guard mayApplyToExpunge { isParty := true } == true
#guard mayApplyToExpunge { isParty := true, leaveToIntervene := false } == true
#guard mayApplyToExpunge { nonpartyHasInterestInProperty := true } == false
#guard mayApplyToExpunge { nonpartyHasInterestInProperty := true, leaveToIntervene := true } == true
#guard mayApplyToExpunge { leaveToIntervene := true } == false
#guard mayApplyToExpunge {} == false
#guard mayApplyToExpunge { noticeRecorded := false, isParty := true } == false
#guard mayApplyToExpunge { noticeRecorded := false, nonpartyHasInterestInProperty := true, leaveToIntervene := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- party after recording (P01): any party may apply
#guard (mayApplyToExpunge {noticeRecorded := true, isParty := true} == true)

-- party, no leave needed (P01 P02): leave rule only for non-parties
#guard (mayApplyToExpunge {noticeRecorded := true, isParty := true, leaveToIntervene := false} == true)

-- party with leave flag set anyway (P01): party may apply
#guard (mayApplyToExpunge {noticeRecorded := true, isParty := true, leaveToIntervene := true} == true)

-- party but notice not recorded (P01): only after notice recorded
#guard (mayApplyToExpunge {noticeRecorded := false, isParty := true} == false)

-- interested nonparty with leave (P01 P02): nonparty with interest who obtained leave
#guard (mayApplyToExpunge {noticeRecorded := true, isParty := false, nonpartyHasInterestInProperty := true, leaveToIntervene := true} == true)

-- interested nonparty without leave (P02): must obtain leave to intervene
#guard (mayApplyToExpunge {noticeRecorded := true, isParty := false, nonpartyHasInterestInProperty := true, leaveToIntervene := false} == false)

-- nonparty without interest, with leave (P01): nonparty must have interest in the property
#guard (mayApplyToExpunge {noticeRecorded := true, isParty := false, nonpartyHasInterestInProperty := false, leaveToIntervene := true} == false)

-- nonparty without interest or leave (P01): neither party nor interested nonparty
#guard (mayApplyToExpunge {noticeRecorded := true, isParty := false, nonpartyHasInterestInProperty := false, leaveToIntervene := false} == false)

-- interested nonparty with leave, not recorded (P01): only after notice recorded
#guard (mayApplyToExpunge {noticeRecorded := false, isParty := false, nonpartyHasInterestInProperty := true, leaveToIntervene := true} == false)

-- defaults (P01): not a party, no interest
#guard (mayApplyToExpunge {} == false)

-- not recorded, nothing (P01): nothing qualifies
#guard (mayApplyToExpunge {noticeRecorded := false} == false)

-- party, not recorded, leave (P01): only after recording
#guard (mayApplyToExpunge {noticeRecorded := false, isParty := true, leaveToIntervene := true} == false)

end CaliforniaLaw.CCP.S405_30
