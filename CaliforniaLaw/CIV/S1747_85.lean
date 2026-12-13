/-!
# Civil Code § 1747.85

Status: **passed**

## The law

Stats. 1983, Ch. 1247, Sec. 1. In force from between 1983-01-01 and 1985-01-01 (exact day not in files).

**P01** Unless requested by the cardholder, no card issuer shall cancel a credit card without having first given the cardholder 30 days’ written notice of its intention to do so unless the cardholder is or has been within the last 90 days in default of payment or otherwise in violation of any provision of the agreement between the card issuer and the cardholder governing the cardholder’s use of the credit card or unless the card issuer has evidence or reasonable belief that the cardholder is unable or unwilling to repay obligations incurred under the agreement or that an unauthorized use of the card may be made.

**P02** Nothing provided herein shall be construed to prohibit a card issuer from placing the account of a cardholder on inactive status if the cardholder has not used the card for a period in excess of 18 months or from requiring that cardholder, upon subsequent reuse of a card, to provide to the card issuer such updated information as will enable the card issuer to verify the current creditworthiness of the cardholder.
-/

/-!
## Choices made where the text is open

- "In excess of 18 months" is read as more than 18 whole months (19+ in the whole-month count). A card unused 18 months and some days would count as in excess in ordinary speech but not here. Confirm.
- "Evidence or reasonable belief" is left to a court; taken as given yes/no facts.
- The second half of P02 (issuer may require updated creditworthiness information on reuse) is not modelled; no fact or signature covers it.
- Whether the 30 days' notice must be fully elapsed before cancelling is read as writtenNoticeDays >= 30.
- Header may be missing a fact: whether the notice was written (the field uses 0 for none).
- monthsSinceLastUse = 18 for mayPlaceInactive: 18 whole months may be exactly 18 months (not "in excess of") or 18 months plus some days (in excess), so the answer is not forced.
-/

/-!
## Points a checker marked as unclear or missing

- monthsSinceLastUse counts whole months, so 18 months plus some days cannot be expressed. That period is 'in excess of 18 months' by the words, but whole months would record it as 18, and the code would say false.
- P02's permission to require updated creditworthiness information on reuse is not modelled.
-/

namespace CaliforniaLaw.CIV.S1747_85

/-- Facts for CIV 1747.85 (P01-P02): credit card cancellation and inactive status. -/
structure Case where
  /-- The cardholder requested the cancellation (P01). -/
  cardholderRequestedCancel : Bool := false
  /-- Days of written notice of intent to cancel given to the cardholder before cancellation; 0 if no written notice was given (P01). -/
  writtenNoticeDays : Nat := 0
  /-- The cardholder is in default of payment now, or was within the last 90 days (P01). -/
  defaultNowOrWithin90Days : Bool := false
  /-- The cardholder is or was within the last 90 days in violation of another provision of the agreement governing use of the card (P01). -/
  agreementViolationNowOrWithin90Days : Bool := false
  /-- The issuer has evidence or reasonable belief that the cardholder is unable or unwilling to repay obligations under the agreement (P01). -/
  believesUnableOrUnwillingToRepay : Bool := false
  /-- The issuer has evidence or reasonable belief that an unauthorized use of the card may be made (P01). -/
  believesUnauthorizedUsePossible : Bool := false
  /-- Whole months since the cardholder last used the card (P02). -/
  monthsSinceLastUse : Nat := 0
  deriving DecidableEq, Repr

/-- True if the issuer may cancel the card now without violating P01 (cancellation requested, 30+ days written notice given, or an exception applies).
Does NOT cover inactive status (see mayPlaceInactive) or other law. -/
-- "Unless requested by the cardholder, no card issuer shall cancel a credit card without having
-- first given the cardholder 30 days' written notice of its intention to do so unless the
-- cardholder is or has been within the last 90 days in default of payment or otherwise in
-- violation of any provision of the agreement ... or unless the card issuer has evidence or
-- reasonable belief that the cardholder is unable or unwilling to repay obligations ... or that
-- an unauthorized use of the card may be made."
-- Cancelling is allowed if: requested, OR 30+ days notice, OR any one of the four exceptions.
def mayCancel (c : Case) : Bool :=
  c.cardholderRequestedCancel
  || decide (30 ≤ c.writtenNoticeDays)
  || c.defaultNowOrWithin90Days
  || c.agreementViolationNowOrWithin90Days
  || c.believesUnableOrUnwillingToRepay
  || c.believesUnauthorizedUsePossible

/-- True if the issuer may place the account on inactive status (P02: card unused for more than 18 months).
Does NOT cover cancellation. -/
-- "Nothing provided herein shall be construed to prohibit a card issuer from placing the account
-- of a cardholder on inactive status if the cardholder has not used the card for a period in
-- excess of 18 months ..."
-- Reading: strictly more than 18 whole months. The re-verification of creditworthiness on reuse
-- is not modelled (no fact for it).
def mayPlaceInactive (c : Case) : Bool :=
  decide (18 < c.monthsSinceLastUse)

#guard mayCancel {} = false
#guard mayCancel { writtenNoticeDays := 30 } = true
#guard mayCancel { writtenNoticeDays := 29 } = false
#guard mayCancel { writtenNoticeDays := 31 } = true
#guard mayCancel { cardholderRequestedCancel := true } = true
#guard mayCancel { defaultNowOrWithin90Days := true } = true
#guard mayCancel { agreementViolationNowOrWithin90Days := true } = true
#guard mayCancel { believesUnableOrUnwillingToRepay := true } = true
#guard mayCancel { believesUnauthorizedUsePossible := true } = true
#guard mayPlaceInactive { monthsSinceLastUse := 18 } = false
#guard mayPlaceInactive { monthsSinceLastUse := 19 } = true
#guard mayPlaceInactive { monthsSinceLastUse := 17 } = false
#guard mayPlaceInactive {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no notice, no exception (P01): needs 30 days' written notice
#guard (mayCancel {} == false)

-- 29 days notice (P01): one under 30 days
#guard (mayCancel {writtenNoticeDays := 29} == false)

-- 30 days notice (P01): 30 days' written notice given
#guard (mayCancel {writtenNoticeDays := 30} == true)

-- 31 days notice (P01): more than 30 days
#guard (mayCancel {writtenNoticeDays := 31} == true)

-- cardholder requested (P01): unless requested by the cardholder
#guard (mayCancel {cardholderRequestedCancel := true} == true)

-- default within 90 days (P01): default exception
#guard (mayCancel {defaultNowOrWithin90Days := true} == true)

-- agreement violation (P01): otherwise in violation of agreement
#guard (mayCancel {agreementViolationNowOrWithin90Days := true} == true)

-- unable or unwilling to repay (P01): evidence or reasonable belief of inability to repay
#guard (mayCancel {believesUnableOrUnwillingToRepay := true} == true)

-- unauthorized use possible (P01): unauthorized use may be made
#guard (mayCancel {believesUnauthorizedUsePossible := true} == true)

-- 29 days notice plus default (P01): default exception removes notice requirement
#guard (mayCancel {writtenNoticeDays := 29, defaultNowOrWithin90Days := true} == true)

-- long inactivity, no notice (P01 P02): inactivity is not a cancellation exception; P02 only allows inactive status
#guard (mayCancel {monthsSinceLastUse := 24} == false)

-- inactive 17 months (P02): not in excess of 18 months
#guard (mayPlaceInactive {monthsSinceLastUse := 17} == false)

-- inactive 19 months (P02): in excess of 18 months
#guard (mayPlaceInactive {monthsSinceLastUse := 19} == true)

-- inactive 0 months (P02): card recently used
#guard (mayPlaceInactive {} == false)

-- inactive 30 months (P02): well over 18 months
#guard (mayPlaceInactive {monthsSinceLastUse := 30} == true)

-- inactive 19 months with notice and default (P02): inactivity governs inactive status
#guard (mayPlaceInactive {monthsSinceLastUse := 19, writtenNoticeDays := 0, defaultNowOrWithin90Days := true} == true)

-- inactive 12 months with default (P02): P02 permits inactive status only on over-18-month non-use
#guard (mayPlaceInactive {monthsSinceLastUse := 12, defaultNowOrWithin90Days := true} == false)

end CaliforniaLaw.CIV.S1747_85
