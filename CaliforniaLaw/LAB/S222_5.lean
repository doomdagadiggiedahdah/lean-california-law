/-!
# Labor Code § 222.5

Status: **passed**

## The law

Stats. 1957, Ch. 1113. In force from between 1957-01-01 and 1959-01-01 (exact day not in files).

**P01** No person shall withhold or deduct from the compensation of any employee, or require any prospective employee or applicant for employment to pay, any fee for, or cost of, any pre-employment medical or physical examination taken as a condition of employment, nor shall any person withhold or deduct from the compensation of any employee, or require any employee to pay any fee for, or costs of, medical or physical examinations required by any law or regulation of federal, state or local governments or agencies thereof.
-/

/-!
## Choices made where the text is open

- "required by any law or regulation": I read it as any federal, state or local law, regardless of who is subject to it; no further test is modelled.
- Whether an applicant (not yet an employee) may be made to pay for a government-required exam that is not a pre-employment condition exam: the text names only employees for that limb, so I treat it as allowed.
-/

namespace CaliforniaLaw.LAB.S222_5

/-- Who is being asked to bear the cost of a medical or physical examination (P01). -/
inductive Payer where
  /-- A current employee (compensation could be withheld or deducted). -/
  | employee
  /-- A prospective employee or applicant for employment. -/
  | applicant
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- The facts of one examination cost. -/
structure Case where
  /-- Who the cost is shifted to (P01). -/
  payer : Payer := Payer.employee
  /-- True if the exam is a pre-employment medical or physical exam taken as a condition of employment (P01). Independent of examRequiredByGovernmentLaw: both can be true for one exam. -/
  examIsPreEmploymentConditionOfEmployment : Bool := false
  /-- True if the exam is required by a federal, state or local law or regulation (or agency thereof) (P01). Independent of the other flag: both can be true for one exam. -/
  examRequiredByGovernmentLaw : Bool := false
  /-- Fee or cost of the exam, in cents (P01). -/
  examCostCents : Nat := 0
  deriving DecidableEq, Repr

/- "No person shall withhold or deduct from the compensation of any employee, or require any
   prospective employee or applicant for employment to pay, any fee for, or cost of, any
   pre-employment medical or physical examination taken as a condition of employment, nor shall any
   person withhold or deduct from the compensation of any employee, or require any employee to pay
   any fee for, or costs of, medical or physical examinations required by any law or regulation of
   federal, state or local governments or agencies thereof."
   Reading: first limb covers employees and applicants (pre-employment exams); second limb covers
   employees only (government-required exams). -/
/-- Amount in cents of the exam fee or cost that a person may NOT withhold, deduct from compensation, or require to be paid (P01): the full `examCostCents` if (the payer is an employee or applicant and the exam is a pre-employment condition-of-employment exam) OR (the payer is an employee and the exam is required by government law); 0 otherwise (including an applicant paying for a government-required exam that is not also a pre-employment condition exam). Does not cover penalties or other remedies. -/
def prohibitedChargeCents (c : Case) : Nat :=
  let isEmp := c.payer == Payer.employee
  let isApp := c.payer == Payer.applicant
  if ((isEmp || isApp) && c.examIsPreEmploymentConditionOfEmployment)
      || (isEmp && c.examRequiredByGovernmentLaw)
  then c.examCostCents else 0

#guard prohibitedChargeCents ({ examCostCents := 5000 } : Case) == 0
#guard prohibitedChargeCents ({ examCostCents := 5000, examIsPreEmploymentConditionOfEmployment := true } : Case) == 5000
#guard prohibitedChargeCents ({ payer := Payer.applicant, examCostCents := 5000, examIsPreEmploymentConditionOfEmployment := true } : Case) == 5000
#guard prohibitedChargeCents ({ payer := Payer.applicant, examCostCents := 5000, examRequiredByGovernmentLaw := true } : Case) == 0
#guard prohibitedChargeCents ({ payer := Payer.employee, examCostCents := 5000, examRequiredByGovernmentLaw := true } : Case) == 5000
#guard prohibitedChargeCents ({ payer := Payer.other, examCostCents := 5000, examIsPreEmploymentConditionOfEmployment := true, examRequiredByGovernmentLaw := true } : Case) == 0
#guard prohibitedChargeCents ({ payer := Payer.applicant, examCostCents := 5000, examIsPreEmploymentConditionOfEmployment := true, examRequiredByGovernmentLaw := true } : Case) == 5000
#guard prohibitedChargeCents ({ payer := Payer.employee, examCostCents := 0, examRequiredByGovernmentLaw := true } : Case) == 0
#guard prohibitedChargeCents ({ payer := Payer.employee, examCostCents := 1, examRequiredByGovernmentLaw := true } : Case) == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employee, pre-employment exam (P01): no withholding from employee compensation for pre-employment exam
#guard (prohibitedChargeCents {payer := Payer.employee, examIsPreEmploymentConditionOfEmployment := true, examCostCents := 20000} == 20000)

-- applicant, pre-employment exam (P01): cannot require applicant to pay
#guard (prohibitedChargeCents {payer := Payer.applicant, examIsPreEmploymentConditionOfEmployment := true, examCostCents := 20000} == 20000)

-- other, pre-employment exam (P01): section covers employees and applicants only
#guard (prohibitedChargeCents {payer := Payer.other, examIsPreEmploymentConditionOfEmployment := true, examCostCents := 20000} == 0)

-- employee, government exam (P01): cannot require employee to pay for legally required exam
#guard (prohibitedChargeCents {payer := Payer.employee, examRequiredByGovernmentLaw := true, examCostCents := 20000} == 20000)

-- applicant, government exam only (P01): second clause names employees only
#guard (prohibitedChargeCents {payer := Payer.applicant, examRequiredByGovernmentLaw := true, examCostCents := 20000} == 0)

-- other, government exam (P01): not covered
#guard (prohibitedChargeCents {payer := Payer.other, examRequiredByGovernmentLaw := true, examCostCents := 20000} == 0)

-- employee, neither exam type (P01): exam type not covered
#guard (prohibitedChargeCents {payer := Payer.employee, examCostCents := 20000} == 0)

-- applicant, neither exam type (P01): exam type not covered
#guard (prohibitedChargeCents {payer := Payer.applicant, examCostCents := 20000} == 0)

-- applicant, both types (P01): pre-employment clause covers applicant
#guard (prohibitedChargeCents {payer := Payer.applicant, examIsPreEmploymentConditionOfEmployment := true, examRequiredByGovernmentLaw := true, examCostCents := 20000} == 20000)

-- employee, both types (P01): both clauses cover employee
#guard (prohibitedChargeCents {payer := Payer.employee, examIsPreEmploymentConditionOfEmployment := true, examRequiredByGovernmentLaw := true, examCostCents := 20000} == 20000)

-- other, both types (P01): not employee or applicant
#guard (prohibitedChargeCents {payer := Payer.other, examIsPreEmploymentConditionOfEmployment := true, examRequiredByGovernmentLaw := true, examCostCents := 20000} == 0)

-- employee, zero cost (P01): nothing to charge
#guard (prohibitedChargeCents {payer := Payer.employee, examIsPreEmploymentConditionOfEmployment := true, examCostCents := 0} == 0)

-- employee, government exam 1 cent (P01): full cost prohibited
#guard (prohibitedChargeCents {payer := Payer.employee, examRequiredByGovernmentLaw := true, examCostCents := 1} == 1)

end CaliforniaLaw.LAB.S222_5
