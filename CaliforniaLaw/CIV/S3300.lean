/-!
# Civil Code § 3300

Status: **passed**

## The law

Amended by Code Amendments 1873-74, Ch. 612.. In force from between 0001-01-01 and 1990-01-01 (exact day not in files).

**P01** Section Thirty-three Hundred.

**P02** For the breach of an obligation arising from contract, the measure of damages, except where otherwise expressly provided by this Code, is the amount which will compensate the party aggrieved for all the detriment proximately caused thereby, or which, in the ordinary course of things, would be likely to result therefrom.
-/

/-!
## Choices made where the text is open

- The "or" between "proximately caused" and "in the ordinary course ... likely to result" is read as a union (a detriment counts if either limb holds). A court may read the second limb as a limit on the first. Please confirm.
- The header has no facts for limits on damages such as mitigation, certainty or foreseeability; this section does not state them, so they are not modelled.
-/

namespace CaliforniaLaw.CIV.S3300

/-- One item of detriment suffered by the aggrieved party (P02). -/
structure Detriment where
  /-- Value of this detriment in cents (P02). -/
  amountCents : Nat := 0
  /-- True if proximately caused by the breach (P02). -/
  proximatelyCaused : Bool := false
  /-- True if, in the ordinary course of things, it would be likely to result from the breach (P02). -/
  likelyInOrdinaryCourse : Bool := false
  deriving DecidableEq, Repr

/-- A breach of a contract obligation. -/
structure Case where
  /-- True if the obligation arises from contract and was breached (P02). -/
  contractBreach : Bool := true
  /-- True if another provision of the Civil Code expressly provides a different measure (P02). -/
  otherMeasureExpresslyProvided : Bool := false
  /-- Detriments suffered by the aggrieved party (P02). -/
  detriments : List Detriment := []
  deriving DecidableEq, Repr

/-- Damages in cents that compensate the aggrieved party: the sum of detriments that were proximately caused or ordinarily likely to result. `none` if the measure is governed by another provision or there is no contract breach. Does NOT cover interest or fees. -/
/- "For the breach of an obligation arising from contract, the measure of damages, except where
otherwise expressly provided by this Code, is the amount which will compensate the party aggrieved
for all the detriment proximately caused thereby, or which, in the ordinary course of things, would
be likely to result therefrom."
   Reading: the two limbs ("proximately caused" or "likely in ordinary course") are alternatives,
   so a detriment counts if either holds. -/
def damagesCents (c : Case) : Option Nat :=
  if c.contractBreach && !c.otherMeasureExpresslyProvided then
    some ((c.detriments.filter (fun d => d.proximatelyCaused || d.likelyInOrdinaryCourse)).foldl
      (fun acc d => acc + d.amountCents) 0)
  else none

#guard damagesCents {} == some 0
#guard damagesCents { contractBreach := false } == none
#guard damagesCents { otherMeasureExpresslyProvided := true } == none
#guard damagesCents { detriments := [{ amountCents := 100, proximatelyCaused := true }] } == some 100
#guard damagesCents { detriments := [{ amountCents := 100, likelyInOrdinaryCourse := true }] } == some 100
#guard damagesCents { detriments := [{ amountCents := 100 }] } == some 0
#guard damagesCents { detriments := [{ amountCents := 100, proximatelyCaused := true, likelyInOrdinaryCourse := true }, { amountCents := 50, proximatelyCaused := true }, { amountCents := 7 }] } == some 150
#guard damagesCents { otherMeasureExpresslyProvided := true, detriments := [{ amountCents := 100, proximatelyCaused := true }] } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- breach, no detriments (P02): contract breach with nothing to compensate gives 0
#guard (damagesCents {} == some 0)

-- one proximately caused detriment (P02): detriment proximately caused is compensated
#guard (damagesCents {detriments := [{amountCents := 1000, proximatelyCaused := true}]} == some 1000)

-- one ordinarily likely detriment (P02): detriment likely in ordinary course is compensated
#guard (damagesCents {detriments := [{amountCents := 500, likelyInOrdinaryCourse := true}]} == some 500)

-- detriment neither caused nor likely (P02): only proximate or ordinarily likely detriment counts
#guard (damagesCents {detriments := [{amountCents := 800}]} == some 0)

-- detriment both caused and likely counted once (P02): either ground suffices; amount counted once
#guard (damagesCents {detriments := [{amountCents := 700, proximatelyCaused := true, likelyInOrdinaryCourse := true}]} == some 700)

-- mixed list (P02): 1000 + 300; the 200 item is excluded
#guard (damagesCents {detriments := [{amountCents := 1000, proximatelyCaused := true}, {amountCents := 200}, {amountCents := 300, likelyInOrdinaryCourse := true}]} == some 1300)

-- two proximate detriments summed (P02): all detriment compensated: 150 + 250
#guard (damagesCents {detriments := [{amountCents := 150, proximatelyCaused := true}, {amountCents := 250, proximatelyCaused := true}]} == some 400)

-- zero-value proximate detriment (P02): nothing to compensate
#guard (damagesCents {detriments := [{amountCents := 0, proximatelyCaused := true}]} == some 0)

-- other measure expressly provided (P02): except where otherwise expressly provided
#guard (damagesCents {otherMeasureExpresslyProvided := true, detriments := [{amountCents := 1000, proximatelyCaused := true}]} == none)

-- other measure, no detriments (P02): exception governs
#guard (damagesCents {otherMeasureExpresslyProvided := true} == none)

-- not a contract breach (P02): section only measures breach of contract obligation
#guard (damagesCents {contractBreach := false, detriments := [{amountCents := 1000, proximatelyCaused := true}]} == none)

-- not a breach and other measure (P02): outside section
#guard (damagesCents {contractBreach := false, otherMeasureExpresslyProvided := true} == none)

-- neither-ground item among many (P02): only the likely 1 cent counts
#guard (damagesCents {detriments := [{amountCents := 999}, {amountCents := 1, likelyInOrdinaryCourse := true}]} == some 1)

end CaliforniaLaw.CIV.S3300
