/-!
# Commercial Code § 4111

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 17 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** An action to enforce an obligation, duty, or right arising under this division shall be commenced within three years after the cause of action accrues.
-/

/-!
## Choices made where the text is open

- "Within three years after" is read as: the last day to commence is the third anniversary of the accrual date. A person should confirm whether the day of accrual is excluded and how the computation works generally.
- For accrual on Feb 29, the third anniversary does not exist in a non-leap year; the model allows through Feb 28 of that year. The text does not say.
- When the cause of action accrues is not stated in this section; it is an input. A person must supply the accrual date from other law.
- An action commenced before the accrual date is treated as in time. The text does not address it.
- Tolling and other limitation periods are not modelled.
- Accrual on February 29 with the third anniversary in a non-leap year (whether the last day is Feb 28 or Mar 1).
- Commencement date earlier than the accrual date.
-/

/-!
## Points a checker marked as unclear or missing

- For accrual on Feb 29, the code treats Feb 28 of the non-leap third year as the last day, so Mar 1 is late. The section does not say how to handle a missing anniversary date, and reading it as Mar 1 would also be fair.
- A commencement date earlier than the accrual date returns true. The section only sets an outer limit and says nothing about early filing, so this does not contradict the words.
- Accrual is entered as a fact. The section does not say when a cause of action accrues, and it provides no tolling.
-/

namespace CaliforniaLaw.COM.S4111

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about an action under Commercial Code Division (COM 4111, in force from 1993-01-01). -/
structure Case where
  /-- The action enforces an obligation, duty, or right arising under this division (P01). -/
  arisesUnderThisDivision : Bool := true
  /-- Date the cause of action accrued (P01). The section does not say when accrual happens; it is entered as a fact. -/
  accrualDate : Date := {}
  /-- Date the action was commenced (P01). -/
  commencedDate : Date := {}
  deriving DecidableEq, Repr

/-- True if the action was commenced within three years after the cause of action accrued (P01). False if commenced after the third anniversary of the accrual date, or if the action does not arise under this division (the section does not govern it). Does NOT cover tolling or other limitations periods. -/
-- P01: "An action to enforce an obligation, duty, or right arising under this division shall be
-- commenced within three years after the cause of action accrues."
-- The last day is the third anniversary of the accrual date (same month and day, three years
-- later). Commencing on that day is in time; one day later is late. A date compare in order of
-- year, month, day. For an accrual on Feb 29 the "anniversary" Feb 29 does not exist in a
-- non-leap year; the compare then allows through Feb 28 (see questions).
def commencedInTime (c : Case) : Bool :=
  let a := c.accrualDate
  let d := c.commencedDate
  let limitYear := a.year + 3
  c.arisesUnderThisDivision
    && (decide (d.year < limitYear)
        || (d.year == limitYear
            && (decide (d.month < a.month)
                || (d.month == a.month && decide (d.day ≤ a.day)))))

#guard commencedInTime { accrualDate := { year := 2020, month := 5, day := 10 }, commencedDate := { year := 2023, month := 5, day := 10 } }
#guard !commencedInTime { accrualDate := { year := 2020, month := 5, day := 10 }, commencedDate := { year := 2023, month := 5, day := 11 } }
#guard commencedInTime { accrualDate := { year := 2020, month := 5, day := 10 }, commencedDate := { year := 2023, month := 5, day := 9 } }
#guard !commencedInTime { accrualDate := { year := 2020, month := 5, day := 10 }, commencedDate := { year := 2023, month := 6, day := 1 } }
#guard commencedInTime { accrualDate := { year := 2020, month := 5, day := 10 }, commencedDate := { year := 2023, month := 4, day := 30 } }
#guard !commencedInTime { accrualDate := { year := 2020, month := 5, day := 10 }, commencedDate := { year := 2024, month := 1, day := 1 } }
#guard commencedInTime { accrualDate := { year := 2020, month := 5, day := 10 }, commencedDate := { year := 2021, month := 1, day := 1 } }
#guard !commencedInTime { arisesUnderThisDivision := false, accrualDate := { year := 2020, month := 5, day := 10 }, commencedDate := { year := 2020, month := 5, day := 11 } }
#guard commencedInTime { accrualDate := { year := 2020, month := 12, day := 31 }, commencedDate := { year := 2023, month := 12, day := 31 } }
#guard !commencedInTime { accrualDate := { year := 2020, month := 12, day := 31 }, commencedDate := { year := 2024, month := 1, day := 1 } }
#guard commencedInTime { accrualDate := { year := 2020, month := 2, day := 29 }, commencedDate := { year := 2023, month := 2, day := 28 } }
#guard !commencedInTime { accrualDate := { year := 2020, month := 2, day := 29 }, commencedDate := { year := 2023, month := 3, day := 1 } }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly three years (P01): on the third anniversary is within three years
#guard (commencedInTime {accrualDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2023, month := 3, day := 15}} == true)

-- one day before three years (P01): within three years
#guard (commencedInTime {accrualDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2023, month := 3, day := 14}} == true)

-- one day after three years (P01): after the third anniversary
#guard (commencedInTime {accrualDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2023, month := 3, day := 16}} == false)

-- one month after three years (P01): too late
#guard (commencedInTime {accrualDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2023, month := 4, day := 15}} == false)

-- one month before three years (P01): within three years
#guard (commencedInTime {accrualDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2023, month := 2, day := 15}} == true)

-- same day as accrual (P01): within three years
#guard (commencedInTime {accrualDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2020, month := 3, day := 15}} == true)

-- two years later (P01): within three years
#guard (commencedInTime {accrualDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2022, month := 12, day := 31}} == true)

-- four years later (P01): more than three years
#guard (commencedInTime {accrualDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2024, month := 1, day := 1}} == false)

-- year-end accrual, last day (P01): third anniversary
#guard (commencedInTime {accrualDate := {year := 2020, month := 12, day := 31}, commencedDate := {year := 2023, month := 12, day := 31}} == true)

-- year-end accrual, next day (P01): day after third anniversary
#guard (commencedInTime {accrualDate := {year := 2020, month := 12, day := 31}, commencedDate := {year := 2024, month := 1, day := 1}} == false)

-- later year earlier month still in time (P01): before third anniversary
#guard (commencedInTime {accrualDate := {year := 2020, month := 6, day := 30}, commencedDate := {year := 2023, month := 5, day := 31}} == true)

-- not under this division (P01): section does not govern
#guard (commencedInTime {arisesUnderThisDivision := false, accrualDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2021, month := 3, day := 15}} == false)

-- not under this division, late (P01): section does not govern
#guard (commencedInTime {arisesUnderThisDivision := false, accrualDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2025, month := 3, day := 15}} == false)

end CaliforniaLaw.COM.S4111
