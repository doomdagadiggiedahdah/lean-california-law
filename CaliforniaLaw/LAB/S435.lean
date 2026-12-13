/-!
# Labor Code § 435

Status: **passed**

## The law

Stats. 1998, Ch. 515, Sec. 1 (AB 2303, 1997-98 session). In force from 1999-01-01.

**P01** (a) No employer may cause an audio or video recording to be made of an employee in a restroom, locker room, or room designated by an employer for changing clothes, unless authorized by court order.

**P02** (b) No recording made in violation of this section may be used by an employer for any purpose.

**P03** This section applies to a private or public employer, except the federal government.

**P04** (c) A violation of this section constitutes an infraction.
-/

/-!
## Choices made where the text is open

- The header does not say whether the recording is "of an employee"; employerCausedRecording is taken to include that.
- "Unless authorized by court order" is read as a complete defence to the infraction; whether the order must cover this particular recording is left to the caller's courtOrder fact.
- If a recording is lawful (for example court-ordered) the use bar in P02 is read as not applying, since it applies only to a recording "made in violation".
- The section has the federal government exception in P03; whether it also removes the use bar for federal employers is read as yes (the whole section does not apply).
- Whether useBarred should depend on employerUsesRecording (the bar exists regardless of whether the employer wants to use it); cases always set it true.
-/

/-!
## Points a checker marked as unclear or missing

- P04 makes a prohibited use under (b) an infraction as well. A use bar only arises when the recording was itself a violation, so isInfraction is already true in that case and the Bool answer does not change.
- an employer using a recording that another employer made in violation cannot be expressed, because all facts describe a single employer.
-/

namespace CaliforniaLaw.LAB.S435

/-- Kind of place where a recording is made (P01). -/
inductive Place where
  /-- A restroom. -/
  | restroom
  /-- A locker room. -/
  | lockerRoom
  /-- A room the employer designated for changing clothes. -/
  | changingRoom
  /-- Any other place. -/
  | other
  deriving DecidableEq, Repr

/-- Kind of employer (P03). -/
inductive EmployerKind where
  /-- A private employer. -/
  | privateEmployer
  /-- A public employer other than the federal government (state or local). -/
  | publicNonFederal
  /-- The federal government (excluded by P03). -/
  | federal
  deriving DecidableEq, Repr

/-- Facts about one recording (LAB 435). -/
structure Case where
  /-- The employer caused an audio or video recording to be made of an employee (P01). -/
  employerCausedRecording : Bool := false
  /-- Where the recording was made (P01). -/
  place : Place := .other
  /-- The recording was authorized by a court order (P01). -/
  courtOrder : Bool := false
  /-- The kind of employer (P03). -/
  employer : EmployerKind := .privateEmployer
  /-- The employer wants to use the recording for some purpose (P02). -/
  employerUsesRecording : Bool := false
  deriving DecidableEq, Repr

/-- Whether the recording violates the section and so is an infraction (P01, P03, P04): true if the employer caused it, it was made in a restroom, locker room or changing room, there is no court order, and the employer is not the federal government. Does NOT cover penalties amounts. -/
-- P01: "No employer may cause an audio or video recording to be made of an employee in a
-- restroom, locker room, or room designated by an employer for changing clothes, unless
-- authorized by court order."
-- P03: "This section applies to a private or public employer, except the federal government."
-- P04: "A violation of this section constitutes an infraction."
def isInfraction (c : Case) : Bool :=
  c.employerCausedRecording
    && (match c.place with
        | Place.restroom => true
        | Place.lockerRoom => true
        | Place.changingRoom => true
        | Place.other => false)
    && !c.courtOrder
    && (match c.employer with
        | EmployerKind.federal => false
        | _ => true)

/-- Whether the employer is barred from using the recording for any purpose (P02): true when the recording was made in violation of this section (as for isInfraction). Does NOT cover other law. -/
-- P02: "No recording made in violation of this section may be used by an employer for any
-- purpose."  The bar depends on the recording, not on whether use is planned.
def useBarred (c : Case) : Bool := isInfraction c

#guard isInfraction { employerCausedRecording := true, place := .restroom }
#guard isInfraction { employerCausedRecording := true, place := .lockerRoom }
#guard isInfraction { employerCausedRecording := true, place := .changingRoom }
#guard !isInfraction { employerCausedRecording := true, place := .other }
#guard !isInfraction { employerCausedRecording := true, place := .restroom, courtOrder := true }
#guard !isInfraction { employerCausedRecording := true, place := .restroom, employer := .federal }
#guard isInfraction { employerCausedRecording := true, place := .restroom, employer := .publicNonFederal }
#guard !isInfraction { place := .restroom }
#guard useBarred { employerCausedRecording := true, place := .lockerRoom }
#guard !useBarred { employerCausedRecording := true, place := .lockerRoom, courtOrder := true, employerUsesRecording := true }
#guard useBarred { employerCausedRecording := true, place := .restroom, employerUsesRecording := false }
#guard !useBarred { employerCausedRecording := true, place := .restroom, employer := .federal, employerUsesRecording := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- private employer, restroom (P01 P03 P04): recording in restroom without court order
#guard (isInfraction {employerCausedRecording := true, place := .restroom} == true)

-- locker room (P01 P04): locker room is covered
#guard (isInfraction {employerCausedRecording := true, place := .lockerRoom} == true)

-- designated changing room (P01 P04): room designated for changing clothes is covered
#guard (isInfraction {employerCausedRecording := true, place := .changingRoom} == true)

-- other place (P01): not a listed room
#guard (isInfraction {employerCausedRecording := true, place := .other} == false)

-- court order (P01): authorized by court order
#guard (isInfraction {employerCausedRecording := true, place := .restroom, courtOrder := true} == false)

-- federal employer (P03): federal government excepted
#guard (isInfraction {employerCausedRecording := true, place := .restroom, employer := .federal} == false)

-- public non-federal employer (P03 P04): public employers covered
#guard (isInfraction {employerCausedRecording := true, place := .lockerRoom, employer := .publicNonFederal} == true)

-- employer did not cause recording (P01): employer must cause the recording
#guard (isInfraction {place := .restroom} == false)

-- federal with court order in changing room (P01 P03): both exclusions
#guard (isInfraction {employerCausedRecording := true, place := .changingRoom, courtOrder := true, employer := .federal} == false)

-- use barred: restroom violation (P02): recording made in violation may not be used
#guard (useBarred {employerCausedRecording := true, place := .restroom, employerUsesRecording := true} == true)

-- use not barred: court order (P02): no violation
#guard (useBarred {employerCausedRecording := true, place := .restroom, courtOrder := true, employerUsesRecording := true} == false)

-- use not barred: federal (P02 P03): section does not apply to federal government
#guard (useBarred {employerCausedRecording := true, place := .lockerRoom, employer := .federal, employerUsesRecording := true} == false)

-- use not barred: other place (P02): no violation
#guard (useBarred {employerCausedRecording := true, place := .other, employerUsesRecording := true} == false)

-- use barred: public employer changing room (P02 P03): violation by public non-federal employer
#guard (useBarred {employerCausedRecording := true, place := .changingRoom, employer := .publicNonFederal, employerUsesRecording := true} == true)

end CaliforniaLaw.LAB.S435
