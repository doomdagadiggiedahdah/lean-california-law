/-!
# Labor Code § 1026

Status: **passed**

## The law

Stats. 1987, Ch. 506, Sec. 3. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** The employer shall make reasonable efforts to safeguard the privacy of the employee as to the fact that he or she has enrolled in an alcohol or drug rehabilitation program.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says nothing about whether any duty exists before enrollment. Finding no violation without enrollment is a fair reading of 'as to the fact that he or she has enrolled'.
-/

namespace CaliforniaLaw.LAB.S1026

/-- Facts about an employee's enrollment in rehabilitation and the employer's privacy conduct (LAB 1026). -/
structure Case where
  /-- The employee has enrolled in an alcohol or drug rehabilitation program (P01). -/
  employeeEnrolled : Bool := false
  /-- The employer made reasonable efforts to safeguard the privacy of the fact of enrollment; reasonableness is a single yes/no judgment (P01). -/
  employerMadeReasonableEfforts : Bool := false
  deriving DecidableEq, Repr

/-- True if the employer violated the duty: the employee enrolled and the employer did not make reasonable efforts. Does NOT cover remedies or penalties. -/
-- "The employer shall make reasonable efforts to safeguard the privacy of the employee
-- as to the fact that he or she has enrolled in an alcohol or drug rehabilitation program."
-- The duty only exists once the employee enrolled; violation = enrolled and no reasonable efforts.
def employerInViolation (c : Case) : Bool :=
  c.employeeEnrolled && !c.employerMadeReasonableEfforts

#guard employerInViolation { employeeEnrolled := true } == true
#guard employerInViolation { employeeEnrolled := true, employerMadeReasonableEfforts := true } == false
#guard employerInViolation { employeeEnrolled := false } == false
#guard employerInViolation { employeeEnrolled := false, employerMadeReasonableEfforts := true } == false
#guard employerInViolation {} == false
#guard employerInViolation { employerMadeReasonableEfforts := true } == false
#guard employerInViolation { employeeEnrolled := true, employerMadeReasonableEfforts := false } == true
#guard (!employerInViolation { employeeEnrolled := true, employerMadeReasonableEfforts := true }) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- enrolled, no efforts (P01): duty to make reasonable efforts not met
#guard (employerInViolation {employeeEnrolled := true, employerMadeReasonableEfforts := false} == true)

-- enrolled, no efforts (decide) (P01): duty not met
#guard (decide (employerInViolation {employeeEnrolled := true} = true))

-- enrolled, no efforts (anonymous) (P01): duty not met
#guard (employerInViolation (⟨true, false⟩ : Case) == true)

-- enrolled, no efforts (bare) (P01): duty not met
#guard (employerInViolation {employeeEnrolled := true})

-- enrolled, efforts made (P01): reasonable efforts satisfy the duty
#guard (employerInViolation {employeeEnrolled := true, employerMadeReasonableEfforts := true} == false)

-- enrolled, efforts made (anonymous) (P01): duty met
#guard (employerInViolation (⟨true, true⟩ : Case) == false)

-- not enrolled, no efforts (P01): no enrollment fact to protect
#guard (employerInViolation {employeeEnrolled := false, employerMadeReasonableEfforts := false} == false)

-- not enrolled, default (P01): no enrollment
#guard (employerInViolation {} == false)

-- not enrolled, efforts made (P01): no enrollment
#guard (employerInViolation {employerMadeReasonableEfforts := true} == false)

-- not enrolled, efforts (anonymous) (P01): no enrollment
#guard (employerInViolation (⟨false, true⟩ : Case) == false)

-- efforts flip (P01): efforts decide violation
#guard (employerInViolation {employeeEnrolled := true} != employerInViolation {employeeEnrolled := true, employerMadeReasonableEfforts := true})

-- enrollment flips (P01): duty only about an enrolled employee
#guard (employerInViolation {employeeEnrolled := true} != employerInViolation {})

end CaliforniaLaw.LAB.S1026
