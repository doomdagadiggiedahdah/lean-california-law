/-!
# Labor Code § 232

Status: **passed**

## The law

Stats. 2002, Ch. 934, Sec. 1 (AB 2895, 2001-02 session). In force from 2003-01-01.

**P01** No employer may do any of the following:

**P02** (a) Require, as a condition of employment, that an employee refrain from disclosing the amount of his or her wages.

**P03** (b) Require an employee to sign a waiver or other document that purports to deny the employee the right to disclose the amount of his or her wages.

**P04** (c) Discharge, formally discipline, or otherwise discriminate against an employee who discloses the amount of his or her wages.
-/

/-!
## Choices made where the text is open

- Does (c) require that the discharge, discipline or discrimination be because of the disclosure? The text says only "an employee who discloses". I chose the plain wording: no causation needed, so retaliationAgainstDiscloser is ignored. If causation is required, the rule should also check that field.
- Is "formally discipline" in (c) different from "otherwise discriminate"? The model treats all as employerRetaliated.
- If the employee disclosed and the employer retaliated, but the retaliation is not because of the disclosure (retaliationAgainstDiscloser = false): P04 does not say "because", so whether (c) is violated can be read either way.
-/

/-!
## Points a checker marked as unclear or missing

- P04 has no 'because'. The code needs only disclosure plus an adverse act against the employee who disclosed, and ignores retaliationAgainstDiscloser. That is the literal reading and a fair choice.
- The section is limited to disclosing the amount of the employee's own wages ('his or her wages'). The Bool fields assume that scope and cannot express disclosure of someone else's wages, which this section does not cover.
-/

namespace CaliforniaLaw.LAB.S232

/-- Facts about an employer's conduct toward one employee about disclosing wages (LAB 232). -/
structure Case where
  /-- True if the employer requires, as a condition of employment, that the employee refrain from disclosing the amount of their wages (P02). -/
  requiresNonDisclosureAsCondition : Bool := false
  /-- True if the employer requires the employee to sign a waiver or other document that purports to deny the right to disclose the amount of their wages (P03). -/
  requiresWaiver : Bool := false
  /-- True if the employee disclosed the amount of their wages (P04). -/
  employeeDisclosed : Bool := false
  /-- True if the employer discharged, formally disciplined or otherwise discriminated against that employee (P04). -/
  employerRetaliated : Bool := false
  /-- True if the discharge, discipline or discrimination is because of the disclosure. The section does not say "because", but only an employee who disclosed is covered (P04). -/
  retaliationAgainstDiscloser : Bool := false
  deriving DecidableEq, Repr

/-- How many of the three prohibitions (a), (b), (c) the employer violated, 0 to 3. It does NOT cover remedies or penalties. -/
/-
  P02: "(a) Require, as a condition of employment, that an employee refrain from disclosing the
  amount of his or her wages."
  P03: "(b) Require an employee to sign a waiver or other document that purports to deny the
  employee the right to disclose the amount of his or her wages."
  P04: "(c) Discharge, formally discipline, or otherwise discriminate against an employee who
  discloses the amount of his or her wages."
  Plainest reading of (c): the text has no "because", so it needs only that the employee disclosed
  and the employer discharged/disciplined/discriminated against that employee. The field
  retaliationAgainstDiscloser is not required (see the open points above).
-/
def violationCount (c : Case) : Nat :=
  (if c.requiresNonDisclosureAsCondition then 1 else 0)
  + (if c.requiresWaiver then 1 else 0)
  + (if c.employeeDisclosed && c.employerRetaliated then 1 else 0)

-- Tests
#guard violationCount {} = 0
#guard violationCount { requiresNonDisclosureAsCondition := true } = 1
#guard violationCount { requiresWaiver := true } = 1
#guard violationCount { employeeDisclosed := true, employerRetaliated := true } = 1
#guard violationCount { employerRetaliated := true } = 0
#guard violationCount { employeeDisclosed := true } = 0
#guard violationCount { requiresNonDisclosureAsCondition := true, requiresWaiver := true } = 2
#guard violationCount { requiresNonDisclosureAsCondition := true, requiresWaiver := true, employeeDisclosed := true, employerRetaliated := true } = 3

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing (P01): no prohibited act
#guard (violationCount {} == 0)

-- condition of employment only (P02): (a)
#guard (violationCount {requiresNonDisclosureAsCondition := true} == 1)

-- waiver only (P03): (b)
#guard (violationCount {requiresWaiver := true} == 1)

-- retaliation for disclosure only (P04): (c)
#guard (violationCount {employeeDisclosed := true, employerRetaliated := true, retaliationAgainstDiscloser := true} == 1)

-- a and b (P02 P03): (a)+(b)
#guard (violationCount {requiresNonDisclosureAsCondition := true, requiresWaiver := true} == 2)

-- a and c (P02 P04): (a)+(c)
#guard (violationCount {requiresNonDisclosureAsCondition := true, employeeDisclosed := true, employerRetaliated := true, retaliationAgainstDiscloser := true} == 2)

-- b and c (P03 P04): (b)+(c)
#guard (violationCount {requiresWaiver := true, employeeDisclosed := true, employerRetaliated := true, retaliationAgainstDiscloser := true} == 2)

-- all three (P02 P03 P04): all
#guard (violationCount {requiresNonDisclosureAsCondition := true, requiresWaiver := true, employeeDisclosed := true, employerRetaliated := true, retaliationAgainstDiscloser := true} == 3)

-- disclosed, no retaliation (P04): no discharge/discipline/discrimination
#guard (violationCount {employeeDisclosed := true} == 0)

-- retaliated, but employee never disclosed (P04): (c) covers only an employee who discloses
#guard (violationCount {employerRetaliated := true} == 0)

-- a and b, employee disclosed but not retaliated (P02 P03 P04): (c) not met
#guard (violationCount {requiresNonDisclosureAsCondition := true, requiresWaiver := true, employeeDisclosed := true} == 2)

-- waiver, retaliation against non-discloser (P03 P04): only (b)
#guard (violationCount {requiresWaiver := true, employerRetaliated := true} == 1)

end CaliforniaLaw.LAB.S232
