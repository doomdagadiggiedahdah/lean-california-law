/-!
# Civil Code § 1720

Status: **passed**

## The law

Stats. 1971, Ch. 1019. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** (a) If an obligee fails to give a timely response to an inquiry of an obligor concerning any debit or credit applicable to an obligation, he shall not be entitled to interest, financing charges, service charges, or any other similar charges thereon, from the date of mailing of the inquiry to the date of mailing of the response.

**P02** (b) For the purpose of subdivision (a):

**P03** (1) An “inquiry” is a writing which is posted by certified mail to the address of the obligee to which payments are normally tendered, unless another address is
specifically indicated on the statement for such purpose, then to such address.

**P04** (2) A “response” is a writing which is responsive to an inquiry and mailed to the last known address of the obligor.

**P05** (3) A response is “timely” if it is mailed within 60 days from the date on which the inquiry was mailed.

**P06** (c) This section shall only apply to an obligation created pursuant to a retail installment account as defined by Section 1802.7.
-/

/-!
## Choices made where the text is open

- If no valid response has been mailed yet and asOfDay is within 60 days of the inquiry, I return 0 (no failure yet). Is that right, or should charges be barred from the start?
- "Within 60 days from the date on which the inquiry was mailed": I count day 60 as timely (response day minus inquiry day <= 60). Confirm.
- A response that is not responsive or not mailed to the last known address is treated as no response at all.
- The header has no field saying the inquiry was a "writing"; I assume it was.
- The header has no field for the case where the response is mailed before the inquiry; I treat it as timely (0 days).
- Exact count of barred days when the response is late: whether the inquiry day and response day are both counted (inclusive) or only the difference is used. Only differences and lower bounds are tested.
- No valid response and asOfDay exactly 60 days or fewer after the inquiry: whether any days are barred yet (tested only clearly below 60 days).
- Response mailed before the inquiry day, or asOfDay before the inquiry day.
-/

/-!
## Points a checker marked as unclear or missing

- 'within 60 days' is treated as inclusive of day 60, and the barred period is counted as responseDay minus inquiryDay. Both are fair conventions.
- with no valid response, the bar is counted to asOfDay, and only once more than 60 days have elapsed. This is a fair reading of an open-ended forfeiture.
-/

namespace CaliforniaLaw.CIV.S1720

/-- An inquiry by an obligor about an obligation (CIV 1720). All days are day numbers on one common calendar count. -/
structure Case where
  /-- P06: the obligation was created under a retail installment account (Section 1802.7). -/
  isRetailInstallmentAccount : Bool := false
  /-- P03: the inquiry was a writing posted by certified mail. -/
  inquiryByCertifiedMail : Bool := false
  /-- P03: the inquiry was addressed to the obligee's payment address (or the other address specifically indicated on the statement for this purpose). -/
  inquiryToProperAddress : Bool := false
  /-- P01: the inquiry concerned a debit or credit applicable to the obligation. -/
  inquiryConcernsDebitOrCredit : Bool := false
  /-- P01, P05: day number on which the inquiry was mailed. -/
  inquiryMailedDay : Nat := 0
  /-- P04: day number on which a response was mailed, if any. -/
  responseMailedDay : Option Nat := none
  /-- P04: the response is a writing responsive to the inquiry. -/
  responseIsResponsive : Bool := false
  /-- P04: the response was mailed to the obligor's last known address. -/
  responseToLastKnownAddress : Bool := false
  /-- Day number of the date being asked about (used only if no valid response has been mailed yet). -/
  asOfDay : Nat := 0
  deriving DecidableEq, Repr

/-- Number of days, counted from the inquiry mailing day to the response mailing day (or to asOfDay if no valid response yet), for which the obligee is not entitled to interest, financing, service or similar charges (P01). 0 if the section does not apply or the response was timely (mailed within 60 days of the inquiry). Does not cover the dollar amount of charges. -/
-- P01: "If an obligee fails to give a timely response to an inquiry of an obligor concerning any debit or credit applicable to an obligation, he shall not be entitled to interest, financing charges, service charges, or any other similar charges thereon, from the date of mailing of the inquiry to the date of mailing of the response."
-- P03: "An 'inquiry' is a writing which is posted by certified mail to the address of the obligee to which payments are normally tendered ..."
-- P04: "A 'response' is a writing which is responsive to an inquiry and mailed to the last known address of the obligor."
-- P05: "A response is 'timely' if it is mailed within 60 days from the date on which the inquiry was mailed."
-- P06: "This section shall only apply to an obligation created pursuant to a retail installment account ..."
-- Plain reading: with no valid response, the failure only exists once more than 60 days have passed
-- since the inquiry; then the bar runs from the inquiry to asOfDay.
def daysChargesBarred (c : Case) : Nat :=
  let inquiryOk := c.inquiryByCertifiedMail && c.inquiryToProperAddress && c.inquiryConcernsDebitOrCredit
  let validResponse : Option Nat :=
    if c.responseIsResponsive && c.responseToLastKnownAddress then c.responseMailedDay else none
  let endDay : Nat := match validResponse with
    | some r => r
    | none => c.asOfDay
  let elapsed := endDay - c.inquiryMailedDay
  if c.isRetailInstallmentAccount && inquiryOk then
    (if elapsed ≤ 60 then 0 else elapsed)
  else 0

def tBase : Case :=
  { isRetailInstallmentAccount := true, inquiryByCertifiedMail := true, inquiryToProperAddress := true,
    inquiryConcernsDebitOrCredit := true, inquiryMailedDay := 10, responseMailedDay := some 70,
    responseIsResponsive := true, responseToLastKnownAddress := true, asOfDay := 0 }

-- response exactly 60 days after: timely
#guard daysChargesBarred tBase = 0
-- one day over 60: late, barred from inquiry to response
#guard daysChargesBarred { tBase with responseMailedDay := some 71 } = 61
-- one under
#guard daysChargesBarred { tBase with responseMailedDay := some 69 } = 0
-- no response yet, exactly 60 days
#guard daysChargesBarred { tBase with responseMailedDay := none, asOfDay := 70 } = 0
-- no response yet, 61 days
#guard daysChargesBarred { tBase with responseMailedDay := none, asOfDay := 71 } = 61
-- not a retail installment account
#guard daysChargesBarred { tBase with responseMailedDay := some 100, isRetailInstallmentAccount := false } = 0
-- inquiry not certified mail
#guard daysChargesBarred { tBase with responseMailedDay := some 100, inquiryByCertifiedMail := false } = 0
-- late response not responsive: counts as no response
#guard daysChargesBarred { tBase with responseMailedDay := some 100, responseIsResponsive := false, asOfDay := 200 } = 190
-- late response to wrong address: counts as no response
#guard daysChargesBarred { tBase with responseMailedDay := some 20, responseToLastKnownAddress := false, asOfDay := 40 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- response exactly 60 days after inquiry (P01 P05): mailed within 60 days, timely, no bar
#guard (daysChargesBarred {isRetailInstallmentAccount := true, inquiryByCertifiedMail := true, inquiryToProperAddress := true, inquiryConcernsDebitOrCredit := true, inquiryMailedDay := 100, responseMailedDay := some 160, responseIsResponsive := true, responseToLastKnownAddress := true, asOfDay := 300} == 0)

-- response 59 days after inquiry (P01 P05): timely
#guard (daysChargesBarred {isRetailInstallmentAccount := true, inquiryByCertifiedMail := true, inquiryToProperAddress := true, inquiryConcernsDebitOrCredit := true, inquiryMailedDay := 100, responseMailedDay := some 159, responseIsResponsive := true, responseToLastKnownAddress := true, asOfDay := 300} == 0)

-- response 61 days after inquiry (P01 P05): late response bars charges from inquiry to response
#guard (daysChargesBarred {isRetailInstallmentAccount := true, inquiryByCertifiedMail := true, inquiryToProperAddress := true, inquiryConcernsDebitOrCredit := true, inquiryMailedDay := 100, responseMailedDay := some 161, responseIsResponsive := true, responseToLastKnownAddress := true, asOfDay := 300} > 0)

-- late response at least 61 days barred (P01): period runs from inquiry mailing date to response mailing date, 61 days apart
#guard (daysChargesBarred {isRetailInstallmentAccount := true, inquiryByCertifiedMail := true, inquiryToProperAddress := true, inquiryConcernsDebitOrCredit := true, inquiryMailedDay := 100, responseMailedDay := some 161, responseIsResponsive := true, responseToLastKnownAddress := true, asOfDay := 300} >= 61)

-- later response bars more days, difference exact (P01): response 39 days later extends bar by 39 days
#guard (daysChargesBarred {isRetailInstallmentAccount := true, inquiryByCertifiedMail := true, inquiryToProperAddress := true, inquiryConcernsDebitOrCredit := true, inquiryMailedDay := 100, responseMailedDay := some 200, responseIsResponsive := true, responseToLastKnownAddress := true, asOfDay := 300} - daysChargesBarred {isRetailInstallmentAccount := true, inquiryByCertifiedMail := true, inquiryToProperAddress := true, inquiryConcernsDebitOrCredit := true, inquiryMailedDay := 100, responseMailedDay := some 161, responseIsResponsive := true, responseToLastKnownAddress := true, asOfDay := 300} == 39)

-- not a retail installment account (P06): section applies only to retail installment accounts
#guard (daysChargesBarred {isRetailInstallmentAccount := false, inquiryByCertifiedMail := true, inquiryToProperAddress := true, inquiryConcernsDebitOrCredit := true, inquiryMailedDay := 100, responseMailedDay := some 200, responseIsResponsive := true, responseToLastKnownAddress := true, asOfDay := 300} == 0)

-- inquiry not by certified mail (P03): not an inquiry as defined
#guard (daysChargesBarred {isRetailInstallmentAccount := true, inquiryByCertifiedMail := false, inquiryToProperAddress := true, inquiryConcernsDebitOrCredit := true, inquiryMailedDay := 100, responseMailedDay := some 200, responseIsResponsive := true, responseToLastKnownAddress := true, asOfDay := 300} == 0)

-- inquiry to wrong address (P03): not an inquiry as defined
#guard (daysChargesBarred {isRetailInstallmentAccount := true, inquiryByCertifiedMail := true, inquiryToProperAddress := false, inquiryConcernsDebitOrCredit := true, inquiryMailedDay := 100, responseMailedDay := some 200, responseIsResponsive := true, responseToLastKnownAddress := true, asOfDay := 300} == 0)

-- inquiry not about a debit or credit (P01): P01 covers inquiries about debits or credits only
#guard (daysChargesBarred {isRetailInstallmentAccount := true, inquiryByCertifiedMail := true, inquiryToProperAddress := true, inquiryConcernsDebitOrCredit := false, inquiryMailedDay := 100, responseMailedDay := some 200, responseIsResponsive := true, responseToLastKnownAddress := true, asOfDay := 300} == 0)

-- no response, 200 days elapsed (P01 P05): no timely response; charges barred
#guard (daysChargesBarred {isRetailInstallmentAccount := true, inquiryByCertifiedMail := true, inquiryToProperAddress := true, inquiryConcernsDebitOrCredit := true, inquiryMailedDay := 100, responseMailedDay := none, responseIsResponsive := false, responseToLastKnownAddress := false, asOfDay := 300} > 0)

-- no response, bar grows with date (P01): 50 more days without response
#guard (daysChargesBarred {isRetailInstallmentAccount := true, inquiryByCertifiedMail := true, inquiryToProperAddress := true, inquiryConcernsDebitOrCredit := true, inquiryMailedDay := 100, responseMailedDay := none, asOfDay := 300} - daysChargesBarred {isRetailInstallmentAccount := true, inquiryByCertifiedMail := true, inquiryToProperAddress := true, inquiryConcernsDebitOrCredit := true, inquiryMailedDay := 100, responseMailedDay := none, asOfDay := 250} == 50)

-- no response yet, only 50 days elapsed (P01 P05): 60 days not yet passed, no failure to respond timely
#guard (daysChargesBarred {isRetailInstallmentAccount := true, inquiryByCertifiedMail := true, inquiryToProperAddress := true, inquiryConcernsDebitOrCredit := true, inquiryMailedDay := 100, responseMailedDay := none, asOfDay := 150} == 0)

-- non-responsive writing counts as no response (P04): a writing that is not responsive is not a response
#guard (daysChargesBarred {isRetailInstallmentAccount := true, inquiryByCertifiedMail := true, inquiryToProperAddress := true, inquiryConcernsDebitOrCredit := true, inquiryMailedDay := 100, responseMailedDay := some 150, responseIsResponsive := false, responseToLastKnownAddress := true, asOfDay := 300} == daysChargesBarred {isRetailInstallmentAccount := true, inquiryByCertifiedMail := true, inquiryToProperAddress := true, inquiryConcernsDebitOrCredit := true, inquiryMailedDay := 100, responseMailedDay := none, asOfDay := 300})

-- non-responsive writing gives a bar (P04 P01): no valid response by day 300
#guard (daysChargesBarred {isRetailInstallmentAccount := true, inquiryByCertifiedMail := true, inquiryToProperAddress := true, inquiryConcernsDebitOrCredit := true, inquiryMailedDay := 100, responseMailedDay := some 150, responseIsResponsive := false, responseToLastKnownAddress := true, asOfDay := 300} > 0)

-- response to wrong address counts as no response (P04): response must go to last known address of obligor
#guard (daysChargesBarred {isRetailInstallmentAccount := true, inquiryByCertifiedMail := true, inquiryToProperAddress := true, inquiryConcernsDebitOrCredit := true, inquiryMailedDay := 100, responseMailedDay := some 150, responseIsResponsive := true, responseToLastKnownAddress := false, asOfDay := 300} == daysChargesBarred {isRetailInstallmentAccount := true, inquiryByCertifiedMail := true, inquiryToProperAddress := true, inquiryConcernsDebitOrCredit := true, inquiryMailedDay := 100, responseMailedDay := none, asOfDay := 300})

-- inquiry day 0, response day 60 (P05): within 60 days
#guard (daysChargesBarred {isRetailInstallmentAccount := true, inquiryByCertifiedMail := true, inquiryToProperAddress := true, inquiryConcernsDebitOrCredit := true, inquiryMailedDay := 0, responseMailedDay := some 60, responseIsResponsive := true, responseToLastKnownAddress := true, asOfDay := 300} == 0)

-- inquiry day 0, response day 61 (P05): over 60 days
#guard (daysChargesBarred {isRetailInstallmentAccount := true, inquiryByCertifiedMail := true, inquiryToProperAddress := true, inquiryConcernsDebitOrCredit := true, inquiryMailedDay := 0, responseMailedDay := some 61, responseIsResponsive := true, responseToLastKnownAddress := true, asOfDay := 300} > 0)

end CaliforniaLaw.CIV.S1720
