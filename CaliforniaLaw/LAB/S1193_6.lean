/-!
# Labor Code § 1193.6

Status: **passed**

## The law

Stats. 1992, Ch. 427, Sec. 119 (AB 3355, 1991-92 session). In force from 1993-01-01.

**P01** (a) The department or division may, with or without the consent of the employee or employees affected, commence and prosecute a civil action to recover unpaid minimum wages or unpaid overtime compensation, including interest thereon, owing to any employee under this chapter or the orders of the commission, and, in addition to these wages, compensation, and interest, shall be awarded reasonable attorney’s fees, and costs of suit.

**P02** The consent of any employee to the bringing of this action shall constitute a waiver on the part of the employee of his or her cause of action under Section 1194 unless the action is dismissed without prejudice by the department or the division.

**P03** (b) The amendments made to this section by Chapter 825 of the Statutes of 1991 shall apply only to civil actions commenced on or after January 1, 1992.
-/

/-!
## Choices made where the text is open

- Does the waiver by consent arise only when the action is brought by the department? I assumed yes; employee consent in a non-department action changes nothing.
- "Shall be awarded" fees and costs: I add them whenever the action is brought by the department and sums are owing, regardless of whether the department wins; the section does not say what happens if no wages are recovered.
- If the sums are not owing under the chapter or orders, I return 0 for the award, following the header.
- Employee consent when the action was not brought by the department: P02 speaks only of "this action".
-/

/-!
## Points a checker marked as unclear or missing

- P01 says fees and costs 'shall be awarded' without an explicit condition that the department prevail; the code awards whatever amounts are entered whenever the department brings the action for sums owing, which is a fair reading.
- The waiver in P02 is limited by the code to actions brought by the department; 'this action' refers to the P01 department action, so this is a fair reading.
- P03 (Chapter 825 of 1991 amendments apply only to actions commenced on or after 1992-01-01) has no date field; the section text does not say which parts were amended, so its effect on the outputs cannot be expressed or tested.
-/

namespace CaliforniaLaw.LAB.S1193_6

/-- Facts about a civil action by the labor department or division for unpaid wages (LAB 1193.6). -/
structure Case where
  /-- The action is brought by the department or division, not by the employee (P01). -/
  broughtByDepartment : Bool := false
  /-- The unpaid sums are owing under this chapter or the orders of the commission (P01). -/
  owingUnderChapterOrOrders : Bool := true
  /-- Unpaid minimum wages owing to the employee, in cents (P01). -/
  unpaidMinimumWageCents : Nat := 0
  /-- Unpaid overtime compensation owing to the employee, in cents (P01). -/
  unpaidOvertimeCents : Nat := 0
  /-- Interest on those unpaid amounts, in cents (P01). -/
  interestCents : Nat := 0
  /-- Reasonable attorney's fees, in cents (P01). -/
  attorneyFeesCents : Nat := 0
  /-- Costs of suit, in cents (P01). -/
  costsCents : Nat := 0
  /-- The employee consented to the bringing of the action (P02). -/
  employeeConsented : Bool := false
  /-- The department or division dismissed the action without prejudice (P02). -/
  dismissedWithoutPrejudice : Bool := false
  deriving DecidableEq, Repr

/-- Total cents awarded in the department's action: unpaid minimum wages plus overtime plus interest plus attorney's fees plus costs (P01); 0 if not brought by the department or the sums are not owing under the chapter or orders.
Does NOT cover other penalties. -/
-- (a) "... commence and prosecute a civil action to recover unpaid minimum wages or unpaid overtime compensation,
--   including interest thereon, owing to any employee under this chapter or the orders of the commission, and, in
--   addition to these wages, compensation, and interest, shall be awarded reasonable attorney's fees, and costs of suit."
def total_award_cents (c : Case) : Nat :=
  if c.broughtByDepartment && c.owingUnderChapterOrOrders then
    c.unpaidMinimumWageCents + c.unpaidOvertimeCents + c.interestCents + c.attorneyFeesCents + c.costsCents
  else 0

/-- 1 if the employee still has a cause of action under Section 1194, else 0. Consent to the department's action waives it unless the action is dismissed without prejudice (P02). -/
-- "The consent of any employee to the bringing of this action shall constitute a waiver on the part of the
--   employee of his or her cause of action under Section 1194 unless the action is dismissed without prejudice
--   by the department or the division."
-- Reading: the waiver only arises when the action is brought by the department (see the open points above).
def employee_keeps_section_1194_claim (c : Case) : Nat :=
  if c.broughtByDepartment && c.employeeConsented && !c.dismissedWithoutPrejudice then 0 else 1

-- Tests
#guard total_award_cents ({ broughtByDepartment := true, unpaidMinimumWageCents := 100, unpaidOvertimeCents := 200, interestCents := 10, attorneyFeesCents := 20, costsCents := 5 } : Case) = 335
#guard total_award_cents ({ broughtByDepartment := true } : Case) = 0
#guard total_award_cents ({ broughtByDepartment := false, unpaidMinimumWageCents := 100 } : Case) = 0
#guard total_award_cents ({ broughtByDepartment := true, owingUnderChapterOrOrders := false, unpaidMinimumWageCents := 100 } : Case) = 0
#guard total_award_cents ({ broughtByDepartment := true, unpaidOvertimeCents := 1 } : Case) = 1
#guard employee_keeps_section_1194_claim ({ broughtByDepartment := true } : Case) = 1
#guard employee_keeps_section_1194_claim ({ broughtByDepartment := true, employeeConsented := true } : Case) = 0
#guard employee_keeps_section_1194_claim ({ broughtByDepartment := true, employeeConsented := true, dismissedWithoutPrejudice := true } : Case) = 1
#guard employee_keeps_section_1194_claim ({ broughtByDepartment := false, employeeConsented := true } : Case) = 1
#guard employee_keeps_section_1194_claim ({ broughtByDepartment := true, dismissedWithoutPrejudice := true } : Case) = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- full award (P01): 10000+5000+300+2000+700
#guard (total_award_cents {broughtByDepartment := true, unpaidMinimumWageCents := 10000, unpaidOvertimeCents := 5000, interestCents := 300, attorneyFeesCents := 2000, costsCents := 700} == 18000)

-- not by department (P01): not a department action
#guard (total_award_cents {unpaidMinimumWageCents := 10000, unpaidOvertimeCents := 5000, interestCents := 300, attorneyFeesCents := 2000, costsCents := 700} == 0)

-- not owing under chapter (P01): must be owing under chapter or orders
#guard (total_award_cents {broughtByDepartment := true, owingUnderChapterOrOrders := false, unpaidMinimumWageCents := 10000} == 0)

-- overtime only plus fees (P01): 4321+1000+79
#guard (total_award_cents {broughtByDepartment := true, unpaidOvertimeCents := 4321, attorneyFeesCents := 1000, costsCents := 79} == 5400)

-- without consent (P01): with or without consent
#guard (total_award_cents {broughtByDepartment := true, unpaidMinimumWageCents := 100, employeeConsented := false} == 100)

-- with consent (P01): consent does not change award
#guard (total_award_cents {broughtByDepartment := true, unpaidMinimumWageCents := 100, employeeConsented := true} == 100)

-- all zero (P01): nothing owing
#guard (total_award_cents {broughtByDepartment := true} == 0)

-- no consent keeps claim (P02): no waiver
#guard (employee_keeps_section_1194_claim {broughtByDepartment := true} == 1)

-- consent waives (P02): waiver
#guard (employee_keeps_section_1194_claim {broughtByDepartment := true, employeeConsented := true} == 0)

-- consent, dismissed without prejudice (P02): exception
#guard (employee_keeps_section_1194_claim {broughtByDepartment := true, employeeConsented := true, dismissedWithoutPrejudice := true} == 1)

-- no consent, dismissed (P02): no waiver
#guard (employee_keeps_section_1194_claim {broughtByDepartment := true, dismissedWithoutPrejudice := true} == 1)

-- consent, large award (P02): waiver regardless of amount
#guard (employee_keeps_section_1194_claim {broughtByDepartment := true, employeeConsented := true, unpaidMinimumWageCents := 50000} == 0)

end CaliforniaLaw.LAB.S1193_6
