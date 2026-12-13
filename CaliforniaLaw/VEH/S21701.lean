/-!
# Vehicle Code § 21701

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** No person shall wilfully interfere with the driver of a vehicle or with the mechanism thereof in such manner as to affect the driver’s control of the vehicle.

**P02** The provisions of this section shall not apply to a drivers’ license examiner or other employee of the Department of Motor Vehicles when conducting the road or driving test of an applicant for a driver’s license nor to a person giving instruction as a part of a course in driver training conducted by a public school, educational institution or a driver training school licensed by the Department of Motor Vehicles.
-/

/-!
## Choices made where the text is open

- "A public school, educational institution or a driver training school licensed by the Department of Motor Vehicles": I read "licensed by the DMV" as attaching only to the driver training school. A person should confirm whether it also limits educational institutions.
- "Wilfully" and "in such manner as to affect the driver's control" are read as applying to both interference with the driver and with the mechanism.
- The examiner exemption is read as requiring that the person is conducting the test at the time.
-/

/-!
## Points a checker marked as unclear or missing

- The code treats 'educational institution' as any educational institution, so the DMV licence is needed only for driver training schools. That is a fair parse.
- The facts cannot tell whether an unlicensed driver training school is itself an 'educational institution'. The user's classification decides this.
-/

namespace CaliforniaLaw.VEH.S21701

/-- Who provides a driver training course (P02). -/
inductive CourseProvider where
  /-- A public school. -/
  | publicSchool
  /-- An educational institution. -/
  | educationalInstitution
  /-- A driver training school licensed by the Department of Motor Vehicles. -/
  | licensedDriverTrainingSchool
  /-- Any other provider (including unlicensed schools). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a person's interference with a driver or vehicle (Vehicle Code 21701). -/
structure Case where
  /-- The person interfered with the driver of a vehicle (P01). -/
  interferedWithDriver : Bool := false
  /-- The person interfered with the mechanism of a vehicle (P01). -/
  interferedWithMechanism : Bool := false
  /-- The interference was wilful (P01). -/
  wilful : Bool := false
  /-- The interference affected the driver's control of the vehicle (P01). -/
  affectedDriverControl : Bool := false
  /-- The person is a drivers' license examiner or other DMV employee conducting the road or driving test
      of an applicant for a driver's license, at the time (P02). -/
  dmvExaminerConductingTest : Bool := false
  /-- The person was giving instruction as part of a driver training course (P02). -/
  givingDriverTrainingInstruction : Bool := false
  /-- Who conducts that course (P02). Used only if giving instruction. -/
  courseProvider : CourseProvider := CourseProvider.other
  deriving DecidableEq, Repr

-- (P02) "nor to a person giving instruction as a part of a course in driver training conducted by a
-- public school, educational institution or a driver training school licensed by the Department of
-- Motor Vehicles" -- the licence is read as attaching to the driver training school only.
def trainingExempt (c : Case) : Bool :=
  c.givingDriverTrainingInstruction &&
  (c.courseProvider == CourseProvider.publicSchool ||
   c.courseProvider == CourseProvider.educationalInstitution ||
   c.courseProvider == CourseProvider.licensedDriverTrainingSchool)

/-- True if the person violates this section (interference with driver or mechanism, wilful, affecting
    control, and not within the P02 exemptions). Does NOT cover penalties or other laws. -/
-- "No person shall wilfully interfere with the driver of a vehicle or with the mechanism thereof in
-- such manner as to affect the driver's control of the vehicle."
-- "The provisions of this section shall not apply to a drivers' license examiner or other employee of
-- the Department of Motor Vehicles when conducting the road or driving test of an applicant ... nor
-- to a person giving instruction as a part of a course in driver training ..."
def violatesSection (c : Case) : Bool :=
  (c.interferedWithDriver || c.interferedWithMechanism) && c.wilful && c.affectedDriverControl &&
  !c.dmvExaminerConductingTest && !trainingExempt c

def base : Case :=
  { interferedWithDriver := true, wilful := true, affectedDriverControl := true }

#guard violatesSection base
#guard violatesSection { base with interferedWithDriver := false, interferedWithMechanism := true }
#guard !violatesSection { base with interferedWithDriver := false }
#guard !violatesSection { base with wilful := false }
#guard !violatesSection { base with affectedDriverControl := false }
#guard !violatesSection { base with dmvExaminerConductingTest := true }
#guard !violatesSection
  { base with givingDriverTrainingInstruction := true, courseProvider := CourseProvider.publicSchool }
#guard !violatesSection
  { base with givingDriverTrainingInstruction := true,
              courseProvider := CourseProvider.educationalInstitution }
#guard !violatesSection
  { base with givingDriverTrainingInstruction := true,
              courseProvider := CourseProvider.licensedDriverTrainingSchool }
#guard violatesSection
  { base with givingDriverTrainingInstruction := true, courseProvider := CourseProvider.other }
#guard violatesSection { base with courseProvider := CourseProvider.publicSchool }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- wilful interference with driver affecting control (P01): all P01 elements present, no exemption
#guard (violatesSection {interferedWithDriver := true, wilful := true, affectedDriverControl := true} == true)

-- wilful interference with mechanism affecting control (P01): P01 covers the mechanism too
#guard (violatesSection {interferedWithMechanism := true, wilful := true, affectedDriverControl := true} == true)

-- both driver and mechanism (P01): either suffices, both also violates
#guard (violatesSection {interferedWithDriver := true, interferedWithMechanism := true, wilful := true, affectedDriverControl := true} == true)

-- not wilful (P01): P01 requires wilful interference
#guard (violatesSection {interferedWithDriver := true, wilful := false, affectedDriverControl := true} == false)

-- control not affected (P01): must be in such manner as to affect control
#guard (violatesSection {interferedWithDriver := true, wilful := true, affectedDriverControl := false} == false)

-- no interference at all (P01): no interference with driver or mechanism
#guard (violatesSection {wilful := true, affectedDriverControl := true} == false)

-- DMV examiner conducting test (P01 P02): P02 exempts DMV examiner conducting road test
#guard (violatesSection {interferedWithDriver := true, wilful := true, affectedDriverControl := true, dmvExaminerConductingTest := true} == false)

-- instructor at public school (P01 P02): P02 exempts instruction in public school course
#guard (violatesSection {interferedWithMechanism := true, wilful := true, affectedDriverControl := true, givingDriverTrainingInstruction := true, courseProvider := CourseProvider.publicSchool} == false)

-- instructor at educational institution (P01 P02): P02 exempts educational institution course
#guard (violatesSection {interferedWithDriver := true, wilful := true, affectedDriverControl := true, givingDriverTrainingInstruction := true, courseProvider := CourseProvider.educationalInstitution} == false)

-- instructor at licensed driving school (P01 P02): P02 exempts DMV-licensed driver training school
#guard (violatesSection {interferedWithDriver := true, wilful := true, affectedDriverControl := true, givingDriverTrainingInstruction := true, courseProvider := CourseProvider.licensedDriverTrainingSchool} == false)

-- instructor for other provider (P01 P02): provider not listed in P02, so no exemption
#guard (violatesSection {interferedWithDriver := true, wilful := true, affectedDriverControl := true, givingDriverTrainingInstruction := true, courseProvider := CourseProvider.other} == true)

-- provider set but not instructing (P01 P02): exemption needs the person to be giving instruction
#guard (violatesSection {interferedWithDriver := true, wilful := true, affectedDriverControl := true, givingDriverTrainingInstruction := false, courseProvider := CourseProvider.publicSchool} == true)

-- examiner but not wilful (P01 P02): no violation on either ground
#guard (violatesSection {interferedWithDriver := true, affectedDriverControl := true, dmvExaminerConductingTest := true} == false)

end CaliforniaLaw.VEH.S21701
