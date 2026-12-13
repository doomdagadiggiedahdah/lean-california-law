/-!
# Labor Code § 1171.5

Status: **passed**

## The law

Stats. 2017, Ch. 160, Sec. 4 (AB 1690, 2017-18 session). In force from 2018-01-01.

**P01** The Legislature finds and declares the following:

**P02** (a) All protections, rights, and remedies available under state law, except any reinstatement remedy prohibited by federal law, are available to all individuals regardless of immigration status who have applied for employment, or who are or who have been employed, in this state.

**P03** (b) For purposes of enforcing state labor, employment, civil rights, consumer protection, and housing
laws, a person’s immigration status is irrelevant to the issue of liability, and in proceedings or discovery undertaken to enforce those state laws no inquiry shall be permitted into a person’s immigration status unless the person seeking to make this inquiry has shown by clear and convincing evidence that the inquiry is necessary in order to comply with federal immigration law.

**P04** (c) The provisions of this section are declaratory of existing law.

**P05** (d) The provisions of this section are severable.

**P06** If any provision of this section or its application is held invalid, that invalidity shall not affect other provisions or applications that can be given effect without the invalid provision or application.
-/

/-!
## Choices made where the text is open

- P03: when the proceeding is not an enforcement proceeding, or the law is `other`, inquiryPermitted returns `false` as the list of facts says, although the section is silent there (it neither permits nor bans). Please confirm that `false` means "not decided by this section".
- P03: "necessary in order to comply with federal immigration law" and "clear and convincing evidence" are court findings. I used the yes/no field `clearAndConvincingShown` as a stand-in for the whole showing, including necessity.
- P02: "available under state law" and "prohibited by federal law" are taken from the header fields as given. A court may decide which remedies are prohibited.
- P02/P03: I assumed the rules in P02 and P03 are independent and applied separately, as the header's two functions suggest.
-/

/-!
## Points a checker marked as unclear or missing

- When lawKind is 'other' or isEnforcementProceeding is false, inquiryPermitted returns false. P03 does not ban the inquiry there; it is silent. The section does not affirmatively permit the inquiry either, so 'permitted = true' cannot be derived from the words. The Bool cannot express 'not decided by this section', and the docstring says false here means 'P03 does not decide this'. Anyone using this function should not read false in those cases as 'prohibited by LAB 1171.5'.
- P03's rule that immigration status is irrelevant to liability is not modelled as a function. No liability question can be asked. Because immigration status is never an input to either function, no answer here can depend on it, so this gap does not change any answer the code gives.
- 'Necessary in order to comply with federal immigration law' and the clear-and-convincing standard are merged into one Bool (clearAndConvincingShown). A finding of necessity on a lower standard, or necessity for a non-federal-immigration reason, can only be encoded as false. That is correct, but only if the caller sets the field that way.
-/

namespace CaliforniaLaw.LAB.S1171_5

/-- The kind of state law being enforced (P03). -/
inductive LawKind where
  /-- State labor law (P03). -/
  | labor
  /-- State employment law (P03). -/
  | employment
  /-- State civil rights law (P03). -/
  | civilRights
  /-- State consumer protection law (P03). -/
  | consumerProtection
  /-- State housing law (P03). -/
  | housing
  /-- Any other state law, not listed in P03. -/
  | other
  deriving DecidableEq, Repr

/-- The kind of connection the person has to employment in California (P02). -/
inductive EmploymentLink where
  /-- Has applied for employment in this state (P02). -/
  | applicant
  /-- Is currently employed in this state (P02). -/
  | currentEmployee
  /-- Was employed in this state in the past (P02). -/
  | formerEmployee
  /-- None of the above (P02). -/
  | none
  deriving DecidableEq, Repr

/-- One situation, covering both questions below. -/
structure Case where
  /-- P02: the person's connection to employment in California. -/
  link : EmploymentLink := EmploymentLink.none
  /-- P02: true if the protection, right or remedy asked about is one available under state law. -/
  isStateLawRemedy : Bool := true
  /-- P02: true if the remedy asked about is reinstatement (getting the job back). -/
  remedyIsReinstatement : Bool := false
  /-- P02: true if federal law prohibits that reinstatement remedy for this person. Only matters when `remedyIsReinstatement` is true. -/
  reinstatementProhibitedByFederalLaw : Bool := false
  /-- P03: which kind of state law the proceeding or discovery is meant to enforce. -/
  lawKind : LawKind := LawKind.other
  /-- P03: true if the proceeding or discovery is undertaken to enforce that state law. -/
  isEnforcementProceeding : Bool := true
  /-- P03: true if someone seeks to inquire into a person's immigration status in the proceeding or discovery. -/
  inquirySought : Bool := false
  /-- P03: true if the person seeking the inquiry has shown, by clear and convincing evidence, that the inquiry is necessary to comply with federal immigration law. This is a yes/no stand-in for a court's finding. -/
  clearAndConvincingShown : Bool := false
  deriving DecidableEq, Repr

/-- Under P02, is the protection, right or remedy asked about available to the person, whatever their immigration status? `true` means available. It covers only the P02 rule: state-law protections, rights and remedies for applicants and current or former employees in California, except a reinstatement remedy that federal law prohibits. It does NOT cover whether the person wins, the amount of any remedy, or the P03 inquiry rule. If the person has no employment link or the item is not a state-law remedy, P02 does not make it available, so the answer is `false`. -/
-- P02: "All protections, rights, and remedies available under state law, except any
-- reinstatement remedy prohibited by federal law, are available to all individuals
-- regardless of immigration status who have applied for employment, or who are or who
-- have been employed, in this state."
-- The "except" attaches only to reinstatement remedies prohibited by federal law.
-- Immigration status is not an input: it makes no difference.
def remedyAvailable (c : Case) : Bool :=
  let hasLink :=
    match c.link with
    | EmploymentLink.none => false
    | _ => true
  let barred := c.remedyIsReinstatement && c.reinstatementProhibitedByFederalLaw
  hasLink && c.isStateLawRemedy && !barred

/-- Under P03, is the inquiry into the person's immigration status permitted in the proceeding or discovery? `true` means permitted. It applies only when the proceeding enforces state labor, employment, civil rights, consumer protection or housing law; if the law is `other` or it is not an enforcement proceeding, P03 does not decide this, so the answer is `false`. If no inquiry is sought, the answer is `false`. It does NOT cover whether immigration status affects liability, which P03 says is irrelevant. -/
-- P03: "in proceedings or discovery undertaken to enforce those state laws no inquiry
-- shall be permitted into a person's immigration status unless the person seeking to
-- make this inquiry has shown by clear and convincing evidence that the inquiry is
-- necessary in order to comply with federal immigration law."
-- The "unless" lifts the ban only when the showing has been made. The showing is the
-- yes/no field `clearAndConvincingShown`.
def inquiryPermitted (c : Case) : Bool :=
  let covered :=
    match c.lawKind with
    | LawKind.other => false
    | _ => true
  c.inquirySought && c.isEnforcementProceeding && covered && c.clearAndConvincingShown

-- Tests
-- P02
#guard remedyAvailable { link := EmploymentLink.applicant } == true
#guard remedyAvailable { link := EmploymentLink.currentEmployee } == true
#guard remedyAvailable { link := EmploymentLink.formerEmployee } == true
#guard remedyAvailable {} == false
#guard remedyAvailable { link := EmploymentLink.currentEmployee, isStateLawRemedy := false } == false
#guard remedyAvailable { link := EmploymentLink.currentEmployee, remedyIsReinstatement := true, reinstatementProhibitedByFederalLaw := true } == false
#guard remedyAvailable { link := EmploymentLink.currentEmployee, remedyIsReinstatement := true, reinstatementProhibitedByFederalLaw := false } == true
#guard remedyAvailable { link := EmploymentLink.formerEmployee, remedyIsReinstatement := false, reinstatementProhibitedByFederalLaw := true } == true
-- P03
#guard inquiryPermitted { lawKind := LawKind.labor, inquirySought := true, clearAndConvincingShown := true } == true
#guard inquiryPermitted { lawKind := LawKind.labor, inquirySought := true, clearAndConvincingShown := false } == false
#guard inquiryPermitted { lawKind := LawKind.housing, inquirySought := true, clearAndConvincingShown := true } == true
#guard inquiryPermitted { lawKind := LawKind.other, inquirySought := true, clearAndConvincingShown := true } == false
#guard inquiryPermitted { lawKind := LawKind.civilRights, inquirySought := false, clearAndConvincingShown := true } == false
#guard inquiryPermitted { lawKind := LawKind.consumerProtection, isEnforcementProceeding := false, inquirySought := true, clearAndConvincingShown := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- applicant, ordinary state remedy (P02): applied for employment in this state; state-law remedy available
#guard (remedyAvailable {link := EmploymentLink.applicant} == true)

-- current employee, ordinary state remedy (P02): is employed in this state
#guard (remedyAvailable {link := EmploymentLink.currentEmployee} == true)

-- former employee, ordinary state remedy (P02): has been employed in this state
#guard (remedyAvailable {link := EmploymentLink.formerEmployee} == true)

-- no employment link (P02): P02 covers only applicants and current or former employees
#guard (remedyAvailable {link := EmploymentLink.none} == false)

-- not a state-law remedy (P02): P02 covers only protections available under state law
#guard (remedyAvailable {link := EmploymentLink.currentEmployee, isStateLawRemedy := false} == false)

-- reinstatement not prohibited by federal law (P02): exception covers only reinstatement prohibited by federal law
#guard (remedyAvailable {link := EmploymentLink.formerEmployee, remedyIsReinstatement := true, reinstatementProhibitedByFederalLaw := false} == true)

-- reinstatement prohibited by federal law (P02): excepted: reinstatement remedy prohibited by federal law
#guard (remedyAvailable {link := EmploymentLink.formerEmployee, remedyIsReinstatement := true, reinstatementProhibitedByFederalLaw := true} == false)

-- prohibited reinstatement, current employee (P02): exception applies whatever the link
#guard (remedyAvailable {link := EmploymentLink.currentEmployee, remedyIsReinstatement := true, reinstatementProhibitedByFederalLaw := true} == false)

-- prohibition flag set but remedy is not reinstatement (P02): exception applies only to reinstatement remedies
#guard (remedyAvailable {link := EmploymentLink.applicant, remedyIsReinstatement := false, reinstatementProhibitedByFederalLaw := true} == true)

-- no link and prohibited reinstatement (P02): neither condition met
#guard (remedyAvailable {link := EmploymentLink.none, remedyIsReinstatement := true, reinstatementProhibitedByFederalLaw := true} == false)

-- labor law inquiry, no showing (P03): no inquiry permitted unless clear and convincing showing
#guard (inquiryPermitted {lawKind := LawKind.labor, inquirySought := true, clearAndConvincingShown := false} == false)

-- labor law inquiry, showing made (P03): showing by clear and convincing evidence that inquiry is necessary for federal immigration law
#guard (inquiryPermitted {lawKind := LawKind.labor, inquirySought := true, clearAndConvincingShown := true} == true)

-- employment law inquiry, no showing (P03): employment law is covered; no showing
#guard (inquiryPermitted {lawKind := LawKind.employment, inquirySought := true} == false)

-- civil rights inquiry, showing made (P03): civil rights law covered; showing made
#guard (inquiryPermitted {lawKind := LawKind.civilRights, inquirySought := true, clearAndConvincingShown := true} == true)

-- consumer protection inquiry, no showing (P03): consumer protection law covered; no showing
#guard (inquiryPermitted {lawKind := LawKind.consumerProtection, inquirySought := true} == false)

-- housing inquiry, showing made (P03): housing law covered; showing made
#guard (inquiryPermitted {lawKind := LawKind.housing, inquirySought := true, clearAndConvincingShown := true} == true)

-- housing inquiry, no showing (P03): housing law covered; no showing
#guard (inquiryPermitted {lawKind := LawKind.housing, inquirySought := true, clearAndConvincingShown := false} == false)

-- other law, showing made (P03): P03 does not decide other laws; header says false
#guard (inquiryPermitted {lawKind := LawKind.other, inquirySought := true, clearAndConvincingShown := true} == false)

-- labor law but not an enforcement proceeding (P03): only proceedings or discovery undertaken to enforce those laws; header says false
#guard (inquiryPermitted {lawKind := LawKind.labor, isEnforcementProceeding := false, inquirySought := true, clearAndConvincingShown := true} == false)

-- no inquiry sought (P03): header: no inquiry sought means false
#guard (inquiryPermitted {lawKind := LawKind.labor, inquirySought := false, clearAndConvincingShown := true} == false)

-- P02 answer unaffected by P03 fields (P02 P03): remedyAvailable covers only the P02 rule
#guard (remedyAvailable {link := EmploymentLink.currentEmployee, lawKind := LawKind.labor, inquirySought := true, clearAndConvincingShown := false} == true)

-- P03 answer unaffected by P02 fields (P02 P03): P03 applies to a person's status in enforcement proceedings regardless of P02 fields
#guard (inquiryPermitted {link := EmploymentLink.none, isStateLawRemedy := false, lawKind := LawKind.employment, inquirySought := true, clearAndConvincingShown := true} == true)

end CaliforniaLaw.LAB.S1171_5
