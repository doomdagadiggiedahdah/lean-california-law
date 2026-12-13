/-!
# Civil Code § 1954.213

Status: **passed with doubts**

## The law

Stats. 2016, Ch. 623, Sec. 2 (SB 7, 2015-16 session). In force from 2018-01-01.

**P01** (a) A tenant may be charged a late fee for any water service bill not paid 25 days after mailing or other transmittal of the bill.

**P02** If the 25th day falls on a Saturday, Sunday, or holiday, the late fee shall not be imposed until the day after the first business day following the 25th day.

**P03** (b) (1) A late fee of up to seven dollars ($7) may be imposed if any amount of a water
service bill remains unpaid after the time described in subdivision (a).

**P04** A late fee of up to ten dollars ($10) may be imposed in each subsequent bill if any amount remains unpaid.

**P05** (2) The total late fee imposed in any 12-month period upon the amount of a bill that remains unpaid shall not exceed 10 percent of the unpaid amount, exclusive of the administrative fee imposed pursuant to paragraph (3) of subdivision (a) of Section 1954.205 and the late fee imposed pursuant to paragraph (1).

**P06** (3) If any partial payments are made, they shall be credited against the bill that has been outstanding the longest.

**P07** (c) Notwithstanding subdivision (c) of Section 1954.207, if the water bill remains unpaid for 180 days after the date upon which it is due or the amount of the unpaid water bill equals or exceeds two hundred dollars
($200), the landlord may terminate the tenancy in accordance with Section 1161 of the Code of Civil Procedure with the service of a three-day notice to perform the conditions or covenants or quit upon the tenant.

**P08** (d) Water service charges under this chapter shall not constitute rent.

**P09** (e) The water service to a dwelling unit shall not be shut off or otherwise interfered with by the landlord for any reason, including nonpayment of a bill.

**P10** Notwithstanding the foregoing, a landlord or its agent may shut off water service to a dwelling unit or the property, in order to make repairs, replacements of equipment, or perform other maintenance at the property.
-/

/-!
## Doubts

- P05 caps the total late fee at 10% of the unpaid amount 'exclusive of the administrative fee under 1954.205(a)(3) and the late fee imposed pursuant to paragraph (1)'. Paragraph (1) contains both the $7 first late fee (P03) and the $10 subsequent late fees (P04). The field lateFeesImposedIn12MonthsCents, though, excludes only 'the (b)(1) first late fee', which treats the $10 fees as outside paragraph (1). Also, unpaidAmountCents does not say whether the unpaid amount used for the 10% base includes or excludes the administrative fee and late fees already billed. Two careful readers would fill these fields differently, and the cap would come out differently. For example: Water charges of $60 are unpaid. A $7 first fee and then a $10 fee were billed, plus an administrative fee, and the landlord wants to add another $10 fee. One reader counts the $10 already billed toward the cap and enters an unpaid amount of $60 (cap $6, so no further fee). Another enters an unpaid amount that includes the admin fee and the prior late fees, which raises the cap. The field's own reading (only the $7 is excluded) conflicts with the text, which puts both the $7 and $10 fees under paragraph (1).
-/

/-!
## Choices made where the text is open

- P05: the cap says 10 percent of the unpaid amount "exclusive of ... the late fee imposed pursuant to paragraph (1)". I read the unpaid-amount base as excluding fees (as the header says), with all (b)(1) late fees counting toward the 10 percent total. The alternative is that (b)(1) fees sit outside the cap entirely.
- P05: the 10 percent cap is rounded down to whole cents; the text does not say how to round.
- P01/P02: I take the earliest day as day 25 itself ("not paid 25 days after mailing") and, on a weekend or holiday, 25 + days to first business day + 1. "Day 25" could instead mean the fee starts on day 26.
- P03: the late fee is zero when nothing is unpaid, even though "any amount" is unpaid is the trigger.
- P07: "180 days" is read as 180 or more days since due; either the 180-day test or the $200 test suffices.
- P06 (partial payments credited to the oldest bill) and P08 (not rent) are not modelled; P06 is already reflected in the header's unpaid amount.
- P09: the shutoff exception covers repairs, replacements and other maintenance; I do not model any notice or duration limits because the text has none.
- Whether "not paid 25 days after mailing" makes day 25 or day 26 the first day a late fee may be charged in the ordinary case (only the 25-26 range is tested).
- Whether "exclusive of ... the late fee imposed pursuant to paragraph (1)" takes the late fees out of the unpaid-amount base or out of the late fees counted against the 10 percent cap; tests follow the header (late fees excluded from the base, all late fees counted against the cap).
- How the 10 percent cap is rounded when the unpaid amount is not a multiple of 10 cents.
-/

/-!
## Points a checker marked as unclear or missing

- P05's 'exclusive of the administrative fee ... and the late fee imposed pursuant to paragraph (1)' is read as excluding these from the unpaid-amount base, and all (b)(1) late fees count toward the 10% cap; fair reading.
- P06 crediting of partial payments is pushed into the input (unpaidAmountCents is after crediting) rather than computed.
- 'not paid 25 days after' — the code gives the tenant all of day 25 (a fee from day 26). This is consistent with P03's 'unpaid after the time described in subdivision (a)'.
- 10% is rounded down to whole cents. The text gives no rounding rule.
- Partial-payment crediting (P06) and 'not rent' (P08) are not computed; they are pushed into the meaning of the input fields.
-/

namespace CaliforniaLaw.CIV.S1954_213

/-- Reason a landlord shuts off or interferes with water service to a dwelling unit (P09, P10). -/
inductive ShutoffReason where
  /-- Shut off because the tenant did not pay a water bill (P09). -/
  | nonpayment
  /-- Shut off in order to make repairs, replace equipment, or perform other maintenance at the property (P10). -/
  | repairsOrMaintenance
  /-- Any other reason (P09). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one tenant's water service bill (Civil Code 1954.213). -/
structure Case where
  /-- Days elapsed since the bill was mailed or otherwise transmitted to the tenant (P01). -/
  daysSinceTransmittal : Nat := 0
  /-- True if the 25th day after transmittal falls on a Saturday, Sunday, or holiday (P02). -/
  day25IsWeekendOrHoliday : Bool := false
  /-- Number of days from the 25th day to the first business day following it; only used when `day25IsWeekendOrHoliday` is true (P02). -/
  daysFromDay25ToFirstBusinessDay : Nat := 0
  /-- Amount of the water service charges still unpaid, in cents, after crediting partial payments to the longest-outstanding bill (P06). It EXCLUDES the administrative fee under Section 1954.205(a)(3) and EXCLUDES all late fees already billed. This is the base for the 10 percent cap (P05). -/
  unpaidAmountCents : Nat := 0
  /-- 1 if this is the first bill on which a late fee could be imposed for the unpaid amount; 2 or more if it is a subsequent bill on which an amount remains unpaid (P03, P04). -/
  overdueBillNumber : Nat := 1
  /-- Total of ALL late fees imposed so far in the current 12-month period on the unpaid amount, in cents, counting both the $7 first fee and any $10 subsequent fees (all fees under paragraph (b)(1)) and excluding the administrative fee under Section 1954.205(a)(3) (P03, P04, P05). -/
  lateFeesImposedIn12MonthsCents : Nat := 0
  /-- Days since the bill's due date (P07). -/
  daysSinceDue : Nat := 0
  /-- Total unpaid water bill amount in cents, for the $200 test (P07). -/
  totalUnpaidBillCents : Nat := 0
  /-- Reason for any water shutoff or interference by the landlord (P09, P10). -/
  shutoffReason : ShutoffReason := ShutoffReason.other
  deriving DecidableEq, Repr

/-- Earliest day, counted in days after transmittal of the bill, on which a late fee may be imposed (P01, P02). Does not cover fee amounts. -/
-- P01: "A tenant may be charged a late fee for any water service bill not paid 25 days
-- after mailing or other transmittal of the bill."
-- P02: "If the 25th day falls on a Saturday, Sunday, or holiday, the late fee shall not be
-- imposed until the day after the first business day following the 25th day."
-- Reading: the tenant has all of day 25 to pay (a fee needs the bill unpaid "after the
-- time described in subdivision (a)"), so normally the earliest day is 26; on a
-- weekend/holiday, the day after the first business day.
def earliestLateFeeDay (c : Case) : Nat :=
  if c.day25IsWeekendOrHoliday then 25 + c.daysFromDay25ToFirstBusinessDay + 1 else 26

-- P03: "A late fee of up to seven dollars ($7) may be imposed ..."
-- P04: "A late fee of up to ten dollars ($10) may be imposed in each subsequent bill ..."
def baseLateFeeCents (c : Case) : Nat :=
  if c.overdueBillNumber ≤ 1 then 700 else 1000

/-- Maximum late fee in cents that may be imposed on this bill now (P03, P04, P05), taking the 10 percent cap on the unpaid amount into account. Returns 0 if no late fee may yet be imposed. Does not cover the administrative fee. -/
-- P05: "The total late fee imposed in any 12-month period upon the amount of a bill that
-- remains unpaid shall not exceed 10 percent of the unpaid amount, exclusive of the
-- administrative fee ... and the late fee imposed pursuant to paragraph (1)."
-- Reading: cap = 10% (rounded down) of the unpaid base; all (b)(1) fees already imposed
-- count against it.
def maxLateFeeCents (c : Case) : Nat :=
  if decide (c.daysSinceTransmittal < earliestLateFeeDay c) || c.unpaidAmountCents == 0 then 0
  else Nat.min (baseLateFeeCents c) (c.unpaidAmountCents / 10 - c.lateFeesImposedIn12MonthsCents)

/-- True if the landlord may terminate the tenancy by a three-day notice to perform or quit because of the unpaid water bill (P07). Does not cover other grounds. -/
-- P07: "if the water bill remains unpaid for 180 days after the date upon which it is due
-- or the amount of the unpaid water bill equals or exceeds two hundred dollars ($200), the
-- landlord may terminate the tenancy ... with the service of a three-day notice"
-- Reading: 180 days counts when reached (>= 180); the bill must still be unpaid.
def mayTerminateWithThreeDayNotice (c : Case) : Bool :=
  (decide (c.daysSinceDue ≥ 180) && decide (c.totalUnpaidBillCents > 0))
    || decide (c.totalUnpaidBillCents ≥ 20000)

/-- True if the landlord may lawfully shut off or interfere with water service (P09, P10). -/
-- P09: "The water service to a dwelling unit shall not be shut off or otherwise interfered
-- with by the landlord for any reason, including nonpayment of a bill."
-- P10: "Notwithstanding the foregoing, a landlord or its agent may shut off water service
-- ... in order to make repairs, replacements of equipment, or perform other maintenance"
def mayShutOffWater (c : Case) : Bool :=
  match c.shutoffReason with
  | ShutoffReason.repairsOrMaintenance => true
  | ShutoffReason.nonpayment => false
  | ShutoffReason.other => false

#guard earliestLateFeeDay {} == 26
#guard earliestLateFeeDay { day25IsWeekendOrHoliday := true, daysFromDay25ToFirstBusinessDay := 2 } == 28
#guard earliestLateFeeDay { day25IsWeekendOrHoliday := true, daysFromDay25ToFirstBusinessDay := 1 } == 27
#guard maxLateFeeCents { daysSinceTransmittal := 24, unpaidAmountCents := 10000 } == 0
#guard maxLateFeeCents { daysSinceTransmittal := 25, unpaidAmountCents := 10000 } == 0
#guard maxLateFeeCents { daysSinceTransmittal := 26, unpaidAmountCents := 10000 } == 700
#guard maxLateFeeCents { daysSinceTransmittal := 60, unpaidAmountCents := 10000, overdueBillNumber := 2 } == 1000
#guard maxLateFeeCents { daysSinceTransmittal := 60, unpaidAmountCents := 10000, overdueBillNumber := 2, lateFeesImposedIn12MonthsCents := 700 } == 300
#guard maxLateFeeCents { daysSinceTransmittal := 60, unpaidAmountCents := 10000, overdueBillNumber := 2, lateFeesImposedIn12MonthsCents := 1000 } == 0
#guard maxLateFeeCents { daysSinceTransmittal := 60, unpaidAmountCents := 5000 } == 500
#guard maxLateFeeCents { daysSinceTransmittal := 60, unpaidAmountCents := 7000 } == 700
#guard maxLateFeeCents { daysSinceTransmittal := 60, unpaidAmountCents := 0 } == 0
#guard maxLateFeeCents { daysSinceTransmittal := 27, unpaidAmountCents := 10000, day25IsWeekendOrHoliday := true, daysFromDay25ToFirstBusinessDay := 2 } == 0
#guard maxLateFeeCents { daysSinceTransmittal := 28, unpaidAmountCents := 10000, day25IsWeekendOrHoliday := true, daysFromDay25ToFirstBusinessDay := 2 } == 700
#guard mayTerminateWithThreeDayNotice { daysSinceDue := 180, totalUnpaidBillCents := 100 } == true
#guard mayTerminateWithThreeDayNotice { daysSinceDue := 179, totalUnpaidBillCents := 100 } == false
#guard mayTerminateWithThreeDayNotice { daysSinceDue := 0, totalUnpaidBillCents := 20000 } == true
#guard mayTerminateWithThreeDayNotice { daysSinceDue := 0, totalUnpaidBillCents := 19999 } == false
#guard mayTerminateWithThreeDayNotice { daysSinceDue := 200, totalUnpaidBillCents := 0 } == false
#guard mayShutOffWater { shutoffReason := ShutoffReason.repairsOrMaintenance } == true
#guard mayShutOffWater { shutoffReason := ShutoffReason.nonpayment } == false
#guard mayShutOffWater { shutoffReason := ShutoffReason.other } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 25th day on weekend, first business day 2 days later (P02): first business day is day 27; not imposed until the day after, day 28
#guard (earliestLateFeeDay { day25IsWeekendOrHoliday := true, daysFromDay25ToFirstBusinessDay := 2 } == 28)

-- normal case earliest is 25 or 26 (P01): not paid 25 days after transmittal
#guard (decide (25 ≤ earliestLateFeeDay ({} : Case) ∧ earliestLateFeeDay ({} : Case) ≤ 26))

-- business-day offset ignored when day 25 is a business day (P01 P02): P02 applies only when day 25 is a weekend or holiday
#guard (earliestLateFeeDay { daysFromDay25ToFirstBusinessDay := 3 } == earliestLateFeeDay ({} : Case))

-- too early for any late fee (P01 P03): fee only after the time in (a)
#guard (maxLateFeeCents { daysSinceTransmittal := 10, unpaidAmountCents := 10000 } == 0)

-- weekend case, day 27, one day before allowed (P02): not until day 28
#guard (maxLateFeeCents { daysSinceTransmittal := 27, day25IsWeekendOrHoliday := true, daysFromDay25ToFirstBusinessDay := 2, unpaidAmountCents := 10000 } == 0)

-- weekend case, day 28 allowed (P02 P03): day after first business day; $7 first fee under 10% of $100
#guard (maxLateFeeCents { daysSinceTransmittal := 28, day25IsWeekendOrHoliday := true, daysFromDay25ToFirstBusinessDay := 2, unpaidAmountCents := 10000 } == 700)

-- first bill $100 unpaid (P03 P05): $7 cap; 10% is $10
#guard (maxLateFeeCents { daysSinceTransmittal := 40, unpaidAmountCents := 10000 } == 700)

-- first bill $70 unpaid, at cap (P03 P05): 10% of 7000 = 700 = $7
#guard (maxLateFeeCents { daysSinceTransmittal := 40, unpaidAmountCents := 7000 } == 700)

-- first bill $69.90 unpaid (P03 P05): 10% cap 699 below $7
#guard (maxLateFeeCents { daysSinceTransmittal := 40, unpaidAmountCents := 6990 } == 699)

-- first bill $70.10 unpaid (P03 P05): 10% is 701 but first fee max $7
#guard (maxLateFeeCents { daysSinceTransmittal := 40, unpaidAmountCents := 7010 } == 700)

-- second bill, $200 unpaid, $7 already (P04 P05): cap 2000-700=1300 above $10
#guard (maxLateFeeCents { daysSinceTransmittal := 40, overdueBillNumber := 2, unpaidAmountCents := 20000, lateFeesImposedIn12MonthsCents := 700 } == 1000)

-- second bill, $169.90 unpaid, $7 already (P04 P05): 1699-700=999 under $10
#guard (maxLateFeeCents { daysSinceTransmittal := 40, overdueBillNumber := 2, unpaidAmountCents := 16990, lateFeesImposedIn12MonthsCents := 700 } == 999)

-- second bill, $150 unpaid, $7 already (P04 P05): 1500-700=800
#guard (maxLateFeeCents { daysSinceTransmittal := 40, overdueBillNumber := 2, unpaidAmountCents := 15000, lateFeesImposedIn12MonthsCents := 700 } == 800)

-- third bill, cap used up (P04 P05): total already equals 10% of $100
#guard (maxLateFeeCents { daysSinceTransmittal := 40, overdueBillNumber := 3, unpaidAmountCents := 10000, lateFeesImposedIn12MonthsCents := 1000 } == 0)

-- nothing unpaid (P03): fee only if an amount remains unpaid
#guard (maxLateFeeCents { daysSinceTransmittal := 40, unpaidAmountCents := 0 } == 0)

-- unpaid 180 days (P07): unpaid for 180 days after due
#guard (mayTerminateWithThreeDayNotice { daysSinceDue := 180, totalUnpaidBillCents := 5000 } == true)

-- unpaid 179 days, under $200 (P07): neither condition
#guard (mayTerminateWithThreeDayNotice { daysSinceDue := 179, totalUnpaidBillCents := 5000 } == false)

-- unpaid exactly $200 (P07): equals or exceeds $200
#guard (mayTerminateWithThreeDayNotice { daysSinceDue := 10, totalUnpaidBillCents := 20000 } == true)

-- unpaid $199.99 (P07): under $200 and under 180 days
#guard (mayTerminateWithThreeDayNotice { daysSinceDue := 10, totalUnpaidBillCents := 19999 } == false)

-- shutoff for nonpayment (P09): not for any reason including nonpayment
#guard (mayShutOffWater { shutoffReason := .nonpayment } == false)

-- shutoff for other reason (P09): not for any reason
#guard (mayShutOffWater { shutoffReason := .other } == false)

-- shutoff for repairs (P10): repair exception
#guard (mayShutOffWater { shutoffReason := .repairsOrMaintenance } == true)

-- audit 1 case 0 (whole section): Both grounds in (c) need an unpaid bill. Here nothing is unpaid, so the bill does not 'remain unpaid' and $0 is under $200. Termination is therefore not allowed, and the claim is true.
#guard (!mayTerminateWithThreeDayNotice { daysSinceDue := 200, totalUnpaidBillCents := 0, unpaidAmountCents := 0 })

-- audit 1 case 1 (whole section): A fee may be charged only once the bill is still unpaid after the 25-day period. P02's weekend rule makes the fee start the day after the deadline business day, which shows the tenant has all of day 25 to pay. So on day 25 no fee may be charged yet, and the maximum is 0.
#guard (maxLateFeeCents { daysSinceTransmittal := 25, unpaidAmountCents := 10000 } == 0)

end CaliforniaLaw.CIV.S1954_213
