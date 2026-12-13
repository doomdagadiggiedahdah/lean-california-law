/-!
# Labor Code § 1174

Status: **passed**

## The law

Stats. 2011, Ch. 655, Sec. 7 (AB 469, 2011-12 session). In force from 2012-01-01.

**P01** Every person employing labor in this state shall:

**P02** (a) Furnish to the commission, at its request, reports or information that the commission requires to carry out this chapter.

**P03** The reports and information shall be verified if required by the commission or any member thereof.

**P04** (b) Allow any member of the commission or the employees of the Division of Labor Standards Enforcement free access to the place of business or employment of the person to secure any information or make any investigation that they are authorized by this chapter to ascertain or make.

**P05** The commission may inspect or make excerpts, relating to the employment of employees, from
the books, reports, contracts, payrolls, documents, or papers of the person.

**P06** (c) Keep a record showing the names and addresses of all employees employed and the ages of all minors.

**P07** (d) Keep, at a central location in the state or at the plants or establishments at which employees are employed, payroll records showing the hours worked daily by and the wages paid to, and the number of piece-rate units earned by and any applicable piece rate paid to, employees employed at the respective plants or establishments.

**P08** These records shall be kept in accordance with rules established for this purpose by the commission, but in any case shall be kept on file for not less than three years.

**P09** An employer shall not prohibit an employee from maintaining a personal record of hours worked, or, if paid on a piece-rate basis, piece-rate units earned.
-/

/-!
## Choices made where the text is open

- The payroll record duty (P07) is read as applying to every person employing labor in the state, because the header has no separate fact for "has employees at a plant or establishment". Confirm.
- P08 says records are kept under commission rules "but in any case" three years. The rule returns only the three-year floor; longer periods set by commission rules are not modelled.
- Header may lack a fact: whether the commission request is made by the commission or by a member (P02/P03). Not added.
-/

/-!
## Points a checker marked as unclear or missing

- verification (P03), access (P04-P05), the employee/minor records (P06), record location (P07), and the ban on stopping personal records (P09) are not modelled.
-/

namespace CaliforniaLaw.LAB.S1174

/-- Facts about a person and a commission request (LAB 1174). -/
structure Case where
  /-- The person employs labor in California (P01). -/
  employsLaborInState : Bool := false
  /-- The commission has requested a report or information (P02). -/
  commissionRequested : Bool := false
  /-- The commission requires that report or information to carry out this chapter (P02). -/
  requiredToCarryOutChapter : Bool := false
  deriving DecidableEq, Repr

/-- Must the person furnish the requested report or information to the commission? true = yes (P02). Does NOT cover verification. -/
-- P01: "Every person employing labor in this state shall:"
-- P02: "(a) Furnish to the commission, at its request, reports or information that the commission requires to carry out this chapter."
-- All three facts must hold (employer AND requested AND required for the chapter).
def mustFurnishReport (c : Case) : Bool :=
  c.employsLaborInState && c.commissionRequested && c.requiredToCarryOutChapter

/-- Minimum number of whole years the person must keep payroll records on file (P08); 0 if the person has no such duty. Does NOT cover any longer period set by commission rules. -/
-- P07: "(d) Keep ... payroll records showing the hours worked daily by and the wages paid to ... employees"
-- P08: "These records shall be kept in accordance with rules established ... by the commission, but in any case shall be kept on file for not less than three years."
-- The duty is read as applying to every person employing labor in the state.
def minPayrollRetentionYears (c : Case) : Nat :=
  if c.employsLaborInState then 3 else 0

#guard mustFurnishReport { employsLaborInState := true, commissionRequested := true, requiredToCarryOutChapter := true } == true
#guard mustFurnishReport { employsLaborInState := true, commissionRequested := true, requiredToCarryOutChapter := false } == false
#guard mustFurnishReport { employsLaborInState := true, commissionRequested := false, requiredToCarryOutChapter := true } == false
#guard mustFurnishReport { employsLaborInState := false, commissionRequested := true, requiredToCarryOutChapter := true } == false
#guard mustFurnishReport {} == false
#guard minPayrollRetentionYears { employsLaborInState := true } == 3
#guard minPayrollRetentionYears { employsLaborInState := false } == 0
#guard minPayrollRetentionYears {} == 0
#guard minPayrollRetentionYears { employsLaborInState := true, commissionRequested := true } == 3

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employer requested and required (P01 P02): all conditions of (a)
#guard (mustFurnishReport {employsLaborInState := true, commissionRequested := true, requiredToCarryOutChapter := true} == true)

-- no request (P02): duty arises at commission's request
#guard (mustFurnishReport {employsLaborInState := true, commissionRequested := false, requiredToCarryOutChapter := true} == false)

-- not required for chapter (P02): only info required to carry out chapter
#guard (mustFurnishReport {employsLaborInState := true, commissionRequested := true, requiredToCarryOutChapter := false} == false)

-- not an employer (P01): duty on persons employing labor in state
#guard (mustFurnishReport {employsLaborInState := false, commissionRequested := true, requiredToCarryOutChapter := true} == false)

-- nothing (P01 P02): no facts
#guard (mustFurnishReport {} == false)

-- employer only (P02): no request
#guard (mustFurnishReport {employsLaborInState := true} == false)

-- not employer not required (P01 P02): two missing
#guard (mustFurnishReport {employsLaborInState := false, commissionRequested := true} == false)

-- retention employer (P07 P08): not less than three years
#guard (minPayrollRetentionYears {employsLaborInState := true} == 3)

-- retention employer with request (P08): request irrelevant to retention
#guard (minPayrollRetentionYears {employsLaborInState := true, commissionRequested := true, requiredToCarryOutChapter := true} == 3)

-- retention non-employer (P01 P08): no duty
#guard (minPayrollRetentionYears {employsLaborInState := false} == 0)

-- retention not 2 (P08): three years
#guard (minPayrollRetentionYears {employsLaborInState := true} != 2)

-- retention not 4 (P08): minimum is three
#guard (minPayrollRetentionYears {employsLaborInState := true} != 4)

-- retention non-employer with request (P01): no duty
#guard (minPayrollRetentionYears {employsLaborInState := false, commissionRequested := true, requiredToCarryOutChapter := true} == 0)

end CaliforniaLaw.LAB.S1174
