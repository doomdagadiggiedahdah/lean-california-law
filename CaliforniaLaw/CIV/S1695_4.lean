/-!
# Civil Code § 1695.4

Status: **passed**

## The law

Stats. 1997, Ch. 50, Sec. 1 (AB 669, 1997-98 session). In force from 1998-01-01.

**P01** (a) In addition to any other right of rescission, the equity seller has the right to cancel any contract with an equity purchaser until midnight of the fifth business day following the day on which the equity seller signs a contract that complies with this chapter or until 8 a.m. on the day scheduled for the sale of the property pursuant to a power of sale conferred in a deed of trust, whichever occurs first.

**P02** (b) Cancellation occurs when the equity seller personally
delivers written notice of cancellation to the address specified in the contract or sends a telegram indicating cancellation to that address.

**P03** (c) A notice of cancellation given by the equity seller need not take the particular form as provided with the contract and, however expressed, is effective if it indicates the intention of the equity seller not to be bound by the contract.
-/

/-!
## Choices made where the text is open

- "whichever occurs first": read as both deadlines apply and the earlier one cuts off the right.
- Fifth business day deadline is midnight at end of that day, so notice on day 5 is timely; the header only counts whole business days.
- P02 says cancellation "occurs" on personal delivery or telegram; read as the only valid methods (other methods fail). Unclear whether mail or other methods could still count under P03 ("however expressed").
- P03 says notice need not take a particular form; read as relating to wording, not delivery method.
- If the contract does not comply, no time limit runs (per header), but the sale-day limit is still applied. Please confirm.
-/

/-!
## Points a checker marked as unclear or missing

- With a non-compliant contract and no scheduled sale, the code gives the seller an unlimited right to cancel under this section. That is a fair reading of P01.
- businessDaysAfterSigning counts only business days, so notice given on a weekend or holiday after midnight of the fifth business day still counts as 5 and comes out 'timely', even though the deadline has passed. Example: signed Wednesday, fifth business day is the next Wednesday, notice given that Saturday. The facts cannot express calendar days after the fifth business day.
-/

namespace CaliforniaLaw.CIV.S1695_4

/-- How the equity seller gave notice of cancellation (P02). -/
inductive NoticeMethod where
  /-- Written notice personally delivered to the address specified in the contract. -/
  | personalDeliveryToContractAddress
  /-- Telegram sent to the address specified in the contract. -/
  | telegramToContractAddress
  /-- Any other way (including delivery to a different address). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one attempted cancellation by an equity seller (P01-P03). -/
structure Case where
  /-- P01: the contract signed complies with this chapter. If false, the fifth-business-day limit is treated as not having started to run. -/
  contractComplies : Bool := true
  /-- P01: business days between the day the equity seller signed and the day notice was given; 0 means the same day as signing. -/
  businessDaysAfterSigning : Nat := 0
  /-- P01: a sale under a power of sale in a deed of trust is scheduled. -/
  saleScheduled : Bool := false
  /-- P01: notice was given before 8 a.m. on the scheduled sale day (ignored if no sale is scheduled). -/
  noticeBeforeSale8am : Bool := true
  /-- P02: how notice was given. -/
  method : NoticeMethod := NoticeMethod.personalDeliveryToContractAddress
  /-- P03: the notice, however worded, indicates the equity seller's intention not to be bound. -/
  indicatesIntentionNotToBeBound : Bool := true
  deriving DecidableEq, Repr

-- "until midnight of the fifth business day following the day on which the equity seller signs a
-- contract that complies with this chapter or until 8 a.m. on the day scheduled for the sale ...,
-- whichever occurs first."
-- Both limits apply; the earlier one governs, so notice must satisfy each limit that exists.
-- The fifth business day itself is within time (day 5 ok, day 6 late).
def timely (c : Case) : Bool :=
  (!c.contractComplies || decide (c.businessDaysAfterSigning ≤ 5))
    && (!c.saleScheduled || c.noticeBeforeSale8am)

-- "Cancellation occurs when the equity seller personally delivers written notice of cancellation to
-- the address specified in the contract or sends a telegram indicating cancellation to that address."
def methodOk (c : Case) : Bool :=
  match c.method with
  | NoticeMethod.personalDeliveryToContractAddress => true
  | NoticeMethod.telegramToContractAddress => true
  | NoticeMethod.other => false

/-- 1 if cancellation is effective under this section (timely under P01, delivered by a P02 method, and showing intent per P03), else 0. Does NOT cover other rescission rights. -/
-- "is effective if it indicates the intention of the equity seller not to be bound by the contract."
def cancellationEffective (c : Case) : Nat :=
  if timely c && methodOk c && c.indicatesIntentionNotToBeBound then 1 else 0

#guard cancellationEffective {} == 1
#guard cancellationEffective { businessDaysAfterSigning := 5 } == 1
#guard cancellationEffective { businessDaysAfterSigning := 6 } == 0
#guard cancellationEffective { businessDaysAfterSigning := 4 } == 1
#guard cancellationEffective { businessDaysAfterSigning := 9, contractComplies := false } == 1
#guard cancellationEffective { saleScheduled := true, noticeBeforeSale8am := false } == 0
#guard cancellationEffective { saleScheduled := true, noticeBeforeSale8am := true, businessDaysAfterSigning := 2 } == 1
#guard cancellationEffective { saleScheduled := true, noticeBeforeSale8am := true, businessDaysAfterSigning := 6 } == 0
#guard cancellationEffective { method := NoticeMethod.telegramToContractAddress } == 1
#guard cancellationEffective { method := NoticeMethod.other } == 0
#guard cancellationEffective { indicatesIntentionNotToBeBound := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- same day as signing, personal delivery (P01 P02 P03): timely, proper method, intent shown
#guard (cancellationEffective ({} : Case) == 1)

-- 4th business day (P01): before end of fifth business day
#guard (cancellationEffective {businessDaysAfterSigning := 4} == 1)

-- 5th business day (P01): until midnight of the fifth business day
#guard (cancellationEffective {businessDaysAfterSigning := 5} == 1)

-- 6th business day (P01): after fifth business day
#guard (cancellationEffective {businessDaysAfterSigning := 6} == 0)

-- telegram on day 3 (P02): telegram to contract address is a P02 method
#guard (cancellationEffective {businessDaysAfterSigning := 3, method := NoticeMethod.telegramToContractAddress} == 1)

-- other method (P02): not a P02 method
#guard (cancellationEffective {businessDaysAfterSigning := 1, method := NoticeMethod.other} == 0)

-- no intention shown (P03): must indicate intention not to be bound
#guard (cancellationEffective {businessDaysAfterSigning := 1, indicatesIntentionNotToBeBound := false} == 0)

-- sale scheduled, notice before 8am, day 2 (P01): neither deadline passed
#guard (cancellationEffective {businessDaysAfterSigning := 2, saleScheduled := true, noticeBeforeSale8am := true} == 1)

-- sale scheduled, notice after 8am sale day, day 2 (P01): 8 a.m. on sale day came first
#guard (cancellationEffective {businessDaysAfterSigning := 2, saleScheduled := true, noticeBeforeSale8am := false} == 0)

-- no sale, before8am flag false, day 2 (P01): flag ignored when no sale scheduled
#guard (cancellationEffective {businessDaysAfterSigning := 2, saleScheduled := false, noticeBeforeSale8am := false} == 1)

-- noncomplying contract, day 30, no sale (P01): five-day period never started
#guard (cancellationEffective {contractComplies := false, businessDaysAfterSigning := 30} == 1)

-- noncomplying contract, day 30, after 8am sale day (P01): sale deadline still applies
#guard (cancellationEffective {contractComplies := false, businessDaysAfterSigning := 30, saleScheduled := true, noticeBeforeSale8am := false} == 0)

-- noncomplying contract, day 30, before 8am sale day (P01): neither deadline passed
#guard (cancellationEffective {contractComplies := false, businessDaysAfterSigning := 30, saleScheduled := true, noticeBeforeSale8am := true} == 1)

-- day 6 though before sale (P01): whichever occurs first: five-day period ended
#guard (cancellationEffective {businessDaysAfterSigning := 6, saleScheduled := true, noticeBeforeSale8am := true} == 0)

-- telegram day 5 before sale (P01 P02): timely and proper method
#guard (cancellationEffective {businessDaysAfterSigning := 5, saleScheduled := true, noticeBeforeSale8am := true, method := NoticeMethod.telegramToContractAddress} == 1)

-- noncomplying contract, other method (P02): improper method
#guard (cancellationEffective {contractComplies := false, businessDaysAfterSigning := 10, method := NoticeMethod.other} == 0)

end CaliforniaLaw.CIV.S1695_4
