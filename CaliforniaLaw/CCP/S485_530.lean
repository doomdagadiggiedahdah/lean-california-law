/-!
# Code of Civil Procedure § 485.530

Status: **passed**

## The law

Stats. 1976, Ch. 437. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** (a) The application shall be supported by an affidavit showing both of the following:

**P02** (1) The plaintiff would suffer great or irreparable injury (within the meaning of Section 485.010) if the issuance of the writ of attachment were delayed until the matter could be heard on notice.

**P03** (2) The property sought to be attached is not exempt from attachment.

**P04** (b) The affidavit in support of the showing required by paragraph (2) of subdivision (a) may be based on
the affiant’s information and belief.
-/

/-!
## Choices made where the text is open

- The header has no fact for whether the injury showing rests on information and belief; I assumed the injury showing is acceptable as given (information and belief is expressly allowed only for non-exemption). Consider adding such a fact if it matters.
- Whether nonExemptionOnInformationAndBelief = true with showsPropertyNotExempt = false counts as the non-exemption showing is left out.
- Whether the injury showing may also rest on information and belief (P04 permits it only for (a)(2), but does not expressly forbid it for (a)(1)) is not captured by the facts and is left out.
-/

/-!
## Points a checker marked as unclear or missing

- P04 lets only the non-exemption showing (P03) rest on information and belief; there is no fact for the basis of the injury showing (P02), so an affidavit whose injury showing rests only on information and belief cannot be told apart and would be scored sufficient.
-/

namespace CaliforniaLaw.CCP.S485_530

/-- Facts about the affidavit supporting an application for a writ of attachment (CCP 485.530). -/
structure Case where
  /-- True if the application is supported by an affidavit (P01). -/
  hasAffidavit : Bool := false
  /-- True if the affidavit shows the plaintiff would suffer great or irreparable injury (within Section 485.010) if issuance were delayed until a noticed hearing (P02). -/
  showsGreatOrIrreparableInjury : Bool := false
  /-- True if the affidavit shows the property sought to be attached is not exempt from attachment (P03). -/
  showsPropertyNotExempt : Bool := false
  /-- True if the showing about non-exemption is based on the affiant's information and belief (P04). -/
  nonExemptionOnInformationAndBelief : Bool := false
  deriving DecidableEq, Repr

-- "(a) The application shall be supported by an affidavit showing both of the following:
-- (1) The plaintiff would suffer great or irreparable injury ... (2) The property sought to be attached is not exempt from attachment.
-- (b) The affidavit in support of the showing required by paragraph (2) of subdivision (a) may be based on the affiant's information and belief."
-- Information and belief only relaxes the basis of the non-exemption showing, so it does not change the result;
-- the injury showing has no such relaxation, but the header has no fact for its basis.
/-- True if the affidavit requirement is met (P01-P04): an affidavit shows both the great or irreparable injury and non-exemption; information and belief suffices for the non-exemption showing only. Does NOT cover whether the showing is true or the writ issues. -/
def affidavitSufficient (c : Case) : Bool :=
  c.hasAffidavit && c.showsGreatOrIrreparableInjury && c.showsPropertyNotExempt

#guard affidavitSufficient { hasAffidavit := true, showsGreatOrIrreparableInjury := true, showsPropertyNotExempt := true } == true
#guard affidavitSufficient { hasAffidavit := false, showsGreatOrIrreparableInjury := true, showsPropertyNotExempt := true } == false
#guard affidavitSufficient { hasAffidavit := true, showsGreatOrIrreparableInjury := false, showsPropertyNotExempt := true } == false
#guard affidavitSufficient { hasAffidavit := true, showsGreatOrIrreparableInjury := true, showsPropertyNotExempt := false } == false
#guard affidavitSufficient { hasAffidavit := true, showsGreatOrIrreparableInjury := true, showsPropertyNotExempt := true, nonExemptionOnInformationAndBelief := true } == true
#guard affidavitSufficient { hasAffidavit := true, showsGreatOrIrreparableInjury := true, showsPropertyNotExempt := false, nonExemptionOnInformationAndBelief := true } == false
#guard affidavitSufficient {} == false
#guard affidavitSufficient { showsGreatOrIrreparableInjury := true, showsPropertyNotExempt := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- affidavit shows both (P01 P02 P03): both showings made
#guard (affidavitSufficient { hasAffidavit := true, showsGreatOrIrreparableInjury := true, showsPropertyNotExempt := true } == true)

-- non-exemption on information and belief (P04): information and belief allowed for (a)(2)
#guard (affidavitSufficient { hasAffidavit := true, showsGreatOrIrreparableInjury := true, showsPropertyNotExempt := true, nonExemptionOnInformationAndBelief := true } == true)

-- no affidavit (P01): must be supported by affidavit
#guard (affidavitSufficient { hasAffidavit := false, showsGreatOrIrreparableInjury := true, showsPropertyNotExempt := true } == false)

-- no injury showing (P02): both required
#guard (affidavitSufficient { hasAffidavit := true, showsGreatOrIrreparableInjury := false, showsPropertyNotExempt := true } == false)

-- no non-exemption showing (P03): both required
#guard (affidavitSufficient { hasAffidavit := true, showsGreatOrIrreparableInjury := true, showsPropertyNotExempt := false } == false)

-- affidavit with nothing (P01): neither showing
#guard (affidavitSufficient { hasAffidavit := true } == false)

-- nothing (P01): no affidavit
#guard (affidavitSufficient {} == false)

-- no affidavit, info and belief (P01 P04): no affidavit
#guard (affidavitSufficient { hasAffidavit := false, showsGreatOrIrreparableInjury := true, showsPropertyNotExempt := true, nonExemptionOnInformationAndBelief := true } == false)

-- no injury, info and belief (P02 P04): injury showing still required
#guard (affidavitSufficient { hasAffidavit := true, showsGreatOrIrreparableInjury := false, showsPropertyNotExempt := true, nonExemptionOnInformationAndBelief := true } == false)

-- only injury (P01 P03): non-exemption missing
#guard (affidavitSufficient { hasAffidavit := true, showsGreatOrIrreparableInjury := true } == false)

-- only non-exemption (P01 P02): injury missing
#guard (affidavitSufficient { hasAffidavit := true, showsPropertyNotExempt := true } == false)

-- showings without affidavit (P01): no affidavit
#guard (affidavitSufficient { showsGreatOrIrreparableInjury := true } == false)

end CaliforniaLaw.CCP.S485_530
