/-!
# Vehicle Code § 22511.6

Status: **passed**

## The law

Stats. 1994, Ch. 1149, Sec. 9 (AB 2878, 1993-94 session). In force from 1995-01-01.

**P01** (a) The Department of Motor Vehicles may cancel or revoke a distinguishing placard issued pursuant to Section 22511.55 or 22511.59 in any of the following events:

**P02** (1) When the department is satisfied that the placard was fraudulently obtained or erroneously issued.

**P03** (2) When the department determines that the required fee has not been paid and the fee is not paid upon reasonable notice and demand.

**P04** (3) When the placard could have been refused when last issued or renewed.

**P05** (4) When the department determines that the owner of the placard has committed any offense described in Section 4461 or 4463, involving the placard to be canceled or revoked.

**P06** (5) When the department determines that the owner of the placard is deceased.

**P07** (b) Whenever the Department of Motor Vehicles cancels or revokes a distinguishing placard, the owner or person in possession of the placard shall immediately return the placard to the department.
-/

/-!
## Choices made where the text is open

- "Immediately return" has no number of days; the rule only says the duty exists after cancellation or revocation.
- Event (3), "could have been refused", has no stated department determination; I treat it as a plain fact.
- Does the duty to return start when the department cancels, or when the owner is told? I use the cancellation fact only.
- feeUnpaidAfterNoticeAndDemand true while requiredFeeUnpaid false: whether event (2) holds is a modeling question about inconsistent inputs.
-/

/-!
## Points a checker marked as unclear or missing

- mustReturnPlacard (P07) does not check that the placard was issued under 22511.55 or 22511.59. (b) speaks of 'a distinguishing placard' in general. In practice a cancellation only happens under (a), so this is a fair reading.
- P05 requires the offense to involve the placard being cancelled. The single Bool ownerCommittedOffense4461Or4463WithPlacard builds that in, so an offense involving a different placard is represented as false.
-/

namespace CaliforniaLaw.VEH.S22511_6

/-- One distinguishing placard (Veh. Code 22511.6). -/
structure Case where
  /-- The placard was issued under Section 22511.55 or 22511.59 (P01). -/
  issuedUnder22511_55Or59 : Bool := true
  /-- The department is satisfied the placard was fraudulently obtained or erroneously issued (P02). -/
  fraudOrErroneouslyIssued : Bool := false
  /-- The department determines the required fee has not been paid (P03). -/
  requiredFeeUnpaid : Bool := false
  /-- The fee remains unpaid after reasonable notice and demand (P03). -/
  feeUnpaidAfterNoticeAndDemand : Bool := false
  /-- The placard could have been refused when last issued or renewed (P04). -/
  couldHaveBeenRefused : Bool := false
  /-- The department determines the owner committed an offense described in Section 4461 or 4463 involving this placard (P05). -/
  ownerCommittedOffense4461Or4463WithPlacard : Bool := false
  /-- The department determines the owner is deceased (P06). -/
  ownerDeceased : Bool := false
  /-- The department has in fact cancelled or revoked the placard (P07). -/
  departmentCancelledOrRevoked : Bool := false
  deriving DecidableEq, Repr

/-- True if the department is permitted (may) to cancel or revoke the placard: placard issued under 22511.55 or 22511.59 and at least one of the five events in subdivision (a) holds (P01-P06). Says nothing about whether it will. -/
-- (a) "The Department of Motor Vehicles may cancel or revoke a distinguishing placard issued pursuant to
-- Section 22511.55 or 22511.59 in any of the following events: (1) ... fraudulently obtained or erroneously
-- issued. (2) When the department determines that the required fee has not been paid and the fee is not paid
-- upon reasonable notice and demand. (3) When the placard could have been refused when last issued or renewed.
-- (4) ... offense described in Section 4461 or 4463, involving the placard ... (5) ... deceased."
-- In (2) both the unpaid fee AND the failure after notice are needed.
def mayCancelOrRevoke (c : Case) : Bool :=
  c.issuedUnder22511_55Or59
    && (c.fraudOrErroneouslyIssued
        || (c.requiredFeeUnpaid && c.feeUnpaidAfterNoticeAndDemand)
        || c.couldHaveBeenRefused
        || c.ownerCommittedOffense4461Or4463WithPlacard
        || c.ownerDeceased)

/-- True if the owner or person in possession must immediately return the placard to the department, which is so whenever the department has cancelled or revoked it (P07). Does not cover penalties. -/
-- (b) "Whenever the Department of Motor Vehicles cancels or revokes a distinguishing placard, the owner or
-- person in possession of the placard shall immediately return the placard to the department."
def mustReturnPlacard (c : Case) : Bool :=
  c.departmentCancelledOrRevoked

#guard mayCancelOrRevoke {} = false
#guard mayCancelOrRevoke { fraudOrErroneouslyIssued := true } = true
#guard mayCancelOrRevoke { requiredFeeUnpaid := true } = false
#guard mayCancelOrRevoke { requiredFeeUnpaid := true, feeUnpaidAfterNoticeAndDemand := true } = true
#guard mayCancelOrRevoke { feeUnpaidAfterNoticeAndDemand := true } = false
#guard mayCancelOrRevoke { couldHaveBeenRefused := true } = true
#guard mayCancelOrRevoke { ownerCommittedOffense4461Or4463WithPlacard := true } = true
#guard mayCancelOrRevoke { ownerDeceased := true } = true
#guard mayCancelOrRevoke { ownerDeceased := true, issuedUnder22511_55Or59 := false } = false
#guard mustReturnPlacard { departmentCancelledOrRevoked := true } = true
#guard mustReturnPlacard {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no event (P01): none of the events
#guard (mayCancelOrRevoke {} == false)

-- fraud (P02): event (1)
#guard (mayCancelOrRevoke { fraudOrErroneouslyIssued := true } == true)

-- fee unpaid but no notice and demand yet (P03): fee must also remain unpaid after notice and demand
#guard (mayCancelOrRevoke { requiredFeeUnpaid := true, feeUnpaidAfterNoticeAndDemand := false } == false)

-- fee unpaid after notice and demand (P03): event (2)
#guard (mayCancelOrRevoke { requiredFeeUnpaid := true, feeUnpaidAfterNoticeAndDemand := true } == true)

-- could have been refused (P04): event (3)
#guard (mayCancelOrRevoke { couldHaveBeenRefused := true } == true)

-- offense 4461/4463 (P05): event (4)
#guard (mayCancelOrRevoke { ownerCommittedOffense4461Or4463WithPlacard := true } == true)

-- owner deceased (P06): event (5)
#guard (mayCancelOrRevoke { ownerDeceased := true } == true)

-- fraud but not issued under listed sections (P01): only placards issued under 22511.55 or 22511.59
#guard (mayCancelOrRevoke { issuedUnder22511_55Or59 := false, fraudOrErroneouslyIssued := true } == false)

-- deceased but not listed placard (P01 P06): only listed placards
#guard (mayCancelOrRevoke { issuedUnder22511_55Or59 := false, ownerDeceased := true } == false)

-- two events (P02 P06): any event suffices
#guard (mayCancelOrRevoke { fraudOrErroneouslyIssued := true, ownerDeceased := true } == true)

-- cancelled must return (P07): return immediately when cancelled
#guard (mustReturnPlacard { departmentCancelledOrRevoked := true, ownerDeceased := true } == true)

-- not cancelled (P07): grounds alone do not require return
#guard (mustReturnPlacard { ownerDeceased := true, departmentCancelledOrRevoked := false } == false)

-- cancelled, no listed ground (P07): whenever department cancels or revokes
#guard (mustReturnPlacard { departmentCancelledOrRevoked := true } == true)

-- nothing (P07): no cancellation
#guard (mustReturnPlacard {} == false)

end CaliforniaLaw.VEH.S22511_6
