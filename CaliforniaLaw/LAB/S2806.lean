/-!
# Labor Code § 2806

Status: **passed**

## The law

Stats. 1992, Ch. 722, Sec. 8 (SB 485, 1991-92 session). In force from 1992-09-15.

**P01** (a) No employer, whether private or public, shall discontinue coverage for medical, surgical, or hospital benefits for employees unless the employer has notified and advised all covered employees in writing of any discontinuation of coverage, inclusive of nonrenewal and cancellation, but not inclusive of employment termination or cases in which substitute coverage has been provided, at least 15 days in advance of such discontinuation.

**P02** (b) If coverage is provided by a third party, failure of the employer to give the necessary notice shall not require the third party to continue the coverage beyond the date it would otherwise terminate.

**P03** (c) This section shall not apply to any employee welfare benefit plan that is subject to the Employee Retirement Income Security Act of 1974.
-/

/-!
## Choices made where the text is open

- "At least 15 days in advance": read as 15 days or more is enough; how days are counted is not stated.
- Substitute coverage is read as removing the notice duty entirely, whatever its quality or timing; the text does not say whether it must be equivalent or in place without a gap.
- The exclusion for employment termination is read as applying only when coverage ends because employment ends (EndKind.employmentTermination).
- Third-party coverage (P02) only limits what the third party must do; it does not change whether the employer violated (a).
-/

/-!
## Points a checker marked as unclear or missing

- 'notified and advised all covered employees' with zero covered employees is left to the allNotifiedInWriting flag; the code treats it as a caller-supplied fact, which is a fair reading.
-/

namespace CaliforniaLaw.LAB.S2806

/-- How coverage ends (LAB 2806). -/
inductive EndKind where
  /-- Nonrenewal of the coverage (P01). -/
  | nonrenewal
  /-- Cancellation of the coverage (P01). -/
  | cancellation
  /-- Any other discontinuation of coverage (P01). -/
  | otherDiscontinuation
  /-- Coverage ends only because the employee's employment ends (P01). -/
  | employmentTermination
  deriving DecidableEq, Repr

/-- Facts about an employer discontinuing medical, surgical, or hospital coverage (LAB 2806). -/
structure Case where
  /-- The employer discontinues coverage for medical, surgical or hospital benefits (private or public employer) (P01). -/
  coverageDiscontinued : Bool := false
  /-- How the coverage ends (P01). -/
  endKind : EndKind := EndKind.otherDiscontinuation
  /-- Substitute coverage has been provided (P01). -/
  substituteCoverageProvided : Bool := false
  /-- The plan is an employee welfare benefit plan subject to ERISA (P03). -/
  subjectToERISA : Bool := false
  /-- The employer notified and advised all covered employees in writing (P01). -/
  allNotifiedInWriting : Bool := false
  /-- Days between the written notice and the discontinuation (P01). -/
  noticeDaysInAdvance : Nat := 0
  /-- The coverage is provided by a third party (P02). -/
  coverageByThirdParty : Bool := false
  deriving DecidableEq, Repr

/-- True when the employer violated subdivision (a): notice was required but not given in writing to all covered employees at least 15 days ahead. It does NOT cover any liability of a third-party insurer (P02 says it need not continue coverage past its termination date). -/
-- P01: "No employer ... shall discontinue coverage for medical, surgical, or hospital benefits for employees unless the employer has notified and advised all covered employees in writing of any discontinuation of coverage, inclusive of nonrenewal and cancellation, but not inclusive of employment termination or cases in which substitute coverage has been provided, at least 15 days in advance of such discontinuation."
-- The "but not inclusive" carve-outs remove the duty (employment termination, substitute coverage); the notice must be in writing, to all, and at least 15 days ahead (15 itself is enough).
-- P03: "This section shall not apply to any employee welfare benefit plan that is subject to [ERISA]."
def employerViolated (c : Case) : Bool :=
  let noticeRequired : Bool :=
    c.coverageDiscontinued && !c.subjectToERISA && !c.substituteCoverageProvided
      && !(c.endKind == EndKind.employmentTermination)
  let noticeGiven : Bool := c.allNotifiedInWriting && decide (15 ≤ c.noticeDaysInAdvance)
  noticeRequired && !noticeGiven

#guard employerViolated { coverageDiscontinued := true, allNotifiedInWriting := true, noticeDaysInAdvance := 15 } == false
#guard employerViolated { coverageDiscontinued := true, allNotifiedInWriting := true, noticeDaysInAdvance := 14 } == true
#guard employerViolated { coverageDiscontinued := true, allNotifiedInWriting := true, noticeDaysInAdvance := 16 } == false
#guard employerViolated { coverageDiscontinued := true, allNotifiedInWriting := false, noticeDaysInAdvance := 30 } == true
#guard employerViolated { coverageDiscontinued := false } == false
#guard employerViolated { coverageDiscontinued := true, endKind := EndKind.employmentTermination } == false
#guard employerViolated { coverageDiscontinued := true, substituteCoverageProvided := true } == false
#guard employerViolated { coverageDiscontinued := true, subjectToERISA := true } == false
#guard employerViolated { coverageDiscontinued := true, endKind := EndKind.nonrenewal } == true
#guard employerViolated { coverageDiscontinued := true, endKind := EndKind.cancellation, allNotifiedInWriting := true, noticeDaysInAdvance := 0 } == true
#guard employerViolated { coverageDiscontinued := true, coverageByThirdParty := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nonrenewal no notice (P01): no written notice given
#guard (employerViolated {coverageDiscontinued := true, endKind := EndKind.nonrenewal} == true)

-- notice exactly 15 days (P01): at least 15 days
#guard (employerViolated {coverageDiscontinued := true, endKind := EndKind.nonrenewal, allNotifiedInWriting := true, noticeDaysInAdvance := 15} == false)

-- notice 14 days (P01): less than 15 days
#guard (employerViolated {coverageDiscontinued := true, endKind := EndKind.nonrenewal, allNotifiedInWriting := true, noticeDaysInAdvance := 14} == true)

-- notice 16 days (P01): more than 15 days
#guard (employerViolated {coverageDiscontinued := true, endKind := EndKind.nonrenewal, allNotifiedInWriting := true, noticeDaysInAdvance := 16} == false)

-- cancellation 14 days (P01): cancellation is included
#guard (employerViolated {coverageDiscontinued := true, endKind := EndKind.cancellation, allNotifiedInWriting := true, noticeDaysInAdvance := 14} == true)

-- other discontinuation 15 days (P01): timely notice
#guard (employerViolated {coverageDiscontinued := true, endKind := EndKind.otherDiscontinuation, allNotifiedInWriting := true, noticeDaysInAdvance := 15} == false)

-- time enough but not all in writing (P01): all covered employees must be notified in writing
#guard (employerViolated {coverageDiscontinued := true, endKind := EndKind.otherDiscontinuation, allNotifiedInWriting := false, noticeDaysInAdvance := 30} == true)

-- employment termination (P01): not inclusive of employment termination
#guard (employerViolated {coverageDiscontinued := true, endKind := EndKind.employmentTermination} == false)

-- substitute coverage (P01): not inclusive of substitute coverage cases
#guard (employerViolated {coverageDiscontinued := true, endKind := EndKind.cancellation, substituteCoverageProvided := true} == false)

-- ERISA plan (P03): section does not apply to ERISA plans
#guard (employerViolated {coverageDiscontinued := true, endKind := EndKind.cancellation, subjectToERISA := true} == false)

-- no discontinuation (P01): nothing discontinued
#guard (employerViolated {coverageDiscontinued := false} == false)

-- third-party coverage no notice (P01 P02): P02 limits third party's duty only; employer still violated
#guard (employerViolated {coverageDiscontinued := true, endKind := EndKind.nonrenewal, coverageByThirdParty := true} == true)

-- third-party coverage timely notice (P01 P02): timely notice
#guard (employerViolated {coverageDiscontinued := true, endKind := EndKind.nonrenewal, coverageByThirdParty := true, allNotifiedInWriting := true, noticeDaysInAdvance := 15} == false)

end CaliforniaLaw.LAB.S2806
