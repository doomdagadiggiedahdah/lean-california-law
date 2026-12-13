/-!
# Civil Code § 1748.82

Status: **passed**

## The law

Stats. 2023, Ch. 718, Sec. 3 (SB 644, 2023-24 session). In force from 2024-01-01.

**P01** (a) If a consumer cancels a reservation pursuant to Section 1748.81, the hosting platform, hotel, third-party booking service, or short-term rental shall issue a refund to a consumer of all amounts paid to the hosting platform, hotel, third-party booking service, or short-term rental to the original form of payment within 30 days of the cancellation of the reservation.

**P02** (b) The refund required by this section shall include a refund of all fees charged to the consumer for optional services.
-/

/-!
## Choices made where the text is open

- Cancellation under 1748.81 where nothing was paid: whether a refund deadline (30) or 0 should be reported is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- the P01 requirement that the refund go 'to the original form of payment' has no field or output, so the code can't detect a refund made to a different payment method.
-/

namespace CaliforniaLaw.CIV.S1748_82

/-- Facts about one cancelled reservation (CIV 1748.82). -/
structure Case where
  /-- The consumer cancelled the reservation pursuant to Section 1748.81 (P01). -/
  cancelledUnder1748_81 : Bool := false
  /-- Cents paid by the consumer to the hosting platform, hotel, third-party booking service, or short-term rental for the reservation, NOT counting fees for optional services (P01). -/
  amountPaidCents : Nat := 0
  /-- Cents of fees charged to the consumer for optional services, in addition to `amountPaidCents` (P02). -/
  optionalServiceFeesCents : Nat := 0
  deriving DecidableEq, Repr

/- P01: "shall issue a refund to a consumer of all amounts paid ... to the original form of payment"
   P02: "The refund required by this section shall include a refund of all fees charged to the consumer for optional services." -/
/-- Total cents that must be refunded to the original form of payment (P01, P02): all amounts paid plus all optional-service fees; 0 if the reservation was not cancelled under Section 1748.81. Does NOT cover the deadline. -/
def refundDueCents (c : Case) : Nat :=
  if c.cancelledUnder1748_81 then c.amountPaidCents + c.optionalServiceFeesCents else 0

/- P01: "within 30 days of the cancellation of the reservation." -/
/-- Number of days after the cancellation within which the refund must be issued (P01); 0 if no refund is required because the cancellation was not under Section 1748.81. -/
def refundDeadlineDays (c : Case) : Nat :=
  if c.cancelledUnder1748_81 then 30 else 0

#guard refundDueCents { cancelledUnder1748_81 := true, amountPaidCents := 10000, optionalServiceFeesCents := 500 } = 10500
#guard refundDueCents { cancelledUnder1748_81 := true, amountPaidCents := 10000 } = 10000
#guard refundDueCents { cancelledUnder1748_81 := true, optionalServiceFeesCents := 1 } = 1
#guard refundDueCents { cancelledUnder1748_81 := true } = 0
#guard refundDueCents { amountPaidCents := 10000, optionalServiceFeesCents := 500 } = 0
#guard refundDeadlineDays { cancelledUnder1748_81 := true } = 30
#guard refundDeadlineDays { } = 0
#guard refundDeadlineDays { cancelledUnder1748_81 := true, amountPaidCents := 5 } ≠ 31

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- cancelled, paid plus optional fees (P01 P02): all amounts paid plus optional-service fees
#guard (refundDueCents {cancelledUnder1748_81 := true, amountPaidCents := 10000, optionalServiceFeesCents := 2500} == 12500)

-- cancelled, no optional fees (P01): all amounts paid
#guard (refundDueCents {cancelledUnder1748_81 := true, amountPaidCents := 20000} == 20000)

-- cancelled, only optional fees (P02): refund includes optional-service fees
#guard (refundDueCents {cancelledUnder1748_81 := true, optionalServiceFeesCents := 1500} == 1500)

-- not cancelled under 1748.81 (P01): section only covers cancellations under 1748.81
#guard (refundDueCents {cancelledUnder1748_81 := false, amountPaidCents := 10000, optionalServiceFeesCents := 2500} == 0)

-- cancelled, nothing paid (P01): nothing paid
#guard (refundDueCents {cancelledUnder1748_81 := true} == 0)

-- cancelled, one cent each (P01 P02): 1+1
#guard (refundDueCents {cancelledUnder1748_81 := true, amountPaidCents := 1, optionalServiceFeesCents := 1} == 2)

-- large refund (P01 P02): 123456+7890
#guard (refundDueCents {cancelledUnder1748_81 := true, amountPaidCents := 123456, optionalServiceFeesCents := 7890} == 131346)

-- deadline when cancelled (P01): within 30 days
#guard (refundDeadlineDays {cancelledUnder1748_81 := true, amountPaidCents := 10000} == 30)

-- deadline when not cancelled (P01): no refund required
#guard (refundDeadlineDays {cancelledUnder1748_81 := false, amountPaidCents := 10000} == 0)

-- deadline with optional fees (P01 P02): within 30 days
#guard (refundDeadlineDays {cancelledUnder1748_81 := true, amountPaidCents := 5000, optionalServiceFeesCents := 1000} == 30)

-- not cancelled, only optional fees (P02): not cancelled under 1748.81
#guard (refundDueCents {optionalServiceFeesCents := 2000} == 0)

-- default deadline (P01): not cancelled under 1748.81
#guard (refundDeadlineDays {} == 0)

end CaliforniaLaw.CIV.S1748_82
