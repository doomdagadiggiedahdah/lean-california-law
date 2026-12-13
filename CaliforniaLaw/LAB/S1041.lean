/-!
# Labor Code § 1041

Status: **passed**

## The law

Stats. 1991, Ch. 339, Sec. 2 (SB 647, 1991-92 session). In force from 1992-01-01.

**P01** (a) Every private employer regularly employing 25 or more employees shall reasonably accommodate and assist any employee who reveals a problem of illiteracy and requests employer assistance in enrolling in an adult literacy education program, provided that this reasonable accommodation does not impose an undue hardship on the employer.

**P02** (b) For purposes of this section, employer assistance includes, but is not limited to, providing the employee with the locations of local literacy education programs or arranging for a literacy education provider to visit the jobsite.
-/

/-!
## Choices made where the text is open

- Undue hardship is left to a court; it is a yes/no input field.
- Which steps count as enough "reasonable accommodation and assistance" (P02 says only "includes, but is not limited to") is not decided.
- "Regularly employing 25 or more employees": read as count >= 25; how the count is measured is left to a person.
-/

namespace CaliforniaLaw.LAB.S1041

/-- An employer and an employee asking for literacy help (LAB 1041). -/
structure Case where
  /-- The employer is a private employer (P01). -/
  isPrivateEmployer : Bool := true
  /-- Number of employees the employer regularly employs (P01). -/
  regularEmployeeCount : Nat := 0
  /-- The employee revealed a problem of illiteracy (P01). -/
  employeeRevealedIlliteracy : Bool := false
  /-- The employee asked the employer for assistance in enrolling in an adult literacy education program (P01). -/
  employeeRequestedEnrollmentHelp : Bool := false
  /-- The accommodation would impose an undue hardship on the employer. One yes/no left to a court (P01). -/
  undueHardship : Bool := false
  deriving DecidableEq, Repr

/- "Every private employer regularly employing 25 or more employees shall reasonably accommodate and
assist any employee who reveals a problem of illiteracy and requests employer assistance in enrolling
in an adult literacy education program, provided that this reasonable accommodation does not impose
an undue hardship on the employer." -/
/-- True when the employer must reasonably accommodate and assist the employee (P01). Assistance may include giving locations of programs or arranging a provider's jobsite visit (P02); this does not say which steps are enough. -/
def mustAccommodate (c : Case) : Bool :=
  c.isPrivateEmployer && decide (25 ≤ c.regularEmployeeCount) && c.employeeRevealedIlliteracy
    && c.employeeRequestedEnrollmentHelp && !c.undueHardship

#guard mustAccommodate { regularEmployeeCount := 25, employeeRevealedIlliteracy := true, employeeRequestedEnrollmentHelp := true } = true
#guard mustAccommodate { regularEmployeeCount := 24, employeeRevealedIlliteracy := true, employeeRequestedEnrollmentHelp := true } = false
#guard mustAccommodate { regularEmployeeCount := 26, employeeRevealedIlliteracy := true, employeeRequestedEnrollmentHelp := true } = true
#guard mustAccommodate { regularEmployeeCount := 0, employeeRevealedIlliteracy := true, employeeRequestedEnrollmentHelp := true } = false
#guard mustAccommodate { isPrivateEmployer := false, regularEmployeeCount := 100, employeeRevealedIlliteracy := true, employeeRequestedEnrollmentHelp := true } = false
#guard mustAccommodate { regularEmployeeCount := 100, employeeRevealedIlliteracy := false, employeeRequestedEnrollmentHelp := true } = false
#guard mustAccommodate { regularEmployeeCount := 100, employeeRevealedIlliteracy := true, employeeRequestedEnrollmentHelp := false } = false
#guard mustAccommodate { regularEmployeeCount := 100, employeeRevealedIlliteracy := true, employeeRequestedEnrollmentHelp := true, undueHardship := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 25 employees, all conditions met (P01): 25 or more: exactly at limit
#guard (mustAccommodate {regularEmployeeCount := 25, employeeRevealedIlliteracy := true, employeeRequestedEnrollmentHelp := true} == true)

-- 24 employees (P01): one under 25
#guard (mustAccommodate {regularEmployeeCount := 24, employeeRevealedIlliteracy := true, employeeRequestedEnrollmentHelp := true} == false)

-- 26 employees (P01): one over 25
#guard (mustAccommodate {regularEmployeeCount := 26, employeeRevealedIlliteracy := true, employeeRequestedEnrollmentHelp := true} == true)

-- 0 employees (P01): below 25
#guard (mustAccommodate {regularEmployeeCount := 0, employeeRevealedIlliteracy := true, employeeRequestedEnrollmentHelp := true} == false)

-- large employer (P01): well over 25
#guard (mustAccommodate {regularEmployeeCount := 1000, employeeRevealedIlliteracy := true, employeeRequestedEnrollmentHelp := true} == true)

-- public employer (P01): only private employers
#guard (mustAccommodate {isPrivateEmployer := false, regularEmployeeCount := 100, employeeRevealedIlliteracy := true, employeeRequestedEnrollmentHelp := true} == false)

-- did not reveal illiteracy (P01): must reveal problem
#guard (mustAccommodate {regularEmployeeCount := 100, employeeRevealedIlliteracy := false, employeeRequestedEnrollmentHelp := true} == false)

-- did not request help (P01): must request assistance
#guard (mustAccommodate {regularEmployeeCount := 100, employeeRevealedIlliteracy := true, employeeRequestedEnrollmentHelp := false} == false)

-- undue hardship (P01): proviso: no undue hardship
#guard (mustAccommodate {regularEmployeeCount := 100, employeeRevealedIlliteracy := true, employeeRequestedEnrollmentHelp := true, undueHardship := true} == false)

-- undue hardship at exactly 25 (P01): hardship defeats duty even at threshold
#guard (mustAccommodate {regularEmployeeCount := 25, employeeRevealedIlliteracy := true, employeeRequestedEnrollmentHelp := true, undueHardship := true} == false)

-- 24 employees, public (P01): fails both conditions
#guard (mustAccommodate {isPrivateEmployer := false, regularEmployeeCount := 24, employeeRevealedIlliteracy := true, employeeRequestedEnrollmentHelp := true} == false)

-- nothing revealed or requested (P01): no reveal, no request
#guard (mustAccommodate {regularEmployeeCount := 50} == false)

end CaliforniaLaw.LAB.S1041
