/-!
# Labor Code § 1021

Status: **passed**

## The law

Stats. 2003, Ch. 329, Sec. 6 (AB 276, 2003-04 session). In force from 2004-01-01.

**P01** Any person who does not hold a valid state contractor’s license issued pursuant to Chapter 9 (commencing with Section 7000) of Division 3 of the Business and Professions Code, and who employs any worker to perform services for which a license is required, shall be subject to a civil penalty in the amount of two hundred dollars ($200) per employee for each day of employment.

**P02** The civil penalties provided for by this section are in addition to any other penalty provided by law.
-/

/-!
## Choices made where the text is open

- P01 "per employee for each day of employment": I count each licensed-requiring employee's days and multiply by $200. Whether a partial day or several shifts in a day count once is left to the caller's day count.
- P01 "any worker to perform services for which a license is required": applied per employee (an employee whose services need no license adds nothing). Could be read as triggering the penalty for all employees once any worker needs a license.
-/

/-!
## Points a checker marked as unclear or missing

- 'per employee' could count every employee once any worker does licensed work. The code counts only employees doing licensed work, which is the closer reading of 'employs any worker to perform services for which a license is required'.
-/

namespace CaliforniaLaw.LAB.S1021

/-- One employee's employment by the person (P01). -/
structure Employment where
  /-- Number of days this employee was employed (P01). -/
  days : Nat := 0
  /-- The services performed require a contractor's license (P01). -/
  licenseRequired : Bool := true
  deriving DecidableEq, Repr

/-- Facts about a person who employs workers (P01). -/
structure Case where
  /-- The employer holds a valid state contractor's license under B&P Division 3, Chapter 9 (P01). -/
  holdsValidLicense : Bool := false
  /-- The employees, one entry per employee (P01). -/
  employees : List Employment := []
  deriving DecidableEq, Repr

-- Total employee-days for employees whose services require a license.
def licensedDays : List Employment → Nat
  | [] => 0
  | e :: es => (if e.licenseRequired then e.days else 0) + licensedDays es

/-- Civil penalty in cents under this section: $200 (20000 cents) per employee for each day of employment. Does not cover other penalties provided by law (P02). -/
-- P01: "Any person who does not hold a valid state contractor's license ..., and who
-- employs any worker to perform services for which a license is required, shall be subject
-- to a civil penalty in the amount of two hundred dollars ($200) per employee for each day
-- of employment."
def civilPenaltyCents (c : Case) : Nat :=
  if c.holdsValidLicense then 0 else 20000 * licensedDays c.employees

#guard civilPenaltyCents { holdsValidLicense := true, employees := [({ days := 3 } : Employment)] } == 0
#guard civilPenaltyCents {} == 0
#guard civilPenaltyCents { employees := [({ days := 1 } : Employment)] } == 20000
#guard civilPenaltyCents { employees := [({ days := 3 } : Employment), ({ days := 2 } : Employment)] } == 100000
#guard civilPenaltyCents { employees := [({ days := 3, licenseRequired := false } : Employment)] } == 0
#guard civilPenaltyCents { employees := [({ days := 3 } : Employment), ({ days := 4, licenseRequired := false } : Employment)] } == 60000
#guard civilPenaltyCents { employees := [({ days := 0 } : Employment)] } == 0
#guard civilPenaltyCents { employees := [({ days := 2 } : Employment), ({ days := 1 } : Employment), ({ days := 1 } : Employment)] } == 80000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one employee one day (P01): $200 x 1 x 1
#guard (civilPenaltyCents {employees := [{days := 1}]} == 20000)

-- one employee three days (P01): $200 x 3 = $600
#guard (civilPenaltyCents {employees := [{days := 3}]} == 60000)

-- two employees (P01): $200 x (2+5) = $1,400
#guard (civilPenaltyCents {employees := [{days := 2}, {days := 5}]} == 140000)

-- licensed employer (P01): applies only to persons without license
#guard (civilPenaltyCents {holdsValidLicense := true, employees := [{days := 10}]} == 0)

-- no employees (P01): no one employed
#guard (civilPenaltyCents {employees := []} == 0)

-- zero days (P01): no day of employment
#guard (civilPenaltyCents {employees := [{days := 0}]} == 0)

-- license not required (P01): services must require license
#guard (civilPenaltyCents {employees := [{days := 4, licenseRequired := false}]} == 0)

-- mixed license required (P01): only licensed-work employee counts: $200 x 3
#guard (civilPenaltyCents {employees := [{days := 4, licenseRequired := false}, {days := 3}]} == 60000)

-- licensed employer mixed (P01): licensed
#guard (civilPenaltyCents {holdsValidLicense := true, employees := [{days := 4, licenseRequired := false}, {days := 3}]} == 0)

-- three employees (P01): $200 x 3 employees x 1 day
#guard (civilPenaltyCents {employees := [{days := 1}, {days := 1}, {days := 1}]} == 60000)

-- thirty days (P01): $200 x 30 = $6,000
#guard (civilPenaltyCents {employees := [{days := 30}]} == 600000)

-- two employees long (P01): $200 x 25 = $5,000
#guard (civilPenaltyCents {employees := [{days := 10}, {days := 15}]} == 500000)

end CaliforniaLaw.LAB.S1021
