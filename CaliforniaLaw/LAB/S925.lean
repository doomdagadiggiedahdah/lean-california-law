/-!
# Labor Code § 925

Status: **passed**

## The law

Stats. 2016, Ch. 632, Sec. 1 (SB 1241, 2015-16 session). In force from 2017-01-01.

**P01** (a) An employer shall not require an employee who primarily resides and works in California, as a condition of employment, to agree to a provision that would do either of the following:

**P02** (1) Require the employee to adjudicate outside of California a claim arising in California.

**P03** (2) Deprive the employee of the substantive protection of California law with respect to a controversy arising in California.

**P04** (b) Any provision of a contract that violates subdivision (a) is voidable by the employee, and if a provision is rendered void at the request of the employee, the matter shall be
adjudicated in California and California law shall govern the dispute.

**P05** (c) In addition to injunctive relief and any other remedies available, a court may award an employee who is enforcing his or her rights under this section reasonable attorney’s fees.

**P06** (d) For purposes of this section, adjudication includes litigation and arbitration.

**P07** (e) This section shall not apply to a contract with an employee who is in fact individually represented by legal counsel in negotiating the terms of an agreement to designate either the venue or forum in which a controversy arising from the employment contract may be adjudicated or the choice of law to be applied.

**P08** (f) This section shall apply to a contract entered into, modified, or extended on or after January 1,
2017.
-/

/-!
## Choices made where the text is open

- (e) exempts an employee "individually represented by legal counsel in negotiating the terms of an agreement to designate ... venue or forum ... or the choice of law". I took the single header flag as meaning this whole condition is met.
- (f) says "entered into, modified, or extended on or after January 1, 2017". With the header's single latest-date field, a contract originally made earlier but modified after 2016 is in scope for the whole contract. Whether only the modified provision is covered is unclear.
- "Primarily resides and works in California" is a header flag; how a court decides it is not modelled.
- P05 (attorney's fees) is left out because the header has no function for it.
-/

/-!
## Points a checker marked as unclear or missing

- P08 — contractDate is 'the latest date the contract was entered into, modified, or extended', so a pre-2017 contract modified or extended on or after 2017-01-01 is covered if the caller enters the latest date. 'year >= 2017' is exactly 'on or after January 1, 2017'.
- P02/P03 — 'arising in California' and the P06 'litigation and arbitration' meaning of adjudication are folded into the input booleans rather than modelled separately.
- P07 — the exclusion is modelled as one boolean; whether counsel represented the employee 'in negotiating' the venue/forum/choice-of-law terms specifically is left to whoever sets the field.
- P05 — attorney's fees and injunctive relief are not modelled (discretionary, so no definite answer to compute).
-/

namespace CaliforniaLaw.LAB.S925

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about an employment contract provision (LAB 925). -/
structure Case where
  /-- P01(a): employee primarily resides and works in California. -/
  employeePrimarilyResidesAndWorksInCA : Bool := false
  /-- P01(a): the provision was required by the employer as a condition of employment. -/
  requiredAsConditionOfEmployment : Bool := false
  /-- P02(a)(1): provision requires the employee to adjudicate (litigation or arbitration, P06) outside California a claim arising in California. -/
  requiresOutOfStateAdjudication : Bool := false
  /-- P03(a)(2): provision deprives the employee of the substantive protection of California law for a controversy arising in California. -/
  deprivesCaliforniaLawProtection : Bool := false
  /-- P07(e): the employee was in fact individually represented by legal counsel in negotiating the terms of an agreement designating the venue, forum, or choice of law. -/
  individuallyRepresentedByCounsel : Bool := false
  /-- P08(f): the latest date the contract was entered into, modified, or extended. -/
  contractDate : Date := {}
  /-- P04(b): the employee has asked that the provision be rendered void. -/
  employeeRequestedVoid : Bool := false
  deriving DecidableEq, Repr

-- "(a) An employer shall not require an employee who primarily resides and works in California, as a
-- condition of employment, to agree to a provision that would do either of the following: (1) ... (2) ..."
def violatesSubdivisionA (c : Case) : Bool :=
  c.employeePrimarilyResidesAndWorksInCA && c.requiredAsConditionOfEmployment &&
    (c.requiresOutOfStateAdjudication || c.deprivesCaliforniaLawProtection)

-- "(f) This section shall apply to a contract entered into, modified, or extended on or after January 1, 2017."
-- "(e) This section shall not apply to a contract with an employee who is in fact individually represented by legal counsel ..."
-- January 1 is the first day of the year, so on or after 2017-01-01 means year >= 2017.
def inScope (c : Case) : Bool :=
  decide (c.contractDate.year ≥ 2017) && !c.individuallyRepresentedByCounsel

/-- True if the provision violates subdivision (a), is within the section's scope (P07, P08) and is therefore voidable by the employee. Does not cover attorney's fees or other remedies. -/
-- "(b) Any provision of a contract that violates subdivision (a) is voidable by the employee"
def provisionVoidableByEmployee (c : Case) : Bool :=
  violatesSubdivisionA c && inScope c

/-- True if, because the provision is voidable and the employee requested voiding, the matter must be adjudicated in California under California law (P04). -/
-- "if a provision is rendered void at the request of the employee, the matter shall be adjudicated in
-- California and California law shall govern the dispute."
def mustAdjudicateInCaliforniaUnderCaliforniaLaw (c : Case) : Bool :=
  provisionVoidableByEmployee c && c.employeeRequestedVoid

def base : Case :=
  { employeePrimarilyResidesAndWorksInCA := true, requiredAsConditionOfEmployment := true,
    requiresOutOfStateAdjudication := true, contractDate := { year := 2017, month := 1, day := 1 } }

#guard provisionVoidableByEmployee base = true
#guard provisionVoidableByEmployee { base with contractDate := { year := 2016, month := 12, day := 31 } } = false
#guard provisionVoidableByEmployee { base with contractDate := { year := 2018, month := 6, day := 1 } } = true
#guard provisionVoidableByEmployee { base with requiresOutOfStateAdjudication := false } = false
#guard provisionVoidableByEmployee { base with requiresOutOfStateAdjudication := false, deprivesCaliforniaLawProtection := true } = true
#guard provisionVoidableByEmployee { base with employeePrimarilyResidesAndWorksInCA := false } = false
#guard provisionVoidableByEmployee { base with requiredAsConditionOfEmployment := false } = false
#guard provisionVoidableByEmployee { base with individuallyRepresentedByCounsel := true } = false
#guard mustAdjudicateInCaliforniaUnderCaliforniaLaw base = false
#guard mustAdjudicateInCaliforniaUnderCaliforniaLaw { base with employeeRequestedVoid := true } = true
#guard mustAdjudicateInCaliforniaUnderCaliforniaLaw { base with employeeRequestedVoid := true, individuallyRepresentedByCounsel := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- on effective date (P01 P02 P04 P08): on or after January 1, 2017
#guard (provisionVoidableByEmployee {employeePrimarilyResidesAndWorksInCA := true, requiredAsConditionOfEmployment := true, requiresOutOfStateAdjudication := true, contractDate := {year := 2017, month := 1, day := 1}} == true)

-- day before effective date (P08): before January 1, 2017
#guard (provisionVoidableByEmployee {employeePrimarilyResidesAndWorksInCA := true, requiredAsConditionOfEmployment := true, requiresOutOfStateAdjudication := true, contractDate := {year := 2016, month := 12, day := 31}} == false)

-- day after effective date (P08): after effective date
#guard (provisionVoidableByEmployee {employeePrimarilyResidesAndWorksInCA := true, requiredAsConditionOfEmployment := true, requiresOutOfStateAdjudication := true, contractDate := {year := 2017, month := 1, day := 2}} == true)

-- earlier in 2016 (P08): before effective date
#guard (provisionVoidableByEmployee {employeePrimarilyResidesAndWorksInCA := true, requiredAsConditionOfEmployment := true, deprivesCaliforniaLawProtection := true, contractDate := {year := 2016, month := 6, day := 15}} == false)

-- deprives CA law only (P01 P03): (a)(2) alone suffices
#guard (provisionVoidableByEmployee {employeePrimarilyResidesAndWorksInCA := true, requiredAsConditionOfEmployment := true, deprivesCaliforniaLawProtection := true, contractDate := {year := 2020, month := 3, day := 1}} == true)

-- neither forbidden term (P01): no violation of (a)
#guard (provisionVoidableByEmployee {employeePrimarilyResidesAndWorksInCA := true, requiredAsConditionOfEmployment := true, contractDate := {year := 2020, month := 3, day := 1}} == false)

-- not a CA resident-worker (P01): employee must primarily reside and work in CA
#guard (provisionVoidableByEmployee {employeePrimarilyResidesAndWorksInCA := false, requiredAsConditionOfEmployment := true, requiresOutOfStateAdjudication := true, contractDate := {year := 2020, month := 3, day := 1}} == false)

-- not condition of employment (P01): must be required as condition of employment
#guard (provisionVoidableByEmployee {employeePrimarilyResidesAndWorksInCA := true, requiredAsConditionOfEmployment := false, requiresOutOfStateAdjudication := true, contractDate := {year := 2020, month := 3, day := 1}} == false)

-- represented by counsel (P07): (e) exception
#guard (provisionVoidableByEmployee {employeePrimarilyResidesAndWorksInCA := true, requiredAsConditionOfEmployment := true, requiresOutOfStateAdjudication := true, individuallyRepresentedByCounsel := true, contractDate := {year := 2020, month := 3, day := 1}} == false)

-- both forbidden terms (P02 P03): either or both
#guard (provisionVoidableByEmployee {employeePrimarilyResidesAndWorksInCA := true, requiredAsConditionOfEmployment := true, requiresOutOfStateAdjudication := true, deprivesCaliforniaLawProtection := true, contractDate := {year := 2018, month := 7, day := 4}} == true)

-- voidable and requested (P04): voided at employee's request
#guard (mustAdjudicateInCaliforniaUnderCaliforniaLaw {employeePrimarilyResidesAndWorksInCA := true, requiredAsConditionOfEmployment := true, requiresOutOfStateAdjudication := true, contractDate := {year := 2020, month := 3, day := 1}, employeeRequestedVoid := true} == true)

-- voidable not requested (P04): voidable only, not void
#guard (mustAdjudicateInCaliforniaUnderCaliforniaLaw {employeePrimarilyResidesAndWorksInCA := true, requiredAsConditionOfEmployment := true, requiresOutOfStateAdjudication := true, contractDate := {year := 2020, month := 3, day := 1}, employeeRequestedVoid := false} == false)

-- requested but represented (P04 P07): section does not apply
#guard (mustAdjudicateInCaliforniaUnderCaliforniaLaw {employeePrimarilyResidesAndWorksInCA := true, requiredAsConditionOfEmployment := true, requiresOutOfStateAdjudication := true, individuallyRepresentedByCounsel := true, contractDate := {year := 2020, month := 3, day := 1}, employeeRequestedVoid := true} == false)

-- requested but pre-2017 contract (P04 P08): section does not apply
#guard (mustAdjudicateInCaliforniaUnderCaliforniaLaw {employeePrimarilyResidesAndWorksInCA := true, requiredAsConditionOfEmployment := true, deprivesCaliforniaLawProtection := true, contractDate := {year := 2016, month := 12, day := 31}, employeeRequestedVoid := true} == false)

-- requested on effective date (P04 P08): on effective date
#guard (mustAdjudicateInCaliforniaUnderCaliforniaLaw {employeePrimarilyResidesAndWorksInCA := true, requiredAsConditionOfEmployment := true, deprivesCaliforniaLawProtection := true, contractDate := {year := 2017, month := 1, day := 1}, employeeRequestedVoid := true} == true)

-- requested, no violation (P04): nothing voidable
#guard (mustAdjudicateInCaliforniaUnderCaliforniaLaw {employeePrimarilyResidesAndWorksInCA := true, requiredAsConditionOfEmployment := true, contractDate := {year := 2020, month := 3, day := 1}, employeeRequestedVoid := true} == false)

end CaliforniaLaw.LAB.S925
