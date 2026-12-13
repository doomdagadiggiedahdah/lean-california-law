/-!
# Code of Civil Procedure § 335.1

Status: **passed**

## The law

Stats. 2002, Ch. 448, Sec. 2 (SB 688, 2001-02 session). In force from 2003-01-01.

**P01** Within two years: An action for assault, battery, or injury to, or for the death of, an individual caused by the wrongful act or neglect of another.
-/

/-!
## Choices made where the text is open

- Does "caused by the wrongful act or neglect of another" qualify all four kinds of action (assault, battery, injury, death) or only injury and death? I assumed all four, as the header's field comment suggests.
- Feb 29 accrual: two years later has no Feb 29 in a non-leap year. I treated Feb 28 as in time and Mar 1 as late. A court could treat Mar 1 as the last day.
- A filing date before the accrual date is treated as in time. Is that right?
- Accrual date, tolling, and delayed discovery are outside this section and taken as given. Is that enough?
- Assault or battery where `causedByWrongfulActOrNeglectOfAnother` is false: P01 can be read so that "caused by the wrongful act or neglect of another" qualifies only "injury to, or ... death of, an individual", or so that it qualifies assault and battery too. The header's docstring takes the second reading, but the words of the section alone do not force it.
- Accrual on February 29 (e.g. 2020-02-29): there is no February 29 two years later, and the section does not say whether the last day is February 28 or March 1.
- Filing date earlier than accrual date: the section does not deal with this; whether it counts as "within two years" is not set by the words.
- Invalid dates (month 13, day 31 in a 30-day month, etc.): the section does not say how to treat them.
-/

/-!
## Points a checker marked as unclear or missing

- P01 does not say when the two years start. accrualDate is taken as an input, so delayed accrual or discovery questions can't be expressed and are decided outside this model.
- 'wrongful act or neglect of another' and 'an individual' are folded into one Bool and the ActionKind tag. A self-inflicted injury, or injury to a non-individual, has to be encoded by the user; the model doesn't check it.
-/

namespace CaliforniaLaw.CCP.S335_1

/-- A calendar date (Gregorian). -/
structure Date where
  /-- Four-digit year, e.g. 2024. -/
  year : Nat := 2000
  /-- Month number, 1 to 12. -/
  month : Nat := 1
  /-- Day of month, 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- The kind of harm the action is brought for (P01). -/
inductive ActionKind where
  /-- An action for assault (P01). -/
  | assault
  /-- An action for battery (P01). -/
  | battery
  /-- An action for injury to an individual (P01). -/
  | personalInjury
  /-- An action for the death of an individual (P01). -/
  | wrongfulDeath
  /-- Any other kind of action, not listed in P01 (for example contract or property claims). -/
  | other
  deriving DecidableEq, Repr

/-- The facts of one lawsuit. -/
structure Case where
  /-- What kind of action is brought (P01). -/
  kind : ActionKind := ActionKind.other
  /-- Whether the injury or death was caused by the wrongful act or neglect of another person (P01).
      Whether conduct was "wrongful" or "neglect" is a legal conclusion; this is one yes/no field
      taken as given for the case. -/
  causedByWrongfulActOrNeglectOfAnother : Bool := false
  /-- Date the cause of action accrued, i.e. the date from which the two years run.
      P01 does not say how accrual is decided; this is taken as given for the case. -/
  accrualDate : Date := {}
  /-- Date the action was filed (P01: "Within two years"). -/
  filingDate : Date := {}
  deriving DecidableEq, Repr

/-- Helper: date `a` is on or before date `b` (year, then month, then day). -/
def dateLeq (a b : Date) : Bool :=
  a.year < b.year ||
  (a.year == b.year && (a.month < b.month || (a.month == b.month && a.day ≤ b.day)))

/-- Whether P01 (two-year limit) applies to this case: the action is for assault, battery,
    injury to an individual, or death of an individual, and was caused by the wrongful act or
    neglect of another. 1 = applies, 0 = does not apply. It does NOT say whether filing was
    on time, and does not cover tolling, delayed accrual, or other limits (not in this section). -/
-- P01: "An action for assault, battery, or injury to, or for the death of, an individual
-- caused by the wrongful act or neglect of another."
-- Plainest reading: "caused by the wrongful act or neglect of another" applies to all four
-- kinds of action (listed in the open points above).
def sectionApplies (c : Case) : Nat :=
  if c.kind != ActionKind.other && c.causedByWrongfulActOrNeglectOfAnother then 1 else 0

/-- Whether the action was filed within two years of the accrual date, counting calendar years
    (filing on or before the same month and day two years after accrual is within time).
    1 = the section applies and filing was within two years; 0 = the section applies and
    filing was later than two years; 2 = the section does not apply (see sectionApplies), so
    this section gives no answer. It does NOT cover tolling or any other section's limits. -/
-- P01: "Within two years: An action for ..."
-- The deadline is the same month and day, two years after accrual. Filing on the deadline
-- is in time. A filing before accrual is treated as in time (plainest reading).
-- A Feb 29 accrual gives a deadline of "Feb 29" in a non-leap year, compared as a date
-- tuple: Feb 28 is in time, Mar 1 is late (listed in the open points above).
def filedInTime (c : Case) : Nat :=
  if sectionApplies c == 0 then 2
  else if dateLeq c.filingDate (Date.mk (c.accrualDate.year + 2) c.accrualDate.month c.accrualDate.day) then 1
  else 0

-- Test helper: build a case from kind, causation flag, accrual y/m/d and filing y/m/d.
def mkCase (k : ActionKind) (w : Bool) (ay am ad fy fm fd : Nat) : Case :=
  Case.mk k w (Date.mk ay am ad) (Date.mk fy fm fd)

-- Tests
#guard sectionApplies (mkCase ActionKind.assault true 2024 1 1 2024 1 1) == 1
#guard sectionApplies (mkCase ActionKind.other true 2024 1 1 2024 1 1) == 0
#guard sectionApplies (mkCase ActionKind.battery false 2024 1 1 2024 1 1) == 0
#guard sectionApplies (mkCase ActionKind.wrongfulDeath true 2024 1 1 2024 1 1) == 1
-- exactly at the limit
#guard filedInTime (mkCase ActionKind.personalInjury true 2024 5 10 2026 5 10) == 1
-- one day over
#guard filedInTime (mkCase ActionKind.personalInjury true 2024 5 10 2026 5 11) == 0
-- one day under
#guard filedInTime (mkCase ActionKind.personalInjury true 2024 5 10 2026 5 9) == 1
-- month boundary over
#guard filedInTime (mkCase ActionKind.battery true 2024 5 31 2026 6 1) == 0
-- year-end boundary
#guard filedInTime (mkCase ActionKind.assault true 2023 12 31 2025 12 31) == 1
-- section does not apply
#guard filedInTime (mkCase ActionKind.other true 2020 1 1 2030 1 1) == 2
#guard filedInTime (mkCase ActionKind.assault false 2020 1 1 2030 1 1) == 2
-- Feb 29 accrual
#guard filedInTime (mkCase ActionKind.assault true 2024 2 29 2026 2 28) == 1
#guard filedInTime (mkCase ActionKind.assault true 2024 2 29 2026 3 1) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- injury caused by wrongful act or neglect (P01): injury to an individual caused by wrongful act or neglect of another is listed
#guard (sectionApplies {kind := ActionKind.personalInjury, causedByWrongfulActOrNeglectOfAnother := true} == 1)

-- death caused by wrongful act or neglect (P01): death of an individual caused by wrongful act or neglect is listed
#guard (sectionApplies {kind := ActionKind.wrongfulDeath, causedByWrongfulActOrNeglectOfAnother := true} == 1)

-- assault caused by wrongful act (P01): assault is listed; applies under any reading of the 'caused by' clause
#guard (sectionApplies {kind := ActionKind.assault, causedByWrongfulActOrNeglectOfAnother := true} == 1)

-- battery caused by wrongful act (P01): battery is listed; applies under any reading of the 'caused by' clause
#guard (sectionApplies {kind := ActionKind.battery, causedByWrongfulActOrNeglectOfAnother := true} == 1)

-- other action even if wrongful (P01): only assault, battery, injury, death are listed
#guard (sectionApplies {kind := ActionKind.other, causedByWrongfulActOrNeglectOfAnother := true} == 0)

-- injury not caused by wrongful act or neglect (P01): injury must be caused by wrongful act or neglect of another
#guard (sectionApplies {kind := ActionKind.personalInjury, causedByWrongfulActOrNeglectOfAnother := false} == 0)

-- death not caused by wrongful act or neglect (P01): death must be caused by wrongful act or neglect of another
#guard (sectionApplies {kind := ActionKind.wrongfulDeath, causedByWrongfulActOrNeglectOfAnother := false} == 0)

-- other action, not wrongful (P01): neither condition met
#guard (sectionApplies {kind := ActionKind.other, causedByWrongfulActOrNeglectOfAnother := false} == 0)

-- injury filed exactly two years later (P01): same month and day two years later is within two years
#guard (filedInTime {kind := ActionKind.personalInjury, causedByWrongfulActOrNeglectOfAnother := true, accrualDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2022, month := 3, day := 15}} == 1)

-- injury filed one day before two years (P01): before the two-year date
#guard (filedInTime {kind := ActionKind.personalInjury, causedByWrongfulActOrNeglectOfAnother := true, accrualDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2022, month := 3, day := 14}} == 1)

-- injury filed one day after two years (P01): after the two-year date
#guard (filedInTime {kind := ActionKind.personalInjury, causedByWrongfulActOrNeglectOfAnother := true, accrualDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2022, month := 3, day := 16}} == 0)

-- injury filed in next month after two years (P01): 2022-04-01 is after 2022-03-15
#guard (filedInTime {kind := ActionKind.personalInjury, causedByWrongfulActOrNeglectOfAnother := true, accrualDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2022, month := 4, day := 1}} == 0)

-- injury filed in earlier month of second year (P01): 2022-02-28 is before 2022-03-15
#guard (filedInTime {kind := ActionKind.personalInjury, causedByWrongfulActOrNeglectOfAnother := true, accrualDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2022, month := 2, day := 28}} == 1)

-- injury filed after one year (P01): well within two years
#guard (filedInTime {kind := ActionKind.personalInjury, causedByWrongfulActOrNeglectOfAnother := true, accrualDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2021, month := 12, day := 31}} == 1)

-- injury filed nearly three years later (P01): 2023-01-01 is after 2022-03-15
#guard (filedInTime {kind := ActionKind.personalInjury, causedByWrongfulActOrNeglectOfAnother := true, accrualDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2023, month := 1, day := 1}} == 0)

-- injury filed same day as accrual (P01): zero time elapsed is within two years
#guard (filedInTime {kind := ActionKind.personalInjury, causedByWrongfulActOrNeglectOfAnother := true, accrualDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2020, month := 3, day := 15}} == 1)

-- year-end accrual, filed exactly two years (P01): same month and day two years later
#guard (filedInTime {kind := ActionKind.wrongfulDeath, causedByWrongfulActOrNeglectOfAnother := true, accrualDate := {year := 2020, month := 12, day := 31}, filingDate := {year := 2022, month := 12, day := 31}} == 1)

-- year-end accrual, filed one day late (P01): 2023-01-01 is after 2022-12-31
#guard (filedInTime {kind := ActionKind.wrongfulDeath, causedByWrongfulActOrNeglectOfAnother := true, accrualDate := {year := 2020, month := 12, day := 31}, filingDate := {year := 2023, month := 1, day := 1}} == 0)

-- assault filed exactly two years (P01): assault is covered; on the two-year date
#guard (filedInTime {kind := ActionKind.assault, causedByWrongfulActOrNeglectOfAnother := true, accrualDate := {year := 2019, month := 7, day := 4}, filingDate := {year := 2021, month := 7, day := 4}} == 1)

-- battery filed one day late (P01): battery is covered; one day past the two-year date
#guard (filedInTime {kind := ActionKind.battery, causedByWrongfulActOrNeglectOfAnother := true, accrualDate := {year := 2019, month := 7, day := 4}, filingDate := {year := 2021, month := 7, day := 5}} == 0)

-- other action filed late gives no answer (P01): section does not apply to unlisted actions
#guard (filedInTime {kind := ActionKind.other, causedByWrongfulActOrNeglectOfAnother := true, accrualDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2023, month := 1, day := 1}} == 2)

-- other action filed on time gives no answer (P01): section does not apply to unlisted actions
#guard (filedInTime {kind := ActionKind.other, causedByWrongfulActOrNeglectOfAnother := true, accrualDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2021, month := 3, day := 15}} == 2)

-- injury without wrongful act, filed late (P01): section does not apply without wrongful act or neglect
#guard (filedInTime {kind := ActionKind.personalInjury, causedByWrongfulActOrNeglectOfAnother := false, accrualDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2022, month := 3, day := 16}} == 2)

-- death without wrongful act, filed on time (P01): section does not apply without wrongful act or neglect
#guard (filedInTime {kind := ActionKind.wrongfulDeath, causedByWrongfulActOrNeglectOfAnother := false, accrualDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2022, month := 3, day := 15}} == 2)

end CaliforniaLaw.CCP.S335_1
