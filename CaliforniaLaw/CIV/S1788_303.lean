/-!
# Civil Code § 1788.303

Status: **passed**

## The law

Stats. 2021, Ch. 454, Sec. 1 (AB 1405, 2021-22 session). In force from 2022-01-01.

**P01** This title applies to persons providing payment processing services, debt settlement services, and persons purporting to engage in debt settlement services.
-/

/-!
## Choices made where the text is open

- The "and" in "payment processing services, debt settlement services, and persons purporting to engage in debt settlement services" is read as a list of alternatives, so one class is enough. Please confirm.
-/

/-!
## Points a checker marked as unclear or missing

- the 'and' in the list is read as a list of covered classes, so any one class is enough; that is the natural reading.
- a person who merely purports to provide payment processing has no field; under the words such a person is not covered, and the model cannot represent them, so no divergence arises.
-/

namespace CaliforniaLaw.CIV.S1788_303

/-- A person whose coverage by the title is in question (P01). -/
structure Case where
  /-- True if the person provides payment processing services (P01). -/
  providesPaymentProcessing : Bool := false
  /-- True if the person provides debt settlement services (P01). -/
  providesDebtSettlement : Bool := false
  /-- True if the person purports to engage in debt settlement services without actually providing them (P01). -/
  purportsDebtSettlement : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the title applies to the person (any one of the three fields is true, P01), else 0. Does not cover what the title requires. -/
/- "This title applies to persons providing payment processing services, debt settlement services, and persons purporting to engage in debt settlement services."
   The "and" in the list is read as a list of covered classes: a person in any one class is covered. -/
def titleApplies (c : Case) : Nat :=
  if c.providesPaymentProcessing || c.providesDebtSettlement || c.purportsDebtSettlement then 1 else 0

#guard titleApplies {} = 0
#guard titleApplies { providesPaymentProcessing := true } = 1
#guard titleApplies { providesDebtSettlement := true } = 1
#guard titleApplies { purportsDebtSettlement := true } = 1
#guard titleApplies { providesPaymentProcessing := true, providesDebtSettlement := true } = 1
#guard titleApplies { providesDebtSettlement := true, purportsDebtSettlement := true } = 1
#guard titleApplies { providesPaymentProcessing := true, purportsDebtSettlement := true } = 1
#guard titleApplies { providesPaymentProcessing := true, providesDebtSettlement := true, purportsDebtSettlement := true } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- none of the three activities (P01): title applies only to the three listed kinds of persons
#guard (titleApplies {} == 0)

-- payment processor only (P01): persons providing payment processing services
#guard (titleApplies {providesPaymentProcessing := true} == 1)

-- debt settlement provider only (P01): persons providing debt settlement services
#guard (titleApplies {providesDebtSettlement := true} == 1)

-- purports to do debt settlement only (P01): persons purporting to engage in debt settlement services
#guard (titleApplies {purportsDebtSettlement := true} == 1)

-- processing and settlement (P01): either suffices; result is still 1
#guard (titleApplies {providesPaymentProcessing := true, providesDebtSettlement := true} == 1)

-- processing and purporting (P01): either suffices
#guard (titleApplies {providesPaymentProcessing := true, purportsDebtSettlement := true} == 1)

-- settlement and purporting (P01): either suffices
#guard (titleApplies {providesDebtSettlement := true, purportsDebtSettlement := true} == 1)

-- all three (P01): all three listed; still 1
#guard (titleApplies {providesPaymentProcessing := true, providesDebtSettlement := true, purportsDebtSettlement := true} == 1)

-- explicit all false (P01): no listed activity
#guard (titleApplies {providesPaymentProcessing := false, providesDebtSettlement := false, purportsDebtSettlement := false} == 0)

-- purporting is not zero (P01): purporting alone brings the person in
#guard (titleApplies {purportsDebtSettlement := true} != 0)

-- processor is not zero (P01): payment processing alone brings the person in
#guard (decide (titleApplies {providesPaymentProcessing := true} = 1))

-- settlement provider decide form (P01): debt settlement alone brings the person in
#guard (decide (titleApplies {providesDebtSettlement := true, providesPaymentProcessing := false} = 1))

end CaliforniaLaw.CIV.S1788_303
