/-!
# Civil Code § 3315

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** The detriment caused by the breach of a carrier’s obligation to accept freight, messages, or passengers, is deemed to be the difference between the amount which he had a right to charge for the carriage and the amount which it would be necessary to pay for the same service when it ought to be performed.
-/

/-!
## Choices made where the text is open

- If the replacement cost is lower than the rightful charge, the text does not say what the detriment is. I used 0 (the header says the same).
- "Which he had a right to charge" and "when it ought to be performed" leave open which time and place the replacement price is measured at. I took the header's two amounts as given.
-/

/-!
## Points a checker marked as unclear or missing

- 'the difference between' is unsigned. The code takes replacement cost minus the rightful charge and floors it at 0 when the replacement is cheaper. That fits detriment being a loss to the shipper or passenger, so it is a fair reading.
-/

namespace CaliforniaLaw.CIV.S3315

/-- Facts about a carrier's refusal. -/
structure Case where
  /-- The carrier breached its obligation to accept freight, messages, or passengers (P01). -/
  carrierBreachedObligationToAccept : Bool := false
  /-- Amount, in cents, the carrier had a right to charge for the carriage (P01). -/
  rightfulChargeCents : Nat := 0
  /-- Amount, in cents, it would be necessary to pay for the same service when it ought to have been performed (P01). -/
  costOfSameServiceCents : Nat := 0
  deriving DecidableEq, Repr

/-- The deemed detriment in cents: cost of same service minus rightful charge, 0 if there is no breach or if the difference is not positive. Does NOT cover other damages. -/
/- "The detriment caused by the breach of a carrier's obligation to accept freight,
   messages, or passengers, is deemed to be the difference between the amount which he had
   a right to charge for the carriage and the amount which it would be necessary to pay for
   the same service when it ought to be performed."
   Plainest reading: cost of replacement minus rightful charge. Natural subtraction gives 0
   when the difference is not positive (the text does not say what happens then). -/
def deemedDetrimentCents (c : Case) : Nat :=
  if c.carrierBreachedObligationToAccept then
    c.costOfSameServiceCents - c.rightfulChargeCents
  else 0

#guard deemedDetrimentCents { carrierBreachedObligationToAccept := true, rightfulChargeCents := 100, costOfSameServiceCents := 150 } == 50
#guard deemedDetrimentCents { carrierBreachedObligationToAccept := true, rightfulChargeCents := 100, costOfSameServiceCents := 100 } == 0
#guard deemedDetrimentCents { carrierBreachedObligationToAccept := true, rightfulChargeCents := 100, costOfSameServiceCents := 101 } == 1
#guard deemedDetrimentCents { carrierBreachedObligationToAccept := true, rightfulChargeCents := 100, costOfSameServiceCents := 99 } == 0
#guard deemedDetrimentCents { carrierBreachedObligationToAccept := false, rightfulChargeCents := 100, costOfSameServiceCents := 500 } == 0
#guard deemedDetrimentCents { carrierBreachedObligationToAccept := true } == 0
#guard deemedDetrimentCents { carrierBreachedObligationToAccept := true, rightfulChargeCents := 0, costOfSameServiceCents := 75 } == 75
#guard deemedDetrimentCents { carrierBreachedObligationToAccept := true, rightfulChargeCents := 300, costOfSameServiceCents := 0 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- cost 1500 charge 1000 (P01): 1500 - 1000
#guard (deemedDetrimentCents {carrierBreachedObligationToAccept := true, rightfulChargeCents := 1000, costOfSameServiceCents := 1500} == 500)

-- cost one over charge (P01): 1001 - 1000
#guard (deemedDetrimentCents {carrierBreachedObligationToAccept := true, rightfulChargeCents := 1000, costOfSameServiceCents := 1001} == 1)

-- cost equal to charge (P01): no difference
#guard (deemedDetrimentCents {carrierBreachedObligationToAccept := true, rightfulChargeCents := 1000, costOfSameServiceCents := 1000} == 0)

-- cost one under charge (P01): difference not positive gives 0
#guard (deemedDetrimentCents {carrierBreachedObligationToAccept := true, rightfulChargeCents := 1000, costOfSameServiceCents := 999} == 0)

-- cost much less (P01): not positive
#guard (deemedDetrimentCents {carrierBreachedObligationToAccept := true, rightfulChargeCents := 5000, costOfSameServiceCents := 100} == 0)

-- no breach (P01): no breach
#guard (deemedDetrimentCents {carrierBreachedObligationToAccept := false, rightfulChargeCents := 1000, costOfSameServiceCents := 1500} == 0)

-- free carriage, cost 2000 (P01): 2000 - 0
#guard (deemedDetrimentCents {carrierBreachedObligationToAccept := true, rightfulChargeCents := 0, costOfSameServiceCents := 2000} == 2000)

-- both zero (P01): 0 - 0
#guard (deemedDetrimentCents {carrierBreachedObligationToAccept := true} == 0)

-- large amounts (P01): 200000 - 123456 = 76544
#guard (deemedDetrimentCents {carrierBreachedObligationToAccept := true, rightfulChargeCents := 123456, costOfSameServiceCents := 200000} == 76544)

-- odd amounts (P01): 3010 - 2575 = 435
#guard (deemedDetrimentCents {carrierBreachedObligationToAccept := true, rightfulChargeCents := 2575, costOfSameServiceCents := 3010} == 435)

-- no breach, all defaults (P01): no breach
#guard (deemedDetrimentCents {} == 0)

-- no breach, charge above cost (P01): no breach
#guard (deemedDetrimentCents {rightfulChargeCents := 3000, costOfSameServiceCents := 1000} == 0)

end CaliforniaLaw.CIV.S3315
