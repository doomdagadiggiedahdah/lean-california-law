/-!
# Commercial Code § 2507

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Tender of delivery is a condition to the buyer’s duty to accept the goods and, unless otherwise agreed, to his duty to pay for them.

**P02** Tender entitles the seller to acceptance of the goods and to payment according to the contract.

**P03** (2) Where payment is due and demanded on the delivery to the buyer of goods or documents of title, his right as against the seller to retain or dispose of them is conditional upon his making the payment due.
-/

/-!
## Choices made where the text is open

- "unless otherwise agreed" is read as attaching only to the duty to pay, not to the duty to accept (the header field also says so).
- P02 (seller's entitlement) is treated as the mirror of the buyer's duties in P01, so no separate rule is written for it.
- The duty to pay is only conditioned on tender here; whether the time for payment has come is left to the contract.
-/

/-!
## Points a checker marked as unclear or missing

- 'Unless otherwise agreed' is modelled only as an agreement removing tender as a condition to pay. No agreement can affect the duty to accept, which matches the words.
- paymentDueAndDemandedOnDelivery combines 'due' and 'demanded' into one boolean. The code is correct as long as the user sets it true only when both hold.
-/

namespace CaliforniaLaw.COM.S2507

/-- Facts about a sale of goods (COM 2507). -/
structure Case where
  /-- P01: the seller has made tender of delivery. -/
  tenderMade : Bool := false
  /-- P01: the parties otherwise agreed that tender is not a condition to the buyer's duty to pay. -/
  agreedTenderNotConditionToPay : Bool := false
  /-- P03: payment is due and demanded on the delivery to the buyer of goods or documents of title. -/
  paymentDueAndDemandedOnDelivery : Bool := false
  /-- P03: the buyer has made the payment due. -/
  buyerHasPaid : Bool := false
  deriving DecidableEq, Repr

/-- True if the buyer's duty to accept the goods has arisen (tender made). Does not cover rightful rejection or other defenses. -/
-- "Tender of delivery is a condition to the buyer's duty to accept the goods" ;
-- "Tender entitles the seller to acceptance of the goods"
def dutyToAcceptArises (c : Case) : Bool := c.tenderMade

/-- True if tender, as a condition to the buyer's duty to pay, is satisfied (tender made, or the parties otherwise agreed). Does not cover amount or due date. -/
-- "Tender of delivery is a condition to ... and, unless otherwise agreed, to his duty to pay for them."
-- "Tender entitles the seller ... to payment according to the contract."
def dutyToPayArises (c : Case) : Bool := c.tenderMade || c.agreedTenderNotConditionToPay

/-- True if the buyer's right, as against the seller, to retain or dispose of the goods or documents is available. Where payment is due and demanded on delivery it requires payment; otherwise this section places no condition. -/
-- "Where payment is due and demanded on the delivery to the buyer of goods or documents of title,
-- his right as against the seller to retain or dispose of them is conditional upon his making the payment due."
def mayRetainOrDispose (c : Case) : Bool :=
  if c.paymentDueAndDemandedOnDelivery then c.buyerHasPaid else true

#guard dutyToAcceptArises { tenderMade := true } = true
#guard dutyToAcceptArises {} = false
#guard dutyToAcceptArises { agreedTenderNotConditionToPay := true } = false
#guard dutyToPayArises { tenderMade := true } = true
#guard dutyToPayArises {} = false
#guard dutyToPayArises { agreedTenderNotConditionToPay := true } = true
#guard mayRetainOrDispose {} = true
#guard mayRetainOrDispose { paymentDueAndDemandedOnDelivery := true } = false
#guard mayRetainOrDispose { paymentDueAndDemandedOnDelivery := true, buyerHasPaid := true } = true
#guard mayRetainOrDispose { buyerHasPaid := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- tender made: accept (P01 P02): tender is the condition to accept
#guard (dutyToAcceptArises {tenderMade := true} == true)

-- no tender: no duty to accept (P01): condition not met
#guard (dutyToAcceptArises {tenderMade := false} == false)

-- no tender, agreed otherwise: still no duty to accept (P01): 'unless otherwise agreed' qualifies only the duty to pay
#guard (dutyToAcceptArises {tenderMade := false, agreedTenderNotConditionToPay := true} == false)

-- tender made: pay (P01 P02): tender satisfies condition
#guard (dutyToPayArises {tenderMade := true} == true)

-- no tender: no pay (P01): condition not met and no agreement
#guard (dutyToPayArises {tenderMade := false} == false)

-- no tender but agreed otherwise (P01): unless otherwise agreed
#guard (dutyToPayArises {tenderMade := false, agreedTenderNotConditionToPay := true} == true)

-- tender and agreement (P01): either suffices
#guard (dutyToPayArises {tenderMade := true, agreedTenderNotConditionToPay := true} == true)

-- payment due on delivery, not paid (P03): conditional on payment
#guard (mayRetainOrDispose {paymentDueAndDemandedOnDelivery := true, buyerHasPaid := false} == false)

-- payment due on delivery, paid (P03): condition met
#guard (mayRetainOrDispose {paymentDueAndDemandedOnDelivery := true, buyerHasPaid := true} == true)

-- payment not due on delivery, not paid (P03): no condition placed by this section
#guard (mayRetainOrDispose {paymentDueAndDemandedOnDelivery := false, buyerHasPaid := false} == true)

-- payment not due on delivery, paid (P03): no condition
#guard (mayRetainOrDispose {paymentDueAndDemandedOnDelivery := false, buyerHasPaid := true} == true)

-- tender made, due and unpaid (P01 P03): tender does not remove payment condition
#guard (mayRetainOrDispose {tenderMade := true, paymentDueAndDemandedOnDelivery := true} == false)

-- tender irrelevant to pay agreement for acceptance (P01): tender made
#guard (dutyToAcceptArises {tenderMade := true, agreedTenderNotConditionToPay := true} == true)

-- due and paid with no tender (P03): payment made
#guard (mayRetainOrDispose {tenderMade := false, paymentDueAndDemandedOnDelivery := true, buyerHasPaid := true} == true)

end CaliforniaLaw.COM.S2507
