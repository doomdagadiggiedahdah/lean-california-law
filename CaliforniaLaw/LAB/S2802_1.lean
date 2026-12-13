/-!
# Labor Code § 2802.1

Status: **passed**

## The law

Stats. 2020, Ch. 351, Sec. 2 (AB 2588, 2019-20 session). In force from 2021-01-01.

**P01** (a) (1) Section 2802 applies to any expense or cost of any employer-provided or employer-required educational program or training for an employee providing direct patient care or an applicant for direct patient care employment.

**P02** Those expenses or costs shall constitute a necessary expenditure or loss incurred by the employee in direct consequence of the discharge
of the employee’s duties, as that phrase is used in Section 2802.

**P03** (2) For purposes of this section, “employer-provided or employer-required educational program or training” includes, but is not limited to, residencies, orientations, or competency validations necessary for direct patient care employment. “Employer-provided or employer-required educational program or training” does not include either of the following:

**P04** (A) Requirements for a
license, registration, or certification necessary to legally practice in a specific employee classification to provide direct patient care.

**P05** (B) Education or training that is voluntarily undertaken by the employee or applicant solely at their discretion.

**P06** (b) An employer, or any person acting on behalf of the employer, shall not retaliate against an applicant for employment or employee for refusing to enter into a contract or agreement that violates subdivision (a).

**P07** (c) This section shall only apply to applicants for employment and employees providing direct patient care for an
employer for a “general acute care hospital,” as defined in subdivision (a) of Section 1250 of the Health and Safety Code.

**P08** (d) In addition to injunctive relief and any other remedies available, a court shall award, in any action brought pursuant to this section, a prevailing plaintiff reasonable attorney’s fees and costs.

**P09** (e) This section is declaratory of and clarifies existing law with
respect to employer-required training for employees.
-/

/-!
## Choices made where the text is open

- Applicants: P02 says the costs are "incurred by the employee", but P01 covers applicants too. I reimburse applicants the same as employees.
- The section says reimbursement for "any expense or cost" with no cap and no proration. I return the full cost.
- If a training is both employer-required and "voluntarily undertaken", the text does not say which wins. I let the voluntary exclusion win; in practice "voluntary solely at their discretion" should not co-occur with "required".
- Whether a given cost is "necessary for direct patient care employment" (needed for the residency, orientation or competency validation examples) is not tested separately; the header gives a single providedOrRequiredByEmployer input.
-/

namespace CaliforniaLaw.LAB.S2802_1

/-- Who the worker is (P01, P07). -/
inductive Worker where
  /-- An employee providing direct patient care. -/
  | employeeDirectCare
  /-- An applicant for direct patient care employment. -/
  | applicantDirectCare
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one educational program or training cost (LAB 2802.1). -/
structure Case where
  /-- Who incurred the cost. -/
  worker : Worker := Worker.employeeDirectCare
  /-- True if the employer is a general acute care hospital as defined in Health and Safety Code 1250(a) (P07); one yes/no field because that definition is elsewhere. -/
  employerIsGeneralAcuteCareHospital : Bool := true
  /-- True if the program or training is provided or required by the employer (residencies, orientations, competency validations necessary for direct patient care employment count) (P01, P03). -/
  providedOrRequiredByEmployer : Bool := true
  /-- True if it is a requirement for a license, registration, or certification necessary to legally practice in the employee classification (P04). -/
  isLicenseRequirement : Bool := false
  /-- True if the education or training was voluntarily undertaken solely at the worker's discretion (P05). -/
  voluntarySolelyAtDiscretion : Bool := false
  /-- Cost of the program or training, in cents (P01). -/
  costCents : Nat := 0
  deriving DecidableEq, Repr

/-- Amount, in cents, treated as a necessary expenditure under Section 2802 that the employer must reimburse; 0 if not covered. Does not cover interest, attorney's fees, or retaliation. -/
-- P01: "Section 2802 applies to any expense or cost of any employer-provided or employer-required
-- educational program or training for an employee providing direct patient care or an applicant for
-- direct patient care employment."
-- P03-P05: the term "includes ... residencies, orientations, or competency validations necessary for
-- direct patient care employment" and "does not include either of the following: (A) Requirements
-- for a license, registration, or certification necessary to legally practice ... (B) Education or
-- training that is voluntarily undertaken by the employee or applicant solely at their discretion."
-- P07: "This section shall only apply to applicants for employment and employees providing direct
-- patient care for an employer for a 'general acute care hospital' ..."
-- The two exclusions are each independent ("either of the following"): either one removes coverage.
def reimbursableCents (c : Case) : Nat :=
  let directCare := (match c.worker with
    | Worker.other => false
    | _ => true)
  if directCare && c.employerIsGeneralAcuteCareHospital && c.providedOrRequiredByEmployer
      && !c.isLicenseRequirement && !c.voluntarySolelyAtDiscretion then
    c.costCents
  else 0

#guard reimbursableCents { costCents := 1000 } = 1000
#guard reimbursableCents { worker := Worker.applicantDirectCare, costCents := 1000 } = 1000
#guard reimbursableCents { worker := Worker.other, costCents := 1000 } = 0
#guard reimbursableCents { employerIsGeneralAcuteCareHospital := false, costCents := 1000 } = 0
#guard reimbursableCents { providedOrRequiredByEmployer := false, costCents := 1000 } = 0
#guard reimbursableCents { isLicenseRequirement := true, costCents := 1000 } = 0
#guard reimbursableCents { voluntarySolelyAtDiscretion := true, costCents := 1000 } = 0
#guard reimbursableCents { isLicenseRequirement := true, voluntarySolelyAtDiscretion := true, costCents := 1000 } = 0
#guard reimbursableCents { costCents := 0 } = 0
#guard reimbursableCents { costCents := 1 } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employee, covered training (P01 P02 P07): employer-required training for direct care employee at acute hospital
#guard (reimbursableCents {costCents := 50000} == 50000)

-- applicant, covered training (P01 P07): applicants for direct patient care employment covered
#guard (reimbursableCents {worker := Worker.applicantDirectCare, costCents := 120000} == 120000)

-- other worker (P01 P07): only direct patient care employees/applicants
#guard (reimbursableCents {worker := Worker.other, costCents := 50000} == 0)

-- not general acute care hospital (P07): section only applies to general acute care hospitals
#guard (reimbursableCents {employerIsGeneralAcuteCareHospital := false, costCents := 50000} == 0)

-- applicant, not hospital (P07): hospital requirement
#guard (reimbursableCents {worker := Worker.applicantDirectCare, employerIsGeneralAcuteCareHospital := false, costCents := 50000} == 0)

-- not employer-provided or required (P01): only employer-provided or required programs
#guard (reimbursableCents {providedOrRequiredByEmployer := false, costCents := 50000} == 0)

-- license requirement (P04): license requirements excluded
#guard (reimbursableCents {isLicenseRequirement := true, costCents := 50000} == 0)

-- voluntary training (P05): voluntary training excluded
#guard (reimbursableCents {voluntarySolelyAtDiscretion := true, costCents := 50000} == 0)

-- applicant, license requirement (P04): license exclusion applies to applicants too
#guard (reimbursableCents {worker := Worker.applicantDirectCare, isLicenseRequirement := true, costCents := 30000} == 0)

-- applicant, voluntary (P05): voluntary exclusion
#guard (reimbursableCents {worker := Worker.applicantDirectCare, voluntarySolelyAtDiscretion := true, costCents := 30000} == 0)

-- zero cost (P01): nothing spent
#guard (reimbursableCents {costCents := 0} == 0)

-- one cent (P01 P02): full cost reimbursed
#guard (reimbursableCents {costCents := 1} == 1)

-- other worker, not hospital (P07): not covered
#guard (reimbursableCents {worker := Worker.other, employerIsGeneralAcuteCareHospital := false, costCents := 99999} == 0)

end CaliforniaLaw.LAB.S2802_1
