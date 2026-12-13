/-!
# Penal Code § 492

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** If the thing stolen consists of any evidence of debt, or other written instrument, the amount of money due thereupon, or secured to be paid thereby, and remaining unsatisfied, or which in any contingency might be collected thereon, or the value of the property the title to which is shown thereby, or the sum which might be recovered in the absence thereof, is the value of the thing stolen.
-/

/-!
## Choices made where the text is open

- The section lists four amounts joined by "or". It is unclear whether they are alternatives, a maximum, or a cap. I took the largest applicable amount for the kind of instrument.
- It is unclear whether "the sum which might be recovered in the absence thereof" applies to both debt and title instruments; I applied it to both.
- "Which in any contingency might be collected" may be read as an addition to, not an alternative to, the amount due; I treated it as an alternative (maximum).
- A debt instrument where the amount due/unsatisfied and the contingent collectible amount differ: the section lists them joined by "or" and doesn't say which one controls (larger, either, or the first).
- "The sum which might be recovered in the absence thereof": it's unclear whether this measure applies to debt instruments, title instruments, or both, and how it ranks against the other measures when they differ.
- A debt instrument that also has a title-property value set, or a title instrument that also has amounts due set: unclear whether the measures for the other kind of instrument count.
-/

/-!
## Points a checker marked as unclear or missing

- P01 lists the measures joined by 'or' and never says 'greater of'. Taking the maximum of the applicable measures is a fair reading. The counterexamples above do not depend on it: in each, only one measure is nonzero.
- audit 1 case 0: Reading 1: the measures joined by 'or' are alternatives for any written instrument, so the unsatisfied amount due of 90000 can be the value. Reading 2: each measure fits a kind of instrument, so a title instrument is valued by the property it shows (here 0). The section does not say which measure controls when more than one has a figure.
- audit 1 case 1: Reading 1: a debt instrument is valued by the unsatisfied amount due on it, which here is 0. Reading 2: the measures joined by 'or' apply to any written instrument, so the 50000 value of the property whose title it shows can count. The section gives no rule for choosing among the measures.
- the code cannot tell when a measure does not apply and when it equals 0, because both are entered as 0.
-/

namespace CaliforniaLaw.PEN.S492

/-- What the stolen thing is (P01). -/
inductive Thing where
  /-- Evidence of debt or other written instrument showing money due or secured (P01). -/
  | debtInstrument
  /-- A written instrument showing title to property (P01). -/
  | titleInstrument
  /-- Anything else (not covered by this section). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a stolen instrument (PEN 492). All money in cents. -/
structure Case where
  /-- What kind of thing was stolen (P01). -/
  thing : Thing := Thing.other
  /-- Amount of money due on the instrument, or secured by it, and remaining unsatisfied (P01). -/
  amountDueUnsatisfiedCents : Nat := 0
  /-- Amount that might in any contingency be collected on the instrument (P01). -/
  contingentCollectibleCents : Nat := 0
  /-- Value of the property whose title the instrument shows (P01). -/
  titlePropertyValueCents : Nat := 0
  /-- Sum that might be recovered in the absence of the instrument (P01). -/
  recoverableWithoutInstrumentCents : Nat := 0
  deriving DecidableEq, Repr

/-- Value of the thing stolen, in cents, under this section (P01). Returns 0 if the thing is not covered by this section. -/
-- "If the thing stolen consists of any evidence of debt, or other written instrument, the amount of
-- money due thereupon, or secured to be paid thereby, and remaining unsatisfied, or which in any
-- contingency might be collected thereon, or the value of the property the title to which is shown
-- thereby, or the sum which might be recovered in the absence thereof, is the value of the thing stolen."
-- Plainest reading (unclear, see the open points above): the value is the largest of the amounts that apply to
-- the kind of instrument. Debt instrument: due-unsatisfied, contingent, recoverable-without-it.
-- Title instrument: value of the property, recoverable-without-it.
def valueStolen (c : Case) : Nat :=
  match c.thing with
  | Thing.debtInstrument =>
      max (max c.amountDueUnsatisfiedCents c.contingentCollectibleCents) c.recoverableWithoutInstrumentCents
  | Thing.titleInstrument =>
      max c.titlePropertyValueCents c.recoverableWithoutInstrumentCents
  | Thing.other => 0

#guard valueStolen {} = 0
#guard valueStolen { thing := Thing.other, amountDueUnsatisfiedCents := 100 } = 0
#guard valueStolen { thing := Thing.debtInstrument, amountDueUnsatisfiedCents := 100 } = 100
#guard valueStolen { thing := Thing.debtInstrument, amountDueUnsatisfiedCents := 100, contingentCollectibleCents := 101 } = 101
#guard valueStolen { thing := Thing.debtInstrument, amountDueUnsatisfiedCents := 100, contingentCollectibleCents := 99 } = 100
#guard valueStolen { thing := Thing.debtInstrument, amountDueUnsatisfiedCents := 100, contingentCollectibleCents := 100 } = 100
#guard valueStolen { thing := Thing.debtInstrument, titlePropertyValueCents := 500 } = 0
#guard valueStolen { thing := Thing.titleInstrument, titlePropertyValueCents := 500 } = 500
#guard valueStolen { thing := Thing.titleInstrument, titlePropertyValueCents := 500, recoverableWithoutInstrumentCents := 600 } = 600
#guard valueStolen { thing := Thing.titleInstrument, amountDueUnsatisfiedCents := 900 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- other thing, values set (P01): not covered by this section; header says 0
#guard (valueStolen {thing := Thing.other, amountDueUnsatisfiedCents := 5000, contingentCollectibleCents := 6000, titlePropertyValueCents := 7000, recoverableWithoutInstrumentCents := 8000} == 0)

-- other thing default (P01): not covered
#guard (valueStolen {} == 0)

-- debt instrument, only amount due (P01): amount due and remaining unsatisfied is the value
#guard (valueStolen {thing := Thing.debtInstrument, amountDueUnsatisfiedCents := 125000} == 125000)

-- debt instrument, only contingent amount (P01): amount which in any contingency might be collected is the value
#guard (valueStolen {thing := Thing.debtInstrument, contingentCollectibleCents := 40000} == 40000)

-- debt instrument, amount due equals contingent (P01): both alternative measures give the same 5000; not added together
#guard (valueStolen {thing := Thing.debtInstrument, amountDueUnsatisfiedCents := 5000, contingentCollectibleCents := 5000} == 5000)

-- debt instrument, 1 cent due (P01): amount due unsatisfied is the value
#guard (valueStolen {thing := Thing.debtInstrument, amountDueUnsatisfiedCents := 1} == 1)

-- debt instrument, nothing due (P01): all measures are zero
#guard (valueStolen {thing := Thing.debtInstrument} == 0)

-- title instrument, only property value (P01): value of property the title to which is shown
#guard (valueStolen {thing := Thing.titleInstrument, titlePropertyValueCents := 30000000} == 30000000)

-- title instrument, no values (P01): all measures are zero
#guard (valueStolen {thing := Thing.titleInstrument} == 0)

-- title instrument, property 1 cent (P01): property value is the value
#guard (valueStolen {thing := Thing.titleInstrument, titlePropertyValueCents := 1} == 1)

-- other thing, only amount due (P01): not an evidence of debt or written instrument covered here
#guard (valueStolen {thing := Thing.other, amountDueUnsatisfiedCents := 125000} == 0)

-- other thing, only property value (P01): not covered
#guard (valueStolen {thing := Thing.other, titlePropertyValueCents := 30000000} == 0)

end CaliforniaLaw.PEN.S492
