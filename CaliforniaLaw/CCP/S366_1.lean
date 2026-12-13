/-!
# Code of Civil Procedure § 366.1

Status: **passed**

## The law

Stats. 1992, Ch. 178, Sec. 8 (SB 1496, 1991-92 session). In force from 1993-01-01.

**P01** If a person entitled to bring an action dies before the expiration of the applicable limitations period, and the cause of action survives, an action may be commenced before the expiration of the later of the following times:

**P02** (a) Six months after the person’s death.

**P03** (b) The limitations period that would have been applicable if the person had not died.
-/

/-!
## Choices made where the text is open

- P02: "Six months after the person's death" when the later month is shorter (for example 31 August plus six months). I moved the date back to the last day of that month (28 or 29 February). The text does not say.
- P01: death on the last day of the limitations period is read as "before the expiration", so the section applies. A death after that day means no extension (none).
- P01: the result is the last day to commence, read as inclusive. "Before the expiration of" may mean the action must be filed no later than that date; I take that date as still allowed.
- If the limitations end is earlier than the death date, the section does not apply and I return none; the plain statute simply would not extend the period, and the action may be time-barred or not under other law.
- Death on the very last day of the limitations period: whether that is "before the expiration".
- Six months after a death on a day the target month lacks (e.g. Aug 31 → Feb 28/29 or Mar 1/2?).
-/

/-!
## Points a checker marked as unclear or missing

- 'before the expiration of' six months after death is modeled as the same calendar day six months later being the last day (clamped to month end). This is a fair way to compute the period.
- death on the last day of the original period is treated as 'before the expiration'. This is fair, since the period runs to the end of that day.
-/

namespace CaliforniaLaw.CCP.S366_1

/-- A calendar date (P02). -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- A person entitled to sue who has died (P01-P03). -/
structure Case where
  /-- Date of the person's death (P02). -/
  deathDate : Date := {}
  /-- Last day of the limitations period that would have applied had the person not died (P01, P03). -/
  originalLimitationsEnd : Date := {}
  /-- The cause of action survives the person's death (P01). -/
  causeSurvives : Bool := false
  deriving DecidableEq, Repr

/-- Gregorian leap year. -/
def isLeapYear (y : Nat) : Bool :=
  (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

/-- Days in a month. -/
def daysInMonth (y m : Nat) : Nat :=
  if m == 2 then (if isLeapYear y then 29 else 28)
  else if m == 4 || m == 6 || m == 9 || m == 11 then 30
  else 31

/-- Strictly earlier date. -/
def dateLt (a b : Date) : Bool :=
  decide (a.year < b.year)
    || (a.year == b.year
        && (decide (a.month < b.month) || (a.month == b.month && decide (a.day < b.day))))

/-- The date six months after, with the day moved back to the month's last day if needed. -/
-- "(a) Six months after the person's death."
-- Reading: the same day number six months later; if that month is shorter, its last day.
def sixMonthsAfter (d : Date) : Date :=
  let m := d.month + 6
  let y := if m > 12 then d.year + 1 else d.year
  let m' := if m > 12 then m - 12 else m
  { year := y, month := m', day := if d.day < daysInMonth y m' then d.day else daysInMonth y m' }

/-- Last day on which an action may be commenced: the later of six months after the death and the original limitations end; none if the section does not apply (cause does not survive, or death came after the limitations period expired) (P01-P03). -/
-- "If a person entitled to bring an action dies before the expiration of the applicable limitations
-- period, and the cause of action survives, an action may be commenced before the expiration of the
-- later of the following times: (a) Six months after the person's death. (b) The limitations period
-- that would have been applicable if the person had not died."
-- Reading: death on the last day of the period is still "before the expiration" (the period expires
-- at the end of that day).
def lastDayToCommence (c : Case) : Option Date :=
  if !c.causeSurvives || dateLt c.originalLimitationsEnd c.deathDate then none
  else
    let s := sixMonthsAfter c.deathDate
    if dateLt s c.originalLimitationsEnd then some c.originalLimitationsEnd else some s

def mkDate (y m d : Nat) : Date := { year := y, month := m, day := d }

#guard lastDayToCommence { deathDate := mkDate 2020 1 15, originalLimitationsEnd := mkDate 2020 3 1, causeSurvives := true } == some (mkDate 2020 7 15)
#guard lastDayToCommence { deathDate := mkDate 2020 1 15, originalLimitationsEnd := mkDate 2021 1 1, causeSurvives := true } == some (mkDate 2021 1 1)
#guard lastDayToCommence { deathDate := mkDate 2020 1 15, originalLimitationsEnd := mkDate 2020 7 15, causeSurvives := true } == some (mkDate 2020 7 15)
#guard lastDayToCommence { deathDate := mkDate 2020 1 15, originalLimitationsEnd := mkDate 2020 7 16, causeSurvives := true } == some (mkDate 2020 7 16)
#guard lastDayToCommence { deathDate := mkDate 2020 1 15, originalLimitationsEnd := mkDate 2020 7 14, causeSurvives := true } == some (mkDate 2020 7 15)
#guard lastDayToCommence { deathDate := mkDate 2020 1 15, originalLimitationsEnd := mkDate 2020 1 15, causeSurvives := true } == some (mkDate 2020 7 15)
#guard lastDayToCommence { deathDate := mkDate 2020 1 16, originalLimitationsEnd := mkDate 2020 1 15, causeSurvives := true } == none
#guard lastDayToCommence { deathDate := mkDate 2020 1 15, originalLimitationsEnd := mkDate 2021 1 1, causeSurvives := false } == none
#guard lastDayToCommence { deathDate := mkDate 2020 12 10, originalLimitationsEnd := mkDate 2020 12 31, causeSurvives := true } == some (mkDate 2021 6 10)
#guard lastDayToCommence { deathDate := mkDate 2020 8 31, originalLimitationsEnd := mkDate 2020 9 1, causeSurvives := true } == some (mkDate 2021 2 28)
#guard lastDayToCommence { deathDate := mkDate 2019 8 31, originalLimitationsEnd := mkDate 2019 9 1, causeSurvives := true } == some (mkDate 2020 2 29)
#guard lastDayToCommence { deathDate := mkDate 2019 12 31, originalLimitationsEnd := mkDate 2019 12 31, causeSurvives := true } == some (mkDate 2020 6 30)

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- six months after death is later (P01 P02): Sep 15 2020 is later than May 1 2020
#guard (lastDayToCommence {deathDate := ⟨2020, 3, 15⟩, originalLimitationsEnd := ⟨2020, 5, 1⟩, causeSurvives := true} == some (⟨2020, 9, 15⟩ : Date))

-- original period is later (P01 P03): Jan 1 2021 is later than Sep 15 2020
#guard (lastDayToCommence {deathDate := ⟨2020, 3, 15⟩, originalLimitationsEnd := ⟨2021, 1, 1⟩, causeSurvives := true} == some (⟨2021, 1, 1⟩ : Date))

-- both equal (P01 P02 P03): same date either way
#guard (lastDayToCommence {deathDate := ⟨2020, 3, 15⟩, originalLimitationsEnd := ⟨2020, 9, 15⟩, causeSurvives := true} == some (⟨2020, 9, 15⟩ : Date))

-- original one day later (P01 P03): Sep 16 later than Sep 15
#guard (lastDayToCommence {deathDate := ⟨2020, 3, 15⟩, originalLimitationsEnd := ⟨2020, 9, 16⟩, causeSurvives := true} == some (⟨2020, 9, 16⟩ : Date))

-- original one day earlier (P01 P02): Sep 15 later than Sep 14
#guard (lastDayToCommence {deathDate := ⟨2020, 3, 15⟩, originalLimitationsEnd := ⟨2020, 9, 14⟩, causeSurvives := true} == some (⟨2020, 9, 15⟩ : Date))

-- six months crosses year (P02): Aug 10 + 6 months = Feb 10 2021
#guard (lastDayToCommence {deathDate := ⟨2020, 8, 10⟩, originalLimitationsEnd := ⟨2020, 9, 1⟩, causeSurvives := true} == some (⟨2021, 2, 10⟩ : Date))

-- death in July (P02): Jul 1 + 6 months = Jan 1 2021
#guard (lastDayToCommence {deathDate := ⟨2020, 7, 1⟩, originalLimitationsEnd := ⟨2020, 7, 2⟩, causeSurvives := true} == some (⟨2021, 1, 1⟩ : Date))

-- death in December (P02): Dec 20 2019 + 6 months = Jun 20 2020
#guard (lastDayToCommence {deathDate := ⟨2019, 12, 20⟩, originalLimitationsEnd := ⟨2020, 1, 5⟩, causeSurvives := true} == some (⟨2020, 6, 20⟩ : Date))

-- cause does not survive (P01): section requires the cause to survive
#guard (lastDayToCommence {deathDate := ⟨2020, 3, 15⟩, originalLimitationsEnd := ⟨2020, 5, 1⟩, causeSurvives := false} == (none : Option Date))

-- death after period expired (P01): did not die before the expiration
#guard (lastDayToCommence {deathDate := ⟨2020, 6, 1⟩, originalLimitationsEnd := ⟨2020, 5, 31⟩, causeSurvives := true} == (none : Option Date))

-- death a year after expiry (P01): did not die before the expiration
#guard (lastDayToCommence {deathDate := ⟨2021, 3, 1⟩, originalLimitationsEnd := ⟨2020, 3, 1⟩, causeSurvives := true} == (none : Option Date))

-- long period, survives (P01 P03): original period later than Jul 10 2018
#guard (lastDayToCommence {deathDate := ⟨2018, 1, 10⟩, originalLimitationsEnd := ⟨2022, 1, 10⟩, causeSurvives := true} == some (⟨2022, 1, 10⟩ : Date))

end CaliforniaLaw.CCP.S366_1
