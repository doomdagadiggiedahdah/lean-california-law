/-!
# Commercial Code § 2715

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Incidental damages resulting from the seller’s breach include expenses reasonably incurred in inspection, receipt, transportation and care and custody of goods rightfully rejected, any commercially reasonable charges, expenses or commissions in connection with effecting cover and any other reasonable expense incident to the delay or other breach.

**P02** (2) Consequential damages resulting from the seller’s breach include

**P03** (a) Any loss resulting from general or particular requirements and needs of which the seller at the time of contracting had reason to know and which could not reasonably be prevented by cover or otherwise; and

**P04** (b) Injury to person or property proximately resulting from any breach of warranty.
-/

/-!
## Choices made where the text is open

- "include" in P01 and P02 is not a closed list; other kinds of loss may count in court. I count only the listed kinds (kind `other` = 0).
- "Reasonably incurred" / "reasonable" in P01 is applied to all three listed kinds, using the single `reasonable` fact.
- "Reasonably incurred ... goods rightfully rejected": reasonableness and rightful rejection are both required for handling expenses.
- Injury under P04 has no reasonableness or foreseeability condition in the text; none was added.
- ExpenseKind.other and LossKind.other: the section says damages "include" the listed items, which is not clearly exhaustive, so whether other items count is not forced.
-/

/-!
## Points a checker marked as unclear or missing

- 'include' makes both lists non-exhaustive, yet the code counts kinds 'other' as 0. Since the section names no other kinds, giving them 0 is a fair choice for what this section itself establishes.
- For buyerNeeds there is one flag sellerHadReasonToKnow, described as 'at the time of contracting'. Knowledge gained only after contracting must be encoded as false; there is no separate timing fact.
- The single 'reasonable' flag stands for both 'reasonably incurred' and 'commercially reasonable' (for cover). The two standards cannot be told apart.
-/

namespace CaliforniaLaw.COM.S2715

/-- Kind of expense claimed as incidental damage (P01). -/
inductive ExpenseKind where
  /-- Inspection, receipt, transportation, care and custody of goods rightfully rejected. -/
  | rejectedGoodsHandling
  /-- Charges, expenses or commissions in connection with effecting cover. -/
  | coverCharge
  /-- Any other expense incident to the delay or other breach. -/
  | otherDelayOrBreach
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- One incidental expense (P01). -/
structure Expense where
  /-- Kind of expense. -/
  kind : ExpenseKind := ExpenseKind.other
  /-- Amount in cents. -/
  amount : Nat := 0
  /-- The expense was reasonable (commercially reasonable for cover charges) (P01). -/
  reasonable : Bool := false
  /-- For rejectedGoodsHandling: the goods were rightfully rejected (P01). -/
  goodsRightfullyRejected : Bool := false
  deriving DecidableEq, Repr

/-- Kind of consequential loss (P03, P04). -/
inductive LossKind where
  /-- Loss from requirements and needs of the buyer (P03). -/
  | buyerNeeds
  /-- Injury to person or property from breach of warranty (P04). -/
  | injuryFromWarranty
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- One consequential loss (P02-P04). -/
structure Loss where
  /-- Kind of loss. -/
  kind : LossKind := LossKind.other
  /-- Amount in cents. -/
  amount : Nat := 0
  /-- For buyerNeeds: the seller at the time of contracting had reason to know of the requirements or needs (P03). -/
  sellerHadReasonToKnow : Bool := false
  /-- For buyerNeeds: the loss could not reasonably be prevented by cover or otherwise (P03). -/
  couldNotBePrevented : Bool := false
  /-- For injuryFromWarranty: the injury proximately resulted from a breach of warranty (P04). -/
  proximatelyFromWarrantyBreach : Bool := false
  deriving DecidableEq, Repr

/-- Facts about damages from the seller's breach (Com. Code 2715). -/
structure Case where
  /-- Incidental expenses claimed (P01). -/
  expenses : List Expense := []
  /-- Consequential losses claimed (P02-P04). -/
  losses : List Loss := []
  deriving DecidableEq, Repr

/-- Whether one expense qualifies as incidental damage. -/
def expenseQualifies (e : Expense) : Bool :=
  e.reasonable &&
    (match e.kind with
     | ExpenseKind.rejectedGoodsHandling => e.goodsRightfullyRejected
     | ExpenseKind.coverCharge => true
     | ExpenseKind.otherDelayOrBreach => true
     | ExpenseKind.other => false)

/-- Whether one loss qualifies as consequential damage. -/
def lossQualifies (l : Loss) : Bool :=
  match l.kind with
  | LossKind.buyerNeeds => l.sellerHadReasonToKnow && l.couldNotBePrevented
  | LossKind.injuryFromWarranty => l.proximatelyFromWarrantyBreach
  | LossKind.other => false

/-- Total incidental damages in cents that qualify under P01 (sum of qualifying expenses). Does NOT include consequential damages or the direct measure of damages. -/
-- P01: "Incidental damages resulting from the seller's breach include expenses reasonably incurred in inspection, receipt, transportation and care and custody of goods rightfully rejected, any commercially reasonable charges, expenses or commissions in connection with effecting cover and any other reasonable expense incident to the delay or other breach."
-- Reading: "include" is not exhaustive in law, but only the listed kinds count here; kind `other` counts 0.
def incidentalDamages (c : Case) : Nat :=
  (c.expenses.filter expenseQualifies).foldl (fun a e => a + e.amount) 0

/-- Total consequential damages in cents that qualify under P02-P04 (sum of qualifying losses). Does NOT include incidental damages. -/
-- P02: "Consequential damages resulting from the seller's breach include"
-- P03: "(a) Any loss resulting from general or particular requirements and needs of which the seller at the time of contracting had reason to know and which could not reasonably be prevented by cover or otherwise; and"
-- P04: "(b) Injury to person or property proximately resulting from any breach of warranty."
-- Reading: (a) needs both conditions; "and" at the end of (a) joins (a) and (b) as separate heads, not a joint requirement.
def consequentialDamages (c : Case) : Nat :=
  (c.losses.filter lossQualifies).foldl (fun a l => a + l.amount) 0

#guard incidentalDamages {} == 0
#guard incidentalDamages { expenses := [{ kind := ExpenseKind.coverCharge, amount := 500, reasonable := true }] } == 500
#guard incidentalDamages { expenses := [{ kind := ExpenseKind.coverCharge, amount := 500, reasonable := false }] } == 0
#guard incidentalDamages { expenses := [{ kind := ExpenseKind.rejectedGoodsHandling, amount := 300, reasonable := true, goodsRightfullyRejected := true }] } == 300
#guard incidentalDamages { expenses := [{ kind := ExpenseKind.rejectedGoodsHandling, amount := 300, reasonable := true, goodsRightfullyRejected := false }] } == 0
#guard incidentalDamages { expenses := [{ kind := ExpenseKind.otherDelayOrBreach, amount := 70, reasonable := true }, { kind := ExpenseKind.other, amount := 90, reasonable := true }] } == 70
#guard incidentalDamages { expenses := [{ kind := ExpenseKind.otherDelayOrBreach, amount := 70, reasonable := true }, { kind := ExpenseKind.coverCharge, amount := 30, reasonable := true }] } == 100
#guard consequentialDamages {} == 0
#guard consequentialDamages { losses := [{ kind := LossKind.buyerNeeds, amount := 1000, sellerHadReasonToKnow := true, couldNotBePrevented := true }] } == 1000
#guard consequentialDamages { losses := [{ kind := LossKind.buyerNeeds, amount := 1000, sellerHadReasonToKnow := true, couldNotBePrevented := false }] } == 0
#guard consequentialDamages { losses := [{ kind := LossKind.buyerNeeds, amount := 1000, sellerHadReasonToKnow := false, couldNotBePrevented := true }] } == 0
#guard consequentialDamages { losses := [{ kind := LossKind.injuryFromWarranty, amount := 800, proximatelyFromWarrantyBreach := true }] } == 800
#guard consequentialDamages { losses := [{ kind := LossKind.injuryFromWarranty, amount := 800, proximatelyFromWarrantyBreach := false }] } == 0
#guard consequentialDamages { losses := [{ kind := LossKind.other, amount := 5, proximatelyFromWarrantyBreach := true }] } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no expenses or losses (P01 P02): nothing claimed
#guard (incidentalDamages {} == 0 && consequentialDamages {} == 0)

-- handling rightfully rejected goods (P01): reasonable expense for rightfully rejected goods
#guard (incidentalDamages {expenses := [{kind := ExpenseKind.rejectedGoodsHandling, amount := 1000, reasonable := true, goodsRightfullyRejected := true}]} == 1000)

-- handling goods not rightfully rejected (P01): goods must be rightfully rejected
#guard (incidentalDamages {expenses := [{kind := ExpenseKind.rejectedGoodsHandling, amount := 1000, reasonable := true, goodsRightfullyRejected := false}]} == 0)

-- handling expense unreasonable (P01): must be reasonably incurred
#guard (incidentalDamages {expenses := [{kind := ExpenseKind.rejectedGoodsHandling, amount := 1000, reasonable := false, goodsRightfullyRejected := true}]} == 0)

-- reasonable cover charge (P01): commercially reasonable cover charges; rejection not needed
#guard (incidentalDamages {expenses := [{kind := ExpenseKind.coverCharge, amount := 2500, reasonable := true}]} == 2500)

-- unreasonable cover charge (P01): must be commercially reasonable
#guard (incidentalDamages {expenses := [{kind := ExpenseKind.coverCharge, amount := 2500, reasonable := false}]} == 0)

-- reasonable other breach expense (P01): any other reasonable expense incident to breach
#guard (incidentalDamages {expenses := [{kind := ExpenseKind.otherDelayOrBreach, amount := 700, reasonable := true}]} == 700)

-- unreasonable other breach expense (P01): must be reasonable
#guard (incidentalDamages {expenses := [{kind := ExpenseKind.otherDelayOrBreach, amount := 700, reasonable := false}]} == 0)

-- mixed expenses summed (P01): 1000 + 2500 = 3500; unreasonable 300 excluded
#guard (incidentalDamages {expenses := [{kind := ExpenseKind.rejectedGoodsHandling, amount := 1000, reasonable := true, goodsRightfullyRejected := true}, {kind := ExpenseKind.coverCharge, amount := 2500, reasonable := true}, {kind := ExpenseKind.otherDelayOrBreach, amount := 300, reasonable := false}]} == 3500)

-- buyer needs, known and not preventable (P02 P03): both P03 conditions met
#guard (consequentialDamages {losses := [{kind := LossKind.buyerNeeds, amount := 5000, sellerHadReasonToKnow := true, couldNotBePrevented := true}]} == 5000)

-- buyer needs, seller had no reason to know (P03): seller must have had reason to know
#guard (consequentialDamages {losses := [{kind := LossKind.buyerNeeds, amount := 5000, sellerHadReasonToKnow := false, couldNotBePrevented := true}]} == 0)

-- buyer needs, preventable by cover (P03): loss must not be reasonably preventable
#guard (consequentialDamages {losses := [{kind := LossKind.buyerNeeds, amount := 5000, sellerHadReasonToKnow := true, couldNotBePrevented := false}]} == 0)

-- injury proximately from warranty breach (P04): P04
#guard (consequentialDamages {losses := [{kind := LossKind.injuryFromWarranty, amount := 8000, proximatelyFromWarrantyBreach := true}]} == 8000)

-- injury not proximate (P04): must proximately result
#guard (consequentialDamages {losses := [{kind := LossKind.injuryFromWarranty, amount := 8000, proximatelyFromWarrantyBreach := false}]} == 0)

-- mixed losses summed (P03 P04): 5000 + 8000 = 13000; 100 excluded
#guard (consequentialDamages {losses := [{kind := LossKind.buyerNeeds, amount := 5000, sellerHadReasonToKnow := true, couldNotBePrevented := true}, {kind := LossKind.injuryFromWarranty, amount := 8000, proximatelyFromWarrantyBreach := true}, {kind := LossKind.buyerNeeds, amount := 100, sellerHadReasonToKnow := false, couldNotBePrevented := true}]} == 13000)

-- incidental and consequential kept apart (P01 P02): each function counts only its own list
#guard (incidentalDamages {expenses := [{kind := ExpenseKind.coverCharge, amount := 1000, reasonable := true}], losses := [{kind := LossKind.injuryFromWarranty, amount := 5000, proximatelyFromWarrantyBreach := true}]} == 1000 && consequentialDamages {expenses := [{kind := ExpenseKind.coverCharge, amount := 1000, reasonable := true}], losses := [{kind := LossKind.injuryFromWarranty, amount := 5000, proximatelyFromWarrantyBreach := true}]} == 5000)

end CaliforniaLaw.COM.S2715
