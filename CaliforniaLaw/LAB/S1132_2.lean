/-!
# Labor Code § 1132.2

Status: **passed**

## The law

Stats. 1994, Ch. 1010, Sec. 180 (SB 2053, 1993-94 session). In force from 1995-01-01.

**P01** “Employer” means a person, partnership, firm, corporation, association, or other entity, which employs any person or persons to perform services for a wage or salary, and includes any person, partnership, firm, corporation, limited liability company, association or other entity acting as an agent of an employer, directly or indirectly.
-/

/-!
## Choices made where the text is open

- An agent counts as an employer under "includes" whether or not the principal actually is an employer; the header flag only says the entity acts as an agent of an employer. Confirm this is intended.
-/

/-!
## Points a checker marked as unclear or missing

- the entity-type lists end in 'or other entity', so they are effectively open; the code ignores entity type, which matches the words.
- the result is returned as Nat 1/0 rather than Bool; the meaning is the same.
-/

namespace CaliforniaLaw.LAB.S1132_2

/-- Facts about whether an entity is an "employer". -/
structure Case where
  /-- The entity (person, partnership, firm, corporation, LLC, association, or other entity) employs one or more persons to perform services for a wage or salary (P01). -/
  employsForWageOrSalary : Bool := false
  /-- The entity acts, directly or indirectly, as an agent of an employer (P01). -/
  actsAsAgentOfEmployer : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the entity is an "employer" under this definition, else 0. Covers only this definition, not any duties of employers. -/
-- "'Employer' means a person, partnership, firm, corporation, association, or other entity, which
-- employs any person or persons to perform services for a wage or salary, and includes any person,
-- ... or other entity acting as an agent of an employer, directly or indirectly."
-- Either limb is enough.
def isEmployer (c : Case) : Nat :=
  if c.employsForWageOrSalary || c.actsAsAgentOfEmployer then 1 else 0

#guard isEmployer {} = 0
#guard isEmployer { employsForWageOrSalary := true } = 1
#guard isEmployer { actsAsAgentOfEmployer := true } = 1
#guard isEmployer { employsForWageOrSalary := true, actsAsAgentOfEmployer := true } = 1
#guard isEmployer { employsForWageOrSalary := false, actsAsAgentOfEmployer := false } = 0
#guard isEmployer { actsAsAgentOfEmployer := false, employsForWageOrSalary := true } = 1
#guard isEmployer { actsAsAgentOfEmployer := true, employsForWageOrSalary := false } = 1
#guard isEmployer {} + 1 = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- neither employs nor agent (P01): no employment for wage or salary and not acting as agent of an employer
#guard (isEmployer {} == 0)

-- employs for wage (P01): entity which employs persons for a wage or salary is an employer
#guard (isEmployer {employsForWageOrSalary := true} == 1)

-- agent of employer only (P01): includes any entity acting as an agent of an employer
#guard (isEmployer {actsAsAgentOfEmployer := true} == 1)

-- both employs and agent (P01): either ground suffices; result is still 1
#guard (isEmployer {employsForWageOrSalary := true, actsAsAgentOfEmployer := true} == 1)

-- neither, explicit fields (P01): neither condition met
#guard (isEmployer {employsForWageOrSalary := false, actsAsAgentOfEmployer := false} == 0)

-- employs, explicitly not agent (P01): employing for wage is enough without agency
#guard (isEmployer {employsForWageOrSalary := true, actsAsAgentOfEmployer := false} == 1)

-- agent, explicitly not employing (P01): agent of an employer is included even if it employs nobody itself
#guard (isEmployer {employsForWageOrSalary := false, actsAsAgentOfEmployer := true} == 1)

-- neither via decide (P01): not an employer
#guard (decide (isEmployer {} = 0))

-- neither is not 1 (P01): not an employer
#guard (isEmployer {} != 1)

-- both not counted twice (P01): the function returns 1 or 0, not a count of grounds
#guard (decide (isEmployer {employsForWageOrSalary := true, actsAsAgentOfEmployer := true} = 1))

-- agent via decide (P01): acting directly or indirectly as agent of an employer
#guard (decide (isEmployer {actsAsAgentOfEmployer := true} = 1))

-- employs is not 0 (P01): employs persons for wage or salary
#guard (isEmployer {employsForWageOrSalary := true} != 0)

end CaliforniaLaw.LAB.S1132_2
