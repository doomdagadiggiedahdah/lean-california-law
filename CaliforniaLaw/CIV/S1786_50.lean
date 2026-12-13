/-!
# Civil Code § 1786.50

Status: **passed**

## The law

Stats. 2003, Ch. 146, Sec. 2 (AB 1399, 2003-04 session). In force from 2004-01-01.

**P01** (a) An investigative consumer reporting agency or user of information that fails to comply with any requirement under this title with respect to an investigative consumer report is liable to the consumer who is the subject of the report in an amount equal to the sum of all the following:

**P02** (1) Any actual damages sustained by the consumer as a result of the failure or, except in the case of class actions, ten thousand dollars ($10,000), whichever sum is greater.

**P03** (2) In the case of any successful action to enforce any liability under this chapter, the costs of the action together with reasonable attorney’s fees as determined by the court.

**P04** (b) If the court determines that the violation was grossly negligent or willful, the court may, in addition, assess, and the consumer may recover, punitive damages.

**P05** (c) Notwithstanding subdivision (a), an investigative consumer reporting agency or user of information that fails to comply with any requirement under this title with respect to an investigative consumer report shall not be liable to a consumer who is the subject of the report where the failure to comply results in a more favorable investigative consumer report than if there had not been a failure to comply.
-/

/-!
## Choices made where the text is open

- P03: The text says "this chapter" here but "this title" in P01 and P05. Modelled as meaning the same; a person should confirm.
- P05: Does the "more favorable report" bar also remove costs, attorney's fees and punitive damages? Modelled as yes (total is 0), since it says "shall not be liable".
- P02: In a class action the $10,000 floor is dropped, so only actual damages count (possibly 0). Modelled that way.
- P04: Punitive damages are discretionary ("may"); the model uses the amount the court assessed.
-/

/-!
## Points a checker marked as unclear or missing

- P05 says 'Notwithstanding subdivision (a)' but then says 'shall not be liable' in general. The code also wipes out punitive damages under (b), which is a fair reading of 'not liable'.
-/

namespace CaliforniaLaw.CIV.S1786_50

/-- Facts about a failure to comply with the investigative consumer report title (CIV 1786.50). Money in cents. -/
structure Case where
  /-- True if the defendant is an investigative consumer reporting agency or a user of information, and failed to comply with a requirement of the title regarding an investigative consumer report about the plaintiff consumer (P01). -/
  failedToComply : Bool := false
  /-- Actual damages the consumer sustained as a result of the failure, in cents (P02). -/
  actualDamagesCents : Nat := 0
  /-- True if the action is a class action (P02: the $10,000 floor does not apply). -/
  isClassAction : Bool := false
  /-- True if the consumer brought a successful action to enforce the liability (P03). -/
  successfulAction : Bool := false
  /-- Costs of the action, in cents (P03). -/
  costsCents : Nat := 0
  /-- Reasonable attorney's fees as determined by the court, in cents (P03). -/
  attorneyFeesCents : Nat := 0
  /-- True if the court determined the violation was grossly negligent or willful (P04). -/
  grossOrWillful : Bool := false
  /-- Punitive damages the court assesses, in cents, if it chooses to (P04). 0 if none. -/
  punitiveAssessedCents : Nat := 0
  /-- True if the failure to comply resulted in a more favorable report for the consumer than if there had been no failure (P05). -/
  resultedInMoreFavorableReport : Bool := false
  deriving DecidableEq, Repr

/-- Total liability in cents of the defendant to the consumer (P01-P05): actual damages or $10,000 if greater (floor not applied in class actions), plus costs and attorney's fees if the action succeeded, plus punitive damages if gross negligence or willfulness found; 0 if no failure or if the failure produced a more favorable report. Does NOT cover the limitation period or federal-action bars. -/
-- "(a) ... liable to the consumer ... in an amount equal to the sum of all the following:
--  (1) Any actual damages ... or, except in the case of class actions, ten thousand dollars
--  ($10,000), whichever sum is greater. (2) In the case of any successful action ..., the
--  costs of the action together with reasonable attorney's fees"
-- "(b) ... the court may, in addition, assess ... punitive damages."
-- "(c) Notwithstanding subdivision (a), ... shall not be liable ... where the failure to comply
--  results in a more favorable investigative consumer report"
-- Plainest reading: (c) wipes out all liability, including fees and punitive damages.
def totalLiabilityCents (c : Case) : Nat :=
  if !c.failedToComply || c.resultedInMoreFavorableReport then 0
  else
    let base := if c.isClassAction then c.actualDamagesCents
                else Nat.max c.actualDamagesCents 1000000
    let fees := if c.successfulAction then c.costsCents + c.attorneyFeesCents else 0
    let punitive := if c.grossOrWillful then c.punitiveAssessedCents else 0
    base + fees + punitive

#guard totalLiabilityCents {} == 0
#guard totalLiabilityCents { failedToComply := true } == 1000000
#guard totalLiabilityCents { failedToComply := true, actualDamagesCents := 999999 } == 1000000
#guard totalLiabilityCents { failedToComply := true, actualDamagesCents := 1000000 } == 1000000
#guard totalLiabilityCents { failedToComply := true, actualDamagesCents := 1000001 } == 1000001
#guard totalLiabilityCents { failedToComply := true, actualDamagesCents := 5000, isClassAction := true } == 5000
#guard totalLiabilityCents { failedToComply := true, successfulAction := true, costsCents := 300, attorneyFeesCents := 700 } == 1001000
#guard totalLiabilityCents { failedToComply := true, costsCents := 300, attorneyFeesCents := 700 } == 1000000
#guard totalLiabilityCents { failedToComply := true, grossOrWillful := true, punitiveAssessedCents := 500 } == 1000500
#guard totalLiabilityCents { failedToComply := true, punitiveAssessedCents := 500 } == 1000000
#guard totalLiabilityCents { failedToComply := true, resultedInMoreFavorableReport := true, successfulAction := true, attorneyFeesCents := 700 } == 0
#guard totalLiabilityCents { actualDamagesCents := 5000, successfulAction := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no failure to comply (P01): liability only for failure to comply
#guard (totalLiabilityCents { failedToComply := false, actualDamagesCents := 500000, successfulAction := true, costsCents := 100 } == 0)

-- zero actual damages (P01 P02): $10,000 is greater than 0
#guard (totalLiabilityCents { failedToComply := true } == 1000000)

-- actual damages one cent under $10,000 (P02): whichever is greater
#guard (totalLiabilityCents { failedToComply := true, actualDamagesCents := 999999 } == 1000000)

-- actual damages exactly $10,000 (P02): equal amounts
#guard (totalLiabilityCents { failedToComply := true, actualDamagesCents := 1000000 } == 1000000)

-- actual damages one cent over $10,000 (P02): actual damages greater
#guard (totalLiabilityCents { failedToComply := true, actualDamagesCents := 1000001 } == 1000001)

-- class action small damages (P02): no $10,000 floor in class actions
#guard (totalLiabilityCents { failedToComply := true, isClassAction := true, actualDamagesCents := 500 } == 500)

-- class action zero damages (P02): only actual damages in class actions
#guard (totalLiabilityCents { failedToComply := true, isClassAction := true } == 0)

-- successful action adds costs and fees (P02 P03): 10,000 + 200 + 300 dollars
#guard (totalLiabilityCents { failedToComply := true, successfulAction := true, costsCents := 20000, attorneyFeesCents := 30000 } == 1050000)

-- unsuccessful action no costs (P03): costs and fees only in successful action
#guard (totalLiabilityCents { failedToComply := true, successfulAction := false, costsCents := 20000, attorneyFeesCents := 30000 } == 1000000)

-- willful adds punitive (P04): punitive damages in addition
#guard (totalLiabilityCents { failedToComply := true, grossOrWillful := true, punitiveAssessedCents := 500000 } == 1500000)

-- punitive without gross/willful finding (P04): punitive only if grossly negligent or willful
#guard (totalLiabilityCents { failedToComply := true, grossOrWillful := false, punitiveAssessedCents := 500000 } == 1000000)

-- more favorable report (P05): notwithstanding (a), not liable
#guard (totalLiabilityCents { failedToComply := true, actualDamagesCents := 2000000, successfulAction := true, costsCents := 100, attorneyFeesCents := 100, grossOrWillful := true, punitiveAssessedCents := 100, resultedInMoreFavorableReport := true } == 0)

-- everything combined (P01 P02 P03 P04): 2,000,000 + 100 + 200 + 300
#guard (totalLiabilityCents { failedToComply := true, actualDamagesCents := 2000000, successfulAction := true, costsCents := 100, attorneyFeesCents := 200, grossOrWillful := true, punitiveAssessedCents := 300 } == 2000600)

-- class action successful (P02 P03): 100 + 10 + 20
#guard (totalLiabilityCents { failedToComply := true, isClassAction := true, actualDamagesCents := 100, successfulAction := true, costsCents := 10, attorneyFeesCents := 20 } == 130)

-- class action willful (P02 P04): 0 actual + punitive
#guard (totalLiabilityCents { failedToComply := true, isClassAction := true, actualDamagesCents := 0, grossOrWillful := true, punitiveAssessedCents := 7000 } == 7000)

end CaliforniaLaw.CIV.S1786_50
