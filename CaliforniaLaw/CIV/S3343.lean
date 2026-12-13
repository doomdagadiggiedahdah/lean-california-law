/-!
# Civil Code § 3343

Status: **passed**

## The law

Stats. 1971, Ch. 943. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** (a) One defrauded in the purchase, sale or exchange of property is entitled to recover the difference between the actual value of that with which the defrauded person parted and the actual value of that which he received, together with any additional damage arising from the particular transaction, including any of the following:

**P02** (1) Amounts actually and reasonably expended in reliance upon the fraud.

**P03** (2) An amount which would compensate the defrauded party for loss of use and enjoyment of the property to the extent that
any such loss was proximately caused by the fraud.

**P04** (3) Where the defrauded party has been induced by reason of the fraud to sell or otherwise part with the property in question, an amount which will compensate him for profits or other gains which might reasonably have been earned by use of the property had he retained it.

**P05** (4) Where the defrauded party has been induced by reason of the fraud to purchase or otherwise acquire the property in question, an amount which will compensate him for any loss of profits or other gains which were reasonably anticipated and would have been earned by him from the use or sale of the property had it possessed the characteristics fraudulently attributed to it by the party committing the fraud, provided that lost profits from the use or sale of the property shall be recoverable only if and only to the extent that all of the following apply:

**P06** (i) The defrauded party acquired the property for the purpose of using or reselling it for a profit.

**P07** (ii) The defrauded party reasonably relied on the fraud in entering into the transaction and in anticipating profits from the subsequent use or sale of the property.

**P08** (iii) Any loss of profits for which damages are sought under this paragraph have been proximately caused by the fraud and the defrauded party’s reliance on it.

**P09** (b) Nothing in this section shall do either of the following:

**P10** (1) Permit the defrauded person to recover any amount measured by the difference between the value of property as represented and the actual value thereof.

**P11** (2) Deny to any person having a cause of action for fraud or deceit any legal or equitable remedies to which such person may be entitled.
-/

/-!
## Choices made where the text is open

- P05: the proviso limits "lost profits from the use or sale of the property". Read literally, it does not limit other lost gains (such as savings), as the header says. I followed that, but a person should confirm that the proviso was not meant to cover every anticipated gain.
- P01: the section says "the difference between the actual value of that with which the defrauded person parted and the actual value of that which he received". I treat a negative difference (received more than parted with) as 0 and do not net it against other damages.
- P05 (i) to (iii) are joined by "all", so lost profits need acquisition for profit AND reasonable reliance AND proximate cause. The header already counts only the proximately caused part, so I check only the first two.
- P03 (loss of use and enjoyment) is added whether the person parted with or acquired the property; the text is not limited by direction.
- "Any additional damage" (P01) is taken from otherAdditionalDamageCents. The header has no separate fields for the additional damages "including" the listed ones overlapping; I assume the fields do not overlap.
- The header has no field for whether the fraud was in a purchase, sale or exchange beyond the boolean defrauded.
- A party both induced to part with and to acquire property (an exchange): whether both (a)(3) and (a)(4) amounts stack.
-/

/-!
## Points a checker marked as unclear or missing

- a negative out-of-pocket difference (received more than parted with) is floored at 0 by Nat subtraction rather than offsetting additional damages; the text is silent.
- P08 (proximate causation) is folded into the profitsLostFromBuyingCents input rather than a separate flag; acceptable since the proviso limits recovery 'to the extent' caused.
- P11 other legal/equitable remedies are not modeled.
-/

namespace CaliforniaLaw.CIV.S3343

/-- Facts about a person defrauded in the purchase, sale or exchange of property, Civil Code 3343. -/
structure Case where
  /-- The person was defrauded in a purchase, sale or exchange of property (P01). -/
  defrauded : Bool := false
  /-- Actual value, in cents, of what the defrauded person parted with (P01). -/
  valueParted : Nat := 0
  /-- Actual value, in cents, of what the defrauded person received (P01). -/
  valueReceived : Nat := 0
  /-- Amounts actually and reasonably spent in reliance on the fraud, in cents (P02). -/
  relianceExpensesCents : Nat := 0
  /-- Compensation for loss of use and enjoyment of the property, to the extent proximately caused by the fraud, in cents (P03). -/
  lossOfUseCents : Nat := 0
  /-- Any other additional damage arising from the particular transaction not in another field here (for example damage to the person's other property), in cents (P01). -/
  otherAdditionalDamageCents : Nat := 0
  /-- The person was induced by the fraud to sell or part with the property (P04). -/
  inducedToPartWithProperty : Bool := false
  /-- Profits or other gains that might reasonably have been earned by using the property had it been kept, in cents (P04). -/
  profitsLostFromSellingCents : Nat := 0
  /-- The person was induced by the fraud to buy or acquire the property (P05). -/
  inducedToAcquireProperty : Bool := false
  /-- Lost PROFITS from use or sale, in cents, reasonably anticipated had the property had the characteristics fraudulently attributed to it, counting ONLY the part proximately caused by the fraud and the reliance on it (exclude, e.g., market-downturn losses) (P05, P08). -/
  profitsLostFromBuyingCents : Nat := 0
  /-- Reasonably anticipated gains that are not profits from use or sale (for example savings), in cents, lost because of the fraud; read literally, the proviso on lost profits does not limit these (P05). -/
  otherGainsLostFromBuyingCents : Nat := 0
  /-- The property was acquired for the purpose of using or reselling it for profit (P06). -/
  acquiredForProfit : Bool := false
  /-- The person reasonably relied on the fraud in entering the transaction and in anticipating profits from later use or sale (P07). -/
  reasonablyRelied : Bool := false
  deriving DecidableEq, Repr

/-- Total damages in cents under (a): the difference between value parted with and value received (a negative difference counts as 0), plus reliance expenses, loss of use, other additional damage, lost profits from parting with the property (if induced to part), and, if induced to acquire, other lost gains plus lost profits (profits only if acquired for profit and reasonably relied on, P06-P08). It never includes benefit-of-the-bargain damages (P10) and does NOT cover other remedies (P11). -/
/- "One defrauded in the purchase, sale or exchange of property is entitled to recover the difference between the actual value of that with which the defrauded person parted and the actual value of that which he received, together with any additional damage arising from the particular transaction, including ... (1) Amounts actually and reasonably expended in reliance upon the fraud. (2) An amount which would compensate ... for loss of use and enjoyment ... (3) Where the defrauded party has been induced ... to sell or otherwise part with the property ... profits or other gains which might reasonably have been earned ... (4) Where ... induced ... to purchase or otherwise acquire the property ... any loss of profits or other gains ..., provided that lost profits from the use or sale of the property shall be recoverable only if and only to the extent that all of the following apply: (i) acquired the property for the purpose of using or reselling it for a profit. (ii) reasonably relied ... (iii) ... proximately caused" "(b) Nothing in this section shall ... (1) Permit the defrauded person to recover any amount measured by the difference between the value of property as represented and the actual value thereof." -/
def fraudDamagesCents (c : Case) : Nat :=
  if !c.defrauded then 0
  else
    (c.valueParted - c.valueReceived)
    + c.relianceExpensesCents + c.lossOfUseCents + c.otherAdditionalDamageCents
    + (if c.inducedToPartWithProperty then c.profitsLostFromSellingCents else 0)
    + (if c.inducedToAcquireProperty then
         c.otherGainsLostFromBuyingCents
         + (if c.acquiredForProfit && c.reasonablyRelied then c.profitsLostFromBuyingCents else 0)
       else 0)

#guard fraudDamagesCents { defrauded := true, valueParted := 1000, valueReceived := 400 } == 600
#guard fraudDamagesCents { defrauded := true, valueParted := 400, valueReceived := 1000 } == 0
#guard fraudDamagesCents { defrauded := true, valueParted := 1000, valueReceived := 1000 } == 0
#guard fraudDamagesCents { defrauded := false, valueParted := 1000, valueReceived := 400 } == 0
#guard fraudDamagesCents { defrauded := true, relianceExpensesCents := 10, lossOfUseCents := 20, otherAdditionalDamageCents := 30 } == 60
#guard fraudDamagesCents { defrauded := true, profitsLostFromSellingCents := 500 } == 0
#guard fraudDamagesCents { defrauded := true, inducedToPartWithProperty := true, profitsLostFromSellingCents := 500 } == 500
#guard fraudDamagesCents { defrauded := true, inducedToAcquireProperty := true, profitsLostFromBuyingCents := 700, acquiredForProfit := true, reasonablyRelied := true } == 700
#guard fraudDamagesCents { defrauded := true, inducedToAcquireProperty := true, profitsLostFromBuyingCents := 700, acquiredForProfit := true, reasonablyRelied := false } == 0
#guard fraudDamagesCents { defrauded := true, inducedToAcquireProperty := true, profitsLostFromBuyingCents := 700, acquiredForProfit := false, reasonablyRelied := true } == 0
#guard fraudDamagesCents { defrauded := true, inducedToAcquireProperty := true, otherGainsLostFromBuyingCents := 90, profitsLostFromBuyingCents := 700 } == 90
#guard fraudDamagesCents { defrauded := true, inducedToAcquireProperty := false, profitsLostFromBuyingCents := 700, otherGainsLostFromBuyingCents := 90, acquiredForProfit := true, reasonablyRelied := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- basic out-of-pocket (P01): difference in actual values
#guard (fraudDamagesCents {defrauded := true, valueParted := 1000000, valueReceived := 600000} == 400000)

-- received more than parted (P01): negative difference counts as zero
#guard (fraudDamagesCents {defrauded := true, valueParted := 600000, valueReceived := 1000000} == 0)

-- not defrauded (P01): section is for one defrauded
#guard (fraudDamagesCents {defrauded := false, valueParted := 1000000, valueReceived := 600000, relianceExpensesCents := 5000} == 0)

-- additional damages (P01 P02 P03): 400000 + 50000 + 20000 + 10000
#guard (fraudDamagesCents {defrauded := true, valueParted := 1000000, valueReceived := 600000, relianceExpensesCents := 50000, lossOfUseCents := 20000, otherAdditionalDamageCents := 10000} == 480000)

-- equal values, reliance only (P02): reliance expenses recoverable
#guard (fraudDamagesCents {defrauded := true, valueParted := 500000, valueReceived := 500000, relianceExpensesCents := 5000} == 5000)

-- induced to sell, lost profits (P04): (a)(3)
#guard (fraudDamagesCents {defrauded := true, valueParted := 1000000, valueReceived := 600000, inducedToPartWithProperty := true, profitsLostFromSellingCents := 30000} == 430000)

-- selling profits without inducement to part (P04): (a)(3) needs inducement to part
#guard (fraudDamagesCents {defrauded := true, valueParted := 1000000, valueReceived := 600000, inducedToPartWithProperty := false, profitsLostFromSellingCents := 30000} == 400000)

-- induced to buy, profit purpose, relied (P05 P06 P07 P08): all conditions met
#guard (fraudDamagesCents {defrauded := true, valueParted := 1000000, valueReceived := 600000, inducedToAcquireProperty := true, profitsLostFromBuyingCents := 70000, acquiredForProfit := true, reasonablyRelied := true} == 470000)

-- induced to buy, not for profit (P06): condition (i) fails
#guard (fraudDamagesCents {defrauded := true, valueParted := 1000000, valueReceived := 600000, inducedToAcquireProperty := true, profitsLostFromBuyingCents := 70000, acquiredForProfit := false, reasonablyRelied := true} == 400000)

-- induced to buy, no reasonable reliance (P07): condition (ii) fails
#guard (fraudDamagesCents {defrauded := true, valueParted := 1000000, valueReceived := 600000, inducedToAcquireProperty := true, profitsLostFromBuyingCents := 70000, acquiredForProfit := true, reasonablyRelied := false} == 400000)

-- induced to buy, other gains not for profit (P05): proviso limits only lost profits
#guard (fraudDamagesCents {defrauded := true, valueParted := 1000000, valueReceived := 600000, inducedToAcquireProperty := true, otherGainsLostFromBuyingCents := 15000, acquiredForProfit := false} == 415000)

-- other gains without inducement to acquire (P05): (a)(4) needs inducement to acquire
#guard (fraudDamagesCents {defrauded := true, valueParted := 1000000, valueReceived := 600000, inducedToAcquireProperty := false, otherGainsLostFromBuyingCents := 15000, profitsLostFromBuyingCents := 70000, acquiredForProfit := true, reasonablyRelied := true} == 400000)

-- everything combined (P01 P02 P03 P04 P05): 400000+50000+20000+10000+70000+15000
#guard (fraudDamagesCents {defrauded := true, valueParted := 1000000, valueReceived := 600000, relianceExpensesCents := 50000, lossOfUseCents := 20000, otherAdditionalDamageCents := 10000, inducedToAcquireProperty := true, profitsLostFromBuyingCents := 70000, otherGainsLostFromBuyingCents := 15000, acquiredForProfit := true, reasonablyRelied := true} == 565000)

end CaliforniaLaw.CIV.S3343
