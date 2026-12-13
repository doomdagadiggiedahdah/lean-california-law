/-!
# Labor Code § 213

Status: **passed**

## The law

Stats. 2005, Ch. 149, Sec. 1 (AB 1093, 2005-06 session). In force from 2006-01-01.

**P01** Nothing contained in Section 212 shall:

**P02** (a) Prohibit an employer from guaranteeing the payment of bills incurred by an employee for the necessaries of life or for the tools and implements used by the employee in the performance of his or her duties.

**P03** (b) Apply to counties, municipal corporations, quasi-municipal corporations, or school districts.

**P04** (c) Apply to students of nonprofit schools, colleges, universities, and other nonprofit educational institutions.

**P05** (d) Prohibit an employer from depositing wages due or to become due or an advance on wages to be earned in an account in any bank, savings and loan association, or credit union of the employee’s choice with a place of business located in this state, provided that the employee has voluntarily authorized that deposit.

**P06** If an employer discharges an employee or the employee quits, the employer may pay the wages earned and unpaid at the time the employee is discharged or quits by making a deposit authorized pursuant to this subdivision, provided that the employer complies with the provisions of this article relating to the payment of wages upon termination or quitting of employment.
-/

/-!
## Choices made where the text is open

- (b) and (c) say Section 212 does not "apply" to public entities and nonprofit students; I treated this as lifting 212 entirely for those cases, whatever the act. The text could also be read as limited to those acts; please confirm.
- (c) "students of nonprofit schools": I assumed it covers any such student who is an employee, whether or not the school is the employer.
- (d) "of the employee's choice with a place of business located in this state": I read the place-of-business condition as attaching to the institution, and all of authorization, choice and California office as required together.
- For a final-wage deposit (P06) I required the employer's compliance with the termination-payment rules in addition to the (d) conditions.
-/

/-!
## Points a checker marked as unclear or missing

- P06 is read as making a non-compliant final-wage deposit fall outside the (d) exemption. That is a fair reading of 'provided that the employer complies'.
- the four public-employer kinds in P03 are merged into one value, and 'wages due / to become due / advance' are merged into one deposit act. This is harmless, since the section treats them alike.
-/

namespace CaliforniaLaw.LAB.S213

/-- Kind of employer (P03). -/
inductive EmployerKind where
  /-- A county, municipal corporation, quasi-municipal corporation, or school district (P03). -/
  | publicEntity
  /-- Any other employer. -/
  | other
  deriving DecidableEq, Repr

/-- What the employer did (P02, P05, P06). -/
inductive Act where
  /-- Guaranteed payment of employee's bills (P02). -/
  | guaranteeBills
  /-- Deposited wages or an advance on wages into an employee's account (P05). -/
  | depositWages
  /-- Anything else. -/
  | otherAct
  deriving DecidableEq, Repr

/-- Facts for asking whether Labor Code Section 212's prohibition is lifted by Section 213. -/
structure Case where
  /-- Kind of employer (P03). -/
  employerKind : EmployerKind := EmployerKind.other
  /-- The employee is a student of a nonprofit school, college, university or other nonprofit educational institution (P04). -/
  employeeIsNonprofitStudent : Bool := false
  /-- The act in question (P02, P05). -/
  act : Act := Act.otherAct
  /-- For a guarantee: the bills were for necessaries of life or for tools and implements the employee uses in performing duties (P02). -/
  billsAreNecessariesOrTools : Bool := false
  /-- For a deposit: the employee voluntarily authorized the deposit (P05). -/
  employeeAuthorized : Bool := false
  /-- For a deposit: the account is at a bank, savings and loan association, or credit union of the employee's choice (P05). -/
  institutionChosenByEmployee : Bool := false
  /-- For a deposit: that institution has a place of business in California (P05). -/
  institutionHasCaliforniaOffice : Bool := false
  /-- For a deposit: it is a deposit of final wages earned and unpaid after the employee was discharged or quit (P06). -/
  depositIsFinalWages : Bool := false
  /-- For a final-wage deposit: the employer complied with the article's provisions on payment of wages on termination or quitting (P06). -/
  employerCompliedWithTerminationRules : Bool := false
  deriving DecidableEq, Repr

/-- True when Section 213 says Section 212 does not prohibit/apply to the situation: the employer is a public entity listed in (b),
or the employee is a nonprofit-school student (c), or the act is a qualifying guarantee (a) or a qualifying authorized deposit (d, incl. final wages if compliant).
Does NOT say whether Section 212 would otherwise be violated. -/
/- P01: "Nothing contained in Section 212 shall:"
   P02 (a): "Prohibit an employer from guaranteeing the payment of bills incurred by an employee for the necessaries of life or for the tools and implements used by the employee in the performance of his or her duties."
   P03 (b): "Apply to counties, municipal corporations, quasi-municipal corporations, or school districts."
   P04 (c): "Apply to students of nonprofit schools, colleges, universities, and other nonprofit educational institutions."
   P05 (d): "Prohibit an employer from depositing wages due or to become due or an advance on wages ... in an account in any bank, savings and loan association, or credit union of the employee's choice with a place of business located in this state, provided that the employee has voluntarily authorized that deposit."
   P06: "the employer may pay the wages earned and unpaid at the time the employee is discharged or quits by making a deposit authorized pursuant to this subdivision, provided that the employer complies with the provisions of this article relating to the payment of wages upon termination or quitting of employment." -/
def outsideSection212 (c : Case) : Bool :=
  (c.employerKind == EmployerKind.publicEntity) ||
  c.employeeIsNonprofitStudent ||
  (c.act == Act.guaranteeBills && c.billsAreNecessariesOrTools) ||
  (c.act == Act.depositWages && c.employeeAuthorized && c.institutionChosenByEmployee &&
    c.institutionHasCaliforniaOffice &&
    (!c.depositIsFinalWages || c.employerCompliedWithTerminationRules))

#guard outsideSection212 { employerKind := EmployerKind.publicEntity } = true
#guard outsideSection212 { employeeIsNonprofitStudent := true } = true
#guard outsideSection212 {} = false
#guard outsideSection212 { act := Act.guaranteeBills, billsAreNecessariesOrTools := true } = true
#guard outsideSection212 { act := Act.guaranteeBills } = false
#guard outsideSection212 { act := Act.depositWages, employeeAuthorized := true, institutionChosenByEmployee := true, institutionHasCaliforniaOffice := true } = true
#guard outsideSection212 { act := Act.depositWages, employeeAuthorized := false, institutionChosenByEmployee := true, institutionHasCaliforniaOffice := true } = false
#guard outsideSection212 { act := Act.depositWages, employeeAuthorized := true, institutionChosenByEmployee := true, institutionHasCaliforniaOffice := false } = false
#guard outsideSection212 { act := Act.depositWages, employeeAuthorized := true, institutionChosenByEmployee := false, institutionHasCaliforniaOffice := true } = false
#guard outsideSection212 { act := Act.depositWages, employeeAuthorized := true, institutionChosenByEmployee := true, institutionHasCaliforniaOffice := true, depositIsFinalWages := true } = false
#guard outsideSection212 { act := Act.depositWages, employeeAuthorized := true, institutionChosenByEmployee := true, institutionHasCaliforniaOffice := true, depositIsFinalWages := true, employerCompliedWithTerminationRules := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- public entity (P03): 212 does not apply to counties etc.
#guard (outsideSection212 {employerKind := EmployerKind.publicEntity} == true)

-- nonprofit student (P04): 212 does not apply to nonprofit students
#guard (outsideSection212 {employeeIsNonprofitStudent := true} == true)

-- nothing applies (P01): no exception
#guard (outsideSection212 {} == false)

-- guarantee for necessaries (P02): guarantee for necessaries or tools allowed
#guard (outsideSection212 {act := Act.guaranteeBills, billsAreNecessariesOrTools := true} == true)

-- guarantee for other bills (P02): only necessaries or tools
#guard (outsideSection212 {act := Act.guaranteeBills, billsAreNecessariesOrTools := false} == false)

-- qualifying deposit (P05): authorized deposit at chosen CA institution
#guard (outsideSection212 {act := Act.depositWages, employeeAuthorized := true, institutionChosenByEmployee := true, institutionHasCaliforniaOffice := true} == true)

-- deposit not authorized (P05): employee must voluntarily authorize
#guard (outsideSection212 {act := Act.depositWages, employeeAuthorized := false, institutionChosenByEmployee := true, institutionHasCaliforniaOffice := true} == false)

-- deposit not employee's choice (P05): institution must be of employee's choice
#guard (outsideSection212 {act := Act.depositWages, employeeAuthorized := true, institutionChosenByEmployee := false, institutionHasCaliforniaOffice := true} == false)

-- deposit no CA office (P05): needs place of business in this state
#guard (outsideSection212 {act := Act.depositWages, employeeAuthorized := true, institutionChosenByEmployee := true, institutionHasCaliforniaOffice := false} == false)

-- final wages, complied (P05 P06): final wages by authorized deposit with compliance
#guard (outsideSection212 {act := Act.depositWages, employeeAuthorized := true, institutionChosenByEmployee := true, institutionHasCaliforniaOffice := true, depositIsFinalWages := true, employerCompliedWithTerminationRules := true} == true)

-- final wages, not complied (P06): must comply with termination payment rules
#guard (outsideSection212 {act := Act.depositWages, employeeAuthorized := true, institutionChosenByEmployee := true, institutionHasCaliforniaOffice := true, depositIsFinalWages := true, employerCompliedWithTerminationRules := false} == false)

-- final wages, complied, not authorized (P05 P06): final deposit must be one authorized under the subdivision
#guard (outsideSection212 {act := Act.depositWages, employeeAuthorized := false, institutionChosenByEmployee := true, institutionHasCaliforniaOffice := true, depositIsFinalWages := true, employerCompliedWithTerminationRules := true} == false)

-- public entity, bad deposit (P03 P05): 212 does not apply to public entities at all
#guard (outsideSection212 {employerKind := EmployerKind.publicEntity, act := Act.depositWages, employeeAuthorized := false} == true)

-- student, guarantee non-necessaries (P02 P04): 212 does not apply to nonprofit students
#guard (outsideSection212 {employeeIsNonprofitStudent := true, act := Act.guaranteeBills, billsAreNecessariesOrTools := false} == true)

-- other act with deposit flags (P05): flags do not matter unless the act is a deposit or guarantee
#guard (outsideSection212 {act := Act.otherAct, employeeAuthorized := true, institutionChosenByEmployee := true, institutionHasCaliforniaOffice := true, billsAreNecessariesOrTools := true} == false)

-- deposit with necessaries flag only (P02 P05): a deposit needs authorization, choice, CA office
#guard (outsideSection212 {act := Act.depositWages, billsAreNecessariesOrTools := true} == false)

end CaliforniaLaw.LAB.S213
