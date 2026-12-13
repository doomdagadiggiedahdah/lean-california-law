/-!
# Civil Code § 3339

Status: **passed**

## The law

Stats. 2024, Ch. 853, Sec. 17 (AB 3281, 2023-24 session). In force from 2025-01-01.

**P01** The Legislature finds and declares the following:

**P02** (a) All protections, rights, and remedies available under state law, except any reinstatement remedy prohibited by federal law, are available to all individuals regardless of immigration status who have applied for employment, or who are or who have been employed, in this state.

**P03** (b) For purposes of enforcing state labor, employment, civil rights, consumer protection, and housing laws, a person’s immigration status is irrelevant to the issue of liability, and in proceedings or discovery undertaken to enforce those state laws no inquiry shall be permitted into a person’s immigration status unless the person seeking to make this inquiry has shown by clear and convincing evidence
that this inquiry is necessary in order to comply with federal immigration law.

**P04** (c) The provisions of this section are declaratory of existing law.

**P05** (d) The provisions of this section are severable.

**P06** If any provision of this section or its application is held invalid, that invalidity shall not affect other provisions or applications that can be given effect without the invalid provision or application.

**P07** (e) Any waiver of a provision of this section is contrary to public policy and is void and unenforceable.
-/

/-!
## Choices made where the text is open

- P02 is stated as a legislative finding ("The Legislature finds and declares"); whether it creates binding rights or only declares existing law is for a court. I treated it as a rule.
- P02 covers only people who applied for employment or are or were employed; others (for example consumers or tenants) are not covered by remedyAvailable, which returns false for them. Their protection under P03 is separate.
- P03 says "immigration status is irrelevant to the issue of liability"; the header has no function for liability, so it is not modelled.
- The header has no fact for a waiver (P07), so the "void waiver" rule is not modelled. Header may be missing a waiver fact.
- Whether a particular proceeding is "state labor, employment, civil rights, consumer protection, and housing laws" is given by the header fact, not decided here.
-/

/-!
## Points a checker marked as unclear or missing

- remedyAvailable returns false for a person who never applied for or held employment in the state. P02 does not cover such a person, so 'not guaranteed by this section' is a fair reading.
- P03's rule that immigration status is irrelevant to liability, and P07's voiding of waivers, have no function or fields. They do not change the two modeled outputs.
-/

namespace CaliforniaLaw.CIV.S3339

/-- One person and one proceeding or claim in California. -/
structure Case where
  /-- The proceeding or discovery is to enforce a state labor, employment, civil rights, consumer protection or housing law (P03). -/
  enforcingProtectedStateLaw : Bool := true
  /-- The party seeking to inquire into immigration status has shown by clear and convincing evidence that the inquiry is necessary to comply with federal immigration law (P03). -/
  showedInquiryNecessaryForFederalLaw : Bool := false
  /-- The person applied for employment, or is or was employed, in California (P02). -/
  appliedOrEmployedInCalifornia : Bool := true
  /-- The remedy sought is reinstatement (P02). -/
  remedyIsReinstatement : Bool := false
  /-- Federal law prohibits reinstatement for this person (P02). -/
  federalLawProhibitsReinstatement : Bool := false
  deriving DecidableEq, Repr

/-- True if an inquiry into a person's immigration status may be permitted in the proceeding or discovery: only when enforcing the listed state laws and the clear and convincing showing was made; always true if the proceeding is not one of the listed kinds (this section does not limit it). Does NOT cover other limits on discovery. -/
/- Law (P03): "in proceedings or discovery undertaken to enforce those state laws no inquiry shall be permitted into a person's immigration status unless the person seeking to make this inquiry has shown by clear and convincing evidence that this inquiry is necessary in order to comply with federal immigration law." -/
def immigrationInquiryPermitted (c : Case) : Bool :=
  if c.enforcingProtectedStateLaw then c.showedInquiryNecessaryForFederalLaw else true

/-- True if the state-law protection, right or remedy sought is available to the person regardless of immigration status: the person applied or was employed in California and it is not a reinstatement remedy prohibited by federal law. Does NOT cover whether the underlying claim succeeds. -/
/- Law (P02): "All protections, rights, and remedies available under state law, except any reinstatement remedy prohibited by federal law, are available to all individuals regardless of immigration status who have applied for employment, or who are or who have been employed, in this state." -/
def remedyAvailable (c : Case) : Bool :=
  c.appliedOrEmployedInCalifornia &&
  !(c.remedyIsReinstatement && c.federalLawProhibitsReinstatement)

#guard !(immigrationInquiryPermitted {})
#guard immigrationInquiryPermitted { showedInquiryNecessaryForFederalLaw := true }
#guard immigrationInquiryPermitted { enforcingProtectedStateLaw := false }
#guard immigrationInquiryPermitted { enforcingProtectedStateLaw := false, showedInquiryNecessaryForFederalLaw := true }
#guard remedyAvailable {}
#guard !(remedyAvailable { appliedOrEmployedInCalifornia := false })
#guard !(remedyAvailable { remedyIsReinstatement := true, federalLawProhibitsReinstatement := true })
#guard remedyAvailable { remedyIsReinstatement := true, federalLawProhibitsReinstatement := false }
#guard remedyAvailable { remedyIsReinstatement := false, federalLawProhibitsReinstatement := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- labor case, no showing (P03): no inquiry without clear and convincing showing
#guard (immigrationInquiryPermitted {} == false)

-- labor case, showing made (P03): exception
#guard (immigrationInquiryPermitted {showedInquiryNecessaryForFederalLaw := true} == true)

-- other proceeding (P03): section does not limit
#guard (immigrationInquiryPermitted {enforcingProtectedStateLaw := false} == true)

-- other proceeding with showing (P03): not limited
#guard (immigrationInquiryPermitted {enforcingProtectedStateLaw := false, showedInquiryNecessaryForFederalLaw := true} == true)

-- employee, ordinary remedy (P02): available regardless of status
#guard (remedyAvailable {} == true)

-- reinstatement not prohibited (P02): only federally prohibited reinstatement excluded
#guard (remedyAvailable {remedyIsReinstatement := true} == true)

-- federal prohibition but not reinstatement (P02): remedy sought is not reinstatement
#guard (remedyAvailable {federalLawProhibitsReinstatement := true} == true)

-- prohibited reinstatement (P02): exception
#guard (remedyAvailable {remedyIsReinstatement := true, federalLawProhibitsReinstatement := true} == false)

-- never applied or employed (P02): covers only applicants and employees
#guard (remedyAvailable {appliedOrEmployedInCalifornia := false} == false)

-- never applied, prohibited reinstatement (P02): both fail
#guard (remedyAvailable {appliedOrEmployedInCalifornia := false, remedyIsReinstatement := true, federalLawProhibitsReinstatement := true} == false)

-- showing does not affect remedy (P02 P03): showing only concerns inquiry
#guard (remedyAvailable {showedInquiryNecessaryForFederalLaw := true} == true)

-- remedy facts do not affect inquiry (P03): inquiry still barred without showing
#guard (immigrationInquiryPermitted {remedyIsReinstatement := true, federalLawProhibitsReinstatement := true} == false)

end CaliforniaLaw.CIV.S3339
