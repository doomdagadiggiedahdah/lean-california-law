/-!
# Business and Professions Code § 17208

Status: **passed**

## The law

Stats. 1977, Ch. 299. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** Any action to enforce any cause of action pursuant to this chapter shall be commenced within four years after the cause of action accrued.

**P02** No cause of action barred under existing law on the effective date of this section shall be revived by its enactment.
-/

/-!
## Choices made where the text is open

- "Within four years after" is read as ending on the fourth anniversary of the accrual date (that day included). Confirm, including for accrual on Feb 29.
- An action commenced exactly on the fourth anniversary of accrual: the section does not say whether the anniversary day itself is "within four years after" accrual.
- Accrual on February 29 and the matching end date in a non-leap year.
- Actions that are not under this chapter (isActionUnderChapter false): the section does not apply, so "timely" is not determined by it.
- Commencement dates before the accrual date.
-/

/-!
## Points a checker marked as unclear or missing

- The code counts the same month and day four years later as the last day (inclusive). That is a fair reading of 'within four years after'.
- Dates are not checked. An invalid date, or an action filed before accrual, still passes dateLe.
-/

namespace CaliforniaLaw.BPC.S17208

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- An action under this chapter (BPC 17208). -/
structure Case where
  /-- The action enforces a cause of action under this chapter (P01). -/
  isActionUnderChapter : Bool := true
  /-- Date the cause of action accrued (P01). -/
  accrualDate : Date := {}
  /-- Date the action was commenced (P01). -/
  commencedDate : Date := {}
  /-- The cause of action accrued before the section's effective date and was already barred under existing law on that date (P02). -/
  barredBeforeEffectiveDate : Bool := false
  deriving DecidableEq, Repr

-- Helper: a is on or before b.
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year) ||
    (a.year == b.year && (decide (a.month < b.month) ||
      (a.month == b.month && decide (a.day ≤ b.day))))

/-- True when the action is timely: commenced within four years after accrual, and not a cause of action already barred before the effective date (P01, P02). Does not cover tolling or other defenses. -/
-- "Any action to enforce any cause of action pursuant to this chapter shall be commenced within
-- four years after the cause of action accrued."
-- "No cause of action barred under existing law on the effective date of this section shall be
-- revived by its enactment."
-- Reading: the last day is the same month and day four years after accrual (inclusive).
def actionTimely (c : Case) : Bool :=
  c.isActionUnderChapter && !c.barredBeforeEffectiveDate &&
    dateLe c.commencedDate
      { year := c.accrualDate.year + 4, month := c.accrualDate.month, day := c.accrualDate.day }

#guard actionTimely { accrualDate := { year := 2020, month := 3, day := 15 }, commencedDate := { year := 2024, month := 3, day := 15 } } = true
#guard actionTimely { accrualDate := { year := 2020, month := 3, day := 15 }, commencedDate := { year := 2024, month := 3, day := 16 } } = false
#guard actionTimely { accrualDate := { year := 2020, month := 3, day := 15 }, commencedDate := { year := 2024, month := 3, day := 14 } } = true
#guard actionTimely { accrualDate := { year := 2020, month := 3, day := 15 }, commencedDate := { year := 2024, month := 4, day := 1 } } = false
#guard actionTimely { accrualDate := { year := 2020, month := 3, day := 15 }, commencedDate := { year := 2024, month := 2, day := 28 } } = true
#guard actionTimely { accrualDate := { year := 2020, month := 12, day := 31 }, commencedDate := { year := 2025, month := 1, day := 1 } } = false
#guard actionTimely { accrualDate := { year := 2020, month := 12, day := 31 }, commencedDate := { year := 2024, month := 12, day := 31 } } = true
#guard actionTimely { accrualDate := { year := 2020, month := 3, day := 15 }, commencedDate := { year := 2021, month := 1, day := 1 }, barredBeforeEffectiveDate := true } = false
#guard actionTimely { isActionUnderChapter := false, accrualDate := { year := 2020, month := 3, day := 15 }, commencedDate := { year := 2021, month := 1, day := 1 } } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- same day (P01): within four years
#guard (actionTimely {accrualDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2020, month := 3, day := 15}} == true)

-- one day before 4-year anniversary (P01): inside four years
#guard (actionTimely {accrualDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2024, month := 3, day := 14}} == true)

-- one day after anniversary (P01): beyond four years
#guard (actionTimely {accrualDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2024, month := 3, day := 16}} == false)

-- five years later (P01): beyond four years
#guard (actionTimely {accrualDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2025, month := 3, day := 15}} == false)

-- two years later (P01): within four years
#guard (actionTimely {accrualDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2022, month := 1, day := 1}} == true)

-- earlier month in year 4 (P01): before anniversary
#guard (actionTimely {accrualDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2024, month := 2, day := 20}} == true)

-- later month in year 4 (P01): after anniversary
#guard (actionTimely {accrualDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2024, month := 4, day := 1}} == false)

-- year-end crossing inside (P01): day before anniversary
#guard (actionTimely {accrualDate := {year := 2019, month := 12, day := 31}, commencedDate := {year := 2023, month := 12, day := 30}} == true)

-- year-end crossing outside (P01): day after anniversary
#guard (actionTimely {accrualDate := {year := 2019, month := 12, day := 31}, commencedDate := {year := 2024, month := 1, day := 1}} == false)

-- month end inside (P01): day before anniversary
#guard (actionTimely {accrualDate := {year := 2020, month := 6, day := 30}, commencedDate := {year := 2024, month := 6, day := 29}} == true)

-- month end outside (P01): day after anniversary
#guard (actionTimely {accrualDate := {year := 2020, month := 6, day := 30}, commencedDate := {year := 2024, month := 7, day := 1}} == false)

-- barred before effective date, filed same day (P02): not revived
#guard (actionTimely {accrualDate := {year := 1975, month := 3, day := 15}, commencedDate := {year := 1975, month := 3, day := 15}, barredBeforeEffectiveDate := true} == false)

-- barred before effective date, filed within 4 years (P01 P02): barred claims not revived even within four years
#guard (actionTimely {accrualDate := {year := 1975, month := 1, day := 1}, commencedDate := {year := 1977, month := 6, day := 1}, barredBeforeEffectiveDate := true} == false)

-- three years 364 days (P01): inside four years
#guard (actionTimely {accrualDate := {year := 2010, month := 8, day := 10}, commencedDate := {year := 2014, month := 8, day := 9}} == true)

end CaliforniaLaw.BPC.S17208
