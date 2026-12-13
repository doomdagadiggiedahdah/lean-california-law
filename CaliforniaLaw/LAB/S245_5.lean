/-!
# Labor Code § 245.5

Status: **passed**

## The law

Stats. 2023, Ch. 309, Sec. 1 (SB 616, 2023-24 session). In force from 2024-01-01.

**P01** As used in this article:
(a) “Employee” does not include the following:

**P02** (1) Except as provided in subdivision (d) of Section 246.5, an employee covered by a valid collective bargaining agreement if the agreement expressly provides for the wages, hours of work, and working conditions of employees, and expressly provides for paid sick days or a paid leave or paid time off policy that permits the use of sick days for those employees, final and binding arbitration of disputes concerning the application of its paid sick days provisions, premium wage rates for all overtime hours worked, and regular hourly rate of pay of not less than 30 percent more
than the state minimum wage rate.

**P03** (2) An employee in the construction industry covered by a valid collective bargaining agreement if the agreement expressly provides for the wages, hours of work, and working conditions of employees, premium wage rates for all overtime hours worked, and regular hourly pay of not less than 30 percent more than the state minimum wage rate, and the agreement either (A) was entered into before January 1, 2015, or (B) expressly waives the requirements of this article in clear and unambiguous terms.

**P04** For purposes of this subparagraph, “employee in the construction industry” means an employee performing work associated with construction, including work involving alteration, demolition, building, excavation, renovation, remodeling, maintenance, improvement, repair work, and any other work as described by Chapter
9 (commencing with Section 7000) of Division 3 of the Business and Professions Code, and other similar or related occupations or trades.

**P05** (3) An individual employed by an air carrier as a flight deck or cabin crew member that is subject to Title II of the federal Railway Labor Act (45 U.S.C.

**P06** Sec. 151 et seq.), provided that the individual is provided with compensated time off equal to or exceeding the amount established in paragraph (1) of subdivision (b) of Section 246.

**P07** (4) An employee of the state, city, county, city and county, district, or any other public entity who is a recipient of a retirement allowance and employed without reinstatement into the employee’s respective retirement system pursuant to either Article 8 (commencing with Section 21220) of Chapter 12 of Part 3 of
Division 5 of Title 2 of the Government Code, or Article 8 (commencing with Section 31670) of Chapter 3 of Part 3 of Division 4 of Title 3 of the Government Code.

**P08** (5) An employee as defined in Section 351(d) of Title 45 of the United States Code.

**P09** (b) (1) “Employer” means any person employing another under any appointment or contract of hire and includes the state, political subdivisions of the state, and municipalities.

**P10** (2) “Employer” does not include any employer described in Section 351(a) of Title 45 of the United States Code.

**P11** (c) “Family member” means any of the following:

**P12** (1) A child, which for purposes of this article means a biological, adopted, or foster child, stepchild, legal ward, or a child to whom the employee stands in loco parentis.

**P13** This definition of a child is applicable regardless of age or dependency status.

**P14** (2) A biological, adoptive, or foster parent, stepparent, or legal guardian of an employee or the employee’s spouse or registered domestic partner, or a person who stood in loco parentis when the employee was a minor child.

**P15** (3) A spouse.
(4) A registered domestic partner.

**P16** (5) A grandparent.
(6) A grandchild.

**P17** (7) A sibling.
(8) A designated person, which, for purposes of this article, means a person identified by the employee at the time the employee requests paid sick days.

**P18** An employer may limit an employee to one designated person per 12-month period for paid sick days.

**P19** (d) “Health care provider” has the same meaning as defined in Section 12945.2 of the Government Code.

**P20** (e) “Paid sick days” means time that is compensated at the same wage as the employee normally earns during regular work hours and is provided by an employer to an employee for the purposes described in Section 246.5.
-/

/-!
## Choices made where the text is open

- P02: "Except as provided in subdivision (d) of Section 246.5" refers to text outside this section. The rule does not apply that exception; a person decides how it should combine with the CBA exclusion.
- P03: the construction CBA exclusion reuses the same overtime-premium and 30 percent rate facts as P02 because the header has no separate construction facts for them.
- P09: the header has one flag for "employed under a contract of hire", used for both the employee and the employer test.
- P18: a designated person is refused only if the employer limits to one and the employee has already named another in the past 12 months. It is unclear whether naming the same person again counts.
- P20 and P19: paid sick days and health care provider definitions are not modelled.
- A worker not employed under a contract of hire: the section defines "employee" only by exclusions, so whether such a worker is an "employee" is not settled by the words.
-/

/-!
## Points a checker marked as unclear or missing

- P02/P03 use a single cbaProvidesOvertimePremium / cbaRateAtLeast130PercentOfMinimum flag for both the general CBA and the construction CBA. That is fine when the worker has one agreement.
- isEmployee requires employedUnderContractOfHire. The section defines 'employee' only by exclusions; that requirement is borrowed from the employer definition in P09. It is a fair reading.
- P18 is modeled as excluding a second designated person within 12 months only when the employer chooses to impose the limit. That matches 'may limit'.
- P02 is 'Except as provided in subdivision (d) of Section 246.5'; the Lean code says it does not apply that carve-back, and no fact can express it. For a CBA-excluded employee, 246.5(d) could change the answer.
-/

namespace CaliforniaLaw.LAB.S245_5

/-- Kind of relative or other person relevant to "family member" (P11-P17). -/
inductive Relation where
  /-- Biological, adopted or foster child, stepchild, legal ward, or child to whom the employee stands in loco parentis, of any age or dependency (P12-P13). -/
  | child
  /-- Biological, adoptive or foster parent, stepparent, legal guardian of the employee or of the employee's spouse or registered domestic partner, or person who stood in loco parentis when the employee was a minor (P14). -/
  | parent
  /-- Spouse (P15). -/
  | spouse
  /-- Registered domestic partner (P15). -/
  | registeredDomesticPartner
  /-- Grandparent (P16). -/
  | grandparent
  /-- Grandchild (P16). -/
  | grandchild
  /-- Sibling (P17). -/
  | sibling
  /-- A person identified by the employee at the time of requesting paid sick days (P17), who is none of the above. -/
  | designatedPerson
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a worker, employer and person (LAB 245.5). -/
structure Case where
  /-- P09: the worker is employed by another under an appointment or contract of hire. -/
  employedUnderContractOfHire : Bool := false
  /-- P02: the worker is covered by a valid collective bargaining agreement that expressly provides wages, hours and working conditions. -/
  cbaCoversWagesHoursConditions : Bool := false
  /-- P02: that agreement expressly provides paid sick days, or a paid leave or paid time off policy permitting use of sick days. -/
  cbaProvidesPaidSickDays : Bool := false
  /-- P02: that agreement provides final and binding arbitration of disputes about its paid sick days provisions. -/
  cbaProvidesBindingArbitration : Bool := false
  /-- P02-P03: that agreement provides premium wage rates for all overtime hours. -/
  cbaProvidesOvertimePremium : Bool := false
  /-- P02-P03: the agreement's regular hourly rate is at least 30 percent above the state minimum wage. -/
  cbaRateAtLeast130PercentOfMinimum : Bool := false
  /-- P03-P04: the worker is an employee in the construction industry (as defined in P04) covered by a valid CBA that expressly provides wages, hours and working conditions. -/
  constructionEmployeeUnderCba : Bool := false
  /-- P03: the construction CBA was entered into before January 1, 2015. -/
  constructionCbaBefore2015 : Bool := false
  /-- P03: the construction CBA expressly waives this article's requirements in clear and unambiguous terms. -/
  constructionCbaExpresslyWaives : Bool := false
  /-- P05-P06: the worker is an air carrier flight deck or cabin crew member subject to Title II of the Railway Labor Act. -/
  airCarrierCrewUnderRailwayLaborAct : Bool := false
  /-- P06: that crew member gets compensated time off at least equal to Section 246(b)(1). -/
  airCrewHasRequiredTimeOff : Bool := false
  /-- P07: public employee who receives a retirement allowance and is employed without reinstatement into the retirement system under the Government Code articles named. -/
  retiredPublicEmployeeWithoutReinstatement : Bool := false
  /-- P08: the worker is an employee as defined in 45 U.S.C. 351(d). -/
  employeeUnder45USC351d : Bool := false
  /-- P10: the employer is one described in 45 U.S.C. 351(a). -/
  employerUnder45USC351a : Bool := false
  /-- P11-P17: the person's relation to the employee. -/
  relation : Relation := Relation.other
  /-- P17-P18: number of other designated persons the employee identified for paid sick days in the 12 months before this request. -/
  otherDesignatedPersonsInPast12Months : Nat := 0
  /-- P18: the employer chooses to limit employees to one designated person per 12-month period. -/
  employerLimitsToOneDesignatedPerson : Bool := false
  deriving DecidableEq, Repr

/-- True if the worker is an "employee" for this article (P01-P08): employed under a contract of hire and not excluded by the CBA, construction, air crew, retired public employee, or 45 USC 351(d) exclusions. Subdivision (d) of Section 246.5 (which includes P02-type employees for some purposes) is NOT applied here. -/
/- P02: excluded: a CBA employee "if the agreement expressly provides for the wages, hours of work, and working conditions of employees, and expressly provides for paid sick days ..., final and binding arbitration ..., premium wage rates for all overtime hours worked, and regular hourly rate of pay of not less than 30 percent more than the state minimum wage rate" - all conditions together.
   P03: construction: CBA with overtime premium and the rate, "and the agreement either (A) was entered into before January 1, 2015, or (B) expressly waives".
   P05/P06: air crew excluded "provided that the individual is provided with compensated time off equal to or exceeding".
   P07: retired public employee; P08: 45 USC 351(d) employee. -/
def isEmployee (c : Case) : Bool :=
  let cbaExcluded := c.cbaCoversWagesHoursConditions && c.cbaProvidesPaidSickDays
    && c.cbaProvidesBindingArbitration && c.cbaProvidesOvertimePremium
    && c.cbaRateAtLeast130PercentOfMinimum
  let constructionExcluded := c.constructionEmployeeUnderCba && c.cbaProvidesOvertimePremium
    && c.cbaRateAtLeast130PercentOfMinimum
    && (c.constructionCbaBefore2015 || c.constructionCbaExpresslyWaives)
  let airExcluded := c.airCarrierCrewUnderRailwayLaborAct && c.airCrewHasRequiredTimeOff
  c.employedUnderContractOfHire
    && !(cbaExcluded || constructionExcluded || airExcluded
      || c.retiredPublicEmployeeWithoutReinstatement || c.employeeUnder45USC351d)

/-- True if the employer is an "employer" (P09-P10): any person employing another under an appointment or contract of hire (including governments), except an employer described in 45 USC 351(a). -/
/- P09: "any person employing another under any appointment or contract of hire". P10: "does not include any employer described in Section 351(a) of Title 45". -/
def isEmployer (c : Case) : Bool :=
  c.employedUnderContractOfHire && !c.employerUnder45USC351a

/-- True if the person is a "family member" of the employee (P11-P18). A designated person does not count if the employer limits to one per 12 months and the employee already designated another in that period. -/
/- P11-P17: child, parent, spouse, registered domestic partner, grandparent, grandchild, sibling, designated person.
   P18: "An employer may limit an employee to one designated person per 12-month period". -/
def isFamilyMember (c : Case) : Bool :=
  match c.relation with
  | Relation.child => true
  | Relation.parent => true
  | Relation.spouse => true
  | Relation.registeredDomesticPartner => true
  | Relation.grandparent => true
  | Relation.grandchild => true
  | Relation.sibling => true
  | Relation.designatedPerson =>
    !(c.employerLimitsToOneDesignatedPerson && decide (1 ≤ c.otherDesignatedPersonsInPast12Months))
  | Relation.other => false

def cbaFull : Case :=
  { employedUnderContractOfHire := true, cbaCoversWagesHoursConditions := true,
    cbaProvidesPaidSickDays := true, cbaProvidesBindingArbitration := true,
    cbaProvidesOvertimePremium := true, cbaRateAtLeast130PercentOfMinimum := true }

#guard isEmployee {} == false
#guard isEmployee { employedUnderContractOfHire := true } == true
#guard isEmployee cbaFull == false
#guard isEmployee { cbaFull with cbaProvidesBindingArbitration := false } == true
#guard isEmployee { cbaFull with cbaRateAtLeast130PercentOfMinimum := false } == true
#guard isEmployee { employedUnderContractOfHire := true, constructionEmployeeUnderCba := true, cbaProvidesOvertimePremium := true, cbaRateAtLeast130PercentOfMinimum := true, constructionCbaBefore2015 := true } == false
#guard isEmployee { employedUnderContractOfHire := true, constructionEmployeeUnderCba := true, cbaProvidesOvertimePremium := true, cbaRateAtLeast130PercentOfMinimum := true } == true
#guard isEmployee { employedUnderContractOfHire := true, airCarrierCrewUnderRailwayLaborAct := true } == true
#guard isEmployee { employedUnderContractOfHire := true, airCarrierCrewUnderRailwayLaborAct := true, airCrewHasRequiredTimeOff := true } == false
#guard isEmployee { employedUnderContractOfHire := true, retiredPublicEmployeeWithoutReinstatement := true } == false
#guard isEmployee { employedUnderContractOfHire := true, employeeUnder45USC351d := true } == false
#guard isEmployer { employedUnderContractOfHire := true } == true
#guard isEmployer { employedUnderContractOfHire := true, employerUnder45USC351a := true } == false
#guard isEmployer {} == false
#guard isFamilyMember { relation := Relation.sibling } == true
#guard isFamilyMember { relation := Relation.other } == false
#guard isFamilyMember { relation := Relation.designatedPerson } == true
#guard isFamilyMember { relation := Relation.designatedPerson, employerLimitsToOneDesignatedPerson := true } == true
#guard isFamilyMember { relation := Relation.designatedPerson, employerLimitsToOneDesignatedPerson := true, otherDesignatedPersonsInPast12Months := 1 } == false
#guard isFamilyMember { relation := Relation.designatedPerson, otherDesignatedPersonsInPast12Months := 3 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary hired worker (P01): no exclusion applies
#guard (isEmployee {employedUnderContractOfHire := true} == true)

-- full qualifying CBA (P02): all CBA conditions met, excluded
#guard (isEmployee {employedUnderContractOfHire := true, cbaCoversWagesHoursConditions := true, cbaProvidesPaidSickDays := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRateAtLeast130PercentOfMinimum := true} == false)

-- CBA without arbitration (P02): binding arbitration is required for exclusion
#guard (isEmployee {employedUnderContractOfHire := true, cbaCoversWagesHoursConditions := true, cbaProvidesPaidSickDays := true, cbaProvidesOvertimePremium := true, cbaRateAtLeast130PercentOfMinimum := true} == true)

-- CBA with pay under 130 percent (P02): pay must be at least 30 percent above minimum
#guard (isEmployee {employedUnderContractOfHire := true, cbaCoversWagesHoursConditions := true, cbaProvidesPaidSickDays := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true} == true)

-- CBA without paid sick days (P02): paid sick days provision required
#guard (isEmployee {employedUnderContractOfHire := true, cbaCoversWagesHoursConditions := true, cbaProvidesBindingArbitration := true, cbaProvidesOvertimePremium := true, cbaRateAtLeast130PercentOfMinimum := true} == true)

-- construction CBA before 2015 (P03): construction exclusion (A)
#guard (isEmployee {employedUnderContractOfHire := true, constructionEmployeeUnderCba := true, cbaProvidesOvertimePremium := true, cbaRateAtLeast130PercentOfMinimum := true, constructionCbaBefore2015 := true} == false)

-- construction CBA with express waiver (P03): construction exclusion (B)
#guard (isEmployee {employedUnderContractOfHire := true, constructionEmployeeUnderCba := true, cbaProvidesOvertimePremium := true, cbaRateAtLeast130PercentOfMinimum := true, constructionCbaExpresslyWaives := true} == false)

-- construction CBA, new and no waiver (P03): needs either pre-2015 or waiver
#guard (isEmployee {employedUnderContractOfHire := true, constructionEmployeeUnderCba := true, cbaProvidesOvertimePremium := true, cbaRateAtLeast130PercentOfMinimum := true} == true)

-- construction CBA waiver but low pay (P03): pay requirement not met
#guard (isEmployee {employedUnderContractOfHire := true, constructionEmployeeUnderCba := true, cbaProvidesOvertimePremium := true, constructionCbaExpresslyWaives := true} == true)

-- air crew with required time off (P05 P06): air crew exclusion
#guard (isEmployee {employedUnderContractOfHire := true, airCarrierCrewUnderRailwayLaborAct := true, airCrewHasRequiredTimeOff := true} == false)

-- air crew without required time off (P05 P06): proviso not met
#guard (isEmployee {employedUnderContractOfHire := true, airCarrierCrewUnderRailwayLaborAct := true} == true)

-- retired public employee (P07): excluded
#guard (isEmployee {employedUnderContractOfHire := true, retiredPublicEmployeeWithoutReinstatement := true} == false)

-- 45 USC 351(d) employee (P08): excluded
#guard (isEmployee {employedUnderContractOfHire := true, employeeUnder45USC351d := true} == false)

-- employer hiring under contract (P09): person employing another
#guard (isEmployer {employedUnderContractOfHire := true} == true)

-- 45 USC 351(a) employer (P10): excluded employer
#guard (isEmployer {employedUnderContractOfHire := true, employerUnder45USC351a := true} == false)

-- child (P12): child is family member
#guard (isFamilyMember {relation := Relation.child} == true)

-- sibling and grandparent (P16 P17): listed relations
#guard (isFamilyMember {relation := Relation.sibling} && isFamilyMember {relation := Relation.grandparent} && isFamilyMember {relation := Relation.grandchild})

-- spouse, partner, parent (P14 P15): listed relations
#guard (isFamilyMember {relation := Relation.spouse} && isFamilyMember {relation := Relation.registeredDomesticPartner} && isFamilyMember {relation := Relation.parent})

-- unrelated person (P11): not listed
#guard (isFamilyMember {relation := Relation.other} == false)

-- first designated person under limit (P17 P18): first in the period
#guard (isFamilyMember {relation := Relation.designatedPerson, employerLimitsToOneDesignatedPerson := true, otherDesignatedPersonsInPast12Months := 0} == true)

-- second designated person under limit (P17 P18): employer may limit to one per 12 months
#guard (isFamilyMember {relation := Relation.designatedPerson, employerLimitsToOneDesignatedPerson := true, otherDesignatedPersonsInPast12Months := 1} == false)

-- second designated person, no limit (P17 P18): limit is optional for employer
#guard (isFamilyMember {relation := Relation.designatedPerson, otherDesignatedPersonsInPast12Months := 1} == true)

end CaliforniaLaw.LAB.S245_5
