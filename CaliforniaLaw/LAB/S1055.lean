/-!
# Labor Code § 1055

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** Every public utility corporation shall, upon request by any employee leaving its service, give to such employee a letter stating the period of service and the kind of service rendered to the public utility corporation by the employee.
-/

/-!
## Points a checker marked as unclear or missing

- The required contents of the letter (period and kind of service) are not modeled.
-/

namespace CaliforniaLaw.LAB.S1055

/-- Facts about one employee's departure (P01). -/
structure Case where
  /-- The employer is a public utility corporation (P01). -/
  employerIsPublicUtilityCorp : Bool := false
  /-- The employee is leaving the employer's service (P01). -/
  employeeLeavingService : Bool := false
  /-- The employee has requested the letter (P01). -/
  employeeRequested : Bool := false
  deriving DecidableEq, Repr

/-- Must the employer give the leaving employee a letter stating the period and kind of service rendered (P01)? Does NOT cover the letter's content details or penalties (see other sections). -/
/- P01: "Every public utility corporation shall, upon request by any employee leaving its service, give to such employee a letter stating the period of service and the kind of service rendered to the public utility corporation by the employee." -/
def mustGiveLetter (c : Case) : Bool :=
  c.employerIsPublicUtilityCorp && c.employeeLeavingService && c.employeeRequested

#guard mustGiveLetter { employerIsPublicUtilityCorp := true, employeeLeavingService := true, employeeRequested := true } == true
#guard mustGiveLetter { employerIsPublicUtilityCorp := true, employeeLeavingService := true } == false
#guard mustGiveLetter { employerIsPublicUtilityCorp := true, employeeRequested := true } == false
#guard mustGiveLetter { employeeLeavingService := true, employeeRequested := true } == false
#guard mustGiveLetter {} == false
#guard mustGiveLetter { employerIsPublicUtilityCorp := true } == false
#guard mustGiveLetter { employeeLeavingService := true } == false
#guard mustGiveLetter { employeeRequested := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- utility, leaving, requested (P01): all conditions
#guard (mustGiveLetter {employerIsPublicUtilityCorp := true, employeeLeavingService := true, employeeRequested := true} == true)

-- utility, leaving, no request (P01): only upon request
#guard (mustGiveLetter {employerIsPublicUtilityCorp := true, employeeLeavingService := true, employeeRequested := false} == false)

-- utility, not leaving, requested (P01): employee must be leaving
#guard (mustGiveLetter {employerIsPublicUtilityCorp := true, employeeLeavingService := false, employeeRequested := true} == false)

-- not utility, leaving, requested (P01): only public utility corporations
#guard (mustGiveLetter {employerIsPublicUtilityCorp := false, employeeLeavingService := true, employeeRequested := true} == false)

-- defaults (P01): no conditions
#guard (mustGiveLetter {} == false)

-- utility only (P01): not leaving, no request
#guard (mustGiveLetter {employerIsPublicUtilityCorp := true} == false)

-- leaving only (P01): not utility, no request
#guard (mustGiveLetter {employeeLeavingService := true} == false)

-- request only (P01): not utility, not leaving
#guard (mustGiveLetter {employeeRequested := true} == false)

-- all true, decide (P01): all conditions
#guard (decide (mustGiveLetter {employerIsPublicUtilityCorp := true, employeeLeavingService := true, employeeRequested := true} = true))

-- utility, request, not leaving, decide (P01): employee must be leaving service
#guard (decide (mustGiveLetter {employerIsPublicUtilityCorp := true, employeeRequested := true} = false))

-- non-utility leaving no request (P01): neither utility nor request
#guard (mustGiveLetter {employeeLeavingService := true, employeeRequested := false} == false)

-- utility leaving, decide no request (P01): request required
#guard (decide (mustGiveLetter {employerIsPublicUtilityCorp := true, employeeLeavingService := true} = false))

end CaliforniaLaw.LAB.S1055
