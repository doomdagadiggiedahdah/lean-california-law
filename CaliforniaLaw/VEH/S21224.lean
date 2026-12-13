/-!
# Vehicle Code § 21224

Status: **passed**

## The law

Stats. 1999, Ch. 722, Sec. 5 (SB 441, 1999-00 session). In force from 2000-01-01.

**P01** (a) A person operating a motorized scooter is not subject to the provisions of this code relating to financial responsibility, registration, and license plate requirements, and, for those purposes, a motorized scooter is not a motor vehicle.

**P02** (b) A motorized scooter is exempt from the equipment requirements in Division 12 (commencing with Section 24000), except for Sections 24003 and 27400, Article 4 (commencing with Section 27450) of Chapter 5 of Division 12, and Section 27602.

**P03** (c) Notwithstanding subdivision (b), any motorized scooter may be equipped with equipment authorized by Division 12 (commencing with Section 24000).

**P04** (d) Any motorized scooter equipped with lighting equipment that is authorized by Division 12 (commencing with Section 24000) shall meet the lighting requirements in Article 1 (commencing with Section 24250) of Chapter 2 of Division 12 for that equipment.
-/

/-!
## Choices made where the text is open

- P04 lighting duty: I read it as applying only when the scooter is actually equipped with authorized lighting and the requirement is an Article 1 lighting requirement; please confirm.
- P01 and P02 are applied only to motorized scooters; for any other vehicle the section gives no exemption (subject = true).
- Requirement.other: the section is silent on other code requirements, so whether the function should return true is not forced by the words.
- isMotorizedScooter = false: the section only addresses motorized scooters; result for other vehicles is not stated.
-/

namespace CaliforniaLaw.VEH.S21224

/-- Which kind of Vehicle Code requirement is being asked about. Source: P01, P02. -/
inductive Requirement where
  /-- Financial responsibility, registration, or license plate requirements (P01). -/
  | financialRegistrationPlates
  /-- An equipment requirement in Division 12 (Section 24000 onward) (P02). -/
  | division12Equipment
  /-- Any other requirement of the code. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one requirement as applied to a motorized scooter. -/
structure Case where
  /-- The vehicle is a motorized scooter. Source: P01. -/
  isMotorizedScooter : Bool := true
  /-- Which kind of requirement is asked about. Source: P01, P02. -/
  requirement : Requirement := Requirement.other
  /-- For a Division 12 equipment requirement: it is Section 24003, Section 27400, Article 4 (Section 27450 onward) of Chapter 5 of Division 12, or Section 27602 (the exceptions to the exemption). Source: P02. -/
  isExceptedDivision12Provision : Bool := false
  /-- For a Division 12 equipment requirement that is a lighting requirement of Article 1 (Section 24250 onward) of Chapter 2: the scooter is actually equipped with lighting equipment authorized by Division 12. Source: P04. -/
  equippedWithAuthorizedLighting : Bool := false
  /-- The requirement is a lighting requirement in Article 1 (Section 24250 onward) of Chapter 2 of Division 12 for that lighting equipment. Source: P04. -/
  isArticle1Chapter2LightingRequirement : Bool := false
  deriving DecidableEq, Repr

/-- True if the scooter (and its operator) is subject to the requirement asked about. Covers P01, P02, P04. Does NOT cover whether the scooter may be equipped with Division 12 equipment (P03, permitted anyway) or requirements outside this section. -/
-- P01: "A person operating a motorized scooter is not subject to the provisions of this code
-- relating to financial responsibility, registration, and license plate requirements"
-- P02: "A motorized scooter is exempt from the equipment requirements in Division 12 ...,
-- except for Sections 24003 and 27400, Article 4 ... and Section 27602."
-- P04: "Any motorized scooter equipped with lighting equipment that is authorized by Division 12
-- shall meet the lighting requirements in Article 1 ... for that equipment."
-- Reading: a non-scooter is not helped by this section (subject = true).
def subjectToRequirement (c : Case) : Bool :=
  if c.isMotorizedScooter then
    match c.requirement with
    | Requirement.financialRegistrationPlates => false
    | Requirement.division12Equipment =>
        c.isExceptedDivision12Provision ||
          (c.equippedWithAuthorizedLighting && c.isArticle1Chapter2LightingRequirement)
    | Requirement.other => true
  else true

#guard subjectToRequirement { requirement := Requirement.financialRegistrationPlates } == false
#guard subjectToRequirement { requirement := Requirement.other } == true
#guard subjectToRequirement { requirement := Requirement.division12Equipment } == false
#guard subjectToRequirement { requirement := Requirement.division12Equipment, isExceptedDivision12Provision := true } == true
#guard subjectToRequirement { requirement := Requirement.division12Equipment, equippedWithAuthorizedLighting := true, isArticle1Chapter2LightingRequirement := true } == true
#guard subjectToRequirement { requirement := Requirement.division12Equipment, equippedWithAuthorizedLighting := true } == false
#guard subjectToRequirement { requirement := Requirement.division12Equipment, isArticle1Chapter2LightingRequirement := true } == false
#guard subjectToRequirement { isMotorizedScooter := false, requirement := Requirement.financialRegistrationPlates } == true
#guard subjectToRequirement { isMotorizedScooter := false, requirement := Requirement.division12Equipment } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- registration/financial responsibility/plates (P01): not subject
#guard (subjectToRequirement {requirement := Requirement.financialRegistrationPlates} == false)

-- Division 12 equipment, ordinary (P02): exempt from Division 12 equipment requirements
#guard (subjectToRequirement {requirement := Requirement.division12Equipment} == false)

-- Division 12 excepted provision (P02): 24003, 27400, Art. 4, 27602 still apply
#guard (subjectToRequirement {requirement := Requirement.division12Equipment, isExceptedDivision12Provision := true} == true)

-- lighting requirement, equipped with authorized lighting (P04): must meet Article 1 lighting requirements for that equipment
#guard (subjectToRequirement {requirement := Requirement.division12Equipment, isArticle1Chapter2LightingRequirement := true, equippedWithAuthorizedLighting := true} == true)

-- lighting requirement, not equipped (P02 P04): P04 only applies to scooters equipped; otherwise exempt under P02
#guard (subjectToRequirement {requirement := Requirement.division12Equipment, isArticle1Chapter2LightingRequirement := true, equippedWithAuthorizedLighting := false} == false)

-- equipped with lighting but requirement not Article 1 lighting (P02 P04): P04 only Article 1 lighting requirements
#guard (subjectToRequirement {requirement := Requirement.division12Equipment, isArticle1Chapter2LightingRequirement := false, equippedWithAuthorizedLighting := true} == false)

-- excepted provision and equipped lighting (P02 P04): subject either way
#guard (subjectToRequirement {requirement := Requirement.division12Equipment, isExceptedDivision12Provision := true, isArticle1Chapter2LightingRequirement := true, equippedWithAuthorizedLighting := true} == true)

-- excepted provision, not equipped (P02): exception to exemption
#guard (subjectToRequirement {requirement := Requirement.division12Equipment, isExceptedDivision12Provision := true, equippedWithAuthorizedLighting := false} == true)

-- financial requirement ignores Division 12 flags (P01): P01 exemption
#guard (subjectToRequirement {requirement := Requirement.financialRegistrationPlates, isExceptedDivision12Provision := true} == false)

-- financial requirement ignores lighting flags (P01): P01 exemption
#guard (subjectToRequirement {requirement := Requirement.financialRegistrationPlates, isArticle1Chapter2LightingRequirement := true, equippedWithAuthorizedLighting := true} == false)

-- Division 12, explicit scooter, nothing excepted (P02): exempt
#guard (subjectToRequirement {isMotorizedScooter := true, requirement := Requirement.division12Equipment} == false)

-- lighting with equipment and excepted false (P04): P04
#guard (subjectToRequirement {isMotorizedScooter := true, requirement := Requirement.division12Equipment, isExceptedDivision12Provision := false, isArticle1Chapter2LightingRequirement := true, equippedWithAuthorizedLighting := true} == true)

end CaliforniaLaw.VEH.S21224
