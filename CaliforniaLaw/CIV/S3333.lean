/-!
# Civil Code § 3333

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** For the breach of an obligation not arising from contract, the measure of damages, except where otherwise expressly provided by this Code, is the amount which will compensate for all the detriment proximately caused thereby, whether it could have been anticipated or not.
-/

/-!
## Choices made where the text is open

- Header gap: there is no fact for whether a breach actually occurred; the rule assumes the caller has already established it.
- Whether a detriment is "proximately caused" and the "amount which will compensate" are court findings; the rule only adds up the items flagged as proximately caused.
-/

namespace CaliforniaLaw.CIV.S3333

/-- One item of detriment (P01). -/
structure Detriment where
  /-- Amount that compensates for this detriment, in cents. -/
  amountCents : Nat := 0
  /-- The breach proximately caused this detriment (P01). Whether it could have been anticipated does not matter. -/
  proximatelyCaused : Bool := false
  deriving DecidableEq, Repr

structure Case where
  /-- The obligation breached arises from contract (then this section does not apply) (P01). -/
  obligationFromContract : Bool := false
  /-- This Code expressly provides a different measure of damages (P01). -/
  otherMeasureProvidedByCode : Bool := false
  /-- Detriments suffered (P01). -/
  detriments : List Detriment := []
  deriving DecidableEq, Repr

/-- Damages in cents under this section: the sum of all proximately caused detriments. `none` if this section does not supply the measure (contract obligation, or the Code expressly provides otherwise). Does not cover punitive damages or the other measure. -/
/- P01: "For the breach of an obligation not arising from contract, the measure of damages, except where otherwise expressly provided by this Code,
   is the amount which will compensate for all the detriment proximately caused thereby, whether it could have been anticipated or not." -/
def damagesCents (c : Case) : Option Nat :=
  if c.obligationFromContract || c.otherMeasureProvidedByCode then none
  else some (c.detriments.foldl (fun acc d => if d.proximatelyCaused then acc + d.amountCents else acc) 0)

#guard damagesCents {} = some 0
#guard damagesCents { detriments := [{ amountCents := 100, proximatelyCaused := true }] } = some 100
#guard damagesCents { detriments := [{ amountCents := 100, proximatelyCaused := true }, { amountCents := 50, proximatelyCaused := false }, { amountCents := 25, proximatelyCaused := true }] } = some 125
#guard damagesCents { detriments := [{ amountCents := 100, proximatelyCaused := false }] } = some 0
#guard damagesCents { obligationFromContract := true, detriments := [{ amountCents := 100, proximatelyCaused := true }] } = none
#guard damagesCents { otherMeasureProvidedByCode := true, detriments := [{ amountCents := 100, proximatelyCaused := true }] } = none
#guard damagesCents { obligationFromContract := true, otherMeasureProvidedByCode := true } = none
#guard damagesCents { detriments := [{ amountCents := 0, proximatelyCaused := true }] } = some 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- contract obligation (P01): section only for obligations not arising from contract
#guard (damagesCents {obligationFromContract := true, detriments := [{amountCents := 10000, proximatelyCaused := true}]} == (none : Option Nat))

-- contract, no detriments (P01): contract
#guard (damagesCents {obligationFromContract := true} == (none : Option Nat))

-- code provides otherwise (P01): except where otherwise expressly provided
#guard (damagesCents {otherMeasureProvidedByCode := true, detriments := [{amountCents := 5000, proximatelyCaused := true}]} == (none : Option Nat))

-- both exclusions (P01): excluded
#guard (damagesCents {obligationFromContract := true, otherMeasureProvidedByCode := true, detriments := [{amountCents := 5000, proximatelyCaused := true}]} == (none : Option Nat))

-- no detriments (P01): nothing to compensate
#guard (damagesCents {} == some 0)

-- one proximate detriment (P01): compensate all proximate detriment
#guard (damagesCents {detriments := [{amountCents := 10000, proximatelyCaused := true}]} == some 10000)

-- one non-proximate detriment (P01): only proximately caused detriment
#guard (damagesCents {detriments := [{amountCents := 10000, proximatelyCaused := false}]} == some 0)

-- mixed detriments (P01): 10000 + 2500
#guard (damagesCents {detriments := [{amountCents := 10000, proximatelyCaused := true}, {amountCents := 5000, proximatelyCaused := false}, {amountCents := 2500, proximatelyCaused := true}]} == some 12500)

-- three proximate (P01): 1+2+3
#guard (damagesCents {detriments := [{amountCents := 1, proximatelyCaused := true}, {amountCents := 2, proximatelyCaused := true}, {amountCents := 3, proximatelyCaused := true}]} == some 6)

-- zero-amount proximate (P01): sum zero
#guard (damagesCents {detriments := [{amountCents := 0, proximatelyCaused := true}]} == some 0)

-- large amounts (P01): 123456 + 654321
#guard (damagesCents {detriments := [{amountCents := 123456, proximatelyCaused := true}, {amountCents := 654321, proximatelyCaused := true}]} == some 777777)

-- all non-proximate (P01): none proximate
#guard (damagesCents {detriments := [{amountCents := 700, proximatelyCaused := false}, {amountCents := 300, proximatelyCaused := false}]} == some 0)

end CaliforniaLaw.CIV.S3333
