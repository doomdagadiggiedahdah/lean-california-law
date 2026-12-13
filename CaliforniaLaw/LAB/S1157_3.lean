/-!
# Labor Code § 1157.3

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** Employers shall maintain accurate and current payroll lists containing the names and addresses of all their employees, and shall make such lists available to the board upon request.
-/

/-!
## Choices made where the text is open

- "Accurate and current" is taken as: every employee is on the list with accurate name and address (addressAccurate covers "current"). An employer with no employees is treated as compliant.
- "Upon request": I treat availability as required only once the board has requested the list, with no time limit for the employer to respond.
- Header gap: no field records when the list was made available relative to the request, or whether it was kept current over time.
- An employer with no employees (empty list): whether it "maintains" a list containing all of them (vacuously true) or the duty presupposes employees.
-/

/-!
## Points a checker marked as unclear or missing

- The list must be 'current', which could also mean not listing former employees. The facts only describe current employees, so the code can't detect stale entries.
-/

namespace CaliforniaLaw.LAB.S1157_3

/-- One employee of the employer. -/
structure Employee where
  /-- The employee appears on the employer's payroll list (P01). -/
  onPayrollList : Bool := false
  /-- The name on the list is accurate (P01). -/
  nameAccurate : Bool := false
  /-- The address on the list is accurate and current (P01). -/
  addressAccurate : Bool := false
  deriving DecidableEq, Repr

/-- Facts about one employer (LAB 1157.3). -/
structure Case where
  /-- All of the employer's employees (P01). -/
  employees : List Employee := []
  /-- The board has requested the payroll list (P01). -/
  boardRequestedList : Bool := false
  /-- The employer made the list available to the board (P01). -/
  listMadeAvailable : Bool := false
  deriving DecidableEq, Repr

/-- True if the employer maintains an accurate and current payroll list containing the names and addresses of all its employees (P01). Does NOT cover availability to the board. -/
/- "Employers shall maintain accurate and current payroll lists containing the names and addresses
   of all their employees" -- every employee must be listed with accurate name and address. -/
def maintainsRequiredList (c : Case) : Bool :=
  c.employees.all (fun e => e.onPayrollList && e.nameAccurate && e.addressAccurate)

/-- True if the employer is in compliance with the whole section: maintains the list, and, if the board has requested it, has made it available (P01). -/
/- "... and shall make such lists available to the board upon request." -/
def complies (c : Case) : Bool :=
  maintainsRequiredList c && (!c.boardRequestedList || c.listMadeAvailable)

def goodEmp : Employee := { onPayrollList := true, nameAccurate := true, addressAccurate := true }

#guard maintainsRequiredList {} == true
#guard maintainsRequiredList { employees := [goodEmp, goodEmp] } == true
#guard maintainsRequiredList { employees := [goodEmp, { goodEmp with onPayrollList := false }] } == false
#guard maintainsRequiredList { employees := [goodEmp, { goodEmp with nameAccurate := false }] } == false
#guard maintainsRequiredList { employees := [{ goodEmp with addressAccurate := false }] } == false
#guard complies { employees := [goodEmp] } == true
#guard complies { employees := [goodEmp], boardRequestedList := true } == false
#guard complies { employees := [goodEmp], boardRequestedList := true, listMadeAvailable := true } == true
#guard complies { employees := [{ goodEmp with onPayrollList := false }], boardRequestedList := true, listMadeAvailable := true } == false
#guard complies { employees := [goodEmp], listMadeAvailable := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one employee fully listed (P01): listed with accurate name and current address
#guard (maintainsRequiredList { employees := [⟨true, true, true⟩] } == true)

-- two employees fully listed (P01): all employees listed accurately
#guard (maintainsRequiredList { employees := [⟨true, true, true⟩, ⟨true, true, true⟩] } == true)

-- one employee missing from list (P01): list must contain all employees
#guard (maintainsRequiredList { employees := [⟨true, true, true⟩, ⟨false, true, true⟩] } == false)

-- inaccurate name (P01): list must be accurate
#guard (maintainsRequiredList { employees := [⟨true, true, true⟩, ⟨true, false, true⟩] } == false)

-- stale address (P01): list must be accurate and current
#guard (maintainsRequiredList { employees := [⟨true, true, false⟩] } == false)

-- maintains regardless of unmet board request (P01): maintenance does not cover availability
#guard (maintainsRequiredList { employees := [⟨true, true, true⟩], boardRequestedList := true, listMadeAvailable := false } == true)

-- complies: good list, no request (P01): list maintained, no request
#guard (complies { employees := [⟨true, true, true⟩] } == true)

-- complies: good list, request not met (P01): must make list available on request
#guard (complies { employees := [⟨true, true, true⟩], boardRequestedList := true, listMadeAvailable := false } == false)

-- complies: good list, request met (P01): maintained and made available
#guard (complies { employees := [⟨true, true, true⟩], boardRequestedList := true, listMadeAvailable := true } == true)

-- complies: bad list, request met (P01): list not accurate
#guard (complies { employees := [⟨true, false, true⟩], boardRequestedList := true, listMadeAvailable := true } == false)

-- complies: good list, given without request (P01): maintained; no request
#guard (complies { employees := [⟨true, true, true⟩], listMadeAvailable := true } == true)

-- complies: missing employee, no request (P01): list must contain all employees
#guard (complies { employees := [⟨false, false, false⟩, ⟨true, true, true⟩] } == false)

end CaliforniaLaw.LAB.S1157_3
