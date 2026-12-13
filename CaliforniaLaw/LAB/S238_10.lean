/-!
# Labor Code § 238.10

Status: **passed**

## The law

Stats. 2025, Ch. 747, Sec. 4 (SB 261, 2025-26 session). In force from 2026-01-01.

**P01** The court shall award a prevailing plaintiff all reasonable attorney’s fees and costs in any action brought by a judgment creditor, the Labor Commissioner, or a public prosecutor, as defined in Section 180, to enforce a final judgment arising from the nonpayment of wages, penalties, or other amounts owed arising from work performed in this state, or to otherwise induce compliance by or
impose lawful consequences on a judgment debtor for nonsatisfaction of a final judgment arising from the
nonpayment of wages, penalties, or other amounts owed arising from work performed in this state.
-/

/-!
## Choices made where the text is open

- "all reasonable attorney's fees and costs": the reasonable amounts come from the court via the input fields; the rule does not decide what is reasonable.
- Is a party "prevailing" only when it wins the enforcement action in full, or in part? I use the plaintiffPrevailed flag.
- Does "in any action brought by a judgment creditor, the Labor Commissioner, or a public prosecutor" exclude an assignee or other plaintiff? I treated Plaintiff.other as not covered.
-/

/-!
## Points a checker marked as unclear or missing

- P01 has two prongs: enforcing the final judgment, or inducing compliance/imposing consequences for not satisfying it. Both are folded into one flag, enforcesJudgment. The wage, penalty or other-amount origin and in-state work are folded into judgmentFromWorkInState, which also implicitly assumes the judgment is final. P01 treats each prong identically, so the merge does not change any result.
-/

namespace CaliforniaLaw.LAB.S238_10

/-- Who brought the action (P01). -/
inductive Plaintiff where
  /-- A judgment creditor. -/
  | judgmentCreditor
  /-- The Labor Commissioner. -/
  | laborCommissioner
  /-- A public prosecutor as defined in Lab. Code 180. -/
  | publicProsecutor
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about an action to enforce a wage judgment (Lab. Code 238.10). Money in cents. -/
structure Case where
  /-- Who brought the action (P01). -/
  plaintiff : Plaintiff := Plaintiff.judgmentCreditor
  /-- The action is to enforce a final judgment, or to induce compliance or impose lawful consequences on a judgment debtor for nonsatisfaction of it (P01). -/
  enforcesJudgment : Bool := true
  /-- The judgment arises from nonpayment of wages, penalties, or other amounts owed arising from work performed in California (P01). -/
  judgmentFromWorkInState : Bool := true
  /-- The plaintiff prevailed (P01). -/
  plaintiffPrevailed : Bool := false
  /-- Attorney's fees in cents that the court finds reasonable (P01). -/
  reasonableFeesCents : Nat := 0
  /-- Costs in cents that the court finds reasonable (P01). -/
  reasonableCostsCents : Nat := 0
  deriving DecidableEq, Repr

/-- Total cents of reasonable attorney's fees and costs the court must award the plaintiff (P01); 0 if the section does not require an award. -/
/- P01: "The court shall award a prevailing plaintiff all reasonable attorney's fees and costs in any action brought by a judgment creditor, the Labor Commissioner, or a public prosecutor ... to enforce a final judgment arising from the nonpayment of wages, penalties, or other amounts owed arising from work performed in this state, or to otherwise induce compliance ... for nonsatisfaction of a final judgment" -/
def mandatoryAwardCents (c : Case) : Nat :=
  if c.plaintiff != Plaintiff.other && c.enforcesJudgment && c.judgmentFromWorkInState && c.plaintiffPrevailed
  then c.reasonableFeesCents + c.reasonableCostsCents
  else 0

def testBase : Case :=
  { plaintiffPrevailed := true, reasonableFeesCents := 5000, reasonableCostsCents := 250 }

#guard mandatoryAwardCents testBase == 5250
#guard mandatoryAwardCents { testBase with plaintiffPrevailed := false } == 0
#guard mandatoryAwardCents { testBase with plaintiff := Plaintiff.other } == 0
#guard mandatoryAwardCents { testBase with plaintiff := Plaintiff.laborCommissioner } == 5250
#guard mandatoryAwardCents { testBase with plaintiff := Plaintiff.publicProsecutor } == 5250
#guard mandatoryAwardCents { testBase with enforcesJudgment := false } == 0
#guard mandatoryAwardCents { testBase with judgmentFromWorkInState := false } == 0
#guard mandatoryAwardCents { testBase with reasonableFeesCents := 0, reasonableCostsCents := 0 } == 0
#guard mandatoryAwardCents { testBase with reasonableCostsCents := 0 } == 5000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- judgment creditor prevails (P01): all reasonable fees and costs: 100000 + 5000
#guard (mandatoryAwardCents {plaintiffPrevailed := true, reasonableFeesCents := 100000, reasonableCostsCents := 5000} == 105000)

-- Labor Commissioner prevails (P01): listed plaintiff
#guard (mandatoryAwardCents {plaintiff := Plaintiff.laborCommissioner, plaintiffPrevailed := true, reasonableFeesCents := 100000, reasonableCostsCents := 5000} == 105000)

-- public prosecutor prevails (P01): listed plaintiff
#guard (mandatoryAwardCents {plaintiff := Plaintiff.publicProsecutor, plaintiffPrevailed := true, reasonableFeesCents := 2500, reasonableCostsCents := 0} == 2500)

-- other plaintiff (P01): not a listed plaintiff
#guard (mandatoryAwardCents {plaintiff := Plaintiff.other, plaintiffPrevailed := true, reasonableFeesCents := 100000, reasonableCostsCents := 5000} == 0)

-- plaintiff lost (P01): only a prevailing plaintiff
#guard (mandatoryAwardCents {reasonableFeesCents := 100000, reasonableCostsCents := 5000} == 0)

-- Labor Commissioner lost (P01): only a prevailing plaintiff
#guard (mandatoryAwardCents {plaintiff := Plaintiff.laborCommissioner, reasonableFeesCents := 100000, reasonableCostsCents := 5000} == 0)

-- public prosecutor lost (P01): only a prevailing plaintiff
#guard (mandatoryAwardCents {plaintiff := Plaintiff.publicProsecutor, reasonableFeesCents := 100, reasonableCostsCents := 100} == 0)

-- not an enforcement action (P01): must enforce or induce compliance with final judgment
#guard (mandatoryAwardCents {enforcesJudgment := false, plaintiffPrevailed := true, reasonableFeesCents := 100000, reasonableCostsCents := 5000} == 0)

-- work outside the state (P01): judgment must arise from work performed in this state
#guard (mandatoryAwardCents {judgmentFromWorkInState := false, plaintiffPrevailed := true, reasonableFeesCents := 100000, reasonableCostsCents := 5000} == 0)

-- prosecutor, work outside the state (P01): judgment must arise from work performed in this state
#guard (mandatoryAwardCents {plaintiff := Plaintiff.publicProsecutor, judgmentFromWorkInState := false, plaintiffPrevailed := true, reasonableFeesCents := 100000, reasonableCostsCents := 5000} == 0)

-- costs only (P01): fees and costs both awarded
#guard (mandatoryAwardCents {plaintiff := Plaintiff.laborCommissioner, plaintiffPrevailed := true, reasonableFeesCents := 0, reasonableCostsCents := 777} == 777)

-- fees only (P01): all reasonable fees
#guard (mandatoryAwardCents {plaintiffPrevailed := true, reasonableFeesCents := 12345, reasonableCostsCents := 0} == 12345)

-- prevailing, nothing reasonable (P01): 0 + 0
#guard (mandatoryAwardCents {plaintiffPrevailed := true} == 0)

end CaliforniaLaw.LAB.S238_10
