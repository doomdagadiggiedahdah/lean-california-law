/-!
# Commercial Code § 3116

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) Except as otherwise provided in the instrument, two or more persons who have the same liability on an instrument as makers, drawers, acceptors, indorsers who indorse as joint payees, or anomalous indorsers are jointly and severally liable in the capacity in which they sign.

**P02** (b) Except as provided in subdivision (e) of Section 3419 or by agreement of the affected parties, a party having joint and several liability who pays the instrument is entitled to receive from any party
having the same joint and several liability contribution in accordance with applicable law.

**P03** (c) Discharge of one party having joint and several liability by a person entitled to enforce the instrument does not affect the right under subdivision (b) of a party having the same joint and several liability to receive contribution from the party discharged.
-/

/-!
## Choices made where the text is open

- P02: contribution "in accordance with applicable law" is left to other law; the rule only says whether the right exists, not the amount.
- P02: the right is given only to a party who has joint and several liability under P01; a payer with no such liability gets none here.
-/

/-!
## Points a checker marked as unclear or missing

- entitledToContribution is computed from the paying party's view. The other party is assumed to share the same joint and several liability via otherSignerSameCapacity. Discharge of the other party is correctly ignored, per P03.
- The content of Section 3419(e) and of 'applicable law' on the amount of contribution are taken as given flags or are not modelled.
-/

namespace CaliforniaLaw.COM.S3116

/-- Capacity in which a party signed the instrument (P01). -/
inductive Capacity where
  /-- Maker. -/
  | maker
  /-- Drawer. -/
  | drawer
  /-- Acceptor. -/
  | acceptor
  /-- Indorser who indorses as joint payee. -/
  | jointPayeeIndorser
  /-- Anomalous indorser. -/
  | anomalousIndorser
  /-- Any other capacity. -/
  | other
  deriving DecidableEq, Repr

structure Case where
  /-- Capacity in which the party in question signed (P01). -/
  capacity : Capacity := .other
  /-- Another person signed the same instrument in the same capacity, with the same liability (P01). -/
  otherSignerSameCapacity : Bool := false
  /-- The instrument itself provides otherwise than joint and several liability (P01). -/
  instrumentProvidesOtherwise : Bool := false
  /-- The party in question paid the instrument (P02). -/
  partyPaidInstrument : Bool := false
  /-- Subdivision (e) of Section 3419 applies (P02). -/
  section3419eApplies : Bool := false
  /-- The affected parties agreed otherwise on contribution (P02). -/
  agreementOtherwiseOnContribution : Bool := false
  /-- A person entitled to enforce the instrument discharged the other party having the same liability (P03). -/
  otherPartyDischarged : Bool := false
  deriving DecidableEq, Repr

/-- Whether the party is jointly and severally liable with the other signer(s) in the capacity in which they signed (P01).
    Does NOT cover amounts owed. -/
/- "Except as otherwise provided in the instrument, two or more persons who have the same
   liability on an instrument as makers, drawers, acceptors, indorsers who indorse as joint
   payees, or anomalous indorsers are jointly and severally liable in the capacity in which
   they sign." -/
def jointlyAndSeverallyLiable (c : Case) : Bool :=
  let listed :=
    match c.capacity with
    | .maker => true
    | .drawer => true
    | .acceptor => true
    | .jointPayeeIndorser => true
    | .anomalousIndorser => true
    | .other => false
  listed && c.otherSignerSameCapacity && !c.instrumentProvidesOtherwise

/-- Whether the party who paid is entitled to contribution from the other party with the same joint and several liability
    "in accordance with applicable law" (P02, P03); a discharge of the other party does not remove this right. Does NOT cover the amount. -/
/- "Except as provided in subdivision (e) of Section 3419 or by agreement of the affected
   parties, a party having joint and several liability who pays the instrument is entitled to
   receive from any party having the same joint and several liability contribution in
   accordance with applicable law." and "Discharge of one party ... does not affect the right
   under subdivision (b) ... to receive contribution from the party discharged." -/
def entitledToContribution (c : Case) : Bool :=
  jointlyAndSeverallyLiable c && c.partyPaidInstrument &&
  !c.section3419eApplies && !c.agreementOtherwiseOnContribution

#guard jointlyAndSeverallyLiable { capacity := .maker, otherSignerSameCapacity := true } == true
#guard jointlyAndSeverallyLiable { capacity := .anomalousIndorser, otherSignerSameCapacity := true } == true
#guard jointlyAndSeverallyLiable { capacity := .jointPayeeIndorser, otherSignerSameCapacity := true } == true
#guard jointlyAndSeverallyLiable { capacity := .other, otherSignerSameCapacity := true } == false
#guard jointlyAndSeverallyLiable { capacity := .maker, otherSignerSameCapacity := false } == false
#guard jointlyAndSeverallyLiable { capacity := .drawer, otherSignerSameCapacity := true, instrumentProvidesOtherwise := true } == false
#guard entitledToContribution { capacity := .maker, otherSignerSameCapacity := true, partyPaidInstrument := true } == true
#guard entitledToContribution { capacity := .maker, otherSignerSameCapacity := true, partyPaidInstrument := false } == false
#guard entitledToContribution { capacity := .maker, otherSignerSameCapacity := true, partyPaidInstrument := true, section3419eApplies := true } == false
#guard entitledToContribution { capacity := .maker, otherSignerSameCapacity := true, partyPaidInstrument := true, agreementOtherwiseOnContribution := true } == false
#guard entitledToContribution { capacity := .acceptor, otherSignerSameCapacity := true, partyPaidInstrument := true, otherPartyDischarged := true } == true
#guard entitledToContribution { capacity := .other, otherSignerSameCapacity := true, partyPaidInstrument := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- co-makers (P01): makers with same liability
#guard (jointlyAndSeverallyLiable {capacity := Capacity.maker, otherSignerSameCapacity := true} == true)

-- co-drawers (P01): drawers
#guard (jointlyAndSeverallyLiable {capacity := Capacity.drawer, otherSignerSameCapacity := true} == true)

-- co-acceptors (P01): acceptors
#guard (jointlyAndSeverallyLiable {capacity := Capacity.acceptor, otherSignerSameCapacity := true} == true)

-- joint payee indorsers (P01): indorsers as joint payees
#guard (jointlyAndSeverallyLiable {capacity := Capacity.jointPayeeIndorser, otherSignerSameCapacity := true} == true)

-- anomalous indorsers (P01): anomalous indorsers
#guard (jointlyAndSeverallyLiable {capacity := Capacity.anomalousIndorser, otherSignerSameCapacity := true} == true)

-- other capacity (P01): not a listed capacity
#guard (jointlyAndSeverallyLiable {capacity := Capacity.other, otherSignerSameCapacity := true} == false)

-- sole maker (P01): two or more persons needed
#guard (jointlyAndSeverallyLiable {capacity := Capacity.maker, otherSignerSameCapacity := false} == false)

-- instrument provides otherwise (P01): except as provided in the instrument
#guard (jointlyAndSeverallyLiable {capacity := Capacity.maker, otherSignerSameCapacity := true, instrumentProvidesOtherwise := true} == false)

-- paying co-maker gets contribution (P02): payer entitled to contribution
#guard (entitledToContribution {capacity := Capacity.maker, otherSignerSameCapacity := true, partyPaidInstrument := true} == true)

-- co-maker who did not pay (P02): only a party who pays
#guard (entitledToContribution {capacity := Capacity.maker, otherSignerSameCapacity := true, partyPaidInstrument := false} == false)

-- section 3419(e) applies (P02): except as provided in 3419(e)
#guard (entitledToContribution {capacity := Capacity.anomalousIndorser, otherSignerSameCapacity := true, partyPaidInstrument := true, section3419eApplies := true} == false)

-- agreement otherwise (P02): except by agreement
#guard (entitledToContribution {capacity := Capacity.drawer, otherSignerSameCapacity := true, partyPaidInstrument := true, agreementOtherwiseOnContribution := true} == false)

-- other party discharged (P03): discharge does not affect right
#guard (entitledToContribution {capacity := Capacity.maker, otherSignerSameCapacity := true, partyPaidInstrument := true, otherPartyDischarged := true} == true)

-- other capacity who paid (P01 P02): no joint and several liability
#guard (entitledToContribution {capacity := Capacity.other, otherSignerSameCapacity := true, partyPaidInstrument := true} == false)

-- instrument provides otherwise, paid (P01 P02): no joint and several liability
#guard (entitledToContribution {capacity := Capacity.maker, otherSignerSameCapacity := true, instrumentProvidesOtherwise := true, partyPaidInstrument := true} == false)

-- discharged but 3419(e) applies (P02 P03): 3419(e) exception still bars
#guard (entitledToContribution {capacity := Capacity.maker, otherSignerSameCapacity := true, partyPaidInstrument := true, otherPartyDischarged := true, section3419eApplies := true} == false)

end CaliforniaLaw.COM.S3116
