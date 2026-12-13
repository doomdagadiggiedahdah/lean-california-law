/-!
# Labor Code § 2808

Status: **passed**

## The law

Stats. 1993, Ch. 1210, Sec. 12 (AB 1100, 1993-94 session). In force from 1994-01-01.

**P01** (a) It is the responsibility of all employers, whether public or private, to provide to all eligible employees an outline of coverage or similar explanation of all benefits provided under employer-sponsored health coverage, including, but not limited to, provider information for health maintenance organizations and preferred provider organizations.

**P02** (b) All employers, whether public or private, shall provide to employees, upon termination, notification of all continuation, disability extension, and conversion coverage options under any employer-sponsored coverage for which the employee may remain eligible after employment with that employer terminates.
-/

/-!
## Choices made where the text is open

- P02 does not say whether the employee must also be "eligible" under P01 for the termination notice; I only required possible continued eligibility.
- "Upon termination" (timing) and the form of the outline/notice are not modelled; a person should decide whether they matter.
- Whether the P01 outline duty still applies to a person whose employment has terminated ("eligible employees").
- Whether P02 notice is owed when employeeEligible is false but mayRemainEligibleForContinuationOptions is true (P02 says "employees", not "eligible employees").
-/

/-!
## Points a checker marked as unclear or missing

- P02's 'for which the employee may remain eligible' is read as a condition for the duty to notify. It could instead limit only which options are listed. Without any such options there is nothing to notify about, so the result is the same.
- P02 does not require health coverage specifically ('any employer-sponsored coverage'); the code correctly does not require employerSponsorsHealthCoverage.
-/

namespace CaliforniaLaw.LAB.S2808

/-- An employer-employee situation under Labor Code 2808. -/
structure Case where
  /-- The employer provides employer-sponsored health coverage (P01-P02). Employer may be public or private. -/
  employerSponsorsHealthCoverage : Bool := false
  /-- The employee is eligible for the employer-sponsored health coverage (P01). -/
  employeeEligible : Bool := false
  /-- The employee's employment is terminating or has terminated (P02). -/
  employmentTerminated : Bool := false
  /-- The employee may remain eligible after employment ends for continuation, disability extension or conversion coverage (P02). -/
  mayRemainEligibleForContinuationOptions : Bool := false
  deriving DecidableEq, Repr

/-- True if the employer must give the employee an outline of coverage or similar explanation of all benefits,
including HMO/PPO provider information (P01). Does not cover timing or form. -/
-- "It is the responsibility of all employers, whether public or private, to provide to all eligible
-- employees an outline of coverage or similar explanation of all benefits provided under
-- employer-sponsored health coverage"
def mustProvideOutlineOfCoverage (c : Case) : Bool :=
  c.employerSponsorsHealthCoverage && c.employeeEligible

/-- True if the employer must notify the employee upon termination of all continuation, disability extension and
conversion coverage options (P02). Does not cover timing or form. -/
-- "All employers ... shall provide to employees, upon termination, notification of all continuation,
-- disability extension, and conversion coverage options under any employer-sponsored coverage for which
-- the employee may remain eligible after employment with that employer terminates."
def mustNotifyContinuationOptions (c : Case) : Bool :=
  -- (b) says "any employer-sponsored coverage", not only health coverage, so no health-plan fact is required.
  c.employmentTerminated && c.mayRemainEligibleForContinuationOptions

#guard mustProvideOutlineOfCoverage { employerSponsorsHealthCoverage := true, employeeEligible := true } = true
#guard mustProvideOutlineOfCoverage { employerSponsorsHealthCoverage := true } = false
#guard mustProvideOutlineOfCoverage { employeeEligible := true } = false
#guard mustProvideOutlineOfCoverage {} = false
#guard mustNotifyContinuationOptions { employerSponsorsHealthCoverage := true, employmentTerminated := true, mayRemainEligibleForContinuationOptions := true } = true
#guard mustNotifyContinuationOptions { employerSponsorsHealthCoverage := true, employmentTerminated := true } = false
#guard mustNotifyContinuationOptions { employerSponsorsHealthCoverage := true, mayRemainEligibleForContinuationOptions := true } = false
#guard mustNotifyContinuationOptions { employmentTerminated := true, mayRemainEligibleForContinuationOptions := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- outline: covered and eligible (P01): eligible employee gets outline
#guard (mustProvideOutlineOfCoverage {employerSponsorsHealthCoverage := true, employeeEligible := true} == true)

-- outline: not eligible (P01): only eligible employees
#guard (mustProvideOutlineOfCoverage {employerSponsorsHealthCoverage := true, employeeEligible := false} == false)

-- outline: no coverage (P01): no employer-sponsored coverage to explain
#guard (mustProvideOutlineOfCoverage {employerSponsorsHealthCoverage := false, employeeEligible := true} == false)

-- outline: nothing (P01): no coverage, not eligible
#guard (mustProvideOutlineOfCoverage {} == false)

-- outline: eligible, continuation flag irrelevant (P01): P01 needs only coverage and eligibility
#guard (mustProvideOutlineOfCoverage {employerSponsorsHealthCoverage := true, employeeEligible := true, mayRemainEligibleForContinuationOptions := true} == true)

-- outline: not eligible, not terminated (P01): only eligible employees
#guard (mustProvideOutlineOfCoverage {employerSponsorsHealthCoverage := true, employeeEligible := false, mayRemainEligibleForContinuationOptions := true} == false)

-- notify: terminated with options (P02): upon termination, notify options
#guard (mustNotifyContinuationOptions {employerSponsorsHealthCoverage := true, employeeEligible := true, employmentTerminated := true, mayRemainEligibleForContinuationOptions := true} == true)

-- notify: not terminated (P02): duty arises upon termination
#guard (mustNotifyContinuationOptions {employerSponsorsHealthCoverage := true, employeeEligible := true, employmentTerminated := false, mayRemainEligibleForContinuationOptions := true} == false)

-- notify: no options remain (P02): only options for which employee may remain eligible
#guard (mustNotifyContinuationOptions {employerSponsorsHealthCoverage := true, employeeEligible := true, employmentTerminated := true, mayRemainEligibleForContinuationOptions := false} == false)

-- notify: no coverage (P02): no employer-sponsored coverage
#guard (mustNotifyContinuationOptions {employerSponsorsHealthCoverage := false, employeeEligible := true, employmentTerminated := true, mayRemainEligibleForContinuationOptions := false} == false)

-- notify: nothing (P02): no facts
#guard (mustNotifyContinuationOptions {} == false)

-- notify: not terminated, no options (P02): not terminated
#guard (mustNotifyContinuationOptions {employerSponsorsHealthCoverage := true, employeeEligible := true} == false)

-- both duties: active eligible employee (P01 P02): outline yes; notice only upon termination
#guard ((mustProvideOutlineOfCoverage {employerSponsorsHealthCoverage := true, employeeEligible := true, mayRemainEligibleForContinuationOptions := true}, mustNotifyContinuationOptions {employerSponsorsHealthCoverage := true, employeeEligible := true, mayRemainEligibleForContinuationOptions := true}) == (true, false))

-- audit 1 case 0 (whole section): Subdivision (b) is not limited to health coverage. It covers 'any employer-sponsored coverage', and the employee has been terminated and may remain eligible for continuation options. The fact that there is no employer-sponsored health plan therefore does not remove the duty. The other side's argument is that subdivision (a)'s health-coverage context limits (b), but (b) drops the word 'health', so that argument is weaker.
#guard (mustNotifyContinuationOptions { employerSponsorsHealthCoverage := false, employmentTerminated := true, mayRemainEligibleForContinuationOptions := true } == true)

end CaliforniaLaw.LAB.S2808
