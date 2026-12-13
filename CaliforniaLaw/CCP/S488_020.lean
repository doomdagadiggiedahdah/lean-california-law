/-!
# Code of Civil Procedure § 488.020

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 50. In force from 1983-07-01.

**P01** (a) A writ of attachment shall be directed to a levying officer in the county in which property of the defendant described in the writ may be located and to any registered process server.

**P02** (b) Upon the receipt of written instructions from the plaintiff’s attorney of record or, if the plaintiff has no attorney of record, from the plaintiff, the levying officer to whom the writ is directed and delivered shall levy the writ without delay in the manner provided in this chapter on the property described in the writ or so much thereof as is clearly sufficient to satisfy
the amount to be secured by the attachment.

**P03** The levying officer is not liable for a determination made in good faith under this subdivision.

**P04** (c) If a copy of the summons and complaint has not previously been served on the defendant, the instructions to the levying officer shall instruct the levying officer to make the service at the same time the levying officer serves the defendant with a copy of the writ of attachment.
-/

/-!
## Choices made where the text is open

- Plainest reading: if the plaintiff has an attorney of record, instructions from the plaintiff personally do not trigger the duty to levy (and vice versa). Please confirm.
- The duty to levy is modelled only when the writ is delivered to the officer; the "county where property may be located" requirement is folded into that one header fact.
- The extent of property to levy ("so much thereof as is clearly sufficient") and the good-faith immunity (P03) are not modelled.
- Instructions from the attorney of record when the facts say the plaintiff has no attorney of record: contradictory facts.
-/

/-!
## Points a checker marked as unclear or missing

- P02/P03 - the scope of the levy ('so much thereof as is clearly sufficient') and the officer's good-faith immunity are not modelled. The code's docstring says so.
- P01 - direction of the writ to any registered process server is not modelled.
-/

namespace CaliforniaLaw.CCP.S488_020

/-- Who gave the levying officer written instructions (P02). -/
inductive Instructor where
  /-- P02: the plaintiff's attorney of record. -/
  | attorneyOfRecord
  /-- P02: the plaintiff personally. -/
  | plaintiff
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a writ of attachment and instructions to the levying officer. -/
structure Case where
  /-- P01, P02: the writ is directed and delivered to a levying officer in the county where the described property may be located. -/
  writDeliveredToLevyingOfficer : Bool := true
  /-- P02: the plaintiff has an attorney of record. -/
  plaintiffHasAttorneyOfRecord : Bool := false
  /-- P02: written instructions were received by the levying officer (false if none or oral only). -/
  writtenInstructionsReceived : Bool := false
  /-- P02: who gave the written instructions. -/
  instructor : Instructor := Instructor.other
  /-- P04: a copy of the summons and complaint has previously been served on the defendant. -/
  summonsAndComplaintPreviouslyServed : Bool := false
  deriving DecidableEq, Repr

/-- True when the levying officer is under the P02 duty to levy the writ without delay: the writ is delivered to the officer and written instructions came from the attorney of record, or from the plaintiff if there is no attorney of record. Does NOT cover how much property to levy on or the officer's good-faith immunity (P03). -/
/- P01: "A writ of attachment shall be directed to a levying officer ..."
   P02: "Upon the receipt of written instructions from the plaintiff's attorney of record or, if the
   plaintiff has no attorney of record, from the plaintiff, the levying officer to whom the writ is
   directed and delivered shall levy the writ without delay". -/
def dutyToLevyArises (c : Case) : Bool :=
  c.writDeliveredToLevyingOfficer && c.writtenInstructionsReceived &&
    ((c.plaintiffHasAttorneyOfRecord && c.instructor == Instructor.attorneyOfRecord) ||
     (!c.plaintiffHasAttorneyOfRecord && c.instructor == Instructor.plaintiff))

/-- True when the instructions to the levying officer must instruct the officer to serve the summons and complaint along with the writ (P04): only if not previously served. Does NOT cover whether the duty to levy arises. -/
/- P04: "If a copy of the summons and complaint has not previously been served on the defendant,
   the instructions to the levying officer shall instruct the levying officer to make the service". -/
def instructionsMustCoverSummonsService (c : Case) : Bool :=
  !c.summonsAndComplaintPreviouslyServed

#guard dutyToLevyArises { writtenInstructionsReceived := true, plaintiffHasAttorneyOfRecord := true, instructor := Instructor.attorneyOfRecord } == true
#guard dutyToLevyArises { writtenInstructionsReceived := true, plaintiffHasAttorneyOfRecord := true, instructor := Instructor.plaintiff } == false
#guard dutyToLevyArises { writtenInstructionsReceived := true, plaintiffHasAttorneyOfRecord := false, instructor := Instructor.plaintiff } == true
#guard dutyToLevyArises { writtenInstructionsReceived := true, plaintiffHasAttorneyOfRecord := false, instructor := Instructor.attorneyOfRecord } == false
#guard dutyToLevyArises { writtenInstructionsReceived := false, instructor := Instructor.plaintiff } == false
#guard dutyToLevyArises { writtenInstructionsReceived := true, instructor := Instructor.plaintiff, writDeliveredToLevyingOfficer := false } == false
#guard dutyToLevyArises { writtenInstructionsReceived := true, instructor := Instructor.other } == false
#guard instructionsMustCoverSummonsService {} == true
#guard instructionsMustCoverSummonsService { summonsAndComplaintPreviouslyServed := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- attorney of record instructs (P02): written instructions from attorney of record
#guard (dutyToLevyArises {plaintiffHasAttorneyOfRecord := true, writtenInstructionsReceived := true, instructor := Instructor.attorneyOfRecord} == true)

-- unrepresented plaintiff instructs (P02): plaintiff with no attorney of record may instruct
#guard (dutyToLevyArises {plaintiffHasAttorneyOfRecord := false, writtenInstructionsReceived := true, instructor := Instructor.plaintiff} == true)

-- represented plaintiff instructs personally (P02): plaintiff instructs only if no attorney of record
#guard (dutyToLevyArises {plaintiffHasAttorneyOfRecord := true, writtenInstructionsReceived := true, instructor := Instructor.plaintiff} == false)

-- someone else instructs, no attorney (P02): not from attorney or plaintiff
#guard (dutyToLevyArises {plaintiffHasAttorneyOfRecord := false, writtenInstructionsReceived := true, instructor := Instructor.other} == false)

-- someone else instructs, attorney exists (P02): not from the attorney of record
#guard (dutyToLevyArises {plaintiffHasAttorneyOfRecord := true, writtenInstructionsReceived := true, instructor := Instructor.other} == false)

-- attorney, no written instructions (P02): duty arises on receipt of written instructions
#guard (dutyToLevyArises {plaintiffHasAttorneyOfRecord := true, writtenInstructionsReceived := false, instructor := Instructor.attorneyOfRecord} == false)

-- unrepresented plaintiff, oral only (P02): instructions must be written
#guard (dutyToLevyArises {plaintiffHasAttorneyOfRecord := false, writtenInstructionsReceived := false, instructor := Instructor.plaintiff} == false)

-- writ not delivered, attorney instructs (P01 P02): officer to whom the writ is directed and delivered
#guard (dutyToLevyArises {writDeliveredToLevyingOfficer := false, plaintiffHasAttorneyOfRecord := true, writtenInstructionsReceived := true, instructor := Instructor.attorneyOfRecord} == false)

-- writ not delivered, plaintiff instructs (P01 P02): writ must be directed and delivered to the officer
#guard (dutyToLevyArises {writDeliveredToLevyingOfficer := false, plaintiffHasAttorneyOfRecord := false, writtenInstructionsReceived := true, instructor := Instructor.plaintiff} == false)

-- prior service does not affect duty (P02 P04): P02 duty does not depend on summons service
#guard (dutyToLevyArises {plaintiffHasAttorneyOfRecord := true, writtenInstructionsReceived := true, instructor := Instructor.attorneyOfRecord, summonsAndComplaintPreviouslyServed := true} == true)

-- summons not yet served (P04): must instruct service with the writ
#guard (instructionsMustCoverSummonsService {summonsAndComplaintPreviouslyServed := false} == true)

-- summons already served (P04): only if not previously served
#guard (instructionsMustCoverSummonsService {summonsAndComplaintPreviouslyServed := true} == false)

-- summons not served, no duty to levy (P04): independent of whether duty to levy arises
#guard (instructionsMustCoverSummonsService {summonsAndComplaintPreviouslyServed := false, writtenInstructionsReceived := false} == true)

-- summons served, attorney instructs (P04): already served; no service instruction required
#guard (instructionsMustCoverSummonsService {summonsAndComplaintPreviouslyServed := true, plaintiffHasAttorneyOfRecord := true, writtenInstructionsReceived := true, instructor := Instructor.attorneyOfRecord} == false)

end CaliforniaLaw.CCP.S488_020
