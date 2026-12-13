/-!
# Commercial Code § 4402

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 41 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) Except as otherwise provided in this division, a payor bank wrongfully dishonors an item if it dishonors an item that is properly payable, but a bank may dishonor an item that would create an overdraft unless it has agreed to pay the overdraft.

**P02** (b) A payor bank is liable to its customer for damages proximately caused by the wrongful dishonor of an item.

**P03** Liability is limited to actual damages proved and may include damages for an arrest or prosecution of the customer or other consequential damages.

**P04** Whether any consequential damages are proximately caused by the wrongful dishonor is a question of fact to be determined in each case.

**P05** (c) A payor bank’s determination of the customer’s account balance on which a decision to dishonor for insufficiency of available funds is based may be made at any time between the time the item is received by the payor bank and the time that the payor bank returns the item or gives
notice in lieu of return, and no more than one determination need be made.

**P06** If, at the election of the payor bank, a subsequent balance determination is made for the purpose of reevaluating the bank’s decision to dishonor the item, the account balance at that time is determinative of whether a dishonor for insufficiency of available funds is wrongful.
-/

/-!
## Choices made where the text is open

- P01: "except as otherwise provided in this division" refers to other sections; not modelled.
- P03: "may include" consequential damages is read as: the proved, proximately caused consequential amount is added. The court's discretion over including it is not modelled.
- P01: the "unless it has agreed to pay the overdraft" is read as attaching to the bank's right to dishonor for overdraft (not to the "properly payable" test).
- P06: if a later determination is made, it is treated as decisive even if the first one showed a different result.
- Header: itemProperlyPayable is defined as "other than for insufficient funds"; the default is false, so callers must set it.
-/

/-!
## Points a checker marked as unclear or missing

- P03 says liability is 'limited to actual damages proved and may include' consequential damages. The code adds two separate inputs: non-consequential actual damages and consequential damages that are proved and proximately caused. This is a fair way to split them.
- P01's 'Except as otherwise provided in this division' cannot be expressed in the facts.
-/

namespace CaliforniaLaw.COM.S4402

/-- A payor bank's dishonor of an item drawn on a customer's account (Commercial Code 4402). -/
structure Case where
  /-- The payor bank dishonored the item (P01). -/
  itemDishonored : Bool := false
  /-- The item was properly payable (other than for insufficient funds) (P01). -/
  itemProperlyPayable : Bool := false
  /-- The bank had agreed to pay overdrafts on the account (P01). -/
  bankAgreedToPayOverdraft : Bool := false
  /-- At the bank's first balance determination (between receipt of the item and return or notice in lieu of return), paying would create an overdraft (insufficient available funds) (P05). -/
  firstDeterminationInsufficient : Bool := false
  /-- If the bank elected to make a later balance determination to reevaluate, whether that later balance was insufficient; none if no later determination was made (P06). -/
  laterDeterminationInsufficient : Option Bool := none
  /-- Actual damages proved by the customer, in cents, excluding consequential damages (P03). -/
  actualDamagesProvedCents : Nat := 0
  /-- Consequential damages (including for arrest or prosecution) that are proved and found, as a question of fact, to have been proximately caused by the wrongful dishonor, in cents (P03-P04). -/
  consequentialDamagesProximateCents : Nat := 0
  deriving DecidableEq, Repr

-- (c) "If, at the election of the payor bank, a subsequent balance determination is made for
-- the purpose of reevaluating the bank's decision to dishonor the item, the account balance at
-- that time is determinative"; otherwise the first (only one need be made).
def determinativeInsufficient (c : Case) : Bool :=
  match c.laterDeterminationInsufficient with
  | some b => b
  | none => c.firstDeterminationInsufficient

/-- True when the dishonor is wrongful: the item was dishonored and properly payable, unless the bank may dishonor because the determinative balance (the later determination if one was made, otherwise the first) showed an overdraft and the bank had not agreed to pay it (P01, P05-P06). -/
-- (a) "a payor bank wrongfully dishonors an item if it dishonors an item that is properly
-- payable, but a bank may dishonor an item that would create an overdraft unless it has agreed
-- to pay the overdraft."  The "unless" attaches to the bank's permission to dishonor:
-- permitted = overdraft AND no agreement to pay it.
def wrongfulDishonor (c : Case) : Bool :=
  c.itemDishonored && c.itemProperlyPayable &&
    !(determinativeInsufficient c && !c.bankAgreedToPayOverdraft)

/-- Damages in cents the payor bank owes its customer: 0 if the dishonor is not wrongful; otherwise actual damages proved plus proximately caused consequential damages (P02-P04). -/
-- (b) "A payor bank is liable to its customer for damages proximately caused by the wrongful
-- dishonor of an item. Liability is limited to actual damages proved and may include damages
-- for an arrest or prosecution of the customer or other consequential damages."
def bankLiabilityCents (c : Case) : Nat :=
  if wrongfulDishonor c then c.actualDamagesProvedCents + c.consequentialDamagesProximateCents else 0

#guard wrongfulDishonor ({} : Case) = false
#guard wrongfulDishonor ({ itemDishonored := true, itemProperlyPayable := true } : Case) = true
#guard wrongfulDishonor ({ itemDishonored := true, itemProperlyPayable := true, firstDeterminationInsufficient := true } : Case) = false
#guard wrongfulDishonor ({ itemDishonored := true, itemProperlyPayable := true, firstDeterminationInsufficient := true, bankAgreedToPayOverdraft := true } : Case) = true
#guard wrongfulDishonor ({ itemDishonored := true, itemProperlyPayable := true, firstDeterminationInsufficient := true, laterDeterminationInsufficient := some false } : Case) = true
#guard wrongfulDishonor ({ itemDishonored := true, itemProperlyPayable := true, firstDeterminationInsufficient := false, laterDeterminationInsufficient := some true } : Case) = false
#guard wrongfulDishonor ({ itemDishonored := true, itemProperlyPayable := false } : Case) = false
#guard wrongfulDishonor ({ itemDishonored := false, itemProperlyPayable := true } : Case) = false
#guard bankLiabilityCents ({ itemDishonored := true, itemProperlyPayable := true, actualDamagesProvedCents := 500, consequentialDamagesProximateCents := 250 } : Case) = 750
#guard bankLiabilityCents ({ itemDishonored := true, itemProperlyPayable := true, firstDeterminationInsufficient := true, actualDamagesProvedCents := 500 } : Case) = 0
#guard bankLiabilityCents ({ itemDishonored := false, itemProperlyPayable := true, actualDamagesProvedCents := 500 } : Case) = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- properly payable, sufficient funds, dishonored (P01): dishonors properly payable item
#guard (wrongfulDishonor {itemDishonored := true, itemProperlyPayable := true} == true)

-- not dishonored (P01): no dishonor
#guard (wrongfulDishonor {itemDishonored := false, itemProperlyPayable := true} == false)

-- not properly payable (P01): only properly payable items
#guard (wrongfulDishonor {itemDishonored := true, itemProperlyPayable := false} == false)

-- overdraft, no agreement, single determination (P01 P05): bank may dishonor item creating overdraft
#guard (wrongfulDishonor {itemDishonored := true, itemProperlyPayable := true, firstDeterminationInsufficient := true} == false)

-- overdraft but bank agreed to pay overdraft (P01): unless it has agreed to pay the overdraft
#guard (wrongfulDishonor {itemDishonored := true, itemProperlyPayable := true, firstDeterminationInsufficient := true, bankAgreedToPayOverdraft := true} == true)

-- first insufficient, later sufficient (P06): later balance is determinative
#guard (wrongfulDishonor {itemDishonored := true, itemProperlyPayable := true, firstDeterminationInsufficient := true, laterDeterminationInsufficient := some false} == true)

-- first sufficient, later insufficient (P06): later balance is determinative
#guard (wrongfulDishonor {itemDishonored := true, itemProperlyPayable := true, firstDeterminationInsufficient := false, laterDeterminationInsufficient := some true} == false)

-- both insufficient (P05 P06): overdraft, no agreement
#guard (wrongfulDishonor {itemDishonored := true, itemProperlyPayable := true, firstDeterminationInsufficient := true, laterDeterminationInsufficient := some true} == false)

-- later insufficient but overdraft agreed (P01 P06): agreed to pay overdraft
#guard (wrongfulDishonor {itemDishonored := true, itemProperlyPayable := true, laterDeterminationInsufficient := some true, bankAgreedToPayOverdraft := true} == true)

-- liability actual plus consequential (P02 P03 P04): actual damages proved, may include consequential
#guard (bankLiabilityCents {itemDishonored := true, itemProperlyPayable := true, actualDamagesProvedCents := 10000, consequentialDamagesProximateCents := 5000} == 15000)

-- liability actual only (P03): actual damages proved
#guard (bankLiabilityCents {itemDishonored := true, itemProperlyPayable := true, actualDamagesProvedCents := 2500} == 2500)

-- no liability when dishonor not wrongful (P02): liable only for wrongful dishonor
#guard (bankLiabilityCents {itemDishonored := true, itemProperlyPayable := true, firstDeterminationInsufficient := true, actualDamagesProvedCents := 10000, consequentialDamagesProximateCents := 5000} == 0)

-- liability after later sufficient determination (P02 P06): wrongful per later balance
#guard (bankLiabilityCents {itemDishonored := true, itemProperlyPayable := true, firstDeterminationInsufficient := true, laterDeterminationInsufficient := some false, actualDamagesProvedCents := 2000, consequentialDamagesProximateCents := 300} == 2300)

-- no liability when not dishonored (P02): no dishonor
#guard (bankLiabilityCents {itemDishonored := false, itemProperlyPayable := true, actualDamagesProvedCents := 9999} == 0)

-- consequential only (arrest) (P03 P04): may include damages for arrest or prosecution
#guard (bankLiabilityCents {itemDishonored := true, itemProperlyPayable := true, consequentialDamagesProximateCents := 70000} == 70000)

end CaliforniaLaw.COM.S4402
