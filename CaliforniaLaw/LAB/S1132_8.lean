/-!
# Labor Code § 1132.8

Status: **passed**

## The law

Stats. 1976, Ch. 1079. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** “Lockout” means any refusal by an employer to permit any group of five or more employees to work as a result of a dispute with such employees affecting wages, hours or other terms or conditions of employment of such employees.
-/

/-!
## Choices made where the text is open

- The group of "five or more employees" is read as the employees refused work. It is unclear whether the five must all be in the dispute or only be refused together. I use the refused count.
- Whether a partial refusal (for example reduced hours) is a "refusal to permit to work" is left to a court.
-/

/-!
## Points a checker marked as unclear or missing

- whether the dispute is with the same employees who are refused is folded into one Bool; no situation found where this changes the answer given the flag's meaning.
-/

namespace CaliforniaLaw.LAB.S1132_8

/-- An employer's refusal to let employees work. -/
structure Case where
  /-- The employer refuses to permit the employees to work (P01). -/
  employerRefusesWork : Bool := false
  /-- Number of employees the employer refuses to permit to work (P01). -/
  employeesRefused : Nat := 0
  /-- The refusal is a result of a dispute with those employees affecting wages, hours or other
  terms or conditions of employment (P01). -/
  resultOfEmploymentTermsDispute : Bool := false
  deriving DecidableEq, Repr

/-- Whether the situation is a "lockout" under the definition (P01). -/
-- "'Lockout' means any refusal by an employer to permit any group of five or more employees to work
-- as a result of a dispute with such employees affecting wages, hours or other terms or conditions
-- of employment of such employees." (P01)
def isLockout (c : Case) : Bool :=
  c.employerRefusesWork && decide (c.employeesRefused ≥ 5) && c.resultOfEmploymentTermsDispute

#guard isLockout { employerRefusesWork := true, employeesRefused := 5, resultOfEmploymentTermsDispute := true } == true
#guard isLockout { employerRefusesWork := true, employeesRefused := 4, resultOfEmploymentTermsDispute := true } == false
#guard isLockout { employerRefusesWork := true, employeesRefused := 6, resultOfEmploymentTermsDispute := true } == true
#guard isLockout { employerRefusesWork := true, employeesRefused := 100, resultOfEmploymentTermsDispute := false } == false
#guard isLockout { employerRefusesWork := false, employeesRefused := 10, resultOfEmploymentTermsDispute := true } == false
#guard isLockout { employerRefusesWork := true, employeesRefused := 0, resultOfEmploymentTermsDispute := true } == false
#guard isLockout {} == false
#guard isLockout { employerRefusesWork := true, employeesRefused := 1, resultOfEmploymentTermsDispute := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 5 employees, dispute (P01): five or more
#guard (isLockout {employerRefusesWork := true, employeesRefused := 5, resultOfEmploymentTermsDispute := true} == true)

-- 4 employees, dispute (P01): fewer than five
#guard (isLockout {employerRefusesWork := true, employeesRefused := 4, resultOfEmploymentTermsDispute := true} == false)

-- 6 employees, dispute (P01): over five
#guard (isLockout {employerRefusesWork := true, employeesRefused := 6, resultOfEmploymentTermsDispute := true} == true)

-- 100 employees, dispute (P01): five or more
#guard (isLockout {employerRefusesWork := true, employeesRefused := 100, resultOfEmploymentTermsDispute := true} == true)

-- 1 employee, dispute (P01): not a group of five
#guard (isLockout {employerRefusesWork := true, employeesRefused := 1, resultOfEmploymentTermsDispute := true} == false)

-- 0 employees (P01): no group
#guard (isLockout {employerRefusesWork := true, employeesRefused := 0, resultOfEmploymentTermsDispute := true} == false)

-- 5 employees, no dispute (P01): must result from a dispute over terms
#guard (isLockout {employerRefusesWork := true, employeesRefused := 5, resultOfEmploymentTermsDispute := false} == false)

-- 5 employees, no refusal (P01): requires a refusal to permit work
#guard (isLockout {employerRefusesWork := false, employeesRefused := 5, resultOfEmploymentTermsDispute := true} == false)

-- 4 employees, no dispute (P01): neither condition met
#guard (isLockout {employerRefusesWork := true, employeesRefused := 4, resultOfEmploymentTermsDispute := false} == false)

-- 50 employees, no refusal, no dispute (P01): no refusal
#guard (isLockout {employerRefusesWork := false, employeesRefused := 50, resultOfEmploymentTermsDispute := false} == false)

-- 50 employees, dispute (P01): five or more
#guard (isLockout {employerRefusesWork := true, employeesRefused := 50, resultOfEmploymentTermsDispute := true} == true)

-- 3 employees, dispute (P01): fewer than five
#guard (isLockout {employerRefusesWork := true, employeesRefused := 3, resultOfEmploymentTermsDispute := true} == false)

end CaliforniaLaw.LAB.S1132_8
