/-!
# Labor Code § 860

Status: **passed**

## The law

Stats. 2016, Ch. 313, Sec. 2 (AB 1066, 2015-16 session). In force from 2017-01-01.

**P01** Notwithstanding any other provision of law, including Chapter 1 (commencing with Section 500):

**P02** (a) (1) Commencing January 1, 2019, except as provided in paragraph (2), any person employed in an agricultural occupation shall not be employed more than nine and one-half hours in any one workday or work in excess of 55 hours in any one workweek, unless the employee receives one and one-half
times that employee’s regular rate of pay for all hours worked over nine and one-half hours in any workday or over 55 hours in any workweek.

**P03** (2) This subdivision shall apply to an employer who employs 25 or fewer employees commencing January 1, 2022.

**P04** (b) (1) Commencing January 1, 2020, except as provided in paragraph (2), any person employed in an agricultural occupation shall not be employed more than
nine hours in any one workday or work in excess of 50 hours in any one workweek, unless the employee receives one and one-half times that employee’s regular rate of pay for all hours worked over nine hours in any workday or over 50 hours in any workweek.

**P05** (2) This subdivision shall apply to an employer who employs 25 or fewer employees commencing January 1, 2023.

**P06** (c) (1) Commencing January 1, 2021, except as provided in
paragraph (2), any person employed in an agricultural occupation shall not be employed more than eight and one-half hours in any one workday or work in excess of 45 hours in any one workweek, unless the employee receives one and one-half times that employee’s regular rate of pay for all hours worked over eight and one-half hours in any workday or over 45 hours in any workweek.

**P07** (2) This subdivision shall apply to an employer who employs 25 or fewer employees commencing January 1, 2024.

**P08** (d) (1) Commencing January 1, 2022,
except as provided in paragraph (2), any person employed in an agricultural occupation shall not be employed more than eight hours in any one workday or work in excess of 40 hours in any one workweek, unless the employee receives one and one-half times that employee’s regular rate of pay for all hours worked over eight hours in any workday or over 40 hours in any workweek.

**P09** (2) This subdivision shall apply to an employer who employs 25 or fewer employees commencing January 1, 2025.
-/

/-!
## Choices made where the text is open

- The text says "shall not be employed more than ... unless" overtime is paid; I modelled it as the minutes that must be paid at 1.5x. Confirm that is the intended output.
- A minute over both the daily and weekly limit is counted once; I assumed weekly-over minutes are the last minutes worked in the week, in day order. Confirm.
- Subdivision (2) of each step says it applies to employers with "25 or fewer employees" from the later date. I read "25 or fewer" as count <= 25 and larger employers as count > 25; the text does not say when the employee count is measured.
- A workweek starting before a step date but running past it is tested wholly under the schedule on its first day (as the header says); the statute does not say this.
- Header may be missing: the workday's day-of-week/seventh-day facts and whether hours are tracked per "workday" crossing midnight are not given.
- A week with both daily and weekly overtime: the section does not say whether minutes already over the daily limit count toward the weekly total, so the overtime count for such a week is not fixed by the text.
-/

/-!
## Points a checker marked as unclear or missing

- all hours worked, including hours already over the daily limit, count toward the weekly limit, and each minute is counted once (the union of daily and weekly excess). The section does not say whether daily overtime hours are excluded from the weekly total, so the literal union reading is fair.
- the whole workweek is tested under the schedule in force on workweekStart, and workdays carry no dates. For a week that spans January 1 (for example, starting 2021-12-29 for a large employer), a workday on or after 2022-01-01 should be tested against the 8-hour limit of (d), but the facts cannot place that day after the change. The code applies the 8.5-hour limit, which can undercount overtime.
-/

namespace CaliforniaLaw.LAB.S860

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2022. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one employee's workweek (LAB 860). -/
structure Case where
  /-- P02-P09: the employee is employed in an agricultural occupation. -/
  inAgriculturalOccupation : Bool := false
  /-- P03, P05, P07, P09: number of employees the employer employs. 25 or fewer puts the employer on the later schedule. -/
  employerEmployeeCount : Nat := 0
  /-- P02-P09: first day of the workweek. The whole workweek is tested under the schedule in force on this date. -/
  workweekStart : Date := {}
  /-- P02-P09: minutes actually worked on each workday of the workweek, one entry per workday (up to 7). -/
  minutesWorkedPerDay : List Nat := []
  deriving DecidableEq, Repr

/-- Sortable number for a date (year, month, day). -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/- "(a) (1) Commencing January 1, 2019 ... nine and one-half hours in any one workday or ... 55 hours in any one workweek"
   "(b) (1) Commencing January 1, 2020 ... nine hours ... 50 hours"
   "(c) (1) Commencing January 1, 2021 ... eight and one-half hours ... 45 hours"
   "(d) (1) Commencing January 1, 2022 ... eight hours ... 40 hours"
   "(2) This subdivision shall apply to an employer who employs 25 or fewer employees commencing January 1, 2022 / 2023 / 2024 / 2025."
   Limits in minutes (daily, weekly). Small employers: same steps three years later (+30000 in dateKey). -/
def limitsFor (small : Bool) (d : Date) : Option (Nat × Nat) :=
  let k := dateKey d
  let off : Nat := if small then 30000 else 0
  if k ≥ 20220101 + off then some (480, 2400)
  else if k ≥ 20210101 + off then some (510, 2700)
  else if k ≥ 20200101 + off then some (540, 3000)
  else if k ≥ 20190101 + off then some (570, 3300)
  else none

/- "unless the employee receives one and one-half times that employee's regular rate of pay for all hours worked over ... in any workday or over ... in any workweek."
   Per day: p = minutes already worked earlier in the week, d = minutes today. Daily-over minutes are the last (d - D) minutes
   of the day; weekly-over minutes are the last min d (p + d - W) minutes. Both are suffixes of the day, so a minute in both
   counts once: take the larger. -/
def overtimeGo (D W : Nat) : Nat → List Nat → Nat
  | _, [] => 0
  | p, d :: ds => max (d - D) (min d (p + d - W)) + overtimeGo D W (p + d) ds

/-- Number of minutes in the workweek that must be paid at one and one-half times the regular rate under this section. A minute counts once even if it is over both the daily and weekly limit. Limits (daily/weekly): larger employers 9.5h/55h from 2019-01-01, 9h/50h from 2020, 8.5h/45h from 2021, 8h/40h from 2022; employers with 25 or fewer employees get the same steps three years later (2022, 2023, 2024, 2025). Before the first step the section sets no limit (answer 0). Does NOT cover other overtime rules (Section 862, Chapter 1) or the pay amount. -/
def overtimeMinutes (c : Case) : Nat :=
  if c.inAgriculturalOccupation then
    match limitsFor (decide (c.employerEmployeeCount ≤ 25)) c.workweekStart with
    | none => 0
    | some (D, W) => overtimeGo D W 0 c.minutesWorkedPerDay
  else 0

def t (n y m d : Nat) (ms : List Nat) : Case :=
  { inAgriculturalOccupation := true, employerEmployeeCount := n,
    workweekStart := { year := y, month := m, day := d }, minutesWorkedPerDay := ms }

#guard overtimeMinutes (t 30 2022 1 1 [540]) = 60
#guard overtimeMinutes (t 30 2022 1 1 [480]) = 0
#guard overtimeMinutes (t 30 2022 1 1 [481]) = 1
#guard overtimeMinutes (t 30 2022 1 1 [480, 480, 480, 480, 480, 480]) = 480
#guard overtimeMinutes (t 30 2022 1 1 [600, 600, 600, 600, 600]) = 1080
#guard overtimeMinutes (t 25 2022 1 1 [570]) = 0
#guard overtimeMinutes (t 25 2022 1 1 [571]) = 1
#guard overtimeMinutes (t 25 2024 12 31 [511]) = 1
#guard overtimeMinutes (t 25 2025 1 1 [480]) = 0
#guard overtimeMinutes (t 25 2025 1 1 [481]) = 1
#guard overtimeMinutes (t 30 2018 12 31 [900]) = 0
#guard overtimeMinutes (t 30 2019 1 1 [570]) = 0
#guard overtimeMinutes (t 30 2019 1 1 [571]) = 1
#guard overtimeMinutes { t 30 2022 1 1 [900] with inAgriculturalOccupation := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- large 2019-01-01, 571 min (P02): one minute over 9.5h on first day
#guard (overtimeMinutes {inAgriculturalOccupation := true, employerEmployeeCount := 26, workweekStart := ⟨2019, 1, 1⟩, minutesWorkedPerDay := [571]} == 1)

-- large 2019-01-01, 570 min (P02): exactly 9.5h
#guard (overtimeMinutes {inAgriculturalOccupation := true, employerEmployeeCount := 26, workweekStart := ⟨2019, 1, 1⟩, minutesWorkedPerDay := [570]} == 0)

-- large 2018-12-31, 600 min (P02): before first step
#guard (overtimeMinutes {inAgriculturalOccupation := true, employerEmployeeCount := 26, workweekStart := ⟨2018, 12, 31⟩, minutesWorkedPerDay := [600]} == 0)

-- large 2019, 600 min (P02): 600-570
#guard (overtimeMinutes {inAgriculturalOccupation := true, employerEmployeeCount := 26, workweekStart := ⟨2019, 1, 7⟩, minutesWorkedPerDay := [600]} == 30)

-- large 2019, weekly 57h (P02): 3420-3300, no daily
#guard (overtimeMinutes {inAgriculturalOccupation := true, employerEmployeeCount := 26, workweekStart := ⟨2019, 3, 4⟩, minutesWorkedPerDay := [570, 570, 570, 570, 570, 570]} == 120)

-- large 2020, 541 min (P04): over 9h
#guard (overtimeMinutes {inAgriculturalOccupation := true, employerEmployeeCount := 26, workweekStart := ⟨2020, 6, 1⟩, minutesWorkedPerDay := [541]} == 1)

-- large 2020, weekly 54h (P04): 3240-3000
#guard (overtimeMinutes {inAgriculturalOccupation := true, employerEmployeeCount := 26, workweekStart := ⟨2020, 6, 1⟩, minutesWorkedPerDay := [540, 540, 540, 540, 540, 540]} == 240)

-- large 2021, 600 min (P06): 600-510
#guard (overtimeMinutes {inAgriculturalOccupation := true, employerEmployeeCount := 26, workweekStart := ⟨2021, 5, 3⟩, minutesWorkedPerDay := [600]} == 90)

-- large 2021, weekly 51h (P06): 3060-2700
#guard (overtimeMinutes {inAgriculturalOccupation := true, employerEmployeeCount := 26, workweekStart := ⟨2021, 5, 3⟩, minutesWorkedPerDay := [510, 510, 510, 510, 510, 510]} == 360)

-- small 25 in 2021 (P03): 25 or fewer start 2022
#guard (overtimeMinutes {inAgriculturalOccupation := true, employerEmployeeCount := 25, workweekStart := ⟨2021, 5, 3⟩, minutesWorkedPerDay := [600]} == 0)

-- small 2022, 600 min (P02 P03): small on 9.5h in 2022
#guard (overtimeMinutes {inAgriculturalOccupation := true, employerEmployeeCount := 25, workweekStart := ⟨2022, 3, 7⟩, minutesWorkedPerDay := [600]} == 30)

-- large 2022, exactly 40h (P08): 8h days, 40h week
#guard (overtimeMinutes {inAgriculturalOccupation := true, employerEmployeeCount := 26, workweekStart := ⟨2022, 3, 7⟩, minutesWorkedPerDay := [480, 480, 480, 480, 480]} == 0)

-- large 2022, 40h plus 1 min (P08): 2401-2400
#guard (overtimeMinutes {inAgriculturalOccupation := true, employerEmployeeCount := 26, workweekStart := ⟨2022, 3, 7⟩, minutesWorkedPerDay := [480, 480, 480, 480, 480, 1]} == 1)

-- large 2022, 481 min (P08): over 8h
#guard (overtimeMinutes {inAgriculturalOccupation := true, employerEmployeeCount := 26, workweekStart := ⟨2022, 3, 7⟩, minutesWorkedPerDay := [481]} == 1)

-- large 2023, two 10h days (P08): 120+120
#guard (overtimeMinutes {inAgriculturalOccupation := true, employerEmployeeCount := 26, workweekStart := ⟨2023, 1, 2⟩, minutesWorkedPerDay := [600, 600]} == 240)

-- small 2023, weekly 54h (P05): small on 9h/50h in 2023
#guard (overtimeMinutes {inAgriculturalOccupation := true, employerEmployeeCount := 25, workweekStart := ⟨2023, 2, 6⟩, minutesWorkedPerDay := [540, 540, 540, 540, 540, 540]} == 240)

-- small late 2024, 481 (P07): 8.5h limit in 2024
#guard (overtimeMinutes {inAgriculturalOccupation := true, employerEmployeeCount := 25, workweekStart := ⟨2024, 12, 30⟩, minutesWorkedPerDay := [481]} == 0)

-- small late 2024, 511 (P07): over 8.5h
#guard (overtimeMinutes {inAgriculturalOccupation := true, employerEmployeeCount := 25, workweekStart := ⟨2024, 12, 30⟩, minutesWorkedPerDay := [511]} == 1)

-- small 2025, 481 (P09): 8h limit from 2025
#guard (overtimeMinutes {inAgriculturalOccupation := true, employerEmployeeCount := 25, workweekStart := ⟨2025, 1, 6⟩, minutesWorkedPerDay := [481]} == 1)

-- not agricultural (P02): only agricultural occupations
#guard (overtimeMinutes {inAgriculturalOccupation := false, employerEmployeeCount := 26, workweekStart := ⟨2023, 1, 2⟩, minutesWorkedPerDay := [600]} == 0)

end CaliforniaLaw.LAB.S860
