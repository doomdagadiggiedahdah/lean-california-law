/-!
# Labor Code § 231

Status: **passed**

## The law

Stats. 1971, Ch. 1279. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** Any employer who requires, as a condition of employment, that an employee have a driver’s license shall pay the cost of any physical examination of the employee which may be required for issuance of such license, except where the physical examination was taken prior to the time the employee applied for such employment with the employer.
-/

/-!
## Choices made where the text is open

- Exam taken on the same day the employee applied: whether it was "prior to the time" of the application is not settled by the words.
- Exams for renewal of a license held before the job: whether "required for issuance" includes renewal is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'prior to the time the employee applied' - an exam taken on the same day as the application is not addressed; the code leaves it to the examTakenBeforeApplying boolean.
-/

namespace CaliforniaLaw.LAB.S231

/-- One employee's situation under Labor Code 231 (driver's license physical exam). -/
structure Case where
  /-- The employer requires, as a condition of employment, that the employee have a driver's license (P01). -/
  licenseRequiredForJob : Bool := false
  /-- A physical examination is required for issuance of that license (P01). -/
  examRequiredForLicense : Bool := false
  /-- The physical examination was taken before the employee applied for the job with this employer (P01 exception). -/
  examTakenBeforeApplying : Bool := false
  /-- Cost of the required physical examination, in cents (P01). -/
  examCostCents : Nat := 0
  deriving DecidableEq, Repr

/-- Amount, in cents, the employer must pay for the employee's license physical examination (P01). It is 0 if the duty does not apply. It does not cover other license costs (fees, testing) or any remedy for non-payment. -/
/- "Any employer who requires, as a condition of employment, that an employee have a driver's license shall pay the cost of any physical examination of the employee which may be required for issuance of such license, except where the physical examination was taken prior to the time the employee applied for such employment with the employer." -/
def employerPaysExamCents (c : Case) : Nat :=
  if c.licenseRequiredForJob && c.examRequiredForLicense && !c.examTakenBeforeApplying then
    c.examCostCents
  else 0

#guard employerPaysExamCents { licenseRequiredForJob := true, examRequiredForLicense := true, examCostCents := 5000 } == 5000
#guard employerPaysExamCents { licenseRequiredForJob := true, examRequiredForLicense := true, examCostCents := 0 } == 0
#guard employerPaysExamCents { licenseRequiredForJob := true, examRequiredForLicense := true, examTakenBeforeApplying := true, examCostCents := 5000 } == 0
#guard employerPaysExamCents { licenseRequiredForJob := false, examRequiredForLicense := true, examCostCents := 5000 } == 0
#guard employerPaysExamCents { licenseRequiredForJob := true, examRequiredForLicense := false, examCostCents := 5000 } == 0
#guard employerPaysExamCents { examCostCents := 5000 } == 0
#guard employerPaysExamCents { licenseRequiredForJob := true, examRequiredForLicense := true, examCostCents := 1 } == 1
#guard employerPaysExamCents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- license required, exam required, taken after applying (P01): employer shall pay the cost of the exam
#guard (employerPaysExamCents {licenseRequiredForJob := true, examRequiredForLicense := true, examTakenBeforeApplying := false, examCostCents := 7500} == 7500)

-- exam taken before applying (P01): exception: exam taken prior to applying
#guard (employerPaysExamCents {licenseRequiredForJob := true, examRequiredForLicense := true, examTakenBeforeApplying := true, examCostCents := 7500} == 0)

-- license not a condition of employment (P01): duty only where employer requires a license
#guard (employerPaysExamCents {licenseRequiredForJob := false, examRequiredForLicense := true, examTakenBeforeApplying := false, examCostCents := 7500} == 0)

-- exam not required for license (P01): only an exam required for issuance of the license
#guard (employerPaysExamCents {licenseRequiredForJob := true, examRequiredForLicense := false, examTakenBeforeApplying := false, examCostCents := 7500} == 0)

-- exam cost zero (P01): cost of exam is zero
#guard (employerPaysExamCents {licenseRequiredForJob := true, examRequiredForLicense := true, examCostCents := 0} == 0)

-- exam cost one cent (P01): pays whole cost
#guard (employerPaysExamCents {licenseRequiredForJob := true, examRequiredForLicense := true, examCostCents := 1} == 1)

-- exam cost 250 dollars (P01): pays whole cost
#guard (employerPaysExamCents {licenseRequiredForJob := true, examRequiredForLicense := true, examCostCents := 25000} == 25000)

-- license not required and exam before applying (P01): no duty on either ground
#guard (employerPaysExamCents {licenseRequiredForJob := false, examRequiredForLicense := true, examTakenBeforeApplying := true, examCostCents := 5000} == 0)

-- nothing applies (P01): no license requirement, no exam requirement
#guard (employerPaysExamCents {examCostCents := 5000} == 0)

-- exam not required, taken after applying (P01): exam was not required for the license
#guard (employerPaysExamCents {licenseRequiredForJob := true, examRequiredForLicense := false, examTakenBeforeApplying := false, examCostCents := 12345} == 0)

-- large cost paid in full (P01): any physical exam cost
#guard (employerPaysExamCents {licenseRequiredForJob := true, examRequiredForLicense := true, examTakenBeforeApplying := false, examCostCents := 99999} == 99999)

-- exam required only, before applying (P01): no duty
#guard (employerPaysExamCents {licenseRequiredForJob := false, examRequiredForLicense := false, examTakenBeforeApplying := true, examCostCents := 4000} == 0)

end CaliforniaLaw.LAB.S231
