/-!
# Civil Code § 3307

Status: **passed**

## The law

Stats. 1983, Ch. 262, Sec. 2. In force from between 1983-01-01 and 1985-01-01 (exact day not in files).

**P01** The detriment caused by the breach of an agreement to purchase an estate in real property is deemed to be the excess, if any, of the amount which would have been due to the seller under the contract over the value of the property to him or her, consequential damages according to proof, and interest.
-/

/-!
## Choices made where the text is open

- "Excess, if any ... consequential damages according to proof, and interest" is read as three items added together (excess + consequential damages + interest), not as "excess of X over (value, consequential damages and interest)".
- Interest is taken as a given amount; how and from when it is computed is not in the section.
-/

/-!
## Points a checker marked as unclear or missing

- the amounts of consequential damages and interest are taken as inputs. How interest is computed (rate, period) is not in the section.
-/

namespace CaliforniaLaw.CIV.S3307

/-- Facts about a breached agreement to purchase real property (CIV 3307, P01). All money in cents. -/
structure Case where
  /-- Amount that would have been due to the seller under the contract, in cents (P01). -/
  contractAmountDue : Nat := 0
  /-- Value of the property to the seller, in cents (P01). -/
  valueToSeller : Nat := 0
  /-- Consequential damages proven, in cents (P01). -/
  consequentialDamages : Nat := 0
  /-- Interest, in cents (P01). -/
  interest : Nat := 0
  deriving DecidableEq, Repr

/-- Total deemed detriment in cents: excess (if any) of amount due over value to the seller, plus consequential damages, plus interest. -/
-- "The detriment caused by the breach of an agreement to purchase an estate in real property is
-- deemed to be the excess, if any, of the amount which would have been due to the seller under the
-- contract over the value of the property to him or her, consequential damages according to proof,
-- and interest."
-- Natural-number subtraction gives 0 when there is no excess, as "if any" requires.
def detriment (c : Case) : Nat :=
  (c.contractAmountDue - c.valueToSeller) + c.consequentialDamages + c.interest

#guard detriment {} == 0
#guard detriment { contractAmountDue := 100, valueToSeller := 60 } == 40
#guard detriment { contractAmountDue := 100, valueToSeller := 100 } == 0
#guard detriment { contractAmountDue := 100, valueToSeller := 101 } == 0
#guard detriment { contractAmountDue := 100, valueToSeller := 99 } == 1
#guard detriment { contractAmountDue := 100, valueToSeller := 150, consequentialDamages := 7 } == 7
#guard detriment { contractAmountDue := 100, valueToSeller := 150, interest := 3 } == 3
#guard detriment { contractAmountDue := 100, valueToSeller := 60, consequentialDamages := 5, interest := 2 } == 47

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- price above value, nothing else (P01): excess of 100000 over 80000 is 20000
#guard (detriment {contractAmountDue := 100000, valueToSeller := 80000} == 20000)

-- price one cent above value (P01): excess is 1 cent
#guard (detriment {contractAmountDue := 100001, valueToSeller := 100000} == 1)

-- price equals value (P01): no excess
#guard (detriment {contractAmountDue := 100000, valueToSeller := 100000} == 0)

-- price one cent below value (P01): excess, if any: none, not negative
#guard (detriment {contractAmountDue := 99999, valueToSeller := 100000} == 0)

-- price far below value (P01): no excess
#guard (detriment {contractAmountDue := 50000, valueToSeller := 200000} == 0)

-- excess plus consequential plus interest (P01): 10000 + 5000 + 300
#guard (detriment {contractAmountDue := 100000, valueToSeller := 90000, consequentialDamages := 5000, interest := 300} == 15300)

-- no excess but consequential and interest (P01): excess is zero, consequential and interest still added
#guard (detriment {contractAmountDue := 80000, valueToSeller := 100000, consequentialDamages := 500, interest := 200} == 700)

-- only consequential damages (P01): no excess, no interest
#guard (detriment {consequentialDamages := 1234} == 1234)

-- only interest (P01): interest is part of detriment
#guard (detriment {interest := 77} == 77)

-- all zero (P01): nothing owed
#guard (detriment {} == 0)

-- equal price and value plus consequential (P01): no excess, plus 4000
#guard (detriment {contractAmountDue := 300000, valueToSeller := 300000, consequentialDamages := 4000} == 4000)

-- value zero (P01): excess 250000 plus interest 1000
#guard (detriment {contractAmountDue := 250000, interest := 1000} == 251000)

-- large sum all parts (P01): 5000000 + 250000 + 125000
#guard (detriment {contractAmountDue := 50000000, valueToSeller := 45000000, consequentialDamages := 250000, interest := 125000} == 5375000)

end CaliforniaLaw.CIV.S3307
