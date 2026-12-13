/-!
# Labor Code § 432.2

Status: **passed**

## The law

Stats. 1981, Ch. 316, Sec. 1. In force from between 1981-01-01 and 1983-01-01 (exact day not in files).

**P01** (a) No employer shall demand or require any applicant for employment or prospective employment or any employee to submit to or take a polygraph, lie detector or similar test or examination as a condition of employment or continued employment.

**P02** The prohibition of this section does not apply to the federal government or any agency thereof or the state government or any agency or local subdivision thereof, including, but not limited to, counties, cities and counties, cities, districts, authorities, and agencies.

**P03** (b) No employer shall request any person to take such a test, or administer such a test, without first advising the person in writing at the time the test is to be administered of the rights guaranteed by this section.
-/

/-!
## Choices made where the text is open

- P02 exempts governments from "the prohibition of this section". I read that as covering both subdivision (a) and the written-advice duty in (b). Is that right?
- P03 applies to "any person", so missingWrittenAdvice does not require the person to be an applicant or employee.
- P03 "at the time the test is to be administered": I take advisedInWritingAtTime as one yes/no fact and do not check the timing myself.
- "Polygraph, lie detector or similar test": whether a given test is "similar" is not modelled; the header has no fact for it.
- Whether the government exemption in P02 (placed in subdivision (a), "the prohibition of this section") also exempts government employers from the written-advice duty in subdivision (b) (P03).
-/

/-!
## Points a checker marked as unclear or missing

- P02 exempts government from 'the prohibition of this section'. The code applies that exemption to subdivision (b) (P03) as well as (a). The text sits in (a), but its wording ('this section') supports either reading.
-/

namespace CaliforniaLaw.LAB.S432_2

/-- Who the employer is (P02). -/
inductive EmployerKind where
  /-- A private employer. -/
  | privateEmployer
  /-- The federal government or an agency of it (P02). -/
  | federalGovernment
  /-- The state government or an agency or local subdivision of it (counties, cities, districts, authorities, agencies) (P02). -/
  | stateOrLocalGovernment
  deriving DecidableEq, Repr

/-- A polygraph, lie detector or similar test situation (P01-P03). -/
structure Case where
  /-- The kind of employer (P02). -/
  employer : EmployerKind := EmployerKind.privateEmployer
  /-- The person is an applicant, prospective employee, or employee (P01). -/
  personIsApplicantOrEmployee : Bool := true
  /-- The employer demands or requires the test as a condition of employment or continued employment (P01). -/
  demandedAsCondition : Bool := false
  /-- The employer requests a person to take the test or administers it (P03). -/
  requestedOrAdministered : Bool := false
  /-- The employer advised the person in writing, at the time of the test, of the rights guaranteed by this section (P03). -/
  advisedInWritingAtTime : Bool := false
  deriving DecidableEq, Repr

/- P02: "The prohibition of this section does not apply to the federal government or any agency thereof or the
   state government or any agency or local subdivision thereof". -/
def governmentEmployer (c : Case) : Bool :=
  match c.employer with
  | EmployerKind.privateEmployer => false
  | EmployerKind.federalGovernment => true
  | EmployerKind.stateOrLocalGovernment => true

/-- True when the employer's demand or requirement violates P01. Does NOT cover subdivision (b). -/
/- P01: "No employer shall demand or require any applicant for employment or prospective employment or any
   employee to submit to or take a polygraph, lie detector or similar test or examination as a condition of
   employment or continued employment." -/
def demandProhibited (c : Case) : Bool :=
  !(governmentEmployer c) && c.personIsApplicantOrEmployee && c.demandedAsCondition

/-- True when the employer requested or administered a test without the required prior written advice, violating P03.
Does NOT cover demand as a condition of employment. -/
/- P03: "No employer shall request any person to take such a test, or administer such a test, without first
   advising the person in writing at the time the test is to be administered of the rights guaranteed by this
   section." Applies to "any person", so no applicant/employee requirement. The government exemption in P02
   ("prohibition of this section") is read to cover subdivision (b) too. -/
def missingWrittenAdvice (c : Case) : Bool :=
  !(governmentEmployer c) && c.requestedOrAdministered && !c.advisedInWritingAtTime

#guard demandProhibited { demandedAsCondition := true } == true
#guard demandProhibited {} == false
#guard demandProhibited { demandedAsCondition := true, employer := EmployerKind.federalGovernment } == false
#guard demandProhibited { demandedAsCondition := true, employer := EmployerKind.stateOrLocalGovernment } == false
#guard demandProhibited { demandedAsCondition := true, personIsApplicantOrEmployee := false } == false
#guard missingWrittenAdvice { requestedOrAdministered := true } == true
#guard missingWrittenAdvice { requestedOrAdministered := true, advisedInWritingAtTime := true } == false
#guard missingWrittenAdvice { advisedInWritingAtTime := false } == false
#guard missingWrittenAdvice { requestedOrAdministered := true, employer := EmployerKind.stateOrLocalGovernment } == false
#guard missingWrittenAdvice { requestedOrAdministered := true, personIsApplicantOrEmployee := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- private employer demands test of applicant (P01): private employer may not require a test as a condition of employment
#guard (demandProhibited {demandedAsCondition := true} == true)

-- private employer, no demand (P01): no demand or requirement made
#guard (demandProhibited {} == false)

-- federal government demands test (P01 P02): prohibition does not apply to federal government
#guard (demandProhibited {employer := EmployerKind.federalGovernment, demandedAsCondition := true} == false)

-- state/local government demands test (P01 P02): prohibition does not apply to state government or local subdivisions
#guard (demandProhibited {employer := EmployerKind.stateOrLocalGovernment, demandedAsCondition := true} == false)

-- demand on someone not applicant or employee (P01): P01 covers only applicants, prospective employees and employees
#guard (demandProhibited {personIsApplicantOrEmployee := false, demandedAsCondition := true} == false)

-- demand even with written advice (P01 P03): written advice does not cure demanding the test as a condition of employment
#guard (demandProhibited {demandedAsCondition := true, requestedOrAdministered := true, advisedInWritingAtTime := true} == true)

-- private employer requests test without written advice (P03): must first advise in writing of rights
#guard (missingWrittenAdvice {requestedOrAdministered := true} == true)

-- private employer requests test with written advice (P03): advice given in writing at the time
#guard (missingWrittenAdvice {requestedOrAdministered := true, advisedInWritingAtTime := true} == false)

-- no request or administration (P03): no test requested or administered
#guard (missingWrittenAdvice {} == false)

-- request to non-employee without advice (P03): subdivision (b) covers any person
#guard (missingWrittenAdvice {personIsApplicantOrEmployee := false, requestedOrAdministered := true} == true)

-- demand only, not requested or administered (P03): missingWrittenAdvice does not cover demand as a condition
#guard (missingWrittenAdvice {demandedAsCondition := true} == false)

-- demand and request without advice (P01 P03): requested without prior written advice
#guard (missingWrittenAdvice {demandedAsCondition := true, requestedOrAdministered := true} == true)

end CaliforniaLaw.LAB.S432_2
