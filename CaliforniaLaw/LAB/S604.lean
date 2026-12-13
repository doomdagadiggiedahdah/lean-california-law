/-!
# Labor Code § 604

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** No person who by the use of the telegraph or telephone, dispatches, reports, transmits, receives or delivers orders pertaining to or affecting train movements shall be required or permitted to be on duty for a longer period than nine hours in any twenty-four hours, in towers, offices, places and stations continuously operated night and day, nor for a longer period than thirteen hours in towers, offices, places and stations operated only during the daytime.

**P02** In case of emergency, however, the persons referred to in this section may be permitted to be on duty for four additional hours in a twenty-four hour period.

**P03** Such additional duty shall not be required or permitted on more than three days in any week.
-/

/-!
## Choices made where the text is open

- "Week" in P03 is undefined (calendar week, rolling seven days, workweek). I used the count given in the header.
- "Emergency" is undefined; I used the header's yes/no fact.
- P03 "not ... on more than three days": I read it as at most three days, so this day gets extra time when 0-2 other days already did.
- The 24-hour period is "any twenty-four hours" (rolling) in P01 but the header models one period; overlapping periods are not handled.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says emergency hours 'may be permitted' while P01 says 'required or permitted'; the code gives one limit and does not separate requiring from permitting the extra 4 hours.
- 'week' is undefined; the code relies on a caller-supplied count of other extra-duty days, allowing extra time when fewer than 3 other days used it (so at most 3 in the week), which matches P03.
- No field for a station that is neither continuously operated nor daytime-only; the section is silent on it but the code forces one of the two categories.
-/

namespace CaliforniaLaw.LAB.S604

/-- How the station where the person works is operated (P01). -/
inductive Operation where
  /-- Continuously operated night and day. -/
  | nightAndDay
  /-- Operated only during the daytime. -/
  | daytimeOnly
  deriving DecidableEq, Repr

/-- Facts about one person and one 24-hour period. -/
structure Case where
  /-- The person, by telegraph or telephone, dispatches, reports, transmits, receives or delivers orders pertaining to or affecting train movements (P01). -/
  handlesTrainOrders : Bool := true
  /-- How the tower, office, place or station is operated (P01). -/
  operation : Operation := Operation.nightAndDay
  /-- An emergency exists in this 24-hour period (P02). -/
  emergency : Bool := false
  /-- Number of days in the same week, other than this day, on which the additional emergency duty was already required or permitted (P03). -/
  priorExtraDutyDaysInWeek : Nat := 0
  deriving DecidableEq, Repr

/-- Longest on-duty period, in minutes, that may be required or permitted in the 24 hours: 9 hours (night and day stations) or 13 hours (daytime-only stations), plus 4 hours in an emergency if fewer than three days of the week already used the extra time. `none` means the section sets no limit because the person is not covered. Does NOT cover rest periods or other chapter provisions. -/
-- P01: "nor for a longer period than nine hours in any twenty-four hours, in ... continuously operated night and day, nor ... thirteen hours in ... operated only during the daytime."
-- P02: "In case of emergency, however, ... may be permitted to be on duty for four additional hours in a twenty-four hour period."
-- P03: "Such additional duty shall not be required or permitted on more than three days in any week."
-- Reading: this day is allowed extra time only if at most 2 other days already used it (so this day is at most the third).
-- "Week" is not defined; the header's count is used as given.
def maxDutyMinutes (c : Case) : Option Nat :=
  if c.handlesTrainOrders then
    let base :=
      match c.operation with
      | Operation.nightAndDay => 540
      | Operation.daytimeOnly => 780
    let extra := if c.emergency && c.priorExtraDutyDaysInWeek < 3 then 240 else 0
    some (base + extra)
  else
    none

#guard maxDutyMinutes {} == some 540
#guard maxDutyMinutes { operation := Operation.daytimeOnly } == some 780
#guard maxDutyMinutes { emergency := true } == some 780
#guard maxDutyMinutes { emergency := true, operation := Operation.daytimeOnly } == some 1020
#guard maxDutyMinutes { emergency := true, priorExtraDutyDaysInWeek := 2 } == some 780
#guard maxDutyMinutes { emergency := true, priorExtraDutyDaysInWeek := 3 } == some 540
#guard maxDutyMinutes { emergency := true, priorExtraDutyDaysInWeek := 4 } == some 540
#guard maxDutyMinutes { priorExtraDutyDaysInWeek := 0 } == some 540
#guard maxDutyMinutes { handlesTrainOrders := false } == none
#guard maxDutyMinutes { handlesTrainOrders := false, emergency := true } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Night-and-day station, no emergency (P01): nine hours = 540 minutes
#guard (maxDutyMinutes {} == some 540)

-- Daytime-only station, no emergency (P01): thirteen hours = 780 minutes
#guard (maxDutyMinutes {operation := Operation.daytimeOnly} == some 780)

-- Night-and-day, emergency, first day (P01 P02 P03): 9 + 4 = 13 hours = 780
#guard (maxDutyMinutes {emergency := true} == some 780)

-- Daytime-only, emergency, first day (P01 P02 P03): 13 + 4 = 17 hours = 1020
#guard (maxDutyMinutes {operation := Operation.daytimeOnly, emergency := true} == some 1020)

-- Emergency, 1 prior extra day (P02 P03): this would be the second day, allowed
#guard (maxDutyMinutes {emergency := true, priorExtraDutyDaysInWeek := 1} == some 780)

-- Emergency, 2 prior extra days (third day) (P02 P03): third day is not more than three days
#guard (maxDutyMinutes {emergency := true, priorExtraDutyDaysInWeek := 2} == some 780)

-- Emergency, 3 prior extra days (fourth day) (P02 P03): fourth day would exceed three days in week; base 9 hours
#guard (maxDutyMinutes {emergency := true, priorExtraDutyDaysInWeek := 3} == some 540)

-- Emergency, 4 prior extra days (P02 P03): over three days
#guard (maxDutyMinutes {emergency := true, priorExtraDutyDaysInWeek := 4} == some 540)

-- Daytime, emergency, 2 prior (P01 P02 P03): third day allowed; 17 hours
#guard (maxDutyMinutes {operation := Operation.daytimeOnly, emergency := true, priorExtraDutyDaysInWeek := 2} == some 1020)

-- Daytime, emergency, 3 prior (P01 P02 P03): fourth day not allowed; base 13 hours
#guard (maxDutyMinutes {operation := Operation.daytimeOnly, emergency := true, priorExtraDutyDaysInWeek := 3} == some 780)

-- No emergency, many prior days (P01 P03): no emergency; base limit unaffected
#guard (maxDutyMinutes {priorExtraDutyDaysInWeek := 5} == some 540)

-- Daytime, no emergency, 0 prior (P01): base 13 hours
#guard (maxDutyMinutes {operation := Operation.daytimeOnly, priorExtraDutyDaysInWeek := 0} == some 780)

-- Not handling train orders (P01): person not covered
#guard (maxDutyMinutes {handlesTrainOrders := false} == (none : Option Nat))

-- Not handling train orders, emergency daytime (P01): person not covered
#guard (maxDutyMinutes {handlesTrainOrders := false, operation := Operation.daytimeOnly, emergency := true} == (none : Option Nat))

end CaliforniaLaw.LAB.S604
