/-!
# Code of Civil Procedure § 405.50

Status: **passed**

## The law

Stats. 1992, Ch. 883, Sec. 2 (AB 3620, 1991-92 session). In force from 1993-01-01.

**P01** At any time after notice of pendency of an action has been recorded pursuant to this title or other law, the notice may be withdrawn by recording in the office of the recorder in which the notice of pendency was recorded a notice of withdrawal executed by the party who recorded the notice of pendency of action or by the party’s successor in interest.

**P02** The notice of withdrawal shall be acknowledged.
-/

/-!
## Choices made where the text is open

- Whether a notice of withdrawal that is not acknowledged is void or merely defective is not stated; I treated it as not validly withdrawn.
-/

/-!
## Points a checker marked as unclear or missing

- The code treats the P02 acknowledgment as a condition of validity. 'Shall be acknowledged' supports that reading.
-/

namespace CaliforniaLaw.CCP.S405_50

/-- Facts about one attempt to withdraw a recorded notice of pendency of action. -/
structure Case where
  /-- A notice of pendency of action has been recorded (P01). -/
  noticeRecorded : Bool := true
  /-- A notice of withdrawal was recorded in the office of the recorder where the notice of pendency was recorded (P01). -/
  withdrawalRecordedInSameOffice : Bool := false
  /-- The notice of withdrawal was executed by the party who recorded the notice of pendency (P01). -/
  executedByRecordingParty : Bool := false
  /-- The notice of withdrawal was executed by the successor in interest of the recording party (P01). -/
  executedBySuccessor : Bool := false
  /-- The notice of withdrawal was acknowledged (P02). -/
  acknowledged : Bool := false
  deriving DecidableEq, Repr

/-- Whether the notice of pendency has been validly withdrawn (P01, P02). Does NOT cover expungement or other ways to remove a notice. -/
/- P01: "At any time after notice of pendency of an action has been recorded ..., the notice may be withdrawn by recording in the office of the recorder in which the notice of pendency was recorded a notice of withdrawal executed by the party who recorded the notice of pendency of action or by the party's successor in interest."
   P02: "The notice of withdrawal shall be acknowledged."
   Reading: acknowledgment is a requirement of valid withdrawal. -/
def validlyWithdrawn (c : Case) : Bool :=
  c.noticeRecorded && c.withdrawalRecordedInSameOffice
  && (c.executedByRecordingParty || c.executedBySuccessor)
  && c.acknowledged

#guard validlyWithdrawn { withdrawalRecordedInSameOffice := true, executedByRecordingParty := true, acknowledged := true } == true
#guard validlyWithdrawn { withdrawalRecordedInSameOffice := true, executedBySuccessor := true, acknowledged := true } == true
#guard validlyWithdrawn { withdrawalRecordedInSameOffice := true, executedByRecordingParty := true } == false
#guard validlyWithdrawn { executedByRecordingParty := true, acknowledged := true } == false
#guard validlyWithdrawn { withdrawalRecordedInSameOffice := true, acknowledged := true } == false
#guard validlyWithdrawn { noticeRecorded := false, withdrawalRecordedInSameOffice := true, executedByRecordingParty := true, acknowledged := true } == false
#guard validlyWithdrawn {} == false
#guard validlyWithdrawn { withdrawalRecordedInSameOffice := true, executedByRecordingParty := true, executedBySuccessor := true, acknowledged := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- recording party, same office, acknowledged (P01 P02): all requirements met
#guard (validlyWithdrawn {withdrawalRecordedInSameOffice := true, executedByRecordingParty := true, acknowledged := true} == true)

-- successor executes (P01 P02): successor in interest may execute
#guard (validlyWithdrawn {withdrawalRecordedInSameOffice := true, executedBySuccessor := true, acknowledged := true} == true)

-- both execute (P01 P02): either suffices
#guard (validlyWithdrawn {withdrawalRecordedInSameOffice := true, executedByRecordingParty := true, executedBySuccessor := true, acknowledged := true} == true)

-- neither executes (P01): must be executed by recording party or successor
#guard (validlyWithdrawn {withdrawalRecordedInSameOffice := true, acknowledged := true} == false)

-- not acknowledged (P02): notice of withdrawal shall be acknowledged
#guard (validlyWithdrawn {withdrawalRecordedInSameOffice := true, executedByRecordingParty := true, acknowledged := false} == false)

-- wrong office (P01): must be recorded where the notice of pendency was recorded
#guard (validlyWithdrawn {withdrawalRecordedInSameOffice := false, executedByRecordingParty := true, acknowledged := true} == false)

-- no notice of pendency recorded (P01): only after notice of pendency has been recorded
#guard (validlyWithdrawn {noticeRecorded := false, withdrawalRecordedInSameOffice := true, executedByRecordingParty := true, acknowledged := true} == false)

-- successor, not acknowledged (P02): acknowledgment required
#guard (validlyWithdrawn {withdrawalRecordedInSameOffice := true, executedBySuccessor := true} == false)

-- defaults (P01): nothing recorded
#guard (validlyWithdrawn {} == false)

-- successor, wrong office (P01): not recorded in same office
#guard (validlyWithdrawn {executedBySuccessor := true, acknowledged := true} == false)

-- only acknowledged (P01 P02): not recorded nor properly executed
#guard (validlyWithdrawn {acknowledged := true} == false)

-- successor, no pendency notice (P01): nothing to withdraw
#guard (decide (validlyWithdrawn {noticeRecorded := false, withdrawalRecordedInSameOffice := true, executedBySuccessor := true, acknowledged := true} = false))

end CaliforniaLaw.CCP.S405_50
