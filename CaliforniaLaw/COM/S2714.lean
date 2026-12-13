/-!
# Commercial Code § 2714

Status: **passed**

## The law

Stats. 1995, Ch. 91, Sec. 21 (SB 975, 1995-96 session). In force from 1996-01-01.

**P01** (1) Where the buyer has accepted goods and given notification (subdivision (3) of Section 2607) he or she may recover, as damages for any nonconformity of tender, the loss resulting in the ordinary course of events from the seller’s breach as determined in any manner that is reasonable.

**P02** (2) The measure of damages for breach of warranty is the difference at the time and place of acceptance between the value of the goods accepted and the value they would have had if they had been as warranted, unless special circumstances show proximate damages of a different amount.

**P03** (3) In a proper case any incidental and consequential damages under Section 2715 also may be recovered.
-/

/-!
## Choices made where the text is open

- P01 says damages are "determined in any manner that is reasonable" and P02 gives a measure "unless special circumstances". I read P02 as the measure and the special amount as replacing it; a court could pick another reasonable manner.
- P03 does not itself repeat the acceptance and notice conditions of P01. I applied them (as the list of facts says); a person should confirm.
- "Proper case" and "special circumstances" are left to a court; they are given as input facts.
- Whether the P02 measure alone (without P01's acceptance/notification) could apply to a buyer who has not accepted; tested only via P01's conditions as the header defines.
- Whether special circumstances showing proximate damages of the same amount as the difference count as "a different amount" (result is the same either way, so not tested separately).
-/

/-!
## Points a checker marked as unclear or missing

- The code requires acceptance plus notification for the P02 warranty measure and for P03 extras. P02 and P03 do not repeat P01's conditions, but the section is about accepted goods, so gating them this way is a fair reading.
- The code treats P02's measure as the way P01 loss is determined. It does not model P01's general 'any manner that is reasonable' loss for nonconformity of tender that is not a breach of warranty.
- The code has no fact for whether the claim is for breach of warranty or for another nonconformity of tender, so P01's broader recovery for non-warranty nonconformity cannot be expressed.
-/

namespace CaliforniaLaw.COM.S2714

/-- Facts for a buyer's claim for breach of warranty (Com. Code 2714). Money in cents. -/
structure Case where
  /-- The buyer has accepted the goods (P01). -/
  accepted : Bool := false
  /-- The buyer gave the notification required by subdivision (3) of Section 2607 (P01). -/
  notified : Bool := false
  /-- Value, in cents, of the goods as accepted, at the time and place of acceptance (P02). -/
  valueAsAccepted : Nat := 0
  /-- Value, in cents, the goods would have had at the time and place of acceptance if they had been as warranted (P02). -/
  valueIfAsWarranted : Nat := 0
  /-- If special circumstances show proximate damages of a different amount, that amount in cents; none if no such special circumstances (P02). -/
  specialProximateDamages : Option Nat := none
  /-- It is a "proper case" for incidental and consequential damages under Section 2715 (P03). Left as one yes/no fact. -/
  properCase : Bool := false
  /-- Total incidental and consequential damages, in cents, under Section 2715 that the buyer proves (P03). -/
  incidentalConsequentialLoss : Nat := 0
  deriving DecidableEq, Repr

/-- Damages in cents recoverable for breach of warranty as the direct measure (P01, P02): 0 if the buyer has not both accepted the goods and given notification; otherwise the special-circumstances amount if present, else the value as warranted minus value as accepted (not below 0). Does NOT include incidental or consequential damages. -/
-- P01: "Where the buyer has accepted goods and given notification ... he or she may recover, as damages for any nonconformity of tender, the loss resulting in the ordinary course of events from the seller's breach"
-- P02: "The measure of damages for breach of warranty is the difference at the time and place of acceptance between the value of the goods accepted and the value they would have had if they had been as warranted, unless special circumstances show proximate damages of a different amount."
-- Reading: P02's measure is the "reasonable manner" of P01; special amount replaces the difference.
def warrantyDamages (c : Case) : Nat :=
  if c.accepted && c.notified then
    match c.specialProximateDamages with
    | some x => x
    | none => c.valueIfAsWarranted - c.valueAsAccepted
  else 0

/-- Incidental and consequential damages in cents recoverable under P03: 0 if the buyer has not accepted and notified or it is not a proper case; otherwise the stated loss. Does NOT include the direct measure of damages. -/
-- P03: "In a proper case any incidental and consequential damages under Section 2715 also may be recovered."
-- Reading: P03 also needs acceptance and notification (P01 lead-in), as the header says.
def extraDamages (c : Case) : Nat :=
  if c.accepted && c.notified && c.properCase then c.incidentalConsequentialLoss else 0

#guard warrantyDamages { accepted := true, notified := true, valueAsAccepted := 700, valueIfAsWarranted := 1000 } == 300
#guard warrantyDamages { accepted := true, notified := true, valueAsAccepted := 1000, valueIfAsWarranted := 1000 } == 0
#guard warrantyDamages { accepted := true, notified := true, valueAsAccepted := 1001, valueIfAsWarranted := 1000 } == 0
#guard warrantyDamages { accepted := true, notified := true, valueAsAccepted := 999, valueIfAsWarranted := 1000 } == 1
#guard warrantyDamages { accepted := false, notified := true, valueAsAccepted := 700, valueIfAsWarranted := 1000 } == 0
#guard warrantyDamages { accepted := true, notified := false, valueAsAccepted := 700, valueIfAsWarranted := 1000 } == 0
#guard warrantyDamages { accepted := true, notified := true, valueAsAccepted := 700, valueIfAsWarranted := 1000, specialProximateDamages := some 50 } == 50
#guard warrantyDamages { accepted := true, notified := true, valueAsAccepted := 700, valueIfAsWarranted := 1000, specialProximateDamages := some 0 } == 0
#guard extraDamages { accepted := true, notified := true, properCase := true, incidentalConsequentialLoss := 400 } == 400
#guard extraDamages { accepted := true, notified := true, properCase := false, incidentalConsequentialLoss := 400 } == 0
#guard extraDamages { accepted := false, notified := true, properCase := true, incidentalConsequentialLoss := 400 } == 0
#guard extraDamages { accepted := true, notified := false, properCase := true, incidentalConsequentialLoss := 400 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- basic difference in value (P01 P02): 100000 - 60000 = 40000
#guard (warrantyDamages {accepted := true, notified := true, valueAsAccepted := 60000, valueIfAsWarranted := 100000} == 40000)

-- one cent difference (P02): 60001 - 60000 = 1
#guard (warrantyDamages {accepted := true, notified := true, valueAsAccepted := 60000, valueIfAsWarranted := 60001} == 1)

-- equal values (P02): no difference in value
#guard (warrantyDamages {accepted := true, notified := true, valueAsAccepted := 60000, valueIfAsWarranted := 60000} == 0)

-- accepted value higher, not below zero (P02): difference cannot go below 0
#guard (warrantyDamages {accepted := true, notified := true, valueAsAccepted := 60001, valueIfAsWarranted := 60000} == 0)

-- no notification (P01): P01 requires notification under 2607(3)
#guard (warrantyDamages {accepted := true, notified := false, valueAsAccepted := 60000, valueIfAsWarranted := 100000} == 0)

-- not accepted (P01): P01 requires buyer to have accepted
#guard (warrantyDamages {accepted := false, notified := true, valueAsAccepted := 60000, valueIfAsWarranted := 100000} == 0)

-- special circumstances lower amount (P02): special circumstances show proximate damages of a different amount
#guard (warrantyDamages {accepted := true, notified := true, valueAsAccepted := 60000, valueIfAsWarranted := 100000, specialProximateDamages := some 25000} == 25000)

-- special circumstances higher amount (P02): special amount replaces the difference
#guard (warrantyDamages {accepted := true, notified := true, valueAsAccepted := 60000, valueIfAsWarranted := 100000, specialProximateDamages := some 75000} == 75000)

-- special circumstances but no notification (P01 P02): no recovery without notification
#guard (warrantyDamages {accepted := true, notified := false, valueAsAccepted := 60000, valueIfAsWarranted := 100000, specialProximateDamages := some 25000} == 0)

-- direct measure excludes incidental (P02 P03): incidental/consequential are separate under P03
#guard (warrantyDamages {accepted := true, notified := true, valueAsAccepted := 60000, valueIfAsWarranted := 100000, properCase := true, incidentalConsequentialLoss := 5000} == 40000)

-- proper case extra damages (P01 P03): in a proper case 2715 damages also may be recovered
#guard (extraDamages {accepted := true, notified := true, properCase := true, incidentalConsequentialLoss := 5000} == 5000)

-- extra damages exclude direct measure (P03): only the 2715 loss
#guard (extraDamages {accepted := true, notified := true, valueAsAccepted := 60000, valueIfAsWarranted := 100000, properCase := true, incidentalConsequentialLoss := 5000} == 5000)

-- not a proper case (P03): P03 only in a proper case
#guard (extraDamages {accepted := true, notified := true, properCase := false, incidentalConsequentialLoss := 5000} == 0)

-- proper case but no notification (P01 P03): buyer must have accepted and notified
#guard (extraDamages {accepted := true, notified := false, properCase := true, incidentalConsequentialLoss := 5000} == 0)

-- proper case but not accepted (P01 P03): buyer must have accepted and notified
#guard (extraDamages {accepted := false, notified := true, properCase := true, incidentalConsequentialLoss := 5000} == 0)

end CaliforniaLaw.COM.S2714
