/-!
# Labor Code § 851.5

Status: **passed**

## The law

Stats. 1939, Ch. 567. In force from between 1939-01-01 and 1941-01-01 (exact day not in files).

**P01** Except on Sundays and holidays, and except for a period of time for meals, not to exceed one hour in length, the hours of work permitted per day by this chapter shall be consecutive.

**P02** This section does not apply to hospitals employing only one person to compound physicians’ prescriptions.
-/

/-!
## Choices made where the text is open

- P01: "a period of time for meals, not to exceed one hour in length" could limit each meal period to one hour or all meal time in the day; the total-per-day reading is used (per the header).
- P01: "holidays" is not defined in this section; the header's single flag is used.
- P01: "the hours of work permitted ... by this chapter" are not defined here; the maximum hours are not modelled.
- Several meal periods in one day (e.g. 30 + 40 minutes, or 30 + 30): "a period of time for meals, not to exceed one hour" could mean only one meal period is allowed, each meal period up to one hour, or one hour in total.
-/

/-!
## Points a checker marked as unclear or missing

- P01 allows 'a period of time for meals, not to exceed one hour in length'. The code reads the one hour as a daily total of meal time and allows several meal breaks. Taken strictly, 'a period' allows only one meal break, which would make 30+30 non-compliant. Read per meal period, the 60-minute cap applies to each break separately, which would make 30+31 compliant. The code's total-time reading sits between the two and is a fair choice.
- P02 exempts 'hospitals employing only one person to compound physicians' prescriptions'. The code exempts every employee of such a hospital, which matches the literal wording.
-/

namespace CaliforniaLaw.LAB.S851_5

/-- A break that interrupts one employee's working day (P01). -/
structure Interruption where
  /-- Length of the break in minutes (P01). -/
  minutes : Nat := 0
  /-- The break is a period for meals (P01). -/
  isMeal : Bool := false
  deriving DecidableEq, Repr

/-- One employee's working day under this chapter (P01, P02). -/
structure Case where
  /-- The day is a Sunday or a holiday (P01). -/
  isSundayOrHoliday : Bool := false
  /-- The employer is a hospital that employs only one person to compound physicians' prescriptions. True for every employee of that hospital, not only the compounder (P02). -/
  employerIsHospitalWithOneCompounder : Bool := false
  /-- Every break interrupting the working day, between the first and last work, in order (P01). Empty if the work is continuous. -/
  interruptions : List Interruption := []
  deriving DecidableEq, Repr

/-- True if the day's hours of work satisfy the consecutive-hours requirement: the section does not apply (Sunday/holiday, or hospital with one compounder), or every interruption is a meal period and the meal periods together total at most 60 minutes (this file reads the one-hour limit as a total for the day) (P01, P02). Does not cover the maximum number of hours. -/
/- "Except on Sundays and holidays, and except for a period of time for meals, not to exceed one
   hour in length, the hours of work permitted per day by this chapter shall be consecutive.
   This section does not apply to hospitals employing only one person to compound physicians'
   prescriptions." The one-hour limit is read as a daily total of meal time (plainest reading
   under the header); it could instead apply to each meal period. -/
def totalMealMinutes (c : Case) : Nat :=
  c.interruptions.foldl (fun a i => a + i.minutes) 0

def hoursAreConsecutiveCompliant (c : Case) : Bool :=
  c.isSundayOrHoliday
  || c.employerIsHospitalWithOneCompounder
  || (c.interruptions.all (fun i => i.isMeal) && decide (totalMealMinutes c ≤ 60))

#guard hoursAreConsecutiveCompliant {} = true
#guard hoursAreConsecutiveCompliant { interruptions := [{ minutes := 60, isMeal := true }] } = true
#guard hoursAreConsecutiveCompliant { interruptions := [{ minutes := 61, isMeal := true }] } = false
#guard hoursAreConsecutiveCompliant { interruptions := [{ minutes := 59, isMeal := true }] } = true
#guard hoursAreConsecutiveCompliant { interruptions := [{ minutes := 30, isMeal := false }] } = false
#guard hoursAreConsecutiveCompliant { interruptions := [{ minutes := 30, isMeal := true }, { minutes := 31, isMeal := true }] } = false
#guard hoursAreConsecutiveCompliant { interruptions := [{ minutes := 30, isMeal := true }, { minutes := 30, isMeal := true }] } = true
#guard hoursAreConsecutiveCompliant { isSundayOrHoliday := true, interruptions := [{ minutes := 120, isMeal := false }] } = true
#guard hoursAreConsecutiveCompliant { employerIsHospitalWithOneCompounder := true, interruptions := [{ minutes := 120, isMeal := false }] } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Continuous work (P01): no interruption
#guard (hoursAreConsecutiveCompliant {} == true)

-- One meal of exactly 60 minutes (P01): meal not exceeding one hour
#guard (hoursAreConsecutiveCompliant { interruptions := [{ minutes := 60, isMeal := true }] } == true)

-- One meal of 59 minutes (P01): under one hour
#guard (hoursAreConsecutiveCompliant { interruptions := [{ minutes := 59, isMeal := true }] } == true)

-- One meal of 61 minutes (P01): exceeds one hour
#guard (hoursAreConsecutiveCompliant { interruptions := [{ minutes := 61, isMeal := true }] } == false)

-- Meal of 120 minutes on a weekday (P01): exceeds one hour
#guard (hoursAreConsecutiveCompliant { interruptions := [{ minutes := 120, isMeal := true }] } == false)

-- Non-meal break of 15 minutes (P01): only meal periods excepted
#guard (hoursAreConsecutiveCompliant { interruptions := [{ minutes := 15 }] } == false)

-- Meal 30 plus non-meal 5 (P01): non-meal break breaks consecutiveness
#guard (hoursAreConsecutiveCompliant { interruptions := [{ minutes := 30, isMeal := true }, { minutes := 5 }] } == false)

-- Sunday with non-meal break (P01): Sundays and holidays excepted
#guard (hoursAreConsecutiveCompliant { isSundayOrHoliday := true, interruptions := [{ minutes := 90 }] } == true)

-- Holiday with 61-minute meal (P01): Sundays and holidays excepted
#guard (hoursAreConsecutiveCompliant { isSundayOrHoliday := true, interruptions := [{ minutes := 61, isMeal := true }] } == true)

-- Hospital with one compounder, long meal (P02): section does not apply
#guard (hoursAreConsecutiveCompliant { employerIsHospitalWithOneCompounder := true, interruptions := [{ minutes := 120, isMeal := true }] } == true)

-- Hospital with one compounder, non-meal break (P02): section does not apply
#guard (hoursAreConsecutiveCompliant { employerIsHospitalWithOneCompounder := true, interruptions := [{ minutes := 30 }] } == true)

-- Non-meal break of 60 minutes (P01): only meal periods excepted
#guard (hoursAreConsecutiveCompliant { interruptions := [{ minutes := 60 }] } == false)

end CaliforniaLaw.LAB.S851_5
