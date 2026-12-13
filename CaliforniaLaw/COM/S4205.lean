/-!
# Commercial Code § 4205

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 23 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** If a customer delivers an item to a depositary bank for collection both of the following apply:

**P02** (a) The depositary bank becomes a holder of the item at the time it receives the item for collection if the customer at the time of delivery was a holder of the item, whether or not the customer indorses the item, and, if the bank satisfies the other requirements of Section 3302, it is a holder in due course.

**P03** (b) The depositary bank warrants to collecting banks, the payor bank or other payor, and the drawer that the amount of the item was paid to the customer or deposited to the customer’s account.
-/

/-!
## Choices made where the text is open

- If the customer was not a holder at delivery, this section does not make the bank a holder. I returned false for bankBecomesHolder. The bank might still become a holder under other law, which is outside this section.
- Holder in due course also needs the bank to be a holder. I required both, since the text says "it is a holder in due course" only in addition to the holder rule.
- The warranty in (b) is stated for every delivery for collection, whether or not the customer was a holder. I did not condition it on holder status.
-/

/-!
## Points a checker marked as unclear or missing

- P03 — bankWarrantyHolds models whether the warranty is true (not breached). It does not model whether the warranty is given. The warranty is given whenever deliveredForCollection holds, which fits the text.
-/

namespace CaliforniaLaw.COM.S4205

/-- Facts about one item a customer delivers to a depositary bank (COM 4205). -/
structure Case where
  /-- The customer delivered the item to a depositary bank for collection (P01). -/
  deliveredForCollection : Bool := false
  /-- The customer was a holder of the item at the time of delivery (P02). -/
  customerWasHolder : Bool := false
  /-- The customer indorsed the item; irrelevant to holder status (P02). -/
  customerIndorsed : Bool := false
  /-- The bank satisfies the other requirements of Section 3302 for a holder in due course (a yes/no left to that section) (P02). -/
  bankMeetsSection3302 : Bool := false
  /-- The amount of the item was paid to the customer or deposited to the customer's account (P03). -/
  amountPaidOrDepositedToCustomer : Bool := false
  deriving DecidableEq, Repr

/-- True if the depositary bank becomes a holder of the item when it receives it (P02). -/
-- "The depositary bank becomes a holder of the item at the time it receives the item for collection
-- if the customer at the time of delivery was a holder of the item, whether or not the customer
-- indorses the item" - customerIndorsed is deliberately ignored.
def bankBecomesHolder (c : Case) : Bool :=
  c.deliveredForCollection && c.customerWasHolder

/-- True if the depositary bank is a holder in due course (P02). -/
-- "and, if the bank satisfies the other requirements of Section 3302, it is a holder in due course."
def bankIsHolderInDueCourse (c : Case) : Bool :=
  bankBecomesHolder c && c.bankMeetsSection3302

/-- True if the warranty the bank gives to collecting banks, the payor bank or payor, and the drawer (that the amount was paid to the customer or deposited to their account) is true; false if the warranty is given but breached, or does not arise because there was no delivery (P03). -/
-- "The depositary bank warrants to collecting banks, the payor bank or other payor, and the drawer
-- that the amount of the item was paid to the customer or deposited to the customer's account."
-- The warranty arises on any delivery for collection (not conditioned on the customer being a holder).
def bankWarrantyHolds (c : Case) : Bool :=
  c.deliveredForCollection && c.amountPaidOrDepositedToCustomer

#guard bankBecomesHolder ({ deliveredForCollection := true, customerWasHolder := true } : Case) == true
#guard bankBecomesHolder ({ deliveredForCollection := true, customerWasHolder := true, customerIndorsed := true } : Case) == true
#guard bankBecomesHolder ({ deliveredForCollection := true, customerWasHolder := false, customerIndorsed := true } : Case) == false
#guard bankBecomesHolder ({ deliveredForCollection := false, customerWasHolder := true } : Case) == false
#guard bankIsHolderInDueCourse ({ deliveredForCollection := true, customerWasHolder := true, bankMeetsSection3302 := true } : Case) == true
#guard bankIsHolderInDueCourse ({ deliveredForCollection := true, customerWasHolder := true, bankMeetsSection3302 := false } : Case) == false
#guard bankIsHolderInDueCourse ({ deliveredForCollection := true, customerWasHolder := false, bankMeetsSection3302 := true } : Case) == false
#guard bankIsHolderInDueCourse ({ deliveredForCollection := false, customerWasHolder := true, bankMeetsSection3302 := true } : Case) == false
#guard bankWarrantyHolds ({ deliveredForCollection := true, amountPaidOrDepositedToCustomer := true } : Case) == true
#guard bankWarrantyHolds ({ deliveredForCollection := true, amountPaidOrDepositedToCustomer := false } : Case) == false
#guard bankWarrantyHolds ({ deliveredForCollection := false, amountPaidOrDepositedToCustomer := true } : Case) == false
#guard bankWarrantyHolds ({ deliveredForCollection := true, customerWasHolder := false, amountPaidOrDepositedToCustomer := true } : Case) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- holder customer delivers, no indorsement (P01 P02): bank becomes holder whether or not customer indorses
#guard (bankBecomesHolder {deliveredForCollection := true, customerWasHolder := true} == true)

-- holder customer delivers with indorsement (P02): indorsement irrelevant
#guard (bankBecomesHolder {deliveredForCollection := true, customerWasHolder := true, customerIndorsed := true} == true)

-- customer not a holder (P02): requires customer was holder at delivery
#guard (bankBecomesHolder {deliveredForCollection := true, customerIndorsed := true} == false)

-- not delivered for collection (P01 P02): rule applies when item delivered for collection
#guard (bankBecomesHolder {customerWasHolder := true} == false)

-- holder in due course (P02): holder that satisfies other 3302 requirements
#guard (bankIsHolderInDueCourse {deliveredForCollection := true, customerWasHolder := true, bankMeetsSection3302 := true} == true)

-- holder without 3302 requirements (P02): must satisfy 3302
#guard (bankIsHolderInDueCourse {deliveredForCollection := true, customerWasHolder := true} == false)

-- 3302 met but bank not a holder (P02): customer not holder, so bank not holder
#guard (bankIsHolderInDueCourse {deliveredForCollection := true, bankMeetsSection3302 := true} == false)

-- HDC with indorsement (P02): indorsement irrelevant
#guard (bankIsHolderInDueCourse {deliveredForCollection := true, customerWasHolder := true, customerIndorsed := true, bankMeetsSection3302 := true} == true)

-- HDC not delivered (P01 P02): no delivery for collection
#guard (bankIsHolderInDueCourse {customerWasHolder := true, bankMeetsSection3302 := true} == false)

-- warranty true, amount paid (P03): warrants amount was paid or deposited
#guard (bankWarrantyHolds {deliveredForCollection := true, amountPaidOrDepositedToCustomer := true} == true)

-- warranty breached (P03): amount not paid or deposited to customer
#guard (bankWarrantyHolds {deliveredForCollection := true, customerWasHolder := true} == false)

-- warranty with no delivery (P01 P03): no delivery, warranty does not arise (false per definition)
#guard (bankWarrantyHolds {amountPaidOrDepositedToCustomer := true} == false)

-- warranty regardless of holder status (P03): P03 does not depend on holder status
#guard (bankWarrantyHolds {deliveredForCollection := true, amountPaidOrDepositedToCustomer := true, customerWasHolder := false} == true)

end CaliforniaLaw.COM.S4205
