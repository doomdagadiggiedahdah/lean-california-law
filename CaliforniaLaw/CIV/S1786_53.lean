/-!
# Civil Code § 1786.53

Status: **passed**

## The law

Stats. 2002, Ch. 1030, Sec. 7 (AB 1068, 2001-02 session). In force from 2002-09-28.

**P01** (a) Any person who collects, assembles, evaluates, compiles, reports, transmits, transfers, or communicates information on a consumer’s character, general reputation, personnel characteristics, or mode of living, for employment purposes, which are matters of public record, and does not use the services of an investigative consumer reporting agency, shall provide that information to the consumer pursuant to subdivision (b).

**P02** For purposes of this section:

**P03** (1) “Adverse
action,” as relating to employment, means a denial of employment or any decision made for an employment purpose that adversely affects any current or prospective employee.

**P04** (2) The term “person” does not include an agency subject to the Information Practices Act of 1977 (Chapter 1 (commencing with Section 1798) of Title 1.8).

**P05** (3) “Public records” means records documenting an arrest, indictment, conviction, civil judicial action, tax lien, or outstanding judgment.

**P06** (b) (1) Any person described in subdivision (a), or any person who receives information pursuant to subdivision (a), shall provide a copy of the related public record to the consumer within seven days after receipt of the information, regardless of whether the information is received in a written or oral form.

**P07** (2) Any person shall provide on any job application form, or any other written form, a box that, if checked by the consumer, permits the consumer to waive his or her right to receive a copy of any public record obtained pursuant to this section.

**P08** (3) If any person obtains a public record pursuant to this section for the purpose of conducting an investigation for suspicion of wrongdoing or misconduct by the subject of the investigation, the person may withhold the information until the completion of the investigation.

**P09** Upon completion, the person shall provide a copy of the public record pursuant to paragraph (1), unless the consumer waived his or her rights pursuant to paragraph (2).

**P10** (4) If any person takes any adverse action as a result of receiving information pursuant to subdivision (a), the person shall provide to the
consumer a copy of the public record, regardless of whether the consumer waived his or her rights pursuant to paragraph (2).

**P11** (c) Nothing in subdivision (a) or (b) requires any person to provide the same information to any consumer on more than one occasion.
-/

/-!
## Choices made where the text is open

- After an investigation completes (P09), is the copy due within seven days of receipt, within seven days of completion, or at completion? I return uponInvestigationCompletion.
- Does P11 (no duplicate provision) also cancel the adverse-action copy duty (P10)? I let P11 override everything.
- Where the investigation exception applies and the consumer waived, no copy is owed (unless adverse action), per P09 "unless the consumer waived".
- The header has no fact for whether the public-record information was received orally vs. in writing; the rule applies either way, so none needed.
- "Adverse action" is a header fact; I assumed adverse action overrides waiver and the investigation withholding.
- After a misconduct investigation is complete (not waived), whether the duty is "within seven days of receipt" or "upon completion" — P09 says "upon completion ... pursuant to paragraph (1)".
- Adverse action taken while a misconduct investigation is still ongoing: whether P10 or the P08 withholding right controls.
-/

/-!
## Points a checker marked as unclear or missing

- When adverse action is taken while a misconduct investigation (P08) is still open, the code returns dueAfterAdverseAction. The text does not say whether P10 overrides the right to withhold under P08 or only overrides the waiver.
- P11 (provide the same information only once) is applied ahead of the P10 adverse-action copy. P11 covers all of subdivision (b), so this is the plain reading.
- The code does not model whether the 7-day deadline in P06 has passed, or whether the information arrived in written or oral form (P06 says the form does not matter).
-/

namespace CaliforniaLaw.CIV.S1786_53

/-- What the person must do about giving the consumer a copy of the public record. -/
inductive CopyDuty where
  /-- No duty to provide a copy now. -/
  | noDuty
  /-- Copy due within seven days after receipt of the information (P06). -/
  | withinSevenDaysOfReceipt
  /-- Copy may be withheld; due upon completion of the investigation (P08, P09). -/
  | uponInvestigationCompletion
  /-- Adverse action taken: copy must be provided even if the consumer waived; no deadline stated (P10). -/
  | dueAfterAdverseAction
  deriving DecidableEq, Repr

/-- One person's handling of public-record information about a consumer for employment (CIV 1786.53). -/
structure Case where
  /-- The person collects, reports, receives etc. information on the consumer's character, reputation, personnel characteristics or mode of living, for employment purposes (P01, P06). -/
  handlesEmploymentInfo : Bool := true
  /-- The information is from public records: records of an arrest, indictment, conviction, civil judicial action, tax lien or outstanding judgment (P05). -/
  isPublicRecordInfo : Bool := true
  /-- The person uses an investigative consumer reporting agency (P01). -/
  usesInvestigativeAgency : Bool := false
  /-- The person is an agency subject to the Information Practices Act of 1977, so is not a "person" (P04). -/
  isInformationPracticesActAgency : Bool := false
  /-- The consumer checked the box waiving the right to a copy (P07). -/
  consumerWaived : Bool := false
  /-- The record was obtained to investigate suspected wrongdoing or misconduct by the consumer (P08). -/
  obtainedForMisconductInvestigation : Bool := false
  /-- That investigation has been completed (P09). -/
  investigationComplete : Bool := false
  /-- The person took adverse action (denial of employment or decision adversely affecting a current or prospective employee) as a result of the information (P03, P10). -/
  adverseActionTaken : Bool := false
  /-- The person already gave the consumer the same information on an earlier occasion (P11). -/
  alreadyProvidedSameInfo : Bool := false
  deriving DecidableEq, Repr

-- (a) duty applies to a "person" handling public-record employment info without an investigative agency; IPA agencies are not "persons".
-- "(c) Nothing in subdivision (a) or (b) requires any person to provide the same information to any consumer on more than one occasion."
--   Read plainly: applies to the adverse-action copy too (it is in subdivision (b)). Listed in questions.
-- "(4) If any person takes any adverse action ..., the person shall provide ... a copy of the public record, regardless of whether the consumer waived"
-- "(2) ... box that, if checked by the consumer, permits the consumer to waive ..."  -> waived: no duty.
-- "(3) ... may withhold the information until the completion of the investigation. Upon completion, the person shall provide a copy ... pursuant to paragraph (1), unless the consumer waived"
--   Reading chosen: while or after the investigation the duty is reported as uponInvestigationCompletion (deadline after completion unclear).
-- "(1) ... shall provide a copy ... within seven days after receipt of the information"
/-- The person's duty to give the consumer a copy of the public record. Does NOT cover the application-form waiver box duty (P07). -/
def copyDuty (c : Case) : CopyDuty :=
  if !c.handlesEmploymentInfo || !c.isPublicRecordInfo || c.usesInvestigativeAgency || c.isInformationPracticesActAgency then
    CopyDuty.noDuty
  else if c.alreadyProvidedSameInfo then CopyDuty.noDuty
  else if c.adverseActionTaken then CopyDuty.dueAfterAdverseAction
  else if c.consumerWaived then CopyDuty.noDuty
  else if c.obtainedForMisconductInvestigation then CopyDuty.uponInvestigationCompletion
  else CopyDuty.withinSevenDaysOfReceipt

#guard copyDuty {} == CopyDuty.withinSevenDaysOfReceipt
#guard copyDuty { handlesEmploymentInfo := false } == CopyDuty.noDuty
#guard copyDuty { isPublicRecordInfo := false } == CopyDuty.noDuty
#guard copyDuty { usesInvestigativeAgency := true } == CopyDuty.noDuty
#guard copyDuty { isInformationPracticesActAgency := true } == CopyDuty.noDuty
#guard copyDuty { consumerWaived := true } == CopyDuty.noDuty
#guard copyDuty { consumerWaived := true, adverseActionTaken := true } == CopyDuty.dueAfterAdverseAction
#guard copyDuty { obtainedForMisconductInvestigation := true } == CopyDuty.uponInvestigationCompletion
#guard copyDuty { obtainedForMisconductInvestigation := true, investigationComplete := true } == CopyDuty.uponInvestigationCompletion
#guard copyDuty { obtainedForMisconductInvestigation := true, consumerWaived := true, investigationComplete := true } == CopyDuty.noDuty
#guard copyDuty { obtainedForMisconductInvestigation := true, adverseActionTaken := true } == CopyDuty.dueAfterAdverseAction
#guard copyDuty { alreadyProvidedSameInfo := true } == CopyDuty.noDuty
#guard copyDuty { alreadyProvidedSameInfo := true, adverseActionTaken := true } == CopyDuty.noDuty

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- basic duty (P01 P06): copy within seven days after receipt
#guard (copyDuty {} == CopyDuty.withinSevenDaysOfReceipt)

-- uses investigative agency (P01): only persons not using an agency
#guard (copyDuty {usesInvestigativeAgency := true} == CopyDuty.noDuty)

-- Information Practices Act agency (P04): not a person
#guard (copyDuty {isInformationPracticesActAgency := true} == CopyDuty.noDuty)

-- not public record info (P01 P05): only matters of public record
#guard (copyDuty {isPublicRecordInfo := false} == CopyDuty.noDuty)

-- not employment info (P01): only employment purposes
#guard (copyDuty {handlesEmploymentInfo := false} == CopyDuty.noDuty)

-- consumer waived (P07): waiver of right to receive copy
#guard (copyDuty {consumerWaived := true} == CopyDuty.noDuty)

-- investigation ongoing (P08): may withhold until completion
#guard (copyDuty {obtainedForMisconductInvestigation := true} == CopyDuty.uponInvestigationCompletion)

-- investigation complete but waived (P09): unless consumer waived
#guard (copyDuty {obtainedForMisconductInvestigation := true, investigationComplete := true, consumerWaived := true} == CopyDuty.noDuty)

-- investigation ongoing and waived (P08 P09): waiver removes the copy duty
#guard (copyDuty {obtainedForMisconductInvestigation := true, consumerWaived := true} == CopyDuty.noDuty)

-- adverse action (P10): adverse action requires copy
#guard (copyDuty {adverseActionTaken := true} == CopyDuty.dueAfterAdverseAction)

-- adverse action despite waiver (P10): regardless of waiver
#guard (copyDuty {adverseActionTaken := true, consumerWaived := true} == CopyDuty.dueAfterAdverseAction)

-- already provided (P11): not required more than once
#guard (copyDuty {alreadyProvidedSameInfo := true} == CopyDuty.noDuty)

-- already provided, adverse action (P10 P11): nothing in (b) requires the same information on more than one occasion
#guard (copyDuty {alreadyProvidedSameInfo := true, adverseActionTaken := true} == CopyDuty.noDuty)

-- agency user takes adverse action (P01 P10): information not received pursuant to subdivision (a)
#guard (copyDuty {usesInvestigativeAgency := true, adverseActionTaken := true} == CopyDuty.noDuty)

-- IPA agency takes adverse action (P04 P10): not a person
#guard (copyDuty {isInformationPracticesActAgency := true, adverseActionTaken := true} == CopyDuty.noDuty)

end CaliforniaLaw.CIV.S1786_53
