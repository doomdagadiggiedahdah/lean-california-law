/-!
# Code of Civil Procedure § 1173

Status: **passed**

## The law

Stats. 1885, Ch. 121. In force from between 1885-01-01 and 1887-01-01 (exact day not in files).

**P01** When, upon the trial of any proceeding under this chapter, it appears from the evidence that the defendant has been guilty of either a forcible entry or a forcible or unlawful detainer, and other than the offense charged in the complaint, the Judge must order that such complaint be forthwith amended to conform to such proofs; such amendment must be made without any imposition of terms.

**P02** No continuance shall be permitted upon account of such amendment unless the defendant, by affidavit filed, shows to the satisfaction of the Court good cause therefor.
-/

/-!
## Choices made where the text is open

- "Forthwith" (P01) is not modelled as a time limit; the model only says whether the order is required.
- If the complaint was already amended, I treat the Judge as no longer needing to order it. Please confirm.
- continuancePermitted checks only the affidavit and the court's good-cause finding. It does not check that an amendment happened, because the header fields already say the affidavit is about the amendment. Please confirm.
- The header has no field for whether a continuance is mandatory once good cause is shown. I read P02 as only permitting it.
- Whether the judge must still order an amendment when the complaint has already been amended to conform to the proofs.
- Whether a continuance can be "permitted" under P02 when no amendment arises at all (no qualifying evidence).
-/

/-!
## Points a checker marked as unclear or missing

- 'without any imposition of terms' (P01) is not modeled as an output; it is a fixed rule with no facts, so no answer changes.
-/

namespace CaliforniaLaw.CCP.S1173

/-- Facts about one unlawful-detainer-type trial under CCP 1173. -/
structure Case where
  /-- P01: the evidence at trial shows the defendant is guilty of a forcible entry or a forcible or unlawful detainer. -/
  evidenceShowsEntryOrDetainer : Bool := false
  /-- P01: that entry or detainer is a different offense from the one charged in the complaint. -/
  offenseDiffersFromComplaint : Bool := false
  /-- P01: the complaint has already been amended to conform to the proofs. -/
  alreadyAmended : Bool := false
  /-- P02: the defendant filed an affidavit asking for a continuance because of the amendment. -/
  defendantFiledAffidavit : Bool := false
  /-- P02: the Court is satisfied that the affidavit shows good cause for a continuance (a court finding, one yes/no). -/
  courtSatisfiedGoodCause : Bool := false
  deriving DecidableEq, Repr

/-- Whether the Judge must order the complaint amended to conform to the proofs (P01). Does NOT cover terms (none may be imposed) or continuances. -/
/- "When, upon the trial of any proceeding under this chapter, it appears from the evidence that the defendant has been guilty of either a forcible entry or a forcible or unlawful detainer, and other than the offense charged in the complaint, the Judge must order that such complaint be forthwith amended to conform to such proofs"
   Plain reading: the order is needed only if not already amended. -/
def mustOrderAmendment (c : Case) : Bool :=
  c.evidenceShowsEntryOrDetainer && c.offenseDiffersFromComplaint && !c.alreadyAmended

/-- Whether a continuance on account of the amendment is permitted (P02). Does NOT cover continuances for other reasons. -/
/- "No continuance shall be permitted upon account of such amendment unless the defendant, by affidavit filed, shows to the satisfaction of the Court good cause therefor."
   The affidavit fields are already about the amendment, so no further amendment fact is checked. -/
def continuancePermitted (c : Case) : Bool :=
  c.defendantFiledAffidavit && c.courtSatisfiedGoodCause

#guard mustOrderAmendment { evidenceShowsEntryOrDetainer := true, offenseDiffersFromComplaint := true } = true
#guard mustOrderAmendment { evidenceShowsEntryOrDetainer := true, offenseDiffersFromComplaint := false } = false
#guard mustOrderAmendment { evidenceShowsEntryOrDetainer := false, offenseDiffersFromComplaint := true } = false
#guard mustOrderAmendment { evidenceShowsEntryOrDetainer := true, offenseDiffersFromComplaint := true, alreadyAmended := true } = false
#guard mustOrderAmendment {} = false
#guard continuancePermitted { defendantFiledAffidavit := true, courtSatisfiedGoodCause := true } = true
#guard continuancePermitted { defendantFiledAffidavit := true, courtSatisfiedGoodCause := false } = false
#guard continuancePermitted { defendantFiledAffidavit := false, courtSatisfiedGoodCause := true } = false
#guard continuancePermitted {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- different offense proved (P01): judge must order amendment
#guard (mustOrderAmendment {evidenceShowsEntryOrDetainer := true, offenseDiffersFromComplaint := true} == true)

-- same offense as charged (P01): only offenses other than the one charged
#guard (mustOrderAmendment {evidenceShowsEntryOrDetainer := true, offenseDiffersFromComplaint := false} == false)

-- no proof of entry or detainer (P01): evidence must show guilt
#guard (mustOrderAmendment {evidenceShowsEntryOrDetainer := false, offenseDiffersFromComplaint := true} == false)

-- nothing (P01): no condition met
#guard (mustOrderAmendment {} == false)

-- amendment with affidavit facts (P01): continuance facts do not affect the duty
#guard (mustOrderAmendment {evidenceShowsEntryOrDetainer := true, offenseDiffersFromComplaint := true, defendantFiledAffidavit := true, courtSatisfiedGoodCause := true} == true)

-- no proof but affidavit facts (P01): no qualifying evidence
#guard (mustOrderAmendment {defendantFiledAffidavit := true, courtSatisfiedGoodCause := true} == false)

-- affidavit and good cause (P02): good cause shown by affidavit
#guard (continuancePermitted {evidenceShowsEntryOrDetainer := true, offenseDiffersFromComplaint := true, defendantFiledAffidavit := true, courtSatisfiedGoodCause := true} == true)

-- affidavit, court not satisfied (P02): must satisfy court
#guard (continuancePermitted {evidenceShowsEntryOrDetainer := true, offenseDiffersFromComplaint := true, defendantFiledAffidavit := true, courtSatisfiedGoodCause := false} == false)

-- no affidavit (P02): showing must be by affidavit filed
#guard (continuancePermitted {evidenceShowsEntryOrDetainer := true, offenseDiffersFromComplaint := true, defendantFiledAffidavit := false, courtSatisfiedGoodCause := true} == false)

-- neither (P02): no continuance by default
#guard (continuancePermitted {evidenceShowsEntryOrDetainer := true, offenseDiffersFromComplaint := true} == false)

-- already amended, good cause (P02): continuance on account of the amendment with good cause
#guard (continuancePermitted {evidenceShowsEntryOrDetainer := true, offenseDiffersFromComplaint := true, alreadyAmended := true, defendantFiledAffidavit := true, courtSatisfiedGoodCause := true} == true)

-- already amended, no affidavit (P02): no affidavit
#guard (continuancePermitted {evidenceShowsEntryOrDetainer := true, offenseDiffersFromComplaint := true, alreadyAmended := true} == false)

end CaliforniaLaw.CCP.S1173
