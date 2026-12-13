/-!
# Commercial Code § 2703

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** Where the buyer wrongfully rejects or revokes acceptance of goods or fails to make a payment due on or before delivery or repudiates with respect to a part or the whole, then with respect to any goods directly affected and, if the breach is of the whole contract (Section 2612), then also with respect to the whole undelivered balance, the aggrieved seller may

**P02** (a) Withhold delivery of such goods;

**P03** (b) Stop delivery by any bailee as hereafter provided (Section 2705);

**P04** (c) Proceed under the next section respecting goods still unidentified to the contract;

**P05** (d) Resell and recover damages as hereafter provided (Section 2706);

**P06** (e) Recover damages for nonacceptance (Section 2708) or in a proper case the price (Section 2709);

**P07** (f) Cancel.
-/

/-!
## Choices made where the text is open

- Should withholdable units be the sum of affected units and undelivered balance (as the header says), or the union if the balance already contains the affected units? I used the sum.
- Is "wrongfully" in "wrongfully rejects or revokes" a fact the header covers? The header has no wrongfulness fact, so any listed breach kind is taken as wrongful.
-/

/-!
## Points a checker marked as unclear or missing

- withholdable units are affected + balance with no overlap removed. The undeliveredBalanceUnits field is defined so that the user excludes units already counted, so the sum is consistent with the field's meaning.
- the facts can't tell whether directly affected goods were already delivered (e.g. wrongfully rejected goods held by the buyer). Such goods can't be 'withheld', but they are still counted.
- only remedy (a) is computed; remedies (b)-(f) (P03-P07) are not modeled.
-/

namespace CaliforniaLaw.COM.S2703

/-- Kind of buyer breach (P01). -/
inductive BuyerBreach where
  /-- Buyer wrongfully rejected goods. -/
  | wrongfulRejection
  /-- Buyer wrongfully revoked acceptance. -/
  | wrongfulRevocation
  /-- Buyer failed to make a payment due on or before delivery. -/
  | paymentFailure
  /-- Buyer repudiated as to a part or the whole. -/
  | repudiation
  /-- None of the above; no listed breach. -/
  | none
  deriving DecidableEq, Repr

/-- Facts about a seller dealing with a buyer's breach. -/
structure Case where
  /-- Which breach the buyer committed (P01). -/
  breach : BuyerBreach := BuyerBreach.none
  /-- True if the breach is of the whole contract (Section 2612) (P01). -/
  breachOfWhole : Bool := false
  /-- Number of units of goods directly affected by the breach (P01). -/
  affectedUnits : Nat := 0
  /-- Number of units of the undelivered balance of the contract, including any affected units not counted in affectedUnits (P01). -/
  undeliveredBalanceUnits : Nat := 0
  deriving DecidableEq, Repr

/-- Number of units of goods the aggrieved seller may withhold delivery of (P01, P02): the directly affected units, plus the undelivered balance if the breach is of the whole contract; 0 if there is no listed breach. Does NOT cover other remedies (stop delivery, resale, damages, cancel). -/
-- "with respect to any goods directly affected and, if the breach is of the whole contract (Section 2612), then also with respect to the whole undelivered balance, the aggrieved seller may (a) Withhold delivery of such goods"
-- Reading chosen: sum of affected and balance, as the header describes; overlap is not removed.
def withholdableUnits (c : Case) : Nat :=
  if c.breach == BuyerBreach.none then 0
  else if c.breachOfWhole then c.affectedUnits + c.undeliveredBalanceUnits
  else c.affectedUnits

#guard withholdableUnits {} = 0
#guard withholdableUnits { affectedUnits := 5, undeliveredBalanceUnits := 20 } = 0
#guard withholdableUnits { breach := BuyerBreach.wrongfulRejection, affectedUnits := 5, undeliveredBalanceUnits := 20 } = 5
#guard withholdableUnits { breach := BuyerBreach.paymentFailure, breachOfWhole := true, affectedUnits := 5, undeliveredBalanceUnits := 20 } = 25
#guard withholdableUnits { breach := BuyerBreach.repudiation, breachOfWhole := true } = 0
#guard withholdableUnits { breach := BuyerBreach.wrongfulRevocation, affectedUnits := 1 } = 1
#guard withholdableUnits { breach := BuyerBreach.wrongfulRevocation, affectedUnits := 0, undeliveredBalanceUnits := 9 } = 0
#guard withholdableUnits { breach := BuyerBreach.repudiation, breachOfWhole := true, affectedUnits := 0, undeliveredBalanceUnits := 1 } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no breach (P01): no listed breach
#guard (withholdableUnits {affectedUnits := 5, undeliveredBalanceUnits := 100} == 0)

-- no breach, whole flag (P01): no listed breach
#guard (withholdableUnits {breachOfWhole := true, affectedUnits := 5, undeliveredBalanceUnits := 100} == 0)

-- rejection, part (P01 P02): goods directly affected only
#guard (withholdableUnits {breach := BuyerBreach.wrongfulRejection, affectedUnits := 5, undeliveredBalanceUnits := 100} == 5)

-- rejection, whole (P01 P02): 5 + 100 = 105
#guard (withholdableUnits {breach := BuyerBreach.wrongfulRejection, breachOfWhole := true, affectedUnits := 5, undeliveredBalanceUnits := 100} == 105)

-- revocation, part (P01 P02): affected only
#guard (withholdableUnits {breach := BuyerBreach.wrongfulRevocation, affectedUnits := 8, undeliveredBalanceUnits := 20} == 8)

-- revocation, whole (P01 P02): 3 + 7 = 10
#guard (withholdableUnits {breach := BuyerBreach.wrongfulRevocation, breachOfWhole := true, affectedUnits := 3, undeliveredBalanceUnits := 7} == 10)

-- payment failure, part (P01 P02): affected only
#guard (withholdableUnits {breach := BuyerBreach.paymentFailure, affectedUnits := 4, undeliveredBalanceUnits := 40} == 4)

-- payment failure, whole (P01 P02): 4 + 40 = 44
#guard (withholdableUnits {breach := BuyerBreach.paymentFailure, breachOfWhole := true, affectedUnits := 4, undeliveredBalanceUnits := 40} == 44)

-- repudiation, part (P01 P02): affected only
#guard (withholdableUnits {breach := BuyerBreach.repudiation, affectedUnits := 12, undeliveredBalanceUnits := 50} == 12)

-- repudiation, whole, none directly affected (P01 P02): 0 + 50 = 50
#guard (withholdableUnits {breach := BuyerBreach.repudiation, breachOfWhole := true, affectedUnits := 0, undeliveredBalanceUnits := 50} == 50)

-- breach, nothing affected, part (P01): nothing affected, not whole
#guard (withholdableUnits {breach := BuyerBreach.wrongfulRejection, affectedUnits := 0, undeliveredBalanceUnits := 30} == 0)

-- whole breach, no balance (P01 P02): 6 + 0 = 6
#guard (withholdableUnits {breach := BuyerBreach.paymentFailure, breachOfWhole := true, affectedUnits := 6, undeliveredBalanceUnits := 0} == 6)

-- default (P01): no breach
#guard (withholdableUnits {} == 0)

end CaliforniaLaw.COM.S2703
