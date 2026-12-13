/-!
# Labor Code § 2809

Status: **passed**

## The law

Stats. 1996, Ch. 1160, Sec. 1 (SB 238, 1995-96 session). In force from 1997-01-01.

**P01** (a) Any employer, whether private or public, that offers its employees an employer-managed deferred compensation plan shall provide to each employee, prior to the employee’s enrollment in the plan, written notice of the reasonably foreseeable financial risks accompanying participation in the plan, historical information to date as to the performance of the investments or funds available under the plan, and an annual balance sheet, annual audit, or similar document that describes the employer’s financial condition as of a date no earlier than the immediately preceding year.

**P02** (b) Within 30 days after the end of each quarter of the calendar year, the employer, who directly manages the investments of a deferred compensation plan, shall provide, to each employee enrolled in a deferred compensation plan offered by the employer, a written report summarizing the current financial condition of the employer, summarizing the financial performance during the preceding quarter of each investment or fund available under the plan, and describing the actual performance of the employee’s funds that are invested in each investment or fund in the plan.

**P03** (c) The obligations described in subdivisions (a) and (b) may be performed by a plan manager designated by the employer, who may contract with an investment manager for that purpose.

**P04** (d) If an employee is enrolled in a deferred compensation plan that is self-directed through a financial institution, the requirements set forth in this section shall be deemed to have been met.
-/

/-!
## Choices made where the text is open

- P04 says self-directed enrollment means "the requirements ... shall be deemed to have been met"; I treated this as removing both duties. Is that intended, including the pre-enrollment notice for an employee not yet enrolled?
- P01 notice is modelled as required whenever an employer-managed plan is offered (no enrollment flag needed, since it is due before enrollment). Confirm.
- P02 is modelled as requiring only direct management plus enrollment, not also the P01 "employer-managed plan offered" flag. Confirm.
- The "30 days after the end of each quarter" timing and the "no earlier than the immediately preceding year" balance-sheet date are not in the Case fields, so they are not modelled.
- Header field is spelled `plannedManagerDesignated`; it is unused because who performs the duty is out of scope.
- Pre-enrollment notice when the plan is self-directed through a financial institution but the employee is not yet enrolled: P04 speaks of an employee "enrolled" in such a plan.
- Pre-enrollment notice for an employee already enrolled in a non-self-directed plan (the duty is "prior to enrollment").
- Quarterly report when the employer directly manages investments and the employee is enrolled, but the employer is not flagged as offering an employer-managed plan.
-/

/-!
## Points a checker marked as unclear or missing

- P04 speaks of an employee who 'is enrolled' in a self-directed plan. The code also uses that flag to waive the pre-enrollment notice of P01. Reading the flag as describing the plan type is a fair way to apply the deemed-met rule before enrollment.
- the content and timing of compliance are not modeled: the three required items, the 'no earlier than the immediately preceding year' date, and the 30-day deadline after quarter end. Only whether each duty exists is modeled.
-/

namespace CaliforniaLaw.LAB.S2809

/-- An employer and an employee in connection with a deferred compensation plan. -/
structure Case where
  /-- The employer (private or public) offers its employees an employer-managed deferred compensation plan (P01). -/
  offersEmployerManagedPlan : Bool := false
  /-- The employer directly manages the investments of the plan (P02). -/
  employerDirectlyManagesInvestments : Bool := false
  /-- The employee is enrolled in a deferred compensation plan offered by the employer (P02). -/
  employeeEnrolled : Bool := false
  /-- The employee's plan is self-directed through a financial institution (P04). -/
  selfDirectedThroughFinancialInstitution : Bool := false
  /-- The employer designated a plan manager (possibly using an investment manager) to perform the duties (P03). -/
  plannedManagerDesignated : Bool := false
  deriving DecidableEq, Repr

/-- True if the employer must give the employee, before enrollment, the written notice of financial risks, historical investment performance, and annual balance sheet/audit/similar document (P01). False if the duty does not arise or is deemed met (P04). Does NOT say who performs it (P03 lets a plan manager do so). -/
-- P01: "Any employer ... that offers its employees an employer-managed deferred compensation plan
-- shall provide to each employee, prior to the employee's enrollment in the plan, written notice ..."
-- P04: "If an employee is enrolled in a deferred compensation plan that is self-directed through a
-- financial institution, the requirements set forth in this section shall be deemed to have been met."
-- Plainest reading: the duty exists when the plan is offered; it is deemed met when self-directed.
def preEnrollmentNoticeRequired (c : Case) : Bool :=
  c.offersEmployerManagedPlan && !c.selfDirectedThroughFinancialInstitution

/-- True if the employer must give the employee the quarterly written report within 30 days after quarter end (P02). False if the duty does not arise or is deemed met (P04). Does NOT say who performs it (P03). -/
-- P02: "the employer, who directly manages the investments of a deferred compensation plan, shall
-- provide, to each employee enrolled in a deferred compensation plan offered by the employer, a written report ..."
-- P04: self-directed through a financial institution => requirements deemed met.
-- Plainest reading: P02 does not also require an "employer-managed plan offered" flag beyond direct management.
def quarterlyReportRequired (c : Case) : Bool :=
  c.employerDirectlyManagesInvestments && c.employeeEnrolled && !c.selfDirectedThroughFinancialInstitution

#guard preEnrollmentNoticeRequired { offersEmployerManagedPlan := true } = true
#guard preEnrollmentNoticeRequired {} = false
#guard preEnrollmentNoticeRequired { offersEmployerManagedPlan := true, selfDirectedThroughFinancialInstitution := true } = false
#guard preEnrollmentNoticeRequired { offersEmployerManagedPlan := true, plannedManagerDesignated := true } = true
#guard quarterlyReportRequired { employerDirectlyManagesInvestments := true, employeeEnrolled := true } = true
#guard quarterlyReportRequired { employerDirectlyManagesInvestments := true } = false
#guard quarterlyReportRequired { employeeEnrolled := true } = false
#guard quarterlyReportRequired { employerDirectlyManagesInvestments := true, employeeEnrolled := true, selfDirectedThroughFinancialInstitution := true } = false
#guard quarterlyReportRequired { employerDirectlyManagesInvestments := true, employeeEnrolled := true, plannedManagerDesignated := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- offers plan, prospective enrollee (P01): notice before enrollment
#guard (preEnrollmentNoticeRequired {offersEmployerManagedPlan := true} == true)

-- no plan offered (P01): duty only for employers offering an employer-managed plan
#guard (preEnrollmentNoticeRequired {} == false)

-- offers plan, plan manager designated (P01 P03): manager may perform, duty remains
#guard (preEnrollmentNoticeRequired {offersEmployerManagedPlan := true, plannedManagerDesignated := true} == true)

-- offers plan, enrolled in self-directed plan (P01 P04): requirements deemed met
#guard (preEnrollmentNoticeRequired {offersEmployerManagedPlan := true, employeeEnrolled := true, selfDirectedThroughFinancialInstitution := true} == false)

-- public or private employer directly managing, prospective (P01): offers employer-managed plan
#guard (preEnrollmentNoticeRequired {offersEmployerManagedPlan := true, employerDirectlyManagesInvestments := true} == true)

-- quarterly: directly manages, enrolled (P02): quarterly report to enrolled employee
#guard (quarterlyReportRequired {offersEmployerManagedPlan := true, employerDirectlyManagesInvestments := true, employeeEnrolled := true} == true)

-- quarterly: not enrolled (P02): only to enrolled employees
#guard (quarterlyReportRequired {offersEmployerManagedPlan := true, employerDirectlyManagesInvestments := true} == false)

-- quarterly: employer does not directly manage (P02): duty on employer who directly manages
#guard (quarterlyReportRequired {offersEmployerManagedPlan := true, employeeEnrolled := true} == false)

-- quarterly: self-directed (P02 P04): deemed met
#guard (quarterlyReportRequired {offersEmployerManagedPlan := true, employerDirectlyManagesInvestments := true, employeeEnrolled := true, selfDirectedThroughFinancialInstitution := true} == false)

-- quarterly: plan manager designated (P02 P03): manager may perform, duty remains
#guard (quarterlyReportRequired {offersEmployerManagedPlan := true, employerDirectlyManagesInvestments := true, employeeEnrolled := true, plannedManagerDesignated := true} == true)

-- quarterly: nothing (P02): no plan
#guard (quarterlyReportRequired {} == false)

-- both: enrolled self-directed nothing required (P04): all requirements deemed met
#guard ((preEnrollmentNoticeRequired {offersEmployerManagedPlan := true, employerDirectlyManagesInvestments := true, employeeEnrolled := true, selfDirectedThroughFinancialInstitution := true, plannedManagerDesignated := true} || quarterlyReportRequired {offersEmployerManagedPlan := true, employerDirectlyManagesInvestments := true, employeeEnrolled := true, selfDirectedThroughFinancialInstitution := true, plannedManagerDesignated := true}) == false)

end CaliforniaLaw.LAB.S2809
