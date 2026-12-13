/-!
# Business and Professions Code § 17556

Status: **passed**

## The law

Stats. 1995, Ch. 772, Sec. 2 (SB 142, 1995-96 session). In force from 1996-01-01.

**P01** (a) Where any school or student, or that student’s parent or guardian, is injured by a violation of this article, the school, the student, or his or her parent or guardian, may bring an action for recovery of damages or for injunctive relief, or both.

**P02** Proceedings for injunctive relief shall be governed by Chapter 3 (commencing with Section 525) of Title 7 of Part 2 of the Code of Civil Procedure, except that no undertaking shall be required.

**P03** (b) Judgment shall be entered for
actual damages.

**P04** An award, if the trial court deems it proper, may be entered for punitive damages.

**P05** The plaintiff shall also be entitled to reasonable attorney’s fees and costs.

**P06** (c) The remedies or penalties provided by this article are not exclusive to each other nor to any other remedies or penalties provided under any other law, and shall not be construed as a limitation on any other applicable remedy or penalty.
-/

/-!
## Choices made where the text is open

- Are attorney's fees and costs available only to a plaintiff who wins judgment, or also to one who wins only an injunction? I tied them to judgment (the header's fact is judgment).
- Does "judgment shall be entered for actual damages" apply if actual damages are zero or only injunctive relief was sought? I returned the found amount whenever judgment exists.
- Punitive damages: I required both a judgment and the court's finding that it is proper; the text only mentions the court's view.
- Does a claimant who is not a school, student or parent/guardian (for example a student's other relative) have no action? I assumed so.
- Fees and costs (P05) when the plaintiff has not obtained judgment: "The plaintiff shall also be entitled" is not expressly tied to winning.
- Punitive damages (P04) when no judgment has been obtained but the court deems them proper.
- Fees, costs or punitive damages for a plaintiff who is not a school, student, or parent/guardian, or who was not injured, but who nevertheless obtained judgment.
-/

/-!
## Points a checker marked as unclear or missing

- P05 'The plaintiff shall also be entitled to reasonable attorney's fees and costs' has no condition stated. The code ties it to an eligible plaintiff who obtains judgment. That fits 'also' following the judgment provisions of (b).
-/

namespace CaliforniaLaw.BPC.S17556

/-- Who the claimant is (P01). -/
inductive Claimant where
  /-- A school. -/
  | school
  /-- A student. -/
  | student
  /-- A student's parent or guardian. -/
  | parentOrGuardian
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a civil claim for a violation of this article (BPC 17556). -/
structure Case where
  /-- Who the claimant is (P01). -/
  claimant : Claimant := Claimant.other
  /-- The claimant was injured by a violation of this article (P01). -/
  injuredByViolation : Bool := false
  /-- The plaintiff has obtained judgment (P03, P05). -/
  plaintiffObtainedJudgment : Bool := false
  /-- Actual damages found, in cents (P03). -/
  actualDamagesCents : Nat := 0
  /-- The trial court deems an award of punitive damages proper; a question left to the court (P04). -/
  courtDeemsPunitiveProper : Bool := false
  deriving DecidableEq, Repr

/-- True if the claimant may bring an action for damages or injunctive relief (P01). -/
/- "Where any school or student, or that student's parent or guardian, is injured by a violation
   of this article, the school, the student, or his or her parent or guardian, may bring an
   action for recovery of damages or for injunctive relief, or both." -/
def mayBringAction (c : Case) : Bool :=
  (c.claimant == Claimant.school || c.claimant == Claimant.student ||
    c.claimant == Claimant.parentOrGuardian) && c.injuredByViolation

/-- True if the plaintiff is entitled to reasonable attorney's fees and costs (P05). Does NOT cover the amount. -/
/- "The plaintiff shall also be entitled to reasonable attorney's fees and costs."
   Reading: tied to obtaining judgment as an eligible plaintiff. -/
def entitledToFeesAndCosts (c : Case) : Bool :=
  mayBringAction c && c.plaintiffObtainedJudgment

/-- True if punitive damages may be entered (P04). Does NOT cover the amount. -/
/- "An award, if the trial court deems it proper, may be entered for punitive damages." -/
def mayEnterPunitiveDamages (c : Case) : Bool :=
  mayBringAction c && c.plaintiffObtainedJudgment && c.courtDeemsPunitiveProper

/-- Actual damages the judgment must be entered for, in cents (P03); 0 if no judgment. Does NOT include punitive damages, fees or costs. -/
/- "Judgment shall be entered for actual damages." -/
def judgmentActualDamagesCents (c : Case) : Nat :=
  if mayBringAction c && c.plaintiffObtainedJudgment then c.actualDamagesCents else 0

def base : Case :=
  { claimant := Claimant.student, injuredByViolation := true,
    plaintiffObtainedJudgment := true, actualDamagesCents := 5000 }

#guard mayBringAction base = true
#guard mayBringAction { base with claimant := Claimant.school } = true
#guard mayBringAction { base with claimant := Claimant.parentOrGuardian } = true
#guard mayBringAction { base with claimant := Claimant.other } = false
#guard mayBringAction { base with injuredByViolation := false } = false
#guard entitledToFeesAndCosts base = true
#guard entitledToFeesAndCosts { base with plaintiffObtainedJudgment := false } = false
#guard mayEnterPunitiveDamages base = false
#guard mayEnterPunitiveDamages { base with courtDeemsPunitiveProper := true } = true
#guard mayEnterPunitiveDamages { base with courtDeemsPunitiveProper := true, plaintiffObtainedJudgment := false } = false
#guard judgmentActualDamagesCents base = 5000
#guard judgmentActualDamagesCents { base with plaintiffObtainedJudgment := false } = 0
#guard judgmentActualDamagesCents { base with actualDamagesCents := 0 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- injured school may sue (P01): school injured by violation
#guard (mayBringAction {claimant := Claimant.school, injuredByViolation := true} == true)

-- injured student may sue (P01): student injured
#guard (mayBringAction {claimant := Claimant.student, injuredByViolation := true} == true)

-- injured parent may sue (P01): parent or guardian injured
#guard (mayBringAction {claimant := Claimant.parentOrGuardian, injuredByViolation := true} == true)

-- uninjured student (P01): must be injured by violation
#guard (mayBringAction {claimant := Claimant.student, injuredByViolation := false} == false)

-- uninjured school (P01): must be injured by violation
#guard (mayBringAction {claimant := Claimant.school, injuredByViolation := false} == false)

-- other person injured (P01): only school, student, parent or guardian named
#guard (mayBringAction {claimant := Claimant.other, injuredByViolation := true} == false)

-- fees after judgment (P05): plaintiff entitled to fees and costs
#guard (entitledToFeesAndCosts {claimant := Claimant.student, injuredByViolation := true, plaintiffObtainedJudgment := true, actualDamagesCents := 50000} == true)

-- fees after judgment, school, zero damages (P05): fees not tied to damage amount
#guard (entitledToFeesAndCosts {claimant := Claimant.school, injuredByViolation := true, plaintiffObtainedJudgment := true} == true)

-- punitive when court deems proper (P04): if trial court deems proper
#guard (mayEnterPunitiveDamages {claimant := Claimant.student, injuredByViolation := true, plaintiffObtainedJudgment := true, actualDamagesCents := 50000, courtDeemsPunitiveProper := true} == true)

-- no punitive when court does not deem proper (P04): court discretion not exercised
#guard (mayEnterPunitiveDamages {claimant := Claimant.student, injuredByViolation := true, plaintiffObtainedJudgment := true, actualDamagesCents := 50000, courtDeemsPunitiveProper := false} == false)

-- actual damages entered (P03): judgment for actual damages
#guard (judgmentActualDamagesCents {claimant := Claimant.student, injuredByViolation := true, plaintiffObtainedJudgment := true, actualDamagesCents := 150000} == 150000)

-- actual damages one cent (P03): judgment for actual damages
#guard (judgmentActualDamagesCents {claimant := Claimant.parentOrGuardian, injuredByViolation := true, plaintiffObtainedJudgment := true, actualDamagesCents := 1} == 1)

-- actual damages not inflated by punitive (P03 P04): actual only
#guard (judgmentActualDamagesCents {claimant := Claimant.school, injuredByViolation := true, plaintiffObtainedJudgment := true, actualDamagesCents := 250000, courtDeemsPunitiveProper := true} == 250000)

-- zero actual damages (P03): actual damages are zero
#guard (judgmentActualDamagesCents {claimant := Claimant.student, injuredByViolation := true, plaintiffObtainedJudgment := true, actualDamagesCents := 0} == 0)

-- no judgment, zero (P03): no judgment entered
#guard (judgmentActualDamagesCents {claimant := Claimant.student, injuredByViolation := true, plaintiffObtainedJudgment := false, actualDamagesCents := 150000} == 0)

end CaliforniaLaw.BPC.S17556
