/-!
# Code of Civil Procedure § 116.250

Status: **passed**

## The law

Stats. 2003, Ch. 149, Sec. 4 (SB 79, 2003-04 session). In force from 2004-01-01.

**P01** (a) Sessions of the small claims court may be scheduled at any time and on any day, including Saturdays, but excluding other judicial holidays.

**P02** (b) Each small claims division of a superior court with seven or more judicial officers shall conduct at least one night session or Saturday session each month for the purpose of hearing small claims cases other than small claims appeals.

**P03** The term “session” includes, but is not limited to, a proceeding conducted by a member of the
State Bar acting as a mediator or referee.
-/

/-!
## Choices made where the text is open

- "Night session" is not defined (what hours count as night); the header has no time-of-day fact, so the count is taken as given.
- P01 "any time" is not modelled (no time-of-day fact); only the day kind is checked.
- Does "judicial officers" include commissioners, referees or temporary judges? The header counts a single total; I used it as given.
- "Each month" is read as each calendar month; a month with no held sessions fails the requirement for courts with seven or more officers.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'small claims division of a superior court with seven or more judicial officers' could count the officers of the court or of the division; the code counts the superior court's officers, which is a fair grammatical reading.
- P01 a Saturday that is also another judicial holiday (e.g. a holiday falling on Saturday) is not representable; DayKind.saturday is defined as not otherwise a holiday.
- P02 requires sessions 'for the purpose of hearing small claims cases other than small claims appeals'; whether a session qualifies is folded into the count nightOrSaturdaySessionsHeld rather than modeled.
-/

namespace CaliforniaLaw.CCP.S116_250

/-- Kind of day a session might be scheduled on (CCP 116.250). -/
inductive DayKind where
  /-- A day that is not a Saturday and not a judicial holiday. -/
  | ordinaryDay
  /-- A Saturday that is not otherwise a judicial holiday. -/
  | saturday
  /-- A judicial holiday other than a Saturday. -/
  | otherJudicialHoliday
  deriving DecidableEq, Repr

/-- Facts about a small claims division (CCP 116.250). -/
structure Case where
  /-- Day on which a session is proposed (P01). -/
  day : DayKind := DayKind.ordinaryDay
  /-- Total number of judicial officers of the SUPERIOR COURT that contains the small claims division (not only those serving in the division) (P02). -/
  superiorCourtJudicialOfficers : Nat := 0
  /-- Number of night or Saturday sessions the division held this month for hearing small claims cases other than small claims appeals; includes proceedings by a State Bar member acting as mediator or referee (P02, P03). -/
  nightOrSaturdaySessionsHeld : Nat := 0
  deriving DecidableEq, Repr

/-- True iff a session may be scheduled on the given day: any day including Saturday, but not other judicial holidays (P01). Does not cover time of day. -/
/- "Sessions of the small claims court may be scheduled at any time and on any day, including Saturdays, but excluding other judicial holidays." -/
def sessionMayBeScheduled (c : Case) : Bool :=
  match c.day with
  | DayKind.otherJudicialHoliday => false
  | _ => true

/-- Minimum number of night or Saturday sessions the division must conduct in a month: 1 if the superior court has seven or more judicial officers, else 0 (P02). -/
/- "Each small claims division of a superior court with seven or more judicial officers shall conduct at least one night session or Saturday session each month ..." -/
def minNightOrSaturdaySessions (c : Case) : Nat :=
  if c.superiorCourtJudicialOfficers ≥ 7 then 1 else 0

/-- True iff the division's monthly night or Saturday session requirement is met this month: sessions held is at least the minimum (P02, P03). -/
/- "The term “session” includes, but is not limited to, a proceeding conducted by a member of the State Bar acting as a mediator or referee."
   Such proceedings are already counted in nightOrSaturdaySessionsHeld (header). -/
def monthlyRequirementMet (c : Case) : Bool :=
  decide (minNightOrSaturdaySessions c ≤ c.nightOrSaturdaySessionsHeld)

#guard sessionMayBeScheduled { day := .saturday }
#guard sessionMayBeScheduled { day := .ordinaryDay }
#guard !sessionMayBeScheduled { day := .otherJudicialHoliday }
#guard minNightOrSaturdaySessions { superiorCourtJudicialOfficers := 7 } == 1
#guard minNightOrSaturdaySessions { superiorCourtJudicialOfficers := 6 } == 0
#guard minNightOrSaturdaySessions { superiorCourtJudicialOfficers := 8 } == 1
#guard !monthlyRequirementMet { superiorCourtJudicialOfficers := 7 }
#guard monthlyRequirementMet { superiorCourtJudicialOfficers := 7, nightOrSaturdaySessionsHeld := 1 }
#guard monthlyRequirementMet { superiorCourtJudicialOfficers := 6 }
#guard monthlyRequirementMet { superiorCourtJudicialOfficers := 7, nightOrSaturdaySessionsHeld := 2 }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary day (P01): any day
#guard (sessionMayBeScheduled {day := .ordinaryDay} == true)

-- Saturday (P01): including Saturdays
#guard (sessionMayBeScheduled {day := .saturday} == true)

-- other judicial holiday (P01): excluding other judicial holidays
#guard (sessionMayBeScheduled {day := .otherJudicialHoliday} == false)

-- 7 officers: minimum 1 (P02): seven or more
#guard (minNightOrSaturdaySessions {superiorCourtJudicialOfficers := 7} == 1)

-- 6 officers: minimum 0 (P02): fewer than seven
#guard (minNightOrSaturdaySessions {superiorCourtJudicialOfficers := 6} == 0)

-- 8 officers: minimum 1 (P02): seven or more
#guard (minNightOrSaturdaySessions {superiorCourtJudicialOfficers := 8} == 1)

-- 0 officers: minimum 0 (P02): fewer than seven
#guard (minNightOrSaturdaySessions {superiorCourtJudicialOfficers := 0} == 0)

-- 7 officers, 0 sessions (P02): at least one required
#guard (monthlyRequirementMet {superiorCourtJudicialOfficers := 7, nightOrSaturdaySessionsHeld := 0} == false)

-- 7 officers, 1 session (P02): at least one held
#guard (monthlyRequirementMet {superiorCourtJudicialOfficers := 7, nightOrSaturdaySessionsHeld := 1} == true)

-- 6 officers, 0 sessions (P02): no requirement
#guard (monthlyRequirementMet {superiorCourtJudicialOfficers := 6, nightOrSaturdaySessionsHeld := 0} == true)

-- 20 officers, 3 sessions (P02): at least one held
#guard (monthlyRequirementMet {superiorCourtJudicialOfficers := 20, nightOrSaturdaySessionsHeld := 3} == true)

-- 8 officers, 0 sessions (P02): at least one required
#guard (monthlyRequirementMet {superiorCourtJudicialOfficers := 8, nightOrSaturdaySessionsHeld := 0} == false)

end CaliforniaLaw.CCP.S116_250
