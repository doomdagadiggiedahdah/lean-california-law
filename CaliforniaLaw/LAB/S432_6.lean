/-!
# Labor Code § 432.6

Status: **passed**

## The law

Stats. 2019, Ch. 711, Sec. 3 (AB 51, 2019-20 session). In force from 2020-01-01.

**P01** (a) A person shall not, as a condition of employment, continued employment, or the receipt of any employment-related benefit, require any applicant for employment or any employee to waive any right, forum, or procedure for a violation of any provision of the California Fair Employment and Housing Act (Part 2.8 (commencing with Section 12900) of Division 3 of Title 2 of the Government Code) or this code, including the right to file and pursue a civil action or a complaint with, or otherwise notify, any state
agency, other public prosecutor, law enforcement agency, or any court or other governmental entity of any alleged violation.

**P02** (b) An employer shall not threaten, retaliate or discriminate
against, or terminate any applicant for employment or any employee because of the refusal to consent to the waiver of any right, forum, or procedure for a violation of the California Fair Employment and Housing Act or this code, including the right to file and pursue a civil action or a complaint with, or otherwise notify, any state agency, other public prosecutor, law enforcement agency, or any court or other governmental entity of any alleged violation.

**P03** (c) For purposes of this section, an agreement that requires an employee to opt out of a waiver or take any affirmative action in order to preserve their rights is deemed a condition of employment.

**P04** (d) In addition to injunctive relief and any other remedies available, a court may award a prevailing plaintiff enforcing
their rights under this section reasonable attorney’s fees.

**P05** (e) This section does not apply to a person registered with a self-regulatory organization as defined by the Securities Exchange Act of 1934 (15 U.S.C.

**P06** Sec. 78c) or regulations adopted under that act pertaining to any requirement of a self-regulatory organization that a person arbitrate disputes that arise between the person and their employer or any other person as specified by the rules of the self-regulatory organization.

**P07** (f) Nothing in this section
is intended to invalidate a written arbitration agreement that is otherwise enforceable under the Federal Arbitration Act (9 U.S.C.

**P08** Sec. 1 et seq.).
(g) This section does not apply to postdispute settlement agreements or negotiated severance agreements.

**P09** (h) This section applies to contracts for employment entered into, modified, or extended on or after January 1, 2020.

**P10** (i) The provisions of this section are severable.

**P11** If any provision of this section or its application is held invalid, that invalidity shall not affect other provisions or applications that can be given effect without the invalid provision or application.
-/

/-!
## Choices made where the text is open

- Subdivision (f) ("not intended to invalidate" an FAA-enforceable arbitration agreement) is read as an exception that removes any violation of (a) and (b). It could instead be read as only a statement of intent that does not override (a). Whether the agreement is FAA-enforceable is left to the header flag.
- The subdivision (b) retaliation rule is read as subject to the same exceptions (e)-(h) as (a), and as needing the 2020 contract date. The text says "this section", so this is the plainest reading.
- Subdivision (b) is read as needing no separate "condition of employment" element. It depends only on retaliation for refusing a waiver.
- Subdivision (e) is read as removing the whole section when the SRO arbitration flag is true. The text limits it to SRO arbitration requirements, as the flag says.
- "Entered into, modified, or extended on or after January 1, 2020" is a single flag. Whether a later modification of an older contract brings the whole contract under the section is not decided.
- Subdivision (g) and the FAA exception are checked only on this requirement. Whether a waiver in a settlement that is not "postdispute" counts is not decided.
- Whether a requirement or retaliation still violates the section when the arbitration agreement is enforceable under the FAA: (f) says the section is not intended to invalidate such an agreement, but does not say the requirement or retaliation becomes lawful (all cases with enforceableUnderFAA = true are left out).
- Whether the contract-date limit in (h) applies to retaliation under (b), e.g. against an applicant who has no contract yet (retaliation cases with contractOnOrAfter2020 = false are left out).
-/

/-!
## Points a checker marked as unclear or missing

- for subdivision (a), the code treats (f) as a full exception when the agreement is FAA-enforceable. Literally, (f) only preserves the agreement's validity and does not excuse the act of requiring it. But treating an FAA-enforceable agreement as outside (a) is an arguable reading of 'not intended to invalidate', so it is not listed as a counterexample.
- (e) is modeled as one combined flag, 'registered with an SRO and the requirement is an SRO arbitration requirement'. The text could also be read as excluding SRO-registered persons more broadly. The narrower reading the code uses is fair.
- P09 limits the section to contracts entered into, modified, or extended on or after 2020-01-01. The code applies that limit to retaliation against an applicant as well, even though a refusing applicant may never get a contract. That is a fair but contestable reading.
- P07 (FAA) is treated as not exempting from (a)/(b). That is a fair reading of 'nothing ... is intended to invalidate'.
-/

namespace CaliforniaLaw.LAB.S432_6

/-- Kind of agreement involved (P08). -/
inductive AgreementKind where
  /-- An ordinary employment-related agreement. -/
  | ordinary
  /-- A postdispute settlement agreement or negotiated severance agreement (P08). -/
  | postdisputeSettlementOrSeverance
  deriving DecidableEq, Repr

/-- One requirement imposed on an applicant or employee, and any employer reaction (P01-P03). -/
structure Case where
  /-- Kind of agreement (P08, subdivision (g)). -/
  kind : AgreementKind := AgreementKind.ordinary
  /-- The contract for employment was entered into, modified, or extended on or after 2020-01-01 (P09). -/
  contractOnOrAfter2020 : Bool := false
  /-- The person required an applicant or employee to waive a right, forum, or procedure for a violation of FEHA or the Labor Code, including the right to file a civil action or complaint or notify an agency or court (P01). -/
  requiredWaiver : Bool := false
  /-- The requirement was a condition of employment, continued employment, or an employment-related benefit (P01). -/
  conditionOfEmploymentOrBenefit : Bool := false
  /-- The agreement requires the employee to opt out or take affirmative action to preserve rights (deemed a condition of employment) (P03). -/
  requiresOptOut : Bool := false
  /-- The employer threatened, retaliated or discriminated against, or terminated an applicant or employee because they refused to consent to such a waiver (P02). -/
  retaliatedForRefusal : Bool := false
  /-- The person is registered with a self-regulatory organization (Securities Exchange Act of 1934) and the requirement is an SRO requirement to arbitrate disputes (P05, P06). -/
  selfRegulatoryOrgArbitration : Bool := false
  /-- The written arbitration agreement is otherwise enforceable under the Federal Arbitration Act (P07). One yes/no for a legal question left to federal law. -/
  enforceableUnderFAA : Bool := false
  deriving DecidableEq, Repr

/-- Helper: an exception in (e) or (g) applies (P05, P06, P08). Subdivision (f) (P07) is NOT an exception: it only says the section does not invalidate an FAA-enforceable agreement, so `enforceableUnderFAA` is deliberately ignored; the requirement and retaliation prohibitions still apply. -/
def exceptionApplies (c : Case) : Bool :=
  c.kind == AgreementKind.postdisputeSettlementOrSeverance
    || c.selfRegulatoryOrgArbitration

/-- True if requiring the waiver violates subdivision (a), after applying opt-out rule (c) and the exceptions (e)-(h). Does not cover remedies or severability. -/
/- P01: "A person shall not, as a condition of employment, continued employment, or the receipt of any employment-related benefit, require any applicant for employment or any employee to waive any right, forum, or procedure".
   P03: "an agreement that requires an employee to opt out of a waiver or take any affirmative action in order to preserve their rights is deemed a condition of employment."
   P05-P06: section "does not apply to a person registered with a self-regulatory organization" for its arbitration requirement. P07: "Nothing in this section is intended to invalidate a written arbitration agreement that is otherwise enforceable under the Federal Arbitration Act" (this protects the agreement's validity only; it is not "does not apply", so it is not an exception here). P08: "does not apply to postdispute settlement agreements or negotiated severance agreements." P09: "applies to contracts for employment entered into, modified, or extended on or after January 1, 2020." -/
def requirementViolates (c : Case) : Bool :=
  c.contractOnOrAfter2020 && c.requiredWaiver
    && (c.conditionOfEmploymentOrBenefit || c.requiresOptOut)
    && !exceptionApplies c

/-- True if the employer's retaliation violates subdivision (b), with the same exceptions applied. -/
/- P02: "An employer shall not threaten, retaliate or discriminate against, or terminate any applicant for employment or any employee because of the refusal to consent to the waiver of any right, forum, or procedure". Same date rule (P09) and exceptions (P05-P08) apply. -/
def retaliationViolates (c : Case) : Bool :=
  c.contractOnOrAfter2020 && c.retaliatedForRefusal && !exceptionApplies c

#guard requirementViolates { contractOnOrAfter2020 := true, requiredWaiver := true, conditionOfEmploymentOrBenefit := true } == true
#guard requirementViolates { contractOnOrAfter2020 := true, requiredWaiver := true, requiresOptOut := true } == true
#guard requirementViolates { contractOnOrAfter2020 := true, requiredWaiver := true } == false
#guard requirementViolates { requiredWaiver := true, conditionOfEmploymentOrBenefit := true } == false
#guard requirementViolates { contractOnOrAfter2020 := true, conditionOfEmploymentOrBenefit := true } == false
#guard requirementViolates { kind := AgreementKind.postdisputeSettlementOrSeverance, contractOnOrAfter2020 := true, requiredWaiver := true, conditionOfEmploymentOrBenefit := true } == false
#guard requirementViolates { selfRegulatoryOrgArbitration := true, contractOnOrAfter2020 := true, requiredWaiver := true, conditionOfEmploymentOrBenefit := true } == false
#guard requirementViolates { enforceableUnderFAA := true, contractOnOrAfter2020 := true, requiredWaiver := true, conditionOfEmploymentOrBenefit := true } == true
#guard retaliationViolates { contractOnOrAfter2020 := true, retaliatedForRefusal := true, enforceableUnderFAA := true } == true
#guard retaliationViolates { contractOnOrAfter2020 := true, retaliatedForRefusal := true } == true
#guard retaliationViolates { retaliatedForRefusal := true } == false
#guard retaliationViolates { contractOnOrAfter2020 := true } == false
#guard retaliationViolates { contractOnOrAfter2020 := true, retaliatedForRefusal := true, selfRegulatoryOrgArbitration := true } == false
#guard retaliationViolates { contractOnOrAfter2020 := true, retaliatedForRefusal := true, kind := AgreementKind.postdisputeSettlementOrSeverance } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- waiver as condition of employment (P01 P09): requiring waiver as condition of employment is prohibited
#guard (requirementViolates {contractOnOrAfter2020 := true, requiredWaiver := true, conditionOfEmploymentOrBenefit := true} == true)

-- opt-out agreement deemed condition (P01 P03 P09): opt-out requirement is deemed a condition of employment
#guard (requirementViolates {contractOnOrAfter2020 := true, requiredWaiver := true, requiresOptOut := true} == true)

-- both condition and opt-out (P01 P03): either suffices
#guard (requirementViolates {contractOnOrAfter2020 := true, requiredWaiver := true, conditionOfEmploymentOrBenefit := true, requiresOptOut := true} == true)

-- waiver not a condition, no opt-out (P01 P03): prohibition applies only as a condition of employment or benefit
#guard (requirementViolates {contractOnOrAfter2020 := true, requiredWaiver := true} == false)

-- no waiver required (P01): no waiver was required
#guard (requirementViolates {contractOnOrAfter2020 := true, conditionOfEmploymentOrBenefit := true} == false)

-- contract before 2020 (P01 P09): applies only to contracts entered, modified, or extended on or after 2020-01-01
#guard (requirementViolates {contractOnOrAfter2020 := false, requiredWaiver := true, conditionOfEmploymentOrBenefit := true} == false)

-- contract before 2020, opt-out (P03 P09): date limit applies to opt-out case too
#guard (requirementViolates {contractOnOrAfter2020 := false, requiredWaiver := true, requiresOptOut := true} == false)

-- postdispute settlement or severance (P01 P08): (g) section does not apply
#guard (requirementViolates {kind := AgreementKind.postdisputeSettlementOrSeverance, contractOnOrAfter2020 := true, requiredWaiver := true, conditionOfEmploymentOrBenefit := true} == false)

-- SRO arbitration requirement (P05 P06): (e) section does not apply
#guard (requirementViolates {contractOnOrAfter2020 := true, requiredWaiver := true, conditionOfEmploymentOrBenefit := true, selfRegulatoryOrgArbitration := true} == false)

-- retaliation flag does not make requirement violation (P01 P02): no waiver required
#guard (requirementViolates {contractOnOrAfter2020 := true, retaliatedForRefusal := true} == false)

-- retaliation for refusal (P02 P09): employer shall not retaliate for refusing to consent to waiver
#guard (retaliationViolates {contractOnOrAfter2020 := true, retaliatedForRefusal := true} == true)

-- retaliation together with required waiver (P01 P02): retaliation prohibited
#guard (retaliationViolates {contractOnOrAfter2020 := true, requiredWaiver := true, conditionOfEmploymentOrBenefit := true, retaliatedForRefusal := true} == true)

-- no retaliation (P02): no retaliation occurred
#guard (retaliationViolates {contractOnOrAfter2020 := true, requiredWaiver := true, conditionOfEmploymentOrBenefit := true} == false)

-- retaliation, severance agreement (P02 P08): (g) section does not apply
#guard (retaliationViolates {kind := AgreementKind.postdisputeSettlementOrSeverance, contractOnOrAfter2020 := true, retaliatedForRefusal := true} == false)

-- retaliation, SRO arbitration (P02 P05 P06): (e) section does not apply
#guard (retaliationViolates {contractOnOrAfter2020 := true, retaliatedForRefusal := true, selfRegulatoryOrgArbitration := true} == false)

-- audit 1 case 0 (whole section): Subdivision (f) only stops the section from invalidating an FAA-enforceable agreement. Punishing retaliation against someone who refused to sign invalidates no agreement, and here no agreement was formed, so (b) still applies to a 2020+ contract with no other exception.
#guard (retaliationViolates { contractOnOrAfter2020 := true, retaliatedForRefusal := true, enforceableUnderFAA := true } == true)

-- audit 2 case 0 (whole section): Unlike (e) and (g), which say the section 'does not apply', (f) only says the agreement is not invalidated; it does not exempt the act of requiring the waiver as a condition of employment. The other side's argument is that (f) works as an exception to (a). But the drafters used 'does not apply' for real exceptions and different words here, so the contract stays valid while the requirement still violates (a).
#guard (requirementViolates { contractOnOrAfter2020 := true, requiredWaiver := true, conditionOfEmploymentOrBenefit := true, enforceableUnderFAA := true } == true)

end CaliforniaLaw.LAB.S432_6
