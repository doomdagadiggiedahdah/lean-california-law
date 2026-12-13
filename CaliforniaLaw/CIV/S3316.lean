/-!
# Civil Code § 3316

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** The detriment caused by the breach of a carrier’s obligation to deliver freight, where he has not converted it to his own use, is deemed to be the value thereof at the place and on the day at which it should have been delivered, deducting the freightage to which he would have been entitled if he had completed the delivery.
-/

/-!
## Choices made where the text is open

- If freightage exceeds the freight's value, the text does not say whether detriment can be negative; I floored it at 0 as the header says.
- Header: the facts for the value "at the place and on the day it should have been delivered" are taken as already worked out. Please confirm.
-/

/-!
## Points a checker marked as unclear or missing

- when the freightage exceeds the value, the code floors the detriment at 0 (natural-number subtraction). The text does not say whether a negative detriment is possible, so the floor is a fair reading.
- the text deducts the freightage the carrier 'would have been entitled to' even if it was prepaid. The facts cannot show prepayment, and the code follows the text literally.
-/

namespace CaliforniaLaw.CIV.S3316

/-- Facts about a carrier's breach of its obligation to deliver freight (CIV 3316). -/
structure Case where
  /-- The carrier converted the freight to its own use (P01). -/
  convertedToOwnUse : Bool := false
  /-- Value of the freight in cents at the place and on the day it should have been delivered (P01). -/
  valueAtDeliveryCents : Nat := 0
  /-- Freightage in cents to which the carrier would have been entitled had it completed delivery (P01). -/
  freightageCents : Nat := 0
  deriving DecidableEq, Repr

/-- Detriment in cents caused by the breach: value at the place and day of due delivery minus the freightage the carrier would have earned (not below 0). `none` if the carrier converted the freight, because this section's rule does not apply then (P01). Does NOT cover interest, other damages, or conversion damages. -/
-- "The detriment caused by the breach of a carrier's obligation to deliver freight, where he has
-- not converted it to his own use, is deemed to be the value thereof at the place and on the day
-- at which it should have been delivered, deducting the freightage to which he would have been
-- entitled if he had completed the delivery."
-- Natural-number subtraction already stops at 0.
def detriment_cents (c : Case) : Option Nat :=
  if c.convertedToOwnUse then none
  else some (c.valueAtDeliveryCents - c.freightageCents)

#guard detriment_cents { valueAtDeliveryCents := 1000, freightageCents := 200 } == some 800
#guard detriment_cents { valueAtDeliveryCents := 1000, freightageCents := 1000 } == some 0
#guard detriment_cents { valueAtDeliveryCents := 1000, freightageCents := 1001 } == some 0
#guard detriment_cents { valueAtDeliveryCents := 1000, freightageCents := 999 } == some 1
#guard detriment_cents { valueAtDeliveryCents := 1000, freightageCents := 0 } == some 1000
#guard detriment_cents { convertedToOwnUse := true, valueAtDeliveryCents := 1000, freightageCents := 200 } == none
#guard detriment_cents {} == some 0
#guard detriment_cents { valueAtDeliveryCents := 0, freightageCents := 500 } == some 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- value minus freightage (P01): 100000 - 20000
#guard (detriment_cents {valueAtDeliveryCents := 100000, freightageCents := 20000} == some 80000)

-- no freightage (P01): nothing deducted
#guard (detriment_cents {valueAtDeliveryCents := 54321, freightageCents := 0} == some 54321)

-- freightage equals value (P01): 5000 - 5000
#guard (detriment_cents {valueAtDeliveryCents := 5000, freightageCents := 5000} == some 0)

-- freightage one under value (P01): 5000 - 4999
#guard (detriment_cents {valueAtDeliveryCents := 5000, freightageCents := 4999} == some 1)

-- freightage one over value (P01): not below 0
#guard (detriment_cents {valueAtDeliveryCents := 5000, freightageCents := 5001} == some 0)

-- converted (P01): rule applies only where not converted
#guard (detriment_cents {convertedToOwnUse := true, valueAtDeliveryCents := 100000, freightageCents := 20000} == (none : Option Nat))

-- converted, zero values (P01): converted
#guard (detriment_cents {convertedToOwnUse := true} == (none : Option Nat))

-- all zero (P01): 0 - 0
#guard (detriment_cents {} == some 0)

-- odd amounts (P01): 123456 - 7890 = 115566
#guard (detriment_cents {valueAtDeliveryCents := 123456, freightageCents := 7890} == some 115566)

-- large freightage (P01): not below 0
#guard (detriment_cents {valueAtDeliveryCents := 1000, freightageCents := 999999} == some 0)

-- value 1 cent (P01): 1 - 0
#guard (detriment_cents {valueAtDeliveryCents := 1} == some 1)

-- converted with zero freightage (P01): converted
#guard (detriment_cents {convertedToOwnUse := true, valueAtDeliveryCents := 777} == (none : Option Nat))

end CaliforniaLaw.CIV.S3316
