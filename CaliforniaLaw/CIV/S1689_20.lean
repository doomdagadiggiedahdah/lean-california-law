/-!
# Civil Code § 1689.20

Status: **passed**

## The law

Stats. 2025, Ch. 348, Sec. 5 (AB 1327, 2025-26 session). In force from 2026-01-01.

**P01** (a) (1) In addition to any other right to revoke an offer, the buyer has the right to cancel a seminar sales solicitation contract or offer until midnight of the third business day, or until midnight of the fifth business day if the buyer is a senior citizen, after the day on which the buyer signs an agreement or offer to purchase which complies with Section 1689.21.

**P02** (2) The five-day right to cancel added by the act that amended paragraph (1) shall apply to contracts entered into, or offers to purchase conveyed, on or after January 1, 2021.

**P03** (b) Cancellation occurs when the buyer gives written notice of cancellation to the seller at the address or email address specified in the
agreement or offer.

**P04** (c) Notice of cancellation, if given by mail, is effective when deposited in the mail properly addressed with postage prepaid.

**P05** (d) Notice of cancellation given by the buyer need not take the particular form as provided with the contract or offer to purchase and, however expressed, is effective if it indicates the intention of the buyer not to be bound by the seminar sales solicitation contract or offer.
-/

/-!
## Choices made where the text is open

- If the agreement does not comply with Section 1689.21, the cancellation period is counted from a compliant signing that never happened. I treated the time limit as not applying (notice is never late); a person should confirm.
- A mailed notice that is not properly addressed or lacks prepaid postage: P04 only says when proper mailing is effective. I treated such a notice as not effective.
- P02 applies the five-day right to contracts on or after 2021-01-01, though this version is in force from 2026-01-01. I applied the 2021-01-01 date as written.
- Business-day counting (which days are business days) is left to the caller through `noticeBusinessDaysAfterSigning`; day 0 is the signing day and the third business day after it is 3.
- Email notice is treated as "written" via the `noticeIsWritten` fact; the header does not say whether email counts as written notice.
- Whether cancellation is effective (and what the window is) when the agreement does not comply with Section 1689.21: P01 runs the window from signing a complying agreement, but the section does not say what happens when it does not comply.
- Whether mailed notice that was not properly addressed or postage prepaid is ever effective (e.g., on receipt): P04 only says when properly mailed notice becomes effective.
-/

/-!
## Points a checker marked as unclear or missing

- If the agreement does not comply with 1689.21, the code treats the window as never starting, so timing is no bar. The section does not say what happens then. This is a chosen reading, not a requirement of the text.
- A mailed notice that is not properly addressed or not prepaid is treated as ineffective. P04 only says when a proper mailing takes effect. An improper mailing that actually reached the seller in time might still be 'given' under P03.
- Actual receipt of a mailed notice is not modeled. Neither is the time of day (midnight) within a business day.
-/

namespace CaliforniaLaw.CIV.S1689_20

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one seminar sales solicitation contract or offer and the buyer's attempt to cancel it. -/
structure Case where
  /-- The buyer is a senior citizen (P01). -/
  buyerIsSenior : Bool := false
  /-- Date the contract was entered into or the offer to purchase conveyed (P02: five-day right applies only on or after 2021-01-01). -/
  contractDate : Date := {}
  /-- The agreement or offer signed by the buyer complies with Section 1689.21 (one yes/no; decided under that section) (P01). -/
  agreementComplies : Bool := true
  /-- Business days after the day the buyer signed on which the buyer gave the notice (0 = same day as signing); for mailed notice, the day it was deposited (P01, P04). -/
  noticeBusinessDaysAfterSigning : Nat := 0
  /-- The notice was in writing (P03). -/
  noticeIsWritten : Bool := true
  /-- The notice was sent to the address or email address specified in the agreement or offer (P03). -/
  sentToSpecifiedAddress : Bool := true
  /-- The notice was given by mail (P04). -/
  sentByMail : Bool := false
  /-- If mailed, it was deposited properly addressed with postage prepaid (P04). -/
  mailedProperlyAddressedPrepaid : Bool := true
  /-- The notice, however worded or formatted, indicates the buyer's intention not to be bound (P05). -/
  indicatesIntentNotToBeBound : Bool := true
  deriving DecidableEq, Repr

/- P02: "...shall apply to contracts entered into, or offers to purchase conveyed, on or after January 1, 2021." -/
def onOrAfter2021 (d : Date) : Bool :=
  d.year > 2021 || (d.year == 2021 && (d.month > 1 || (d.month == 1 && d.day >= 1)))

/-- Number of business days after the day of signing, through midnight of which the buyer may cancel under P01/P02 (3, or 5 for a senior citizen on a contract dated on or after 2021-01-01). Does NOT cover the case where the agreement fails Section 1689.21. -/
/- P01: "until midnight of the third business day, or until midnight of the fifth business day if the buyer is a senior citizen, after the day on which the buyer signs ..."
   P02: the five-day right applies to contracts on or after January 1, 2021. -/
def cancelWindowBusinessDays (c : Case) : Nat :=
  if c.buyerIsSenior && onOrAfter2021 c.contractDate then 5 else 3

/-- Whether the buyer's notice effectively cancels the contract or offer (P01, P03-P05): timely within the window, written, properly addressed, mailing effective on deposit, and showing intent not to be bound. Does NOT cover refunds or consequences of cancellation. -/
/- P01: right to cancel "until midnight of the third business day ... after the day on which the buyer signs an agreement or offer to purchase which complies with Section 1689.21."
   P03: "Cancellation occurs when the buyer gives written notice of cancellation to the seller at the address or email address specified".
   P04: "Notice of cancellation, if given by mail, is effective when deposited in the mail properly addressed with postage prepaid."
   P05: "...however expressed, is effective if it indicates the intention of the buyer not to be bound".
   Assumption: if the agreement does not comply with 1689.21 the window never starts, so timing is not a bar (see the open points above).
   Assumption: a mailed notice not properly addressed/prepaid is not effective. -/
def cancellationEffective (c : Case) : Bool :=
  (!c.agreementComplies || c.noticeBusinessDaysAfterSigning <= cancelWindowBusinessDays c)
  && c.noticeIsWritten
  && c.sentToSpecifiedAddress
  && (!c.sentByMail || c.mailedProperlyAddressedPrepaid)
  && c.indicatesIntentNotToBeBound

#guard cancelWindowBusinessDays {} == 3
#guard cancelWindowBusinessDays { buyerIsSenior := true } == 3
#guard cancelWindowBusinessDays { buyerIsSenior := true, contractDate := { year := 2021, month := 1, day := 1 } } == 5
#guard cancelWindowBusinessDays { buyerIsSenior := true, contractDate := { year := 2020, month := 12, day := 31 } } == 3
#guard cancelWindowBusinessDays { buyerIsSenior := false, contractDate := { year := 2025, month := 6, day := 1 } } == 3
#guard cancellationEffective { noticeBusinessDaysAfterSigning := 3 } == true
#guard cancellationEffective { noticeBusinessDaysAfterSigning := 4 } == false
#guard cancellationEffective { noticeBusinessDaysAfterSigning := 2 } == true
#guard cancellationEffective { buyerIsSenior := true, contractDate := { year := 2022 }, noticeBusinessDaysAfterSigning := 5 } == true
#guard cancellationEffective { buyerIsSenior := true, contractDate := { year := 2022 }, noticeBusinessDaysAfterSigning := 6 } == false
#guard cancellationEffective { buyerIsSenior := true, contractDate := { year := 2020 }, noticeBusinessDaysAfterSigning := 4 } == false
#guard cancellationEffective { noticeIsWritten := false } == false
#guard cancellationEffective { sentToSpecifiedAddress := false } == false
#guard cancellationEffective { sentByMail := true, mailedProperlyAddressedPrepaid := false } == false
#guard cancellationEffective { sentByMail := true } == true
#guard cancellationEffective { indicatesIntentNotToBeBound := false } == false
#guard cancellationEffective { agreementComplies := false, noticeBusinessDaysAfterSigning := 30 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- non-senior window (P01): third business day
#guard (cancelWindowBusinessDays {} == 3)

-- senior, contract 2021-01-01 (P01 P02): five days apply on or after January 1, 2021
#guard (cancelWindowBusinessDays {buyerIsSenior := true, contractDate := {year := 2021, month := 1, day := 1}} == 5)

-- senior, contract 2020-12-31 (P01 P02): before 2021 five-day right does not apply
#guard (cancelWindowBusinessDays {buyerIsSenior := true, contractDate := {year := 2020, month := 12, day := 31}} == 3)

-- senior, contract 2021-01-02 (P01 P02): after the start date
#guard (cancelWindowBusinessDays {buyerIsSenior := true, contractDate := {year := 2021, month := 1, day := 2}} == 5)

-- non-senior, 2026 contract (P01): not a senior
#guard (cancelWindowBusinessDays {buyerIsSenior := false, contractDate := {year := 2026, month := 3, day := 1}} == 3)

-- senior, 2022 mid-year (P01 P02): senior after 2021
#guard (cancelWindowBusinessDays {buyerIsSenior := true, contractDate := {year := 2022, month := 6, day := 15}} == 5)

-- non-senior notice on day 3 (P01 P03): until midnight of the third business day
#guard (cancellationEffective {contractDate := {year := 2026, month := 3, day := 1}, noticeBusinessDaysAfterSigning := 3} == true)

-- non-senior notice on day 4 (P01): past the third business day
#guard (cancellationEffective {contractDate := {year := 2026, month := 3, day := 1}, noticeBusinessDaysAfterSigning := 4} == false)

-- notice same day as signing (P01 P03): within the window
#guard (cancellationEffective {contractDate := {year := 2026, month := 3, day := 1}, noticeBusinessDaysAfterSigning := 0} == true)

-- senior 2021 contract, day 5 (P01 P02): fifth business day for senior
#guard (cancellationEffective {buyerIsSenior := true, contractDate := {year := 2021, month := 1, day := 1}, noticeBusinessDaysAfterSigning := 5} == true)

-- senior 2021 contract, day 6 (P01 P02): past fifth business day
#guard (cancellationEffective {buyerIsSenior := true, contractDate := {year := 2021, month := 1, day := 1}, noticeBusinessDaysAfterSigning := 6} == false)

-- senior pre-2021 contract, day 4 (P01 P02): only three days before 2021
#guard (cancellationEffective {buyerIsSenior := true, contractDate := {year := 2020, month := 12, day := 31}, noticeBusinessDaysAfterSigning := 4} == false)

-- senior pre-2021 contract, day 3 (P01 P02): within three days
#guard (cancellationEffective {buyerIsSenior := true, contractDate := {year := 2020, month := 12, day := 31}, noticeBusinessDaysAfterSigning := 3} == true)

-- notice not written (P03): cancellation requires written notice
#guard (cancellationEffective {contractDate := {year := 2026, month := 3, day := 1}, noticeBusinessDaysAfterSigning := 1, noticeIsWritten := false} == false)

-- sent to wrong address (P03): must go to address or email specified
#guard (cancellationEffective {contractDate := {year := 2026, month := 3, day := 1}, noticeBusinessDaysAfterSigning := 1, sentToSpecifiedAddress := false} == false)

-- mailed properly, deposited day 3 (P01 P04): effective when deposited
#guard (cancellationEffective {contractDate := {year := 2026, month := 3, day := 1}, noticeBusinessDaysAfterSigning := 3, sentByMail := true, mailedProperlyAddressedPrepaid := true} == true)

-- mailed properly, deposited day 4 (P01 P04): deposited after window
#guard (cancellationEffective {contractDate := {year := 2026, month := 3, day := 1}, noticeBusinessDaysAfterSigning := 4, sentByMail := true, mailedProperlyAddressedPrepaid := true} == false)

-- senior mailed day 5 (P01 P02 P04): deposit on fifth business day for senior
#guard (cancellationEffective {buyerIsSenior := true, contractDate := {year := 2023, month := 5, day := 10}, noticeBusinessDaysAfterSigning := 5, sentByMail := true} == true)

-- notice shows no intent not to be bound (P05): notice must indicate intention not to be bound
#guard (cancellationEffective {contractDate := {year := 2026, month := 3, day := 1}, noticeBusinessDaysAfterSigning := 1, indicatesIntentNotToBeBound := false} == false)

end CaliforniaLaw.CIV.S1689_20
