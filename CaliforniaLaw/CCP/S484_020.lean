/-!
# Code of Civil Procedure § 484.020

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 30. In force from 1983-07-01.

**P01** The application shall be executed under oath and shall include all of the following:

**P02** (a) A statement showing that the attachment is sought to secure the recovery on a claim upon which an attachment may be issued.

**P03** (b) A statement of the amount to be secured by the attachment.

**P04** (c) A statement that the attachment is not sought for a purpose other than the recovery on the claim upon which the attachment is based.

**P05** (d) A statement that the applicant has no information or belief that the claim is discharged in a proceeding under Title 11 of the United States Code (Bankruptcy) or that the prosecution of the action is stayed in a proceeding under Title 11 of the United States Code (Bankruptcy).

**P06** (e) A description of the property to be attached under the writ of attachment and a statement that the plaintiff is informed and believes that such property is subject to attachment.

**P07** Where the defendant is a corporation, a reference to “all corporate property which is subject to attachment pursuant to subdivision (a) of Code of Civil Procedure Section 487.010” satisfies the requirements of this subdivision.

**P08** Where the defendant is a partnership or other unincorporated association, a reference to “all property of the partnership or other unincorporated association which is subject to attachment pursuant to
subdivision (b) of Code of Civil Procedure Section 487.010” satisfies the requirements of this subdivision.

**P09** Where the defendant is a natural person, the description of the property shall be reasonably adequate to permit the defendant to identify the specific property sought to be attached.
-/

/-!
## Choices made where the text is open

- P07/P08: the special reference "satisfies the requirements of this subdivision". I read this as replacing both the description and the "informed and believes" statement. Confirm.
- P07/P08: the reference only counts for the matching defendant kind (corporate wording for a corporation, partnership wording for a partnership).
- For a corporation or partnership that does not use the reference, I require the ordinary description plus statement; the "reasonably adequate" test of P09 is applied only to natural persons.
- P01 "executed under oath": I take it as the single flag underOath covering the whole application.
- Dates: I return false for any date before 1983-07-01, including the default empty Date (year 0). Is that wanted?
- P05 statement: "no information or belief" about discharge or stay is read as one combined statement covering both.
- Applications dated before 1983-07-01: the section does not say what result applies then.
- A corporation or partnership that gives a description of property without the "informed and believes" statement, or with the statement but no description: since the special reference is optional, whether a partial (e) still fails is settled only by the general (e) rule; left out to avoid mixing in the special-reference rule.
-/

/-!
## Points a checker marked as unclear or missing

- P07/P08 say the reference 'satisfies the requirements of this subdivision'. The code treats it as also satisfying the 'informed and believes' statement in (e). That is a fair reading of 'requirements of this subdivision'.
- for an entity defendant giving a specific description instead of the reference, the code does not require the P09 adequacy standard, since P09 applies only to natural persons. That is consistent with the text.
-/

namespace CaliforniaLaw.CCP.S484_020

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of defendant (P07-P09). -/
inductive DefendantKind where
  /-- A corporation. -/
  | corporation
  /-- A partnership or other unincorporated association. -/
  | partnershipOrAssociation
  /-- A natural person. -/
  | naturalPerson
  deriving DecidableEq, Repr

/-- One application for a writ of attachment. -/
structure Case where
  /-- Date of the application. In force from 1983-07-01. -/
  date : Date := {}
  /-- P01: the application is executed under oath. -/
  underOath : Bool := false
  /-- P02: includes a statement that the attachment secures recovery on a claim on which attachment may be issued. -/
  statesClaimIsAttachable : Bool := false
  /-- P03: includes a statement of the amount to be secured. -/
  statesAmountToSecure : Bool := false
  /-- P04: includes a statement that attachment is not sought for any purpose other than recovery on the claim. -/
  statesNoOtherPurpose : Bool := false
  /-- P05: includes the statement that applicant has no information or belief that the claim is discharged in bankruptcy or the action is stayed in bankruptcy. -/
  statesNoBankruptcyDischargeOrStay : Bool := false
  /-- P06: includes a description of the property to be attached. -/
  describesProperty : Bool := false
  /-- P06: includes a statement that plaintiff is informed and believes the property is subject to attachment. -/
  statesInformedAndBelievesAttachable : Bool := false
  /-- Kind of defendant. -/
  defendantKind : DefendantKind := DefendantKind.naturalPerson
  /-- P07: (corporation) uses the reference "all corporate property which is subject to attachment pursuant to subdivision (a) of Code of Civil Procedure Section 487.010". -/
  usesCorporateReference : Bool := false
  /-- P08: (partnership/association) uses the reference "all property of the partnership or other unincorporated association which is subject to attachment pursuant to subdivision (b) of Code of Civil Procedure Section 487.010". -/
  usesPartnershipReference : Bool := false
  /-- P09: (natural person) the description is reasonably adequate to let the defendant identify the specific property. -/
  descriptionReasonablyAdequate : Bool := false
  deriving DecidableEq, Repr

-- In force from 1983-07-01.
def inForce (c : Case) : Bool :=
  decide (c.date.year > 1983) || (c.date.year == 1983 && decide (c.date.month ≥ 7))

-- P06 (e): "A description of the property to be attached under the writ of attachment and a
-- statement that the plaintiff is informed and believes that such property is subject to
-- attachment."
-- P07: for a corporation, the quoted reference "satisfies the requirements of this subdivision."
-- P08: same for a partnership or other unincorporated association.
-- P09: "Where the defendant is a natural person, the description of the property shall be
-- reasonably adequate to permit the defendant to identify the specific property sought to be
-- attached."
def propertyRequirementMet (c : Case) : Bool :=
  let described := c.describesProperty && c.statesInformedAndBelievesAttachable
  match c.defendantKind with
  | DefendantKind.corporation => c.usesCorporateReference || described
  | DefendantKind.partnershipOrAssociation => c.usesPartnershipReference || described
  | DefendantKind.naturalPerson => described && c.descriptionReasonablyAdequate

-- P01: "The application shall be executed under oath and shall include all of the following:"
-- (a) claim statement, (b) amount, (c) no other purpose, (d) no bankruptcy discharge or stay
-- information or belief, (e) property description and statement.
/-- True if the application contains everything this section requires (the property-description requirement of (e) is met by the required statement and description, or by the special reference for corporations/partnerships). Does NOT cover whether attachment should issue. -/
def applicationComplies (c : Case) : Bool :=
  inForce c && c.underOath && c.statesClaimIsAttachable && c.statesAmountToSecure
    && c.statesNoOtherPurpose && c.statesNoBankruptcyDischargeOrStay && propertyRequirementMet c

def fullPerson : Case :=
  { date := { year := 1983, month := 7, day := 1 }, underOath := true, statesClaimIsAttachable := true,
    statesAmountToSecure := true, statesNoOtherPurpose := true, statesNoBankruptcyDischargeOrStay := true,
    describesProperty := true, statesInformedAndBelievesAttachable := true,
    descriptionReasonablyAdequate := true }

#guard applicationComplies fullPerson = true
#guard applicationComplies { fullPerson with date := { year := 1983, month := 6, day := 30 } } = false
#guard applicationComplies { fullPerson with underOath := false } = false
#guard applicationComplies { fullPerson with statesClaimIsAttachable := false } = false
#guard applicationComplies { fullPerson with statesAmountToSecure := false } = false
#guard applicationComplies { fullPerson with statesNoOtherPurpose := false } = false
#guard applicationComplies { fullPerson with statesNoBankruptcyDischargeOrStay := false } = false
#guard applicationComplies { fullPerson with descriptionReasonablyAdequate := false } = false
#guard applicationComplies { fullPerson with describesProperty := false } = false
#guard applicationComplies { fullPerson with statesInformedAndBelievesAttachable := false } = false
#guard applicationComplies { fullPerson with defendantKind := DefendantKind.corporation, describesProperty := false, statesInformedAndBelievesAttachable := false, descriptionReasonablyAdequate := false, usesCorporateReference := true } = true
#guard applicationComplies { fullPerson with defendantKind := DefendantKind.corporation, describesProperty := false, usesCorporateReference := false } = false
#guard applicationComplies { fullPerson with defendantKind := DefendantKind.corporation, describesProperty := false, usesPartnershipReference := true } = false
#guard applicationComplies { fullPerson with defendantKind := DefendantKind.partnershipOrAssociation, describesProperty := false, usesPartnershipReference := true } = true
#guard applicationComplies { fullPerson with defendantKind := DefendantKind.naturalPerson, describesProperty := false, usesCorporateReference := true } = false
#guard applicationComplies { fullPerson with date := { year := 1984 } } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- natural person, all (P01 P02 P03 P04 P05 P06 P09): everything present
#guard (applicationComplies {date := {year := 2024, month := 1, day := 1}, underOath := true, statesClaimIsAttachable := true, statesAmountToSecure := true, statesNoOtherPurpose := true, statesNoBankruptcyDischargeOrStay := true, describesProperty := true, statesInformedAndBelievesAttachable := true, defendantKind := DefendantKind.naturalPerson, descriptionReasonablyAdequate := true} == true)

-- not under oath (P01): must be under oath
#guard (applicationComplies {date := {year := 2024, month := 1, day := 1}, underOath := false, statesClaimIsAttachable := true, statesAmountToSecure := true, statesNoOtherPurpose := true, statesNoBankruptcyDischargeOrStay := true, describesProperty := true, statesInformedAndBelievesAttachable := true, defendantKind := DefendantKind.naturalPerson, descriptionReasonablyAdequate := true} == false)

-- missing attachable claim statement (P02): (a) required
#guard (applicationComplies {date := {year := 2024, month := 1, day := 1}, underOath := true, statesClaimIsAttachable := false, statesAmountToSecure := true, statesNoOtherPurpose := true, statesNoBankruptcyDischargeOrStay := true, describesProperty := true, statesInformedAndBelievesAttachable := true, defendantKind := DefendantKind.naturalPerson, descriptionReasonablyAdequate := true} == false)

-- missing amount (P03): (b) required
#guard (applicationComplies {date := {year := 2024, month := 1, day := 1}, underOath := true, statesClaimIsAttachable := true, statesAmountToSecure := false, statesNoOtherPurpose := true, statesNoBankruptcyDischargeOrStay := true, describesProperty := true, statesInformedAndBelievesAttachable := true, defendantKind := DefendantKind.naturalPerson, descriptionReasonablyAdequate := true} == false)

-- missing no-other-purpose (P04): (c) required
#guard (applicationComplies {date := {year := 2024, month := 1, day := 1}, underOath := true, statesClaimIsAttachable := true, statesAmountToSecure := true, statesNoOtherPurpose := false, statesNoBankruptcyDischargeOrStay := true, describesProperty := true, statesInformedAndBelievesAttachable := true, defendantKind := DefendantKind.naturalPerson, descriptionReasonablyAdequate := true} == false)

-- missing bankruptcy statement (P05): (d) required
#guard (applicationComplies {date := {year := 2024, month := 1, day := 1}, underOath := true, statesClaimIsAttachable := true, statesAmountToSecure := true, statesNoOtherPurpose := true, statesNoBankruptcyDischargeOrStay := false, describesProperty := true, statesInformedAndBelievesAttachable := true, defendantKind := DefendantKind.naturalPerson, descriptionReasonablyAdequate := true} == false)

-- natural person, description not adequate (P09): natural person needs reasonably adequate description
#guard (applicationComplies {date := {year := 2024, month := 1, day := 1}, underOath := true, statesClaimIsAttachable := true, statesAmountToSecure := true, statesNoOtherPurpose := true, statesNoBankruptcyDischargeOrStay := true, describesProperty := true, statesInformedAndBelievesAttachable := true, defendantKind := DefendantKind.naturalPerson, descriptionReasonablyAdequate := false} == false)

-- natural person, missing informed-and-believes (P06): (e) statement required
#guard (applicationComplies {date := {year := 2024, month := 1, day := 1}, underOath := true, statesClaimIsAttachable := true, statesAmountToSecure := true, statesNoOtherPurpose := true, statesNoBankruptcyDischargeOrStay := true, describesProperty := true, statesInformedAndBelievesAttachable := false, defendantKind := DefendantKind.naturalPerson, descriptionReasonablyAdequate := true} == false)

-- natural person, no description (P06): (e) description required
#guard (applicationComplies {date := {year := 2024, month := 1, day := 1}, underOath := true, statesClaimIsAttachable := true, statesAmountToSecure := true, statesNoOtherPurpose := true, statesNoBankruptcyDischargeOrStay := true, describesProperty := false, statesInformedAndBelievesAttachable := true, defendantKind := DefendantKind.naturalPerson, descriptionReasonablyAdequate := false} == false)

-- corporation, reference only (P07): reference satisfies (e)
#guard (applicationComplies {date := {year := 2024, month := 1, day := 1}, underOath := true, statesClaimIsAttachable := true, statesAmountToSecure := true, statesNoOtherPurpose := true, statesNoBankruptcyDischargeOrStay := true, defendantKind := DefendantKind.corporation, usesCorporateReference := true} == true)

-- corporation, description and statement (P06): (e) met directly; adequacy rule is for natural persons
#guard (applicationComplies {date := {year := 2024, month := 1, day := 1}, underOath := true, statesClaimIsAttachable := true, statesAmountToSecure := true, statesNoOtherPurpose := true, statesNoBankruptcyDischargeOrStay := true, describesProperty := true, statesInformedAndBelievesAttachable := true, defendantKind := DefendantKind.corporation} == true)

-- corporation, nothing for (e) (P06 P07): (e) not met
#guard (applicationComplies {date := {year := 2024, month := 1, day := 1}, underOath := true, statesClaimIsAttachable := true, statesAmountToSecure := true, statesNoOtherPurpose := true, statesNoBankruptcyDischargeOrStay := true, defendantKind := DefendantKind.corporation} == false)

-- partnership, reference only (P08): reference satisfies (e)
#guard (applicationComplies {date := {year := 2024, month := 1, day := 1}, underOath := true, statesClaimIsAttachable := true, statesAmountToSecure := true, statesNoOtherPurpose := true, statesNoBankruptcyDischargeOrStay := true, defendantKind := DefendantKind.partnershipOrAssociation, usesPartnershipReference := true} == true)

-- partnership with corporate reference (P07 P08): corporate reference is only for corporations
#guard (applicationComplies {date := {year := 2024, month := 1, day := 1}, underOath := true, statesClaimIsAttachable := true, statesAmountToSecure := true, statesNoOtherPurpose := true, statesNoBankruptcyDischargeOrStay := true, defendantKind := DefendantKind.partnershipOrAssociation, usesCorporateReference := true} == false)

-- natural person with corporate reference (P07 P09): natural person needs description
#guard (applicationComplies {date := {year := 2024, month := 1, day := 1}, underOath := true, statesClaimIsAttachable := true, statesAmountToSecure := true, statesNoOtherPurpose := true, statesNoBankruptcyDischargeOrStay := true, defendantKind := DefendantKind.naturalPerson, usesCorporateReference := true} == false)

-- corporation reference but not under oath (P01 P07): oath required
#guard (applicationComplies {date := {year := 2024, month := 1, day := 1}, underOath := false, statesClaimIsAttachable := true, statesAmountToSecure := true, statesNoOtherPurpose := true, statesNoBankruptcyDischargeOrStay := true, defendantKind := DefendantKind.corporation, usesCorporateReference := true} == false)

-- corporation reference but missing amount (P03 P07): reference only satisfies (e)
#guard (applicationComplies {date := {year := 2024, month := 1, day := 1}, underOath := true, statesClaimIsAttachable := true, statesAmountToSecure := false, statesNoOtherPurpose := true, statesNoBankruptcyDischargeOrStay := true, defendantKind := DefendantKind.corporation, usesCorporateReference := true} == false)

-- corporation with partnership reference (P07 P08): partnership reference only for partnerships
#guard (applicationComplies {date := {year := 2024, month := 1, day := 1}, underOath := true, statesClaimIsAttachable := true, statesAmountToSecure := true, statesNoOtherPurpose := true, statesNoBankruptcyDischargeOrStay := true, defendantKind := DefendantKind.corporation, usesPartnershipReference := true} == false)

end CaliforniaLaw.CCP.S484_020
