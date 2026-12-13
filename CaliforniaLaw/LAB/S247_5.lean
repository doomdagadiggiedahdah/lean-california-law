/-!
# Labor Code § 247.5

Status: **passed**

## The law

Stats. 2015, Ch. 67, Sec. 3 (AB 304, 2015-16 session). In force from 2015-07-13.

**P01** (a) An employer shall keep for at least three years records documenting the hours worked and paid sick days accrued and used by an employee, and shall allow the Labor Commissioner to access these records pursuant to the requirements set forth in Section 1174.

**P02** An employer shall make these records available to an employee in the same manner as described in Section 226.

**P03** If an employer does not maintain adequate records pursuant to this section, it shall be presumed that the employee is entitled to the maximum number of hours accruable under this article, unless the employer can show otherwise by clear and convincing evidence.

**P04** (b) Notwithstanding any other provision of this article, an employer
is not obligated to inquire into or record the purposes for which an employee uses paid leave or paid time off.
-/

/-!
## Choices made where the text is open

- P01: "at least three years" is read as 36 months; a record exactly 36 months old need no longer be kept (as the header states).
- P03: if the employer proves actual hours by clear and convincing evidence, that figure is used even if it is higher than the maximum accruable; the text does not say.
- P03: the maximum accruable hours is taken as given by the header, since it is defined outside this section.
- Employer proves by clear and convincing evidence a number above the maximum accruable: the words do not say whether the proven figure or the maximum controls.
-/

/-!
## Points a checker marked as unclear or missing

- record age is in whole months, and the duty ends at 36 months. 'At least three years' is met at exactly three years, so this is consistent, though day-level precision is lost.
- P02 (employee access per Section 226), Labor Commissioner access, and P04 (no duty to record purposes) have no decision function. The model can't express that a lack of purpose records cannot make records inadequate.
-/

namespace CaliforniaLaw.LAB.S247_5

/-- Facts about an employer's paid-sick-day records (LAB 247.5). -/
structure Case where
  /-- Age of the record in whole months since the work it documents (hours worked, sick days accrued or used) was done or the days were accrued or used (P01). The three-year duty is 36 months. -/
  recordAgeMonths : Nat := 0
  /-- The employer kept adequate records of hours worked and paid sick days accrued and used for the employee (P03). -/
  recordsAdequate : Bool := true
  /-- Hours of paid sick days accrued by the employee according to the adequate records (P01). Used only when recordsAdequate is true. -/
  recordedAccruedHours : Nat := 0
  /-- Maximum number of hours the employee could accrue under the article (taken as a given number; defined outside this section) (P03). -/
  maxAccruableHours : Nat := 0
  /-- The employer shows by clear and convincing evidence the employee's actual accrued hours; the number of hours so shown, or none (P03). -/
  provenAccruedHours : Option Nat := none
  deriving DecidableEq, Repr

/-- True if the employer must still keep this record: it is less than three years (36 months) old (P01). Does NOT cover access rights of the Labor Commissioner or employee. -/
-- (a) "An employer shall keep for at least three years records documenting the hours worked and paid sick days accrued and used by an employee"
def mustStillKeepRecord (c : Case) : Bool := decide (c.recordAgeMonths < 36)

/-- Hours of accrued paid sick days the employee is treated as entitled to: the recorded hours if records are adequate; otherwise the hours the employer proves by clear and convincing evidence, if any; otherwise the maximum accruable hours (P03). Does NOT cover hours used. -/
-- (a) "If an employer does not maintain adequate records pursuant to this section, it shall be presumed that the employee is entitled to the maximum number of hours accruable under this article, unless the employer can show otherwise by clear and convincing evidence."
def treatedAccruedHours (c : Case) : Nat :=
  if c.recordsAdequate then c.recordedAccruedHours
  else match c.provenAccruedHours with
    | some h => h
    | none => c.maxAccruableHours

#guard mustStillKeepRecord { recordAgeMonths := 0 } = true
#guard mustStillKeepRecord { recordAgeMonths := 35 } = true
#guard mustStillKeepRecord { recordAgeMonths := 36 } = false
#guard mustStillKeepRecord { recordAgeMonths := 37 } = false
#guard treatedAccruedHours { recordedAccruedHours := 12, maxAccruableHours := 40 } = 12
#guard treatedAccruedHours { recordsAdequate := false, recordedAccruedHours := 12, maxAccruableHours := 40 } = 40
#guard treatedAccruedHours { recordsAdequate := false, maxAccruableHours := 40, provenAccruedHours := some 10 } = 10
#guard treatedAccruedHours { recordsAdequate := false, maxAccruableHours := 40, provenAccruedHours := some 0 } = 0
#guard treatedAccruedHours { recordsAdequate := true, maxAccruableHours := 40, provenAccruedHours := some 10, recordedAccruedHours := 7 } = 7

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- new record (P01): must keep for at least three years
#guard (mustStillKeepRecord { recordAgeMonths := 0 } == true)

-- 35 months old (P01): under three years
#guard (mustStillKeepRecord { recordAgeMonths := 35 } == true)

-- 36 months old (P01): three years have been kept
#guard (mustStillKeepRecord { recordAgeMonths := 36 } == false)

-- 37 months old (P01): over three years
#guard (mustStillKeepRecord { recordAgeMonths := 37 } == false)

-- 10 years old (P01): well past three years
#guard (mustStillKeepRecord { recordAgeMonths := 120 } == false)

-- inadequate records, 10 months old (P01 P03): keeping duty runs regardless of adequacy
#guard (mustStillKeepRecord { recordAgeMonths := 10, recordsAdequate := false } == true)

-- adequate records (P01 P03): presumption only applies when records inadequate
#guard (treatedAccruedHours { recordsAdequate := true, recordedAccruedHours := 20, maxAccruableHours := 40 } == 20)

-- adequate records, zero accrued (P03): adequate records govern; no presumption
#guard (treatedAccruedHours { recordsAdequate := true, recordedAccruedHours := 0, maxAccruableHours := 40 } == 0)

-- adequate records plus proof (P03): no presumption to rebut; records govern
#guard (treatedAccruedHours { recordsAdequate := true, recordedAccruedHours := 20, maxAccruableHours := 40, provenAccruedHours := some 5 } == 20)

-- inadequate, no proof (P03): presumed entitled to maximum accruable
#guard (treatedAccruedHours { recordsAdequate := false, maxAccruableHours := 40, provenAccruedHours := none } == 40)

-- inadequate, recorded number ignored (P03): presumption of maximum when records inadequate
#guard (treatedAccruedHours { recordsAdequate := false, recordedAccruedHours := 30, maxAccruableHours := 48 } == 48)

-- inadequate, employer proves 12 (P03): employer rebuts by clear and convincing evidence
#guard (treatedAccruedHours { recordsAdequate := false, maxAccruableHours := 40, provenAccruedHours := some 12 } == 12)

-- inadequate, employer proves 0 (P03): rebuttal shows zero
#guard (treatedAccruedHours { recordsAdequate := false, maxAccruableHours := 40, provenAccruedHours := some 0 } == 0)

end CaliforniaLaw.LAB.S247_5
