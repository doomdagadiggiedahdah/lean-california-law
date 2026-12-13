/-!
# Commercial Code § 2514

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** Unless otherwise agreed documents against which a draft is drawn are to be delivered to the drawee on acceptance of the draft if it is payable more than three days after presentment; otherwise, only on payment.
-/

/-!
## Choices made where the text is open

- "Three days" is counted in whole days after presentment (so 3 gives payment and 4 gives acceptance). The text doesn't say whether business days count differently.
- If the parties agreed otherwise, the function returns agreedOtherwise and doesn't say what the agreement was. The text leaves the agreement's content to the parties.
- The section ends with "otherwise, only on payment". I take "otherwise" to cover a draft payable on presentment, as the header says.
-/

/-!
## Points a checker marked as unclear or missing

- 'More than three days' is taken as 4 or more whole days, and exactly 3 days gives delivery on payment. This matches the words. Fractional days cannot be expressed in the Nat field.
-/

namespace CaliforniaLaw.COM.S2514

/-- When documents against a draft are to be delivered to the drawee. -/
inductive DeliveryTime where
  /-- Delivered on acceptance of the draft (P01). -/
  | onAcceptance
  /-- Delivered only on payment (P01). -/
  | onPayment
  /-- The parties agreed otherwise, so this section gives no answer (P01). -/
  | agreedOtherwise
  deriving DecidableEq, Repr

/-- Facts about a draft with documents against which it is drawn. -/
structure Case where
  /-- The parties agreed otherwise than this section provides (P01). -/
  agreedOtherwise : Bool := false
  /-- Days after presentment at which the draft is payable (P01). 0 means payable on presentment. -/
  payableDaysAfterPresentment : Nat := 0
  deriving DecidableEq, Repr

/-- When the documents are to be delivered to the drawee (P01): on acceptance if payable more than three days
after presentment, otherwise on payment; agreedOtherwise if the parties agreed otherwise. -/
/- "Unless otherwise agreed documents against which a draft is drawn are to be delivered to the drawee on
   acceptance of the draft if it is payable more than three days after presentment; otherwise, only on payment."
   More than three days means 4 or more. -/
def documentDelivery (c : Case) : DeliveryTime :=
  if c.agreedOtherwise then DeliveryTime.agreedOtherwise
  else if c.payableDaysAfterPresentment > 3 then DeliveryTime.onAcceptance
  else DeliveryTime.onPayment

#guard documentDelivery {} == DeliveryTime.onPayment
#guard documentDelivery { payableDaysAfterPresentment := 1 } == DeliveryTime.onPayment
#guard documentDelivery { payableDaysAfterPresentment := 2 } == DeliveryTime.onPayment
#guard documentDelivery { payableDaysAfterPresentment := 3 } == DeliveryTime.onPayment
#guard documentDelivery { payableDaysAfterPresentment := 4 } == DeliveryTime.onAcceptance
#guard documentDelivery { payableDaysAfterPresentment := 90 } == DeliveryTime.onAcceptance
#guard documentDelivery { agreedOtherwise := true } == DeliveryTime.agreedOtherwise
#guard documentDelivery { agreedOtherwise := true, payableDaysAfterPresentment := 10 } == DeliveryTime.agreedOtherwise

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- payable on presentment (P01): not more than three days
#guard (documentDelivery {payableDaysAfterPresentment := 0} == DeliveryTime.onPayment)

-- 1 day (P01): not more than three
#guard (documentDelivery {payableDaysAfterPresentment := 1} == DeliveryTime.onPayment)

-- 2 days (P01): one under limit
#guard (documentDelivery {payableDaysAfterPresentment := 2} == DeliveryTime.onPayment)

-- exactly 3 days (P01): three is not more than three
#guard (documentDelivery {payableDaysAfterPresentment := 3} == DeliveryTime.onPayment)

-- 4 days (P01): more than three days
#guard (documentDelivery {payableDaysAfterPresentment := 4} == DeliveryTime.onAcceptance)

-- 5 days (P01): more than three
#guard (documentDelivery {payableDaysAfterPresentment := 5} == DeliveryTime.onAcceptance)

-- 30 days (P01): more than three
#guard (documentDelivery {payableDaysAfterPresentment := 30} == DeliveryTime.onAcceptance)

-- 365 days (P01): more than three
#guard (documentDelivery {payableDaysAfterPresentment := 365} == DeliveryTime.onAcceptance)

-- agreed otherwise, 0 days (P01): unless otherwise agreed
#guard (documentDelivery {agreedOtherwise := true, payableDaysAfterPresentment := 0} == DeliveryTime.agreedOtherwise)

-- agreed otherwise, 3 days (P01): agreement controls
#guard (documentDelivery {agreedOtherwise := true, payableDaysAfterPresentment := 3} == DeliveryTime.agreedOtherwise)

-- agreed otherwise, 4 days (P01): agreement controls
#guard (documentDelivery {agreedOtherwise := true, payableDaysAfterPresentment := 4} == DeliveryTime.agreedOtherwise)

-- all defaults (P01): payable on presentment, no agreement
#guard (documentDelivery {} == DeliveryTime.onPayment)

end CaliforniaLaw.COM.S2514
