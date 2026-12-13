/-!
# Civil Code § 1714.26

Status: **passed**

## The law

Stats. 2013, Ch. 68, Sec. 1 (SB 724, 2013-14 session). In force from 2014-01-01.

**P01** (a) Except for damage or injury resulting from gross negligence or a willful act, there is no liability for any damage or injury on the part of a nonprofit charitable organization that provides vision screenings and, if applicable, provides donated or recycled eyeglasses, or a participating licensed optometrist, ophthalmologist, or trained volunteer who works with such a nonprofit charitable organization in the performance of vision screenings, if all of the
following conditions are met:

**P02** (1) The vision screening is provided to address ocular health concerns and, if applicable, to provide a temporary solution in the form of donated or recycled eyeglasses until the patient can get a full examination and eyeglasses.

**P03** (2) The vision screening is not intended to replace a full ocular health examination provided by a licensed optometrist or ophthalmologist.

**P04** (3) The patient signs a waiver acknowledging that the services provided are a temporary solution until the patient can get a full examination by a licensed optometrist or ophthalmologist.

**P05** (4) Each vision screening is supervised by an attending licensed optometrist or ophthalmologist.

**P06** (5) The
eyeglass prescription determinations and ocular health recommendations are provided by an attending licensed optometrist or ophthalmologist.

**P07** (6) A written prescription is not provided to the patient.

**P08** (7) The eyeglasses provided to the patients are a close or approximate match, within tolerances allowed by the attending licensed optometrist or ophthalmologist, to the prescription determined during the vision screening.

**P09** (8) The vision screening and eyeglasses are provided without a charge.

**P10** (9) The optometrist, ophthalmologist, or volunteer is authorized by the nonprofit organization to provide the vision screening and eyeglasses on behalf of the nonprofit organization and is acting within the scope of his or her authorized responsibilities and the
guidelines of the nonprofit charitable organization when providing the vision screening or eyeglasses.

**P11** (10) The nonprofit charitable organization provides procedural, risk management, and quality control training, as applicable, to the participating optometrist, ophthalmologist, or volunteer who provides the vision screening or eyeglasses.

**P12** (b) The limitation of liability provided in subdivision (a) is not applicable if an action is brought by an officer of a state or local government pursuant to state or local law.

**P13** (c) The limitation of liability provided in subdivision (a) is not applicable if the conduct of the nonprofit charitable organization, optometrist, ophthalmologist, or volunteer includes any of the following types of misconduct:

**P14** (1) A crime
of violence.
(2) A hate crime.

**P15** (3) An act involving a sexual offense.

**P16** (4) An act involving misconduct in violation of federal or state civil rights laws.

**P17** (5) An act performed while the defendant was under the influence of drugs or alcohol.

**P18** (d) For the purposes of this section:

**P19** (1) “Nonprofit charitable organization” means an organization exempt from federal income tax as an organization described in Section 501(c)(3) of the Internal Revenue Code.

**P20** (2) “Vision screening” means a test or examination of an individual using a portion of the usual examination
procedures in a comprehensive eye examination and refraction, that are selected or directed by an attending licensed optometrist or ophthalmologist, and are within the guidelines of the nonprofit charitable organization.
-/

/-!
## Choices made where the text is open

- Conditions that say "if applicable" or "as applicable" (temporary eyeglass solution, training, eyeglass match) have one header fact each; I treat a true fact as met and do not model when they are not applicable.
- Condition (7) (eyeglass match) is required even if no eyeglasses were given; the header has a single fact, so it should be set true in that case.
- The misconduct list in (c) is read as applying on the facts alone, with no conviction or finding needed.
- "Gross negligence or a willful act" in (a) is a single header fact; whether "willful act" differs from the misconduct in (c) is left to the court.
- Whether the defendant meets the definitions in (d) (501(c)(3) status, "vision screening" as a partial exam directed by an attending and within guidelines) is taken from defendantIsCoveredPerson; there is no separate fact for the "vision screening" definition. Possible missing fact.
- A volunteer must be "trained" to be covered; this is folded into defendantIsCoveredPerson.
- `trainingProvided := false`: P11 requires training only "as applicable", so a lack of training may or may not defeat the limitation depending on whether training was applicable.
-/

/-!
## Points a checker marked as unclear or missing

- P20's definition of vision screening (a partial set of exam procedures, directed by the attending doctor, within guidelines) is not separately modeled. It is folded into defendantIsCoveredPerson and the condition flags.
-/

namespace CaliforniaLaw.CIV.S1714_26

/-- Facts about a claim against a vision-screening nonprofit or its optometrist, ophthalmologist, or volunteer (P01-P20). -/
structure Case where
  /-- Defendant is a nonprofit charitable organization (501(c)(3)) providing vision screenings, or a participating licensed optometrist, ophthalmologist or trained volunteer working with one (P01, P19). -/
  defendantIsCoveredPerson : Bool := true
  /-- Screening is to address ocular health concerns and, if applicable, give a temporary eyeglass solution until a full exam (P02). -/
  screeningForOcularConcernsAndTemporary : Bool := true
  /-- Screening is not intended to replace a full ocular health examination by a licensed optometrist or ophthalmologist (P03). -/
  notReplacementForFullExam : Bool := true
  /-- The patient signed a waiver acknowledging the services are a temporary solution (P04). -/
  patientSignedWaiver : Bool := true
  /-- Each screening is supervised by an attending licensed optometrist or ophthalmologist (P05). -/
  supervisedByAttending : Bool := true
  /-- Prescription determinations and ocular health recommendations are given by an attending licensed optometrist or ophthalmologist (P06). -/
  determinationsByAttending : Bool := true
  /-- A written prescription was provided to the patient (P07). -/
  writtenPrescriptionProvided : Bool := false
  /-- Eyeglasses provided are a close or approximate match within tolerances allowed by the attending (P08). -/
  eyeglassesCloseMatch : Bool := true
  /-- Screening and eyeglasses were provided without charge (P09). -/
  providedWithoutCharge : Bool := true
  /-- The defendant was authorized by the nonprofit and acting within scope and guidelines (P10). -/
  authorizedAndWithinScope : Bool := true
  /-- The nonprofit provided procedural, risk management and quality control training, as applicable (P11). -/
  trainingProvided : Bool := true
  /-- The damage or injury resulted from gross negligence or a willful act (P01). -/
  grossNegligenceOrWillful : Bool := false
  /-- The action is brought by an officer of a state or local government under state or local law (P12). -/
  actionByGovernmentOfficer : Bool := false
  /-- Conduct includes a crime of violence (P14). -/
  crimeOfViolence : Bool := false
  /-- Conduct includes a hate crime (P14). -/
  hateCrime : Bool := false
  /-- Conduct includes an act involving a sexual offense (P15). -/
  sexualOffense : Bool := false
  /-- Conduct includes misconduct violating federal or state civil rights laws (P16). -/
  civilRightsViolation : Bool := false
  /-- Act performed while the defendant was under the influence of drugs or alcohol (P17). -/
  underInfluence : Bool := false
  deriving DecidableEq, Repr

/-- Whether the limitation of liability applies, so there is no liability for the damage or injury:
1 if it applies, 0 if not (P01-P17). Does not cover liability under other laws. -/
/- P01: "Except for damage or injury resulting from gross negligence or a willful act, there is no liability
... if all of the following conditions are met:" (1)-(10) = P02-P11 (all must hold; (6) requires that a
written prescription is NOT provided).
P12: "not applicable if an action is brought by an officer of a state or local government"
P13-P17: "not applicable if the conduct ... includes any of the following types of misconduct": crime of
violence, hate crime, sexual offense, civil rights violation, acting under the influence (any one suffices). -/
def liabilityLimited (c : Case) : Nat :=
  let conditionsMet : Bool :=
    c.screeningForOcularConcernsAndTemporary && c.notReplacementForFullExam && c.patientSignedWaiver
      && c.supervisedByAttending && c.determinationsByAttending && !c.writtenPrescriptionProvided
      && c.eyeglassesCloseMatch && c.providedWithoutCharge && c.authorizedAndWithinScope
      && c.trainingProvided
  let misconduct : Bool :=
    c.crimeOfViolence || c.hateCrime || c.sexualOffense || c.civilRightsViolation || c.underInfluence
  if c.defendantIsCoveredPerson && conditionsMet && !c.grossNegligenceOrWillful
      && !c.actionByGovernmentOfficer && !misconduct then 1 else 0

#guard liabilityLimited {} == 1
#guard liabilityLimited { defendantIsCoveredPerson := false } == 0
#guard liabilityLimited { grossNegligenceOrWillful := true } == 0
#guard liabilityLimited { writtenPrescriptionProvided := true } == 0
#guard liabilityLimited { patientSignedWaiver := false } == 0
#guard liabilityLimited { supervisedByAttending := false } == 0
#guard liabilityLimited { providedWithoutCharge := false } == 0
#guard liabilityLimited { trainingProvided := false } == 0
#guard liabilityLimited { actionByGovernmentOfficer := true } == 0
#guard liabilityLimited { crimeOfViolence := true } == 0
#guard liabilityLimited { hateCrime := true } == 0
#guard liabilityLimited { sexualOffense := true } == 0
#guard liabilityLimited { civilRightsViolation := true } == 0
#guard liabilityLimited { underInfluence := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01-P11): every condition met, no exception
#guard (liabilityLimited {} == 1)

-- gross negligence or willful (P01): excepted
#guard (liabilityLimited {grossNegligenceOrWillful := true} == 0)

-- defendant not covered (P01 P19): only covered nonprofits and participants
#guard (liabilityLimited {defendantIsCoveredPerson := false} == 0)

-- not for ocular concerns/temporary (P02): condition 1
#guard (liabilityLimited {screeningForOcularConcernsAndTemporary := false} == 0)

-- intended to replace full exam (P03): condition 2
#guard (liabilityLimited {notReplacementForFullExam := false} == 0)

-- no waiver (P04): condition 3
#guard (liabilityLimited {patientSignedWaiver := false} == 0)

-- not supervised (P05): condition 4
#guard (liabilityLimited {supervisedByAttending := false} == 0)

-- determinations not by attending (P06): condition 5
#guard (liabilityLimited {determinationsByAttending := false} == 0)

-- written prescription given (P07): condition 6
#guard (liabilityLimited {writtenPrescriptionProvided := true} == 0)

-- glasses not close match (P08): condition 7
#guard (liabilityLimited {eyeglassesCloseMatch := false} == 0)

-- charge made (P09): condition 8
#guard (liabilityLimited {providedWithoutCharge := false} == 0)

-- not authorized or outside scope (P10): condition 9
#guard (liabilityLimited {authorizedAndWithinScope := false} == 0)

-- government officer action (P12): subdivision (b)
#guard (liabilityLimited {actionByGovernmentOfficer := true} == 0)

-- crime of violence (P13 P14): subdivision (c)(1)
#guard (liabilityLimited {crimeOfViolence := true} == 0)

-- hate crime (P13 P14): subdivision (c)(2)
#guard (liabilityLimited {hateCrime := true} == 0)

-- sexual offense (P13 P15): subdivision (c)(3)
#guard (liabilityLimited {sexualOffense := true} == 0)

-- civil rights violation (P13 P16): subdivision (c)(4)
#guard (liabilityLimited {civilRightsViolation := true} == 0)

-- under influence (P13 P17): subdivision (c)(5)
#guard (liabilityLimited {underInfluence := true} == 0)

-- waiver missing and government action (P04 P12): both defeat limitation
#guard (liabilityLimited {patientSignedWaiver := false, actionByGovernmentOfficer := true} == 0)

-- written prescription and charge (P07 P09): two conditions fail
#guard (liabilityLimited {writtenPrescriptionProvided := true, providedWithoutCharge := false} == 0)

end CaliforniaLaw.CIV.S1714_26
