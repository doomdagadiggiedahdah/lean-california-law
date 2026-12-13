/-!
# Code of Civil Procedure § 340.4

Status: **passed**

## The law

Stats. 1992, Ch. 163, Sec. 16 (AB 2641, 1991-92 session). In force from 1994-01-01.

**P01** An action by or on behalf of a minor for personal injuries sustained before or in the course of his or her birth must be commenced within six years after the date of birth, and the time the minor is under any disability mentioned in Section 352 shall not be excluded in computing the time limited for the commencement of the action.
-/

/-!
## Choices made where the text is open

- "Within six years after the date of birth": the last day is taken to be the sixth anniversary. For a 29 February birth, the anniversary in a non-leap year is taken as 1 March. A person should confirm both.
- The header has no field for tolling other than Section 352 disability, so no other tolling is modelled.
- Birth on February 29: the section doesn't say whether the sixth anniversary falls on Feb 28 or Mar 1 in a non-leap year.
- Action commenced before the date of birth (or on impossible dates): not addressed.
-/

/-!
## Points a checker marked as unclear or missing

- for a 29 February birth date, the ordinal helper treats the sixth 'anniversary' in a non-leap year as 1 March, so filing on 1 March is timely. Whether the last day is 28 February or 1 March is not settled by the text.
- when the action is not a birth-injury action by or for a minor, commencedInTime returns 0. That is the same value as 'late', even though the section says nothing about such actions. The doc comment states this convention.
-/

namespace CaliforniaLaw.CCP.S340_4

/-- A calendar date. -/
structure Date where
  /-- Year (e.g. 2020). -/
  year : Nat := 2000
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month, 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one action for prenatal or birth injuries. -/
structure Case where
  /-- The action is by or on behalf of a minor for personal injuries sustained before or in the course
  of the minor's birth (P01). -/
  birthInjuryActionByMinor : Bool := true
  /-- Date of birth (P01). -/
  birthDate : Date := {}
  /-- Date the action was commenced (P01). -/
  commencedDate : Date := {}
  /-- The minor is under a disability mentioned in Section 352 (P01); this does NOT extend the time. -/
  underSection352Disability : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the action is of the kind covered and was commenced no later than the sixth anniversary of the
date of birth (disability time is not excluded); 0 if covered but commenced later; 0 also if the action
is not of the covered kind (this section then says nothing). -/
/- Helpers: a day number for a date (Feb 29 of a non-leap year counts as Mar 1), and adding years. -/
def isLeapYear (y : Nat) : Bool := (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

def cumDays (m : Nat) : Nat :=
  match m with
  | 1 => 0
  | 2 => 31
  | 3 => 59
  | 4 => 90
  | 5 => 120
  | 6 => 151
  | 7 => 181
  | 8 => 212
  | 9 => 243
  | 10 => 273
  | 11 => 304
  | _ => 334

def ordinal (d : Date) : Nat :=
  365 * d.year + ((d.year - 1) / 4 - (d.year - 1) / 100 + (d.year - 1) / 400) + cumDays d.month
    + (if isLeapYear d.year = true ∧ d.month > 2 then 1 else 0) + d.day

def addYears (d : Date) (n : Nat) : Date := { d with year := d.year + n }

/- P01: "An action by or on behalf of a minor for personal injuries sustained before or in the course of
his or her birth must be commenced within six years after the date of birth, and the time the minor is
under any disability mentioned in Section 352 shall not be excluded in computing the time limited for
the commencement of the action." The disability flag is deliberately ignored. Plainest reading:
the last day is the sixth anniversary of the birth date. -/
def commencedInTime (c : Case) : Nat :=
  if c.birthInjuryActionByMinor then
    if ordinal c.commencedDate ≤ ordinal (addYears c.birthDate 6) then 1 else 0
  else 0

def ymd (y m d : Nat) : Date := { year := y, month := m, day := d }

#guard commencedInTime { birthDate := ymd 2000 1 1, commencedDate := ymd 2006 1 1 } == 1
#guard commencedInTime { birthDate := ymd 2000 1 1, commencedDate := ymd 2006 1 2 } == 0
#guard commencedInTime { birthDate := ymd 2000 1 1, commencedDate := ymd 2005 12 31 } == 1
#guard commencedInTime { birthDate := ymd 2000 1 1, commencedDate := ymd 2006 6 1 } == 0
#guard commencedInTime { birthDate := ymd 2000 1 1, commencedDate := ymd 2006 1 2, underSection352Disability := true } == 0
#guard commencedInTime { birthDate := ymd 2000 1 1, commencedDate := ymd 2006 1 1, underSection352Disability := true } == 1
#guard commencedInTime { birthInjuryActionByMinor := false, birthDate := ymd 2000 1 1, commencedDate := ymd 2001 1 1 } == 0
#guard commencedInTime { birthDate := ymd 2000 12 31, commencedDate := ymd 2006 12 31 } == 1
#guard commencedInTime { birthDate := ymd 2000 12 31, commencedDate := ymd 2007 1 1 } == 0
#guard commencedInTime { birthDate := ymd 2000 1 1, commencedDate := ymd 2000 1 1 } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- on sixth anniversary (P01): within six years after the date of birth: last day is the sixth anniversary
#guard (commencedInTime ({birthDate := {year := 2010, month := 3, day := 15}, commencedDate := {year := 2016, month := 3, day := 15}} : Case) == 1)

-- day after sixth anniversary (P01): past six years
#guard (commencedInTime ({birthDate := {year := 2010, month := 3, day := 15}, commencedDate := {year := 2016, month := 3, day := 16}} : Case) == 0)

-- day before sixth anniversary (P01): within six years
#guard (commencedInTime ({birthDate := {year := 2010, month := 3, day := 15}, commencedDate := {year := 2016, month := 3, day := 14}} : Case) == 1)

-- earlier month of sixth year (P01): before anniversary
#guard (commencedInTime ({birthDate := {year := 2010, month := 3, day := 15}, commencedDate := {year := 2016, month := 2, day := 20}} : Case) == 1)

-- later month of sixth year (P01): after anniversary
#guard (commencedInTime ({birthDate := {year := 2010, month := 3, day := 15}, commencedDate := {year := 2016, month := 4, day := 1}} : Case) == 0)

-- seven years later (P01): well past six years
#guard (commencedInTime ({birthDate := {year := 2010, month := 3, day := 15}, commencedDate := {year := 2017, month := 1, day := 1}} : Case) == 0)

-- year boundary on anniversary (P01): sixth anniversary
#guard (commencedInTime ({birthDate := {year := 2010, month := 12, day := 31}, commencedDate := {year := 2016, month := 12, day := 31}} : Case) == 1)

-- year boundary day after (P01): one day after sixth anniversary
#guard (commencedInTime ({birthDate := {year := 2010, month := 12, day := 31}, commencedDate := {year := 2017, month := 1, day := 1}} : Case) == 0)

-- year boundary, earlier day next year (P01): before 2016-01-01 anniversary
#guard (commencedInTime ({birthDate := {year := 2010, month := 1, day := 1}, commencedDate := {year := 2015, month := 12, day := 31}} : Case) == 1)

-- disability, late (P01): time under 352 disability is not excluded
#guard (commencedInTime ({birthDate := {year := 2010, month := 3, day := 15}, commencedDate := {year := 2016, month := 3, day := 16}, underSection352Disability := true} : Case) == 0)

-- disability, years later (P01): minority does not toll the period
#guard (commencedInTime ({birthDate := {year := 2010, month := 3, day := 15}, commencedDate := {year := 2028, month := 3, day := 16}, underSection352Disability := true} : Case) == 0)

-- disability, timely (P01): within six years regardless
#guard (commencedInTime ({birthDate := {year := 2010, month := 3, day := 15}, commencedDate := {year := 2015, month := 6, day := 1}, underSection352Disability := true} : Case) == 1)

-- not covered action (P01): header: 0 if not the covered kind
#guard (commencedInTime ({birthInjuryActionByMinor := false, birthDate := {year := 2010, month := 3, day := 15}, commencedDate := {year := 2012, month := 3, day := 15}} : Case) == 0)

-- commenced on birth date (P01): well within six years
#guard (commencedInTime ({birthDate := {year := 2010, month := 3, day := 15}, commencedDate := {year := 2010, month := 3, day := 15}} : Case) == 1)

end CaliforniaLaw.CCP.S340_4
