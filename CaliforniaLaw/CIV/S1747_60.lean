/-!
# Civil Code § 1747.60

Status: **passed**

## The law

Stats. 1971, Ch. 1019. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** (a) Every retailer shall correct any billing error made by the retailer within 60 days from the date on which an inquiry concerning a billing error was mailed.

**P02** (b) Any retailer who fails to correct a billing error made by the retailer within the period prescribed by subdivision (a) shall be liable to the cardholder in the amount by which the outstanding balance of the cardholder’s account is greater than the correct balance, and any interest, finance charges, service charges, or other charges on the obligation giving rise to the billing error.

**P03** (c) Any cardholder who is injured by a willful violation of this section may bring an action for the recovery of damages.

**P04** Judgment may be entered for three times the amount at which actual damages are assessed.

**P05** The cardholder shall be entitled to recover reasonable attorney’s fees and costs incurred in the action.

**P06** (d) As used in this section, an “inquiry” is a writing which is posted by mail to the address of the retailer, unless another address is specifically indicated by the retailer for the purpose of mailing inquiries with respect to billing errors, then to such address.
-/

/-!
## Choices made where the text is open

- P02 "the amount by which the outstanding balance ... is greater than the correct balance, and any interest, finance charges...": I add the excess balance and the charges. If the balance is not greater than the correct balance the excess is 0 (charges still count).
- P04 "Judgment may be entered for three times": I treat three times actual damages as a ceiling (discretionary), returned as the maximum.
- Whether P02 liability and P03-P04 damages overlap (double recovery) is not decided by the text.
- Whether the 60 days counts the mailing date as day 0 is not stated; I take "days to correct" 60 or less as timely.
- A willful violation requires a violation (uncorrected after 60 days from a proper inquiry); "willful" is a header fact.
- Whether "within 60 days" counts the mailing day itself, i.e. exactly how a day count of 60 vs 61 maps to the deadline depends on the counting convention (answers assume day count as given in the header).
-/

namespace CaliforniaLaw.CIV.S1747_60

/-- Facts about one billing-error inquiry to a retailer (CIV 1747.60). -/
structure Case where
  /-- There really was a billing error made by the retailer (P01). -/
  isBillingErrorByRetailer : Bool := true
  /-- The inquiry was a writing (P06). -/
  inquiryInWriting : Bool := true
  /-- The inquiry was posted by mail to the address the retailer specifically indicated for billing-error inquiries, or, if none was indicated, to the retailer's address (P06). -/
  mailedToProperAddress : Bool := true
  /-- Days from the date the inquiry was mailed until the retailer corrected the error. None if never corrected (P01). -/
  daysToCorrect : Option Nat := none
  /-- Outstanding balance of the cardholder's account, in cents (P02). -/
  outstandingBalanceCents : Nat := 0
  /-- Correct balance of the account, in cents (P02). -/
  correctBalanceCents : Nat := 0
  /-- Interest, finance, service or other charges on the obligation giving rise to the billing error, in cents (P02). -/
  chargesOnObligationCents : Nat := 0
  /-- The retailer's violation was willful (P03). -/
  willful : Bool := false
  /-- The cardholder was injured by the violation (P03). -/
  cardholderInjured : Bool := true
  /-- Actual damages assessed, in cents (P04). -/
  actualDamagesCents : Nat := 0
  deriving DecidableEq, Repr

/--Amount in cents the retailer owes the cardholder under P02: the excess of the outstanding balance over the correct balance plus charges on the obligation, if the retailer did not correct the error within 60 days of the inquiry's mailing (or never) and the inquiry was a properly mailed writing; else 0. Does NOT cover willful-violation damages, attorney's fees or costs. -/
-- "Any retailer who fails to correct a billing error made by the retailer within the period prescribed by
-- subdivision (a) shall be liable to the cardholder in the amount by which the outstanding balance of the
-- cardholder's account is greater than the correct balance, and any interest, finance charges, service charges, or other charges"
-- Reading: "and" adds the two amounts together; correction on day 60 is timely, day 61 is late.
def retailerLiabilityCents (c : Case) : Nat :=
  let late : Bool := (c.daysToCorrect.map (fun d => decide (d > 60))).getD true
  if c.isBillingErrorByRetailer && c.inquiryInWriting && c.mailedToProperAddress && late then
    (c.outstandingBalanceCents - c.correctBalanceCents) + c.chargesOnObligationCents
  else
    0

/--Highest damages in cents a court may enter under P03-P04: three times actual damages if the cardholder was injured by a willful violation of this section (a violation requires an uncorrected error after 60 days from a proper inquiry); otherwise 0. Does NOT include attorney's fees or costs. -/
-- "Any cardholder who is injured by a willful violation of this section may bring an action for the recovery of damages.
-- Judgment may be entered for three times the amount at which actual damages are assessed."
def maxJudgmentDamagesCents (c : Case) : Nat :=
  let late : Bool := (c.daysToCorrect.map (fun d => decide (d > 60))).getD true
  if c.isBillingErrorByRetailer && c.inquiryInWriting && c.mailedToProperAddress && late &&
      c.willful && c.cardholderInjured then
    3 * c.actualDamagesCents
  else
    0

#guard retailerLiabilityCents { outstandingBalanceCents := 10000, correctBalanceCents := 8000, chargesOnObligationCents := 500 } == 2500
#guard retailerLiabilityCents { outstandingBalanceCents := 10000, correctBalanceCents := 8000, chargesOnObligationCents := 500, daysToCorrect := some 60 } == 0
#guard retailerLiabilityCents { outstandingBalanceCents := 10000, correctBalanceCents := 8000, chargesOnObligationCents := 500, daysToCorrect := some 61 } == 2500
#guard retailerLiabilityCents { outstandingBalanceCents := 10000, correctBalanceCents := 8000, daysToCorrect := some 59 } == 0
#guard retailerLiabilityCents { outstandingBalanceCents := 10000, correctBalanceCents := 8000, inquiryInWriting := false } == 0
#guard retailerLiabilityCents { outstandingBalanceCents := 10000, correctBalanceCents := 8000, mailedToProperAddress := false } == 0
#guard retailerLiabilityCents { outstandingBalanceCents := 7000, correctBalanceCents := 8000, chargesOnObligationCents := 500 } == 500
#guard retailerLiabilityCents { outstandingBalanceCents := 10000, correctBalanceCents := 8000, isBillingErrorByRetailer := false } == 0
#guard maxJudgmentDamagesCents { willful := true, actualDamagesCents := 1000 } == 3000
#guard maxJudgmentDamagesCents { actualDamagesCents := 1000 } == 0
#guard maxJudgmentDamagesCents { willful := true, actualDamagesCents := 1000, daysToCorrect := some 60 } == 0
#guard maxJudgmentDamagesCents { willful := true, actualDamagesCents := 1000, daysToCorrect := some 61 } == 3000
#guard maxJudgmentDamagesCents { willful := true, actualDamagesCents := 1000, cardholderInjured := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- corrected on day 60 (P01 P02): corrected within 60 days
#guard (retailerLiabilityCents {daysToCorrect := some 60, outstandingBalanceCents := 50000, correctBalanceCents := 30000, chargesOnObligationCents := 1500} == 0)

-- corrected on day 59 (P01 P02): within 60 days
#guard (retailerLiabilityCents {daysToCorrect := some 59, outstandingBalanceCents := 50000, correctBalanceCents := 30000, chargesOnObligationCents := 1500} == 0)

-- corrected on day 61 (P01 P02): late: 50000-30000 + 1500
#guard (retailerLiabilityCents {daysToCorrect := some 61, outstandingBalanceCents := 50000, correctBalanceCents := 30000, chargesOnObligationCents := 1500} == 21500)

-- never corrected (P02): 5000 excess + 250 charges
#guard (retailerLiabilityCents {daysToCorrect := none, outstandingBalanceCents := 80000, correctBalanceCents := 75000, chargesOnObligationCents := 250} == 5250)

-- never corrected no charges (P02): excess only
#guard (retailerLiabilityCents {daysToCorrect := none, outstandingBalanceCents := 12345, correctBalanceCents := 10000} == 2345)

-- inquiry not in writing (P06): no inquiry without a writing
#guard (retailerLiabilityCents {inquiryInWriting := false, daysToCorrect := none, outstandingBalanceCents := 50000, correctBalanceCents := 30000, chargesOnObligationCents := 1500} == 0)

-- wrong address (P06): not a proper inquiry
#guard (retailerLiabilityCents {mailedToProperAddress := false, daysToCorrect := none, outstandingBalanceCents := 50000, correctBalanceCents := 30000, chargesOnObligationCents := 1500} == 0)

-- no billing error by retailer (P01): duty concerns billing errors made by retailer
#guard (retailerLiabilityCents {isBillingErrorByRetailer := false, daysToCorrect := none, outstandingBalanceCents := 50000, correctBalanceCents := 30000, chargesOnObligationCents := 1500} == 0)

-- willful, injured, never corrected (P03 P04): three times actual damages
#guard (maxJudgmentDamagesCents {willful := true, daysToCorrect := none, actualDamagesCents := 10000} == 30000)

-- willful, day 61 (P01 P03 P04): 3 * 4321 = 12963
#guard (maxJudgmentDamagesCents {willful := true, daysToCorrect := some 61, actualDamagesCents := 4321} == 12963)

-- willful, corrected day 60 (P01 P03): no violation
#guard (maxJudgmentDamagesCents {willful := true, daysToCorrect := some 60, actualDamagesCents := 10000} == 0)

-- not willful (P03): treble damages only for willful violations
#guard (maxJudgmentDamagesCents {willful := false, daysToCorrect := none, actualDamagesCents := 10000} == 0)

-- willful but not injured (P03): must be injured
#guard (maxJudgmentDamagesCents {willful := true, cardholderInjured := false, daysToCorrect := none, actualDamagesCents := 10000} == 0)

-- willful but improper inquiry (P03 P06): no violation without inquiry
#guard (maxJudgmentDamagesCents {willful := true, inquiryInWriting := false, daysToCorrect := none, actualDamagesCents := 10000} == 0)

-- willful no billing error (P01 P03): no violation
#guard (maxJudgmentDamagesCents {willful := true, isBillingErrorByRetailer := false, daysToCorrect := none, actualDamagesCents := 10000} == 0)

end CaliforniaLaw.CIV.S1747_60
