/-!
# Labor Code § 1102.5

Status: **passed**

## The law

Stats. 2023, Ch. 612, Sec. 2 (SB 497, 2023-24 session). In force from 2024-01-01.

**P01** (a) An employer, or any person acting on behalf of the employer, shall not make, adopt, or enforce any rule, regulation, or policy preventing an employee from disclosing information to a government or law enforcement agency, to a person with authority over the employee, or to another employee who has authority to investigate, discover, or correct the violation or noncompliance, or from providing information to, or testifying before, any public body conducting an investigation, hearing, or inquiry, if the employee has reasonable cause to believe that the information discloses a violation of state or federal statute, or a violation of or noncompliance with a local, state, or federal rule or regulation, regardless of whether disclosing the information is part of the employee’s job duties.

**P02** (b) An employer, or any person acting on behalf of the employer, shall not retaliate against an employee for disclosing information, or because the employer believes that the employee disclosed or may disclose information, to a government or law enforcement agency, to a person with authority over the employee or another employee who has the authority to investigate, discover, or correct the violation or noncompliance, or for providing information to, or testifying before, any public body conducting an investigation, hearing, or inquiry, if the employee has reasonable cause to believe that the information discloses a violation of state or federal statute, or a violation of or noncompliance with a local, state, or federal rule or regulation, regardless of whether disclosing the information is part of the employee’s job duties.

**P03** (c) An employer, or any person acting on behalf of the
employer, shall not retaliate against an employee for refusing to participate in an activity that would result in a violation of state or federal statute, or a violation of or noncompliance with a local, state, or federal rule or regulation.

**P04** (d) An employer, or any person acting on behalf of the employer, shall not retaliate against an employee for having exercised their rights under subdivision (a), (b), or (c) in any former employment.

**P05** (e) A report made by an employee of a government agency to their employer is a disclosure of information to a government or law enforcement agency pursuant to subdivisions (a) and (b).

**P06** (f) (1) In addition to other remedies available, an employer is liable for a civil penalty not exceeding ten thousand dollars ($10,000) per employee for each violation of this
section to be awarded to the employee who was retaliated against.

**P07** (2) In assessing this penalty, the Labor Commissioner shall consider the nature and seriousness of the violation based on the evidence obtained during the course of the investigation.

**P08** The Labor Commissioner’s consideration of the nature and seriousness of the violation shall include, but is not limited to, the type of violation, the economic or mental harm suffered, and the chilling effect on the exercise of employment rights in the workplace, and shall be considered to the extent evidence obtained during the investigation concerned any of these or other relevant factors.

**P09** (g) This section does not apply to rules, regulations, or policies that implement, or to actions by employers against employees who violate, the confidentiality of the lawyer-client privilege of Article 3 (commencing with Section 950) of, or the
physician-patient privilege of Article 6 (commencing with Section 990) of, Chapter 4 of Division 8 of the Evidence Code, or trade secret information.

**P10** (h) An employer, or a person acting on behalf of the employer, shall not retaliate against an employee because the employee is a family member of a person who has, or is perceived to have, engaged in any acts protected by this section.

**P11** (i) For purposes of this section, “employer” or “a person acting on behalf of the employer” includes, but is not limited to, a client employer as defined in paragraph (1) of subdivision (a) of Section 2810.3 and an employer listed in subdivision (b) of Section 6400.

**P12** (j) The court is authorized to award reasonable attorney’s fees to a plaintiff who brings a successful action for a violation of these
provisions.
-/

/-!
## Choices made where the text is open

- (d) protects "rights under (a), (b), or (c)" in a former employment. Does the reasonable-cause requirement of (a)/(b) carry over? I assumed it does not, so every former-employment retaliation counts.
- (g) says the section "does not apply" to the privilege and trade-secret cases. I applied it to every employer act, including retaliation under (c) and (h). Is that intended?
- (g) says "actions by employers against employees who violate" a privilege or trade secret. I take the header flag privilegeOrTradeSecretException to cover both the rule case and the action case.
- (b) also covers an employer who believes the employee "may disclose". I assume the header's `disclosure` protection includes that belief. I don't check separately that the employer believed it.
- (e) says a report by a government-agency employee to their employer counts as a disclosure to a government agency. I take it to be inside the `disclosure` protection value, so I model no separate rule for it.
- The retaliation-and-disclosure case needs reasonable cause. The header says reasonableCause applies to disclosure protection only, so I don't require it for refusal, former employment or family member.
- Header fact possibly missing: whether the person is an "employer" or acts on its behalf (P11), and whether the employee is a family member of a person who engaged in protected acts. The latter is folded into `familyMember`.
- The penalty is the maximum and uses violationCount × $10,000. P06 says "per employee for each violation" and I assume violationCount already counts those pairs.
- Whether reasonableCause has to be true for the formerEmployment (P04) and familyMember (P10) protections. P04 refers back to rights under (a)–(c), and P10 refers to acts by another person. Cases were written only with reasonableCause = true.
- A policyPreventingDisclosure act combined with refusal, formerEmployment or familyMember protection. P01 covers only policies that prevent disclosure.
- The penalty in (f)(1) applies to the employee "who was retaliated against", so it's unclear whether a policy violation under (a) with no retaliation produces a penalty.
- The privilege/trade-secret exception combined with refusal protection. The exception is worded around rules and actions against employees who breach confidentiality.
-/

/-!
## Points a checker marked as unclear or missing

- P09 (g) excludes rules that implement privilege or trade-secret confidentiality, and actions against employees who violate it. The code collapses both into one flag that turns off every prohibition. That is a reasonable simplification.
- P06 awards the penalty 'to the employee who was retaliated against'. The code also computes a maximum penalty for a policy violation under (a), where nobody need have been retaliated against. 'Each violation of this section' supports the code.
- The recipient of the disclosure (agency, supervisor, investigating employee, public body) is not modeled. The code assumes it is a qualifying recipient. P05 (a government employee reporting to their own employer) is likewise folded into the 'disclosure' protection.
- Who counts as an employer (P11), the Labor Commissioner's factors (P07-P08), and attorney's fees (P12) are not modeled.
-/

namespace CaliforniaLaw.LAB.S1102_5

/-- What the employer did (P01-P04, P10). -/
inductive EmployerAct where
  /-- Made, adopted or enforced a rule/policy preventing disclosure (P01). -/
  | policyPreventingDisclosure
  /-- Retaliated against the employee (P02-P04, P10). -/
  | retaliation
  /-- Something else. -/
  | other
  deriving DecidableEq, Repr

/-- Why the employee was (allegedly) protected (P02-P05, P10). -/
inductive Protection where
  /-- Employee disclosed, or employer believed they disclosed or may disclose, information to a government or law enforcement agency, a person with authority over them, or an employee able to investigate or correct it, or gave information or testified to a public body (P01-P02, P05). -/
  | disclosure
  /-- Employee refused to participate in an activity that would violate a statute, rule or regulation (P03). -/
  | refusal
  /-- Employee exercised these rights in a former employment (P04). -/
  | formerEmployment
  /-- Employee is a family member of a person who did, or is perceived to have done, protected acts (P10). -/
  | familyMember
  /-- None of these. -/
  | none
  deriving DecidableEq, Repr

/-- Facts of a whistleblower situation (P01-P12). -/
structure Case where
  /-- The employer's act (P01-P04). -/
  act : EmployerAct := .other
  /-- The protection claimed (P01-P04, P10). -/
  protection : Protection := .none
  /-- Employee has reasonable cause to believe the information discloses a violation of or noncompliance with a statute, rule or regulation (state, federal or local). Applies to disclosure protection (P01-P02). -/
  reasonableCause : Bool := false
  /-- The rule or action implements or enforces lawyer-client privilege, physician-patient privilege, or protects trade secret information (P09). -/
  privilegeOrTradeSecretException : Bool := false
  /-- Number of employees retaliated against, counting each violation: total number of (employee, violation) pairs (P06). -/
  violationCount : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the employer's conduct is prohibited by this section (P01-P04, P09-P10). Does NOT cover penalties, fees or who counts as employer. -/
-- (a) "shall not make, adopt, or enforce any rule, regulation, or policy preventing an employee from
-- disclosing information ... if the employee has reasonable cause to believe ..."
-- (b) "shall not retaliate against an employee for disclosing information, or because the employer
-- believes that the employee disclosed or may disclose ... if the employee has reasonable cause ..."
-- (c) "shall not retaliate against an employee for refusing to participate in an activity that would
-- result in a violation ..." (no reasonable-cause condition in the text)
-- (d) "shall not retaliate ... for having exercised their rights under subdivision (a), (b), or (c)
-- in any former employment." Plainest reading: no extra reasonable-cause requirement (see questions).
-- (h) "shall not retaliate against an employee because the employee is a family member of a person
-- who has, or is perceived to have, engaged in any acts protected by this section."
-- (g) "This section does not apply to rules, regulations, or policies that implement, or to actions
-- by employers against employees who violate, the confidentiality of the lawyer-client privilege ...
-- or the physician-patient privilege ..., or trade secret information." Applied to every act.
def isProhibited (c : Case) : Bool :=
  if c.privilegeOrTradeSecretException then false
  else
    match c.act, c.protection with
    | .policyPreventingDisclosure, .disclosure => c.reasonableCause
    | .retaliation, .disclosure => c.reasonableCause
    | .retaliation, .refusal => true
    | .retaliation, .formerEmployment => true
    | .retaliation, .familyMember => true
    | _, _ => false

/-- Maximum civil penalty in cents the employer is liable for under (f)(1): $10,000 (1,000,000 cents) per employee per violation, times violationCount, only if the conduct is prohibited; else 0. Does NOT cover attorney's fees (P12) or the actual amount the Labor Commissioner assesses. -/
-- "a civil penalty not exceeding ten thousand dollars ($10,000) per employee for each violation"
def maxCivilPenaltyCents (c : Case) : Nat :=
  if isProhibited c then c.violationCount * 1000000 else 0

#guard isProhibited { act := .policyPreventingDisclosure, protection := .disclosure, reasonableCause := true } == true
#guard isProhibited { act := .policyPreventingDisclosure, protection := .disclosure, reasonableCause := false } == false
#guard isProhibited { act := .retaliation, protection := .disclosure, reasonableCause := true } == true
#guard isProhibited { act := .retaliation, protection := .disclosure, reasonableCause := false } == false
#guard isProhibited { act := .retaliation, protection := .refusal } == true
#guard isProhibited { act := .retaliation, protection := .formerEmployment } == true
#guard isProhibited { act := .retaliation, protection := .familyMember } == true
#guard isProhibited { act := .retaliation, protection := .none } == false
#guard isProhibited { act := .other, protection := .disclosure, reasonableCause := true } == false
#guard isProhibited { act := .retaliation, protection := .refusal, privilegeOrTradeSecretException := true } == false
#guard maxCivilPenaltyCents { act := .retaliation, protection := .refusal, violationCount := 0 } == 0
#guard maxCivilPenaltyCents { act := .retaliation, protection := .refusal, violationCount := 1 } == 1000000
#guard maxCivilPenaltyCents { act := .retaliation, protection := .refusal, violationCount := 3 } == 3000000
#guard maxCivilPenaltyCents { act := .other, protection := .refusal, violationCount := 3 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- policy preventing disclosure (P01): (a)
#guard (isProhibited {act := .policyPreventingDisclosure, protection := .disclosure, reasonableCause := true} == true)

-- policy, no reasonable cause (P01): requires reasonable cause
#guard (isProhibited {act := .policyPreventingDisclosure, protection := .disclosure, reasonableCause := false} == false)

-- retaliation for disclosure (P02): (b)
#guard (isProhibited {act := .retaliation, protection := .disclosure, reasonableCause := true} == true)

-- retaliation disclosure no cause (P02): requires reasonable cause
#guard (isProhibited {act := .retaliation, protection := .disclosure, reasonableCause := false} == false)

-- retaliation for refusal (P03): (c) has no reasonable cause requirement
#guard (isProhibited {act := .retaliation, protection := .refusal} == true)

-- retaliation former employment (P04): (d)
#guard (isProhibited {act := .retaliation, protection := .formerEmployment, reasonableCause := true} == true)

-- retaliation family member (P10): (h)
#guard (isProhibited {act := .retaliation, protection := .familyMember, reasonableCause := true} == true)

-- retaliation no protection (P02): no protected activity
#guard (isProhibited {act := .retaliation, protection := .none, reasonableCause := true} == false)

-- other act (P01 P02): no prohibited act
#guard (isProhibited {act := .other, protection := .disclosure, reasonableCause := true} == false)

-- privilege exception retaliation (P09): (g) excludes privilege/trade secret
#guard (isProhibited {act := .retaliation, protection := .disclosure, reasonableCause := true, privilegeOrTradeSecretException := true} == false)

-- privilege exception policy (P09): (g) excludes rules implementing privilege
#guard (isProhibited {act := .policyPreventingDisclosure, protection := .disclosure, reasonableCause := true, privilegeOrTradeSecretException := true} == false)

-- penalty one violation (P06): $10,000 per employee per violation
#guard (maxCivilPenaltyCents {act := .retaliation, protection := .disclosure, reasonableCause := true, violationCount := 1} == 1000000)

-- penalty three violations (P06): 3 x 1,000,000
#guard (maxCivilPenaltyCents {act := .retaliation, protection := .refusal, violationCount := 3} == 3000000)

-- penalty zero count (P06): no violations
#guard (maxCivilPenaltyCents {act := .retaliation, protection := .disclosure, reasonableCause := true, violationCount := 0} == 0)

-- penalty not prohibited (P06): no violation of section
#guard (maxCivilPenaltyCents {act := .retaliation, protection := .disclosure, reasonableCause := false, violationCount := 2} == 0)

-- penalty exception (P06 P09): section does not apply
#guard (maxCivilPenaltyCents {act := .retaliation, protection := .disclosure, reasonableCause := true, privilegeOrTradeSecretException := true, violationCount := 2} == 0)

-- penalty family member two (P06 P10): 2 x 1,000,000
#guard (maxCivilPenaltyCents {act := .retaliation, protection := .familyMember, reasonableCause := true, violationCount := 2} == 2000000)

end CaliforniaLaw.LAB.S1102_5
