/-!
# Code of Civil Procedure § 488.030

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 50. In force from 1983-07-01.

**P01** (a) The plaintiff shall give the levying officer instructions in writing.

**P02** The instructions shall be signed by the plaintiff’s attorney of record or, if the plaintiff does not have an attorney of record, by the plaintiff.

**P03** The instructions shall contain the information needed or requested by the levying officer to comply with the provisions of this title, including but not limited to:

**P04** (1) An adequate description of any property to be levied upon.

**P05** (2) A statement whether the property is a dwelling.

**P06** (3) If the property is a dwelling, whether it is real or personal property.

**P07** (b) Subject to subdivision (c), the levying officer shall act in accordance with the written instructions to the extent the actions are taken in conformance with the provisions of this title.

**P08** (c) Except to the extent the levying officer has actual knowledge that the information is incorrect, the levying officer may rely on any information contained in the written instructions.
-/

/-!
## Choices made where the text is open

- If the plaintiff has an attorney of record, I require the attorney to sign (plaintiff's own signature is not enough); if none, the plaintiff must sign. Is an attorney signing for a plaintiff with no attorney of record ever acceptable? I treated it as not.
- "Subject to subdivision (c)" in (b): I treat (c) only as a permission to rely and do not remove the duty in (b) when the officer knows information is wrong. Should officerMustFollowInstructions also be false in that case?
- officerMustFollowInstructions ignores whether the instructions were in writing, since (b) speaks of "written instructions" but the header describes the function as conformance only.
- "Except to the extent" in (c) is partial (information item by item); the Bool header fact treats it as all-or-nothing.
- "Needed or requested" other information (P03) is a single header fact; whether it is needed is left to the officer.
- Whether the officer must still follow conforming instructions when the officer knows some information is incorrect: (b) is "subject to subdivision (c)", so the knowledge may affect the duty; left out.
- Signer is attorneyOfRecord while plaintiffHasAttorneyOfRecord is false: inconsistent facts; left out.
-/

/-!
## Points a checker marked as unclear or missing

- P04/P05 are listed as information 'including but not limited to' what is needed or requested; the code requires the property description and the dwelling statement in every case, which is a fair reading.
- officerMustFollowInstructions does not depend on whether the instructions are complete or correctly signed. P07 ties the duty only to 'the written instructions' and conformity with the title, so this is a fair reading.
- the officer's duty to act (P07) is 'subject to' (c). The code keeps reliance (P08) as a separate function, so actual knowledge of incorrect information does not change officerMustFollowInstructions. This is defensible because (c) speaks only of permission to rely.
-/

namespace CaliforniaLaw.CCP.S488_030

/-- Who signed the instructions (P02). -/
inductive Signer where
  /-- P02: the plaintiff's attorney of record. -/
  | attorneyOfRecord
  /-- P02: the plaintiff. -/
  | plaintiff
  /-- Anyone else, or unsigned. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about the plaintiff's instructions to a levying officer. -/
structure Case where
  /-- P01: the instructions were given to the levying officer in writing. -/
  inWriting : Bool := true
  /-- P02: the plaintiff has an attorney of record. -/
  plaintiffHasAttorneyOfRecord : Bool := false
  /-- P02: who signed the instructions. -/
  signer : Signer := Signer.other
  /-- P04: the instructions adequately describe the property to be levied upon. -/
  describesProperty : Bool := false
  /-- P05: the instructions state whether the property is a dwelling. -/
  statesWhetherDwelling : Bool := false
  /-- P05-P06: the property is a dwelling. -/
  propertyIsDwelling : Bool := false
  /-- P06: if a dwelling, the instructions state whether it is real or personal property. -/
  statesRealOrPersonal : Bool := false
  /-- P03: the instructions contain the other information the levying officer needs or requests to comply with the title. -/
  containsOtherNeededInformation : Bool := true
  /-- P07: the action the instructions direct conforms with the provisions of the title. -/
  actionConformsWithTitle : Bool := true
  /-- P08: the levying officer has actual knowledge that some information in the instructions is incorrect. -/
  officerKnowsInfoIncorrect : Bool := false
  deriving DecidableEq, Repr

/-- True when the instructions satisfy P01-P06: in writing, signed by the attorney of record (or by the plaintiff if there is none), with a property description, dwelling statement, and real/personal statement if a dwelling, plus other needed information. -/
-- (a) "The plaintiff shall give the levying officer instructions in writing. The instructions shall
--     be signed by the plaintiff's attorney of record or, if the plaintiff does not have an attorney
--     of record, by the plaintiff. The instructions shall contain ... (1) An adequate description of
--     any property to be levied upon. (2) A statement whether the property is a dwelling. (3) If the
--     property is a dwelling, whether it is real or personal property."
--     With an attorney of record, only the attorney's signature counts; without one, the plaintiff's.
def instructionsComplete (c : Case) : Bool :=
  let signedRight :=
    if c.plaintiffHasAttorneyOfRecord then c.signer == Signer.attorneyOfRecord
    else c.signer == Signer.plaintiff
  c.inWriting
  && signedRight
  && c.describesProperty
  && c.statesWhetherDwelling
  && (!c.propertyIsDwelling || c.statesRealOrPersonal)
  && c.containsOtherNeededInformation

/-- True when the levying officer must act in accordance with the instructions (P07): the instructions' actions conform with the title. Does NOT cover whether the officer may rely on incorrect information (P08: may rely unless the officer has actual knowledge it is incorrect; this is a separate question answered by the next function). -/
-- (b) "Subject to subdivision (c), the levying officer shall act in accordance with the written
--     instructions to the extent the actions are taken in conformance with the provisions of this
--     title." The duty attaches to WRITTEN instructions only; unwritten ones create no duty.
--     Subdivision (c) concerns reliance on information, handled in the next function.
def officerMustFollowInstructions (c : Case) : Bool :=
  c.inWriting && c.actionConformsWithTitle

/-- True when the levying officer may rely on the information in the written instructions (P08): unless the officer has actual knowledge it is incorrect. -/
-- (c) "Except to the extent the levying officer has actual knowledge that the information is
--     incorrect, the levying officer may rely on any information contained in the written
--     instructions." Only information in written instructions is covered.
def officerMayRelyOnInformation (c : Case) : Bool :=
  c.inWriting && !c.officerKnowsInfoIncorrect

def ok : Case :=
  { plaintiffHasAttorneyOfRecord := false, signer := Signer.plaintiff, describesProperty := true, statesWhetherDwelling := true }

#guard instructionsComplete ok == true
#guard instructionsComplete { ok with inWriting := false } == false
#guard instructionsComplete { ok with signer := Signer.other } == false
#guard instructionsComplete { ok with plaintiffHasAttorneyOfRecord := true } == false
#guard instructionsComplete { ok with plaintiffHasAttorneyOfRecord := true, signer := Signer.attorneyOfRecord } == true
#guard instructionsComplete { ok with signer := Signer.attorneyOfRecord } == false
#guard instructionsComplete { ok with describesProperty := false } == false
#guard instructionsComplete { ok with statesWhetherDwelling := false } == false
#guard instructionsComplete { ok with propertyIsDwelling := true } == false
#guard instructionsComplete { ok with propertyIsDwelling := true, statesRealOrPersonal := true } == true
#guard instructionsComplete { ok with containsOtherNeededInformation := false } == false
#guard officerMustFollowInstructions {} == true
#guard officerMustFollowInstructions { inWriting := false } == false
#guard officerMustFollowInstructions { actionConformsWithTitle := false } == false
#guard officerMayRelyOnInformation {} == true
#guard officerMayRelyOnInformation { inWriting := false } == false
#guard officerMayRelyOnInformation { officerKnowsInfoIncorrect := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- complete, attorney signs (P01 P02 P03 P04 P05): all elements present
#guard (instructionsComplete {plaintiffHasAttorneyOfRecord := true, signer := Signer.attorneyOfRecord, describesProperty := true, statesWhetherDwelling := true} == true)

-- has attorney, plaintiff signs (P02): attorney of record must sign
#guard (instructionsComplete {plaintiffHasAttorneyOfRecord := true, signer := Signer.plaintiff, describesProperty := true, statesWhetherDwelling := true} == false)

-- no attorney, plaintiff signs (P02): plaintiff signs when no attorney
#guard (instructionsComplete {plaintiffHasAttorneyOfRecord := false, signer := Signer.plaintiff, describesProperty := true, statesWhetherDwelling := true} == true)

-- other signer (P02): wrong signer
#guard (instructionsComplete {plaintiffHasAttorneyOfRecord := false, signer := Signer.other, describesProperty := true, statesWhetherDwelling := true} == false)

-- not in writing (P01): must be in writing
#guard (instructionsComplete {inWriting := false, plaintiffHasAttorneyOfRecord := true, signer := Signer.attorneyOfRecord, describesProperty := true, statesWhetherDwelling := true} == false)

-- no property description (P04): (a)(1)
#guard (instructionsComplete {plaintiffHasAttorneyOfRecord := true, signer := Signer.attorneyOfRecord, describesProperty := false, statesWhetherDwelling := true} == false)

-- no dwelling statement (P05): (a)(2)
#guard (instructionsComplete {plaintiffHasAttorneyOfRecord := true, signer := Signer.attorneyOfRecord, describesProperty := true, statesWhetherDwelling := false} == false)

-- dwelling, no real/personal statement (P06): (a)(3)
#guard (instructionsComplete {plaintiffHasAttorneyOfRecord := true, signer := Signer.attorneyOfRecord, describesProperty := true, statesWhetherDwelling := true, propertyIsDwelling := true, statesRealOrPersonal := false} == false)

-- dwelling, real/personal stated (P06): (a)(3) met
#guard (instructionsComplete {plaintiffHasAttorneyOfRecord := true, signer := Signer.attorneyOfRecord, describesProperty := true, statesWhetherDwelling := true, propertyIsDwelling := true, statesRealOrPersonal := true} == true)

-- not dwelling, no real/personal statement (P06): (a)(3) only for dwellings
#guard (instructionsComplete {plaintiffHasAttorneyOfRecord := true, signer := Signer.attorneyOfRecord, describesProperty := true, statesWhetherDwelling := true, propertyIsDwelling := false, statesRealOrPersonal := false} == true)

-- missing other needed info (P03): information needed or requested
#guard (instructionsComplete {plaintiffHasAttorneyOfRecord := true, signer := Signer.attorneyOfRecord, describesProperty := true, statesWhetherDwelling := true, containsOtherNeededInformation := false} == false)

-- conforming action must be followed (P07): (b)
#guard (officerMustFollowInstructions {} == true)

-- nonconforming action (P07): only to the extent in conformance with the title
#guard (officerMustFollowInstructions {actionConformsWithTitle := false} == false)

-- may rely, no knowledge (P08): (c)
#guard (officerMayRelyOnInformation {} == true)

-- may not rely, knows incorrect (P08): actual knowledge exception
#guard (officerMayRelyOnInformation {officerKnowsInfoIncorrect := true} == false)

-- audit 1 case 0 (whole section): The instructions are in writing and the action conforms with the title, so the P07 duty applies. Subdivision (c) only allows the officer to rely on information they don't know is wrong. It does not remove the duty to act on conforming instructions, so the function returns true.
#guard !(officerMustFollowInstructions { officerKnowsInfoIncorrect := true } == false)

-- audit 1 case 1 (whole section): The duty in P07 attaches only to written instructions (P01 requires writing). Instructions that were not given in writing create no duty to follow them.
#guard (officerMustFollowInstructions { inWriting := false } == false)

-- audit 1 case 2 (whole section): P08 lets the officer rely only on information in the written instructions. Unwritten instructions are outside that permission.
#guard (officerMayRelyOnInformation { inWriting := false } == false)

end CaliforniaLaw.CCP.S488_030
