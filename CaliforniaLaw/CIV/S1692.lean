/-!
# Civil Code § 1692

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** When a contract has been rescinded in whole or in part, any party to the contract may seek relief based upon such rescission by (a) bringing an action to recover any money or thing owing to him by any other party to the contract as a consequence of such rescission or for any other relief to which he may be entitled under the circumstances or (b) asserting such rescission by way of defense or cross-complaint.

**P02** If in an action or proceeding a party seeks relief based upon rescission and the court determines that the contract has not been rescinded, the court may grant any party to the
action any other relief to which he may be entitled under the circumstances.

**P03** A claim for damages is not inconsistent with a claim for relief based upon rescission.

**P04** The aggrieved party shall be awarded complete relief, including restitution of benefits, if any, conferred by him as a result of the transaction and any consequential damages to which he is entitled; but such relief shall not include duplicate or inconsistent items of recovery.

**P05** If in an action or proceeding a party seeks relief based upon rescission, the court may require the party to whom such relief is granted to make any compensation to the other which justice may require and may otherwise in its judgment adjust the equities between the parties.
-/

/-!
## Choices made where the text is open

- The duplicate amount is taken from the sum of restitution and consequential damages, as the header describes; the text does not say which item the duplicates come out of.
- "Complete relief" is read as the sum of the two listed items only; the court's discretionary compensation and equity adjustments (P05) are not modelled.
- Whether a party is "aggrieved" is a legal conclusion taken as given.
-/

/-!
## Points a checker marked as unclear or missing

- duplicateCents is an input. The code does not decide which items are duplicate or inconsistent; it leaves that to the caller, which is fair.
- P01 (the routes to relief: action, defense, cross-complaint, including partial rescission), P02 (other relief when the court finds no rescission) and P05 (compensation and adjusting equities) are not modelled. completeReliefCents is the P04 figure before any P05 adjustment, so the court's actual award can differ from it.
-/

namespace CaliforniaLaw.CIV.S1692

/-- A party seeking relief based on rescission (P01-P05). -/
structure Case where
  /-- The party is the aggrieved party entitled to relief (P04). -/
  isAggrieved : Bool := true
  /-- Benefits the aggrieved party conferred as a result of the transaction (restitution), in cents (P04). -/
  restitutionCents : Nat := 0
  /-- Consequential damages the aggrieved party is entitled to, in cents (P04). Claiming damages is not inconsistent with rescission (P03). -/
  consequentialDamagesCents : Nat := 0
  /-- Part of the two amounts above that is duplicate or inconsistent with other recovered items, in cents; to be excluded (P04). -/
  duplicateCents : Nat := 0
  deriving DecidableEq, Repr

/-- Complete relief awarded to the aggrieved party, in cents: restitution plus consequential damages minus duplicate/inconsistent items (not below 0). 0 if not aggrieved. Does not cover the court's discretionary compensation or equity adjustments (P05). -/
/- "A claim for damages is not inconsistent with a claim for relief based upon rescission."
   "The aggrieved party shall be awarded complete relief, including restitution of benefits, if any, conferred by him as a result of the transaction and any consequential damages to which he is entitled; but such relief shall not include duplicate or inconsistent items of recovery."
   Natural-number subtraction already stops at 0. -/
def completeReliefCents (c : Case) : Nat :=
  if c.isAggrieved then
    (c.restitutionCents + c.consequentialDamagesCents) - c.duplicateCents
  else 0

#guard completeReliefCents {} == 0
#guard completeReliefCents { restitutionCents := 1000, consequentialDamagesCents := 500 } == 1500
#guard completeReliefCents { restitutionCents := 1000, consequentialDamagesCents := 500, duplicateCents := 200 } == 1300
#guard completeReliefCents { restitutionCents := 1000, consequentialDamagesCents := 500, duplicateCents := 1500 } == 0
#guard completeReliefCents { restitutionCents := 1000, consequentialDamagesCents := 500, duplicateCents := 1501 } == 0
#guard completeReliefCents { restitutionCents := 1000, consequentialDamagesCents := 500, duplicateCents := 1499 } == 1
#guard completeReliefCents { isAggrieved := false, restitutionCents := 1000, consequentialDamagesCents := 500 } == 0
#guard completeReliefCents { restitutionCents := 1000 } == 1000
#guard completeReliefCents { consequentialDamagesCents := 700 } == 700

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- restitution plus damages (P03 P04): complete relief includes both
#guard (completeReliefCents {restitutionCents := 10000, consequentialDamagesCents := 5000} == 15000)

-- minus duplicate (P04): no duplicate items
#guard (completeReliefCents {restitutionCents := 10000, consequentialDamagesCents := 5000, duplicateCents := 2000} == 13000)

-- duplicate equals total (P04): all duplicate
#guard (completeReliefCents {restitutionCents := 10000, consequentialDamagesCents := 5000, duplicateCents := 15000} == 0)

-- duplicate one over total (P04): not below zero
#guard (completeReliefCents {restitutionCents := 10000, consequentialDamagesCents := 5000, duplicateCents := 15001} == 0)

-- duplicate one under total (P04): 15000 - 14999
#guard (completeReliefCents {restitutionCents := 10000, consequentialDamagesCents := 5000, duplicateCents := 14999} == 1)

-- not aggrieved (P04): only the aggrieved party is awarded
#guard (completeReliefCents {isAggrieved := false, restitutionCents := 10000} == 0)

-- nothing claimed (P04): zero
#guard (completeReliefCents {} == 0)

-- restitution only (P04): restitution of benefits
#guard (completeReliefCents {restitutionCents := 2500} == 2500)

-- damages only (P03 P04): consequential damages
#guard (completeReliefCents {consequentialDamagesCents := 7300} == 7300)

-- not aggrieved, zero (P04): zero
#guard (completeReliefCents {isAggrieved := false} == 0)

-- large amounts minus one (P04): 123456 + 654321 = 777777, minus 1 = 777776
#guard (completeReliefCents {restitutionCents := 123456, consequentialDamagesCents := 654321, duplicateCents := 1} == 777776)

-- one cent each, one duplicate (P04): 2 - 1
#guard (completeReliefCents {restitutionCents := 1, consequentialDamagesCents := 1, duplicateCents := 1} == 1)

-- not aggrieved with damages (P04): not aggrieved
#guard (completeReliefCents {isAggrieved := false, consequentialDamagesCents := 5000, restitutionCents := 3000} == 0)

end CaliforniaLaw.CIV.S1692
