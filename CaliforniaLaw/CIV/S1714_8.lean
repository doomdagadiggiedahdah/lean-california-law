/-!
# Civil Code § 1714.8

Status: **passed**

## The law

Stats. 1978, Ch. 1358. In force from between 1978-01-01 and 1980-01-01 (exact day not in files).

**P01** (a) No health care provider shall be liable for professional negligence or malpractice for any occurrence or result solely on the basis that the occurrence or result was caused by the natural course of a disease or condition, or was the natural or expected result of reasonable treatment rendered for the disease or condition.

**P02** This section shall not be construed so as to limit liability for the failure to inform of the risks of treatment or failure to accept treatment, or for negligent diagnosis or treatment or the negligent failure to diagnose or treat.

**P03** (b) As used in this section, “health
care provider” means any person licensed or certified pursuant to Division 2 (commencing with Section 500) of the Business and Professions Code, or licensed pursuant to the Osteopathic Initiative Act or the Chiropractic Initiative Act, or certified pursuant to Chapter 2.5 (commencing with Section 1440) of Division 2 of the Health and Safety Code, and any clinic, health dispensary, or health facility licensed pursuant to Division 2 (commencing with Section 1200) of the Health and Safety Code.
-/

/-!
## Choices made where the text is open

- "Solely on the basis" is read as: any P02 ground (failure to inform, failure to accept treatment, negligent diagnosis or treatment) removes the bar. A court may read it more narrowly.
- Whether a person or facility is a "health care provider" under P03 is taken as a given input (isHealthCareProvider); the licensing statutes are outside this section.
- failureToAcceptTreatment: P02 can be read as "failure to inform of the risks of ... failure to accept treatment" rather than a separate basis of "failure to accept treatment"; so whether this field alone defeats the bar is not forced.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'failure to inform of the risks of treatment or failure to accept treatment' most naturally reads as failure to inform of the risks of (treatment or of refusing treatment). The code instead has a standalone field 'claim rests on failure to accept treatment'. If that field is read as failure to inform of the risks of refusing treatment, the result matches the text. As a literal patient refusal, the field does not fit P02. No answer clearly contradicts the text.
- 'solely on the basis' is modelled only through the P02 bases. A claim that also rests on some other ground outside P02 has no field. The output still correctly says the natural-course basis alone cannot ground liability.
- the 'reasonable' requirement for treatment and the P03 licensing categories are folded into single input Booleans, so the code does not check them.
-/

namespace CaliforniaLaw.CIV.S1714_8

/-- Facts about a malpractice claim against a possible health care provider. -/
structure Case where
  /-- The defendant is a health care provider: licensed or certified under B&P Code Division 2, the Osteopathic or Chiropractic Initiative Act, or H&S Code Div. 2 Ch. 2.5, or a clinic, dispensary or facility licensed under H&S Code Div. 2 (P03). -/
  isHealthCareProvider : Bool := true
  /-- The occurrence or result was caused by the natural course of a disease or condition (P01). -/
  causedByNaturalCourse : Bool := false
  /-- The occurrence or result was the natural or expected result of reasonable treatment for the disease or condition (P01). -/
  naturalResultOfReasonableTreatment : Bool := false
  /-- The claim also rests on failure to inform of the risks of treatment (P02). -/
  failureToInformRisks : Bool := false
  /-- The claim also rests on failure to accept treatment (P02). -/
  failureToAcceptTreatment : Bool := false
  /-- The claim also rests on negligent diagnosis or treatment, or negligent failure to diagnose or treat (P02). -/
  negligentDiagnosisOrTreatment : Bool := false
  deriving DecidableEq, Repr

/-- True if this section bars liability: the defendant is a health care provider and the only basis for liability is that the result was caused by the natural course of the condition or was the natural or expected result of reasonable treatment, with no basis under P02. False otherwise. Does NOT decide whether liability exists on other grounds. -/
-- (a) "No health care provider shall be liable for professional negligence or malpractice for any
-- occurrence or result solely on the basis that the occurrence or result was caused by the natural
-- course of a disease or condition, or was the natural or expected result of reasonable treatment
-- rendered for the disease or condition."
-- "This section shall not be construed so as to limit liability for the failure to inform of the
-- risks of treatment or failure to accept treatment, or for negligent diagnosis or treatment or
-- the negligent failure to diagnose or treat."
-- (b) "health care provider" is the input field isHealthCareProvider.
-- Reading: "solely" means any P02 basis defeats the bar.
def liabilityBarredByNaturalCourse (c : Case) : Bool :=
  c.isHealthCareProvider
    && (c.causedByNaturalCourse || c.naturalResultOfReasonableTreatment)
    && !(c.failureToInformRisks || c.failureToAcceptTreatment || c.negligentDiagnosisOrTreatment)

#guard liabilityBarredByNaturalCourse { causedByNaturalCourse := true } = true
#guard liabilityBarredByNaturalCourse { naturalResultOfReasonableTreatment := true } = true
#guard liabilityBarredByNaturalCourse { causedByNaturalCourse := true, naturalResultOfReasonableTreatment := true } = true
#guard liabilityBarredByNaturalCourse {} = false
#guard liabilityBarredByNaturalCourse { causedByNaturalCourse := true, isHealthCareProvider := false } = false
#guard liabilityBarredByNaturalCourse { causedByNaturalCourse := true, failureToInformRisks := true } = false
#guard liabilityBarredByNaturalCourse { causedByNaturalCourse := true, failureToAcceptTreatment := true } = false
#guard liabilityBarredByNaturalCourse { naturalResultOfReasonableTreatment := true, negligentDiagnosisOrTreatment := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no natural-course basis (P01): section not invoked
#guard (liabilityBarredByNaturalCourse ({} : Case) == false)

-- natural course of disease (P01): no liability solely on that basis
#guard (liabilityBarredByNaturalCourse ({ causedByNaturalCourse := true } : Case) == true)

-- expected result of reasonable treatment (P01): second basis in P01
#guard (liabilityBarredByNaturalCourse ({ naturalResultOfReasonableTreatment := true } : Case) == true)

-- both natural bases (P01): either suffices
#guard (liabilityBarredByNaturalCourse ({ causedByNaturalCourse := true, naturalResultOfReasonableTreatment := true } : Case) == true)

-- not a health care provider (P01 P03): protection only for providers
#guard (liabilityBarredByNaturalCourse ({ isHealthCareProvider := false, causedByNaturalCourse := true } : Case) == false)

-- not provider, treatment result (P01 P03): protection only for providers
#guard (liabilityBarredByNaturalCourse ({ isHealthCareProvider := false, naturalResultOfReasonableTreatment := true } : Case) == false)

-- not provider, nothing (P03): nothing applies
#guard (liabilityBarredByNaturalCourse ({ isHealthCareProvider := false } : Case) == false)

-- natural course plus failure to inform (P02): P02 preserves that liability
#guard (liabilityBarredByNaturalCourse ({ causedByNaturalCourse := true, failureToInformRisks := true } : Case) == false)

-- natural course plus negligent diagnosis (P02): P02 preserves that liability
#guard (liabilityBarredByNaturalCourse ({ causedByNaturalCourse := true, negligentDiagnosisOrTreatment := true } : Case) == false)

-- treatment result plus negligent treatment (P02): not solely natural result
#guard (liabilityBarredByNaturalCourse ({ naturalResultOfReasonableTreatment := true, negligentDiagnosisOrTreatment := true } : Case) == false)

-- treatment result plus failure to inform (P02): P02 preserves that liability
#guard (liabilityBarredByNaturalCourse ({ naturalResultOfReasonableTreatment := true, failureToInformRisks := true } : Case) == false)

-- both natural plus two P02 bases (P01 P02): not solely natural course
#guard (liabilityBarredByNaturalCourse ({ causedByNaturalCourse := true, naturalResultOfReasonableTreatment := true, failureToInformRisks := true, negligentDiagnosisOrTreatment := true } : Case) == false)

-- negligence only, no natural basis (P01 P02): section not invoked
#guard (liabilityBarredByNaturalCourse ({ negligentDiagnosisOrTreatment := true } : Case) == false)

end CaliforniaLaw.CIV.S1714_8
