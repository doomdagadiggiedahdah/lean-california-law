/-!
# Labor Code § 1102.6

Status: **passed**

## The law

Stats. 2003, Ch. 484, Sec. 3 (SB 777, 2003-04 session). In force from 2004-01-01.

**P01** In a civil action or administrative proceeding brought pursuant to Section 1102.5, once it has been demonstrated by a preponderance of the evidence that an activity proscribed by Section 1102.5 was a contributing factor in the alleged prohibited action against the employee, the employer shall have the burden of proof to demonstrate by clear and convincing evidence that the alleged action would have occurred for legitimate, independent reasons even if the employee had not engaged in activities protected by Section 1102.5.
-/

/-!
## Points a checker marked as unclear or missing

- P01 decides only who bears the burden and to what standard. The model treats 'contributing factor shown by preponderance' and 'employer met clear-and-convincing showing of legitimate, independent reasons' as given Bools, so the evidentiary standards are folded into the facts rather than computed. That is a fair encoding.
- 'civil action or administrative proceeding brought pursuant to Section 1102.5' is merged into one Bool, underSection1102_5. Either kind of proceeding sets it to true, which matches the 'or'.
-/

namespace CaliforniaLaw.LAB.S1102_6

structure Case where
  /-- The proceeding is a civil action or administrative proceeding brought under Section 1102.5 (P01). -/
  underSection1102_5 : Bool := true
  /-- Employee has shown by a preponderance of the evidence that activity proscribed by Section 1102.5 was a
      contributing factor in the alleged prohibited action against them (P01). -/
  contributingFactorShown : Bool := false
  /-- Employer has demonstrated by clear and convincing evidence that the action would have occurred for legitimate,
      independent reasons even if the employee had not engaged in protected activity (P01). -/
  employerShowsLegitimateReasons : Bool := false
  deriving DecidableEq, Repr

/-- Result of the burden allocation (P01). -/
inductive Outcome where
  /-- The employer has no burden: the contributing factor was not shown or this provision does not apply. -/
  | burdenNotShifted
  /-- Burden shifted and the employer met it. -/
  | employerMetBurden
  /-- Burden shifted and the employer did not meet it. -/
  | employerFailedBurden
  deriving DecidableEq, Repr

/-- How the burden of proof falls under this section (P01). Does NOT decide liability, remedies or penalties under Section 1102.5. -/
-- P01: "In a civil action or administrative proceeding brought pursuant to Section 1102.5, once it has
-- been demonstrated by a preponderance of the evidence that an activity proscribed by Section 1102.5
-- was a contributing factor in the alleged prohibited action against the employee, the employer shall
-- have the burden of proof to demonstrate by clear and convincing evidence that the alleged action
-- would have occurred for legitimate, independent reasons even if the employee had not engaged in
-- activities protected by Section 1102.5."
def burdenOutcome (c : Case) : Outcome :=
  if c.underSection1102_5 && c.contributingFactorShown then
    if c.employerShowsLegitimateReasons then Outcome.employerMetBurden
    else Outcome.employerFailedBurden
  else Outcome.burdenNotShifted

#guard burdenOutcome {} = Outcome.burdenNotShifted
#guard burdenOutcome { contributingFactorShown := true } = Outcome.employerFailedBurden
#guard burdenOutcome { contributingFactorShown := true, employerShowsLegitimateReasons := true } = Outcome.employerMetBurden
#guard burdenOutcome { employerShowsLegitimateReasons := true } = Outcome.burdenNotShifted
#guard burdenOutcome { underSection1102_5 := false, contributingFactorShown := true } = Outcome.burdenNotShifted
#guard burdenOutcome { underSection1102_5 := false, contributingFactorShown := true, employerShowsLegitimateReasons := true } = Outcome.burdenNotShifted
#guard burdenOutcome { underSection1102_5 := false } = Outcome.burdenNotShifted
#guard burdenOutcome { contributingFactorShown := false, employerShowsLegitimateReasons := false } = Outcome.burdenNotShifted

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- shifted, employer meets (P01): burden shifted and met
#guard (burdenOutcome {contributingFactorShown := true, employerShowsLegitimateReasons := true} == Outcome.employerMetBurden)

-- shifted, employer fails (P01): burden shifted not met
#guard (burdenOutcome {contributingFactorShown := true, employerShowsLegitimateReasons := false} == Outcome.employerFailedBurden)

-- no contributing factor, employer shows (P01): shift requires contributing factor shown
#guard (burdenOutcome {contributingFactorShown := false, employerShowsLegitimateReasons := true} == Outcome.burdenNotShifted)

-- no contributing factor, employer silent (P01): no shift
#guard (burdenOutcome {} == Outcome.burdenNotShifted)

-- not under 1102.5, factor and reasons (P01): section applies only to 1102.5 proceedings
#guard (burdenOutcome {underSection1102_5 := false, contributingFactorShown := true, employerShowsLegitimateReasons := true} == Outcome.burdenNotShifted)

-- not under 1102.5, factor only (P01): not applicable
#guard (burdenOutcome {underSection1102_5 := false, contributingFactorShown := true} == Outcome.burdenNotShifted)

-- not under 1102.5, nothing (P01): not applicable
#guard (burdenOutcome {underSection1102_5 := false} == Outcome.burdenNotShifted)

-- not under 1102.5, reasons only (P01): not applicable
#guard (burdenOutcome {underSection1102_5 := false, employerShowsLegitimateReasons := true} == Outcome.burdenNotShifted)

-- shifted, failed is not met (P01): employer did not show
#guard (burdenOutcome {contributingFactorShown := true} != Outcome.employerMetBurden)

-- no factor is not a failure (P01): no burden to fail
#guard (burdenOutcome {employerShowsLegitimateReasons := false} != Outcome.employerFailedBurden)

-- not under 1102.5 not met (P01): section does not apply
#guard (burdenOutcome {underSection1102_5 := false, contributingFactorShown := true, employerShowsLegitimateReasons := true} != Outcome.employerMetBurden)

-- explicit under 1102.5, both (P01): burden shifted and met
#guard (burdenOutcome {underSection1102_5 := true, contributingFactorShown := true, employerShowsLegitimateReasons := true} == Outcome.employerMetBurden)

end CaliforniaLaw.LAB.S1102_6
