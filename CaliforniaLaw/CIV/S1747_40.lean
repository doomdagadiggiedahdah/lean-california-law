/-!
# Civil Code § 1747.40

Status: **passed**

## The law

Stats. 1971, Ch. 1019. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** If a card issuer fails to give a timely response to an inquiry of a cardholder concerning any debit or credit applicable to an obligation incurred through the use of a credit card, he shall not be entitled to interest, finance charges, service charges, or any other charges thereon, from the date of mailing of the inquiry to date of mailing of the response.
-/

/-!
## Choices made where the text is open

- P01: "timely response" is not defined anywhere in the section; the header gives one yes/no (responseWasTimely). A person must decide what time limit counts.
- P01: day count "from the date of mailing of the inquiry to date of mailing of the response": I use the plain difference of day numbers; counting both end days (difference plus one) is also possible.
- P01: if the response was mailed late, are charges barred only for that span (as I model) and allowed again after the response is mailed? I read it that way.
- P01: "thereon" is read as charges on the disputed debit or credit item only, not on the whole account.
- P01: when no response has been mailed, the end of the period is asOfDay (from the header); the section does not say what happens if none is ever mailed.
- Whether the number of days "from the date of mailing of the inquiry to date of mailing of the response" counts both end days (inclusive) or is the plain difference; exact day counts left out, only ranges tested.
- What "timely" means; the section does not define it (taken as a given yes/no).
-/

/-!
## Points a checker marked as unclear or missing

- 'From the date of mailing of the inquiry to date of mailing of the response' is counted as end minus start, with neither endpoint counted inclusively. An inclusive count would be one day more. The section does not settle this.
- If no response is ever mailed, the code counts up to asOfDay. That is a reasonable reading of an open-ended bar.
- 'Timely response' is not defined in this section. It is taken as the given Bool responseWasTimely.
- chargesBarredCents passes the user-supplied accrued amount through unchanged. Whether the charges lie on the inquired item and within the period is left to the caller.
-/

namespace CaliforniaLaw.CIV.S1747_40

/-- Facts about a cardholder's inquiry to a card issuer. Time is counted in whole days on a single day-number scale (any fixed day 0; only differences matter). Money in cents. -/
structure Case where
  /-- P01: the inquiry concerns a debit or credit applicable to an obligation incurred through use of a credit card. -/
  inquiryAboutCardDebitOrCredit : Bool := true
  /-- P01: the inquiry was made by the cardholder to the card issuer. -/
  inquiryByCardholder : Bool := true
  /-- P01: the issuer gave a timely response. The section does not define "timely"; this single yes/no is taken as given. False if no response has been given and a timely response is no longer possible or none was given. -/
  responseWasTimely : Bool := true
  /-- P01: day number on which the inquiry was mailed. -/
  inquiryMailedDay : Nat := 0
  /-- P01: day number on which the response was mailed; none if no response has been mailed. -/
  responseMailedDay : Option Nat := none
  /-- P01: the day number to count up to when no response has been mailed (for example today). Ignored if a response was mailed. -/
  asOfDay : Nat := 0
  /-- P01: total interest, finance charges, service charges and other charges on the disputed item that accrued from the inquiry mailing day to the response mailing day (or to asOfDay if none mailed), in cents, calculated as the issuer normally would. -/
  chargesAccruedInPeriodCents : Nat := 0
  deriving DecidableEq, Repr

-- Helper: the section bites when the inquiry is a covered one and the issuer did not respond timely.
def chargesBarredApplies (c : Case) : Bool :=
  c.inquiryAboutCardDebitOrCredit && c.inquiryByCardholder && !c.responseWasTimely

-- Helper: last day of the period: the response mailing day, or asOfDay if none mailed.
def periodEndDay (c : Case) : Nat :=
  match c.responseMailedDay with
  | some d => d
  | none => c.asOfDay

/-- Number of days in the period (from the day the inquiry was mailed to the day the response was mailed, or to asOfDay if none was mailed) during which the issuer may not charge interest, finance charges, service charges or other charges on the item. 0 if the section does not bar charges (response timely, or not a covered inquiry). Does NOT cover charges outside this period or the amount. -/
-- "If a card issuer fails to give a timely response to an inquiry of a cardholder concerning any
-- debit or credit applicable to an obligation incurred through the use of a credit card, he
-- shall not be entitled to interest, finance charges, service charges, or any other charges
-- thereon, from the date of mailing of the inquiry to date of mailing of the response."
-- Reading: days = end day minus mailing day (plain difference, not inclusive of both ends).
def daysChargesBarred (c : Case) : Nat :=
  if chargesBarredApplies c then periodEndDay c - c.inquiryMailedDay else 0

/-- Amount in cents of charges on the item the issuer is not entitled to for the barred period (the accrued-charges field when barred, else 0). Does NOT cover charges outside the period or any other remedy. -/
-- Same sentence: "he shall not be entitled to interest, finance charges, service charges, or any
-- other charges thereon".
def chargesBarredCents (c : Case) : Nat :=
  if chargesBarredApplies c then c.chargesAccruedInPeriodCents else 0

-- Tests
#guard daysChargesBarred ({ responseWasTimely := false, inquiryMailedDay := 10, responseMailedDay := some 40 } : Case) = 30
#guard daysChargesBarred ({ responseWasTimely := false, inquiryMailedDay := 10, responseMailedDay := some 10 } : Case) = 0
#guard daysChargesBarred ({ responseWasTimely := false, inquiryMailedDay := 10, responseMailedDay := some 11 } : Case) = 1
#guard daysChargesBarred ({ responseWasTimely := true, inquiryMailedDay := 10, responseMailedDay := some 40 } : Case) = 0
#guard daysChargesBarred ({ responseWasTimely := false, inquiryMailedDay := 10, asOfDay := 25 } : Case) = 15
#guard daysChargesBarred ({ responseWasTimely := false, inquiryMailedDay := 10, responseMailedDay := some 40, asOfDay := 99 } : Case) = 30
#guard daysChargesBarred ({ responseWasTimely := false, inquiryByCardholder := false, inquiryMailedDay := 10, responseMailedDay := some 40 } : Case) = 0
#guard daysChargesBarred ({ responseWasTimely := false, inquiryAboutCardDebitOrCredit := false, inquiryMailedDay := 10, responseMailedDay := some 40 } : Case) = 0
#guard daysChargesBarred ({ responseWasTimely := false, inquiryMailedDay := 50, asOfDay := 20 } : Case) = 0
#guard chargesBarredCents ({ responseWasTimely := false, chargesAccruedInPeriodCents := 1234 } : Case) = 1234
#guard chargesBarredCents ({ responseWasTimely := true, chargesAccruedInPeriodCents := 1234 } : Case) = 0
#guard chargesBarredCents ({ responseWasTimely := false, inquiryByCardholder := false, chargesAccruedInPeriodCents := 1234 } : Case) = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- timely response, no bar on charges (P01): bar only applies on failure to respond timely
#guard (chargesBarredCents {responseWasTimely := true, inquiryMailedDay := 10, responseMailedDay := some 40, chargesAccruedInPeriodCents := 500} == 0)

-- timely response, no days barred (P01): timely
#guard (daysChargesBarred {responseWasTimely := true, inquiryMailedDay := 10, responseMailedDay := some 40} == 0)

-- untimely response, charges barred (P01): not entitled to charges from inquiry to response
#guard (chargesBarredCents {responseWasTimely := false, inquiryMailedDay := 10, responseMailedDay := some 30, chargesAccruedInPeriodCents := 500} == 500)

-- untimely response, days in period 20 or 21 (P01): period from day 10 to day 30, inclusive or exclusive counting
#guard (decide (20 ≤ daysChargesBarred {responseWasTimely := false, inquiryMailedDay := 10, responseMailedDay := some 30} ∧ daysChargesBarred {responseWasTimely := false, inquiryMailedDay := 10, responseMailedDay := some 30} ≤ 21))

-- no response yet, counted to asOf (P01): period runs to asOf when no response mailed
#guard (decide (40 ≤ daysChargesBarred {responseWasTimely := false, inquiryMailedDay := 10, asOfDay := 50} ∧ daysChargesBarred {responseWasTimely := false, inquiryMailedDay := 10, asOfDay := 50} ≤ 41))

-- no response yet, charges barred (P01): not entitled to charges
#guard (chargesBarredCents {responseWasTimely := false, inquiryMailedDay := 10, asOfDay := 50, chargesAccruedInPeriodCents := 700} == 700)

-- not about card debit or credit, cents (P01): inquiry must concern debit/credit on credit card obligation
#guard (chargesBarredCents {inquiryAboutCardDebitOrCredit := false, responseWasTimely := false, inquiryMailedDay := 10, responseMailedDay := some 30, chargesAccruedInPeriodCents := 500} == 0)

-- not about card debit or credit, days (P01): not covered
#guard (daysChargesBarred {inquiryAboutCardDebitOrCredit := false, responseWasTimely := false, inquiryMailedDay := 10, responseMailedDay := some 30} == 0)

-- inquiry not by cardholder, cents (P01): inquiry must be of a cardholder
#guard (chargesBarredCents {inquiryByCardholder := false, responseWasTimely := false, inquiryMailedDay := 10, responseMailedDay := some 30, chargesAccruedInPeriodCents := 500} == 0)

-- inquiry not by cardholder, days (P01): not covered
#guard (daysChargesBarred {inquiryByCardholder := false, responseWasTimely := false, inquiryMailedDay := 10, responseMailedDay := some 30} == 0)

-- untimely, response mailed, asOf ignored (P01): period ends at response mailing
#guard (decide (20 ≤ daysChargesBarred {responseWasTimely := false, inquiryMailedDay := 10, responseMailedDay := some 30, asOfDay := 100} ∧ daysChargesBarred {responseWasTimely := false, inquiryMailedDay := 10, responseMailedDay := some 30, asOfDay := 100} ≤ 21))

-- timely, no response mailed (P01): no failure
#guard (daysChargesBarred {responseWasTimely := true, inquiryMailedDay := 10, asOfDay := 50} == 0)

-- untimely, large charges (P01): all charges in period barred
#guard (chargesBarredCents {responseWasTimely := false, inquiryMailedDay := 0, responseMailedDay := some 90, chargesAccruedInPeriodCents := 123456} == 123456)

end CaliforniaLaw.CIV.S1747_40
