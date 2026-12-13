/-!
# Labor Code § 1421

Status: **passed**

## The law

Stats. 2019, Ch. 24, Sec. 27 (SB 83, 2019-20 session). In force from 2019-06-27.

**P01** Every employer shall keep accurate records for three years, showing all of the following:

**P02** (a) The names and addresses of all employees engaged in rendering actual services for any business of the employer.

**P03** (b) The hours worked daily by each employee, including the times the employee begins and ends each work period.

**P04** (c) The wage and wage rate paid each payroll period.

**P05** (d) The age of all minor employees.

**P06** (e) Any other conditions of employment.

**P07** (f) The names, addresses,
periods of work, and compensation paid to all other covered workers.
-/

/-!
## Choices made where the text is open

- The three years are not said to run from any date; the header fixes recordDate as the start, and the rule uses it.
- (c) wage records and (e) "any other conditions of employment" are read as applying to employees only; (c) could be read to reach other covered workers too (though (f) covers their pay).
- (b) hours records say "each employee" without the "actual services" qualifier of (a); both are treated as any employee.
- (d) minor age record is required only for a person who is both an employee and a minor.
- keepUntil with a 29 February record date gives 29 February in a non-leap year; the section does not say how to handle that.
- Who counts as an "other covered worker" is not defined here; treated as any non-employee covered worker.
- Whether the wage and wage rate record (P04) is required for a person who is not an employee.
- Whether "other conditions of employment" (P06) applies to a non-employee.
- keepUntil for a record dated February 29.
-/

/-!
## Points a checker marked as unclear or missing

- The three-year retention is counted from recordDate. The statute does not give a start point. A Feb 29 recordDate gives a non-existent date.
- P04 (wages) and P06 (other conditions) are read as employee-only. The text does not name whose wages or conditions are meant, so this is a fair reading.
- personIsEmployee is defined as 'an employee actually rendering services'. That qualifier comes from P02 only. P03 ('each employee') and P04/P06 are not limited this way, so an employee not rendering actual services cannot be expressed as needing hours or wage records.
- Accuracy of the records (P01) is not modeled.
-/

namespace CaliforniaLaw.LAB.S1421

/-- Calendar date. -/
structure Date where
  year : Nat := 2000
  month : Nat := 1
  day : Nat := 1
  deriving DecidableEq, Repr

/-- The kind of record (P02-P07). -/
inductive RecordKind where
  /-- Names and addresses of employees doing actual services for the employer's business (P02). -/
  | employeeNameAddress
  /-- Hours worked daily by each employee, with start and end times of each work period (P03). -/
  | hoursWorked
  /-- Wage and wage rate paid each payroll period (P04). -/
  | wageAndRate
  /-- Age of a minor employee (P05). -/
  | minorAge
  /-- Any other conditions of employment (P06). -/
  | otherConditions
  /-- Names, addresses, periods of work and compensation of other covered workers (P07). -/
  | otherCoveredWorker
  deriving DecidableEq, Repr

/-- Facts about one kind of record of one employer. -/
structure Case where
  /-- Which kind of record is asked about (P02-P07). -/
  kind : RecordKind := RecordKind.hoursWorked
  /-- For the minor-age record: the person is a minor employee (P05). -/
  personIsMinor : Bool := false
  /-- For employee records: the person is an employee actually rendering services for the
      employer's business (P02). For other-covered-worker records: false means a
      covered worker who is not an employee (P07). -/
  personIsEmployee : Bool := true
  /-- Date the record was made (the retention period is counted from it; the section does
      not say from when, so this reading is fixed here) (P01). -/
  recordDate : Date := {}
  deriving DecidableEq, Repr

/-- True if the employer must keep this kind of record for this person (P01-P07).
    For minorAge, only for minors; otherCoveredWorker applies to non-employee covered
    workers. It does not cover the accuracy of the record's content. -/
-- "Every employer shall keep accurate records for three years, showing all of the
-- following: (a) The names and addresses of all employees engaged in rendering actual
-- services for any business of the employer. (b) The hours worked daily by each
-- employee, including the times the employee begins and ends each work period. (c) The
-- wage and wage rate paid each payroll period. (d) The age of all minor employees.
-- (e) Any other conditions of employment. (f) The names, addresses, periods of work,
-- and compensation paid to all other covered workers."
-- Reading: (c) and (e) are taken to concern employees. (f) concerns non-employees.
def recordRequired (c : Case) : Bool :=
  match c.kind with
  | RecordKind.employeeNameAddress => c.personIsEmployee
  | RecordKind.hoursWorked => c.personIsEmployee
  | RecordKind.wageAndRate => c.personIsEmployee
  | RecordKind.minorAge => c.personIsEmployee && c.personIsMinor
  | RecordKind.otherConditions => c.personIsEmployee
  | RecordKind.otherCoveredWorker => !c.personIsEmployee

/-- The date through which the record must be kept: the same month and day, three years
    after recordDate (P01). Does not say what happens after that. -/
-- "Every employer shall keep accurate records for three years"
def keepUntil (c : Case) : Date :=
  { c.recordDate with year := c.recordDate.year + 3 }

#guard recordRequired { kind := RecordKind.hoursWorked } = true
#guard recordRequired { kind := RecordKind.hoursWorked, personIsEmployee := false } = false
#guard recordRequired { kind := RecordKind.minorAge, personIsMinor := true } = true
#guard recordRequired { kind := RecordKind.minorAge, personIsMinor := false } = false
#guard recordRequired { kind := RecordKind.otherCoveredWorker, personIsEmployee := false } = true
#guard recordRequired { kind := RecordKind.otherCoveredWorker, personIsEmployee := true } = false
#guard recordRequired { kind := RecordKind.wageAndRate } = true
#guard recordRequired { kind := RecordKind.employeeNameAddress, personIsEmployee := false } = false
#guard recordRequired { kind := RecordKind.otherConditions } = true
#guard keepUntil { recordDate := { year := 2024, month := 5, day := 17 } } = ({ year := 2027, month := 5, day := 17 } : Date)
#guard keepUntil { recordDate := { year := 2023, month := 12, day := 31 } } = ({ year := 2026, month := 12, day := 31 } : Date)

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employee name and address (P02): (a)
#guard (recordRequired {kind := RecordKind.employeeNameAddress, personIsEmployee := true} == true)

-- name and address of non-employee as employee record (P02): (a) covers employees only
#guard (recordRequired {kind := RecordKind.employeeNameAddress, personIsEmployee := false} == false)

-- hours worked by employee (P03): (b)
#guard (recordRequired {kind := RecordKind.hoursWorked, personIsEmployee := true} == true)

-- hours worked by non-employee (P03): (b) covers each employee
#guard (recordRequired {kind := RecordKind.hoursWorked, personIsEmployee := false} == false)

-- wage and rate of employee (P04): (c)
#guard (recordRequired {kind := RecordKind.wageAndRate, personIsEmployee := true} == true)

-- age of minor employee (P05): (d)
#guard (recordRequired {kind := RecordKind.minorAge, personIsMinor := true, personIsEmployee := true} == true)

-- age of adult employee (P05): (d) only minors
#guard (recordRequired {kind := RecordKind.minorAge, personIsMinor := false, personIsEmployee := true} == false)

-- age of minor non-employee (P05): (d) minor employees
#guard (recordRequired {kind := RecordKind.minorAge, personIsMinor := true, personIsEmployee := false} == false)

-- other conditions of employment (P06): (e)
#guard (recordRequired {kind := RecordKind.otherConditions, personIsEmployee := true} == true)

-- other covered worker who is not employee (P07): (f)
#guard (recordRequired {kind := RecordKind.otherCoveredWorker, personIsEmployee := false} == true)

-- other-covered-worker record for an employee (P07): (f) covers other covered workers
#guard (recordRequired {kind := RecordKind.otherCoveredWorker, personIsEmployee := true} == false)

-- keep three years (P01): three years
#guard (keepUntil {recordDate := {year := 2020, month := 5, day := 15}} == ({year := 2023, month := 5, day := 15} : Date))

-- keep three years from year end (P01): three years
#guard (keepUntil {recordDate := {year := 2023, month := 12, day := 31}} == ({year := 2026, month := 12, day := 31} : Date))

-- keep three years, minor age record (P01 P05): same period for every record
#guard (keepUntil {kind := RecordKind.minorAge, personIsMinor := true, recordDate := {year := 2024, month := 1, day := 1}} == ({year := 2027, month := 1, day := 1} : Date))

end CaliforniaLaw.LAB.S1421
