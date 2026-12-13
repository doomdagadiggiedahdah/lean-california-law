/-!
# Labor Code § 556

Status: **passed**

## The law

Stats. 1999, Ch. 134, Sec. 13 (AB 60, 1999-00 session). In force from 2000-01-01.

**P01** Sections 551 and 552 shall not apply to any employer or employee when the total hours of employment do not exceed 30 hours in any week or six hours in any one day thereof.
-/

/-!
## Choices made where the text is open

- Does "30 hours in any week or six hours in any one day" mean either limit alone is enough (modelled), or must both hold (week <= 30 h and every day <= 6 h)? A person working 5 hours a day for 7 days (35 h) would differ.
- "Any one day": I used the longest single day of the week, as the header gives it. Is the day test meant to apply when the week total is over 30 hours?
- Week over 30 hours but no day over 6 hours (e.g. 1801 week minutes, 360 longest day): "do not exceed 30 hours in any week or six hours in any one day" can mean either limit suffices or both must be met.
- Week at or under 30 hours but some day over 6 hours (e.g. 1800 week minutes, 361 longest day): same ambiguity of "or".
-/

/-!
## Points a checker marked as unclear or missing

- 'do not exceed 30 hours in any week or six hours in any one day thereof' can be read as requiring both limits (exceed neither) or either one. The code uses 'either' (week <= 30h OR longest day <= 6h). This is a fair reading of the 'or', so it is not a counterexample. Under the 'both' reading, {weekMinutes := 3000, longestDayMinutes := 300} would not be exempt.
- only the longest day of the week is recorded, which is enough for both the 'every day <= 6' and the 'longest day' tests.
-/

namespace CaliforniaLaw.LAB.S556

/-- Hours worked by the employment relationship being asked about (P01). -/
structure Case where
  /-- Total time of employment in the week in question, in minutes (P01: "30 hours in any week"). -/
  weekMinutes : Nat := 0
  /-- Total time of employment on the longest single day of that week, in minutes (P01: "six hours in any one day"). -/
  longestDayMinutes : Nat := 0
  deriving DecidableEq, Repr

/-- True when Sections 551 and 552 do NOT apply to the employer and employee for this week, because the
total hours do not exceed 30 hours in the week or six hours in the day (P01). The reading of "or" (either
limit suffices) is left to the rule writer. Does not cover any other exemption or what 551/552 require. -/
/- P01: "Sections 551 and 552 shall not apply to any employer or employee when the total hours of
   employment do not exceed 30 hours in any week or six hours in any one day thereof."
   Plainest reading: either limit alone suffices (week <= 1800 min OR longest day <= 360 min).
   Unclear; see the open points above. -/
def sectionsDoNotApply (c : Case) : Bool :=
  decide (c.weekMinutes ≤ 1800) || decide (c.longestDayMinutes ≤ 360)

#guard sectionsDoNotApply ({ weekMinutes := 1800, longestDayMinutes := 400 } : Case) = true
#guard sectionsDoNotApply ({ weekMinutes := 1801, longestDayMinutes := 400 } : Case) = false
#guard sectionsDoNotApply ({ weekMinutes := 1801, longestDayMinutes := 360 } : Case) = true
#guard sectionsDoNotApply ({ weekMinutes := 1801, longestDayMinutes := 361 } : Case) = false
#guard sectionsDoNotApply ({ weekMinutes := 1799, longestDayMinutes := 361 } : Case) = true
#guard sectionsDoNotApply ({} : Case) = true
#guard sectionsDoNotApply ({ weekMinutes := 2400, longestDayMinutes := 480 } : Case) = false
#guard sectionsDoNotApply ({ weekMinutes := 3000, longestDayMinutes := 300 } : Case) = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly 30h week, exactly 6h day (P01): neither limit exceeded; 30*60=1800, 6*60=360
#guard (sectionsDoNotApply {weekMinutes := 1800, longestDayMinutes := 360} == true)

-- one minute under both (P01): neither limit exceeded
#guard (sectionsDoNotApply {weekMinutes := 1799, longestDayMinutes := 359} == true)

-- no hours (P01): neither limit exceeded
#guard (sectionsDoNotApply {weekMinutes := 0, longestDayMinutes := 0} == true)

-- one minute over both (P01): both limits exceeded, so under any reading the exemption fails
#guard (sectionsDoNotApply {weekMinutes := 1801, longestDayMinutes := 361} == false)

-- 40h week, 8h days (P01): both limits exceeded
#guard (sectionsDoNotApply {weekMinutes := 2400, longestDayMinutes := 480} == false)

-- 30h week exactly, 5h59 day (P01): neither limit exceeded
#guard (sectionsDoNotApply {weekMinutes := 1800, longestDayMinutes := 359} == true)

-- 29h59 week, exactly 6h day (P01): neither limit exceeded
#guard (sectionsDoNotApply {weekMinutes := 1799, longestDayMinutes := 360} == true)

-- 25h week, 5h days (P01): neither limit exceeded
#guard (sectionsDoNotApply {weekMinutes := 1500, longestDayMinutes := 300} == true)

-- one 5h day only (P01): neither limit exceeded
#guard (sectionsDoNotApply {weekMinutes := 300, longestDayMinutes := 300} == true)

-- 30h01 week, 10h day (P01): both limits exceeded
#guard (sectionsDoNotApply {weekMinutes := 1801, longestDayMinutes := 600} == false)

-- 50h week, 6h01 day (P01): both limits exceeded
#guard (sectionsDoNotApply {weekMinutes := 3000, longestDayMinutes := 361} == false)

-- 60h week, 12h days (P01): both limits exceeded
#guard (sectionsDoNotApply {weekMinutes := 3600, longestDayMinutes := 720} == false)

end CaliforniaLaw.LAB.S556
