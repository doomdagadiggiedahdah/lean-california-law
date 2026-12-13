/-!
# Labor Code § 432.3

Status: **passed**

## The law

Stats. 2025, Ch. 468, Sec. 1 (SB 642, 2025-26 session). In force from 2026-01-01.

**P01** (a) An employer shall not rely on the salary history information of an applicant for employment as a factor in determining whether to offer employment to an applicant or what salary to offer an applicant.

**P02** (b) An employer shall not, orally or in writing, personally or through an agent, seek salary history information, including compensation and benefits, about an applicant for employment.

**P03** (c) (1) An employer, upon reasonable request, shall provide the pay scale for a position to an applicant applying for employment.

**P04** (2) An employer, upon request,
shall provide an employee the pay scale for the position in which the employee is currently employed.

**P05** (3) An employer with 15 or more employees shall include the pay scale for a position in any job posting.

**P06** (4) An employer shall maintain records of a job title and wage rate history for each employee for the duration of the employment plus three years after the end of the employment in order for the Labor Commissioner to determine if there is still a pattern of wage discrepancy.

**P07** These records shall be open to inspection by the Labor Commissioner.

**P08** (5) An employer with 15 or more employees that engages a third party to announce, post, publish, or otherwise make known a job posting shall provide the pay scale to the
third party.

**P09** The third party shall include the pay scale in the job posting.

**P10** (d) (1) A person who claims to be aggrieved by a violation of this section may file a written complaint with the Labor Commissioner within one year after the date the person learned of the violation.

**P11** The complaint shall state the name and address of the employer and shall provide a detailed account of the alleged violation, as may be required by the Labor Commissioner.

**P12** (2) A person who claims to be aggrieved by a violation of this section may also bring a civil action for injunctive relief and any other relief that the court deems appropriate.

**P13** (3) The Labor Commissioner shall promptly investigate complaints alleging violation
of this section.

**P14** (4) Upon finding that an employer has violated this section, the Labor Commissioner may order the employer to pay a civil penalty of no less than one hundred dollars ($100) and no more than ten thousand dollars ($10,000) per violation.

**P15** The Labor Commissioner shall determine the amount of the penalty based on the totality of the circumstances, including, but not limited to, whether the employer has previously violated this section.

**P16** For a first violation of subdivision (c), no penalty shall be assessed upon demonstration by the employer that all job postings for open positions have been updated to include the pay scale as required by this section.

**P17** (5) If an employer fails to keep records in violation of this section, there shall be a rebuttable presumption in favor of the
employee’s claim.

**P18** (e) Section 433 does not apply to this section.

**P19** (f) This section does not apply to salary history information disclosable to the public pursuant to federal or state law, including the California Public Records Act (Division 10 (commencing with Section 7920.000) of Title 1 of the Government Code) or the federal Freedom of Information Act (Section 552 of Title 5 of the United States Code).

**P20** (g) This section applies to all employers, including state and local government employers and the Legislature.

**P21** (h) Nothing in this section shall prohibit an applicant from voluntarily and without prompting disclosing salary history information to a
prospective employer.

**P22** (i) If an applicant voluntarily and without prompting discloses salary history information to a prospective employer, nothing in this section shall prohibit that employer from considering or relying on that voluntarily disclosed salary history information in determining the salary for that applicant.

**P23** (j) Nothing in this section shall prohibit an employer from asking an applicant about the applicant’s salary expectation for the position being applied for.

**P24** (k) Consistent with Section 1197.5, nothing in this section shall be construed to allow prior salary to justify any disparity in compensation.

**P25** (l) All civil penalties collected pursuant
to this section shall be deposited into the Labor Enforcement and Compliance Fund for distribution to the Division of Labor Standards Enforcement.

**P26** Upon appropriation by the Legislature, these funds may be expended by the division to cover reasonable ongoing costs of administering and enforcing this section.

**P27** (m) For purposes of this section, all of the following shall apply:

**P28** (1) “Pay scale” means a good faith estimate of the salary or hourly wage range that the employer reasonably expects to pay for the position upon hire.

**P29** (2) “Applicant” or “applicant for employment” means an individual who is seeking employment with the employer and is not currently employed with that employer in any capacity or position.
-/

/-!
## Choices made where the text is open

- P22 lets an employer rely on voluntarily disclosed history "in determining the salary". I read this as allowing use for salary only, not for whether to offer. Is that right?
- mayRelyOnSalaryHistory ignores isApplicant (P29). If the person is not an applicant, P01 does not reach them; should the function then return true?
- P16 relief: I apply it only when the violations are of subdivision (c), it is the first such violation, and postings were updated. Should it apply to a mix of (c) and other violations?
- P15: the penalty amount between minimum and maximum is up to the Labor Commissioner. I only return the bounds.
- The header has no facts for (b) asking about salary history, pay scale requests, record keeping or third-party postings (P02-P09). Missing facts, so those pieces are not modelled.
- P19: I treat publicly disclosable history as freely usable for either purpose.
- Whether an employer "may rely" on salary history of a person who is not an applicant (a current employee): P01 restricts reliance only for applicants, but P24 bars using prior salary to justify disparity; left out.
- How P16 relief applies when several first-time subdivision (c) violations are counted together (violationCount above 1); left out.
- Whether a violation is "found" with violationCount 0 should give a penalty of 0; left out.
-/

/-!
## Points a checker marked as unclear or missing

- P16 is applied all-or-nothing. When firstViolationOfC holds and violationCount > 1, the code zeroes the penalty for every violation. P16 waives the penalty only 'for a first violation of subdivision (c)', so additional violations might still carry penalties. The fields do not say how many of the violations are the excused first (c) violation.
- P14 says the Commissioner 'may' order a penalty. minPenaltyCents gives the floor that applies if a penalty is ordered, not an obligation to order one.
- minPenaltyCents reports $100 per violation as a floor, but P14 says the Commissioner 'may' order a penalty. It is a floor only if a penalty is ordered, and the code's documentation is consistent with that.
- violationIsSubdivisionC is a single flag for all counted violations. Mixed sets of (c) and non-(c) violations cannot be expressed, so P16 relief would apply to all or none.
- P02 (seeking salary history), P03/P04/P08/P09 (pay scale on request and to third parties), P06/P17 (records and the presumption), and the P10 one-year complaint deadline are not modeled.
-/

namespace CaliforniaLaw.LAB.S432_3

/-- Why an employer asks about or uses salary history (P01, P21-P23). -/
inductive Purpose where
  /-- Deciding whether to offer employment (P01). -/
  | whetherToOffer
  /-- Deciding what salary to offer (P01, P22). -/
  | salaryToOffer
  deriving DecidableEq, Repr

/-- An employer's situation regarding pay scale, salary history and penalties (P01-P29). -/
structure Case where
  /-- Number of employees of the employer (P05, P08). -/
  employeeCount : Nat := 0
  /-- The person is an applicant: seeking employment and not currently employed with that employer in any capacity (P29). -/
  isApplicant : Bool := true
  /-- The salary history is disclosable to the public under federal or state law, e.g. Public Records Act or FOIA (P19). -/
  historyPubliclyDisclosable : Bool := false
  /-- The applicant disclosed salary history voluntarily and without prompting (P21, P22). -/
  voluntarilyDisclosed : Bool := false
  /-- What the employer would rely on the salary history for (P01, P22). -/
  purpose : Purpose := Purpose.whetherToOffer
  /-- The Labor Commissioner found the employer violated this section (P14). -/
  violationFound : Bool := false
  /-- Number of violations found (P14 "per violation"). -/
  violationCount : Nat := 0
  /-- The violations are of subdivision (c) (pay scale duties) (P16). -/
  violationIsSubdivisionC : Bool := false
  /-- It is the employer's first violation of subdivision (c) (P16). -/
  firstViolationOfC : Bool := false
  /-- The employer demonstrated all job postings for open positions are updated to include the pay scale (P16). -/
  postingsUpdatedWithPayScale : Bool := false
  deriving DecidableEq, Repr

/-- True when an employer with 15 or more employees must include the pay scale in a job posting (P05).
Does NOT cover other pay scale duties (requests, third parties). -/
/- "(3) An employer with 15 or more employees shall include the pay scale for a position in any job
posting." Exactly 15 is covered. -/
def mustIncludePayScaleInPosting (c : Case) : Bool :=
  decide (15 ≤ c.employeeCount)

/-- True when the employer may rely on the applicant's salary history for the stated purpose (P01, P19, P22):
allowed if publicly disclosable, or voluntarily and unprompted disclosed and used only to determine the salary.
Does NOT cover asking about history (P02) or justifying pay disparity (P24). -/
/- "(a) An employer shall not rely on the salary history information of an applicant for employment as
a factor in determining whether to offer employment to an applicant or what salary to offer an applicant."
"(f) This section does not apply to salary history information disclosable to the public pursuant to
federal or state law ..."
"(i) If an applicant voluntarily and without prompting discloses salary history information ...
nothing in this section shall prohibit that employer from considering or relying on that voluntarily
disclosed salary history information in determining the salary for that applicant."
"Applicant" (m)(2) means someone not currently employed by the employer; for a non-applicant the
prohibition of (a) does not reach, so reliance is not barred by this section.
Voluntary disclosure permits reliance only for the salary decision, not for whether to offer. -/
def mayRelyOnSalaryHistory (c : Case) : Bool :=
  !c.isApplicant
  || c.historyPubliclyDisclosable
  || (c.voluntarilyDisclosed && c.purpose == Purpose.salaryToOffer)

def penaltyRelief (c : Case) : Bool :=
  c.violationIsSubdivisionC && c.firstViolationOfC && c.postingsUpdatedWithPayScale

/-- Maximum total civil penalty in cents the Labor Commissioner may order (P14): 1,000,000 cents per violation
times violation count; 0 if no violation found or the first-violation relief of P16 applies. Does NOT cover where funds go. -/
/- "(4) Upon finding that an employer has violated this section, the Labor Commissioner may order the
employer to pay a civil penalty of no less than one hundred dollars ($100) and no more than ten
thousand dollars ($10,000) per violation." $10,000 = 1,000,000 cents.
"For a first violation of subdivision (c), no penalty shall be assessed upon demonstration by the
employer that all job postings for open positions have been updated to include the pay scale." -/
def maxPenaltyCents (c : Case) : Nat :=
  if c.violationFound && !penaltyRelief c then 1000000 * c.violationCount else 0

/-- Minimum total civil penalty in cents when a violation is found (P14): 10,000 cents per violation times
violation count; 0 if no violation found or the P16 relief applies. -/
/- "no less than one hundred dollars ($100)" per violation; $100 = 10,000 cents. Same relief as above. -/
def minPenaltyCents (c : Case) : Nat :=
  if c.violationFound && !penaltyRelief c then 10000 * c.violationCount else 0

#guard mustIncludePayScaleInPosting { employeeCount := 14 } = false
#guard mustIncludePayScaleInPosting { employeeCount := 15 } = true
#guard mustIncludePayScaleInPosting { employeeCount := 16 } = true
#guard mustIncludePayScaleInPosting {} = false
#guard mayRelyOnSalaryHistory {} = false
#guard mayRelyOnSalaryHistory { historyPubliclyDisclosable := true } = true
#guard mayRelyOnSalaryHistory { voluntarilyDisclosed := true } = false
#guard mayRelyOnSalaryHistory { voluntarilyDisclosed := true, purpose := Purpose.salaryToOffer } = true
#guard mayRelyOnSalaryHistory { purpose := Purpose.salaryToOffer } = false
#guard mayRelyOnSalaryHistory { isApplicant := false } = true
#guard maxPenaltyCents {} = 0
#guard maxPenaltyCents { violationFound := true, violationCount := 1 } = 1000000
#guard maxPenaltyCents { violationFound := true, violationCount := 3 } = 3000000
#guard minPenaltyCents { violationFound := true, violationCount := 1 } = 10000
#guard minPenaltyCents { violationFound := true, violationCount := 3 } = 30000
#guard minPenaltyCents { violationCount := 3 } = 0
#guard maxPenaltyCents { violationFound := true, violationCount := 1, violationIsSubdivisionC := true, firstViolationOfC := true, postingsUpdatedWithPayScale := true } = 0
#guard minPenaltyCents { violationFound := true, violationCount := 1, violationIsSubdivisionC := true, firstViolationOfC := true, postingsUpdatedWithPayScale := true } = 0
#guard minPenaltyCents { violationFound := true, violationCount := 1, violationIsSubdivisionC := true, firstViolationOfC := true, postingsUpdatedWithPayScale := false } = 10000
#guard minPenaltyCents { violationFound := true, violationCount := 1, violationIsSubdivisionC := true, firstViolationOfC := false, postingsUpdatedWithPayScale := true } = 10000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 15 employees posting (P05): 15 or more
#guard (mustIncludePayScaleInPosting {employeeCount := 15} == true)

-- 14 employees posting (P05): under 15
#guard (mustIncludePayScaleInPosting {employeeCount := 14} == false)

-- 16 employees posting (P05): over 15
#guard (mustIncludePayScaleInPosting {employeeCount := 16} == true)

-- 0 employees posting (P05): under 15
#guard (mustIncludePayScaleInPosting {employeeCount := 0} == false)

-- rely for whether to offer (P01): shall not rely
#guard (mayRelyOnSalaryHistory {purpose := Purpose.whetherToOffer} == false)

-- rely for salary, not volunteered (P01): shall not rely
#guard (mayRelyOnSalaryHistory {purpose := Purpose.salaryToOffer} == false)

-- volunteered, salary (P22): may rely in determining salary
#guard (mayRelyOnSalaryHistory {voluntarilyDisclosed := true, purpose := Purpose.salaryToOffer} == true)

-- volunteered, whether to offer (P01 P22): P22 only for determining the salary
#guard (mayRelyOnSalaryHistory {voluntarilyDisclosed := true, purpose := Purpose.whetherToOffer} == false)

-- publicly disclosable, whether to offer (P19): section does not apply
#guard (mayRelyOnSalaryHistory {historyPubliclyDisclosable := true, purpose := Purpose.whetherToOffer} == true)

-- max penalty one violation (P14): $10,000 per violation
#guard (maxPenaltyCents {violationFound := true, violationCount := 1} == 1000000)

-- max penalty three violations (P14): 3 x $10,000
#guard (maxPenaltyCents {violationFound := true, violationCount := 3} == 3000000)

-- min penalty one violation (P14): $100 per violation
#guard (minPenaltyCents {violationFound := true, violationCount := 1} == 10000)

-- min penalty three violations (P14): 3 x $100
#guard (minPenaltyCents {violationFound := true, violationCount := 3} == 30000)

-- no finding max (P14): penalty only upon finding violation
#guard (maxPenaltyCents {violationFound := false, violationCount := 2} == 0)

-- no finding min (P14): penalty only upon finding violation
#guard (minPenaltyCents {violationFound := false, violationCount := 2} == 0)

-- first (c) violation updated, max (P16): no penalty assessed
#guard (maxPenaltyCents {violationFound := true, violationCount := 1, violationIsSubdivisionC := true, firstViolationOfC := true, postingsUpdatedWithPayScale := true} == 0)

-- first (c) violation updated, min (P16): no penalty assessed
#guard (minPenaltyCents {violationFound := true, violationCount := 1, violationIsSubdivisionC := true, firstViolationOfC := true, postingsUpdatedWithPayScale := true} == 0)

-- first (c) violation not updated (P14 P16): relief requires updated postings
#guard (maxPenaltyCents {violationFound := true, violationCount := 1, violationIsSubdivisionC := true, firstViolationOfC := true, postingsUpdatedWithPayScale := false} == 1000000)

-- second (c) violation updated (P14 P16): relief only for first violation
#guard (minPenaltyCents {violationFound := true, violationCount := 1, violationIsSubdivisionC := true, firstViolationOfC := false, postingsUpdatedWithPayScale := true} == 10000)

-- not (c) violation, updated (P14 P16): relief only for subdivision (c)
#guard (maxPenaltyCents {violationFound := true, violationCount := 1, violationIsSubdivisionC := false, firstViolationOfC := true, postingsUpdatedWithPayScale := true} == 1000000)

-- audit 1 case 0 (whole section): The ban on reliance in (a) covers only applicants, and (m)(2) excludes anyone already employed by the employer. So nothing in the section stops reliance for a non-applicant. The other side would say reliance is allowed only through the (f) and (i) exceptions, but those exceptions only matter where (a) applies, and here it does not.
#guard (mayRelyOnSalaryHistory { isApplicant := false } == true)

end CaliforniaLaw.LAB.S432_3
