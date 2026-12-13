/-!
# Labor Code § 232.5

Status: **passed**

## The law

Stats. 2002, Ch. 934, Sec. 2 (AB 2895, 2001-02 session). In force from 2003-01-01.

**P01** No employer may do any of the following:

**P02** (a) Require, as a condition of employment, that an employee refrain from disclosing information about the employer’s working conditions.

**P03** (b) Require an employee to sign a waiver or other document that purports to deny the employee the right to disclose information about the employer’s working conditions.

**P04** (c) Discharge, formally discipline, or otherwise discriminate against an employee who discloses information about the employer’s working conditions.

**P05** (d) This section is not intended to permit an employee to disclose proprietary information, trade secret information, or information that is otherwise subject to a legal privilege without the consent of his or her employer.
-/

/-!
## Choices made where the text is open

- Subdivision (d) is applied only to (c), as the header says. Does it also limit (a) and (b), for example a confidentiality condition covering trade secrets? I did not apply it to them.
- (d) says "not intended to permit", which is a statement of intent. I treat it as removing protection for unconsented disclosure of proprietary, trade secret or privileged information. A court could read it differently.
- "Because of" in (c): I require the adverse action to be because of the disclosure. The text of (c) does not say this expressly. The header supplies the fact.
- A non-disclosure condition (a) or waiver (b) combined with disclosed information that is proprietary/trade secret/privileged without consent: whether (d) also limits (a) or (b) is not said.
- Adverse action flagged "because of disclosure" while the employee is flagged as not having disclosed: inconsistent facts, outcome not settled by the text.
-/

/-!
## Points a checker marked as unclear or missing

- The code applies (d) only to (c), never to (a) or (b). (d) speaks of what an employee may disclose, so leaving a blanket gag or waiver about working conditions prohibited is a fair reading.
- 'otherwise discriminate against an employee who discloses' is read as requiring a causal link (adverseActionBecauseOfDisclosure). That is a fair reading.
- A single disclosure that mixes protected and proprietary information can be described by only one Bool.
-/

namespace CaliforniaLaw.LAB.S232_5

/-- Facts about an employer's conduct toward one employee about disclosing working conditions (LAB 232.5). -/
structure Case where
  /-- True if the employer requires, as a condition of employment, that the employee refrain from disclosing information about the employer's working conditions (P02). -/
  requiresNonDisclosureAsCondition : Bool := false
  /-- True if the employer requires the employee to sign a waiver or document purporting to deny the right to disclose such information (P03). -/
  requiresWaiver : Bool := false
  /-- True if the employee disclosed information about working conditions (P04). -/
  employeeDisclosed : Bool := false
  /-- True if the employer discharged, formally disciplined or otherwise discriminated against that employee (P04), for any reason. -/
  employerTookAdverseAction : Bool := false
  /-- True if the adverse action was taken because of the employee's disclosure (P04). False if it was for an unrelated reason, such as theft. -/
  adverseActionBecauseOfDisclosure : Bool := false
  /-- True if the information disclosed is proprietary information, trade secret information, or information subject to a legal privilege (P05). -/
  infoIsProprietaryTradeSecretOrPrivileged : Bool := false
  /-- True if the employer consented to the disclosure of that proprietary, trade secret or privileged information (P05). -/
  employerConsented : Bool := false
  deriving DecidableEq, Repr

/-- Violation of (a): "Require, as a condition of employment, that an employee refrain from
disclosing information about the employer's working conditions." -/
def violatesA (c : Case) : Bool := c.requiresNonDisclosureAsCondition

/-- Violation of (b): "Require an employee to sign a waiver or other document that purports to
deny the employee the right to disclose information about the employer's working conditions." -/
def violatesB (c : Case) : Bool := c.requiresWaiver

/-- Violation of (c): "Discharge, formally discipline, or otherwise discriminate against an
employee who discloses information about the employer's working conditions."
(d): "This section is not intended to permit an employee to disclose proprietary information,
trade secret information, or information that is otherwise subject to a legal privilege without
the consent of his or her employer." Reading (per header): such an unconsented disclosure is not
protected, so adverse action for it is not counted under (c). Action must be because of the
disclosure. -/
def violatesC (c : Case) : Bool :=
  c.employeeDisclosed && c.employerTookAdverseAction && c.adverseActionBecauseOfDisclosure
    && !(c.infoIsProprietaryTradeSecretOrPrivileged && !c.employerConsented)

/-- How many of the prohibitions (a), (b), (c) the employer violated, 0 to 3. Under (d), a disclosure of proprietary, trade secret or privileged information without the employer's consent is not protected, so adverse action for it is not counted under (c). It does NOT cover remedies or penalties. -/
-- "No employer may do any of the following:" (a), (b), (c) each count one; (d) limits (c).
def violationCount (c : Case) : Nat :=
  (if violatesA c then 1 else 0) + (if violatesB c then 1 else 0) + (if violatesC c then 1 else 0)

#guard violationCount {} == 0
#guard violationCount { requiresNonDisclosureAsCondition := true } == 1
#guard violationCount { requiresWaiver := true } == 1
#guard violationCount { requiresNonDisclosureAsCondition := true, requiresWaiver := true } == 2
#guard violationCount { employeeDisclosed := true, employerTookAdverseAction := true, adverseActionBecauseOfDisclosure := true } == 1
#guard violationCount { requiresNonDisclosureAsCondition := true, requiresWaiver := true, employeeDisclosed := true, employerTookAdverseAction := true, adverseActionBecauseOfDisclosure := true } == 3
#guard violationCount { employeeDisclosed := true, employerTookAdverseAction := true, adverseActionBecauseOfDisclosure := true, infoIsProprietaryTradeSecretOrPrivileged := true } == 0
#guard violationCount { employeeDisclosed := true, employerTookAdverseAction := true, adverseActionBecauseOfDisclosure := true, infoIsProprietaryTradeSecretOrPrivileged := true, employerConsented := true } == 1
#guard violationCount { employeeDisclosed := true, employerTookAdverseAction := true, adverseActionBecauseOfDisclosure := false } == 0
#guard violationCount { employeeDisclosed := false, employerTookAdverseAction := true, adverseActionBecauseOfDisclosure := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing done (P01): no prohibited act
#guard (violationCount {} == 0)

-- non-disclosure as condition only (P02): (a)
#guard (violationCount {requiresNonDisclosureAsCondition := true} == 1)

-- waiver only (P03): (b)
#guard (violationCount {requiresWaiver := true} == 1)

-- condition and waiver (P02 P03): (a) and (b)
#guard (violationCount {requiresNonDisclosureAsCondition := true, requiresWaiver := true} == 2)

-- fired for disclosure (P04): (c)
#guard (violationCount {employeeDisclosed := true, employerTookAdverseAction := true, adverseActionBecauseOfDisclosure := true} == 1)

-- all three (P02 P03 P04): (a), (b), (c)
#guard (violationCount {requiresNonDisclosureAsCondition := true, requiresWaiver := true, employeeDisclosed := true, employerTookAdverseAction := true, adverseActionBecauseOfDisclosure := true} == 3)

-- fired for unrelated reason (P04): adverse action not because of disclosure
#guard (violationCount {employeeDisclosed := true, employerTookAdverseAction := true, adverseActionBecauseOfDisclosure := false} == 0)

-- disclosed, no adverse action (P04): no discharge, discipline or discrimination
#guard (violationCount {employeeDisclosed := true} == 0)

-- adverse action, no disclosure (P04): (c) protects employees who disclose
#guard (violationCount {employerTookAdverseAction := true} == 0)

-- fired for trade secret disclosure without consent (P04 P05): (d) does not permit disclosure of trade secrets without consent
#guard (violationCount {employeeDisclosed := true, employerTookAdverseAction := true, adverseActionBecauseOfDisclosure := true, infoIsProprietaryTradeSecretOrPrivileged := true} == 0)

-- fired for trade secret disclosure with consent (P04 P05): with employer consent the (d) carve-out does not apply
#guard (violationCount {employeeDisclosed := true, employerTookAdverseAction := true, adverseActionBecauseOfDisclosure := true, infoIsProprietaryTradeSecretOrPrivileged := true, employerConsented := true} == 1)

-- consent flag on ordinary info (P04 P05): info not proprietary, (c) applies
#guard (violationCount {employeeDisclosed := true, employerTookAdverseAction := true, adverseActionBecauseOfDisclosure := true, employerConsented := true} == 1)

-- all three, consented privileged info (P02 P03 P04 P05): consent removes the (d) carve-out
#guard (violationCount {requiresNonDisclosureAsCondition := true, requiresWaiver := true, employeeDisclosed := true, employerTookAdverseAction := true, adverseActionBecauseOfDisclosure := true, infoIsProprietaryTradeSecretOrPrivileged := true, employerConsented := true} == 3)

-- condition plus unrelated firing (P02 P04): only (a); firing not because of disclosure
#guard (violationCount {requiresNonDisclosureAsCondition := true, employeeDisclosed := true, employerTookAdverseAction := true} == 1)

-- waiver plus retaliation (P03 P04): (b) and (c)
#guard (violationCount {requiresWaiver := true, employeeDisclosed := true, employerTookAdverseAction := true, adverseActionBecauseOfDisclosure := true} == 2)

end CaliforniaLaw.LAB.S232_5
