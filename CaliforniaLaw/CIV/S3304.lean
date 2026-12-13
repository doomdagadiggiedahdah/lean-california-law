/-!
# Civil Code § 3304

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** The detriment caused by the breach of a covenant of “seizin,” of “right to convey,” of “warranty,” or of “quiet enjoyment,” in a grant of an estate in real property, is deemed to be:
1.

**P02** The price paid to the grantor; or, if the breach is partial only, such proportion of the price as the value of the property affected by the breach bore at the time of the grant to the value of the whole property;
2.

**P03** Interest thereon for the time during which the grantee derived no benefit from the property, not exceeding five years;
3.

**P04** Any expenses properly incurred by the covenantee in defending his possession.
-/

/-!
## Choices made where the text is open

- The proportion is rounded down to whole cents (as the header says). Confirm that rounding is acceptable.
- If the whole value is zero in a partial breach, I return 0 for the price part. The text does not cover this.
- If the affected value is larger than the whole value, the formula would exceed the price. I do not cap it; a person should decide.
- The interest rate is not in this section, so only the number of months is computed. The text does not say whether partial months count.
- Partial breach with a whole-property value of zero: the proportion is undefined.
- Partial breach where the affected value exceeds the whole value.
-/

/-!
## Points a checker marked as unclear or missing

- a whole-property value of 0 in a partial breach gives 0. The text gives no answer for that degenerate case.
- time without benefit is counted in whole months, so part-months and days cannot be expressed. The interest rate is not in the section, so the code only computes the months.
-/

namespace CaliforniaLaw.CIV.S3304

/-- Facts about a breach of covenant in a grant of real property (CIV 3304). -/
structure Case where
  /-- A covenant of seizin, right to convey, warranty, or quiet enjoyment in a grant of an estate in real property was breached (P01). -/
  covenantBreached : Bool := true
  /-- Price paid to the grantor, in cents (P02). -/
  pricePaidCents : Nat := 0
  /-- The breach is partial only (P02). -/
  partialBreach : Bool := false
  /-- Value at the time of the grant of the property affected by the breach, in cents (P02). -/
  valueAffectedCents : Nat := 0
  /-- Value at the time of the grant of the whole property, in cents (P02). -/
  valueWholeCents : Nat := 0
  /-- Months during which the grantee derived no benefit from the property (P03). -/
  monthsNoBenefit : Nat := 0
  /-- Expenses properly incurred by the covenantee in defending possession, in cents (P04). -/
  defenseExpensesCents : Nat := 0
  deriving DecidableEq, Repr

/-- Part 1 of the detriment, in cents: the price paid, or if partial, the price times affected value over whole value, rounded down; 0 if no covenant breach (P02). Excludes interest and expenses. -/
/- "The price paid to the grantor; or, if the breach is partial only, such proportion of the price as
   the value of the property affected by the breach bore at the time of the grant to the value of the
   whole property". A whole value of zero gives 0 (no proportion can be formed). -/
def priceComponentCents (c : Case) : Nat :=
  if c.covenantBreached then
    if c.partialBreach then
      (if c.valueWholeCents = 0 then 0
       else c.pricePaidCents * c.valueAffectedCents / c.valueWholeCents)
    else c.pricePaidCents
  else 0

/-- Number of months for which interest counts: months without benefit, capped at 60 (five years); 0 if no breach (P03). The rate is not in this section. -/
/- "Interest thereon for the time during which the grantee derived no benefit from the property, not
   exceeding five years" -/
def interestMonths (c : Case) : Nat :=
  if c.covenantBreached then Nat.min c.monthsNoBenefit 60 else 0

/-- Defense expenses in cents included in the detriment (P04); 0 if no breach. -/
/- "Any expenses properly incurred by the covenantee in defending his possession." -/
def expensesComponentCents (c : Case) : Nat :=
  if c.covenantBreached then c.defenseExpensesCents else 0

#guard priceComponentCents { pricePaidCents := 100000 } = 100000
#guard priceComponentCents { pricePaidCents := 100000, partialBreach := true, valueAffectedCents := 1, valueWholeCents := 3 } = 33333
#guard priceComponentCents { pricePaidCents := 100000, partialBreach := true, valueAffectedCents := 3, valueWholeCents := 3 } = 100000
#guard priceComponentCents { pricePaidCents := 100000, partialBreach := true, valueAffectedCents := 1, valueWholeCents := 0 } = 0
#guard priceComponentCents { pricePaidCents := 100000, covenantBreached := false } = 0
#guard interestMonths { monthsNoBenefit := 59 } = 59
#guard interestMonths { monthsNoBenefit := 60 } = 60
#guard interestMonths { monthsNoBenefit := 61 } = 60
#guard interestMonths { monthsNoBenefit := 61, covenantBreached := false } = 0
#guard expensesComponentCents { defenseExpensesCents := 700 } = 700
#guard expensesComponentCents { defenseExpensesCents := 700, covenantBreached := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- full breach price (P01 P02): price paid to grantor
#guard (priceComponentCents {pricePaidCents := 10000000} == 10000000)

-- partial breach one third (P02): 1,000,000 x 300,000 / 900,000 = 333,333.33, rounded down
#guard (priceComponentCents {pricePaidCents := 1000000, partialBreach := true, valueAffectedCents := 300000, valueWholeCents := 900000} == 333333)

-- partial breach one quarter (P02): 900,000 x 1/4
#guard (priceComponentCents {pricePaidCents := 900000, partialBreach := true, valueAffectedCents := 1, valueWholeCents := 4} == 225000)

-- not partial ignores values (P02): full breach is the whole price
#guard (priceComponentCents {pricePaidCents := 500000, partialBreach := false, valueAffectedCents := 1, valueWholeCents := 4} == 500000)

-- no breach price (P01): no covenant breach
#guard (priceComponentCents {covenantBreached := false, pricePaidCents := 500000} == 0)

-- interest 60 months (P03): exactly five years
#guard (interestMonths {monthsNoBenefit := 60} == 60)

-- interest 61 months (P03): not exceeding five years
#guard (interestMonths {monthsNoBenefit := 61} == 60)

-- interest 59 months (P03): under the cap
#guard (interestMonths {monthsNoBenefit := 59} == 59)

-- interest 0 months (P03): no time without benefit
#guard (interestMonths {monthsNoBenefit := 0} == 0)

-- interest 120 months (P03): capped at five years
#guard (interestMonths {monthsNoBenefit := 120} == 60)

-- no breach interest (P01): no breach
#guard (interestMonths {covenantBreached := false, monthsNoBenefit := 30} == 0)

-- expenses (P04): expenses defending possession
#guard (expensesComponentCents {defenseExpensesCents := 5000} == 5000)

-- no breach expenses (P01): no breach
#guard (expensesComponentCents {covenantBreached := false, defenseExpensesCents := 5000} == 0)

-- expenses with partial breach (P02 P04): expenses not prorated
#guard (expensesComponentCents {partialBreach := true, pricePaidCents := 900000, valueAffectedCents := 1, valueWholeCents := 4, defenseExpensesCents := 7500} == 7500)

end CaliforniaLaw.CIV.S3304
