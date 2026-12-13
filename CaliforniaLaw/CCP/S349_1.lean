/-!
# Code of Civil Procedure § 349.1

Status: **passed**

## The law

Stats. 1965, Ch. 2044. In force from between 1965-01-01 and 1967-01-01 (exact day not in files).

**P01** The validity of any acts or proceedings taken under color of law for the formation, organization, incorporation, dissolution, consolidation, change of organization or reorganization of, or for any change in the territorial boundaries of, any city, county, city and county, special district, public corporation or other public entity, or improvement district within any of the foregoing, shall not be contested in any action unless such action shall have been brought within six months from the date of completion of said acts or proceedings.

**P02** Unless an action is commenced within said period all said acts or proceedings shall be held valid and in every respect legal and
incontestable.

**P03** This section shall not amend or repeal any existing statute prescribing a shorter period of limitation than that specified herein.
-/

/-!
## Choices made where the text is open

- "Within six months from the date of completion": is the last day the same day-of-month six months later (assumed), and is the completion day itself excluded?
- When a shorter statute applies, I use the shorter period; whether the shorter statute governs by its own terms (and from what trigger date) is left to that statute.
- Does an action filed after the deadline always bar, even for void (not merely irregular) proceedings? Not modelled.
- Action brought exactly on the six-month anniversary (e.g. completed Jan 15, brought Jul 15): whether "within six months" includes that day.
- Completion on a day with no matching day six months later (e.g. Aug 31): when the period ends.
- A "shorter" statute period that is actually 6 months or longer.
- Action brought before the completion date.
-/

/-!
## Points a checker marked as unclear or missing

- 'within six months from the date of completion' — code allows an action brought on the same day-of-month six months later (and the last day of a short month for end-of-month completions). Whether that anniversary day is inside the period is a fair reading choice.
- P03 — code applies another statute's period only when it is shorter than six months (min of the two); a longer period in another statute is not honored, which matches P03 preserving only shorter periods.
- Dates are not validated (e.g., month 0 or day 40); invalid inputs may produce meaningless comparisons, but valid dates behave as the text requires.
-/

namespace CaliforniaLaw.CCP.S349_1

/-- A calendar date. -/
structure Date where
  year : Nat := 0
  month : Nat := 1
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about an action contesting a public-entity act or proceeding. -/
structure Case where
  /-- The acts or proceedings were taken under color of law for formation, organization, incorporation, dissolution, consolidation, change of organization, reorganization, or territorial boundary change of a city, county, city and county, special district, public corporation, other public entity, or an improvement district within them. (P01) -/
  coveredProceeding : Bool := true
  /-- Date the acts or proceedings were completed. (P01) -/
  completionDate : Date := {}
  /-- Date the contesting action was brought. (P01) -/
  actionBroughtDate : Date := {}
  /-- Months of any other existing statute prescribing a shorter limitation period that applies, if any. (P03) -/
  shorterStatutePeriodMonths : Option Nat := none
  deriving DecidableEq, Repr

-- Helper: months-since-year-0 index of a date.
def monthIndex (d : Date) : Nat := d.year * 12 + (d.month - 1)

-- Helper: sortable key (month index, then day). Days are below 100.
def dateKey (d : Date) : Nat := monthIndex d * 100 + d.day

-- Helper: the last allowed date is the same day-of-month, n months after completion.
-- If that day does not exist in the target month (e.g. Feb 31) the comparison still works,
-- since any real date in the next month is later.
def lastDayKey (d : Date) (n : Nat) : Nat := (monthIndex d + n) * 100 + d.day

-- Helper: period in months. "This section shall not amend or repeal any existing statute
-- prescribing a shorter period of limitation than that specified herein."
def periodMonths (c : Case) : Nat :=
  match c.shorterStatutePeriodMonths with
  | none => 6
  | some n => if n < 6 then n else 6

-- "shall not be contested in any action unless such action shall have been brought within six
-- months from the date of completion of said acts or proceedings. Unless an action is commenced
-- within said period all said acts or proceedings shall be held valid ..."
-- Reading: brought on the same day-of-month six months later is still "within".
/-- True if the action contesting validity is too late, so the acts are held valid and incontestable. Does NOT cover other defenses or the merits. -/
def contestBarred (c : Case) : Bool :=
  c.coveredProceeding &&
    decide (lastDayKey c.completionDate (periodMonths c) < dateKey c.actionBroughtDate)

#guard contestBarred { completionDate := { year := 2000, month := 1, day := 15 }, actionBroughtDate := { year := 2000, month := 7, day := 15 } } == false
#guard contestBarred { completionDate := { year := 2000, month := 1, day := 15 }, actionBroughtDate := { year := 2000, month := 7, day := 16 } } == true
#guard contestBarred { completionDate := { year := 2000, month := 1, day := 15 }, actionBroughtDate := { year := 2000, month := 7, day := 14 } } == false
#guard contestBarred { completionDate := { year := 2000, month := 8, day := 31 }, actionBroughtDate := { year := 2001, month := 2, day := 28 } } == false
#guard contestBarred { completionDate := { year := 2000, month := 8, day := 31 }, actionBroughtDate := { year := 2001, month := 3, day := 1 } } == true
#guard contestBarred { completionDate := { year := 2000, month := 11, day := 10 }, actionBroughtDate := { year := 2001, month := 5, day := 10 } } == false
#guard contestBarred { completionDate := { year := 2000, month := 11, day := 10 }, actionBroughtDate := { year := 2001, month := 5, day := 11 } } == true
#guard contestBarred { coveredProceeding := false, completionDate := { year := 2000 }, actionBroughtDate := { year := 2010 } } == false
#guard contestBarred { shorterStatutePeriodMonths := some 3, completionDate := { year := 2000, month := 1, day := 15 }, actionBroughtDate := { year := 2000, month := 4, day := 16 } } == true
#guard contestBarred { shorterStatutePeriodMonths := some 9, completionDate := { year := 2000, month := 1, day := 15 }, actionBroughtDate := { year := 2000, month := 7, day := 16 } } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- brought same day (P01): well within six months
#guard (contestBarred {completionDate := {year := 2020, month := 1, day := 15}, actionBroughtDate := {year := 2020, month := 1, day := 15}} == false)

-- brought one day before six months (P01): within six months
#guard (contestBarred {completionDate := {year := 2020, month := 1, day := 15}, actionBroughtDate := {year := 2020, month := 7, day := 14}} == false)

-- brought one day after six months (P01 P02): more than six months
#guard (contestBarred {completionDate := {year := 2020, month := 1, day := 15}, actionBroughtDate := {year := 2020, month := 7, day := 16}} == true)

-- brought after a year (P01 P02): well past six months
#guard (contestBarred {completionDate := {year := 2020, month := 1, day := 15}, actionBroughtDate := {year := 2021, month := 1, day := 15}} == true)

-- five months (P01): within six months
#guard (contestBarred {completionDate := {year := 2020, month := 1, day := 15}, actionBroughtDate := {year := 2020, month := 6, day := 15}} == false)

-- across year end, within (P01): before March 30 2021
#guard (contestBarred {completionDate := {year := 2020, month := 9, day := 30}, actionBroughtDate := {year := 2021, month := 3, day := 29}} == false)

-- across year end, late (P01 P02): after March 30 2021
#guard (contestBarred {completionDate := {year := 2020, month := 9, day := 30}, actionBroughtDate := {year := 2021, month := 4, day := 1}} == true)

-- across year end, December (P01 P02): six months ran out May 10 2021
#guard (contestBarred {completionDate := {year := 2020, month := 11, day := 10}, actionBroughtDate := {year := 2021, month := 5, day := 11}} == true)

-- across year end, December within (P01): before May 10 2021
#guard (contestBarred {completionDate := {year := 2020, month := 11, day := 10}, actionBroughtDate := {year := 2021, month := 5, day := 9}} == false)

-- not a covered proceeding, late (P01): section does not reach other acts
#guard (contestBarred {coveredProceeding := false, completionDate := {year := 2020, month := 1, day := 15}, actionBroughtDate := {year := 2022, month := 1, day := 15}} == false)

-- shorter statute, brought within it (P01 P03): within both periods
#guard (contestBarred {completionDate := {year := 2020, month := 1, day := 15}, actionBroughtDate := {year := 2020, month := 2, day := 15}, shorterStatutePeriodMonths := some 3} == false)

-- shorter statute, brought after it but within six months (P01 P03): shorter 3-month period still governs
#guard (contestBarred {completionDate := {year := 2020, month := 1, day := 15}, actionBroughtDate := {year := 2020, month := 5, day := 15}, shorterStatutePeriodMonths := some 3} == true)

-- shorter statute, after six months (P01 P02 P03): late under both
#guard (contestBarred {completionDate := {year := 2020, month := 1, day := 15}, actionBroughtDate := {year := 2020, month := 8, day := 1}, shorterStatutePeriodMonths := some 3} == true)

end CaliforniaLaw.CCP.S349_1
