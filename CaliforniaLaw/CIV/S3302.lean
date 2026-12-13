/-!
# Civil Code § 3302

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** The detriment caused by the breach of an obligation to pay money only, is deemed to be the amount due by the terms of the obligation, with interest thereon.
-/

/-!
## Choices made where the text is open

- "With interest thereon" is taken as the interest fact supplied in the header; the rate and period are left to other law.
- When the obligation is not money-only, this section gives no detriment; the rule returns 0 as the header says, which means "not governed here", not "no loss".
-/

/-!
## Points a checker marked as unclear or missing

- for an obligation that is not money-only, the code returns 0 to mean 'not governed by this section'. The section is silent on those obligations, so 0 is a placeholder and not a damages figure.
- how interest is computed is outside the section; interest is taken as an input.
-/

namespace CaliforniaLaw.CIV.S3302

/-- A breach of an obligation to pay money only. -/
structure Case where
  /-- True if the obligation is to pay money only (P01). -/
  moneyOnly : Bool := true
  /-- Amount due by the terms of the obligation, in cents (P01). -/
  amountDueCents : Nat := 0
  /-- Interest on the amount due, in cents, as determined under other law (P01). -/
  interestCents : Nat := 0
  deriving DecidableEq, Repr

/-- Detriment in cents deemed caused by the breach: amount due plus interest; 0 if not a money-only obligation. Does NOT cover other damages, fees or how interest is computed. -/
-- "The detriment caused by the breach of an obligation to pay money only, is deemed to be the
-- amount due by the terms of the obligation, with interest thereon."
def detrimentCents (c : Case) : Nat :=
  if c.moneyOnly then c.amountDueCents + c.interestCents else 0

#guard detrimentCents { amountDueCents := 10000, interestCents := 500 } == 10500
#guard detrimentCents { amountDueCents := 10000 } == 10000
#guard detrimentCents { amountDueCents := 0, interestCents := 0 } == 0
#guard detrimentCents { amountDueCents := 10000, interestCents := 500, moneyOnly := false } == 0
#guard detrimentCents { amountDueCents := 1 } == 1
#guard detrimentCents { amountDueCents := 0, interestCents := 1 } == 1
#guard detrimentCents { moneyOnly := false } == 0
#guard detrimentCents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- amount plus interest (P01): 100000 + 5000
#guard (detrimentCents {amountDueCents := 100000, interestCents := 5000} == 105000)

-- no interest (P01): amount only
#guard (detrimentCents {amountDueCents := 25000, interestCents := 0} == 25000)

-- interest only (P01): 0 + 700
#guard (detrimentCents {amountDueCents := 0, interestCents := 700} == 700)

-- zero (P01): nothing due
#guard (detrimentCents {} == 0)

-- one cent each (P01): 1 + 1
#guard (detrimentCents {amountDueCents := 1, interestCents := 1} == 2)

-- odd values (P01): 123457 + 9876 = 133333
#guard (detrimentCents {amountDueCents := 123457, interestCents := 9876} == 133333)

-- large (P01): sum
#guard (detrimentCents {amountDueCents := 1000000000, interestCents := 250000000} == 1250000000)

-- not money only (P01): section covers money-only obligations
#guard (detrimentCents {moneyOnly := false, amountDueCents := 100000, interestCents := 5000} == 0)

-- not money only, interest only (P01): not covered
#guard (detrimentCents {moneyOnly := false, interestCents := 500} == 0)

-- interest exceeds principal (P01): 1000 + 3000
#guard (detrimentCents {amountDueCents := 1000, interestCents := 3000} == 4000)

-- not just amount (P01): interest is added
#guard (detrimentCents {amountDueCents := 5000, interestCents := 10} != 5000)

-- explicit money only (P01): 99999 + 1
#guard (detrimentCents {moneyOnly := true, amountDueCents := 99999, interestCents := 1} == 100000)

end CaliforniaLaw.CIV.S3302
