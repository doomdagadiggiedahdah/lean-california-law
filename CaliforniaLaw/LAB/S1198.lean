/-!
# Labor Code § 1198

Status: **passed**

## The law

Stats. 1973, Ch. 1007. In force from between 1973-01-01 and 1975-01-01 (exact day not in files).

**P01** The maximum hours of work and the standard conditions of labor fixed by the commission shall be the maximum hours of work and the standard conditions of labor for employees.

**P02** The employment of any employee for longer hours than those fixed by the order or under conditions of labor prohibited by the order is unlawful.
-/

/-!
## Choices made where the text is open

- The section does not itself fix any hours; the limits come from the commission's order, which is an input. Which orders and periods (day, week) apply must be decided by a person.
- P01 "standard conditions of labor" are not defined here; only the prohibited-conditions flag is used.
- Is working exactly the maximum lawful? I read "longer hours than those fixed" as strictly more than the maximum.
-/

namespace CaliforniaLaw.LAB.S1198

/-- One maximum-hours limit fixed by the order, with the hours actually worked in that same period (P01, P02). Time in minutes. -/
structure HoursLimit where
  /-- Maximum minutes of work the order fixes for this period (e.g. a day or a week) (P01). -/
  maxMinutes : Nat := 0
  /-- Minutes the employee was actually employed in that same period (e.g. that day or that week) (P02). -/
  minutesWorked : Nat := 0
  deriving DecidableEq, Repr

/-- Facts about an employee's work under a wage order (Lab. Code 1198). -/
structure Case where
  /-- Every maximum-hours limit the order fixes for this employee, one entry per limit and period checked (e.g. the daily limit with that day's hours, the weekly limit with that week's hours). Empty if the order fixes no maximum hours (P01, P02). -/
  limits : List HoursLimit := []
  /-- The employee worked under conditions of labor the order prohibits (P02). -/
  prohibitedConditions : Bool := false
  deriving DecidableEq, Repr

/-- Whether the employment is unlawful: in any entry of `limits` minutes worked exceed the maximum, or the employee worked under conditions the order prohibits (P02). Does not cover remedies. -/
/- P02: "The employment of any employee for longer hours than those fixed by the order or under conditions of labor prohibited by the order is unlawful."
   "or" joins the two grounds: either one makes the employment unlawful. -/
def isUnlawful (c : Case) : Bool :=
  c.limits.any (fun l => decide (l.maxMinutes < l.minutesWorked)) || c.prohibitedConditions

/-- Largest number of minutes by which minutes worked exceed the maximum in any single entry of `limits` (P02); 0 if no entry is exceeded or there are no limits. -/
/- P02: "longer hours than those fixed by the order"; the excess is minutes worked beyond the maximum, taking the largest over all entries. -/
def excessMinutes (c : Case) : Nat :=
  c.limits.foldl (fun acc l => max acc (l.minutesWorked - l.maxMinutes)) 0

#guard isUnlawful ({} : Case) == false
#guard isUnlawful ({ limits := [{ maxMinutes := 480, minutesWorked := 480 }] } : Case) == false
#guard isUnlawful ({ limits := [{ maxMinutes := 480, minutesWorked := 481 }] } : Case) == true
#guard isUnlawful ({ limits := [{ maxMinutes := 480, minutesWorked := 479 }] } : Case) == false
#guard isUnlawful ({ limits := [{ maxMinutes := 480, minutesWorked := 100 }, { maxMinutes := 2400, minutesWorked := 2401 }] } : Case) == true
#guard isUnlawful ({ prohibitedConditions := true } : Case) == true
#guard isUnlawful ({ limits := [{ maxMinutes := 480, minutesWorked := 480 }], prohibitedConditions := true } : Case) == true
#guard excessMinutes ({} : Case) == 0
#guard excessMinutes ({ limits := [{ maxMinutes := 480, minutesWorked := 480 }] } : Case) == 0
#guard excessMinutes ({ limits := [{ maxMinutes := 480, minutesWorked := 400 }] } : Case) == 0
#guard excessMinutes ({ limits := [{ maxMinutes := 480, minutesWorked := 481 }] } : Case) == 1
#guard excessMinutes ({ limits := [{ maxMinutes := 480, minutesWorked := 540 }, { maxMinutes := 2400, minutesWorked := 2500 }] } : Case) == 100

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no limits, no conditions (P02): nothing exceeded
#guard (isUnlawful {} == false)

-- exactly at limit (P02): not longer than fixed
#guard (isUnlawful {limits := [{maxMinutes := 480, minutesWorked := 480}]} == false)

-- one minute over (P02): longer hours than fixed
#guard (isUnlawful {limits := [{maxMinutes := 480, minutesWorked := 481}]} == true)

-- one minute under (P02): within limit
#guard (isUnlawful {limits := [{maxMinutes := 480, minutesWorked := 479}]} == false)

-- prohibited conditions only (P02): conditions prohibited by order
#guard (isUnlawful {prohibitedConditions := true} == true)

-- daily ok weekly over (P02): any limit exceeded
#guard (isUnlawful {limits := [{maxMinutes := 480, minutesWorked := 480}, {maxMinutes := 2400, minutesWorked := 2460}]} == true)

-- both within (P02): no limit exceeded
#guard (isUnlawful {limits := [{maxMinutes := 480, minutesWorked := 400}, {maxMinutes := 2400, minutesWorked := 2400}]} == false)

-- excess none (P02): no limits
#guard (excessMinutes {} == 0)

-- excess at limit (P02): not exceeded
#guard (excessMinutes {limits := [{maxMinutes := 480, minutesWorked := 480}]} == 0)

-- excess one minute (P02): 481 - 480
#guard (excessMinutes {limits := [{maxMinutes := 480, minutesWorked := 481}]} == 1)

-- excess under limit (P02): not exceeded
#guard (excessMinutes {limits := [{maxMinutes := 480, minutesWorked := 300}]} == 0)

-- excess largest of two (P02): max(60, 50)
#guard (excessMinutes {limits := [{maxMinutes := 480, minutesWorked := 540}, {maxMinutes := 2400, minutesWorked := 2450}]} == 60)

-- excess one over one under (P02): max(20, 0)
#guard (excessMinutes {limits := [{maxMinutes := 480, minutesWorked := 500}, {maxMinutes := 2400, minutesWorked := 2300}]} == 20)

-- excess with prohibited conditions only (P02): conditions do not add minutes
#guard (excessMinutes {prohibitedConditions := true, limits := [{maxMinutes := 480, minutesWorked := 480}]} == 0)

end CaliforniaLaw.LAB.S1198
