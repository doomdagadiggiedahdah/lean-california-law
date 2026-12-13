/-!
# Commercial Code § 5115

Status: **passed**

## The law

Stats. 1996, Ch. 176, Sec. 7 (SB 1599, 1995-96 session). In force from 1997-01-01.

**P01** An action to enforce a right or obligation arising under this article must be commenced within one year after the expiration date of the relevant letter of credit or one year after the cause of action accrues, whichever occurs later.

**P02** A cause of action accrues when the breach occurs, regardless of the aggrieved party’s lack of knowledge of the breach.
-/

/-!
## Choices made where the text is open

- Feb 29 plus one year: I chose Feb 28 of the next year. Should it be Mar 1 instead? This changes the last day by one.
- Is an action commenced on the last day itself in time? I assumed yes (on or before).
- The cause of action accrues at the breach date and not at discovery (P02). I took the header's breachDate as the accrual date.
- If the letter of credit has no expiration date, the text gives no rule. I did not model that case.
- "Commenced" is read as the date given in commencedDate (such as filing). The text does not say whether service counts.
- One year after February 29 (Feb 28 or Mar 1) is not settled by the text; left out.
-/

/-!
## Points a checker marked as unclear or missing

- P01 - one year after Feb 29 is mapped to Feb 28. Mapping it to Mar 1 would also be a fair reading; the section does not say.
-/

namespace CaliforniaLaw.COM.S5115

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about an action to enforce a right or obligation under this article (a letter of credit article). -/
structure Case where
  /-- The date the relevant letter of credit expires (P01). -/
  expirationDate : Date := {}
  /-- The date the breach occurred; the cause of action accrues then, whether or not the aggrieved party knew (P02). -/
  breachDate : Date := {}
  /-- The date the action was commenced (P01). -/
  commencedDate : Date := {}
  deriving DecidableEq, Repr

-- Helper: one year after a date, same month and day. A Feb 29 becomes Feb 28 of the next year
-- (the next year is never a leap year when the day is Feb 29 only in a leap year); see the open points above.
def addOneYear (d : Date) : Date :=
  if d.month == 2 && d.day == 29 then
    { year := d.year + 1, month := 2, day := 28 }
  else
    { d with year := d.year + 1 }

-- Helper: a is on or before b.
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year)
    || (a.year == b.year
        && (decide (a.month < b.month) || (a.month == b.month && decide (a.day ≤ b.day))))

/-- The last date on which the action may be commenced: one year after the expiration date or one year after accrual (the breach date), whichever is later (P01, P02). A Feb 29 plus one year is for the rule writer to settle. Does not cover tolling or other limits. -/
-- P01: "An action to enforce a right or obligation arising under this article must be commenced
-- within one year after the expiration date of the relevant letter of credit or one year after the
-- cause of action accrues, whichever occurs later."
-- P02: "A cause of action accrues when the breach occurs, regardless of the aggrieved party's lack of
-- knowledge of the breach."
def lastDayToCommence (c : Case) : Date :=
  let fromExpiry := addOneYear c.expirationDate
  let fromBreach := addOneYear c.breachDate
  if dateLe fromExpiry fromBreach then fromBreach else fromExpiry

/-- True if the action was commenced within the period in P01 (on or before the last day). -/
-- P01: "must be commenced within one year after ..." -- the last day itself is in time.
def isTimely (c : Case) : Bool :=
  dateLe c.commencedDate (lastDayToCommence c)

def mk (y m d : Nat) : Date := { year := y, month := m, day := d }

#guard lastDayToCommence { expirationDate := mk 2020 5 1, breachDate := mk 2019 6 1 } = mk 2021 5 1
#guard lastDayToCommence { expirationDate := mk 2019 5 1, breachDate := mk 2020 6 1 } = mk 2021 6 1
#guard lastDayToCommence { expirationDate := mk 2020 5 1, breachDate := mk 2020 5 1 } = mk 2021 5 1
#guard lastDayToCommence { expirationDate := mk 2020 2 29, breachDate := mk 2019 1 1 } = mk 2021 2 28
#guard isTimely { expirationDate := mk 2020 5 1, breachDate := mk 2019 6 1, commencedDate := mk 2021 5 1 } = true
#guard isTimely { expirationDate := mk 2020 5 1, breachDate := mk 2019 6 1, commencedDate := mk 2021 5 2 } = false
#guard isTimely { expirationDate := mk 2020 5 1, breachDate := mk 2019 6 1, commencedDate := mk 2021 4 30 } = true
#guard isTimely { expirationDate := mk 2019 5 1, breachDate := mk 2020 6 1, commencedDate := mk 2021 6 1 } = true
#guard isTimely { expirationDate := mk 2019 5 1, breachDate := mk 2020 6 1, commencedDate := mk 2021 6 2 } = false
#guard isTimely { expirationDate := mk 2020 5 1, breachDate := mk 2019 6 1, commencedDate := mk 2020 12 31 } = true
#guard isTimely { expirationDate := mk 2020 5 1, breachDate := mk 2019 6 1, commencedDate := mk 2021 12 1 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- breach later than expiration (P01 P02): later of 2021-03-15 and 2022-06-01
#guard (lastDayToCommence {expirationDate := {year := 2020, month := 3, day := 15}, breachDate := {year := 2021, month := 6, day := 1}} == ({year := 2022, month := 6, day := 1} : Date))

-- expiration later than breach (P01): later of 2024-09-30 and 2022-02-10
#guard (lastDayToCommence {expirationDate := {year := 2023, month := 9, day := 30}, breachDate := {year := 2021, month := 2, day := 10}} == ({year := 2024, month := 9, day := 30} : Date))

-- same date (P01): one year after either
#guard (lastDayToCommence {expirationDate := {year := 2022, month := 5, day := 5}, breachDate := {year := 2022, month := 5, day := 5}} == ({year := 2023, month := 5, day := 5} : Date))

-- same year, breach one month later (P01): 2023-02-01 is later than 2023-01-31
#guard (lastDayToCommence {expirationDate := {year := 2022, month := 1, day := 31}, breachDate := {year := 2022, month := 2, day := 1}} == ({year := 2023, month := 2, day := 1} : Date))

-- same month, expiration one day later (P01): 2023-07-20 is later than 2023-07-19
#guard (lastDayToCommence {expirationDate := {year := 2022, month := 7, day := 20}, breachDate := {year := 2022, month := 7, day := 19}} == ({year := 2023, month := 7, day := 20} : Date))

-- commenced on last day (P01): on the last day
#guard (isTimely {expirationDate := {year := 2020, month := 3, day := 15}, breachDate := {year := 2021, month := 6, day := 1}, commencedDate := {year := 2022, month := 6, day := 1}} == true)

-- commenced day after last day (P01): one day late
#guard (isTimely {expirationDate := {year := 2020, month := 3, day := 15}, breachDate := {year := 2021, month := 6, day := 1}, commencedDate := {year := 2022, month := 6, day := 2}} == false)

-- commenced day before last day (P01): one day early
#guard (isTimely {expirationDate := {year := 2020, month := 3, day := 15}, breachDate := {year := 2021, month := 6, day := 1}, commencedDate := {year := 2022, month := 5, day := 31}} == true)

-- late across year boundary (P01): last day is 2022-12-31
#guard (isTimely {expirationDate := {year := 2021, month := 12, day := 31}, breachDate := {year := 2020, month := 1, day := 1}, commencedDate := {year := 2023, month := 1, day := 1}} == false)

-- on last day at year end (P01): last day is 2022-12-31
#guard (isTimely {expirationDate := {year := 2021, month := 12, day := 31}, breachDate := {year := 2020, month := 1, day := 1}, commencedDate := {year := 2022, month := 12, day := 31}} == true)

-- late after breach year but saved by expiration (P01): whichever later: 2025-01-10
#guard (isTimely {expirationDate := {year := 2024, month := 1, day := 10}, breachDate := {year := 2020, month := 1, day := 1}, commencedDate := {year := 2024, month := 6, day := 1}} == true)

-- saved by later breach, on last day (P01 P02): last day 2024-03-03
#guard (isTimely {expirationDate := {year := 2018, month := 1, day := 1}, breachDate := {year := 2023, month := 3, day := 3}, commencedDate := {year := 2024, month := 3, day := 3}} == true)

-- later breach, one day late (P01 P02): last day 2024-03-03
#guard (isTimely {expirationDate := {year := 2018, month := 1, day := 1}, breachDate := {year := 2023, month := 3, day := 3}, commencedDate := {year := 2024, month := 3, day := 4}} == false)

-- commenced before both dates (P01): before the last day 2022-06-01
#guard (isTimely {expirationDate := {year := 2021, month := 6, day := 1}, breachDate := {year := 2020, month := 12, day := 1}, commencedDate := {year := 2021, month := 1, day := 1}} == true)

end CaliforniaLaw.COM.S5115
