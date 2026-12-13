/-!
# Labor Code § 1052

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** Any person who knowingly causes, suffers, or permits an agent, superintendent, manager, or employee in his employ to commit a violation of sections 1050 and 1051, or who fails to take all reasonable steps within his power to prevent such violation is guilty of a misdemeanor.
-/

/-!
## Choices made where the text is open

- "a violation of sections 1050 and 1051" - read as a violation of either section (a violation of both at once is not required).
- Whether the second limb ("fails to take all reasonable steps ... to prevent such violation") needs an actual violation by an employee, or also covers a failure to prevent a violation that did not occur, is read as needing an actual violation.
- The "or" between the two limbs is read as either being enough.
- "Employee in his employ": a violation by someone outside the person's employ is not covered.
- The date this section came into force is not exact (1937-1939); nothing in the rule depends on it.
- Whether failing to take all reasonable steps to prevent a violation is a misdemeanor when no violation was actually committed by the agent or employee.
-/

/-!
## Points a checker marked as unclear or missing

- 'a violation of sections 1050 and 1051' is read as a violation of either section; a fair reading.
- the code requires an actual violation for the failure-to-prevent limb too ('such violation'); a fair reading.
-/

namespace CaliforniaLaw.LAB.S1052

/-- Facts about an employer's liability for an employee's violation (LAB 1052). -/
structure Case where
  /-- An agent, superintendent, manager or employee in the person's employ committed a violation of Labor Code Section 1050 or 1051 (P01). One yes/no, decided under those sections. -/
  employeeCommittedViolation : Bool := false
  /-- The person knowingly caused, suffered or permitted that violation (P01). -/
  knowinglyCausedOrPermitted : Bool := false
  /-- The person failed to take all reasonable steps within their power to prevent the violation (P01). One yes/no for a court. -/
  failedReasonableSteps : Bool := false
  deriving DecidableEq, Repr

/-- True if the person is guilty of a misdemeanor under this section (P01). Does NOT cover the employee's own liability or the penalty. -/
-- "Any person who knowingly causes, suffers, or permits an agent, superintendent, manager, or
-- employee in his employ to commit a violation of sections 1050 and 1051, or who fails to take
-- all reasonable steps within his power to prevent such violation is guilty of a misdemeanor."
-- "Sections 1050 and 1051" is read as either section. Both limbs refer to "such violation", so a
-- violation by the employee is needed for either limb.
def guiltyOfMisdemeanor (c : Case) : Bool :=
  c.employeeCommittedViolation && (c.knowinglyCausedOrPermitted || c.failedReasonableSteps)

#guard guiltyOfMisdemeanor {} = false
#guard guiltyOfMisdemeanor { employeeCommittedViolation := true } = false
#guard guiltyOfMisdemeanor { employeeCommittedViolation := true, knowinglyCausedOrPermitted := true } = true
#guard guiltyOfMisdemeanor { employeeCommittedViolation := true, failedReasonableSteps := true } = true
#guard guiltyOfMisdemeanor { employeeCommittedViolation := true, knowinglyCausedOrPermitted := true, failedReasonableSteps := true } = true
#guard guiltyOfMisdemeanor { knowinglyCausedOrPermitted := true } = false
#guard guiltyOfMisdemeanor { failedReasonableSteps := true } = false
#guard guiltyOfMisdemeanor { knowinglyCausedOrPermitted := true, failedReasonableSteps := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violation knowingly permitted (P01): knowingly causes, suffers or permits
#guard (guiltyOfMisdemeanor {employeeCommittedViolation := true, knowinglyCausedOrPermitted := true} == true)

-- violation, failed reasonable steps (P01): fails to take all reasonable steps
#guard (guiltyOfMisdemeanor {employeeCommittedViolation := true, failedReasonableSteps := true} == true)

-- violation, both (P01): either suffices
#guard (guiltyOfMisdemeanor {employeeCommittedViolation := true, knowinglyCausedOrPermitted := true, failedReasonableSteps := true} == true)

-- violation, neither (P01): employee violation alone does not make employer guilty
#guard (guiltyOfMisdemeanor {employeeCommittedViolation := true, knowinglyCausedOrPermitted := false, failedReasonableSteps := false} == false)

-- nothing (P01): no violation, no fault
#guard (guiltyOfMisdemeanor {} == false)

-- no violation, knowingly only (P01): knowingly causing requires an employee to commit a violation
#guard (guiltyOfMisdemeanor {employeeCommittedViolation := false, knowinglyCausedOrPermitted := true, failedReasonableSteps := false} == false)

-- violation knowingly permitted, explicit false steps (P01): first branch suffices
#guard (guiltyOfMisdemeanor {employeeCommittedViolation := true, knowinglyCausedOrPermitted := true, failedReasonableSteps := false} == true)

-- violation failed steps, explicit not knowing (P01): second branch suffices without knowledge
#guard (guiltyOfMisdemeanor {employeeCommittedViolation := true, knowinglyCausedOrPermitted := false, failedReasonableSteps := true} == true)

-- violation only, defaults (P01): no knowing conduct and no failure to take steps
#guard (guiltyOfMisdemeanor {employeeCommittedViolation := true} == false)

-- all false explicit (P01): nothing
#guard (guiltyOfMisdemeanor {employeeCommittedViolation := false, knowinglyCausedOrPermitted := false, failedReasonableSteps := false} == false)

-- knowing via decide (P01): knowingly permits violation
#guard (decide (guiltyOfMisdemeanor {employeeCommittedViolation := true, knowinglyCausedOrPermitted := true} = true))

-- neither via decide (P01): employer took steps and did not know
#guard (decide (guiltyOfMisdemeanor {employeeCommittedViolation := true} = false))

end CaliforniaLaw.LAB.S1052
