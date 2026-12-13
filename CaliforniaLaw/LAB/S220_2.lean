/-!
# Labor Code § 220.2

Status: **passed**

## The law

Stats. 1969, Ch. 1230. In force from between 1969-01-01 and 1971-01-01 (exact day not in files).

**P01** Contributions to vacation allowances, pension or retirement funds, sick leave, and health and welfare benefits on behalf of persons employed by any county, political subdivision, incorporated city or town or other municipal corporations may be made in the same manner and on the same basis as made by private employers.

**P02** Payments made by the employing agency to any such fund on behalf of any employee shall be in lieu of benefits such as vacation allowance, pension or retirement fund, sick leave, and health and welfare benefits which are now or may hereafter be granted directly by the employing agency in accordance with law.

**P03** This section shall only apply to nonpermanent laborers, workmen, and mechanics employed on an hourly or per diem basis.

**P04** The employing agency is empowered to determine the equitable application of this section to insure that the employees receive benefits comparable to, but not in excess of those provided in comparable private employment.

**P05** The employing agency shall make payments only to plans which meet the following standards:
1.

**P06** A plan office is located within the State of California.
2.

**P07** Any fund connected with the plan is required to be audited at least annually by an independent, licensed certified public accountant.
3.

**P08** Each trustee or administrator of the fund or plan authorized to receive, handle, deal with or draw upon the assets of the fund or plan is required to be bonded.
-/

/-!
## Choices made where the text is open

- P04 lets the agency decide what is equitable so employees get benefits "comparable to, but not in excess of" private employment. This is left to the agency and not modelled.
- P01 says contributions "may be made", and P05 says payments are made "only to" plans that meet the standards. The rule is a yes/no for permission: all conditions must hold. Is meeting the standards the only limit on permission?
- P03: "nonpermanent laborers, workmen, and mechanics employed on an hourly or per diem basis" is read as needing both nonpermanent status and hourly/per diem pay.
- P02 (payments are in lieu of benefits granted directly by the agency) is not modelled because the header has no facts about direct benefits.
-/

/-!
## Points a checker marked as unclear or missing

- The P04 cap (comparable to, but not more than, private benefits) is not modelled. A payment that gives benefits above the comparable private level would still be allowed by mayPayToPlan.
-/

namespace CaliforniaLaw.LAB.S220_2

/-- A public agency's proposed payment to a benefit plan for one employee (LAB 220.2). -/
structure Case where
  /-- P01: employer is a county, political subdivision, incorporated city or town, or other municipal corporation. -/
  employerIsPublicAgency : Bool := true
  /-- P03: employee is a nonpermanent laborer, workman or mechanic. -/
  employeeNonpermanentLaborer : Bool := true
  /-- P03: employee is paid on an hourly or per diem basis. -/
  employeePaidHourlyOrPerDiem : Bool := true
  /-- P06: a plan office is located within California. -/
  planOfficeInCalifornia : Bool := false
  /-- P07: any fund connected with the plan must be audited at least annually by an independent, licensed CPA, and is. -/
  fundAuditedAnnuallyByIndependentCPA : Bool := false
  /-- P08: every trustee or administrator authorized to receive, handle or draw on plan assets is bonded. -/
  allTrusteesAndAdministratorsBonded : Bool := false
  deriving DecidableEq, Repr

/-- Whether the agency may make payments to the plan for the employee (P01, P03, P05-P08): true only if the employer is a public agency, the employee is a nonpermanent hourly/per diem laborer, workman or mechanic, and all three plan standards are met. Does not cover the amount of benefits (P04). -/
/- "Contributions ... on behalf of persons employed by any county, political subdivision, incorporated city or town or other municipal corporations may be made ..."
   "This section shall only apply to nonpermanent laborers, workmen, and mechanics employed on an hourly or per diem basis."
   "The employing agency shall make payments only to plans which meet the following standards: 1. A plan office is located within the State of California. 2. Any fund connected with the plan is required to be audited at least annually by an independent, licensed certified public accountant. 3. Each trustee or administrator ... is required to be bonded."
   All of the three standards must hold (the list is a set of "only if" conditions). -/
def mayPayToPlan (c : Case) : Bool :=
  c.employerIsPublicAgency && c.employeeNonpermanentLaborer && c.employeePaidHourlyOrPerDiem
    && c.planOfficeInCalifornia && c.fundAuditedAnnuallyByIndependentCPA
    && c.allTrusteesAndAdministratorsBonded

#guard mayPayToPlan {} = false
#guard mayPayToPlan { planOfficeInCalifornia := true, fundAuditedAnnuallyByIndependentCPA := true, allTrusteesAndAdministratorsBonded := true } = true
#guard mayPayToPlan { fundAuditedAnnuallyByIndependentCPA := true, allTrusteesAndAdministratorsBonded := true } = false
#guard mayPayToPlan { planOfficeInCalifornia := true, allTrusteesAndAdministratorsBonded := true } = false
#guard mayPayToPlan { planOfficeInCalifornia := true, fundAuditedAnnuallyByIndependentCPA := true } = false
#guard mayPayToPlan { employerIsPublicAgency := false, planOfficeInCalifornia := true, fundAuditedAnnuallyByIndependentCPA := true, allTrusteesAndAdministratorsBonded := true } = false
#guard mayPayToPlan { employeeNonpermanentLaborer := false, planOfficeInCalifornia := true, fundAuditedAnnuallyByIndependentCPA := true, allTrusteesAndAdministratorsBonded := true } = false
#guard mayPayToPlan { employeePaidHourlyOrPerDiem := false, planOfficeInCalifornia := true, fundAuditedAnnuallyByIndependentCPA := true, allTrusteesAndAdministratorsBonded := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01 P03 P05 P06 P07 P08): public agency, covered employee, all three standards
#guard (mayPayToPlan {planOfficeInCalifornia := true, fundAuditedAnnuallyByIndependentCPA := true, allTrusteesAndAdministratorsBonded := true} == true)

-- defaults: no plan standards (P05): plan meets no standards
#guard (mayPayToPlan {} == false)

-- office outside California (P05 P06): standard 1 fails
#guard (mayPayToPlan {planOfficeInCalifornia := false, fundAuditedAnnuallyByIndependentCPA := true, allTrusteesAndAdministratorsBonded := true} == false)

-- no annual audit (P05 P07): standard 2 fails
#guard (mayPayToPlan {planOfficeInCalifornia := true, fundAuditedAnnuallyByIndependentCPA := false, allTrusteesAndAdministratorsBonded := true} == false)

-- trustees not bonded (P05 P08): standard 3 fails
#guard (mayPayToPlan {planOfficeInCalifornia := true, fundAuditedAnnuallyByIndependentCPA := true, allTrusteesAndAdministratorsBonded := false} == false)

-- private employer (P01): section covers public employers only
#guard (mayPayToPlan {employerIsPublicAgency := false, planOfficeInCalifornia := true, fundAuditedAnnuallyByIndependentCPA := true, allTrusteesAndAdministratorsBonded := true} == false)

-- permanent employee (P03): only nonpermanent laborers, workmen, mechanics
#guard (mayPayToPlan {employeeNonpermanentLaborer := false, planOfficeInCalifornia := true, fundAuditedAnnuallyByIndependentCPA := true, allTrusteesAndAdministratorsBonded := true} == false)

-- salaried employee (P03): only hourly or per diem
#guard (mayPayToPlan {employeePaidHourlyOrPerDiem := false, planOfficeInCalifornia := true, fundAuditedAnnuallyByIndependentCPA := true, allTrusteesAndAdministratorsBonded := true} == false)

-- only office in California (P05 P06): audit and bonding missing
#guard (mayPayToPlan {planOfficeInCalifornia := true} == false)

-- office and audit, not bonded, defaults (P05): bonding missing
#guard (mayPayToPlan {planOfficeInCalifornia := true, fundAuditedAnnuallyByIndependentCPA := true} == false)

-- everything false (P01 P03 P05): nothing met
#guard (mayPayToPlan {employerIsPublicAgency := false, employeeNonpermanentLaborer := false, employeePaidHourlyOrPerDiem := false} == false)

-- permanent salaried at public agency, good plan (P03): employee outside P03
#guard (mayPayToPlan {employeeNonpermanentLaborer := false, employeePaidHourlyOrPerDiem := false, planOfficeInCalifornia := true, fundAuditedAnnuallyByIndependentCPA := true, allTrusteesAndAdministratorsBonded := true} == false)

-- audit and bonded only (P06): office not in California
#guard (mayPayToPlan {fundAuditedAnnuallyByIndependentCPA := true, allTrusteesAndAdministratorsBonded := true} == false)

end CaliforniaLaw.LAB.S220_2
