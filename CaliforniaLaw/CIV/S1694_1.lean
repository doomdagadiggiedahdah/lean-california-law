/-!
# Civil Code § 1694.1

Status: **passed**

## The law

Stats. 2017, Ch. 578, Sec. 2 (AB 314, 2017-18 session). In force from 2018-01-01.

**P01** (a) In addition to any other right to revoke an offer, the buyer has the right to cancel a dating service contract or offer, until midnight of the third business day after the day on which the buyer signs an agreement or offer to purchase those services.

**P02** (b) (1) Cancellation occurs when the buyer gives written notice of
cancellation by mail, telegram, or delivery to the seller at the address specified in the agreement or offer.

**P03** (2) In the case of a dating service contract with an online dating service, cancellation occurs when the buyer gives written notice of cancellation by email to an email address provided by the seller.

**P04** Additional electronic means of cancellation may be provided by the agreement or offer.

**P05** (c) Notice of cancellation, if given by mail, is effective when deposited in the mail properly addressed with postage prepaid.

**P06** (d) Notice of cancellation given by the buyer need not take the particular form as provided in the contract or offer to purchase and, however expressed, is effective if it indicates the intention of the buyer not to be bound by the dating service contract.

**P07** (e) All moneys paid pursuant to any contract for dating services shall be refunded within 10 days of receipt of the notice of cancellation.

**P08** (f) The buyer may notify the dating service of his or her intent to cancel the contract within the three-day period specified in this section and stop the processing of a credit card voucher or check by telephone notification to the dating service.

**P09** However, this does not negate the obligation of the buyer to cancel the contract by mail, email or other electronic means, telegram, or delivery as required pursuant to this section.
-/

/-!
## Choices made where the text is open

- P01: "midnight of the third business day after the day on which the buyer signs" is read as day 3 being the last timely day (businessDaysAfterSigning 3 is on time).
- P03 vs P09: email is allowed in the online-service paragraph (P03), but P09 mentions email for any dating service. I allow email only for an online dating service with a seller-provided address. Should email also work for other dating services?
- P04: other electronic means are allowed when the agreement provides for them; I do not also require an online dating service.
- P02: for telegram and delivery I require the address in the agreement; for mail I also require proper deposit (P05).
- P07: "10 days of receipt" is a day count from receipt; the header has no receipt date, so only the 10 is returned.
- P08: the telephone notice is read as stopping a voucher or check but not cancelling; the header has no output for the stop-payment effect.
- The header has no fact for whether the buyer's notice reached the seller; delivery is taken as the date the notice was given.
- Email or other electronic means for a non-online dating service contract: P09 mentions email generally, P03 only for online services.
- Mail not properly deposited (mailProperlyDeposited = false): P05 sets when mail notice is effective, but not whether it fails entirely.
-/

/-!
## Points a checker marked as unclear or missing

- P04 (additional electronic means provided by the agreement) sits inside (b)(2), which covers online dating services. The code accepts otherElectronic for non-online services too. Reading P04 as a general rule is plausible.
- For mail that is not properly addressed or not prepaid (P05), the code says cancellation is never effective. P05 only fixes when properly deposited mail takes effect. Mail that is improperly deposited but actually received in time might still be notice 'by mail' under P02. The facts cannot express receipt timing.
- businessDaysAfterSigning folds in the business-day counting and the 'midnight' cutoff. The calendar is not modeled.
-/

namespace CaliforniaLaw.CIV.S1694_1

/-- How the buyer sent notice (P02-P04, P08). -/
inductive Method where
  /-- By mail. -/
  | mail
  /-- By telegram. -/
  | telegram
  /-- Delivery to the seller. -/
  | delivery
  /-- Email. -/
  | email
  /-- Another electronic means. -/
  | otherElectronic
  /-- Telephone only. -/
  | telephone
  deriving DecidableEq, Repr

/-- Facts about one dating service contract cancellation. -/
structure Case where
  /-- The contract is a dating service contract (P01). -/
  isDatingServiceContract : Bool := true
  /-- The contract is with an online dating service (P03). -/
  onlineDatingService : Bool := false
  /-- Business days from the day the buyer signed to the day the notice was given (mailed, sent, or delivered). Same day is 0; the deadline is midnight of day 3 (P01). -/
  businessDaysAfterSigning : Nat := 0
  /-- How the notice was given (P02-P04, P08). -/
  method : Method := Method.mail
  /-- The notice went to the address specified in the agreement or offer (for mail, telegram, delivery) (P02). -/
  toAddressInAgreement : Bool := true
  /-- For email: the address was one provided by the seller (P03). -/
  toSellerProvidedEmail : Bool := false
  /-- For other electronic means: the agreement or offer provides for it (P04). -/
  otherElectronicAllowedByAgreement : Bool := false
  /-- For mail: the notice was deposited properly addressed with postage prepaid (P05). -/
  mailProperlyDeposited : Bool := true
  /-- The notice, however worded, indicates the buyer's intention not to be bound (P06). -/
  indicatesIntentNotToBeBound : Bool := true
  deriving DecidableEq, Repr

/-- Whether the buyer effectively cancelled under this section (P01-P06, P08-P09). A telephone-only notice does not cancel. Does NOT cover other rights to revoke an offer. -/
-- P01: "until midnight of the third business day after the day on which the buyer signs".
-- P02: cancellation "by mail, telegram, or delivery to the seller at the address specified".
-- P03: online dating service: "by email to an email address provided by the seller".
-- P04: "Additional electronic means of cancellation may be provided by the agreement or offer."
-- P05: mail "is effective when deposited in the mail properly addressed with postage prepaid".
-- P06: "however expressed, is effective if it indicates the intention of the buyer not to be bound".
-- P08-P09: telephone notice alone does not cancel.
def cancellationEffective (c : Case) : Bool :=
  c.isDatingServiceContract
    && decide (c.businessDaysAfterSigning ≤ 3)
    && c.indicatesIntentNotToBeBound
    && (match c.method with
        | Method.mail => c.toAddressInAgreement && c.mailProperlyDeposited
        | Method.telegram => c.toAddressInAgreement
        | Method.delivery => c.toAddressInAgreement
        | Method.email => c.onlineDatingService && c.toSellerProvidedEmail
        | Method.otherElectronic => c.otherElectronicAllowedByAgreement
        | Method.telephone => false)

/-- Days after the seller receives the notice within which all money paid must be refunded (P07): 10 if cancellation is effective; none otherwise. -/
-- P07: "All moneys paid ... shall be refunded within 10 days of receipt of the notice of cancellation."
def refundDueDays (c : Case) : Option Nat :=
  if cancellationEffective c then some 10 else none

#guard cancellationEffective ({} : Case) == true
#guard cancellationEffective ({ businessDaysAfterSigning := 3 } : Case) == true
#guard cancellationEffective ({ businessDaysAfterSigning := 4 } : Case) == false
#guard cancellationEffective ({ isDatingServiceContract := false } : Case) == false
#guard cancellationEffective ({ indicatesIntentNotToBeBound := false } : Case) == false
#guard cancellationEffective ({ mailProperlyDeposited := false } : Case) == false
#guard cancellationEffective ({ method := Method.mail, toAddressInAgreement := false } : Case) == false
#guard cancellationEffective ({ method := Method.telegram } : Case) == true
#guard cancellationEffective ({ method := Method.delivery, toAddressInAgreement := false } : Case) == false
#guard cancellationEffective ({ method := Method.email, onlineDatingService := true, toSellerProvidedEmail := true } : Case) == true
#guard cancellationEffective ({ method := Method.email, onlineDatingService := true, toSellerProvidedEmail := false } : Case) == false
#guard cancellationEffective ({ method := Method.email, onlineDatingService := false, toSellerProvidedEmail := true } : Case) == false
#guard cancellationEffective ({ method := Method.otherElectronic, otherElectronicAllowedByAgreement := true } : Case) == true
#guard cancellationEffective ({ method := Method.otherElectronic } : Case) == false
#guard cancellationEffective ({ method := Method.telephone } : Case) == false
#guard refundDueDays ({} : Case) == some 10
#guard refundDueDays ({ businessDaysAfterSigning := 4 } : Case) == none
#guard refundDueDays ({ method := Method.telephone } : Case) == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- mail on day 3 (P01 P02 P05): until midnight of the third business day
#guard (cancellationEffective {businessDaysAfterSigning := 3, method := Method.mail} == true)

-- mail on day 4 (P01): after the third business day
#guard (cancellationEffective {businessDaysAfterSigning := 4, method := Method.mail} == false)

-- mail same day (P01): within period
#guard (cancellationEffective {businessDaysAfterSigning := 0, method := Method.mail} == true)

-- telegram (P02): telegram to address in agreement
#guard (cancellationEffective {businessDaysAfterSigning := 2, method := Method.telegram} == true)

-- delivery to agreement address (P02): delivery to seller at specified address
#guard (cancellationEffective {businessDaysAfterSigning := 1, method := Method.delivery} == true)

-- delivery to wrong address (P02): must be at the address specified
#guard (cancellationEffective {businessDaysAfterSigning := 1, method := Method.delivery, toAddressInAgreement := false} == false)

-- telephone only (P08 P09): telephone does not negate obligation to cancel in writing
#guard (cancellationEffective {businessDaysAfterSigning := 1, method := Method.telephone} == false)

-- online, email to seller address (P03): email to seller-provided address
#guard (cancellationEffective {onlineDatingService := true, businessDaysAfterSigning := 2, method := Method.email, toSellerProvidedEmail := true} == true)

-- online, email to other address (P03): must be to an email address provided by the seller
#guard (cancellationEffective {onlineDatingService := true, businessDaysAfterSigning := 2, method := Method.email, toSellerProvidedEmail := false} == false)

-- online, email on day 4 (P01 P03): too late
#guard (cancellationEffective {onlineDatingService := true, businessDaysAfterSigning := 4, method := Method.email, toSellerProvidedEmail := true} == false)

-- online, other electronic allowed (P04): additional means provided by agreement
#guard (cancellationEffective {onlineDatingService := true, businessDaysAfterSigning := 1, method := Method.otherElectronic, otherElectronicAllowedByAgreement := true} == true)

-- online, other electronic not allowed (P04): not a provided means
#guard (cancellationEffective {onlineDatingService := true, businessDaysAfterSigning := 1, method := Method.otherElectronic, otherElectronicAllowedByAgreement := false} == false)

-- no intent not to be bound (P06): must indicate intent not to be bound
#guard (cancellationEffective {businessDaysAfterSigning := 1, method := Method.mail, indicatesIntentNotToBeBound := false} == false)

-- not a dating service contract (P01): right applies to dating service contracts
#guard (cancellationEffective {isDatingServiceContract := false, businessDaysAfterSigning := 1, method := Method.mail} == false)

-- refund after effective cancel (P07): refund within 10 days
#guard (refundDueDays {businessDaysAfterSigning := 2, method := Method.mail} == some 10)

-- refund after late notice (P07): no effective cancellation
#guard (refundDueDays {businessDaysAfterSigning := 4, method := Method.mail} == (none : Option Nat))

-- refund after phone only (P07 P09): no effective cancellation
#guard (refundDueDays {businessDaysAfterSigning := 1, method := Method.telephone} == (none : Option Nat))

end CaliforniaLaw.CIV.S1694_1
