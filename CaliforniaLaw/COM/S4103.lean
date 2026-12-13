/-!
# Commercial Code § 4103

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 9 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) The effect of the provisions of this division may be varied by agreement, but the parties to the agreement cannot disclaim a bank’s responsibility for its lack of good faith or failure to exercise ordinary care or limit the measure of damages for the lack or failure.

**P02** However, the parties may determine by agreement the standards by which the bank’s responsibility is to be measured if those standards are not manifestly unreasonable.

**P03** (b) Federal Reserve regulations and operating
circulars, clearing house rules, and the like have the effect of agreements under subdivision (a), whether or not specifically assented to by all parties interested in items handled.

**P04** (c) Action or nonaction approved by this division or pursuant to Federal Reserve regulations or operating circulars is the exercise of ordinary care and, in the absence of special instructions, action or nonaction consistent with clearing house rules and the like or with a general banking usage not disapproved by this division, is prima facie the exercise of ordinary care.

**P05** (d) The specification or approval of certain procedures by this division is not disapproval of other procedures that may be reasonable under the circumstances.

**P06** (e) The measure of damages for failure to exercise ordinary care in handling an item is the amount of the
item reduced by an amount that could not have been realized by the exercise of ordinary care.

**P07** If there is also bad faith it includes any other damages the party suffered as a proximate consequence.
-/

/-!
## Choices made where the text is open

- P07: "any other damages" under bad faith is read as being added on top of the P06 amount (item minus unrealizable amount), and only when ordinary care was also not exercised.
- Whether bad faith alone (without failure of ordinary care) gives damages is not decided; this reading gives 0.
- "Manifestly unreasonable" standards (P02), "prima facie" ordinary care (P04) and "reasonable under the circumstances" (P05) are left to a court and are not modelled.
- The Case has no field for an agreement, so P01's rule that agreements cannot disclaim or limit damages is only reflected by damages not depending on any agreement.
- Bad faith without a failure of ordinary care: P07's "also" ties other damages to the failure measure, but P01 keeps the bank responsible for lack of good faith, and the section gives no measure for bad faith alone.
-/

/-!
## Points a checker marked as unclear or missing

- P07 'If there is also bad faith' is coded to add proximate damages only when ordinary care also failed. With bad faith alone, damages are 0. 'Also' supports this reading.
- the effect of agreements, the standards set by agreement, and the ordinary-care presumptions (P01-P05) are not modeled. Only the damages measure is, and the subtraction is floored at 0.
-/

namespace CaliforniaLaw.COM.S4103

/-- Facts about one item handled by a bank (COM 4103). -/
structure Case where
  /-- The bank failed to exercise ordinary care in handling the item (P06). -/
  failedOrdinaryCare : Bool := false
  /-- The bank also acted in bad faith (lack of good faith) (P07). -/
  badFaith : Bool := false
  /-- Amount of the item, in cents (P06). -/
  itemAmountCents : Nat := 0
  /-- Part of the item amount, in cents, that could not have been realized even by exercising ordinary care (P06). -/
  unrealizableCents : Nat := 0
  /-- Other damages in cents the party suffered as a proximate consequence of the bad faith (P07). -/
  proximateOtherDamagesCents : Nat := 0
  deriving DecidableEq, Repr

/-- Damages in cents for the bank's failure: 0 if no failure of ordinary care; otherwise item amount minus the unrealizable amount (not below 0), plus proximate other damages if there was also bad faith (P06, P07). Agreements cannot reduce this (P01). Does NOT cover whether ordinary care was exercised. -/
-- "The measure of damages for failure to exercise ordinary care in handling an item is the amount of the item
-- reduced by an amount that could not have been realized by the exercise of ordinary care. If there is also bad
-- faith it includes any other damages the party suffered as a proximate consequence."
def damagesCents (c : Case) : Nat :=
  if c.failedOrdinaryCare then
    (c.itemAmountCents - c.unrealizableCents) + (if c.badFaith then c.proximateOtherDamagesCents else 0)
  else 0

#guard damagesCents { failedOrdinaryCare := true, itemAmountCents := 1000, unrealizableCents := 300 } == 700
#guard damagesCents { failedOrdinaryCare := true, itemAmountCents := 1000, unrealizableCents := 1000 } == 0
#guard damagesCents { failedOrdinaryCare := true, itemAmountCents := 1000, unrealizableCents := 1001 } == 0
#guard damagesCents { failedOrdinaryCare := true, itemAmountCents := 1000, unrealizableCents := 999 } == 1
#guard damagesCents { failedOrdinaryCare := true, itemAmountCents := 1000, proximateOtherDamagesCents := 500 } == 1000
#guard damagesCents { failedOrdinaryCare := true, badFaith := true, itemAmountCents := 1000, proximateOtherDamagesCents := 500 } == 1500
#guard damagesCents { failedOrdinaryCare := true, badFaith := true, itemAmountCents := 1000, unrealizableCents := 1000, proximateOtherDamagesCents := 500 } == 500
#guard damagesCents { failedOrdinaryCare := false, badFaith := true, itemAmountCents := 1000, proximateOtherDamagesCents := 500 } == 0
#guard damagesCents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no failure (P06): no failure of ordinary care
#guard (damagesCents {itemAmountCents := 10000} == 0)

-- failure, full item (P06): item amount minus 0
#guard (damagesCents {failedOrdinaryCare := true, itemAmountCents := 10000} == 10000)

-- failure, partial unrealizable (P06): 10000 - 3000
#guard (damagesCents {failedOrdinaryCare := true, itemAmountCents := 10000, unrealizableCents := 3000} == 7000)

-- failure, all unrealizable (P06): 10000 - 10000
#guard (damagesCents {failedOrdinaryCare := true, itemAmountCents := 10000, unrealizableCents := 10000} == 0)

-- failure, unrealizable one under item (P06): 10000 - 9999
#guard (damagesCents {failedOrdinaryCare := true, itemAmountCents := 10000, unrealizableCents := 9999} == 1)

-- failure, unrealizable exceeds item (P06): not below zero
#guard (damagesCents {failedOrdinaryCare := true, itemAmountCents := 10000, unrealizableCents := 12000} == 0)

-- failure plus bad faith (P06 P07): 7000 + 5000
#guard (damagesCents {failedOrdinaryCare := true, badFaith := true, itemAmountCents := 10000, unrealizableCents := 3000, proximateOtherDamagesCents := 5000} == 12000)

-- failure, no bad faith, other damages ignored (P06 P07): other damages only with bad faith
#guard (damagesCents {failedOrdinaryCare := true, itemAmountCents := 10000, unrealizableCents := 3000, proximateOtherDamagesCents := 5000} == 7000)

-- bad faith, zero other damages (P06 P07): 7000 + 0
#guard (damagesCents {failedOrdinaryCare := true, badFaith := true, itemAmountCents := 10000, unrealizableCents := 3000} == 7000)

-- bad faith, item fully unrealizable (P06 P07): 0 + 2500
#guard (damagesCents {failedOrdinaryCare := true, badFaith := true, itemAmountCents := 10000, unrealizableCents := 10000, proximateOtherDamagesCents := 2500} == 2500)

-- one cent item (P06): 1 - 0
#guard (damagesCents {failedOrdinaryCare := true, itemAmountCents := 1} == 1)

-- bad faith, zero item (P06 P07): 0 + 400
#guard (damagesCents {failedOrdinaryCare := true, badFaith := true, proximateOtherDamagesCents := 400} == 400)

-- no failure with other damages (P06): no failure, no bad faith
#guard (damagesCents {itemAmountCents := 10000, unrealizableCents := 3000, proximateOtherDamagesCents := 5000} == 0)

end CaliforniaLaw.COM.S4103
