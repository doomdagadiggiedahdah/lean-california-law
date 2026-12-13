/-!
# Code of Civil Procedure § 328

Status: **passed**

## The law

Stats. 2014, Ch. 144, Sec. 3 (AB 1847, 2013-14 session). In force from 2015-01-01.

**P01** If a person entitled to commence an action for the recovery of real property, or for the recovery of the possession thereof, or to make an entry or defense founded on the title to real property, or to rents or services out of the property, is, at the time title first descends or accrues, either under the age of majority or lacking legal capacity to make decisions, the time, not exceeding 20 years, during which the disability
continues is not deemed a portion of the time in this chapter limited for the commencement of the action, or the making of the entry or defense, but the action may be commenced, or entry or defense made, within the period of five years after the disability shall cease, or after the death of the person entitled, who shall die under the disability.

**P02** The action shall not be commenced, or entry or defense made, after that period.
-/

/-!
## Choices made where the text is open

- Does the 20-year cap run from accrual (as modelled: disability time counted out only up to accrual + 20 years, then 5 more years) or does it limit the length of disability time added to the ordinary period? The header's description was followed.
- If the ordinary chapter period (ordinaryPeriodYears) would end later than the date computed here, does the later date govern? The section is read as giving only the five-years-after-disability date; ordinaryPeriodYears is unused.
- If both a cessation date and a death date are given, the earlier is used.
- Date arithmetic: 29 February plus whole years is moved to the last day of February. The last day itself is treated as timely.
- Does the person who dies under disability need to have died before the disability would otherwise have ceased? Assumed that the supplied death date is enough.
- Is a person who is a minor at accrual and later lacks capacity a continuing disability? Not addressed; only the supplied cessation date is used.
- Disability lasting more than 20 years: it's unclear whether the deadline is still five years after it ceased, or whether the 20-year cap on excluded time sets an earlier deadline (accrual + 20 years + the ordinary period).
- Ordinary period other than 5 years (e.g. 10): it's unclear whether the deadline is five years after the disability ends, or the ordinary period extended by the excluded disability time, whichever is later.
- Disability still continuing on asOfDate: the time is not counted, so the action might be timely, but the header gives no last day. stillTimely is unclear.
- Whether "within five years after" ends on the anniversary date itself or on the day before. The tests assume the anniversary is the last day, as the header says "five years after".
- Five years after 29 February: unclear whether the end date is 28 February or 1 March.
-/

/-!
## Points a checker marked as unclear or missing

- the code ignores ordinaryPeriodYears and treats 5 years after the disability ends as the only deadline. A reading in which the tolled ordinary period ALSO runs, so the deadline is the later of the two, would give a longer deadline whenever the ordinary period is longer than 5 years. The text ('but ... within five years after', with P02 'after that period') supports both readings.
- audit 1 case 0: Reading 1: the 'but' clause on its own allows suit within five years after the disability ends, so suing on 2030-06-01 after the disability ended on 2030-01-01 is timely. Reading 2: the 20-year cap on excluded disability time limits the whole extension, so if the disability lasted more than 20 years from accrual, the period may already have run even though only five months have passed since it ended. The words support both readings.
- if the disability has not yet ended, the code returns none and stillTimely is false. Yet under P01 the action is plainly not time-barred while the disability continues (within 20 years of accrual).
-/

namespace CaliforniaLaw.CCP.S328

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one person entitled to sue over real property. -/
structure Case where
  /-- The matter is an action to recover real property or possession, or an entry or defense founded on title to real property, or to rents or services out of the property (P01). -/
  coveredRealPropertyMatter : Bool := false
  /-- At the time title first descended or accrued, the person was under the age of majority (P01). -/
  underAgeAtAccrual : Bool := false
  /-- At that time the person lacked legal capacity to make decisions (P01). -/
  lackedCapacityAtAccrual : Bool := false
  /-- Date the title first descended or accrued (P01). -/
  titleAccrualDate : Date := {}
  /-- Date the disability ceased; none if it has not ceased (P01). -/
  disabilityCeasedDate : Option Date := none
  /-- Date the person died, if they died under the disability; none otherwise (P01). -/
  deathUnderDisabilityDate : Option Date := none
  /-- The limitation period in years that the rest of the chapter gives for this matter, counted from accrual (P01 "the time in this chapter limited"). Not stated in this section. -/
  ordinaryPeriodYears : Nat := 5
  /-- The date on which the question is asked, for timeliness (P01, P02). -/
  asOfDate : Date := {}
  deriving DecidableEq, Repr

/-- Helper: a is on or before b. -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year) ||
    (a.year == b.year && (decide (a.month < b.month) ||
      (a.month == b.month && decide (a.day ≤ b.day))))

/-- Helper: leap year. -/
def isLeapYear (y : Nat) : Bool :=
  (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

/-- Helper: days in a month. -/
def daysInMonth (y m : Nat) : Nat :=
  if m == 2 then (if isLeapYear y then 29 else 28)
  else if m == 4 || m == 6 || m == 9 || m == 11 then 30
  else 31

/-- Helper: add whole years; a day that does not exist (29 Feb) is moved back to the month's last day.
Plainest reading; the text does not say. -/
def addYears (d : Date) (n : Nat) : Date :=
  let y := d.year + n
  { year := y, month := d.month, day := min d.day (daysInMonth y d.month) }

/-- Helper: the date the disability ended (cessation or death, whichever is earlier if both given). -/
def disabilityEnd (c : Case) : Option Date :=
  match c.disabilityCeasedDate, c.deathUnderDisabilityDate with
  | some a, some b => some (if dateLe a b then a else b)
  | some a, none => some a
  | none, some b => some b
  | none, none => none

/-- The last day on which the action may be commenced or the entry or defense made under this section:
five years after the disability ceased or after the death under the disability, with disability time
counted out only up to 20 years. None if this section gives no extension (not a covered matter, no
disability at accrual) or if the disability has neither ceased nor ended in death. Does NOT say what
happens under other sections. -/
-- P01: "the time, not exceeding 20 years, during which the disability continues is not deemed a
-- portion of the time ... limited ... but the action may be commenced ... within the period of five
-- years after the disability shall cease, or after the death of the person entitled, who shall die
-- under the disability."
-- Reading: disability time counts out up to 20 years from accrual; last day = (end of disability,
-- capped at accrual + 20 years) + 5 years.
def lastDayToCommence (c : Case) : Option Date :=
  if c.coveredRealPropertyMatter && (c.underAgeAtAccrual || c.lackedCapacityAtAccrual) then
    match disabilityEnd c with
    | none => none
    | some e =>
      let cap := addYears c.titleAccrualDate 20
      let e' := if dateLe e cap then e else cap
      some (addYears e' 5)
  else none

/-- Whether the action may still be commenced on `asOfDate` by relying on this section (P01, P02). -/
-- P02: "The action shall not be commenced, or entry or defense made, after that period."
-- The last day itself is still timely.
def stillTimely (c : Case) : Bool :=
  match lastDayToCommence c with
  | some d => dateLe c.asOfDate d
  | none => false

def tBase : Case :=
  { coveredRealPropertyMatter := true, underAgeAtAccrual := true,
    titleAccrualDate := { year := 2000, month := 3, day := 1 },
    disabilityCeasedDate := some { year := 2010, month := 1, day := 1 } }

#guard lastDayToCommence tBase = some ({ year := 2015, month := 1, day := 1 } : Date)
#guard stillTimely { tBase with asOfDate := { year := 2015, month := 1, day := 1 } } = true
#guard stillTimely { tBase with asOfDate := { year := 2015, month := 1, day := 2 } } = false
#guard stillTimely { tBase with asOfDate := { year := 2014, month := 12, day := 31 } } = true
-- 20-year cap: disability ended 2030, counted only to 2020-03-01, plus 5
#guard lastDayToCommence { tBase with disabilityCeasedDate := some { year := 2030, month := 1, day := 1 } }
  = some ({ year := 2025, month := 3, day := 1 } : Date)
-- exactly 20 years
#guard lastDayToCommence { tBase with disabilityCeasedDate := some { year := 2020, month := 3, day := 1 } }
  = some ({ year := 2025, month := 3, day := 1 } : Date)
-- death under disability
#guard lastDayToCommence { tBase with disabilityCeasedDate := none, deathUnderDisabilityDate := some { year := 2004, month := 6, day := 15 } }
  = some ({ year := 2009, month := 6, day := 15 } : Date)
-- not covered / no disability / not ended
#guard lastDayToCommence { tBase with coveredRealPropertyMatter := false } = none
#guard lastDayToCommence { tBase with underAgeAtAccrual := false } = none
#guard lastDayToCommence { tBase with disabilityCeasedDate := none } = none
#guard lastDayToCommence { tBase with underAgeAtAccrual := false, lackedCapacityAtAccrual := true }
  = some ({ year := 2015, month := 1, day := 1 } : Date)

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- minor, disability ceased (P01): five years after the disability ceased
#guard (decide (lastDayToCommence {coveredRealPropertyMatter := true, underAgeAtAccrual := true, titleAccrualDate := {year := 2000, month := 6, day := 1}, disabilityCeasedDate := some {year := 2010, month := 3, day := 15}} = some {year := 2015, month := 3, day := 15}))

-- lacking capacity, disability ceased (P01): lack of legal capacity is the other disability
#guard (decide (lastDayToCommence {coveredRealPropertyMatter := true, lackedCapacityAtAccrual := true, titleAccrualDate := {year := 2000, month := 6, day := 1}, disabilityCeasedDate := some {year := 2010, month := 3, day := 15}} = some {year := 2015, month := 3, day := 15}))

-- both disabilities (P01): five years after cessation
#guard (decide (lastDayToCommence {coveredRealPropertyMatter := true, underAgeAtAccrual := true, lackedCapacityAtAccrual := true, titleAccrualDate := {year := 2000, month := 6, day := 1}, disabilityCeasedDate := some {year := 2010, month := 3, day := 15}} = some {year := 2015, month := 3, day := 15}))

-- disability exactly 20 years (P01): 20 years is within the cap; five years after cessation
#guard (decide (lastDayToCommence {coveredRealPropertyMatter := true, underAgeAtAccrual := true, titleAccrualDate := {year := 1990, month := 6, day := 1}, disabilityCeasedDate := some {year := 2010, month := 6, day := 1}} = some {year := 2015, month := 6, day := 1}))

-- died under disability (P01): five years after death under the disability
#guard (decide (lastDayToCommence {coveredRealPropertyMatter := true, underAgeAtAccrual := true, titleAccrualDate := {year := 2000, month := 6, day := 1}, deathUnderDisabilityDate := some {year := 2012, month := 8, day := 20}} = some {year := 2017, month := 8, day := 20}))

-- not a covered matter (P01): section covers only real property matters
#guard (decide (lastDayToCommence {coveredRealPropertyMatter := false, underAgeAtAccrual := true, titleAccrualDate := {year := 2000, month := 6, day := 1}, disabilityCeasedDate := some {year := 2010, month := 3, day := 15}} = (none : Option Date)))

-- no disability at accrual (P01): no disability when title accrued
#guard (decide (lastDayToCommence {coveredRealPropertyMatter := true, titleAccrualDate := {year := 2000, month := 6, day := 1}, disabilityCeasedDate := some {year := 2010, month := 3, day := 15}} = (none : Option Date)))

-- disability continuing (P01): neither ceased nor ended in death
#guard (decide (lastDayToCommence {coveredRealPropertyMatter := true, underAgeAtAccrual := true, titleAccrualDate := {year := 2000, month := 6, day := 1}} = (none : Option Date)))

-- timely on last day (P01 P02): within five years after cessation
#guard (stillTimely {coveredRealPropertyMatter := true, underAgeAtAccrual := true, titleAccrualDate := {year := 2000, month := 6, day := 1}, disabilityCeasedDate := some {year := 2010, month := 3, day := 15}, asOfDate := {year := 2015, month := 3, day := 15}} == true)

-- timely day before last day (P01 P02): inside the period
#guard (stillTimely {coveredRealPropertyMatter := true, underAgeAtAccrual := true, titleAccrualDate := {year := 2000, month := 6, day := 1}, disabilityCeasedDate := some {year := 2010, month := 3, day := 15}, asOfDate := {year := 2015, month := 3, day := 14}} == true)

-- untimely day after last day (P01 P02): not after that period (P02)
#guard (stillTimely {coveredRealPropertyMatter := true, underAgeAtAccrual := true, titleAccrualDate := {year := 2000, month := 6, day := 1}, disabilityCeasedDate := some {year := 2010, month := 3, day := 15}, asOfDate := {year := 2015, month := 3, day := 16}} == false)

-- untimely a year later (P01 P02): past the five year period
#guard (stillTimely {coveredRealPropertyMatter := true, underAgeAtAccrual := true, titleAccrualDate := {year := 2000, month := 6, day := 1}, disabilityCeasedDate := some {year := 2010, month := 3, day := 15}, asOfDate := {year := 2016, month := 3, day := 15}} == false)

-- timely mid-period (P01): within five years after cessation
#guard (stillTimely {coveredRealPropertyMatter := true, lackedCapacityAtAccrual := true, titleAccrualDate := {year := 2000, month := 6, day := 1}, disabilityCeasedDate := some {year := 2010, month := 3, day := 15}, asOfDate := {year := 2012, month := 1, day := 1}} == true)

-- death case on last day (P01 P02): within five years after death
#guard (stillTimely {coveredRealPropertyMatter := true, underAgeAtAccrual := true, titleAccrualDate := {year := 2000, month := 6, day := 1}, deathUnderDisabilityDate := some {year := 2012, month := 8, day := 20}, asOfDate := {year := 2017, month := 8, day := 20}} == true)

-- death case day after (P01 P02): after the five year period
#guard (stillTimely {coveredRealPropertyMatter := true, underAgeAtAccrual := true, titleAccrualDate := {year := 2000, month := 6, day := 1}, deathUnderDisabilityDate := some {year := 2012, month := 8, day := 20}, asOfDate := {year := 2017, month := 8, day := 21}} == false)

-- not covered, cannot rely on section (P01): section gives no extension
#guard (stillTimely {coveredRealPropertyMatter := false, underAgeAtAccrual := true, titleAccrualDate := {year := 2000, month := 6, day := 1}, disabilityCeasedDate := some {year := 2010, month := 3, day := 15}, asOfDate := {year := 2012, month := 1, day := 1}} == false)

-- no disability, cannot rely on section (P01): section gives no extension
#guard (stillTimely {coveredRealPropertyMatter := true, titleAccrualDate := {year := 2000, month := 6, day := 1}, disabilityCeasedDate := some {year := 2010, month := 3, day := 15}, asOfDate := {year := 2012, month := 1, day := 1}} == false)

end CaliforniaLaw.CCP.S328
