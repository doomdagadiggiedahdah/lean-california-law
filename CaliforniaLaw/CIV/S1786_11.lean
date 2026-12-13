/-!
# Civil Code § 1786.11

Status: **passed**

## The law

Stats. 2002, Ch. 1029, Sec. 3 (AB 2868, 2001-02 session). In force from 2002-09-28.

**P01** Every investigative consumer reporting agency that provides an investigative consumer report to a person other than the consumer shall make a copy of that report available, upon request and proper identification, to the consumer for at least two years after the date that the report is provided to the other person.
-/

/-!
## Choices made where the text is open

- Is the last day of "two years after the date that the report is provided" the second anniversary itself? I included it (request on the anniversary date counts).
- For a report provided on Feb 29, what is the second anniversary in a non-leap year? I used Feb 28 as the last day (a Mar 1 request is outside).
- "At least two years" is a minimum. Does the text leave any later period to a court or to other law? I modelled only the two-year minimum, as the header says.
- Does a request made before the report was provided count? I said no, since "after the date" implies the request follows the provision.
- Request made exactly on the two-year anniversary of the date provided: the section does not say whether the last day is included.
- Request made on the same day the report was provided: "after the date" may or may not include that day.
- Request dated before the report was provided to the other person.
- Report provided on February 29: where the two years end is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- whether the second anniversary itself is inside 'at least two years after'; the code includes it, a fair reading.
- Feb 29 provided date -> last day Feb 28 of the non-leap year (code); some would count to Mar 1. Fair choice.
-/

namespace CaliforniaLaw.CIV.S1786_11

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one investigative consumer report and one consumer request for a copy. -/
structure Case where
  /-- The agency provided the report to a person other than the consumer (P01). -/
  providedToOtherPerson : Bool := true
  /-- Date the report was provided to the other person (P01). -/
  providedDate : Date := {}
  /-- Date of the consumer's request for a copy (P01). -/
  requestDate : Date := {}
  /-- The consumer made the request (P01). -/
  requestMade : Bool := true
  /-- The consumer gave proper identification (P01). -/
  properIdentification : Bool := true
  deriving DecidableEq, Repr

/-- Helper: a is on or before b. -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year)
    || (a.year == b.year
        && (decide (a.month < b.month) || (a.month == b.month && decide (a.day ≤ b.day))))

/-- Helper: same month and day, n years later (no leap-day adjustment). -/
def addYears (d : Date) (n : Nat) : Date := { d with year := d.year + n }

/- "Every investigative consumer reporting agency that provides an investigative consumer report to a person other than the consumer shall make a copy of that report available, upon request and proper identification, to the consumer for at least two years after the date that the report is provided to the other person."
Plainest reading: the duty exists for a request made on or after the provided date and on or before the second anniversary of it (the last day of the two years is included). A request before the provided date is not covered.
A Feb 29 provided date has no anniversary in a non-leap year; with the plain tuple comparison the last day is Feb 28. -/
/-- 1 if the agency must make a copy of the report available on this request (request made with proper identification, report provided to another person, and the request date is within two years after the date provided); else 0. Does not cover whether any copy beyond the two years may still be given. -/
def mustMakeCopyAvailable (c : Case) : Nat :=
  if c.providedToOtherPerson && c.requestMade && c.properIdentification
      && dateLe c.providedDate c.requestDate
      && dateLe c.requestDate (addYears c.providedDate 2)
  then 1 else 0

def d (y m dd : Nat) : Date := { year := y, month := m, day := dd }

#guard mustMakeCopyAvailable { providedDate := d 2020 3 15, requestDate := d 2022 3 15 } = 1
#guard mustMakeCopyAvailable { providedDate := d 2020 3 15, requestDate := d 2022 3 16 } = 0
#guard mustMakeCopyAvailable { providedDate := d 2020 3 15, requestDate := d 2022 3 14 } = 1
#guard mustMakeCopyAvailable { providedDate := d 2020 3 15, requestDate := d 2020 3 15 } = 1
#guard mustMakeCopyAvailable { providedDate := d 2020 3 15, requestDate := d 2020 3 14 } = 0
#guard mustMakeCopyAvailable { providedDate := d 2020 3 15, requestDate := d 2022 4 1 } = 0
#guard mustMakeCopyAvailable { providedDate := d 2020 3 15, requestDate := d 2021 1 1, properIdentification := false } = 0
#guard mustMakeCopyAvailable { providedDate := d 2020 3 15, requestDate := d 2021 1 1, providedToOtherPerson := false } = 0
#guard mustMakeCopyAvailable { providedDate := d 2020 3 15, requestDate := d 2021 1 1, requestMade := false } = 0
#guard mustMakeCopyAvailable { providedDate := d 2024 2 29, requestDate := d 2026 2 28 } = 1
#guard mustMakeCopyAvailable { providedDate := d 2024 2 29, requestDate := d 2026 3 1 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- about 15 months after (P01): within two years
#guard (mustMakeCopyAvailable {providedDate := {year := 2020, month := 3, day := 15}, requestDate := {year := 2021, month := 6, day := 1}} == 1)

-- one day before two years (P01): still within two years
#guard (mustMakeCopyAvailable {providedDate := {year := 2020, month := 3, day := 15}, requestDate := {year := 2022, month := 3, day := 14}} == 1)

-- one day past two years (P01): beyond two years
#guard (mustMakeCopyAvailable {providedDate := {year := 2020, month := 3, day := 15}, requestDate := {year := 2022, month := 3, day := 16}} == 0)

-- next day (P01): within two years
#guard (mustMakeCopyAvailable {providedDate := {year := 2020, month := 3, day := 15}, requestDate := {year := 2020, month := 3, day := 16}} == 1)

-- three years later (P01): beyond two years
#guard (mustMakeCopyAvailable {providedDate := {year := 2020, month := 3, day := 15}, requestDate := {year := 2023, month := 3, day := 15}} == 0)

-- two years and a month (P01): beyond two years
#guard (mustMakeCopyAvailable {providedDate := {year := 2020, month := 3, day := 15}, requestDate := {year := 2022, month := 4, day := 1}} == 0)

-- month before end (P01): within two years
#guard (mustMakeCopyAvailable {providedDate := {year := 2020, month := 3, day := 15}, requestDate := {year := 2022, month := 2, day := 28}} == 1)

-- year-end boundary inside (P01): one day before two years
#guard (mustMakeCopyAvailable {providedDate := {year := 2020, month := 12, day := 31}, requestDate := {year := 2022, month := 12, day := 30}} == 1)

-- year-end boundary outside (P01): one day past two years
#guard (mustMakeCopyAvailable {providedDate := {year := 2020, month := 12, day := 31}, requestDate := {year := 2023, month := 1, day := 1}} == 0)

-- not provided to other person (P01): duty arises only when provided to another person
#guard (mustMakeCopyAvailable {providedToOtherPerson := false, providedDate := {year := 2020, month := 3, day := 15}, requestDate := {year := 2021, month := 3, day := 15}} == 0)

-- no request (P01): upon request
#guard (mustMakeCopyAvailable {requestMade := false, providedDate := {year := 2020, month := 3, day := 15}, requestDate := {year := 2021, month := 3, day := 15}} == 0)

-- no proper identification (P01): upon proper identification
#guard (mustMakeCopyAvailable {properIdentification := false, providedDate := {year := 2020, month := 3, day := 15}, requestDate := {year := 2021, month := 3, day := 15}} == 0)

-- no id and late (P01): both fail
#guard (mustMakeCopyAvailable {properIdentification := false, providedDate := {year := 2020, month := 3, day := 15}, requestDate := {year := 2024, month := 1, day := 1}} == 0)

-- no request, no id, in time (P01): no request
#guard (mustMakeCopyAvailable {requestMade := false, properIdentification := false, providedDate := {year := 2020, month := 3, day := 15}, requestDate := {year := 2020, month := 9, day := 1}} == 0)

end CaliforniaLaw.CIV.S1786_11
