/-!
# Labor Code § 1051

Status: **passed**

## The law

Stats. 1987, Ch. 77, Sec. 1. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** Except as provided in Section 1057, any person or agent or officer thereof, who requires, as a condition precedent to securing or retaining employment, that an employee or applicant for employment be photographed or fingerprinted by any person who desires his or her photograph or fingerprints for the purpose of furnishing the same or information concerning the same or concerning the employee or applicant for employment to any other employer or third person, and these photographs and fingerprints could be used to the detriment of the employee or applicant for employment is guilty of a misdemeanor.
-/

/-!
## Choices made where the text is open

- "any person who desires his or her photograph or fingerprints for the purpose of furnishing" is modelled as one yes/no (forFurnishingToOthers); a person must decide whether the "requiring" person and the "desiring" person must be different.
- "could be used to the detriment" is read as a plain yes/no; whether a mere possibility is enough is for a court.
- "photographed or fingerprinted" is read as either one being enough (one field).
- Date of entry into force is not exact (1987-1989); nothing in the rule depends on it.
-/

/-!
## Points a checker marked as unclear or missing

- what Section 1057 provides is not in these files. section1057Applies is an opaque Bool, so the scope of the exception cannot be checked.
-/

namespace CaliforniaLaw.LAB.S1051

/-- One requirement imposed on an employee or applicant (LAB 1051). -/
structure Case where
  /-- P01: the one imposing is a person, or that person's agent or officer. -/
  actorIsPersonOrAgentOrOfficer : Bool := false
  /-- P01: the person is required to be photographed or fingerprinted. -/
  requiredPhotoOrFingerprint : Bool := false
  /-- P01: the requirement is a condition precedent to securing or retaining employment. -/
  conditionOfEmployment : Bool := false
  /-- P01: the subject is an employee or applicant for employment. -/
  subjectIsEmployeeOrApplicant : Bool := false
  /-- P01: the photographing or fingerprinting is by a person who wants them to furnish them, or information about them or the subject, to another employer or third person. -/
  forFurnishingToOthers : Bool := false
  /-- P01: the photographs and fingerprints could be used to the detriment of the employee or applicant. -/
  couldBeUsedToDetriment : Bool := false
  /-- P01: the exception in Section 1057 (another section; one yes/no) applies. -/
  section1057Applies : Bool := false
  deriving DecidableEq, Repr

/-- Answer (1 = guilty of a misdemeanor under P01, 0 = not). Does NOT cover punishment. -/
-- "Except as provided in Section 1057, any person or agent or officer thereof, who requires,
-- as a condition precedent to securing or retaining employment, that an employee or applicant
-- for employment be photographed or fingerprinted by any person who desires his or her
-- photograph or fingerprints for the purpose of furnishing the same ... to any other employer
-- or third person, and these photographs and fingerprints could be used to the detriment of
-- the employee or applicant for employment is guilty of a misdemeanor."
-- Plainest reading: every element must hold, and the Section 1057 exception must not apply.
def isMisdemeanor (c : Case) : Nat :=
  if c.actorIsPersonOrAgentOrOfficer && c.requiredPhotoOrFingerprint && c.conditionOfEmployment
      && c.subjectIsEmployeeOrApplicant && c.forFurnishingToOthers && c.couldBeUsedToDetriment
      && !c.section1057Applies then 1 else 0

def full : Case :=
  { actorIsPersonOrAgentOrOfficer := true, requiredPhotoOrFingerprint := true,
    conditionOfEmployment := true, subjectIsEmployeeOrApplicant := true,
    forFurnishingToOthers := true, couldBeUsedToDetriment := true }

#guard isMisdemeanor full = 1
#guard isMisdemeanor {} = 0
#guard isMisdemeanor { full with section1057Applies := true } = 0
#guard isMisdemeanor { full with actorIsPersonOrAgentOrOfficer := false } = 0
#guard isMisdemeanor { full with requiredPhotoOrFingerprint := false } = 0
#guard isMisdemeanor { full with conditionOfEmployment := false } = 0
#guard isMisdemeanor { full with subjectIsEmployeeOrApplicant := false } = 0
#guard isMisdemeanor { full with forFurnishingToOthers := false } = 0
#guard isMisdemeanor { full with couldBeUsedToDetriment := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements, no 1057 (P01): all elements of P01
#guard (isMisdemeanor {actorIsPersonOrAgentOrOfficer := true, requiredPhotoOrFingerprint := true, conditionOfEmployment := true, subjectIsEmployeeOrApplicant := true, forFurnishingToOthers := true, couldBeUsedToDetriment := true} == 1)

-- section 1057 applies (P01): except as provided in 1057
#guard (isMisdemeanor {actorIsPersonOrAgentOrOfficer := true, requiredPhotoOrFingerprint := true, conditionOfEmployment := true, subjectIsEmployeeOrApplicant := true, forFurnishingToOthers := true, couldBeUsedToDetriment := true, section1057Applies := true} == 0)

-- actor not person/agent/officer (P01): actor element missing
#guard (isMisdemeanor {requiredPhotoOrFingerprint := true, conditionOfEmployment := true, subjectIsEmployeeOrApplicant := true, forFurnishingToOthers := true, couldBeUsedToDetriment := true} == 0)

-- no photo or fingerprint (P01): must require photograph or fingerprint
#guard (isMisdemeanor {actorIsPersonOrAgentOrOfficer := true, conditionOfEmployment := true, subjectIsEmployeeOrApplicant := true, forFurnishingToOthers := true, couldBeUsedToDetriment := true} == 0)

-- not a condition of employment (P01): condition precedent required
#guard (isMisdemeanor {actorIsPersonOrAgentOrOfficer := true, requiredPhotoOrFingerprint := true, subjectIsEmployeeOrApplicant := true, forFurnishingToOthers := true, couldBeUsedToDetriment := true} == 0)

-- subject not employee or applicant (P01): subject element missing
#guard (isMisdemeanor {actorIsPersonOrAgentOrOfficer := true, requiredPhotoOrFingerprint := true, conditionOfEmployment := true, forFurnishingToOthers := true, couldBeUsedToDetriment := true} == 0)

-- not for furnishing to others (P01): purpose of furnishing to others required
#guard (isMisdemeanor {actorIsPersonOrAgentOrOfficer := true, requiredPhotoOrFingerprint := true, conditionOfEmployment := true, subjectIsEmployeeOrApplicant := true, couldBeUsedToDetriment := true} == 0)

-- could not be used to detriment (P01): detriment element required
#guard (isMisdemeanor {actorIsPersonOrAgentOrOfficer := true, requiredPhotoOrFingerprint := true, conditionOfEmployment := true, subjectIsEmployeeOrApplicant := true, forFurnishingToOthers := true} == 0)

-- nothing (P01): no element
#guard (isMisdemeanor {} == 0)

-- 1057 and no detriment (P01): both defeat
#guard (isMisdemeanor {actorIsPersonOrAgentOrOfficer := true, requiredPhotoOrFingerprint := true, conditionOfEmployment := true, subjectIsEmployeeOrApplicant := true, forFurnishingToOthers := true, section1057Applies := true} == 0)

-- only 1057 (P01): no element
#guard (isMisdemeanor {section1057Applies := true} == 0)

-- no condition, not employee (P01): two elements missing
#guard (isMisdemeanor {actorIsPersonOrAgentOrOfficer := true, requiredPhotoOrFingerprint := true, forFurnishingToOthers := true, couldBeUsedToDetriment := true} == 0)

end CaliforniaLaw.LAB.S1051
