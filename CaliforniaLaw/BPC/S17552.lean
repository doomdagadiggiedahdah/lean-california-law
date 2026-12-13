/-!
# Business and Professions Code § 17552

Status: **passed**

## The law

Stats. 1995, Ch. 772, Sec. 2 (SB 142, 1995-96 session). In force from 1996-01-01.

**P01** (a) “Educational travel organization” or “organization” means a person, partnership, corporation, or other entity who offers educational travel programs for students residing, in the State of California.

**P02** (b) “Student traveler” or “student” means a person who is enrolled in elementary or secondary school, grade kindergarten through grade 12, at the time an educational travel program is arranged with an educational travel organization.

**P03** (c) “Educational travel program,” means travel services, as defined in Section 17550.9, that are arranged through or offered to an elementary or secondary school in this state, and where the services are represented to include an educational program as a component.
-/

/-!
## Choices made where the text is open

- (a) says "students residing, in the State of California" (stray comma); I read it as students residing in California.
- (a) says "offers educational travel programs" (plural); I read one program as enough.
- (b) says "arranged with an educational travel organization"; I read it as arranged with this entity AND this entity being an organization. The header has no field for arranging with some other organization.
- (c) says "elementary or secondary school in this state" attaches to both "arranged through" and "offered to"; I read it that way.
- Whether the "students residing in California" requirement in (a) also limits the program in (c) is not stated; I only apply it to the organization.
-/

/-!
## Points a checker marked as unclear or missing

- The Case describes a single program. An entity that offers educational travel programs in general, but not the one described, cannot be expressed.
-/

namespace CaliforniaLaw.BPC.S17552

/-- Facts about one entity, one program it offers, and one person who arranged a program (BPC 17552). The program facts are the P03 test itself; the entity's status follows from them. -/
structure Case where
  /-- P01: the entity is a person, partnership, corporation, or other entity. -/
  isEntity : Bool := false
  /-- P01: the program is offered by the entity for students residing in California. -/
  offeredForCaliforniaResidentStudents : Bool := false
  /-- P03: the program consists of travel services as defined in Section 17550.9 (defined elsewhere; one yes/no). -/
  consistsOfTravelServices : Bool := false
  /-- P03: the services are arranged through, or offered to, an elementary or secondary school in California. -/
  arrangedThroughOrOfferedToCaliforniaSchool : Bool := false
  /-- P03: the services are represented to include an educational program as a component. -/
  representedToIncludeEducation : Bool := false
  /-- P02: the person is enrolled in elementary or secondary school, kindergarten through grade 12, at the time the program is arranged. -/
  enrolledK12AtArrangement : Bool := false
  /-- P02: the program the person arranged was arranged with this entity. -/
  arrangedWithThisEntity : Bool := false
  deriving DecidableEq, Repr

/-- True when the program is an "educational travel program" (P03), judged only by the P03 fields. -/
-- (c) "'Educational travel program,' means travel services, as defined in Section 17550.9, that are
-- arranged through or offered to an elementary or secondary school in this state, and where the
-- services are represented to include an educational program as a component."
def isEducationalTravelProgram (c : Case) : Bool :=
  c.consistsOfTravelServices && c.arrangedThroughOrOfferedToCaliforniaSchool &&
    c.representedToIncludeEducation

/-- True when the entity is an "educational travel organization" (P01): an entity that offers an educational travel program (as P03 defines it) for California resident students. -/
-- (a) "'Educational travel organization' or 'organization' means a person, partnership, corporation,
-- or other entity who offers educational travel programs for students residing, in the State of California."
def isEducationalTravelOrganization (c : Case) : Bool :=
  c.isEntity && c.offeredForCaliforniaResidentStudents && isEducationalTravelProgram c

/-- True when the person is a "student traveler" (P02): enrolled K-12 at arrangement, with the program arranged with an educational travel organization (this entity, if it is one). -/
-- (b) "'Student traveler' or 'student' means a person who is enrolled in elementary or secondary
-- school, grade kindergarten through grade 12, at the time an educational travel program is arranged
-- with an educational travel organization."
def isStudentTraveler (c : Case) : Bool :=
  c.enrolledK12AtArrangement && c.arrangedWithThisEntity && isEducationalTravelOrganization c

#guard isEducationalTravelProgram { consistsOfTravelServices := true, arrangedThroughOrOfferedToCaliforniaSchool := true, representedToIncludeEducation := true } = true
#guard isEducationalTravelProgram { consistsOfTravelServices := true, arrangedThroughOrOfferedToCaliforniaSchool := true } = false
#guard isEducationalTravelProgram { consistsOfTravelServices := true, representedToIncludeEducation := true } = false
#guard isEducationalTravelProgram { arrangedThroughOrOfferedToCaliforniaSchool := true, representedToIncludeEducation := true } = false
#guard isEducationalTravelOrganization { isEntity := true, offeredForCaliforniaResidentStudents := true, consistsOfTravelServices := true, arrangedThroughOrOfferedToCaliforniaSchool := true, representedToIncludeEducation := true } = true
#guard isEducationalTravelOrganization { offeredForCaliforniaResidentStudents := true, consistsOfTravelServices := true, arrangedThroughOrOfferedToCaliforniaSchool := true, representedToIncludeEducation := true } = false
#guard isEducationalTravelOrganization { isEntity := true, consistsOfTravelServices := true, arrangedThroughOrOfferedToCaliforniaSchool := true, representedToIncludeEducation := true } = false
#guard isStudentTraveler { isEntity := true, offeredForCaliforniaResidentStudents := true, consistsOfTravelServices := true, arrangedThroughOrOfferedToCaliforniaSchool := true, representedToIncludeEducation := true, enrolledK12AtArrangement := true, arrangedWithThisEntity := true } = true
#guard isStudentTraveler { isEntity := true, offeredForCaliforniaResidentStudents := true, consistsOfTravelServices := true, arrangedThroughOrOfferedToCaliforniaSchool := true, representedToIncludeEducation := true, arrangedWithThisEntity := true } = false
#guard isStudentTraveler { isEntity := true, offeredForCaliforniaResidentStudents := true, consistsOfTravelServices := true, arrangedThroughOrOfferedToCaliforniaSchool := true, representedToIncludeEducation := true, enrolledK12AtArrangement := true } = false
#guard isStudentTraveler { enrolledK12AtArrangement := true, arrangedWithThisEntity := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- program all elements (P03): all three
#guard (isEducationalTravelProgram { consistsOfTravelServices := true, arrangedThroughOrOfferedToCaliforniaSchool := true, representedToIncludeEducation := true } == true)

-- program no education rep (P03): no educational component represented
#guard (isEducationalTravelProgram { consistsOfTravelServices := true, arrangedThroughOrOfferedToCaliforniaSchool := true } == false)

-- program not through CA school (P03): school element missing
#guard (isEducationalTravelProgram { consistsOfTravelServices := true, representedToIncludeEducation := true } == false)

-- program not travel services (P03): not travel services
#guard (isEducationalTravelProgram { arrangedThroughOrOfferedToCaliforniaSchool := true, representedToIncludeEducation := true } == false)

-- organization all elements (P01 P03): entity offers ETP for CA students
#guard (isEducationalTravelOrganization { isEntity := true, offeredForCaliforniaResidentStudents := true, consistsOfTravelServices := true, arrangedThroughOrOfferedToCaliforniaSchool := true, representedToIncludeEducation := true } == true)

-- organization not for CA residents (P01): students residing in California
#guard (isEducationalTravelOrganization { isEntity := true, consistsOfTravelServices := true, arrangedThroughOrOfferedToCaliforniaSchool := true, representedToIncludeEducation := true } == false)

-- organization program not ETP (P01 P03): program not ETP
#guard (isEducationalTravelOrganization { isEntity := true, offeredForCaliforniaResidentStudents := true, consistsOfTravelServices := true, arrangedThroughOrOfferedToCaliforniaSchool := true } == false)

-- organization not entity (P01): must be person/entity
#guard (isEducationalTravelOrganization { offeredForCaliforniaResidentStudents := true, consistsOfTravelServices := true, arrangedThroughOrOfferedToCaliforniaSchool := true, representedToIncludeEducation := true } == false)

-- student traveler all (P01 P02 P03): enrolled K-12, arranged with ETO
#guard (isStudentTraveler { isEntity := true, offeredForCaliforniaResidentStudents := true, consistsOfTravelServices := true, arrangedThroughOrOfferedToCaliforniaSchool := true, representedToIncludeEducation := true, enrolledK12AtArrangement := true, arrangedWithThisEntity := true } == true)

-- student not enrolled (P02): not enrolled at time
#guard (isStudentTraveler { isEntity := true, offeredForCaliforniaResidentStudents := true, consistsOfTravelServices := true, arrangedThroughOrOfferedToCaliforniaSchool := true, representedToIncludeEducation := true, arrangedWithThisEntity := true } == false)

-- student entity not ETO (P01 P02): entity not an ETO
#guard (isStudentTraveler { isEntity := true, consistsOfTravelServices := true, arrangedThroughOrOfferedToCaliforniaSchool := true, representedToIncludeEducation := true, enrolledK12AtArrangement := true, arrangedWithThisEntity := true } == false)

-- student not arranged with entity (P02): not arranged with ETO
#guard (isStudentTraveler { isEntity := true, offeredForCaliforniaResidentStudents := true, consistsOfTravelServices := true, arrangedThroughOrOfferedToCaliforniaSchool := true, representedToIncludeEducation := true, enrolledK12AtArrangement := true } == false)

end CaliforniaLaw.BPC.S17552
