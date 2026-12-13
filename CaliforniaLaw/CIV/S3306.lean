/-!
# Civil Code § 3306

Status: **passed**

## The law

Stats. 1983, Ch. 262, Sec. 1. In force from between 1983-01-01 and 1985-01-01 (exact day not in files).

**P01** The detriment caused by the breach of an agreement to convey an estate in real property, is deemed to be the price paid, and the expenses properly incurred in examining the title and preparing the necessary papers, the difference between the price agreed to be paid and the value of the estate agreed to be conveyed at the time of the breach, the expenses properly incurred in preparing to enter upon the land, consequential damages according to proof, and interest.
-/

/-!
## Choices made where the text is open

- Adding the price paid and the value-minus-price difference together could double count in some cases; I followed the text and summed every item. A person should confirm.
- If value at breach is below the agreed price, I count the difference as 0 (as the header says); the text is silent on a negative difference.
- Whether "consequential damages according to proof" and "interest" are amounts a court sets (not computed here) is left to the case inputs.
- The section says only "the difference between the price agreed to be paid and the value"; it does not say what happens when the value is below the price. The tests use the header's rule (count it only when the value exceeds the price).
-/

/-!
## Points a checker marked as unclear or missing

- P01 lists 'the difference between the price agreed to be paid and the value of the estate' without a sign. The code counts it only when value exceeds the agreed price, truncating to 0 otherwise. Subtracting a negative difference, or adding the absolute difference, are other readings. Counting it only as the buyer's gain is a fair one.
- the code cannot check 'properly incurred' expenses or that consequential damages were 'according to proof'. The inputs are trusted.
-/

namespace CaliforniaLaw.CIV.S3306

/-- A buyer's claim for breach of an agreement to convey real property (P01). All money in cents. -/
structure Case where
  /-- Price the buyer has paid (P01). -/
  pricePaidCents : Nat := 0
  /-- Expenses properly incurred in examining the title and preparing the necessary papers (P01). -/
  titleExpensesCents : Nat := 0
  /-- Price the buyer agreed to pay (P01). -/
  agreedPriceCents : Nat := 0
  /-- Value of the estate agreed to be conveyed at the time of the breach (P01). -/
  valueAtBreachCents : Nat := 0
  /-- Expenses properly incurred in preparing to enter upon the land (P01). -/
  entryPreparationExpensesCents : Nat := 0
  /-- Consequential damages established according to proof (P01). -/
  consequentialDamagesCents : Nat := 0
  /-- Interest (P01). -/
  interestCents : Nat := 0
  deriving DecidableEq, Repr

/-- Detriment in cents deemed caused by the breach: sum of price paid, title expenses, the difference between
value at breach and agreed price (counted only when value exceeds agreed price, else 0), entry-preparation expenses,
consequential damages and interest (P01). Does not cover the seller's remedies or any offsets. -/
-- "the detriment ... is deemed to be the price paid, and the expenses properly incurred in examining
-- the title and preparing the necessary papers, the difference between the price agreed to be paid
-- and the value of the estate agreed to be conveyed at the time of the breach, the expenses properly
-- incurred in preparing to enter upon the land, consequential damages according to proof, and interest."
-- Reading: all listed items are added together; the difference counts only if value exceeds price
-- (Nat subtraction truncates at 0).
def detrimentCents (c : Case) : Nat :=
  c.pricePaidCents + c.titleExpensesCents + (c.valueAtBreachCents - c.agreedPriceCents)
    + c.entryPreparationExpensesCents + c.consequentialDamagesCents + c.interestCents

#guard detrimentCents {} = 0
#guard detrimentCents { pricePaidCents := 100 } = 100
#guard detrimentCents { agreedPriceCents := 500, valueAtBreachCents := 500 } = 0
#guard detrimentCents { agreedPriceCents := 500, valueAtBreachCents := 501 } = 1
#guard detrimentCents { agreedPriceCents := 500, valueAtBreachCents := 499 } = 0
#guard detrimentCents { titleExpensesCents := 7 } = 7
#guard detrimentCents { entryPreparationExpensesCents := 3 } = 3
#guard detrimentCents { consequentialDamagesCents := 11, interestCents := 2 } = 13
#guard detrimentCents { pricePaidCents := 1, titleExpensesCents := 2, agreedPriceCents := 10, valueAtBreachCents := 14, entryPreparationExpensesCents := 3, consequentialDamagesCents := 4, interestCents := 5 } = 19

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all zero (P01): nothing to recover
#guard (detrimentCents {} == 0)

-- all items, value above price (P01): 100000+5000+50000+3000+7000+1000
#guard (detrimentCents {pricePaidCents := 100000, titleExpensesCents := 5000, agreedPriceCents := 200000, valueAtBreachCents := 250000, entryPreparationExpensesCents := 3000, consequentialDamagesCents := 7000, interestCents := 1000} == 166000)

-- value equals agreed price (P01): difference is 0
#guard (detrimentCents {pricePaidCents := 100000, agreedPriceCents := 200000, valueAtBreachCents := 200000} == 100000)

-- value one cent above (P01): difference 1
#guard (detrimentCents {pricePaidCents := 100000, agreedPriceCents := 200000, valueAtBreachCents := 200001} == 100001)

-- value two cents above, nothing else (P01): difference 2
#guard (detrimentCents {agreedPriceCents := 5, valueAtBreachCents := 7} == 2)

-- price paid only (P01): price paid
#guard (detrimentCents {pricePaidCents := 123456} == 123456)

-- title expenses only (P01): title and papers expenses
#guard (detrimentCents {titleExpensesCents := 4321} == 4321)

-- entry preparation only (P01): entry expenses
#guard (detrimentCents {entryPreparationExpensesCents := 999} == 999)

-- consequential only (P01): consequential damages
#guard (detrimentCents {consequentialDamagesCents := 12345} == 12345)

-- interest only (P01): interest
#guard (detrimentCents {interestCents := 1} == 1)

-- gain only, agreed price zero (P01): value 80000 minus price 0
#guard (detrimentCents {agreedPriceCents := 0, valueAtBreachCents := 80000} == 80000)

-- mixed (P01): 20000+1500+12500+2500+0+600
#guard (detrimentCents {pricePaidCents := 20000, titleExpensesCents := 1500, agreedPriceCents := 100000, valueAtBreachCents := 112500, entryPreparationExpensesCents := 2500, consequentialDamagesCents := 0, interestCents := 600} == 37100)

-- equal value plus expenses and interest (P01): 30000+700+0+300+4000+25
#guard (detrimentCents {pricePaidCents := 30000, titleExpensesCents := 700, agreedPriceCents := 90000, valueAtBreachCents := 90000, entryPreparationExpensesCents := 300, consequentialDamagesCents := 4000, interestCents := 25} == 35025)

end CaliforniaLaw.CIV.S3306
