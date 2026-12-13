/-!
# Code of Civil Procedure § 403.030

Status: **passed**

## The law

Stats. 2001, Ch. 824, Sec. 3 (AB 1700, 2001-02 session). In force from 2002-01-01.

**P01** If a party in a limited civil case files a cross-complaint that causes the action or proceeding to exceed the maximum amount in controversy for a limited civil case or otherwise fail to satisfy the requirements for a limited civil case as prescribed by Section 85, the caption of the cross-complaint shall state that the action or proceeding is a limited civil case to be reclassified by cross-complaint, or words to that effect.

**P02** The party at the time of filing the cross-complaint shall pay the reclassification fees provided in Section 403.060, and the clerk
shall promptly reclassify the case.
-/

/-!
## Choices made where the text is open

- The second sentence ("The party ... shall pay") does not repeat the trigger; read as applying only when P01's condition holds.
- Whether a missing or wrong caption statement affects the reclassification or the fee is not stated.
- "Fees" (plural) versus "fee" in 403.020: the amount is outside this section.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'The party ... shall pay' is tied to the same trigger as P01, meaning the party who filed the cross-complaint that takes the case out of limited status. This is the natural reading of the paragraph.
- P02 'the clerk shall promptly reclassify the case' is not modeled. No output says reclassification is required, so that consequence can't be checked.
- 'exceed the maximum amount in controversy' is an input Bool (exceedsMaxAmount), so the boundary (equal to the max does not exceed it) is left to whoever enters the facts.
-/

namespace CaliforniaLaw.CCP.S403_030

/-- Facts about a cross-complaint filed in a limited civil case (CCP 403.030). -/
structure Case where
  /-- The action is a limited civil case when the cross-complaint is filed (P01). -/
  isLimitedCivilCase : Bool := true
  /-- A party filed a cross-complaint (P01). -/
  crossComplaintFiled : Bool := false
  /-- The cross-complaint causes the action to exceed the maximum amount in controversy for a limited civil case (P01). -/
  exceedsMaxAmount : Bool := false
  /-- The cross-complaint otherwise causes the action to fail the requirements for a limited civil case under Section 85 (P01). -/
  failsOtherLimitedRequirements : Bool := false
  deriving DecidableEq, Repr

-- Helper: the trigger in P01: a party in a limited civil case files a cross-complaint that causes the
-- action to exceed the maximum amount "or otherwise fail to satisfy the requirements" of Section 85.
def triggered (c : Case) : Bool :=
  c.isLimitedCivilCase && c.crossComplaintFiled && (c.exceedsMaxAmount || c.failsOtherLimitedRequirements)

-- "...the caption of the cross-complaint shall state that the action or proceeding is a limited civil
-- case to be reclassified by cross-complaint, or words to that effect."
/-- Whether the caption of the cross-complaint must state that the action is a limited civil case to be reclassified by cross-complaint (or words to that effect) (P01). Does NOT cover the fee amount. -/
def captionStatementRequired (c : Case) : Bool :=
  triggered c

-- "The party at the time of filing the cross-complaint shall pay the reclassification fees ..."
-- Read as tied to the same trigger as P01 ("The party" = the party who filed the cross-complaint).
/-- Whether the filing party must pay the reclassification fees of Section 403.060 at the time of filing the cross-complaint (P02). Does NOT give the fee amount. -/
def feeDueAtFiling (c : Case) : Bool :=
  triggered c

#guard captionStatementRequired { crossComplaintFiled := true, exceedsMaxAmount := true } = true
#guard captionStatementRequired { crossComplaintFiled := true, failsOtherLimitedRequirements := true } = true
#guard captionStatementRequired { crossComplaintFiled := true } = false
#guard captionStatementRequired { crossComplaintFiled := false, exceedsMaxAmount := true } = false
#guard captionStatementRequired { isLimitedCivilCase := false, crossComplaintFiled := true, exceedsMaxAmount := true } = false
#guard feeDueAtFiling { crossComplaintFiled := true, exceedsMaxAmount := true } = true
#guard feeDueAtFiling { crossComplaintFiled := true, failsOtherLimitedRequirements := true, exceedsMaxAmount := true } = true
#guard feeDueAtFiling { crossComplaintFiled := true } = false
#guard feeDueAtFiling { isLimitedCivilCase := false, crossComplaintFiled := true, exceedsMaxAmount := true } = false
#guard feeDueAtFiling {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- cross-complaint exceeds max amount, caption (P01): exceeds maximum amount
#guard (captionStatementRequired { crossComplaintFiled := true, exceedsMaxAmount := true } == true)

-- cross-complaint exceeds max amount, fee (P02): shall pay reclassification fees
#guard (feeDueAtFiling { crossComplaintFiled := true, exceedsMaxAmount := true } == true)

-- otherwise fails Section 85, caption (P01): otherwise fail requirements
#guard (captionStatementRequired { crossComplaintFiled := true, failsOtherLimitedRequirements := true } == true)

-- otherwise fails Section 85, fee (P02): otherwise fail requirements
#guard (feeDueAtFiling { crossComplaintFiled := true, failsOtherLimitedRequirements := true } == true)

-- both triggers (P01 P02): either suffices
#guard (feeDueAtFiling { crossComplaintFiled := true, exceedsMaxAmount := true, failsOtherLimitedRequirements := true } == true)

-- cross-complaint stays limited, caption (P01): no reclassification trigger
#guard (captionStatementRequired { crossComplaintFiled := true } == false)

-- cross-complaint stays limited, fee (P02): no reclassification trigger
#guard (feeDueAtFiling { crossComplaintFiled := true } == false)

-- no cross-complaint, caption (P01): must be cross-complaint
#guard (captionStatementRequired { crossComplaintFiled := false, exceedsMaxAmount := true } == false)

-- no cross-complaint, fee (P02): must be cross-complaint
#guard (feeDueAtFiling { crossComplaintFiled := false, exceedsMaxAmount := true } == false)

-- not a limited case, caption (P01): only in limited civil case
#guard (captionStatementRequired { isLimitedCivilCase := false, crossComplaintFiled := true, exceedsMaxAmount := true } == false)

-- not a limited case, fee (P02): only in limited civil case
#guard (feeDueAtFiling { isLimitedCivilCase := false, crossComplaintFiled := true, exceedsMaxAmount := true } == false)

-- default (P01): nothing filed
#guard (captionStatementRequired ({} : Case) == false)

end CaliforniaLaw.CCP.S403_030
