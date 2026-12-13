/-!
# Labor Code § 211

Status: **passed**

## The law

Stats. 1996, Ch. 872, Sec. 105 (AB 3472, 1995-96 session). In force from 1997-01-01.

**P01** When action to recover such penalties is brought, no court costs shall be payable by the state or the division.

**P02** Any sheriff or marshal who serves the summons in the action upon any defendant within his or her jurisdiction shall do so without cost to the division.

**P03** The sheriff or marshal shall specify in the return what costs he or she would ordinarily have been entitled to for such service, and those costs and the other regular court costs that would have accrued were the action not on behalf of the state shall be made a part of any judgment recovered by the plaintiff and shall be paid out of the first money recovered on the judgment.

**P04** Several causes of action for the penalties may be united in the same action without being separately stated.

**P05** A demand is a prerequisite to the bringing of any action under this section or Section 210.

**P06** The division on behalf of the state may accept and receipt for any penalties so paid, with or without suit.
-/

/-!
## Choices made where the text is open

- "No court costs payable by the state" is read as 0 always; the section also adds costs to the judgment against the defendant. Is that the intended meaning?
- The text does not say who makes the demand, on whom, or in what form; only that one was made is modelled.
- "Such penalties" refers back to Section 210; that section is not in the files.
- If the action is not a penalty action, I let it be brought and still compute added costs; the section probably does not apply then.
- Whether `mayBringAction` should be true or false when the action is not a penalty action under Section 210 or 211 (`penaltyAction := false`); the section says nothing about such actions.
- Whether costs are added to a judgment when no demand was made (in that case the action could not properly have been brought).
-/

/-!
## Points a checker marked as unclear or missing

- P03 adds costs only to 'any judgment recovered by the plaintiff'. There is no fact for whether a judgment was recovered, so costsAddedToJudgmentCents is non-zero even when nothing was recovered.
- Joinder of causes of action (P04) and accepting penalties without suit (P06) are not modeled.
-/

namespace CaliforniaLaw.LAB.S211

/-- One action by the division on behalf of the state to recover penalties under Labor Code 210 or 211. Money in cents. -/
structure Case where
  /-- The action is to recover penalties under this section or Section 210 (P05). -/
  penaltyAction : Bool := true
  /-- A demand has been made (P05). -/
  demandMade : Bool := false
  /-- A sheriff or marshal served the summons on a defendant within their jurisdiction (P02). -/
  sheriffServed : Bool := false
  /-- Costs the sheriff or marshal specified in the return as ordinarily entitled for the service (P03). -/
  sheriffCostsCents : Nat := 0
  /-- Other regular court costs that would have accrued were the action not on behalf of the state (P03). -/
  otherCourtCostsCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the action may be brought (the demand prerequisite) (P05). Does NOT cover other prerequisites. -/
-- "A demand is a prerequisite to the bringing of any action under this section or Section 210."
-- Actions that are not penalty actions are outside the prerequisite, so they are not blocked.
def mayBringAction (c : Case) : Bool :=
  !c.penaltyAction || c.demandMade

/-- Court costs in cents payable by the state or the division in the action: always what the section allows (P01). -/
-- "When action to recover such penalties is brought, no court costs shall be payable by the
-- state or the division."
def stateCostsCents (c : Case) : Nat := 0

/-- Costs in cents that are made part of a judgment for the plaintiff and paid from the first money recovered: sheriff or marshal costs (if they served) plus other regular court costs (P03). -/
-- "Any sheriff or marshal who serves the summons ... shall do so without cost to the division.
-- The sheriff or marshal shall specify in the return what costs he or she would ordinarily have
-- been entitled to for such service, and those costs and the other regular court costs that would
-- have accrued were the action not on behalf of the state shall be made a part of any judgment
-- recovered by the plaintiff and shall be paid out of the first money recovered on the judgment."
def costsAddedToJudgmentCents (c : Case) : Nat :=
  (if c.sheriffServed then c.sheriffCostsCents else 0) + c.otherCourtCostsCents

#guard mayBringAction ({ penaltyAction := true, demandMade := true } : Case) == true
#guard mayBringAction ({ penaltyAction := true, demandMade := false } : Case) == false
#guard mayBringAction ({ penaltyAction := false, demandMade := false } : Case) == true
#guard stateCostsCents ({ sheriffServed := true, sheriffCostsCents := 500, otherCourtCostsCents := 900 } : Case) == 0
#guard stateCostsCents ({} : Case) == 0
#guard costsAddedToJudgmentCents ({ sheriffServed := true, sheriffCostsCents := 500, otherCourtCostsCents := 900 } : Case) == 1400
#guard costsAddedToJudgmentCents ({ sheriffServed := false, sheriffCostsCents := 500, otherCourtCostsCents := 900 } : Case) == 900
#guard costsAddedToJudgmentCents ({ sheriffServed := true, sheriffCostsCents := 0, otherCourtCostsCents := 0 } : Case) == 0
#guard costsAddedToJudgmentCents ({ sheriffServed := true, sheriffCostsCents := 1, otherCourtCostsCents := 0 } : Case) == 1
#guard costsAddedToJudgmentCents ({} : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- demand made (P05): demand is the prerequisite and it was made
#guard (mayBringAction {demandMade := true} == true)

-- no demand (P05): a demand is a prerequisite to bringing the action
#guard (mayBringAction {demandMade := false} == false)

-- no demand even with sheriff service (P02 P05): service does not replace the demand
#guard (mayBringAction {demandMade := false, sheriffServed := true, sheriffCostsCents := 1500} == false)

-- demand made with sheriff service (P02 P05): demand made
#guard (mayBringAction {demandMade := true, sheriffServed := true, sheriffCostsCents := 1500, otherCourtCostsCents := 2500} == true)

-- state pays no costs, default (P01): no court costs payable by the state or division
#guard (stateCostsCents {demandMade := true} == 0)

-- state pays no costs even with costs accrued (P01 P02 P03): no court costs payable by the state; sheriff serves without cost to the division
#guard (stateCostsCents {demandMade := true, sheriffServed := true, sheriffCostsCents := 5000, otherCourtCostsCents := 3000} == 0)

-- state pays no costs, other costs only (P01): no court costs payable by the state
#guard (stateCostsCents {demandMade := true, otherCourtCostsCents := 99999} == 0)

-- judgment costs: sheriff plus other (P03): 1500 + 2500 = 4000 made part of the judgment
#guard (costsAddedToJudgmentCents {demandMade := true, sheriffServed := true, sheriffCostsCents := 1500, otherCourtCostsCents := 2500} == 4000)

-- judgment costs: not served by sheriff (P02 P03): only a serving sheriff specifies costs in the return; other costs 2500 remain
#guard (costsAddedToJudgmentCents {demandMade := true, sheriffServed := false, sheriffCostsCents := 1500, otherCourtCostsCents := 2500} == 2500)

-- judgment costs: sheriff only (P03): 1200 + 0
#guard (costsAddedToJudgmentCents {demandMade := true, sheriffServed := true, sheriffCostsCents := 1200, otherCourtCostsCents := 0} == 1200)

-- judgment costs: none (P03): no costs accrued
#guard (costsAddedToJudgmentCents {demandMade := true} == 0)

-- judgment costs: sheriff zero, other 700 (P03): 0 + 700
#guard (costsAddedToJudgmentCents {demandMade := true, sheriffServed := true, sheriffCostsCents := 0, otherCourtCostsCents := 700} == 700)

-- judgment costs: large sum (P03): 123456 + 654321 = 777777
#guard (costsAddedToJudgmentCents {demandMade := true, sheriffServed := true, sheriffCostsCents := 123456, otherCourtCostsCents := 654321} == 777777)

end CaliforniaLaw.LAB.S211
