/-!
# Civil Code § 1748.31

Status: **passed**

## The law

Stats. 1999, Ch. 244, Sec. 1 (SB 313, 1999-00 session). In force from 2000-01-01.

**P01** (a) A debit cardholder shall be liable for an unauthorized use of a debit card only if all of the following conditions are met:

**P02** (1) The card is an accepted debit card.

**P03** (2) Except as provided in subdivision (b), the liability is not in excess of fifty dollars ($50).

**P04** (3) The debit card issuer has given adequate notice to the debit cardholder of the
potential liability.

**P05** (4) The debit card issuer has provided the debit cardholder with a description of the means by which the debit card issuer may be notified of loss or theft of the card.

**P06** (5) The unauthorized use occurs before the debit card issuer has been notified by the debit cardholder that an unauthorized use of the debit card has occurred or may occur as a result of loss, theft, or otherwise.

**P07** (6) The debit card issuer has provided a means to identify the debit cardholder to whom the debit card was issued.

**P08** (b) Notwithstanding subdivision (a), if the debit cardholder fails to report an unauthorized use that appears on a periodic statement within 60 days of the debit card issuer’s transmittal of the statement, and if the issuer establishes that an
unauthorized use would not have occurred had the debit cardholder notified the issuer within the 60-day period, the debit cardholder shall be liable for the amount of each unauthorized transfer that occurs after the close of the 60 days and before notice to the issuer.

**P09** If the debit cardholder’s delay in notifying the debit card issuer was due to extenuating circumstances beyond the debit cardholder’s reasonable control, the time specified above shall be extended by a reasonable period.

**P10** For the purposes of this subdivision, examples of extenuating circumstances include, but are not limited to, extended travel, the death or serious illness of the debit cardholder or a member of the debit cardholder’s family, hospitalization, permanent mental impairment, or serious physical impairment, unless the circumstance did not reasonably contribute to the cardholder’s delay in notifying the debit card issuer within the 60-day period.

**P11** (c) A debit cardholder
shall have no liability for erroneous or fraudulent transfers initiated by a debit card issuer, its agent, or employee.
-/

/-!
## Choices made where the text is open

- Does P08 ("Notwithstanding subdivision (a)") still need the (a) conditions (accepted card, adequate notice, means described, means to identify)? I assumed no, as the header comment suggests; P08 liability is added outside the $50 cap.
- P06: if a transfer occurs on the same day as the notice, is it "before" notice? I treated only strictly earlier days as before.
- P08: "within 60 days of transmittal" is read as the last day being transmittal day + 60 (+ extension). Transfers on later days are late; the window closes at the end of that day.
- P09/P10: the length of the "reasonable period" and whether the circumstance reasonably contributed are court questions; the header gives extensionDays, which I add to the 60 days.
- Is the $50 limit one total across all uses, or per unauthorized use? I used one total across all (a) transfers.
- P08 applies "if the issuer establishes": the header gives one yes/no. A transfer that appears on the statement and is itself unreported, but occurs before the window closes, is treated as an (a) transfer under the cap.
- Header gap: no fact says which transfers appeared on the periodic statement; the rule uses one statement day for the whole card. Also no fact marks whether a transfer is "unauthorized"; all listed transfers are assumed unauthorized.
- A transfer on the same day as the cardholder's notice: "before the debit card issuer has been notified" does not settle same-day order.
- A transfer exactly on day statement + 60 (+ extension): whether it is "after the close of the 60 days".
- Whether subdivision (b) liability applies when a P02/P04/P05/P07 condition of subdivision (a) fails ("Notwithstanding subdivision (a)").
- When pre-close transfers total less than $50 and there are also post-close transfers: whether the post-close transfers also count toward the $50 subdivision (a) bucket (e.g. $10 early plus $200 late: $210 or $250).
- Whether a cardholder who notifies exactly on day statement + 60 has reported "within 60 days".
-/

/-!
## Points a checker marked as unclear or missing

- P06 'occurs before the issuer has been notified' is modeled as a strictly earlier day; a use on the same day as notice gets no liability. Day granularity cannot order events within a day.
- P08 liability ('Notwithstanding subdivision (a)') is applied without the (a)(1),(3),(4),(6) conditions and outside the $50 cap; defensible reading.
- 'within 60 days of transmittal' is read as reporting on or before day transmittal+60 (plus extension) being timely.
- the P09/P10 'reasonable period' extension and the 'did not reasonably contribute' exception are supplied as extensionDays input rather than derived.
-/

namespace CaliforniaLaw.CIV.S1748_31

/-- One unauthorized transfer or use on a debit card. -/
structure Transfer where
  /-- Amount of the transfer in cents. -/
  amountCents : Nat := 0
  /-- Day number (common calendar) on which it occurred. -/
  day : Nat := 0
  /-- P11: the transfer was initiated by the issuer, its agent or employee (erroneous or fraudulent). -/
  initiatedByIssuerOrAgent : Bool := false
  deriving DecidableEq, Repr

/-- Facts about one debit cardholder and issuer. -/
structure Case where
  /-- P02: the card is an accepted debit card. -/
  acceptedCard : Bool := false
  /-- P04: the issuer gave adequate notice of the potential liability. -/
  adequateNotice : Bool := false
  /-- P05: the issuer provided a description of the means to notify it of loss or theft. -/
  notificationMeansDescribed : Bool := false
  /-- P07: the issuer provided a means to identify the cardholder to whom the card was issued. -/
  meansToIdentifyCardholder : Bool := false
  /-- P06/P08: day the cardholder notified the issuer of unauthorized use; `none` if never notified. -/
  notifiedDay : Option Nat := none
  /-- P08: day the issuer transmitted the periodic statement showing the unauthorized use; `none` if no such statement. -/
  statementTransmittedDay : Option Nat := none
  /-- P08: the issuer establishes that the later unauthorized use would not have occurred had the cardholder notified within the 60 days. -/
  issuerEstablishesWouldNotHaveOccurred : Bool := false
  /-- P09-P10: extra days added to the 60-day period because extenuating circumstances beyond the cardholder's control caused the delay (0 if none). -/
  extensionDays : Nat := 0
  /-- All unauthorized transfers on the card (P01, P08, P11). -/
  transfers : List Transfer := []
  deriving DecidableEq, Repr

-- Helpers (not part of the header).
/-- P03: "not in excess of fifty dollars ($50)", in cents. -/
def liabilityCapCents : Nat := 5000

/-- Total of the amounts. -/
def sumAmounts (l : List Transfer) : Nat := l.foldl (fun a t => a + t.amountCents) 0

/-- P06: the use occurs before the issuer has been notified (strictly earlier day; never notified counts). -/
def beforeNotice (c : Case) (t : Transfer) : Bool :=
  match c.notifiedDay with
  | none => true
  | some n => Nat.blt t.day n

/-- P08/P09: last day of the 60 days after transmittal, plus any extension. -/
def windowEnd (c : Case) : Option Nat :=
  c.statementTransmittedDay.map (fun s => s + 60 + c.extensionDays)

/-- P08: the cardholder did not report within the (extended) 60 days. -/
def failedToReport (c : Case) : Bool :=
  match windowEnd c, c.notifiedDay with
  | none, _ => false
  | some _, none => true
  | some e, some n => Nat.blt e n

/-- P08: the transfer occurs after the close of the window and before notice. -/
def afterWindow (c : Case) (t : Transfer) : Bool :=
  match windowEnd c with
  | none => false
  | some e => Nat.blt e t.day

/-- P08: a transfer for which the cardholder is liable in full. -/
def isLateTransfer (c : Case) (t : Transfer) : Bool :=
  !t.initiatedByIssuerOrAgent && c.issuerEstablishesWouldNotHaveOccurred && failedToReport c
    && afterWindow c t && beforeNotice c t

/-- Maximum total amount in cents the cardholder is liable for across all the unauthorized transfers: the $50 limit on P03 liability (conditions P02, P04-P07 must hold), plus P08 liability for transfers after the 60 days (plus extension) closed and before notice; zero for issuer-initiated transfers (P11).
Does not cover liability beyond this section. -/
/- P01: "A debit cardholder shall be liable for an unauthorized use of a debit card only if all of the
   following conditions are met:" (2) accepted card; (3) "the liability is not in excess of fifty dollars";
   (4) adequate notice; (5) means described; (6) use occurs before notification; (7) means to identify.
   P08: "Notwithstanding subdivision (a), if the debit cardholder fails to report an unauthorized use that
   appears on a periodic statement within 60 days of the debit card issuer's transmittal of the
   statement, and if the issuer establishes that an unauthorized use would not have occurred had the
   debit cardholder notified the issuer within the 60-day period, the debit cardholder shall be liable
   for the amount of each unauthorized transfer that occurs after the close of the 60 days and before
   notice to the issuer."
   P09: "the time specified above shall be extended by a reasonable period." (extensionDays)
   P11: "no liability for erroneous or fraudulent transfers initiated by a debit card issuer, its agent,
   or employee."
   The $50 cap covers the (a) transfers only; P08 transfers ("Notwithstanding (a)") are outside the cap
   and do not need the (a) conditions (see questions). -/
def maxLiabilityCents (c : Case) : Nat :=
  let ts := c.transfers.filter (fun t => !t.initiatedByIssuerOrAgent)
  let late := ts.filter (fun t => isLateTransfer c t)
  let early := ts.filter (fun t => !isLateTransfer c t && beforeNotice c t)
  let condsOk := c.acceptedCard && c.adequateNotice && c.notificationMeansDescribed
    && c.meansToIdentifyCardholder
  (if condsOk then Nat.min liabilityCapCents (sumAmounts early) else 0) + sumAmounts late

def okCase : Case :=
  { acceptedCard := true, adequateNotice := true, notificationMeansDescribed := true,
    meansToIdentifyCardholder := true }

#guard maxLiabilityCents { okCase with transfers := [{ amountCents := 3000, day := 1 }] } == 3000
#guard maxLiabilityCents { okCase with transfers := [{ amountCents := 5000, day := 1 }] } == 5000
#guard maxLiabilityCents { okCase with transfers := [{ amountCents := 5001, day := 1 }] } == 5000
#guard maxLiabilityCents { okCase with transfers := [{ amountCents := 4000, day := 1 }, { amountCents := 4000, day := 2 }] } == 5000
#guard maxLiabilityCents { okCase with adequateNotice := false, transfers := [{ amountCents := 3000, day := 1 }] } == 0
#guard maxLiabilityCents { okCase with acceptedCard := false, transfers := [{ amountCents := 3000, day := 1 }] } == 0
#guard maxLiabilityCents { okCase with transfers := [{ amountCents := 3000, day := 1, initiatedByIssuerOrAgent := true }] } == 0
#guard maxLiabilityCents { okCase with notifiedDay := some 5, transfers := [{ amountCents := 3000, day := 5 }] } == 0
#guard maxLiabilityCents { okCase with notifiedDay := some 5, transfers := [{ amountCents := 3000, day := 4 }] } == 3000
def lateCase : Case := { okCase with statementTransmittedDay := some 10, issuerEstablishesWouldNotHaveOccurred := true }

#guard maxLiabilityCents { lateCase with transfers := [{ amountCents := 10000, day := 70 }, { amountCents := 20000, day := 71 }] } == 25000
#guard maxLiabilityCents { lateCase with extensionDays := 5, transfers := [{ amountCents := 10000, day := 70 }, { amountCents := 20000, day := 71 }] } == 5000
#guard maxLiabilityCents { lateCase with issuerEstablishesWouldNotHaveOccurred := false, transfers := [{ amountCents := 20000, day := 71 }] } == 5000
#guard maxLiabilityCents { lateCase with notifiedDay := some 70, transfers := [{ amountCents := 20000, day := 69 }] } == 5000
#guard maxLiabilityCents { lateCase with adequateNotice := false, transfers := [{ amountCents := 20000, day := 71 }] } == 20000
#guard maxLiabilityCents { lateCase with transfers := [{ amountCents := 20000, day := 71, initiatedByIssuerOrAgent := true }] } == 0
#guard maxLiabilityCents okCase == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 30 dollars all conditions (P01 P02 P03 P04 P05 P06 P07): under $50 cap
#guard (maxLiabilityCents {acceptedCard := true, adequateNotice := true, notificationMeansDescribed := true, meansToIdentifyCardholder := true, transfers := [{amountCents := 3000, day := 10}]} == 3000)

-- exactly 50 dollars (P03): at cap
#guard (maxLiabilityCents {acceptedCard := true, adequateNotice := true, notificationMeansDescribed := true, meansToIdentifyCardholder := true, transfers := [{amountCents := 5000, day := 10}]} == 5000)

-- 50 dollars 1 cent (P03): capped at $50
#guard (maxLiabilityCents {acceptedCard := true, adequateNotice := true, notificationMeansDescribed := true, meansToIdentifyCardholder := true, transfers := [{amountCents := 5001, day := 10}]} == 5000)

-- 49.99 dollars (P03): under cap
#guard (maxLiabilityCents {acceptedCard := true, adequateNotice := true, notificationMeansDescribed := true, meansToIdentifyCardholder := true, transfers := [{amountCents := 4999, day := 10}]} == 4999)

-- two transfers over cap (P03): total liability not in excess of $50
#guard (maxLiabilityCents {acceptedCard := true, adequateNotice := true, notificationMeansDescribed := true, meansToIdentifyCardholder := true, transfers := [{amountCents := 3000, day := 10}, {amountCents := 3000, day := 11}]} == 5000)

-- not accepted card (P02): card must be accepted
#guard (maxLiabilityCents {acceptedCard := false, adequateNotice := true, notificationMeansDescribed := true, meansToIdentifyCardholder := true, transfers := [{amountCents := 3000, day := 10}]} == 0)

-- no adequate notice (P04): notice of potential liability required
#guard (maxLiabilityCents {acceptedCard := true, adequateNotice := false, notificationMeansDescribed := true, meansToIdentifyCardholder := true, transfers := [{amountCents := 3000, day := 10}]} == 0)

-- no notification means (P05): description of notification means required
#guard (maxLiabilityCents {acceptedCard := true, adequateNotice := true, notificationMeansDescribed := false, meansToIdentifyCardholder := true, transfers := [{amountCents := 3000, day := 10}]} == 0)

-- no identification means (P07): means to identify cardholder required
#guard (maxLiabilityCents {acceptedCard := true, adequateNotice := true, notificationMeansDescribed := true, meansToIdentifyCardholder := false, transfers := [{amountCents := 3000, day := 10}]} == 0)

-- use after notice (P06): use must occur before issuer notified
#guard (maxLiabilityCents {acceptedCard := true, adequateNotice := true, notificationMeansDescribed := true, meansToIdentifyCardholder := true, notifiedDay := some 5, transfers := [{amountCents := 3000, day := 10}]} == 0)

-- before and after notice (P06): only the pre-notice use counts
#guard (maxLiabilityCents {acceptedCard := true, adequateNotice := true, notificationMeansDescribed := true, meansToIdentifyCardholder := true, notifiedDay := some 5, transfers := [{amountCents := 3000, day := 3}, {amountCents := 3000, day := 10}]} == 3000)

-- issuer initiated only (P11): no liability for issuer-initiated transfers
#guard (maxLiabilityCents {acceptedCard := true, adequateNotice := true, notificationMeansDescribed := true, meansToIdentifyCardholder := true, transfers := [{amountCents := 3000, day := 10, initiatedByIssuerOrAgent := true}]} == 0)

-- issuer initiated plus ordinary (P03 P11): issuer-initiated excluded
#guard (maxLiabilityCents {acceptedCard := true, adequateNotice := true, notificationMeansDescribed := true, meansToIdentifyCardholder := true, transfers := [{amountCents := 3000, day := 10, initiatedByIssuerOrAgent := true}, {amountCents := 2000, day := 11}]} == 2000)

-- no transfers (P01): nothing to be liable for
#guard (maxLiabilityCents {acceptedCard := true, adequateNotice := true, notificationMeansDescribed := true, meansToIdentifyCardholder := true} == 0)

-- late report full liability (P03 P08): $50 cap plus full $200 transfer after day 70 and before notice
#guard (maxLiabilityCents {acceptedCard := true, adequateNotice := true, notificationMeansDescribed := true, meansToIdentifyCardholder := true, statementTransmittedDay := some 10, issuerEstablishesWouldNotHaveOccurred := true, transfers := [{amountCents := 6000, day := 1}, {amountCents := 20000, day := 100}]} == 25000)

-- late report issuer not establishing (P03 P08): issuer must establish causation; otherwise $50 cap
#guard (maxLiabilityCents {acceptedCard := true, adequateNotice := true, notificationMeansDescribed := true, meansToIdentifyCardholder := true, statementTransmittedDay := some 10, issuerEstablishesWouldNotHaveOccurred := false, transfers := [{amountCents := 6000, day := 1}, {amountCents := 20000, day := 100}]} == 5000)

-- reported within 60 days (P06 P08): reported in time; later use after notice not chargeable
#guard (maxLiabilityCents {acceptedCard := true, adequateNotice := true, notificationMeansDescribed := true, meansToIdentifyCardholder := true, statementTransmittedDay := some 10, notifiedDay := some 50, issuerEstablishesWouldNotHaveOccurred := true, transfers := [{amountCents := 6000, day := 1}, {amountCents := 20000, day := 100}]} == 5000)

-- reported late, use after notice excluded (P08): only transfers after close and before notice
#guard (maxLiabilityCents {acceptedCard := true, adequateNotice := true, notificationMeansDescribed := true, meansToIdentifyCardholder := true, statementTransmittedDay := some 10, notifiedDay := some 120, issuerEstablishesWouldNotHaveOccurred := true, transfers := [{amountCents := 6000, day := 1}, {amountCents := 20000, day := 100}, {amountCents := 30000, day := 130}]} == 25000)

-- extension covers transfer (P08 P09): period closes at day 120, transfer at 100 not under (b)
#guard (maxLiabilityCents {acceptedCard := true, adequateNotice := true, notificationMeansDescribed := true, meansToIdentifyCardholder := true, statementTransmittedDay := some 10, issuerEstablishesWouldNotHaveOccurred := true, extensionDays := 50, transfers := [{amountCents := 6000, day := 1}, {amountCents := 20000, day := 100}]} == 5000)

-- transfer after extended close (P08 P09): after day 120 and no notice
#guard (maxLiabilityCents {acceptedCard := true, adequateNotice := true, notificationMeansDescribed := true, meansToIdentifyCardholder := true, statementTransmittedDay := some 10, issuerEstablishesWouldNotHaveOccurred := true, extensionDays := 50, transfers := [{amountCents := 6000, day := 1}, {amountCents := 20000, day := 130}]} == 25000)

-- no statement (P03 P08): no statement, (b) cannot apply
#guard (maxLiabilityCents {acceptedCard := true, adequateNotice := true, notificationMeansDescribed := true, meansToIdentifyCardholder := true, issuerEstablishesWouldNotHaveOccurred := true, transfers := [{amountCents := 6000, day := 1}, {amountCents := 20000, day := 100}]} == 5000)

-- issuer transfer after close (P08 P11): issuer-initiated transfers never chargeable
#guard (maxLiabilityCents {acceptedCard := true, adequateNotice := true, notificationMeansDescribed := true, meansToIdentifyCardholder := true, statementTransmittedDay := some 10, issuerEstablishesWouldNotHaveOccurred := true, transfers := [{amountCents := 6000, day := 1}, {amountCents := 20000, day := 100, initiatedByIssuerOrAgent := true}]} == 5000)

end CaliforniaLaw.CIV.S1748_31
