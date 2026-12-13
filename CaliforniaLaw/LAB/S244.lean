/-!
# Labor Code § 244

Status: **passed**

## The law

Stats. 2013, Ch. 577, Sec. 4 (SB 666, 2013-14 session). In force from 2014-01-01.

**P01** (a) An individual is not required to exhaust administrative remedies or procedures in order to bring a civil action under any provision of this code, unless that section under which the action is brought expressly requires exhaustion of an administrative remedy.

**P02** This subdivision shall not be construed to affect the requirements of Section 2699.3.

**P03** (b) Reporting or threatening to report an employee’s, former employee’s, or prospective employee’s suspected citizenship or immigration status, or the suspected citizenship or immigration status of a family member of the employee, former employee, or prospective employee, to a federal, state, or local agency because the employee, former employee, or prospective
employee exercises a right under the provisions of this code, the Government Code, or the Civil Code constitutes an adverse action for purposes of establishing a violation of an employee’s, former employee’s, or prospective employee’s rights.

**P04** As used in this subdivision, “family member” means a spouse, parent, sibling, child, uncle, aunt, niece, nephew, cousin, grandparent, or grandchild related by blood, adoption, marriage, or domestic partnership.
-/

/-!
## Choices made where the text is open

- P02: "shall not be construed to affect the requirements of Section 2699.3" is read as: if 2699.3 governs the action, exhaustion is required. The text of 2699.3 is not available here, so this is a plain reading.
- P03: "constitutes an adverse action for purposes of establishing a violation" is taken as a yes/no result. Whether an adverse action alone is a violation is not decided here.
- P03: the right exercised must be under the Labor Code, Government Code, or Civil Code; the header folds this into one yes/no field.
- P03: the "because" link is read as the header's single yes/no field; the causation standard (sole or motivating cause) is not in the text.
- P04: a family member of a listed person counts only if the relationship is one of the listed ones; the header encodes this in the subject kind.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says only that (a) does not affect §2699.3's requirements. The code treats governedBy2699_3 as requiring exhaustion. This is a fair reading, since §2699.3's content is outside the file.
- the family-member relation and its means (blood, adoption, marriage, domestic partnership) are folded into one enum value. This is fair.
-/

namespace CaliforniaLaw.LAB.S244

/-- Whose suspected status was reported or threatened (P03-P04). -/
inductive Subject where
  /-- A current employee. -/
  | employee
  /-- A former employee. -/
  | formerEmployee
  /-- A prospective employee. -/
  | prospectiveEmployee
  /-- A family member of one of those. The relation must be spouse, parent, sibling, child, uncle, aunt, niece, nephew, cousin, grandparent or grandchild, by blood, adoption, marriage or domestic partnership (P04). -/
  | familyMemberListedRelation
  /-- Someone else, including a relative not in that list or not related by those means. -/
  | other
  deriving DecidableEq, Repr

/-- A civil action, and/or a report or threat about immigration status (P01-P04). -/
structure Case where
  /-- Someone reported or threatened to report suspected citizenship or immigration status to a federal, state, or local agency (P03). -/
  reportedOrThreatened : Bool := false
  /-- Whose status it was (P03-P04). -/
  subject : Subject := Subject.other
  /-- It was done because the employee/former/prospective employee exercised a right under the Labor Code, Government Code, or Civil Code (P03). -/
  becauseExercisedRight : Bool := false
  /-- The Labor Code section under which the civil action is brought expressly requires exhausting an administrative remedy (P01). -/
  sectionExpresslyRequiresExhaustion : Bool := false
  /-- The action is one governed by the requirements of Labor Code 2699.3, which this section does not affect (P02). Defined elsewhere; one yes/no. -/
  governedBy2699_3 : Bool := false
  deriving DecidableEq, Repr

/-- Whether the report or threat counts as an adverse action for establishing a violation of the person's rights (P03-P04). -/
-- "Reporting or threatening to report an employee's, former employee's, or prospective employee's
-- suspected citizenship or immigration status, or the suspected citizenship or immigration status of
-- a family member of the employee, former employee, or prospective employee, to a federal, state, or
-- local agency because the employee, former employee, or prospective employee exercises a right
-- under the provisions of this code, the Government Code, or the Civil Code constitutes an adverse
-- action" and "'family member' means a spouse, parent, sibling, child, uncle, aunt, niece, nephew,
-- cousin, grandparent, or grandchild related by blood, adoption, marriage, or domestic partnership."
def isAdverseAction (c : Case) : Bool :=
  c.reportedOrThreatened && c.becauseExercisedRight && c.subject != Subject.other

/-- Whether the individual must exhaust administrative remedies before bringing the civil action: true if the section expressly requires it or 2699.3 governs (P01-P02). -/
-- "An individual is not required to exhaust administrative remedies or procedures in order to bring
-- a civil action under any provision of this code, unless that section under which the action is
-- brought expressly requires exhaustion of an administrative remedy. This subdivision shall not be
-- construed to affect the requirements of Section 2699.3."
def mustExhaustRemedies (c : Case) : Bool :=
  c.sectionExpresslyRequiresExhaustion || c.governedBy2699_3

#guard isAdverseAction { reportedOrThreatened := true, becauseExercisedRight := true, subject := Subject.employee }
#guard isAdverseAction { reportedOrThreatened := true, becauseExercisedRight := true, subject := Subject.formerEmployee }
#guard isAdverseAction { reportedOrThreatened := true, becauseExercisedRight := true, subject := Subject.prospectiveEmployee }
#guard isAdverseAction { reportedOrThreatened := true, becauseExercisedRight := true, subject := Subject.familyMemberListedRelation }
#guard !(isAdverseAction { reportedOrThreatened := true, becauseExercisedRight := true, subject := Subject.other })
#guard !(isAdverseAction { reportedOrThreatened := false, becauseExercisedRight := true, subject := Subject.employee })
#guard !(isAdverseAction { reportedOrThreatened := true, becauseExercisedRight := false, subject := Subject.employee })
#guard !(isAdverseAction {})
#guard !(mustExhaustRemedies {})
#guard mustExhaustRemedies { sectionExpresslyRequiresExhaustion := true }
#guard mustExhaustRemedies { governedBy2699_3 := true }
#guard mustExhaustRemedies { sectionExpresslyRequiresExhaustion := true, governedBy2699_3 := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employee reported for exercising right (P03): report of employee's status because of exercising a right
#guard (isAdverseAction {reportedOrThreatened := true, subject := Subject.employee, becauseExercisedRight := true} == true)

-- former employee threatened (P03): former employees covered
#guard (isAdverseAction {reportedOrThreatened := true, subject := Subject.formerEmployee, becauseExercisedRight := true} == true)

-- prospective employee (P03): prospective employees covered
#guard (isAdverseAction {reportedOrThreatened := true, subject := Subject.prospectiveEmployee, becauseExercisedRight := true} == true)

-- listed family member (P03 P04): family member's status covered
#guard (isAdverseAction {reportedOrThreatened := true, subject := Subject.familyMemberListedRelation, becauseExercisedRight := true} == true)

-- someone else (P03 P04): not an employee or listed family member
#guard (isAdverseAction {reportedOrThreatened := true, subject := Subject.other, becauseExercisedRight := true} == false)

-- not because of exercising a right (P03): causal link required
#guard (isAdverseAction {reportedOrThreatened := true, subject := Subject.employee, becauseExercisedRight := false} == false)

-- no report or threat (P03): nothing reported or threatened
#guard (isAdverseAction {reportedOrThreatened := false, subject := Subject.employee, becauseExercisedRight := true} == false)

-- family member, no causal link (P03 P04): causal link required
#guard (isAdverseAction {reportedOrThreatened := true, subject := Subject.familyMemberListedRelation, becauseExercisedRight := false} == false)

-- no exhaustion requirement (P01): not required unless the section expressly requires
#guard (mustExhaustRemedies {sectionExpresslyRequiresExhaustion := false, governedBy2699_3 := false} == false)

-- section expressly requires exhaustion (P01): express requirement
#guard (mustExhaustRemedies {sectionExpresslyRequiresExhaustion := true, governedBy2699_3 := false} == true)

-- 2699.3 governs (P02): 2699.3 requirements unaffected
#guard (mustExhaustRemedies {sectionExpresslyRequiresExhaustion := false, governedBy2699_3 := true} == true)

-- both (P01 P02): either suffices
#guard (mustExhaustRemedies {sectionExpresslyRequiresExhaustion := true, governedBy2699_3 := true} == true)

-- adverse-action facts don't affect exhaustion (P01 P03): no express requirement, no 2699.3
#guard (mustExhaustRemedies {reportedOrThreatened := true, subject := Subject.employee, becauseExercisedRight := true} == false)

end CaliforniaLaw.LAB.S244
