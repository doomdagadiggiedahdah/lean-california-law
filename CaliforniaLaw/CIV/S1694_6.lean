/-!
# Civil Code § 1694.6

Status: **passed**

## The law

Stats. 1993, Ch. 359, Sec. 3 (AB 1323, 1993-94 session). In force from 1994-01-01.

**P01** (a) In addition to any other right to revoke an offer, the buyer has the right to cancel a weight loss contract or offer until midnight of the third business day after the day on which the buyer signs an agreement or offer to purchase those services.

**P02** (b) Cancellation occurs when the buyer gives written notice of cancellation by mail, telegram, or delivery to the seller at the address specified in the agreement or offer.

**P03** (c) Notice of cancellation, if given by mail, is effective when deposited in the mail properly addressed with postage prepaid.

**P04** (d) Notice of cancellation given by the buyer need not take the particular form as provided in the contract or offer to purchase and, however expressed, is effective if it indicates the intention of the buyer not to be bound by the weight loss contract.

**P05** (e) All moneys paid pursuant to any weight loss contract shall be refunded within 10 days of receipt of the notice of cancellation.

**P06** (f) The buyer may notify the weight loss program of his or her intent to cancel the contract within the three-day period specified in this section and stop the processing of a credit card voucher or check by telephone notification to the weight loss program.

**P07** However, this does not negate the
obligation of the buyer to cancel the contract by mail, telegram, or delivery as required pursuant to this section.
-/

/-!
## Choices made where the text is open

- "Until midnight of the third business day after the day on which the buyer signs": I read signing day as day 0 and the deadline as business day 3 inclusive (3 allowed, 4 too late). Please confirm.
- The header says business days is counted at the time of deposit (mail) or sending/delivery (other methods). I apply the same limit to all methods.
- The header doc for phoneCallAloneCancels is ambiguous (it could mean "the call stopped processing"). Going by the name and (f)/P07, I return false: a call alone never cancels.
- The 10-day refund period runs from the seller's receipt of the notice. For a mailed notice, the notice is effective on deposit, but the refund clock starts at receipt. I use the header's daysToRefund as given.
- "Telegram" is treated as a written notice only if inWriting is true.
- "Days" in the 10-day refund rule is read as calendar days, since the text says "business day" elsewhere and not here.
- Mailed notice properly addressed but not to the address specified in the agreement: whether "at the address specified" governs mail as well as delivery.
-/

/-!
## Points a checker marked as unclear or missing

- for telegram and delivery, the code uses the day the notice was sent or delivered. P02 says cancellation occurs when the buyer 'gives' the notice, so this is a fair reading.
- P03 requires mailed notice to be 'properly addressed with postage prepaid'. There is no postage field, so a mailed notice without postage is treated as effective. toSpecifiedAddress only approximates 'properly addressed'.
-/

namespace CaliforniaLaw.CIV.S1694_6

/-- How the buyer's notice of cancellation was given (P02, P03). -/
inductive Method where
  /-- Mailed; effective when deposited in the mail properly addressed with postage prepaid (P03). -/
  | mail
  /-- Sent by telegram (P02). -/
  | telegram
  /-- Delivered to the seller (P02). -/
  | delivery
  /-- Telephone only, or any other method (P06, P07). -/
  | other
  deriving DecidableEq, Repr

structure Case where
  /-- How notice was given (P02, P06). -/
  method : Method := .other
  /-- Notice was in writing (P02). -/
  inWriting : Bool := true
  /-- Notice was sent/delivered to the address specified in the agreement or offer (P02). -/
  toSpecifiedAddress : Bool := true
  /-- Notice, however worded, indicates the buyer's intention not to be bound (P04). -/
  showsIntentNotToBeBound : Bool := true
  /-- Business days after the day the buyer signed on which the notice was deposited in mail (mail) or
      sent/delivered (other methods); 0 = same day as signing (P01, P03). -/
  businessDaysAfterSigning : Nat := 0
  /-- Buyer also phoned the program within the three-day period to stop processing a credit card voucher or check (P06). -/
  phonedWithinPeriod : Bool := false
  /-- Days from the seller's receipt of the notice until all moneys paid were refunded; none if not refunded (P05). -/
  daysToRefund : Option Nat := none
  deriving DecidableEq, Repr

/-- Whether the buyer effectively cancelled the weight loss contract under this section by midnight of the third business day
    after signing (P01-P04, P07). Does NOT cover other rights to cancel, e.g. for a noncompliant contract. -/
-- (a) "the buyer has the right to cancel ... until midnight of the third business day after the day on which the buyer signs"
-- (b) "Cancellation occurs when the buyer gives written notice of cancellation by mail, telegram, or delivery to the seller at the address specified"
-- (c) mailed notice "is effective when deposited in the mail properly addressed with postage prepaid."
-- (d) the notice "however expressed, is effective if it indicates the intention of the buyer not to be bound"
-- (f) the phone call "does not negate the obligation of the buyer to cancel the contract by mail, telegram, or delivery"
-- Reading: for every method, businessDaysAfterSigning (the day of mailing, sending or delivery) must be at most 3.
def cancellationEffective (c : Case) : Bool :=
  (c.method == Method.mail || c.method == Method.telegram || c.method == Method.delivery)
  && c.inWriting
  && c.toSpecifiedAddress
  && c.showsIntentNotToBeBound
  && decide (c.businessDaysAfterSigning ≤ 3)

/-- Whether the refund was made within the 10 days of receipt of the notice required (P05). False if no refund was made or cancellation is not effective. -/
-- (e) "All moneys paid pursuant to any weight loss contract shall be refunded within 10 days of receipt of the notice of cancellation."
def refundOnTime (c : Case) : Bool :=
  cancellationEffective c
  && (match c.daysToRefund with
      | some d => decide (d ≤ 10)
      | none => false)

/-- Whether the buyer's phone call alone stopped the card voucher/check processing without cancelling; the phone call never replaces written cancellation (P06, P07). -/
-- (f) "However, this does not negate the obligation of the buyer to cancel the contract by mail, telegram, or delivery"
-- Reading: the name says "alone cancels"; a call alone never cancels, so always false (see the open points above).
def phoneCallAloneCancels (c : Case) : Bool :=
  c.phonedWithinPeriod && false

def mailOk : Case := { method := .mail }

#guard cancellationEffective mailOk = true
#guard cancellationEffective { mailOk with businessDaysAfterSigning := 3 } = true
#guard cancellationEffective { mailOk with businessDaysAfterSigning := 4 } = false
#guard cancellationEffective { mailOk with businessDaysAfterSigning := 2 } = true
#guard cancellationEffective { method := .telegram, businessDaysAfterSigning := 3 } = true
#guard cancellationEffective { method := .delivery, businessDaysAfterSigning := 4 } = false
#guard cancellationEffective { method := .other } = false
#guard cancellationEffective { method := .other, phonedWithinPeriod := true } = false
#guard cancellationEffective { mailOk with inWriting := false } = false
#guard cancellationEffective { mailOk with toSpecifiedAddress := false } = false
#guard cancellationEffective { mailOk with showsIntentNotToBeBound := false } = false
#guard refundOnTime { mailOk with daysToRefund := some 10 } = true
#guard refundOnTime { mailOk with daysToRefund := some 11 } = false
#guard refundOnTime { mailOk with daysToRefund := none } = false
#guard refundOnTime { method := .other, daysToRefund := some 5 } = false
#guard phoneCallAloneCancels { phonedWithinPeriod := true } = false
#guard phoneCallAloneCancels {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- mailed on third business day (P01 P02 P03): until midnight of third business day; effective on deposit
#guard (cancellationEffective {method := Method.mail, businessDaysAfterSigning := 3} == true)

-- mailed on fourth business day (P01 P03): past the third business day
#guard (cancellationEffective {method := Method.mail, businessDaysAfterSigning := 4} == false)

-- telegram same day (P02): telegram allowed
#guard (cancellationEffective {method := Method.telegram, businessDaysAfterSigning := 0} == true)

-- delivery on day 2 (P02): delivery allowed
#guard (cancellationEffective {method := Method.delivery, businessDaysAfterSigning := 2} == true)

-- telephone only (P02 P06 P07): phone does not replace written cancellation
#guard (cancellationEffective {method := Method.other, businessDaysAfterSigning := 1, phonedWithinPeriod := true} == false)

-- mail not in writing (P02): written notice required
#guard (cancellationEffective {method := Method.mail, inWriting := false, businessDaysAfterSigning := 1} == false)

-- delivery to wrong address (P02): delivery to seller at the address specified
#guard (cancellationEffective {method := Method.delivery, toSpecifiedAddress := false, businessDaysAfterSigning := 1} == false)

-- no intent not to be bound (P04): must indicate intent not to be bound
#guard (cancellationEffective {method := Method.mail, showsIntentNotToBeBound := false, businessDaysAfterSigning := 1} == false)

-- mail on day 3 plus phone call (P01 P06): written cancellation in time
#guard (cancellationEffective {method := Method.mail, businessDaysAfterSigning := 3, phonedWithinPeriod := true} == true)

-- refund on day 10 (P05): within 10 days
#guard (refundOnTime {method := Method.mail, businessDaysAfterSigning := 1, daysToRefund := some 10} == true)

-- refund on day 11 (P05): beyond 10 days
#guard (refundOnTime {method := Method.mail, businessDaysAfterSigning := 1, daysToRefund := some 11} == false)

-- no refund (P05): not refunded
#guard (refundOnTime {method := Method.delivery, businessDaysAfterSigning := 1, daysToRefund := none} == false)

-- refund after ineffective cancellation (P01 P05): cancellation not effective
#guard (refundOnTime {method := Method.mail, businessDaysAfterSigning := 5, daysToRefund := some 3} == false)

-- phone call alone (P06 P07): does not negate the obligation to cancel in writing
#guard (phoneCallAloneCancels {method := Method.other, phonedWithinPeriod := true, businessDaysAfterSigning := 1} == false)

-- phone call with mail (P07): phone call never replaces written cancellation
#guard (phoneCallAloneCancels {method := Method.mail, phonedWithinPeriod := true, businessDaysAfterSigning := 1} == false)

end CaliforniaLaw.CIV.S1694_6
