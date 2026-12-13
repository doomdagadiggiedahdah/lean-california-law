/-!
# Labor Code § 1107.1

Status: **passed**

## The law

Stats. 2025, Ch. 138, Sec. 4 (SB 53, 2025-26 session). In force from 2026-01-01.

**P01** (a) A frontier developer shall not make, adopt, enforce, or enter into a rule, regulation, policy, or contract that prevents a covered employee from disclosing, or retaliates against a covered employee for disclosing,
information to the Attorney General, a federal authority, a person with authority over the covered employee, or another covered employee who has authority to investigate, discover, or correct the reported issue, if the covered employee has reasonable cause to believe that the information discloses either of the following:

**P02** (1) The
frontier developer’s activities pose a specific and substantial danger to the public health or safety resulting from a catastrophic risk.

**P03** (2) The frontier developer has violated Chapter 25.1 (commencing
with Section 22757.10) of Division 8 of the Business and Professions Code.

**P04** (b) A frontier developer shall not enter into a contract that prevents a covered employee from making a disclosure protected under Section 1102.5.

**P05** (c) A covered employee may use the hotline described in Section 1102.7 to make reports described in subdivision (a).

**P06** (d) A frontier developer shall provide a clear notice to all covered employees of their rights and responsibilities under this section, including by doing either of the following:

**P07** (1) At all times posting and displaying within any workplace maintained by the frontier
developer a notice to all covered employees of their rights under this section, ensuring that any new covered employee receives equivalent notice, and ensuring that any covered employee who works remotely periodically receives an equivalent notice.

**P08** (2) At least once each year, providing written notice to each covered employee of the covered
employee’s rights under this section and ensuring that the notice is received and acknowledged by all of those covered employees.

**P09** (e) (1) A large frontier developer shall provide a reasonable internal process through which
a
covered employee may anonymously disclose information to the large
frontier developer if the covered employee believes in good faith that the information indicates that the large
frontier developer’s activities present a specific and substantial danger to the public health or safety resulting from a catastrophic risk or that the large frontier developer violated Chapter 25.1 (commencing with Section 22757.10) of Division 8 of the Business and Professions Code, including a monthly update to the person who made the disclosure regarding the status of the large frontier developer’s investigation of the disclosure and the actions taken by the large frontier developer in
response to the disclosure.

**P10** (2) (A) Except as provided in subparagraph (B), the disclosures and responses of the process required by this subdivision shall be shared with officers and directors of the large frontier developer at least once each quarter.

**P11** (B) If a covered employee has alleged wrongdoing by an officer or director of the large
frontier developer in a disclosure or response, subparagraph (A) shall not apply with respect to that officer or director.

**P12** (f) The court is authorized to award reasonable attorney’s fees to a plaintiff who brings a successful action for a violation of this section.

**P13** (g) In a civil action brought pursuant to this section, once it has been demonstrated by a preponderance of the evidence that an activity proscribed by this section was a contributing factor in the alleged prohibited action against the covered employee, the
frontier
developer shall have the burden of proof to demonstrate by clear and convincing evidence that the alleged action would have occurred for legitimate, independent reasons even if the covered employee had not engaged in activities protected by this section.

**P14** (h) (1) In a civil action or administrative proceeding brought pursuant to this section,
a covered employee may petition the superior court in any county wherein the violation in question is alleged to have occurred, or wherein the person resides or transacts business, for appropriate temporary or preliminary injunctive relief.

**P15** (2) Upon the filing of the petition for injunctive relief, the petitioner shall cause notice thereof to be served upon the person, and thereupon the court shall have jurisdiction to grant temporary injunctive relief as the court deems just and proper.

**P16** (3) In addition to any harm resulting directly from a violation of this section, the court shall consider the chilling effect on other
covered employees asserting their rights under this section in determining whether temporary injunctive relief is just and proper.

**P17** (4) Appropriate injunctive relief shall be issued on a showing that reasonable cause exists to believe a violation has occurred.

**P18** (5) An order authorizing temporary injunctive relief shall remain in effect until an administrative or judicial determination or citation has been issued, or until the completion of a review pursuant to subdivision (b) of Section 98.74, whichever is longer, or at a certain time set by the court.

**P19** Thereafter, a preliminary or permanent injunction may be issued if it is shown to be just and proper.

**P20** Any temporary injunctive relief shall not prohibit a
frontier developer from disciplining or terminating a covered employee for conduct that is unrelated to the claim of the retaliation.

**P21** (i) Notwithstanding Section 916 of the Code of Civil Procedure, injunctive relief granted pursuant to this section shall not be stayed pending
appeal.

**P22** (j) (1) This section does not impair or limit the applicability of Section 1102.5, including with respect to the rights of employees who are not covered employees to report violations of this chapter or Chapter 25.1 (commencing with Section 22757.10) of Division 8 of the Business and Professions Code.

**P23** (2) The remedies provided by this section are cumulative to each other and the remedies or penalties available under all other laws of this state.
-/

/-!
## Choices made where the text is open

- Subdivision (d) says "including by doing either of the following". I read doing either (1) or (2) as meeting the duty. "Including" could mean these are only examples and other clear notice also counts, or that the notice must also cover "responsibilities". Please confirm.
- Subdivision (a) lists recipients of the disclosure. For a policy or contract that prevents disclosure, no disclosure may have happened yet. I still required disclosedToProtectedRecipient to be true, as the header does. Please confirm.
- The header has no fact for whether the person is a frontier developer. I assumed it is, since subdivision (a) applies to all frontier developers.
- Missing from the header: a fact for contracts preventing disclosure protected by Section 1102.5 (P04). It needs one fact and one function.
- Missing from the header: functions for the large developer duties in (e) (P09-P11). The fields isLargeDeveloper, hasAnonymousProcessWithMonthlyUpdates and monthsSinceSharedWithOfficers exist, but no signature uses them. There is also no fact for a covered employee's allegation against an officer or director (P11). Does "at least once each quarter" mean 3 months or fewer?
- Subdivision (g) refers to an "alleged prohibited action". The header has no fact showing an adverse action took place. I assumed contributingFactorShown covers it.
-/

/-!
## Points a checker marked as unclear or missing

- P01 - for a rule or contract that PREVENTS disclosure, the code requires that an actual disclosure was made to a listed recipient (disclosedToProtectedRecipient). A preventing policy could violate (a) before any disclosure happens. But the recipient list limits the protected disclosures, so requiring it is a fair reading.
- P06-P08 - noticeDutyMet treats either method alone as enough, which matches 'either of the following'. 'Including' could be read as non-exhaustive, but the code's reading is fair.
- P04 - the (b) ban on contracts that prevent 1102.5-protected disclosures is not modeled. That ban has no recipient or reasonable-cause condition, so violatedProtection cannot capture it.
- P09-P11 - the large-developer anonymous process, the monthly updates, the quarterly sharing with officers and directors, and the exclusion of an accused officer or director are not computed. isLargeDeveloper and monthsSinceSharedWithOfficers are unused.
- P12, P14-P21 - fees and injunctive relief are not modeled. This includes the 'whichever is longer' duration in P18.
-/

namespace CaliforniaLaw.LAB.S1107_1

/-- Facts about a frontier developer and a covered employee's disclosure. -/
structure Case where
  /-- P01 (subdivision (f)-(h) context): the developer is a large frontier developer (Section 22757.11); a one-field yes/no. -/
  isLargeDeveloper : Bool := false
  /-- P01: the person is a covered employee (responsible for assessing, managing or addressing risk of critical safety incidents). -/
  isCoveredEmployee : Bool := false
  /-- P01: the disclosure was to the Attorney General, a federal authority, a person with authority over the employee, or another covered employee with authority to investigate, discover or correct. -/
  disclosedToProtectedRecipient : Bool := false
  /-- P01-P03: employee has reasonable cause to believe the information shows a specific and substantial danger to public health or safety from a catastrophic risk, or a violation of Chapter 25.1 of Division 8 of the Business and Professions Code. -/
  reasonableCauseToBelieve : Bool := false
  /-- P01: the developer made, adopted, enforced or entered into a rule, policy or contract preventing such disclosure, or retaliated against it. -/
  developerPreventedOrRetaliated : Bool := false
  /-- P07: developer posts and displays the notice at all times in the workplace, gives equivalent notice to new employees and periodically to remote employees. -/
  postsContinuousNotice : Bool := false
  /-- P08: developer gives written notice at least once each year and ensures all covered employees receive and acknowledge it. -/
  annualAcknowledgedNotice : Bool := false
  /-- P09: large developer provides a reasonable anonymous internal process including monthly status updates to the discloser. -/
  hasAnonymousProcessWithMonthlyUpdates : Bool := false
  /-- P10: months since disclosures and responses were last shared with officers and directors. -/
  monthsSinceSharedWithOfficers : Nat := 0
  /-- P13: the proscribed activity was shown by a preponderance to be a contributing factor in the alleged action. -/
  contributingFactorShown : Bool := false
  /-- P13: the developer shows by clear and convincing evidence the action would have occurred for legitimate independent reasons anyway. -/
  developerProvesIndependentReasons : Bool := false
  deriving DecidableEq, Repr

/-- Whether the developer violated subdivision (a) (P01-P03): 1 yes, 0 no. Does NOT cover remedies. -/
-- "(a) A frontier developer shall not make, adopt, enforce, or enter into a rule, regulation,
-- policy, or contract that prevents a covered employee from disclosing, or retaliates against a
-- covered employee for disclosing, information to the Attorney General, a federal authority, a
-- person with authority over the covered employee, or another covered employee who has authority
-- to investigate, discover, or correct the reported issue, if the covered employee has reasonable
-- cause to believe that the information discloses either of the following: (1) ... specific and
-- substantial danger ... (2) ... violated Chapter 25.1 ..."
-- All four conditions must hold. Reading: the recipient condition is required even for a
-- preventing policy (see the open points above).
def violatedProtection (c : Case) : Nat :=
  if c.isCoveredEmployee && c.disclosedToProtectedRecipient && c.reasonableCauseToBelieve
      && c.developerPreventedOrRetaliated then 1 else 0

/-- Whether the developer satisfies the notice duty of subdivision (d) (P06-P08): 1 yes, 0 no. -/
-- "(d) ... shall provide a clear notice ... including by doing either of the following:
-- (1) At all times posting and displaying ... (2) At least once each year, providing written notice ..."
-- Plainest reading: doing either one meets the duty (see the open points above).
def noticeDutyMet (c : Case) : Nat :=
  if c.postsContinuousNotice || c.annualAcknowledgedNotice then 1 else 0

/-- Whether the employee prevails on the retaliation burden-shifting under subdivision (g) (P13): 1 if the developer fails its burden, 0 otherwise. Does NOT cover attorney fees or injunctions. -/
-- "once it has been demonstrated by a preponderance of the evidence that an activity proscribed by
-- this section was a contributing factor ... the frontier developer shall have the burden of proof
-- to demonstrate by clear and convincing evidence that the alleged action would have occurred for
-- legitimate, independent reasons even if the covered employee had not engaged in activities protected"
def employeePrevailsOnBurden (c : Case) : Nat :=
  if c.contributingFactorShown && !c.developerProvesIndependentReasons then 1 else 0

#guard violatedProtection { isCoveredEmployee := true, disclosedToProtectedRecipient := true, reasonableCauseToBelieve := true, developerPreventedOrRetaliated := true } == 1
#guard violatedProtection { isCoveredEmployee := true, disclosedToProtectedRecipient := false, reasonableCauseToBelieve := true, developerPreventedOrRetaliated := true } == 0
#guard violatedProtection { isCoveredEmployee := true, disclosedToProtectedRecipient := true, reasonableCauseToBelieve := false, developerPreventedOrRetaliated := true } == 0
#guard violatedProtection { isCoveredEmployee := false, disclosedToProtectedRecipient := true, reasonableCauseToBelieve := true, developerPreventedOrRetaliated := true } == 0
#guard violatedProtection { isCoveredEmployee := true, disclosedToProtectedRecipient := true, reasonableCauseToBelieve := true, developerPreventedOrRetaliated := false } == 0
#guard noticeDutyMet {} == 0
#guard noticeDutyMet { postsContinuousNotice := true } == 1
#guard noticeDutyMet { annualAcknowledgedNotice := true } == 1
#guard noticeDutyMet { postsContinuousNotice := true, annualAcknowledgedNotice := true } == 1
#guard employeePrevailsOnBurden { contributingFactorShown := true } == 1
#guard employeePrevailsOnBurden { contributingFactorShown := true, developerProvesIndependentReasons := true } == 0
#guard employeePrevailsOnBurden { contributingFactorShown := false } == 0
#guard employeePrevailsOnBurden { contributingFactorShown := false, developerProvesIndependentReasons := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements of (a) (P01 P02 P03): covered employee, protected recipient, reasonable cause, retaliation
#guard (violatedProtection {isCoveredEmployee := true, disclosedToProtectedRecipient := true, reasonableCauseToBelieve := true, developerPreventedOrRetaliated := true} == 1)

-- all elements, large developer (P01): (a) applies to any frontier developer
#guard (violatedProtection {isLargeDeveloper := true, isCoveredEmployee := true, disclosedToProtectedRecipient := true, reasonableCauseToBelieve := true, developerPreventedOrRetaliated := true} == 1)

-- not covered employee (P01): protects covered employees
#guard (violatedProtection {isCoveredEmployee := false, disclosedToProtectedRecipient := true, reasonableCauseToBelieve := true, developerPreventedOrRetaliated := true} == 0)

-- unprotected recipient (P01): recipient not listed
#guard (violatedProtection {isCoveredEmployee := true, disclosedToProtectedRecipient := false, reasonableCauseToBelieve := true, developerPreventedOrRetaliated := true} == 0)

-- no reasonable cause (P01 P02 P03): requires reasonable cause to believe
#guard (violatedProtection {isCoveredEmployee := true, disclosedToProtectedRecipient := true, reasonableCauseToBelieve := false, developerPreventedOrRetaliated := true} == 0)

-- no prevention or retaliation (P01): no proscribed act
#guard (violatedProtection {isCoveredEmployee := true, disclosedToProtectedRecipient := true, reasonableCauseToBelieve := true, developerPreventedOrRetaliated := false} == 0)

-- no notice (P06): neither method
#guard (noticeDutyMet {} == 0)

-- continuous posting (P06 P07): either method suffices
#guard (noticeDutyMet {postsContinuousNotice := true} == 1)

-- annual acknowledged notice (P06 P08): either method suffices
#guard (noticeDutyMet {annualAcknowledgedNotice := true} == 1)

-- both notice methods (P06 P07 P08): both done
#guard (noticeDutyMet {postsContinuousNotice := true, annualAcknowledgedNotice := true} == 1)

-- contributing factor, developer fails (P13): burden shifts and is not met
#guard (employeePrevailsOnBurden {contributingFactorShown := true, developerProvesIndependentReasons := false} == 1)

-- contributing factor, developer proves (P13): developer meets clear and convincing burden
#guard (employeePrevailsOnBurden {contributingFactorShown := true, developerProvesIndependentReasons := true} == 0)

-- no contributing factor shown (P13): burden never shifts to developer
#guard (employeePrevailsOnBurden {contributingFactorShown := false, developerProvesIndependentReasons := false} == 0)

-- no contributing factor, developer proves (P13): neither shift nor failure
#guard (employeePrevailsOnBurden {contributingFactorShown := false, developerProvesIndependentReasons := true} == 0)

end CaliforniaLaw.LAB.S1107_1
