/-!
# Code of Civil Procedure § 460

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** In an action for libel or slander it is not necessary to state in the complaint any extrinsic facts for the purpose of showing the application to the plaintiff of the defamatory matter out of which the cause of action arose; but it is sufficient to state, generally, that the same was published or spoken concerning the plaintiff; and if such allegation be controverted, the plaintiff must establish on the trial that it was so published or spoken.
-/

/-!
## Choices made where the text is open

- If the defendant controverts but the complaint never made the general allegation, must the plaintiff still prove application at trial? I did not require the general allegation for plaintiffMustProveApplication (following the header description).
- A libel complaint that states extrinsic facts showing application to the plaintiff but does not make the general allegation: the section says extrinsic facts are not necessary, not that they are insufficient, so whether the complaint is sufficient is not fixed by the words.
- A libel action where the defendant "controverts" but the complaint never made the general allegation: P01 ties the trial burden to "such allegation", so whether the duty arises is unclear.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says a general allegation is sufficient. It does not say that pleading extrinsic facts without a general allegation is insufficient. The code requires the general allegation, which is a fair reading of what this section itself makes sufficient.
-/

namespace CaliforniaLaw.CCP.S460

/-- A libel or slander complaint and trial (CCP 460). -/
structure Case where
  /-- The action is for libel or slander (P01). -/
  isLibelOrSlander : Bool := false
  /-- The complaint alleges generally that the defamatory matter was published or spoken concerning the plaintiff (P01). -/
  complaintAllegesGenerally : Bool := false
  /-- The complaint also states extrinsic facts showing application of the matter to the plaintiff (P01). -/
  complaintStatesExtrinsicFacts : Bool := false
  /-- The defendant controverts the allegation that the matter was published or spoken concerning the plaintiff (P01). -/
  allegationControverted : Bool := false
  deriving DecidableEq, Repr

/-- Whether the complaint is sufficient on the point of showing that the matter applies to the plaintiff: true for a libel or slander action whose complaint alleges generally that it was published or spoken concerning the plaintiff, without needing extrinsic facts (P01). Does NOT cover other pleading requirements. -/
-- P01: "it is not necessary to state in the complaint any extrinsic facts ... but it is
-- sufficient to state, generally, that the same was published or spoken concerning the plaintiff"
-- Extrinsic facts are neither needed nor harmful, so that field is ignored.
def complaintSufficientOnApplication (c : Case) : Bool :=
  c.isLibelOrSlander && c.complaintAllegesGenerally

/-- Whether the plaintiff must establish at trial that the matter was published or spoken concerning the plaintiff: true when the allegation is controverted in a libel or slander action (P01). Does NOT cover whether the plaintiff succeeds. -/
-- P01: "if such allegation be controverted, the plaintiff must establish on the trial that
-- it was so published or spoken."
def plaintiffMustProveApplication (c : Case) : Bool :=
  c.isLibelOrSlander && c.allegationControverted

#guard complaintSufficientOnApplication { isLibelOrSlander := true, complaintAllegesGenerally := true } = true
#guard complaintSufficientOnApplication { isLibelOrSlander := true, complaintAllegesGenerally := true, complaintStatesExtrinsicFacts := true } = true
#guard complaintSufficientOnApplication { isLibelOrSlander := true } = false
#guard complaintSufficientOnApplication { complaintAllegesGenerally := true } = false
#guard plaintiffMustProveApplication { isLibelOrSlander := true, allegationControverted := true } = true
#guard plaintiffMustProveApplication { isLibelOrSlander := true } = false
#guard plaintiffMustProveApplication { allegationControverted := true } = false
#guard plaintiffMustProveApplication {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- libel, general allegation only (P01): sufficient to state generally that it was published concerning plaintiff; extrinsic facts not needed
#guard (complaintSufficientOnApplication {isLibelOrSlander := true, complaintAllegesGenerally := true} == true)

-- libel, general allegation plus extrinsic facts (P01): general allegation suffices; extra facts do not hurt
#guard (complaintSufficientOnApplication {isLibelOrSlander := true, complaintAllegesGenerally := true, complaintStatesExtrinsicFacts := true} == true)

-- libel, nothing alleged on application (P01): neither the general allegation nor extrinsic facts is stated
#guard (complaintSufficientOnApplication {isLibelOrSlander := true} == false)

-- not libel or slander (P01): rule applies only to actions for libel or slander
#guard (complaintSufficientOnApplication {complaintAllegesGenerally := true} == false)

-- not libel, with extrinsic facts and allegation (P01): rule limited to libel or slander
#guard (complaintSufficientOnApplication {complaintAllegesGenerally := true, complaintStatesExtrinsicFacts := true} == false)

-- libel, general allegation, controverted: still sufficient (P01): controverting goes to proof at trial, not sufficiency of the complaint
#guard (complaintSufficientOnApplication {isLibelOrSlander := true, complaintAllegesGenerally := true, allegationControverted := true} == true)

-- slander, allegation controverted (P01): if controverted, plaintiff must establish at trial it was so published or spoken
#guard (plaintiffMustProveApplication {isLibelOrSlander := true, complaintAllegesGenerally := true, allegationControverted := true} == true)

-- slander, allegation not controverted (P01): duty arises only if allegation is controverted
#guard (plaintiffMustProveApplication {isLibelOrSlander := true, complaintAllegesGenerally := true} == false)

-- not libel, controverted (P01): section applies only to libel or slander
#guard (plaintiffMustProveApplication {complaintAllegesGenerally := true, allegationControverted := true} == false)

-- libel, allegation and extrinsic facts, controverted (P01): allegation controverted
#guard (plaintiffMustProveApplication {isLibelOrSlander := true, complaintAllegesGenerally := true, complaintStatesExtrinsicFacts := true, allegationControverted := true} == true)

-- libel, no allegation, not controverted (P01): nothing controverted
#guard (plaintiffMustProveApplication {isLibelOrSlander := true} == false)

-- nothing at all (P01): not a libel or slander action
#guard (plaintiffMustProveApplication {} == false && complaintSufficientOnApplication {} == false)

end CaliforniaLaw.CCP.S460
