/-!
# Labor Code § 2801

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** In any action to recover damages for a personal injury sustained within this State by an employee while engaged in the line of his duty or the course of his employment as such, or for death resulting from personal injury so sustained, in which recovery is sought upon the ground of want of ordinary or reasonable care of the employer, or of any officer, agent or servant of the employer, the fact that such employee has been guilty of contributory negligence shall not bar a recovery therein where his contributory negligence was slight and that of the employer was gross, in comparison, but the damages may be diminished by the jury in proportion to the amount of negligence attributable to such employee.

**P02** It shall be conclusively presumed that such employee was not guilty of contributory negligence in any case where the violation of any law enacted for the safety of employees contributed to such employee’s injury.

**P03** It shall not be a defense that:

**P04** (a) The employee either expressly or impliedly assumed the risk of the hazard complained of.

**P05** (b) The injury or death was caused in whole or in part by the want of ordinary or reasonable care of a fellow servant.

**P06** No contract, or regulation, shall exempt the employer from any provisions of this section.
-/

/-!
## Choices made where the text is open

- P02 (conclusive presumption of no contributory negligence) is read as applying only inside actions described in P01, and as taking priority over the slight/gross test. Confirm.
- P03-P05 ("It shall not be a defense that ...") are read as barring those defenses only in actions described in P01. Confirm.
- When the section applies but the employee was not negligent at all (or the slight/gross test fails), the result is notDecidedBySection. Confirm.
- When no defense is raised, defenseAvailable is false (nothing to be available). Confirm.
- "slight" and "gross, in comparison" are judgments left to the court or jury; they are taken as inputs.
- Death actions: the header folds them into inCourseOfEmployment; the injury-in-California condition for death cases is read the same way.
- Section applies but employee not contributorily negligent and no safety-law violation: which Effect value results.
- Whether the P02 conclusive presumption reaches cases outside P01's scope (e.g. injury outside California).
- Whether assumption-of-risk / fellow-servant defenses are available when the action falls outside P01's scope (P03 does not restate the scope).
- Value of defenseAvailable when no defense is raised (Defense.none).
- Whether a contract purporting to exempt the employer affects availability of an "other" defense.
-/

/-!
## Points a checker marked as unclear or missing

- P02 is given priority over P01 and is limited to actions within P01's scope ('such employee'). Both are fair readings.
- defenseAvailable returns true for assumption of risk or fellow-servant defenses when the action is outside P01's scope. P03 is read as limited to this section's actions. That is a fair reading.
- when there is no contributory negligence and no safety violation, the result is notDecidedBySection. The section has nothing to decide there, so this is acceptable.
- Defense has no 'contributory negligence' case. When the employer raises contributory negligence where P01 (slight vs gross) or P02 (safety-law violation) applies, the model's only option is Defense.other, and defenseAvailable returns true. The bar question is answered only through contributoryEffect.
-/

namespace CaliforniaLaw.LAB.S2801

/-- What the employer argues as a defense. -/
inductive Defense where
  /-- No such defense. -/
  | none
  /-- Employee expressly or impliedly assumed the risk (P04). -/
  | assumedRisk
  /-- Injury caused in whole or part by a fellow servant's lack of care (P05). -/
  | fellowServant
  /-- Any other defense. -/
  | other
  deriving DecidableEq, Repr

/-- Effect of contributory negligence on recovery. -/
inductive Effect where
  /-- This section does not apply. -/
  | notApplicable
  /-- Employee conclusively presumed not contributorily negligent (P02). -/
  | conclusivelyNotNegligent
  /-- Contributory negligence does not bar recovery, but damages may be diminished proportionally (P01). -/
  | notBarDamagesDiminished
  /-- Section applies but does not decide the effect (negligence not slight / employer's not gross). -/
  | notDecidedBySection
  deriving DecidableEq, Repr

/-- An employee injury action (LAB 2801). -/
structure Case where
  /-- P01: injury was sustained within California. -/
  injuryInCalifornia : Bool := false
  /-- P01: employee was engaged in the line of duty or course of employment (or the action is for death resulting). -/
  inCourseOfEmployment : Bool := false
  /-- P01: recovery is sought on the ground of want of ordinary or reasonable care of the employer or its officer, agent or servant. -/
  soughtOnEmployerWantOfCare : Bool := false
  /-- P01: the employee was guilty of contributory negligence. -/
  employeeContributorilyNegligent : Bool := false
  /-- P01: the employee's contributory negligence was slight in comparison with the employer's. -/
  employeeNegligenceSlight : Bool := false
  /-- P01: the employer's negligence was gross in comparison. -/
  employerNegligenceGross : Bool := false
  /-- P02: violation of a law enacted for the safety of employees contributed to the injury. -/
  safetyLawViolationContributed : Bool := false
  /-- P03-P05: the defense the employer raises. -/
  defenseRaised : Defense := .none
  /-- P06: a contract or regulation purports to exempt the employer. -/
  contractPurportsToExempt : Bool := false
  deriving DecidableEq, Repr

-- P01: "In any action to recover damages for a personal injury sustained within this State by an
-- employee while engaged in the line of his duty or the course of his employment ..., in which
-- recovery is sought upon the ground of want of ordinary or reasonable care of the employer ..."
def sectionApplies (c : Case) : Bool :=
  c.injuryInCalifornia && c.inCourseOfEmployment && c.soughtOnEmployerWantOfCare

/-- Effect of the employee's contributory negligence on recovery (P01, P02). -/
-- P01: "the fact that such employee has been guilty of contributory negligence shall not bar a
-- recovery therein where his contributory negligence was slight and that of the employer was gross,
-- in comparison, but the damages may be diminished by the jury in proportion ..."
-- P02: "It shall be conclusively presumed that such employee was not guilty of contributory
-- negligence in any case where the violation of any law enacted for the safety of employees
-- contributed to such employee's injury."
-- P06: "No contract, or regulation, shall exempt the employer from any provisions of this section."
-- so contractPurportsToExempt is deliberately ignored.
-- P02 is read as applying within actions covered by P01, and taking priority over P01's test.
def contributoryEffect (c : Case) : Effect :=
  if !sectionApplies c then Effect.notApplicable
  else if c.safetyLawViolationContributed then Effect.conclusivelyNotNegligent
  else if c.employeeContributorilyNegligent && c.employeeNegligenceSlight && c.employerNegligenceGross
  then Effect.notBarDamagesDiminished
  else Effect.notDecidedBySection

/-- True if the raised defense is available to the employer (P03-P06). False for assumption of risk or fellow-servant defenses when this section applies. Does not cover other defenses' merits. -/
-- P03-P05: "It shall not be a defense that: (a) The employee either expressly or impliedly assumed
-- the risk of the hazard complained of. (b) The injury or death was caused in whole or in part by
-- the want of ordinary or reasonable care of a fellow servant."
-- P06: no contract or regulation can exempt the employer (contract flag ignored).
-- No defense raised: nothing is available, so false.
def defenseAvailable (c : Case) : Bool :=
  match c.defenseRaised with
  | Defense.none => false
  | Defense.assumedRisk => !sectionApplies c
  | Defense.fellowServant => !sectionApplies c
  | Defense.other => true

def fullCase : Case :=
  { injuryInCalifornia := true, inCourseOfEmployment := true, soughtOnEmployerWantOfCare := true }

#guard contributoryEffect {} == Effect.notApplicable
#guard contributoryEffect { fullCase with injuryInCalifornia := false } == Effect.notApplicable
#guard contributoryEffect { fullCase with soughtOnEmployerWantOfCare := false } == Effect.notApplicable
#guard contributoryEffect { fullCase with safetyLawViolationContributed := true } == Effect.conclusivelyNotNegligent
#guard contributoryEffect { fullCase with employeeContributorilyNegligent := true, employeeNegligenceSlight := true, employerNegligenceGross := true } == Effect.notBarDamagesDiminished
#guard contributoryEffect { fullCase with employeeContributorilyNegligent := true, employeeNegligenceSlight := true } == Effect.notDecidedBySection
#guard contributoryEffect { fullCase with employeeContributorilyNegligent := true, employerNegligenceGross := true } == Effect.notDecidedBySection
#guard contributoryEffect { fullCase with contractPurportsToExempt := true } == Effect.notDecidedBySection
#guard defenseAvailable { fullCase with defenseRaised := Defense.assumedRisk } == false
#guard defenseAvailable { fullCase with defenseRaised := Defense.fellowServant } == false
#guard defenseAvailable { fullCase with defenseRaised := Defense.other } == true
#guard defenseAvailable { fullCase with defenseRaised := Defense.assumedRisk, contractPurportsToExempt := true } == false
#guard defenseAvailable { defenseRaised := Defense.assumedRisk } == true
#guard defenseAvailable fullCase == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- slight vs gross (P01): slight vs gross does not bar; damages diminished
#guard (contributoryEffect {injuryInCalifornia := true, inCourseOfEmployment := true, soughtOnEmployerWantOfCare := true, employeeContributorilyNegligent := true, employeeNegligenceSlight := true, employerNegligenceGross := true} == Effect.notBarDamagesDiminished)

-- slight but employer not gross (P01): both conditions needed
#guard (contributoryEffect {injuryInCalifornia := true, inCourseOfEmployment := true, soughtOnEmployerWantOfCare := true, employeeContributorilyNegligent := true, employeeNegligenceSlight := true} == Effect.notDecidedBySection)

-- gross employer, not slight (P01): both conditions needed
#guard (contributoryEffect {injuryInCalifornia := true, inCourseOfEmployment := true, soughtOnEmployerWantOfCare := true, employeeContributorilyNegligent := true, employerNegligenceGross := true} == Effect.notDecidedBySection)

-- safety law violation (P02): conclusive presumption
#guard (contributoryEffect {injuryInCalifornia := true, inCourseOfEmployment := true, soughtOnEmployerWantOfCare := true, safetyLawViolationContributed := true} == Effect.conclusivelyNotNegligent)

-- safety violation overrides negligence finding (P01 P02): conclusively presumed not negligent in any case where safety law violation contributed
#guard (contributoryEffect {injuryInCalifornia := true, inCourseOfEmployment := true, soughtOnEmployerWantOfCare := true, employeeContributorilyNegligent := true, safetyLawViolationContributed := true} == Effect.conclusivelyNotNegligent)

-- safety violation with slight/gross (P01 P02): conclusive presumption: no diminution
#guard (contributoryEffect {injuryInCalifornia := true, inCourseOfEmployment := true, soughtOnEmployerWantOfCare := true, employeeContributorilyNegligent := true, employeeNegligenceSlight := true, employerNegligenceGross := true, safetyLawViolationContributed := true} == Effect.conclusivelyNotNegligent)

-- injury outside California (P01): injury must be sustained within this State
#guard (contributoryEffect {inCourseOfEmployment := true, soughtOnEmployerWantOfCare := true, employeeContributorilyNegligent := true, employeeNegligenceSlight := true, employerNegligenceGross := true} == Effect.notApplicable)

-- not in course of employment (P01): must be in line of duty or course of employment
#guard (contributoryEffect {injuryInCalifornia := true, soughtOnEmployerWantOfCare := true, employeeContributorilyNegligent := true, employeeNegligenceSlight := true, employerNegligenceGross := true} == Effect.notApplicable)

-- not based on employer want of care (P01): recovery must be sought on employer's want of care
#guard (contributoryEffect {injuryInCalifornia := true, inCourseOfEmployment := true, employeeContributorilyNegligent := true, employeeNegligenceSlight := true, employerNegligenceGross := true} == Effect.notApplicable)

-- assumed risk defense (P03 P04): assumption of risk is not a defense
#guard (defenseAvailable {injuryInCalifornia := true, inCourseOfEmployment := true, soughtOnEmployerWantOfCare := true, defenseRaised := Defense.assumedRisk} == false)

-- fellow servant defense (P03 P05): fellow-servant negligence is not a defense
#guard (defenseAvailable {injuryInCalifornia := true, inCourseOfEmployment := true, soughtOnEmployerWantOfCare := true, defenseRaised := Defense.fellowServant} == false)

-- other defense (P03): section bars only the two listed defenses
#guard (defenseAvailable {injuryInCalifornia := true, inCourseOfEmployment := true, soughtOnEmployerWantOfCare := true, defenseRaised := Defense.other} == true)

-- assumed risk with exempting contract (P04 P06): no contract or regulation exempts employer
#guard (defenseAvailable {injuryInCalifornia := true, inCourseOfEmployment := true, soughtOnEmployerWantOfCare := true, defenseRaised := Defense.assumedRisk, contractPurportsToExempt := true} == false)

-- fellow servant with exempting contract and negligence (P01 P05 P06): still not a defense; contract cannot exempt
#guard (defenseAvailable {injuryInCalifornia := true, inCourseOfEmployment := true, soughtOnEmployerWantOfCare := true, employeeContributorilyNegligent := true, employeeNegligenceSlight := true, employerNegligenceGross := true, defenseRaised := Defense.fellowServant, contractPurportsToExempt := true} == false)

end CaliforniaLaw.LAB.S2801
