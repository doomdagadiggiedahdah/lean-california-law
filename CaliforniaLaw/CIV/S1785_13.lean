/-!
# Civil Code § 1785.13

Status: **passed**

## The law

Stats. 2024, Ch. 520, Sec. 2 (SB 1061, 2023-24 session). In force from 2025-01-01.

**P01** (a) No consumer credit reporting agency shall make any consumer credit report containing any of the following items of information:

**P02** (1) Bankruptcies that, from the date of the order for relief, antedate the report by more than 10 years.

**P03** (2) Suits and judgments that, from the date of entry or renewal, antedate the report by more than seven years or until the governing statute of limitations has expired, whichever is the longer period.

**P04** (3) Unlawful detainer actions, unless the lessor was the prevailing party.

**P05** For purposes of this paragraph, the lessor shall be
deemed to be the prevailing party only if (A) final judgment was awarded to the lessor (i) upon entry of the tenant’s default, (ii) upon the granting of the lessor’s motion for summary judgment, or (iii) following trial, or (B) the action was resolved by a written settlement agreement between the parties that states that the unlawful detainer action may be reported.

**P06** In any other instance in which the action is resolved by settlement agreement, the lessor shall not be deemed to be the prevailing party for purposes of this paragraph.

**P07** (4) Paid tax liens that, from the date of payment, antedate the report by more than seven years.

**P08** (5) Accounts placed for collection or charged to profit and loss that antedate the report by more than seven years.

**P09** (6) Records of arrest, indictment, information, misdemeanor complaint, or conviction of a crime that, from the date of disposition, release, or parole, antedate the report by more than seven years.

**P10** These items of information shall no longer be reported if at any time it is learned that in the case of a conviction a full pardon has been granted, or in the case of an arrest, indictment, information, or misdemeanor complaint a conviction did not result.

**P11** (7) Medical debt.
(8) Any other adverse information that antedates the report by more than seven years.

**P12** (b) The seven-year period specified in paragraphs (5) and (8) of subdivision (a) shall commence to run, with respect to any account that is placed for collection
(internally or by referral to a third party, whichever is earlier), charged to profit and loss, or subjected to any similar action, upon the expiration of the 180-day period beginning on the date of the commencement of the delinquency that immediately preceded the collection activity, charge to profit and loss, or similar action.

**P13** Where more than one of these actions is taken with respect to a particular account, the seven-year period specified in paragraphs (5) and (8) shall commence concurrently for all these actions on the date of the first of these actions.

**P14** (c) Any consumer credit reporting agency that furnishes a consumer credit report containing information regarding any case involving a consumer arising under the bankruptcy provisions of Title 11 of the United States Code shall include an identification
of the chapter of Title 11 of the United States Code under which the case arose if that can be ascertained from what was provided to the consumer credit reporting agency by the source of the information.

**P15** (d) A consumer credit report shall not include any adverse information concerning a consumer antedating the report by more than 10 years or that otherwise is prohibited from being included in a consumer credit report.

**P16** (e) If a consumer credit reporting agency is notified by a furnisher of credit information that an open-end credit account of the consumer has been closed by the consumer, any consumer credit report thereafter issued by the consumer credit reporting agency with respect to that consumer, and that includes information respecting that account, shall
indicate the fact that the consumer has closed the account.

**P17** For purposes of this subdivision, “open-end credit account” does not include any demand deposit account, such as a checking account, money market account, or share draft account.

**P18** (f) Consumer credit reporting agencies shall not include medical information in their files on consumers or furnish medical information for employment, insurance, or credit purposes in a consumer credit report without the consent of the consumer.

**P19** (g) A consumer credit reporting agency shall include in any consumer credit report information, if any, on the failure of the consumer to pay overdue child or spousal support, where the information either was provided to the consumer credit reporting agency pursuant to Section 4752 or has been provided
to the consumer credit reporting agency and verified by another federal, state, or local governmental agency.
-/

/-!
## Choices made where the text is open

- P12: "upon the expiration of the 180-day period beginning on the date of the commencement of the delinquency". I start the seven years on the delinquency date plus 180 days (the day after a 180-day period that includes the delinquency date). Is that the intended count?
- Unpaid tax liens (P07 covers only paid liens) and lessor-won unlawful detainers are treated as "other adverse information" under (a)(8), so they age out after seven years from clockDate. If the intent is that they are never limited to seven years, please say so.
- Subdivision (d) (10 years for any adverse information) is applied to every item except medical information, measured from originalEventDate. This can cut short a judgment whose statute of limitations runs longer than 10 years, even though P03 keeps it reportable until limitations expire. I let (d) win ("or that otherwise is prohibited").
- For a suit or judgment, I say "until the governing statute of limitations has expired" means the item may still be reported on the expiry date itself and is barred only after it.
- Medical debt (P11 (7)) is barred at any age. Medical information without consent is barred for any purpose, not only the employment, insurance and credit purposes named in (f).
- "Antedate the report by more than N years": I count the item as too old only when the report date is strictly after the same month and day N years later.
- The header has no field for whether the pardon or no-conviction fact was learned later. I treat the fact alone as enough.
- The header does not say whether the lessor-won unlawful detainer should use clockDate or originalEventDate for the seven-year test. I use clockDate.
- The exact day the 180-day period in (b) "expires" (day 179 or day 180 after delinquency), so collection items right at seven years plus 180 days.
- Whether a suit or judgment is still reportable on the exact day the statute of limitations expires.
- Whether (d)'s 10-year limit runs from the original event or from a later renewal, disposition, release or payment date (e.g. judgment entered 12 years ago but renewed 3 years ago).
- Whether an unpaid tax lien between 7 and 10 years old is barred as "other adverse information" under (a)(8).
- Whether a paid tax lien paid recently but filed more than 7 years ago is barred under (a)(8).
-/

/-!
## Points a checker marked as unclear or missing

- P12 — the code says the 180-day period starting on delinquency day D ends so that the seven years run from D+180. Choosing D+179 instead would be an equally plausible off-by-one reading.
- The (d) 10-year limit is measured from originalEventDate, e.g. the arrest date for criminal records and the original entry for judgments. The (a) clocks run from disposition or renewal. Fair reading of 'antedating the report'.
- Unpaid tax liens and lessor-won unlawful detainers are treated as 'other adverse information' under (8), using the seven-year test.
- P13 says that when there are several actions, the seven-year period commences 'on the date of the first of these actions'. The model has no fact for the date of the first action, only the date the delinquency commenced, so a period starting on the action date (rather than delinquency + 180 days) cannot be expressed.
-/

namespace CaliforniaLaw.CIV.S1785_13

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2025
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of an item of information in a consumer credit report (CIV 1785.13). -/
inductive ItemKind where
  /-- Bankruptcy (P02). -/
  | bankruptcy
  /-- Suit or judgment (P03). -/
  | suitOrJudgment
  /-- Unlawful detainer action (P04). -/
  | unlawfulDetainer
  /-- Tax lien (P07). -/
  | taxLien
  /-- Account placed for collection or charged to profit and loss (P08). -/
  | collectionOrChargeOff
  /-- Record of arrest, indictment, information, misdemeanor complaint or conviction (P09). -/
  | criminalRecord
  /-- Medical debt (P11 (7)). -/
  | medicalDebt
  /-- Medical information about the consumer other than a debt (P18). -/
  | medicalInformation
  /-- Any other information (P11 (8), P15). -/
  | other
  deriving DecidableEq, Repr

/-- How an unlawful detainer action ended (P04-P06). -/
inductive UDOutcome where
  /-- Final judgment for the lessor upon entry of the tenant's default. -/
  | lessorDefaultJudgment
  /-- Final judgment for the lessor on the lessor's motion for summary judgment. -/
  | lessorSummaryJudgment
  /-- Final judgment for the lessor following trial. -/
  | lessorTrialJudgment
  /-- Resolved by written settlement agreement stating that the action may be reported. -/
  | settlementReportable
  /-- Resolved by any other settlement agreement. -/
  | settlementOther
  /-- Any other result (tenant prevailed, dismissed, pending, etc.). -/
  | otherResult
  deriving DecidableEq, Repr

/-- One item in the report. -/
structure ReportItem where
  /-- Kind of item. -/
  kind : ItemKind := .other
  /-- Date of the underlying original event: bankruptcy order for relief; original entry of the judgment or filing of the suit; filing or recording of the lien; commencement of the delinquency for collection/charge-off items; arrest/indictment/conviction date for criminal records; date of the adverse event for other items. Subdivision (d)'s 10-year limit on adverse information is measured from this date. -/
  originalEventDate : Date := {}
  /-- Date from which the specific 7- or 10-year period in (a) runs: bankruptcy: order for relief; suit/judgment: date of entry or latest renewal; paid tax lien: date of payment (unpaid lien: date filed/recorded); criminal record: date of disposition, release or parole (latest); other adverse information: date of the adverse event. For collection/charge-off items this field is not used; the seven-year period starts 180 days after the commencement of the delinquency (P12), where originalEventDate holds the commencement of the delinquency that preceded the FIRST collection, charge-off or similar action on the account (P13). -/
  clockDate : Date := {}
  /-- For suitOrJudgment: the date the governing statute of limitations expires. The item stays reportable until the later of seven years or this date (P03). None if unknown/not applicable. -/
  limitationsExpiryDate : Option Date := none
  /-- For taxLien: the lien has been paid (P07). -/
  taxLienPaid : Bool := false
  /-- For unlawfulDetainer: how it ended (P04-P06). -/
  udOutcome : UDOutcome := .otherResult
  /-- For criminalRecord: the record is of a conviction (otherwise arrest, indictment, information or misdemeanor complaint) (P09, P10). -/
  isConviction : Bool := false
  /-- For criminalRecord of a conviction: a full pardon has been granted (P10). -/
  fullPardonGranted : Bool := false
  /-- For criminalRecord not of a conviction: a conviction did not result (P10). -/
  noConvictionResulted : Bool := false
  /-- For medicalInformation: the consumer consented to its inclusion/furnishing (P18). -/
  consumerConsented : Bool := false
  /-- For kind other: the information is adverse to the consumer. All other kinds except medicalInformation are treated as adverse for (d). -/
  isAdverse : Bool := true
  deriving DecidableEq, Repr

/-- A consumer credit report and related facts. -/
structure Case where
  /-- Date of the report. -/
  reportDate : Date := {}
  /-- Items of information the report would contain. -/
  items : List ReportItem := []
  /-- The report contains information about a Title 11 bankruptcy case of the consumer (P14). -/
  reportHasBankruptcyCase : Bool := false
  /-- The chapter of Title 11 can be ascertained from what the source provided (P14). -/
  chapterAscertainable : Bool := false
  /-- A furnisher notified the agency that an open-end credit account was closed by the consumer (P16). -/
  furnisherNotifiedClosedByConsumer : Bool := false
  /-- The account is open-end credit (false for demand deposit accounts such as checking, money market or share draft) (P17). -/
  accountIsOpenEnd : Bool := true
  /-- The report is issued after the notice and includes information about that account (P16). -/
  reportIncludesAccountInfo : Bool := false
  /-- Information exists about the consumer's failure to pay overdue child or spousal support (P19). -/
  supportInfoExists : Bool := false
  /-- That information was provided to the agency under Section 4752 (P19). -/
  supportInfoProvidedUnder4752 : Bool := false
  /-- That information was provided to the agency and verified by another federal, state or local governmental agency (P19). -/
  supportInfoVerifiedByGovAgency : Bool := false
  deriving DecidableEq, Repr

/-- Leap year test. -/
def isLeap (y : Nat) : Bool := (y % 4 == 0) && ((y % 100 != 0) || (y % 400 == 0))

/-- Days in a month. -/
def daysInMonth (y m : Nat) : Nat :=
  if m == 2 then (if isLeap y then 29 else 28)
  else if m == 4 || m == 6 || m == 9 || m == 11 then 30
  else 31

/-- The next calendar day. -/
def nextDay (d : Date) : Date :=
  if d.day < daysInMonth d.year d.month then { d with day := d.day + 1 }
  else if d.month < 12 then { d with month := d.month + 1, day := 1 }
  else { year := d.year + 1, month := 1, day := 1 }

/-- Add a number of days. -/
def addDays (d : Date) : Nat → Date
  | 0 => d
  | n + 1 => nextDay (addDays d n)

/-- Add whole years (same month and day). -/
def addYears (d : Date) (n : Nat) : Date := { d with year := d.year + n }

/-- a is strictly later than b. -/
def dateGt (a b : Date) : Bool :=
  decide (a.year > b.year) ||
  (decide (a.year = b.year) &&
    (decide (a.month > b.month) ||
      (decide (a.month = b.month) && decide (a.day > b.day))))

/-- The report date is more than n years after the start date. -/
def olderThan (report start : Date) (n : Nat) : Bool := dateGt report (addYears start n)

/-- Whether the unlawful detainer counts as won by the lessor (P05, P06). -/
def lessorPrevailed (o : UDOutcome) : Bool :=
  match o with
  | UDOutcome.lessorDefaultJudgment => true
  | UDOutcome.lessorSummaryJudgment => true
  | UDOutcome.lessorTrialJudgment => true
  | UDOutcome.settlementReportable => true
  | UDOutcome.settlementOther => false
  | UDOutcome.otherResult => false

/-- Whether the item counts as adverse information for subdivision (d). -/
def isAdverseItem (i : ReportItem) : Bool :=
  match i.kind with
  | ItemKind.medicalInformation => false
  | ItemKind.other => i.isAdverse
  | _ => true

/-- Whether one item may not be included in a report dated r. -/
/- (a) "(1) Bankruptcies that, from the date of the order for relief, antedate the report by more than 10 years.
   (2) Suits and judgments that, from the date of entry or renewal, antedate the report by more than seven years or
   until the governing statute of limitations has expired, whichever is the longer period.
   (3) Unlawful detainer actions, unless the lessor was the prevailing party. ... (4) Paid tax liens that, from the date
   of payment, antedate the report by more than seven years. (5) Accounts placed for collection or charged to profit and
   loss that antedate the report by more than seven years. (6) Records of arrest, indictment, information, misdemeanor
   complaint, or conviction of a crime that, from the date of disposition, release, or parole, antedate the report by
   more than seven years. These items ... shall no longer be reported if ... a full pardon has been granted, or ... a
   conviction did not result. (7) Medical debt. (8) Any other adverse information that antedates the report by more than
   seven years."
   (b) the seven-year period for collection items starts "upon the expiration of the 180-day period beginning on the
   date of the commencement of the delinquency". I read the period as ending after 180 days, so it starts on the
   delinquency date plus 180 days.
   (d) "A consumer credit report shall not include any adverse information concerning a consumer antedating the report
   by more than 10 years or that otherwise is prohibited".
   (f) medical information needs the consumer's consent.
   Unpaid tax liens and lessor-won unlawful detainers are "other adverse information" under (8), so they use the
   seven-year test from clockDate. -/
def itemProhibited (r : Date) (i : ReportItem) : Bool :=
  let byKind : Bool :=
    match i.kind with
    | ItemKind.bankruptcy => olderThan r i.clockDate 10
    | ItemKind.suitOrJudgment =>
        olderThan r i.clockDate 7 &&
          (match i.limitationsExpiryDate with
           | none => true
           | some e => dateGt r e)
    | ItemKind.unlawfulDetainer => !(lessorPrevailed i.udOutcome) || olderThan r i.clockDate 7
    | ItemKind.taxLien => olderThan r i.clockDate 7
    | ItemKind.collectionOrChargeOff => olderThan r (addDays i.originalEventDate 180) 7
    | ItemKind.criminalRecord =>
        olderThan r i.clockDate 7 || (i.isConviction && i.fullPardonGranted) ||
          (!i.isConviction && i.noConvictionResulted)
    | ItemKind.medicalDebt => true
    | ItemKind.medicalInformation => !i.consumerConsented
    | ItemKind.other => i.isAdverse && olderThan r i.clockDate 7
  byKind || (isAdverseItem i && olderThan r i.originalEventDate 10)

/-- Number of items in the report that may NOT be included: those barred by (a)(1)-(8) (age limits with their start dates, unlawful detainer not won by lessor, medical debt, pardon/no-conviction), by (d) (adverse information more than 10 years old by originalEventDate), or medical information without consent (f). Does NOT cover the other duties (c), (e), (g). -/
/- (a) "No consumer credit reporting agency shall make any consumer credit report containing any of the following items
   of information" (see itemProhibited), (d) and (f). -/
def prohibitedItemCount (c : Case) : Nat :=
  (c.items.filter (fun i => itemProhibited c.reportDate i)).length

/-- 1 if the report must identify the Title 11 chapter under (c); 0 otherwise. -/
/- (c) "shall include an identification of the chapter of Title 11 ... if that can be ascertained". -/
def mustIdentifyBankruptcyChapter (c : Case) : Nat :=
  if c.reportHasBankruptcyCase && c.chapterAscertainable then 1 else 0

/-- 1 if the report must indicate that the consumer closed the open-end account under (e); 0 otherwise. -/
/- (e) "If a consumer credit reporting agency is notified by a furnisher of credit information that an open-end credit
   account of the consumer has been closed by the consumer, any consumer credit report thereafter issued ... and that
   includes information respecting that account, shall indicate the fact that the consumer has closed the account."
   "open-end credit account" does not include any demand deposit account. -/
def mustIndicateAccountClosedByConsumer (c : Case) : Nat :=
  if c.furnisherNotifiedClosedByConsumer && c.accountIsOpenEnd && c.reportIncludesAccountInfo then 1 else 0

/-- 1 if the report must include the information on failure to pay overdue child or spousal support under (g); 0 otherwise. -/
/- (g) "shall include ... information, if any, on the failure of the consumer to pay overdue child or spousal support,
   where the information either was provided ... pursuant to Section 4752 or has been provided ... and verified by
   another federal, state, or local governmental agency." -/
def mustIncludeSupportNonpayment (c : Case) : Nat :=
  if c.supportInfoExists && (c.supportInfoProvidedUnder4752 || c.supportInfoVerifiedByGovAgency) then 1 else 0

def rep : Date := { year := 2025, month := 6, day := 1 }

-- bankruptcy: exactly 10 years, one day over
#guard itemProhibited rep { kind := ItemKind.bankruptcy, clockDate := { year := 2015, month := 6, day := 1 } } == false
#guard itemProhibited rep { kind := ItemKind.bankruptcy, clockDate := { year := 2015, month := 5, day := 31 } } == true
-- suit: exactly 7 years, one over, limitations later or earlier
#guard itemProhibited rep { kind := ItemKind.suitOrJudgment, clockDate := { year := 2018, month := 6, day := 1 } } == false
#guard itemProhibited rep { kind := ItemKind.suitOrJudgment, clockDate := { year := 2018, month := 5, day := 31 } } == true
#guard itemProhibited rep { kind := ItemKind.suitOrJudgment, clockDate := { year := 2018, month := 5, day := 31 }, limitationsExpiryDate := some { year := 2026 } } == false
#guard itemProhibited rep { kind := ItemKind.suitOrJudgment, clockDate := { year := 2018, month := 5, day := 31 }, limitationsExpiryDate := some { year := 2025, month := 5, day := 31 } } == true
-- unlawful detainer
#guard itemProhibited rep { kind := ItemKind.unlawfulDetainer, udOutcome := UDOutcome.settlementOther } == true
#guard itemProhibited rep { kind := ItemKind.unlawfulDetainer, udOutcome := UDOutcome.lessorTrialJudgment } == false
#guard itemProhibited rep { kind := ItemKind.unlawfulDetainer, udOutcome := UDOutcome.settlementReportable } == false
#guard itemProhibited rep { kind := ItemKind.unlawfulDetainer, udOutcome := UDOutcome.lessorDefaultJudgment, clockDate := { year := 2018, month := 5, day := 31 } } == true
-- collection: delinquency 2017-12-03 plus 180 days is 2018-06-01, plus 7 years is exactly the report date
#guard itemProhibited rep { kind := ItemKind.collectionOrChargeOff, originalEventDate := { year := 2017, month := 12, day := 3 } } == false
#guard itemProhibited rep { kind := ItemKind.collectionOrChargeOff, originalEventDate := { year := 2017, month := 12, day := 2 } } == true
-- criminal
#guard itemProhibited rep { kind := ItemKind.criminalRecord, isConviction := true, fullPardonGranted := true } == true
#guard itemProhibited rep { kind := ItemKind.criminalRecord, isConviction := false, noConvictionResulted := true } == true
#guard itemProhibited rep { kind := ItemKind.criminalRecord, isConviction := true, noConvictionResulted := true } == false
#guard itemProhibited rep { kind := ItemKind.criminalRecord } == false
-- medical
#guard itemProhibited rep { kind := ItemKind.medicalDebt } == true
#guard itemProhibited rep { kind := ItemKind.medicalInformation } == true
#guard itemProhibited rep { kind := ItemKind.medicalInformation, consumerConsented := true } == false
-- other adverse information and the 10-year rule in (d)
#guard itemProhibited rep { kind := ItemKind.other, clockDate := { year := 2018, month := 5, day := 31 } } == true
#guard itemProhibited rep { kind := ItemKind.other, isAdverse := false, clockDate := { year := 2000 } } == false
#guard itemProhibited rep { kind := ItemKind.other, clockDate := { year := 2025 }, originalEventDate := { year := 2015, month := 6, day := 1 } } == false
#guard itemProhibited rep { kind := ItemKind.other, clockDate := { year := 2025 }, originalEventDate := { year := 2015, month := 5, day := 31 } } == true
#guard itemProhibited rep { kind := ItemKind.taxLien, taxLienPaid := true, clockDate := { year := 2018, month := 5, day := 31 } } == true
#guard prohibitedItemCount { reportDate := rep, items := [{ kind := ItemKind.medicalDebt }, { kind := ItemKind.other }, { kind := ItemKind.medicalInformation }] } == 2
#guard prohibitedItemCount { reportDate := rep } == 0
#guard mustIdentifyBankruptcyChapter { reportHasBankruptcyCase := true, chapterAscertainable := true } == 1
#guard mustIdentifyBankruptcyChapter { reportHasBankruptcyCase := true } == 0
#guard mustIndicateAccountClosedByConsumer { furnisherNotifiedClosedByConsumer := true, reportIncludesAccountInfo := true } == 1
#guard mustIndicateAccountClosedByConsumer { furnisherNotifiedClosedByConsumer := true, reportIncludesAccountInfo := true, accountIsOpenEnd := false } == 0
#guard mustIndicateAccountClosedByConsumer { furnisherNotifiedClosedByConsumer := true } == 0
#guard mustIncludeSupportNonpayment { supportInfoExists := true, supportInfoProvidedUnder4752 := true } == 1
#guard mustIncludeSupportNonpayment { supportInfoExists := true, supportInfoVerifiedByGovAgency := true } == 1
#guard mustIncludeSupportNonpayment { supportInfoExists := true } == 0
#guard mustIncludeSupportNonpayment { supportInfoProvidedUnder4752 := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- empty report (P01): no items
#guard (prohibitedItemCount {} == 0)

-- bankruptcy exactly 10 years (P02 P15): not more than 10 years
#guard (prohibitedItemCount {reportDate := ⟨2025, 1, 1⟩, items := [{kind := .bankruptcy, originalEventDate := ⟨2015, 1, 1⟩, clockDate := ⟨2015, 1, 1⟩}]} == 0)

-- bankruptcy 10 years and 1 day (P02): more than 10 years
#guard (prohibitedItemCount {reportDate := ⟨2025, 1, 2⟩, items := [{kind := .bankruptcy, originalEventDate := ⟨2015, 1, 1⟩, clockDate := ⟨2015, 1, 1⟩}]} == 1)

-- bankruptcy 10 years less 1 day (P02): under 10 years; 7-year rule does not apply to bankruptcies
#guard (prohibitedItemCount {reportDate := ⟨2024, 12, 31⟩, items := [{kind := .bankruptcy, originalEventDate := ⟨2015, 1, 1⟩, clockDate := ⟨2015, 1, 1⟩}]} == 0)

-- judgment 7.5 years, no limitations date (P03): more than seven years from entry
#guard (prohibitedItemCount {reportDate := ⟨2025, 1, 1⟩, items := [{kind := .suitOrJudgment, originalEventDate := ⟨2017, 6, 1⟩, clockDate := ⟨2017, 6, 1⟩}]} == 1)

-- judgment 7.5 years, limitations not expired (P03): statute of limitations is the longer period and has not expired
#guard (prohibitedItemCount {reportDate := ⟨2025, 1, 1⟩, items := [{kind := .suitOrJudgment, originalEventDate := ⟨2017, 6, 1⟩, clockDate := ⟨2017, 6, 1⟩, limitationsExpiryDate := some ⟨2026, 1, 1⟩}]} == 0)

-- judgment 7.5 years, limitations expired earlier (P03): seven years is longer and has passed
#guard (prohibitedItemCount {reportDate := ⟨2025, 1, 1⟩, items := [{kind := .suitOrJudgment, originalEventDate := ⟨2017, 6, 1⟩, clockDate := ⟨2017, 6, 1⟩, limitationsExpiryDate := some ⟨2020, 1, 1⟩}]} == 1)

-- UD default judgment for lessor (P04 P05): lessor prevailed
#guard (prohibitedItemCount {reportDate := ⟨2025, 1, 1⟩, items := [{kind := .unlawfulDetainer, originalEventDate := ⟨2024, 1, 1⟩, clockDate := ⟨2024, 1, 1⟩, udOutcome := .lessorDefaultJudgment}]} == 0)

-- UD reportable settlement (P04 P05): written settlement says it may be reported
#guard (prohibitedItemCount {reportDate := ⟨2025, 1, 1⟩, items := [{kind := .unlawfulDetainer, originalEventDate := ⟨2024, 1, 1⟩, clockDate := ⟨2024, 1, 1⟩, udOutcome := .settlementReportable}]} == 0)

-- UD other settlement (P04 P06): other settlement: lessor not prevailing
#guard (prohibitedItemCount {reportDate := ⟨2025, 1, 1⟩, items := [{kind := .unlawfulDetainer, originalEventDate := ⟨2024, 1, 1⟩, clockDate := ⟨2024, 1, 1⟩, udOutcome := .settlementOther}]} == 1)

-- UD other result and trial judgment (P04 P05): only the non-lessor outcome is barred
#guard (prohibitedItemCount {reportDate := ⟨2025, 1, 1⟩, items := [{kind := .unlawfulDetainer, originalEventDate := ⟨2024, 1, 1⟩, clockDate := ⟨2024, 1, 1⟩, udOutcome := .otherResult}, {kind := .unlawfulDetainer, originalEventDate := ⟨2024, 1, 1⟩, clockDate := ⟨2024, 1, 1⟩, udOutcome := .lessorTrialJudgment}]} == 1)

-- paid tax lien 7.5 years after payment (P07): more than seven years from payment
#guard (prohibitedItemCount {reportDate := ⟨2025, 1, 1⟩, items := [{kind := .taxLien, taxLienPaid := true, originalEventDate := ⟨2017, 6, 1⟩, clockDate := ⟨2017, 6, 1⟩}]} == 1)

-- paid tax lien 6.5 years after payment (P07): under seven years
#guard (prohibitedItemCount {reportDate := ⟨2025, 1, 1⟩, items := [{kind := .taxLien, taxLienPaid := true, originalEventDate := ⟨2018, 6, 1⟩, clockDate := ⟨2018, 6, 1⟩}]} == 0)

-- unpaid tax lien over 10 years (P15): (d): adverse information more than 10 years old
#guard (prohibitedItemCount {reportDate := ⟨2025, 1, 1⟩, items := [{kind := .taxLien, originalEventDate := ⟨2014, 6, 1⟩, clockDate := ⟨2014, 6, 1⟩}]} == 1)

-- collection, delinquency Jan 2017 (P08 P12): seven years from about mid-2017 ended mid-2024
#guard (prohibitedItemCount {reportDate := ⟨2025, 1, 1⟩, items := [{kind := .collectionOrChargeOff, originalEventDate := ⟨2017, 1, 1⟩}]} == 1)

-- collection, delinquency Dec 2017 (180 days matter) (P08 P12): clock starts about 2018-05-30, seven years ends about 2025-05-30
#guard (prohibitedItemCount {reportDate := ⟨2025, 1, 1⟩, items := [{kind := .collectionOrChargeOff, originalEventDate := ⟨2017, 12, 1⟩}]} == 0)

-- pardoned conviction, recent (P09 P10): pardoned conviction barred; unpardoned recent one allowed
#guard (prohibitedItemCount {reportDate := ⟨2025, 1, 1⟩, items := [{kind := .criminalRecord, isConviction := true, fullPardonGranted := true, originalEventDate := ⟨2022, 1, 1⟩, clockDate := ⟨2022, 1, 1⟩}, {kind := .criminalRecord, isConviction := true, originalEventDate := ⟨2022, 1, 1⟩, clockDate := ⟨2022, 1, 1⟩}]} == 1)

-- arrest without conviction, and old arrest (P09 P10): no conviction resulted barred; over seven years barred; recent pending arrest allowed
#guard (prohibitedItemCount {reportDate := ⟨2025, 1, 1⟩, items := [{kind := .criminalRecord, noConvictionResulted := true, originalEventDate := ⟨2023, 1, 1⟩, clockDate := ⟨2023, 1, 1⟩}, {kind := .criminalRecord, originalEventDate := ⟨2017, 6, 1⟩, clockDate := ⟨2017, 6, 1⟩}, {kind := .criminalRecord, originalEventDate := ⟨2023, 1, 1⟩, clockDate := ⟨2023, 1, 1⟩}]} == 2)

-- medical debt and medical information (P11 P18): medical debt always barred; medical info barred without consent only
#guard (prohibitedItemCount {reportDate := ⟨2025, 1, 1⟩, items := [{kind := .medicalDebt, originalEventDate := ⟨2024, 6, 1⟩, clockDate := ⟨2024, 6, 1⟩}, {kind := .medicalInformation}, {kind := .medicalInformation, consumerConsented := true}]} == 2)

-- other adverse vs non-adverse (P11 P15): adverse over seven years barred; recent adverse and non-adverse allowed
#guard (prohibitedItemCount {reportDate := ⟨2025, 1, 1⟩, items := [{originalEventDate := ⟨2017, 6, 1⟩, clockDate := ⟨2017, 6, 1⟩}, {originalEventDate := ⟨2022, 6, 1⟩, clockDate := ⟨2022, 6, 1⟩}, {isAdverse := false, originalEventDate := ⟨2000, 1, 1⟩, clockDate := ⟨2000, 1, 1⟩}]} == 1)

-- bankruptcy chapter (P14): required only if bankruptcy reported and chapter ascertainable
#guard (mustIdentifyBankruptcyChapter {reportHasBankruptcyCase := true, chapterAscertainable := true} == 1 && mustIdentifyBankruptcyChapter {reportHasBankruptcyCase := true} == 0 && mustIdentifyBankruptcyChapter {chapterAscertainable := true} == 0)

-- closed open-end account (P16): notice, open-end, and report includes the account
#guard (mustIndicateAccountClosedByConsumer {furnisherNotifiedClosedByConsumer := true, reportIncludesAccountInfo := true} == 1 && mustIndicateAccountClosedByConsumer {furnisherNotifiedClosedByConsumer := true} == 0 && mustIndicateAccountClosedByConsumer {reportIncludesAccountInfo := true} == 0)

-- closed demand deposit account (P16 P17): demand deposit accounts are not open-end credit accounts
#guard (mustIndicateAccountClosedByConsumer {furnisherNotifiedClosedByConsumer := true, reportIncludesAccountInfo := true, accountIsOpenEnd := false} == 0)

-- support nonpayment (P19): either source suffices; neither, or no info, no duty
#guard (mustIncludeSupportNonpayment {supportInfoExists := true, supportInfoProvidedUnder4752 := true} == 1 && mustIncludeSupportNonpayment {supportInfoExists := true, supportInfoVerifiedByGovAgency := true} == 1 && mustIncludeSupportNonpayment {supportInfoExists := true} == 0 && mustIncludeSupportNonpayment {} == 0)

end CaliforniaLaw.CIV.S1785_13
