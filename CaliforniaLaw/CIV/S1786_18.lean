/-!
# Civil Code § 1786.18

Status: **passed**

## The law

Stats. 2024, Ch. 520, Sec. 5 (SB 1061, 2023-24 session). In force from 2025-01-01.

**P01** (a) Except as authorized under subdivision (b), an investigative consumer reporting agency may not make or furnish any investigative consumer report containing any of the following items of information:

**P02** (1) Bankruptcies that, from the date of the order for relief, antedate the report by more than 10 years.

**P03** (2) Suits that, from the date of filing, and satisfied judgments that, from the date of entry, antedate the report by more than seven years.

**P04** (3) Unsatisfied judgments that, from the date of entry, antedate the report by more than seven years.

**P05** (4) Unlawful detainer actions where the defendant was the prevailing party or where the action is resolved by settlement agreement.

**P06** (5) Paid tax liens that, from the date of payment, antedate the report by more than seven years.

**P07** (6) Accounts placed for collection or charged to profit and loss that antedate the report by more than seven years.

**P08** (7) Records of arrest, indictment, information, misdemeanor complaint, or conviction of a crime that, from the date of disposition, release, or parole, antedate the report by more than seven years.

**P09** These items of information shall no longer be reported if at any time it is learned that, in the case of a conviction, a full pardon
has been granted or, in the case of an arrest, indictment, information, or misdemeanor complaint, a conviction did not result; except that records of arrest, indictment, information, or misdemeanor complaints may be reported pending pronouncement of judgment on the particular subject matter of those records.

**P10** (8) Any other adverse information that antedates the report by more than seven years.

**P11** (9) Medical debt, as defined in Section 1785.3.

**P12** (b) The provisions of subdivision (a) are not applicable in either of the following circumstances:

**P13** (1) If the investigative consumer report is to be used in the underwriting of life insurance involving, or that may reasonably be
expected to involve, an amount of two hundred fifty thousand dollars ($250,000) or more.

**P14** (2) If the investigative consumer report is to be used by an employer who is explicitly required by a governmental regulatory agency to check for records that are prohibited by subdivision (a) when the employer is reviewing a consumer’s qualification for employment.

**P15** (c) Except as otherwise provided in Section 1786.28, an investigative consumer reporting agency shall not furnish an investigative consumer report that includes information that is a matter of public record and that relates to an arrest, indictment, conviction, civil judicial action, tax lien, or outstanding judgment, unless the agency has verified the accuracy of the information during the 30-day period ending on the date on
which the report is furnished.

**P16** (d) An investigative consumer reporting agency shall not prepare or furnish an investigative consumer report on a consumer that contains information that is adverse to the interest of the consumer and that is obtained through a personal interview with a neighbor, friend, or associate of the consumer or with another person with whom the consumer is acquainted or who has knowledge of the item of information, unless either (1) the investigative consumer reporting agency has followed reasonable procedures to obtain confirmation of the information, from an additional source that has independent and direct knowledge of the information, or (2) the person interviewed is the best possible source of the information.
-/

/-!
## Choices made where the text is open

- P09: "These items of information" could mean only the criminal records of (a)(7), or all items (1)-(8). I applied it to criminal records only.
- P09: I read the pending-judgment exception as lifting only the pardon/no-conviction bar, not the seven-year bar of (a)(7).
- P05: an unlawful detainer that the defendant did not win and that was not settled is treated as not barred. It could instead count as "other adverse information" under (a)(8) with a seven-year limit.
- P08: the "date of disposition, release, or parole" is taken as the single date field in the header; which of several dates applies is not modelled.
- P07/P10: the header gives one date per item; "antedate the report" for collection accounts and other adverse items is counted from that date.
- P02-P10: month and day arithmetic treats "more than N years" as strictly later than the same calendar day N years on; 29 February cases are not specially handled.
- P12-P14: (b) lifts only subdivision (a); (c) and (d) still apply in the exempt cases. Please confirm.
- P15: the header flag section1786_28Applies is applied to every item; which items 1786.28 affects is outside this section.
- Header: no fact says whether an item is "adverse" for kind otherAdverse or whether an interviewed item is adverse; the model assumes they are.
- Whether the P09 bar (pardoned conviction, arrest without conviction) is part of subdivision (a) and so lifted by the (b) exceptions for life insurance or regulated employers.
- An arrest record with no conviction flagged but judgment still pending: the flags conflict ("conviction did not result" vs "pending pronouncement").
- Whether an unlawful detainer the plaintiff won, older than seven years, counts as "other adverse information" under P10.
- Dates on February 29 measured against a non-leap anniversary year.
-/

/-!
## Points a checker marked as unclear or missing

- P08 uses 'the date of disposition, release, or parole' but the code allows only one date per item. When these dates differ, which one controls is left to whoever supplies the input.
- the code applies the P09 'pending pronouncement of judgment' exception only to the P09 bar, not to the seven-year bar. This is a fair reading.
- the code treats subdivision (b) as lifting (a) only, not (c) or (d). This matches the text 'The provisions of subdivision (a) are not applicable'.
- an unlawful detainer that the defendant neither won nor settled is treated as 'other adverse information' under P10 and barred after 7 years. That's a fair reading.
- the P09 pending-judgment exception lets a non-conviction record be reported only within the 7-year window. The code doesn't let the exception override the age limit in P08. That's a fair reading.
- the age test adds N to the year and compares calendar dates. Feb 29 dates produce a non-existent anniversary date, but the comparison still behaves reasonably.
- all interviewItems are assumed to be adverse information obtained through a personal interview with a listed kind of person. There is no field to mark non-adverse or non-interview information. Callers have to leave such information out of the list.
-/

namespace CaliforniaLaw.CIV.S1786_18

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2000
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of information in a report (P02-P11). -/
inductive Kind where
  /-- Bankruptcy; date is the date of the order for relief (P02). -/
  | bankruptcy
  /-- Suit; date is the date of filing (P03). -/
  | suit
  /-- Satisfied judgment; date is the date of entry (P03). -/
  | satisfiedJudgment
  /-- Unsatisfied judgment; date is the date of entry (P04). -/
  | unsatisfiedJudgment
  /-- Unlawful detainer action (P05). -/
  | unlawfulDetainer
  /-- Paid tax lien; date is the date of payment (P06). -/
  | paidTaxLien
  /-- Account placed for collection or charged to profit and loss (P07). -/
  | collectionAccount
  /-- Record of arrest, indictment, information, misdemeanor complaint, or conviction; date is disposition, release, or parole (P08). -/
  | criminalRecord
  /-- Any other adverse information (P10). -/
  | otherAdverse
  /-- Medical debt as defined in Section 1785.3 (P11). -/
  | medicalDebt
  deriving DecidableEq, Repr

/-- One item of information in an investigative consumer report. -/
structure Item where
  /-- Kind of item (P02-P11). -/
  kind : Kind := Kind.otherAdverse
  /-- The date from which age is counted, per the kind (P02-P08, P10). -/
  date : Date := {}
  /-- For an unlawful detainer: defendant prevailed or the action was resolved by settlement agreement (P05). -/
  detainerDefendantWonOrSettled : Bool := false
  /-- For a conviction record: a full pardon has been granted (P09). -/
  pardoned : Bool := false
  /-- For an arrest, indictment, information or misdemeanor complaint record: a conviction did not result (P09). -/
  noConviction : Bool := false
  /-- For such an arrest/indictment/information/complaint record: judgment is still pending pronouncement (P09). -/
  judgmentPending : Bool := false
  /-- The item is public-record information relating to an arrest, indictment, conviction, civil judicial action, tax lien, or outstanding judgment (P15). -/
  isPublicRecordOfListedType : Bool := false
  /-- The agency verified its accuracy during the 30 days ending on the day the report is furnished (P15). -/
  verifiedWithin30Days : Bool := false
  deriving DecidableEq, Repr

/-- An adverse item obtained through personal interview of a neighbor, friend, associate or acquaintance (P16). -/
structure InterviewItem where
  /-- The agency followed reasonable procedures to get confirmation from an additional source with independent and direct knowledge (P16). -/
  confirmedByAdditionalSource : Bool := false
  /-- The person interviewed is the best possible source (P16). -/
  bestPossibleSource : Bool := false
  deriving DecidableEq, Repr

/-- Facts about an investigative consumer report to be furnished (P01-P16). -/
structure Case where
  /-- Date of the report (P02-P08). -/
  reportDate : Date := {}
  /-- Items of information in the report (P01-P11, P15). -/
  items : List Item := []
  /-- Adverse items obtained through personal interviews (P16). -/
  interviewItems : List InterviewItem := []
  /-- The report is to be used in underwriting life insurance of $250,000 or more (25,000,000 cents) or that may reasonably be expected to involve that amount (P13). -/
  lifeInsuranceUnderwritingAtLeast250k : Bool := false
  /-- The report is to be used by an employer explicitly required by a governmental regulatory agency to check for the records prohibited by subdivision (a), in reviewing qualification for employment (P14). -/
  employerRequiredByRegulator : Bool := false
  /-- Section 1786.28 provides otherwise for the verification rule of subdivision (c) (P15). -/
  section1786_28Applies : Bool := false
  deriving DecidableEq, Repr

/-- Helper: date a is strictly earlier than date b. -/
def dateLt (a b : Date) : Bool :=
  decide (a.year < b.year) || (a.year == b.year &&
    (decide (a.month < b.month) || (a.month == b.month && decide (a.day < b.day))))

-- "antedate the report by more than N years": the item date plus N years is strictly before the report
-- date. Exactly N years old is therefore still reportable.
def olderThan (report d : Date) (n : Nat) : Bool :=
  dateLt { d with year := d.year + n } report

-- Whether subdivision (a) bars this item (ignoring the (b) exceptions).
-- (1) bankruptcies > 10 years; (2),(3) suits, satisfied and unsatisfied judgments > 7 years;
-- (4) unlawful detainer won by defendant or settled (no age limit); (5) paid tax liens > 7 years;
-- (6) collection accounts > 7 years; (7) criminal records > 7 years; (8) other adverse > 7 years;
-- (9) medical debt. P09: "no longer be reported if ... a full pardon has been granted or ... a conviction
-- did not result; except that records ... may be reported pending pronouncement of judgment".
def itemBarred (report : Date) (i : Item) : Bool :=
  match i.kind with
  | Kind.bankruptcy => olderThan report i.date 10
  | Kind.suit => olderThan report i.date 7
  | Kind.satisfiedJudgment => olderThan report i.date 7
  | Kind.unsatisfiedJudgment => olderThan report i.date 7
  | Kind.unlawfulDetainer =>
    -- (4) bars these at any age; any other unlawful detainer is not listed in (1)-(7), so it is
    -- "other adverse information" under (8), barred when older than seven years.
    i.detainerDefendantWonOrSettled || olderThan report i.date 7
  | Kind.paidTaxLien => olderThan report i.date 7
  | Kind.collectionAccount => olderThan report i.date 7
  | Kind.criminalRecord =>
    olderThan report i.date 7 || i.pardoned || (i.noConviction && !i.judgmentPending)
  | Kind.otherAdverse => olderThan report i.date 7
  | Kind.medicalDebt => true

/-- Whether the agency may furnish the report as it stands (true) or not (false) under all of subdivisions (a), (c) and (d). Does not cover other sections. -/
-- (a) "Except as authorized under subdivision (b), an investigative consumer reporting agency may not
-- make or furnish any investigative consumer report containing any of the following items".
-- (b) "The provisions of subdivision (a) are not applicable in either of the following circumstances:
-- (1) life insurance of $250,000 or more; (2) employer explicitly required by a governmental regulatory
-- agency to check for records prohibited by subdivision (a)." Either one lifts all of (a).
-- (c) "Except as otherwise provided in Section 1786.28, ... shall not furnish ... public record ...
-- unless the agency has verified the accuracy of the information during the 30-day period".
-- (d) "shall not ... furnish [adverse personal-interview information] unless either (1) ... confirmation
-- ... from an additional source ... or (2) the person interviewed is the best possible source".
-- All three subdivisions must be satisfied.
def mayFurnishReport (c : Case) : Bool :=
  let aOk := c.lifeInsuranceUnderwritingAtLeast250k || c.employerRequiredByRegulator
    || c.items.all (fun i => !(itemBarred c.reportDate i))
  let cOk := c.items.all (fun i =>
    !i.isPublicRecordOfListedType || c.section1786_28Applies || i.verifiedWithin30Days)
  let dOk := c.interviewItems.all (fun j => j.confirmedByAdditionalSource || j.bestPossibleSource)
  aOk && cOk && dOk

#guard mayFurnishReport { reportDate := { year := 2024, month := 6, day := 15 }, items := [{ kind := Kind.bankruptcy, date := { year := 2014, month := 6, day := 15 } }] } = true
#guard mayFurnishReport { reportDate := { year := 2024, month := 6, day := 15 }, items := [{ kind := Kind.bankruptcy, date := { year := 2014, month := 6, day := 14 } }] } = false
#guard mayFurnishReport { reportDate := { year := 2024, month := 6, day := 15 }, items := [{ kind := Kind.suit, date := { year := 2017, month := 6, day := 15 } }] } = true
#guard mayFurnishReport { reportDate := { year := 2024, month := 6, day := 15 }, items := [{ kind := Kind.unsatisfiedJudgment, date := { year := 2017, month := 6, day := 14 } }] } = false
#guard mayFurnishReport { reportDate := { year := 2024, month := 6, day := 15 }, items := [{ kind := Kind.otherAdverse, date := { year := 2017, month := 1, day := 1 } }] } = false
#guard mayFurnishReport { reportDate := { year := 2024, month := 6, day := 15 }, items := [{ kind := Kind.medicalDebt, date := { year := 2024, month := 1, day := 1 } }] } = false
#guard mayFurnishReport { reportDate := { year := 2024, month := 6, day := 15 }, lifeInsuranceUnderwritingAtLeast250k := true, items := [{ kind := Kind.medicalDebt, date := { year := 2024, month := 1, day := 1 } }] } = true
#guard mayFurnishReport { reportDate := { year := 2024, month := 6, day := 15 }, items := [{ kind := Kind.unlawfulDetainer, detainerDefendantWonOrSettled := true, date := { year := 2024, month := 1, day := 1 } }] } = false
#guard mayFurnishReport { reportDate := { year := 2025, month := 6, day := 15 }, items := [{ kind := Kind.unlawfulDetainer, date := { year := 2010, month := 1, day := 1 } }] } = false
#guard mayFurnishReport { reportDate := { year := 2025, month := 6, day := 15 }, items := [{ kind := Kind.unlawfulDetainer, date := { year := 2018, month := 6, day := 15 } }] } = true
#guard mayFurnishReport { reportDate := { year := 2024, month := 6, day := 15 }, items := [{ kind := Kind.criminalRecord, date := { year := 2023, month := 1, day := 1 }, pardoned := true }] } = false
#guard mayFurnishReport { reportDate := { year := 2024, month := 6, day := 15 }, items := [{ kind := Kind.criminalRecord, date := { year := 2023, month := 1, day := 1 }, noConviction := true, judgmentPending := true }] } = true
#guard mayFurnishReport { reportDate := { year := 2024, month := 6, day := 15 }, items := [{ kind := Kind.criminalRecord, date := { year := 2023, month := 1, day := 1 }, isPublicRecordOfListedType := true }] } = false
#guard mayFurnishReport { reportDate := { year := 2024, month := 6, day := 15 }, section1786_28Applies := true, items := [{ kind := Kind.criminalRecord, date := { year := 2023, month := 1, day := 1 }, isPublicRecordOfListedType := true }] } = true
#guard mayFurnishReport { interviewItems := [{ }] } = false
#guard mayFurnishReport { interviewItems := [{ bestPossibleSource := true }] } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- empty report (P01): nothing prohibited
#guard (mayFurnishReport {} == true)

-- bankruptcy exactly 10 years (P01 P02): not more than 10 years
#guard (mayFurnishReport {reportDate := {year := 2020, month := 3, day := 15}, items := [{kind := Kind.bankruptcy, date := {year := 2010, month := 3, day := 15}}]} == true)

-- bankruptcy 10 years and 1 day (P01 P02): more than 10 years
#guard (mayFurnishReport {reportDate := {year := 2020, month := 3, day := 15}, items := [{kind := Kind.bankruptcy, date := {year := 2010, month := 3, day := 14}}]} == false)

-- bankruptcy 8 years old (P02 P10): bankruptcy has its own 10-year limit; P10 covers only other information
#guard (mayFurnishReport {reportDate := {year := 2020, month := 3, day := 15}, items := [{kind := Kind.bankruptcy, date := {year := 2012, month := 3, day := 15}}]} == true)

-- suit 7 years and 1 day (P01 P03): more than seven years
#guard (mayFurnishReport {reportDate := {year := 2020, month := 3, day := 15}, items := [{kind := Kind.suit, date := {year := 2013, month := 3, day := 14}}]} == false)

-- satisfied judgment over 7 years (P01 P03): more than seven years from entry
#guard (mayFurnishReport {reportDate := {year := 2020, month := 3, day := 15}, items := [{kind := Kind.satisfiedJudgment, date := {year := 2012, month := 1, day := 1}}]} == false)

-- unsatisfied judgment over 7 years (P01 P04): more than seven years
#guard (mayFurnishReport {reportDate := {year := 2020, month := 3, day := 15}, items := [{kind := Kind.unsatisfiedJudgment, date := {year := 2013, month := 3, day := 14}}]} == false)

-- unlawful detainer defendant won, recent (P01 P05): barred regardless of age
#guard (mayFurnishReport {reportDate := {year := 2020, month := 3, day := 15}, items := [{kind := Kind.unlawfulDetainer, date := {year := 2020, month := 1, day := 1}, detainerDefendantWonOrSettled := true}]} == false)

-- paid tax lien over 7 years (P01 P06): more than seven years from payment
#guard (mayFurnishReport {reportDate := {year := 2020, month := 3, day := 15}, items := [{kind := Kind.paidTaxLien, date := {year := 2013, month := 3, day := 14}}]} == false)

-- collection account exactly 7 years (P01 P07): not more than seven years
#guard (mayFurnishReport {reportDate := {year := 2020, month := 3, day := 15}, items := [{kind := Kind.collectionAccount, date := {year := 2013, month := 3, day := 15}}]} == true)

-- criminal record over 7 years (P01 P08): more than seven years from disposition
#guard (mayFurnishReport {reportDate := {year := 2020, month := 3, day := 15}, items := [{kind := Kind.criminalRecord, date := {year := 2013, month := 3, day := 14}}]} == false)

-- recent conviction pardoned (P08 P09): pardoned conviction no longer reported
#guard (mayFurnishReport {reportDate := {year := 2020, month := 3, day := 15}, items := [{kind := Kind.criminalRecord, date := {year := 2019, month := 1, day := 1}, pardoned := true}]} == false)

-- recent arrest no conviction, not pending (P08 P09): conviction did not result
#guard (mayFurnishReport {reportDate := {year := 2020, month := 3, day := 15}, items := [{kind := Kind.criminalRecord, date := {year := 2019, month := 1, day := 1}, noConviction := true}]} == false)

-- other adverse over 7 years (P01 P10): more than seven years
#guard (mayFurnishReport {reportDate := {year := 2020, month := 3, day := 15}, items := [{kind := Kind.otherAdverse, date := {year := 2013, month := 3, day := 14}}]} == false)

-- medical debt recent (P01 P11): medical debt never reported
#guard (mayFurnishReport {reportDate := {year := 2020, month := 3, day := 15}, items := [{kind := Kind.medicalDebt, date := {year := 2020, month := 3, day := 1}}]} == false)

-- medical debt for life insurance underwriting (P11 P12 P13): subdivision (a) not applicable
#guard (mayFurnishReport {reportDate := {year := 2020, month := 3, day := 15}, lifeInsuranceUnderwritingAtLeast250k := true, items := [{kind := Kind.medicalDebt, date := {year := 2020, month := 3, day := 1}}]} == true)

-- old bankruptcy for regulated employer (P02 P12 P14): subdivision (a) not applicable
#guard (mayFurnishReport {reportDate := {year := 2020, month := 3, day := 15}, employerRequiredByRegulator := true, items := [{kind := Kind.bankruptcy, date := {year := 2000, month := 1, day := 1}}]} == true)

-- public record not verified (P15): not verified within 30 days
#guard (mayFurnishReport {reportDate := {year := 2020, month := 3, day := 15}, items := [{kind := Kind.suit, date := {year := 2019, month := 1, day := 1}, isPublicRecordOfListedType := true}]} == false)

-- public record unverified, life insurance (P12 P13 P15): (b) exempts only subdivision (a), not (c)
#guard (mayFurnishReport {reportDate := {year := 2020, month := 3, day := 15}, lifeInsuranceUnderwritingAtLeast250k := true, items := [{kind := Kind.suit, date := {year := 2019, month := 1, day := 1}, isPublicRecordOfListedType := true}]} == false)

-- public record verified (P15): verified
#guard (mayFurnishReport {reportDate := {year := 2020, month := 3, day := 15}, items := [{kind := Kind.suit, date := {year := 2019, month := 1, day := 1}, isPublicRecordOfListedType := true, verifiedWithin30Days := true}]} == true)

-- public record unverified, 1786.28 otherwise (P15): except as otherwise provided in 1786.28
#guard (mayFurnishReport {reportDate := {year := 2020, month := 3, day := 15}, section1786_28Applies := true, items := [{kind := Kind.suit, date := {year := 2019, month := 1, day := 1}, isPublicRecordOfListedType := true}]} == true)

-- interview item unconfirmed (P16): neither confirmed nor best source
#guard (mayFurnishReport {interviewItems := [{}]} == false)

-- interview item confirmed (P16): each item meets a condition
#guard (mayFurnishReport {interviewItems := [{confirmedByAdditionalSource := true}, {bestPossibleSource := true}]} == true)

-- one good one bad item (P01 P07): report containing any barred item
#guard (mayFurnishReport {reportDate := {year := 2020, month := 3, day := 15}, items := [{kind := Kind.collectionAccount, date := {year := 2019, month := 1, day := 1}}, {kind := Kind.collectionAccount, date := {year := 2010, month := 1, day := 1}}]} == false)

-- audit 1 case 0 (whole section): The other side could say item (4) fully covers unlawful detainers, so it bars only those the defendant won or settled. But a detainer the landlord won is not listed in (1)-(7), so it falls under 'any other adverse information'. This one is 15 years older than the report, and no exception in (b) applies, so the report may not be furnished.
#guard (mayFurnishReport { reportDate := { year := 2025, month := 6, day := 15 }, items := [{ kind := Kind.unlawfulDetainer, date := { year := 2010, month := 1, day := 1 } }] } == false)

end CaliforniaLaw.CIV.S1786_18
