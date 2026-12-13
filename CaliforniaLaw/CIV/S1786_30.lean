/-!
# Civil Code § 1786.30

Status: **passed**

## The law

Stats. 1998, Ch. 988, Sec. 10 (SB 1454, 1997-98 session). In force from 1999-01-01.

**P01** Whenever an investigative consumer reporting agency prepares an investigative consumer report, no adverse information in the report (other than information that is a matter of public record, the status of which has been updated pursuant to Section 1786.28) may be included in a subsequent investigative consumer report unless that adverse information has been verified in the process of making the subsequent investigative consumer report, or the adverse information was received within the three-month period preceding the date the subsequent report is
furnished.
-/

/-!
## Choices made where the text is open

- Is the "three-month period preceding" the furnish date inclusive of the day exactly three months before? Read as inclusive.
- When the furnish date has no matching day three months earlier (for example 31 May), the start is compared as Feb 31 with no clamping, so 1 March qualifies and 28 February does not. A person should confirm.
- Is information received after the furnish date (or on it) covered? Read as: received on or before the furnish date.
- "Verified in the process of making the subsequent report" is taken as the header flag; what counts as verification is not decided here.
- Received exactly three calendar months before the furnished date (e.g. 2020-03-15 for 2020-06-15): whether that day is inside "the three-month period preceding".
- Received on the same day the report is furnished: whether that day "precedes" the furnished date.
- Received after the furnished date.
- Three-month counting when the earlier month lacks the day (e.g. furnished May 31).
-/

/-!
## Points a checker marked as unclear or missing

- P01 — the parenthetical is read as covering only public-record information whose status has been updated under 1786.28, not all public-record information. That is the literal reading and is fair.
- P01 — the inclusive three-month boundary (the same day-of-month three months earlier counts) is a fair reading. The counterexamples rest on the code failing to apply that reading at month ends, not on the boundary choice itself.
- audit 1 case 0: Counting back three months from May 31 gives February 28, because February has no 31st, so the item arrived exactly on the edge of the period. One reading puts the start date inside the period, which makes it allowed. The other has the period begin the day after, or treats February 28 as more than three months back, which makes it barred. The section gives no counting rule to choose between them.
- audit 1 case 1: Counting back three months from December 31 gives September 30, because September has no 31st, so the item was received exactly at the boundary. If the period includes its first day, the item may be included. If it begins on October 1, the item is outside the period and may not be included. The section does not say which counting method applies.
-/

namespace CaliforniaLaw.CIV.S1786_30

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one item of adverse information proposed for a subsequent investigative consumer report. -/
structure Case where
  /-- P01: the item is a matter of public record whose status was updated under Section 1786.28 (then the restriction does not apply). -/
  publicRecordUpdated : Bool := false
  /-- P01: the item was verified in the process of making the subsequent report. -/
  verifiedForSubsequentReport : Bool := false
  /-- P01: the date the agency received the adverse information. -/
  receivedDate : Date := {}
  /-- P01: the date the subsequent report is furnished. -/
  furnishedDate : Date := {}
  deriving DecidableEq, Repr

-- a is on or before b.
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year)
    || (a.year == b.year
        && (decide (a.month < b.month) || (a.month == b.month && decide (a.day ≤ b.day))))

-- Same day-of-month, three calendar months earlier (no day clamping).
def threeMonthsBefore (d : Date) : Date :=
  if d.month > 3 then { d with month := d.month - 3 }
  else { d with year := d.year - 1, month := d.month + 9 }

/-- Whether the adverse information may be included in the subsequent report (true = allowed) under P01. Does NOT cover other legal requirements on report content. -/
-- "no adverse information in the report (other than information that is a matter of public
-- record, the status of which has been updated pursuant to Section 1786.28) may be included
-- in a subsequent ... report unless that adverse information has been verified in the process
-- of making the subsequent ... report, or the adverse information was received within the
-- three-month period preceding the date the subsequent report is furnished."
-- The "other than" attaches to the whole prohibition; "unless" has two alternative exceptions.
-- The period is read as inclusive of exactly three months before and not after the furnish date.
def mayInclude (c : Case) : Bool :=
  c.publicRecordUpdated || c.verifiedForSubsequentReport
    || (dateLe (threeMonthsBefore c.furnishedDate) c.receivedDate
        && dateLe c.receivedDate c.furnishedDate)

def dt (y m d : Nat) : Date := { year := y, month := m, day := d }

#guard mayInclude { receivedDate := dt 2024 3 15, furnishedDate := dt 2024 6 15 }
#guard !(mayInclude { receivedDate := dt 2024 3 14, furnishedDate := dt 2024 6 15 })
#guard mayInclude { receivedDate := dt 2024 3 16, furnishedDate := dt 2024 6 15 }
#guard mayInclude { receivedDate := dt 2024 6 15, furnishedDate := dt 2024 6 15 }
#guard !(mayInclude { receivedDate := dt 2024 6 16, furnishedDate := dt 2024 6 15 })
#guard mayInclude { receivedDate := dt 2023 11 10, furnishedDate := dt 2024 2 10 }
#guard !(mayInclude { receivedDate := dt 2023 11 9, furnishedDate := dt 2024 2 10 })
#guard mayInclude { receivedDate := dt 2020 1 1, furnishedDate := dt 2024 6 15, verifiedForSubsequentReport := true }
#guard mayInclude { receivedDate := dt 2020 1 1, furnishedDate := dt 2024 6 15, publicRecordUpdated := true }
#guard !(mayInclude { receivedDate := dt 2020 1 1, furnishedDate := dt 2024 6 15 })
#guard mayInclude { receivedDate := dt 2024 12 31, furnishedDate := dt 2025 3 31 }
#guard !(mayInclude { receivedDate := dt 2024 12 30, furnishedDate := dt 2025 3 31 })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- received one day after three-month mark (P01): within the three months before furnishing
#guard (mayInclude {receivedDate := {year := 2020, month := 3, day := 16}, furnishedDate := {year := 2020, month := 6, day := 15}} == true)

-- received one day before three-month mark (P01): older than three months, not verified, not public record
#guard (mayInclude {receivedDate := {year := 2020, month := 3, day := 14}, furnishedDate := {year := 2020, month := 6, day := 15}} == false)

-- received day before furnishing (P01): well within three months
#guard (mayInclude {receivedDate := {year := 2020, month := 6, day := 14}, furnishedDate := {year := 2020, month := 6, day := 15}} == true)

-- received one month earlier (P01): within three months
#guard (mayInclude {receivedDate := {year := 2020, month := 5, day := 15}, furnishedDate := {year := 2020, month := 6, day := 15}} == true)

-- across year boundary inside (P01): less than three months before
#guard (mayInclude {receivedDate := {year := 2020, month := 10, day := 11}, furnishedDate := {year := 2021, month := 1, day := 10}} == true)

-- across year boundary outside (P01): more than three months before
#guard (mayInclude {receivedDate := {year := 2020, month := 10, day := 9}, furnishedDate := {year := 2021, month := 1, day := 10}} == false)

-- received a year earlier (P01): stale and unverified
#guard (mayInclude {receivedDate := {year := 2019, month := 6, day := 15}, furnishedDate := {year := 2020, month := 6, day := 15}} == false)

-- old but verified (P01): verified in making the subsequent report
#guard (mayInclude {verifiedForSubsequentReport := true, receivedDate := {year := 2019, month := 1, day := 1}, furnishedDate := {year := 2020, month := 6, day := 15}} == true)

-- old updated public record (P01): updated public record is outside the restriction
#guard (mayInclude {publicRecordUpdated := true, receivedDate := {year := 2019, month := 1, day := 1}, furnishedDate := {year := 2020, month := 6, day := 15}} == true)

-- recent and verified (P01): both conditions met
#guard (mayInclude {verifiedForSubsequentReport := true, receivedDate := {year := 2020, month := 6, day := 1}, furnishedDate := {year := 2020, month := 6, day := 15}} == true)

-- old public record not updated unverified (P01): no exception applies
#guard (mayInclude {publicRecordUpdated := false, verifiedForSubsequentReport := false, receivedDate := {year := 2018, month := 2, day := 1}, furnishedDate := {year := 2020, month := 6, day := 15}} == false)

-- four months earlier (P01): outside three-month period
#guard (mayInclude {receivedDate := {year := 2020, month := 2, day := 15}, furnishedDate := {year := 2020, month := 6, day := 15}} == false)

end CaliforniaLaw.CIV.S1786_30
