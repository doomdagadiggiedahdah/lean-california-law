/-!
# Labor Code § 862

Status: **passed**

## The law

Stats. 2016, Ch. 313, Sec. 2 (AB 1066, 2015-16 session). In force from 2017-01-01.

**P01** (a) Beginning January 1, 2022, except as provided in subdivision (c), and consistent with Section 510, any work performed by a person, employed in an agricultural occupation, in excess of 12 hours in one day shall be compensated at the rate of no less than twice the employee’s regular rate of pay.

**P02** (b) Consistent with Section 861, notwithstanding subdivision (a) or Section 863, the other provisions of Section 510 shall be applicable to workers in an agricultural occupation commencing January 1, 2019.

**P03** (c) Subdivision (a) shall apply to an employer who employs 25 or fewer employees commencing January 1, 2025.
-/

/-!
## Choices made where the text is open

- Subdivision (c) is read as delaying double time to 2025-01-01 for employers with 25 or fewer employees (25 counts as small); employers with more than 25 start 2022-01-01. Confirm this is not instead a separate rule.
- Other Section 510 overtime (P02) is not modelled; the header only asks for the 12-hour double-time minutes.
-/

/-!
## Points a checker marked as unclear or missing

- P02 (other Section 510 overtime provisions from 2019-01-01) is not modeled; the section points to 510, whose content is not in the text.
- the regular rate and how employees are counted (e.g. when employeeCount is measured) cannot be expressed.
-/

namespace CaliforniaLaw.LAB.S862

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2025
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one day's work by an agricultural worker. -/
structure Case where
  /-- P01: the person is employed in an agricultural occupation. -/
  inAgriculturalOccupation : Bool := true
  /-- P01, P03: the date the work was performed. -/
  workDate : Date := {}
  /-- P03: number of employees the employer employs. -/
  employeeCount : Nat := 0
  /-- P01: minutes of work performed by the person in the one day. -/
  minutesWorkedInDay : Nat := 0
  deriving DecidableEq, Repr

/-- Minutes of work in the day that must be paid at no less than twice the regular rate of pay (P01, P03): minutes beyond 720 (12 hours) in the day, only for agricultural workers, on or after 2022-01-01 for employers with more than 25 employees, and on or after 2025-01-01 for employers with 25 or fewer. Does NOT cover other Section 510 overtime (P02). -/
/- "(a) Beginning January 1, 2022, except as provided in subdivision (c), ... any work performed by a person, employed in an agricultural occupation, in excess of 12 hours in one day shall be compensated at the rate of no less than twice the employee's regular rate of pay."
   "(c) Subdivision (a) shall apply to an employer who employs 25 or fewer employees commencing January 1, 2025."
   Plainest reading: (c) delays the start to 2025 for employers with 25 or fewer employees. -/
def doubleTimeMinutes (c : Case) : Nat :=
  let n := c.workDate.year * 10000 + c.workDate.month * 100 + c.workDate.day
  let start := if c.employeeCount ≤ 25 then 20250101 else 20220101
  if c.inAgriculturalOccupation && decide (n ≥ start) then c.minutesWorkedInDay - 720 else 0

#guard doubleTimeMinutes { minutesWorkedInDay := 720 } == 0
#guard doubleTimeMinutes { minutesWorkedInDay := 721 } == 1
#guard doubleTimeMinutes { minutesWorkedInDay := 719 } == 0
#guard doubleTimeMinutes { minutesWorkedInDay := 800 } == 80
#guard doubleTimeMinutes { workDate := { year := 2024, month := 12, day := 31 }, minutesWorkedInDay := 800 } == 0
#guard doubleTimeMinutes { workDate := { year := 2025, month := 1, day := 1 }, minutesWorkedInDay := 800 } == 80
#guard doubleTimeMinutes { workDate := { year := 2021, month := 12, day := 31 }, employeeCount := 26, minutesWorkedInDay := 800 } == 0
#guard doubleTimeMinutes { workDate := { year := 2022, month := 1, day := 1 }, employeeCount := 26, minutesWorkedInDay := 800 } == 80
#guard doubleTimeMinutes { workDate := { year := 2022, month := 6, day := 1 }, employeeCount := 25, minutesWorkedInDay := 800 } == 0
#guard doubleTimeMinutes { inAgriculturalOccupation := false, minutesWorkedInDay := 800 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- large employer 721 minutes on 2022-01-01 (P01): one minute beyond 12 hours on the first day of (a)
#guard (doubleTimeMinutes ({workDate := ⟨2022, 1, 1⟩, employeeCount := 26, minutesWorkedInDay := 721} : Case) == 1)

-- large employer exactly 720 minutes (P01): exactly 12 hours is not in excess
#guard (doubleTimeMinutes ({workDate := ⟨2023, 5, 1⟩, employeeCount := 26, minutesWorkedInDay := 720} : Case) == 0)

-- large employer 719 minutes (P01): under 12 hours
#guard (doubleTimeMinutes ({workDate := ⟨2023, 5, 1⟩, employeeCount := 26, minutesWorkedInDay := 719} : Case) == 0)

-- large employer 800 minutes in 2023 (P01): 800 - 720 = 80
#guard (doubleTimeMinutes ({workDate := ⟨2023, 5, 1⟩, employeeCount := 26, minutesWorkedInDay := 800} : Case) == 80)

-- large employer day before 2022 (P01): (a) begins January 1, 2022
#guard (doubleTimeMinutes ({workDate := ⟨2021, 12, 31⟩, employeeCount := 26, minutesWorkedInDay := 800} : Case) == 0)

-- 25 employees in 2023 (P01 P03): small employer not covered until 2025
#guard (doubleTimeMinutes ({workDate := ⟨2023, 5, 1⟩, employeeCount := 25, minutesWorkedInDay := 800} : Case) == 0)

-- 25 employees on 2024-12-31 (P01 P03): one day before 2025-01-01
#guard (doubleTimeMinutes ({workDate := ⟨2024, 12, 31⟩, employeeCount := 25, minutesWorkedInDay := 800} : Case) == 0)

-- 25 employees on 2025-01-01 (P01 P03): small employer covered from 2025-01-01
#guard (doubleTimeMinutes ({workDate := ⟨2025, 1, 1⟩, employeeCount := 25, minutesWorkedInDay := 800} : Case) == 80)

-- 24 employees on 2025-01-02 (P01 P03): 900 - 720 = 180
#guard (doubleTimeMinutes ({workDate := ⟨2025, 1, 2⟩, employeeCount := 24, minutesWorkedInDay := 900} : Case) == 180)

-- 26 employees on 2024-12-31 (P01 P03): 26 is more than 25, so 2022 start applies
#guard (doubleTimeMinutes ({workDate := ⟨2024, 12, 31⟩, employeeCount := 26, minutesWorkedInDay := 800} : Case) == 80)

-- not agricultural (P01): only agricultural workers
#guard (doubleTimeMinutes ({inAgriculturalOccupation := false, workDate := ⟨2025, 6, 1⟩, employeeCount := 100, minutesWorkedInDay := 800} : Case) == 0)

-- small employer 720 minutes in 2025 (P01 P03): not in excess of 12 hours
#guard (doubleTimeMinutes ({workDate := ⟨2025, 6, 1⟩, employeeCount := 10, minutesWorkedInDay := 720} : Case) == 0)

-- small employer 721 minutes in 2025 (P01 P03): one minute over
#guard (doubleTimeMinutes ({workDate := ⟨2025, 6, 1⟩, employeeCount := 10, minutesWorkedInDay := 721} : Case) == 1)

end CaliforniaLaw.LAB.S862
