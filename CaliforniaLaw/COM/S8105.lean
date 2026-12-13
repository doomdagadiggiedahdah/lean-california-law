/-!
# Commercial Code § 8105

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) A person has notice of an adverse claim if any of the following applies:

**P02** (1) The person knows of the adverse claim.

**P03** (2) The person is aware of facts sufficient to indicate that there is a significant probability that the adverse claim exists and deliberately avoids information that would establish the existence of the adverse claim.

**P04** (3) The person has a duty, imposed by statute or regulation, to investigate whether an adverse claim exists, and the investigation so required would establish the existence of the adverse claim.

**P05** (b) Having knowledge that a financial asset or interest therein is or has been transferred by a representative imposes no duty of inquiry into the rightfulness of a transaction and is not notice of an adverse claim.

**P06** However, a person who knows that a representative has transferred a financial asset or interest therein in a
transaction that is, or whose proceeds are being used, for the individual benefit of the representative or otherwise in breach of duty has notice of an adverse claim.

**P07** (c) An act or event that creates a right to immediate performance of the principal obligation represented by a security certificate or sets a date on or after which the certificate is to be presented or surrendered for redemption or exchange does not itself constitute notice of an adverse claim except in the case of a transfer more than either of the following:

**P08** (1) One year after a date set for presentment or surrender for redemption or exchange.

**P09** (2) Six months after a date set for payment of money against presentation or surrender of the certificate, if money was available for payment on that date.

**P10** (d) A purchaser of a certificated security has notice of an adverse claim if the security certificate is any of the following:

**P11** (1) Whether in bearer or registered form, has been endorsed “for collection” or “for surrender” or for some other purpose not involving transfer.

**P12** (2) Is in bearer form and has on it an unambiguous statement that it is the property of a person other than the transferor, but the mere writing of a name on the certificate is not such a statement.

**P13** (e) Filing of a financing statement under Division 9 (commencing with Section 9101) is not notice of an adverse claim to a financial asset.
-/

/-!
## Choices made where the text is open

- P06: the representative-breach rule is applied only when the person knows both that a representative transferred the asset and that the transfer is for the representative's benefit or in breach of duty. Is requiring both right?
- "More than one year" and "more than six months" after a date are computed by calendar (same day of month); a Feb 29 or day-31 anchor that does not exist in the target month is compared as written. A court may count these differently.
- (c) is read as: when the event occurred and the transfer falls in either late window, the event is notice. The text says "more than either", which I read as either window being enough.
- "Deliberately avoids" and "significant probability" are taken as given facts in the Case; whether they are met is left to the fact-finder.
- (d)(1) and (d)(2) are read as applying only to a purchaser of a certificated security.
- "Six months after" or "one year after" a date that has no matching day in the target month (e.g. August 31 plus six months, February 29 plus one year).
- Whether a late transfer gives notice when the act/event flag of P07 is false but a presentment or payment date is set.
-/

/-!
## Points a checker marked as unclear or missing

- P06 notice requires both knowsTransferByRepresentative and knowsTransferForRepresentativeBenefitOrBreach. The second flag already implies the first, so setting only the second gives an inconsistent case, which the code answers 'no notice'. With consistent facts the answer is right.
- addYear and addSixMonths keep the day number even when that day does not exist (Feb 29 in a non-leap year, Feb 30/31). Compared against real transfer dates, 'more than' still works, except at the boundary of Feb 29 plus one year, where the text is unclear anyway.
- Date fields are not checked for validity (e.g. month 13).
-/

namespace CaliforniaLaw.COM.S8105

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about whether a person has notice of an adverse claim to a financial asset (COM 8105). -/
structure Case where
  /-- The person knows of the adverse claim (P02). -/
  knowsOfAdverseClaim : Bool := false
  /-- The person is aware of facts sufficient to indicate a significant probability that the adverse claim exists (P03). -/
  awareOfFactsIndicatingSignificantProbability : Bool := false
  /-- The person deliberately avoids information that would establish the adverse claim's existence (P03). -/
  deliberatelyAvoidsInformation : Bool := false
  /-- The person has a duty, imposed by statute or regulation, to investigate whether an adverse claim exists (P04). -/
  hasStatutoryDutyToInvestigate : Bool := false
  /-- That required investigation would establish the adverse claim's existence (P04). -/
  investigationWouldEstablishClaim : Bool := false
  /-- The person knows the financial asset or interest was transferred by a representative (P05). -/
  knowsTransferByRepresentative : Bool := false
  /-- The person knows the representative's transfer is, or its proceeds are being used, for the representative's individual benefit or otherwise in breach of duty (P06). -/
  knowsTransferForRepresentativeBenefitOrBreach : Bool := false
  /-- An act or event created a right to immediate performance of the principal obligation of a security certificate, or set a date on or after which it is to be presented or surrendered for redemption or exchange (P07). -/
  immediatePerformanceOrPresentmentEventOccurred : Bool := false
  /-- The date of the transfer in question (P07-P09). -/
  transferDate : Date := {}
  /-- The date set for presentment or surrender for redemption or exchange, if any (P08). -/
  dateSetForPresentmentOrSurrender : Option Date := none
  /-- The date set for payment of money against presentation or surrender of the certificate, if any (P09). -/
  dateSetForPayment : Option Date := none
  /-- Money was available for payment on the date set for payment (P09). -/
  moneyAvailableOnPaymentDate : Bool := false
  /-- The person is a purchaser of a certificated security (P10). -/
  isPurchaserOfCertificatedSecurity : Bool := false
  /-- The certificate, whether bearer or registered, has been endorsed "for collection" or "for surrender" or for another purpose not involving transfer (P11). -/
  certificateEndorsedForNonTransferPurpose : Bool := false
  /-- The certificate is in bearer form (P12). -/
  certificateInBearerForm : Bool := false
  /-- The certificate has on it an unambiguous statement that it is the property of a person other than the transferor; the mere writing of a name is not such a statement (P12). -/
  certificateStatesOtherPersonOwns : Bool := false
  /-- A financing statement under Division 9 has been filed (P13). -/
  financingStatementFiled : Bool := false
  deriving DecidableEq, Repr

-- Helper: a is strictly later than b (year, then month, then day).
def dateAfter (a b : Date) : Bool :=
  decide (a.year > b.year)
    || (a.year == b.year
        && (decide (a.month > b.month) || (a.month == b.month && decide (a.day > b.day))))

-- Helper: the same calendar day n years later (a Feb 29 or a day 31 that does not exist in the
-- target month is compared as written, so "more than" still means after that day number).
def addYear (d : Date) (n : Nat) : Date := { d with year := d.year + n }

-- Helper: the same day of month six months later.
def addSixMonths (d : Date) : Date :=
  if d.month > 6 then { d with year := d.year + 1, month := d.month - 6 }
  else { d with month := d.month + 6 }

-- "(1) One year after a date set for presentment or surrender for redemption or exchange."
def presentmentLate (c : Case) : Bool :=
  match c.dateSetForPresentmentOrSurrender with
  | none => false
  | some d => dateAfter c.transferDate (addYear d 1)

-- "(2) Six months after a date set for payment of money against presentation or surrender of
-- the certificate, if money was available for payment on that date."
def paymentLate (c : Case) : Bool :=
  c.moneyAvailableOnPaymentDate &&
    (match c.dateSetForPayment with
     | none => false
     | some d => dateAfter c.transferDate (addSixMonths d))

/-- True if the person has notice of an adverse claim under this section (P01-P13). Does NOT cover the effect of notice on rights. -/
-- (a) "A person has notice of an adverse claim if any of the following applies: knows; is
-- aware of facts sufficient to indicate a significant probability ... and deliberately avoids
-- information ...; has a duty, imposed by statute or regulation, to investigate ... and the
-- investigation so required would establish the existence of the adverse claim."
-- (b) knowing of a transfer by a representative "is not notice"; "a person who knows that a
-- representative has transferred ... in a transaction that is, or whose proceeds are being
-- used, for the individual benefit of the representative or otherwise in breach of duty has
-- notice". Reading: both knowledge flags are needed.
-- (c) an event "does not itself constitute notice ... except in the case of a transfer more
-- than" one year after the presentment date or six months after a funded payment date.
-- (d) a purchaser of a certificated security has notice if the certificate "has been endorsed
-- 'for collection' ..." or "is in bearer form and has on it an unambiguous statement that it is
-- the property of a person other than the transferor".
-- (e) filing a financing statement "is not notice": it adds nothing and takes nothing away.
def hasNoticeOfAdverseClaim (c : Case) : Bool :=
  c.knowsOfAdverseClaim
    || (c.awareOfFactsIndicatingSignificantProbability && c.deliberatelyAvoidsInformation)
    || (c.hasStatutoryDutyToInvestigate && c.investigationWouldEstablishClaim)
    || (c.knowsTransferByRepresentative && c.knowsTransferForRepresentativeBenefitOrBreach)
    || (c.immediatePerformanceOrPresentmentEventOccurred
        && (presentmentLate c || paymentLate c))
    || (c.isPurchaserOfCertificatedSecurity
        && (c.certificateEndorsedForNonTransferPurpose
            || (c.certificateInBearerForm && c.certificateStatesOtherPersonOwns)))

#guard hasNoticeOfAdverseClaim {} == false
#guard hasNoticeOfAdverseClaim { knowsOfAdverseClaim := true } == true
#guard hasNoticeOfAdverseClaim { awareOfFactsIndicatingSignificantProbability := true } == false
#guard hasNoticeOfAdverseClaim { awareOfFactsIndicatingSignificantProbability := true, deliberatelyAvoidsInformation := true } == true
#guard hasNoticeOfAdverseClaim { hasStatutoryDutyToInvestigate := true } == false
#guard hasNoticeOfAdverseClaim { hasStatutoryDutyToInvestigate := true, investigationWouldEstablishClaim := true } == true
#guard hasNoticeOfAdverseClaim { knowsTransferByRepresentative := true } == false
#guard hasNoticeOfAdverseClaim { knowsTransferByRepresentative := true, knowsTransferForRepresentativeBenefitOrBreach := true } == true
#guard hasNoticeOfAdverseClaim { immediatePerformanceOrPresentmentEventOccurred := true } == false
#guard hasNoticeOfAdverseClaim { immediatePerformanceOrPresentmentEventOccurred := true, dateSetForPresentmentOrSurrender := some { year := 2020, month := 1, day := 1 }, transferDate := { year := 2021, month := 1, day := 1 } } == false
#guard hasNoticeOfAdverseClaim { immediatePerformanceOrPresentmentEventOccurred := true, dateSetForPresentmentOrSurrender := some { year := 2020, month := 1, day := 1 }, transferDate := { year := 2021, month := 1, day := 2 } } == true
#guard hasNoticeOfAdverseClaim { immediatePerformanceOrPresentmentEventOccurred := true, dateSetForPayment := some { year := 2020, month := 8, day := 15 }, moneyAvailableOnPaymentDate := true, transferDate := { year := 2021, month := 2, day := 15 } } == false
#guard hasNoticeOfAdverseClaim { immediatePerformanceOrPresentmentEventOccurred := true, dateSetForPayment := some { year := 2020, month := 8, day := 15 }, moneyAvailableOnPaymentDate := true, transferDate := { year := 2021, month := 2, day := 16 } } == true
#guard hasNoticeOfAdverseClaim { immediatePerformanceOrPresentmentEventOccurred := true, dateSetForPayment := some { year := 2020, month := 8, day := 15 }, moneyAvailableOnPaymentDate := false, transferDate := { year := 2022, month := 2, day := 16 } } == false
#guard hasNoticeOfAdverseClaim { isPurchaserOfCertificatedSecurity := true, certificateEndorsedForNonTransferPurpose := true } == true
#guard hasNoticeOfAdverseClaim { certificateEndorsedForNonTransferPurpose := true } == false
#guard hasNoticeOfAdverseClaim { isPurchaserOfCertificatedSecurity := true, certificateInBearerForm := true, certificateStatesOtherPersonOwns := true } == true
#guard hasNoticeOfAdverseClaim { isPurchaserOfCertificatedSecurity := true, certificateStatesOtherPersonOwns := true } == false
#guard hasNoticeOfAdverseClaim { financingStatementFiled := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- knows of claim (P02): actual knowledge
#guard (hasNoticeOfAdverseClaim {knowsOfAdverseClaim := true} == true)

-- nothing known (P01): no ground applies
#guard (hasNoticeOfAdverseClaim {} == false)

-- aware and deliberately avoids (P03): both elements of (a)(2)
#guard (hasNoticeOfAdverseClaim {awareOfFactsIndicatingSignificantProbability := true, deliberatelyAvoidsInformation := true} == true)

-- aware but does not avoid (P03): deliberate avoidance missing
#guard (hasNoticeOfAdverseClaim {awareOfFactsIndicatingSignificantProbability := true} == false)

-- avoids without awareness (P03): awareness missing
#guard (hasNoticeOfAdverseClaim {deliberatelyAvoidsInformation := true} == false)

-- statutory duty, investigation would establish (P04): (a)(3)
#guard (hasNoticeOfAdverseClaim {hasStatutoryDutyToInvestigate := true, investigationWouldEstablishClaim := true} == true)

-- statutory duty, investigation would not establish (P04): investigation would not establish claim
#guard (hasNoticeOfAdverseClaim {hasStatutoryDutyToInvestigate := true} == false)

-- knows transfer by representative only (P05): not notice
#guard (hasNoticeOfAdverseClaim {knowsTransferByRepresentative := true} == false)

-- knows representative transfer for own benefit (P06): breach of duty known
#guard (hasNoticeOfAdverseClaim {knowsTransferByRepresentative := true, knowsTransferForRepresentativeBenefitOrBreach := true} == true)

-- transfer exactly one year after presentment date (P07 P08): not more than one year after
#guard (hasNoticeOfAdverseClaim {immediatePerformanceOrPresentmentEventOccurred := true, dateSetForPresentmentOrSurrender := some {year := 2020, month := 3, day := 10}, transferDate := {year := 2021, month := 3, day := 10}} == false)

-- transfer one year and a day after presentment date (P07 P08): more than one year after
#guard (hasNoticeOfAdverseClaim {immediatePerformanceOrPresentmentEventOccurred := true, dateSetForPresentmentOrSurrender := some {year := 2020, month := 3, day := 10}, transferDate := {year := 2021, month := 3, day := 11}} == true)

-- transfer one day under a year after presentment date (P07 P08): within one year
#guard (hasNoticeOfAdverseClaim {immediatePerformanceOrPresentmentEventOccurred := true, dateSetForPresentmentOrSurrender := some {year := 2020, month := 3, day := 10}, transferDate := {year := 2021, month := 3, day := 9}} == false)

-- transfer exactly six months after payment date, money available (P07 P09): not more than six months
#guard (hasNoticeOfAdverseClaim {immediatePerformanceOrPresentmentEventOccurred := true, dateSetForPayment := some {year := 2020, month := 1, day := 15}, moneyAvailableOnPaymentDate := true, transferDate := {year := 2020, month := 7, day := 15}} == false)

-- transfer six months and a day after payment date, money available (P07 P09): more than six months and money available
#guard (hasNoticeOfAdverseClaim {immediatePerformanceOrPresentmentEventOccurred := true, dateSetForPayment := some {year := 2020, month := 1, day := 15}, moneyAvailableOnPaymentDate := true, transferDate := {year := 2020, month := 7, day := 16}} == true)

-- late after payment date, money not available (P07 P09): money was not available
#guard (hasNoticeOfAdverseClaim {immediatePerformanceOrPresentmentEventOccurred := true, dateSetForPayment := some {year := 2020, month := 1, day := 15}, moneyAvailableOnPaymentDate := false, transferDate := {year := 2020, month := 12, day := 1}} == false)

-- endorsed for collection, purchaser (P10 P11): (d)(1), registered form
#guard (hasNoticeOfAdverseClaim {isPurchaserOfCertificatedSecurity := true, certificateEndorsedForNonTransferPurpose := true} == true)

-- endorsed but not purchaser (P10 P11): (d) applies to purchasers
#guard (hasNoticeOfAdverseClaim {certificateEndorsedForNonTransferPurpose := true} == false)

-- bearer with ownership statement (P10 P12): (d)(2)
#guard (hasNoticeOfAdverseClaim {isPurchaserOfCertificatedSecurity := true, certificateInBearerForm := true, certificateStatesOtherPersonOwns := true} == true)

-- registered with ownership statement (P12): (d)(2) requires bearer form
#guard (hasNoticeOfAdverseClaim {isPurchaserOfCertificatedSecurity := true, certificateInBearerForm := false, certificateStatesOtherPersonOwns := true} == false)

-- bearer with mere name (P12): mere name is not such a statement
#guard (hasNoticeOfAdverseClaim {isPurchaserOfCertificatedSecurity := true, certificateInBearerForm := true} == false)

-- financing statement filed (P13): not notice
#guard (hasNoticeOfAdverseClaim {financingStatementFiled := true} == false)

end CaliforniaLaw.COM.S8105
