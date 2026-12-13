/-!
# Vehicle Code § 23598

Status: **passed**

## The law

Stats. 1998, Ch. 118, Sec. 84 (SB 1186, 1997-98 session). In force from 1999-07-01.

**P01** In lieu of the alcohol or drug education program prescribed by Section 23538, 23542, 23548, 23552, 23556, 23562, or 23568, a court may impose, as a condition of probation, that the person complete, subsequent to the underlying conviction, a program specified in Section 8001 of the Penal Code, if the person consents and has been accepted into that program.

**P02** Acceptance into that program shall be verified by a certification, under penalty of perjury, by the director of the program.
-/

/-!
## Choices made where the text is open

- Must the director's certification (P02) exist before the court may order the substitution, or may it follow later as verification? I treated it as a precondition.
- Does "has been accepted" mean accepted before the order is made? I assumed yes.
- All P01 conditions met but the director has not certified acceptance under penalty of perjury (P02): P02 says how acceptance "shall be verified", but does not say outright that the court lacks power to order the substitute without that certification.
-/

/-!
## Points a checker marked as unclear or missing

- P02 — the code treats the director's certification under penalty of perjury as a precondition to the court's power. The text says acceptance 'shall be verified' by that certification, so treating unverified acceptance as not established is a fair reading.
- the requirement that the person complete the program after the underlying conviction, and that it be a probation condition, describe the order itself and are not facts. The code says so.
-/

namespace CaliforniaLaw.VEH.S23598

/-- Which Vehicle Code section prescribes the alcohol or drug education program (P01). -/
inductive PrescribingSection where
  /-- Section 23538, 23542, 23548, 23552, 23556, 23562, or 23568. -/
  | listed
  /-- Any other section. -/
  | other
  deriving DecidableEq, Repr

/-- Facts for VEH 23598, at the time the court decides what to order at sentencing. -/
structure Case where
  /-- P01: the section that prescribes the education program the court would otherwise require. -/
  prescribingSection : PrescribingSection := PrescribingSection.other
  /-- P01: the substitute program is one specified in Section 8001 of the Penal Code. -/
  programIsPenalCode8001 : Bool := false
  /-- P01: the person consents to the substitute program. -/
  personConsents : Bool := false
  /-- P01: the person has been accepted into the program. -/
  acceptedIntoProgram : Bool := false
  /-- P02: the program director certified that acceptance under penalty of perjury. -/
  directorCertifiedUnderPerjury : Bool := false
  deriving DecidableEq, Repr

/-- P01/P02: 1 if the court is permitted to order, as a probation condition, completion (after the underlying conviction) of the Penal Code 8001 program in lieu of the education program; 0 otherwise. The probation-condition and after-conviction terms describe the order the court may make and are not facts to fill in. Permission only (the court has discretion); does NOT say the court will do so. -/
-- P01: "In lieu of the alcohol or drug education program prescribed by Section 23538, 23542, ...
--   a court may impose, as a condition of probation, that the person complete, subsequent to the
--   underlying conviction, a program specified in Section 8001 of the Penal Code, if the person
--   consents and has been accepted into that program."
-- P02: "Acceptance into that program shall be verified by a certification, under penalty of
--   perjury, by the director of the program."
-- Reading chosen: the director's certification is a precondition to the court's permission.
def courtMaySubstitute (c : Case) : Nat :=
  if decide (c.prescribingSection = PrescribingSection.listed)
      && c.programIsPenalCode8001 && c.personConsents
      && c.acceptedIntoProgram && c.directorCertifiedUnderPerjury then 1 else 0

#guard courtMaySubstitute { prescribingSection := PrescribingSection.listed, programIsPenalCode8001 := true, personConsents := true, acceptedIntoProgram := true, directorCertifiedUnderPerjury := true } == 1
#guard courtMaySubstitute { prescribingSection := PrescribingSection.other, programIsPenalCode8001 := true, personConsents := true, acceptedIntoProgram := true, directorCertifiedUnderPerjury := true } == 0
#guard courtMaySubstitute { prescribingSection := PrescribingSection.listed, programIsPenalCode8001 := false, personConsents := true, acceptedIntoProgram := true, directorCertifiedUnderPerjury := true } == 0
#guard courtMaySubstitute { prescribingSection := PrescribingSection.listed, programIsPenalCode8001 := true, personConsents := false, acceptedIntoProgram := true, directorCertifiedUnderPerjury := true } == 0
#guard courtMaySubstitute { prescribingSection := PrescribingSection.listed, programIsPenalCode8001 := true, personConsents := true, acceptedIntoProgram := false, directorCertifiedUnderPerjury := true } == 0
#guard courtMaySubstitute { prescribingSection := PrescribingSection.listed, programIsPenalCode8001 := true, personConsents := true, acceptedIntoProgram := true, directorCertifiedUnderPerjury := false } == 0
#guard courtMaySubstitute {} == 0
#guard courtMaySubstitute { prescribingSection := PrescribingSection.listed } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01 P02): listed program, 8001 program, consent, accepted and certified
#guard (courtMaySubstitute {prescribingSection := PrescribingSection.listed, programIsPenalCode8001 := true, personConsents := true, acceptedIntoProgram := true, directorCertifiedUnderPerjury := true} == 1)

-- unlisted prescribing section (P01): only in lieu of programs under listed sections
#guard (courtMaySubstitute {prescribingSection := PrescribingSection.other, programIsPenalCode8001 := true, personConsents := true, acceptedIntoProgram := true, directorCertifiedUnderPerjury := true} == 0)

-- not a Penal Code 8001 program (P01): substitute must be an 8001 program
#guard (courtMaySubstitute {prescribingSection := PrescribingSection.listed, programIsPenalCode8001 := false, personConsents := true, acceptedIntoProgram := true, directorCertifiedUnderPerjury := true} == 0)

-- no consent (P01): person must consent
#guard (courtMaySubstitute {prescribingSection := PrescribingSection.listed, programIsPenalCode8001 := true, personConsents := false, acceptedIntoProgram := true, directorCertifiedUnderPerjury := true} == 0)

-- not accepted (P01): person must have been accepted
#guard (courtMaySubstitute {prescribingSection := PrescribingSection.listed, programIsPenalCode8001 := true, personConsents := true, acceptedIntoProgram := false, directorCertifiedUnderPerjury := true} == 0)

-- all false (P01): nothing met
#guard (courtMaySubstitute {} == 0)

-- unlisted section, nothing else (P01): no condition met
#guard (courtMaySubstitute {prescribingSection := PrescribingSection.other} == 0)

-- no consent, no certification (P01 P02): consent missing
#guard (courtMaySubstitute {prescribingSection := PrescribingSection.listed, programIsPenalCode8001 := true, personConsents := false, acceptedIntoProgram := true, directorCertifiedUnderPerjury := false} == 0)

-- not accepted, not certified (P01 P02): not accepted
#guard (courtMaySubstitute {prescribingSection := PrescribingSection.listed, programIsPenalCode8001 := true, personConsents := true, acceptedIntoProgram := false, directorCertifiedUnderPerjury := false} == 0)

-- not 8001 and no consent (P01): two conditions missing
#guard (courtMaySubstitute {prescribingSection := PrescribingSection.listed, programIsPenalCode8001 := false, personConsents := false, acceptedIntoProgram := true, directorCertifiedUnderPerjury := true} == 0)

-- unlisted, no consent (P01): two conditions missing
#guard (courtMaySubstitute {prescribingSection := PrescribingSection.other, programIsPenalCode8001 := true, personConsents := false, acceptedIntoProgram := true, directorCertifiedUnderPerjury := true} == 0)

-- only consent and acceptance (P01): wrong section and wrong program
#guard (courtMaySubstitute {prescribingSection := PrescribingSection.other, programIsPenalCode8001 := false, personConsents := true, acceptedIntoProgram := true, directorCertifiedUnderPerjury := true} == 0)

end CaliforniaLaw.VEH.S23598
