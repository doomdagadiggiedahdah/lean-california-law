/-!
# Code of Civil Procedure § 366.2

Status: **passed**

## The law

Stats. 2009, Ch. 348, Sec. 2 (SB 308, 2009-10 session). In force from 2010-01-01.

**P01** (a) If a person against whom an action may be brought on a liability of the person, whether arising in contract, tort, or otherwise, and whether accrued or not accrued, dies before the expiration of the applicable limitations period, and the cause of action survives, an action may be commenced within one year after the date of death, and the limitations period that would have been applicable does not
apply.

**P02** (b) The limitations period provided in this section for commencement of an action shall not be tolled or extended for any reason except as provided in any of the following, where applicable:

**P03** (1) Sections 12, 12a, and 12b of this code.

**P04** (2) Part 4 (commencing with Section 9000) of Division 7 of the Probate Code (creditor claims in administration of estates of decedents).

**P05** (3) Part 8 (commencing with Section 19000) of Division 9 of the Probate Code (payment of claims, debts, and expenses from revocable trust of deceased settlor).

**P06** (4) Former Part 3 (commencing with Section 21300) of Division 11 of the Probate Code (no contest clauses), as that part read prior to its repeal by Chapter 174
of the Statutes of 2008.

**P07** (c) This section applies to actions brought on liabilities of persons dying on or after January 1, 1993.
-/

/-!
## Choices made where the text is open

- A 29 February death: is the one-year deadline 28 February or 1 March of the next year? Used 28 February (the last day of the same month).
- Tolling days are added to the one-year deadline as a simple day count; the section does not say how a tolling period is applied.
- The model treats "applies" as requiring death on or after 1993-01-01 (P07) and does not say what happens to earlier deaths.
- Possibly missing from the header: no flag for whether the action was brought against the decedent's estate or for the "applicable limitations period" length; not needed for the rule as modelled.
- Death on February 29: whether one year after is February 28 or March 1 of the next year.
- Filing date earlier than the date of death (or on the date of death): whether "within one year after the date of death" includes it.
-/

/-!
## Points a checker marked as unclear or missing

- for a death on 29 February, one year after is taken as 28 February of the next year. 1 March is also a fair reading.
- permittedTollingDays is a single number. The user must count only tolling from the sources in P03-P06 (CCP 12/12a/12b and the Probate Code parts). The code cannot check which source gave the extension, and P03's holiday rules are not computed.
-/

namespace CaliforniaLaw.CCP.S366_2

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2024. -/
  year : Nat := 2000
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a claim against a person who has died (P01-P07). -/
structure Case where
  /-- Date the potential defendant died (P01, P07). -/
  deathDate : Date := {}
  /-- True if the claim is a liability of the deceased person, whether in contract, tort or otherwise, accrued or not (P01). -/
  liabilityOfDecedent : Bool := true
  /-- True if the cause of action survives the person's death (P01). -/
  causeSurvives : Bool := true
  /-- True if the person died BEFORE the ordinarily applicable limitations period had expired (P01). False if it had already expired at death. -/
  diedBeforeLimitationsExpired : Bool := true
  /-- Date the action is commenced (filed) (P01). -/
  filingDate : Date := {}
  /-- Number of days of tolling/extension that arise from a source allowed in P02: Code of Civil Procedure sections 12, 12a, 12b (P03); Probate Code Div. 7 Part 4 creditor claims (P04); Probate Code Div. 9 Part 8 revocable trust claims (P05); former Probate Code Div. 11 Part 3 no contest clauses (P06). Tolling for any other reason must NOT be counted here (put 0). -/
  permittedTollingDays : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: is the year a leap year. -/
def isLeapYear (y : Nat) : Bool :=
  (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

/-- Helper: a running day number for a date (day 1 = 0001-01-01, proleptic Gregorian). -/
def dayNumber (d : Date) : Nat :=
  let y := d.year - 1
  let before := 365 * y + y / 4 - y / 100 + y / 400
  let starts := [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334]
  let leapAdj := if isLeapYear d.year && d.month > 2 then 1 else 0
  before + starts.getD (d.month - 1) 0 + leapAdj + d.day

/-- Helper: the same calendar date one year later. A 29 February death is moved to 28 February
(see the open points above). -/
def oneYearAfter (d : Date) : Date :=
  { year := d.year + 1, month := d.month,
    day := if d.month == 2 && d.day == 29 then 28 else d.day }

/-- True if this section governs the claim: the liability is of a decedent who died on or after 1993-01-01 (P07), the cause of action survives, and death was before the ordinary limitations period expired (P01). Does NOT cover whether the claim is otherwise valid. -/
-- P01: "If a person against whom an action may be brought on a liability of the person, whether
-- arising in contract, tort, or otherwise, and whether accrued or not accrued, dies before the
-- expiration of the applicable limitations period, and the cause of action survives ..."
-- P07: "This section applies to actions brought on liabilities of persons dying on or after
-- January 1, 1993."
def sectionApplies (c : Case) : Bool :=
  c.liabilityOfDecedent && c.causeSurvives && c.diedBeforeLimitationsExpired
  && decide (c.deathDate.year ≥ 1993)

/-- True if the action was commenced no later than one year after the date of death, extended by the permitted tolling days (P01, P02). Only meaningful when the section applies; if the section does not apply, answer false. It does NOT decide timeliness under any other limitations rule. -/
-- P01: "an action may be commenced within one year after the date of death, and the limitations
-- period that would have been applicable does not apply."
-- P02: "The limitations period provided in this section ... shall not be tolled or extended for
-- any reason except as provided in any of the following" (P03-P06; counted in permittedTollingDays).
def filedInTime (c : Case) : Bool :=
  sectionApplies c
  && decide (dayNumber c.filingDate ≤ dayNumber (oneYearAfter c.deathDate) + c.permittedTollingDays)

#guard sectionApplies {} = true
#guard sectionApplies { deathDate := { year := 1993, month := 1, day := 1 } } = true
#guard sectionApplies { deathDate := { year := 1992, month := 12, day := 31 } } = false
#guard sectionApplies { causeSurvives := false } = false
#guard sectionApplies { diedBeforeLimitationsExpired := false } = false
#guard sectionApplies { liabilityOfDecedent := false } = false
#guard filedInTime { deathDate := { year := 2020, month := 3, day := 15 }, filingDate := { year := 2021, month := 3, day := 15 } } = true
#guard filedInTime { deathDate := { year := 2020, month := 3, day := 15 }, filingDate := { year := 2021, month := 3, day := 16 } } = false
#guard filedInTime { deathDate := { year := 2020, month := 3, day := 15 }, filingDate := { year := 2021, month := 3, day := 14 } } = true
#guard filedInTime { deathDate := { year := 2020, month := 3, day := 15 }, filingDate := { year := 2021, month := 3, day := 16 }, permittedTollingDays := 1 } = true
#guard filedInTime { deathDate := { year := 2020, month := 3, day := 15 }, filingDate := { year := 2021, month := 3, day := 17 }, permittedTollingDays := 1 } = false
#guard filedInTime { deathDate := { year := 2023, month := 12, day := 31 }, filingDate := { year := 2024, month := 12, day := 31 } } = true
#guard filedInTime { deathDate := { year := 2023, month := 12, day := 31 }, filingDate := { year := 2025, month := 1, day := 1 } } = false
#guard filedInTime { deathDate := { year := 2020, month := 2, day := 29 }, filingDate := { year := 2021, month := 2, day := 28 } } = true
#guard filedInTime { deathDate := { year := 2020, month := 2, day := 29 }, filingDate := { year := 2021, month := 3, day := 1 } } = false
#guard filedInTime { deathDate := { year := 1990, month := 1, day := 1 }, filingDate := { year := 1990, month := 6, day := 1 } } = false
#guard filedInTime { deathDate := { year := 2020, month := 3, day := 15 }, filingDate := { year := 2021, month := 3, day := 15 }, causeSurvives := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- applies, defaults (P01 P07): all conditions met, death after 1993
#guard (sectionApplies {deathDate := {year := 2020, month := 3, day := 15}} == true)

-- death exactly 1993-01-01 (P07): on or after January 1, 1993
#guard (sectionApplies {deathDate := {year := 1993, month := 1, day := 1}} == true)

-- death 1992-12-31 (P07): before January 1, 1993
#guard (sectionApplies {deathDate := {year := 1992, month := 12, day := 31}} == false)

-- death 1993-01-02 (P07): after January 1, 1993
#guard (sectionApplies {deathDate := {year := 1993, month := 1, day := 2}} == true)

-- cause does not survive (P01): cause must survive
#guard (sectionApplies {deathDate := {year := 2020, month := 3, day := 15}, causeSurvives := false} == false)

-- limitations expired before death (P01): must die before expiration
#guard (sectionApplies {deathDate := {year := 2020, month := 3, day := 15}, diedBeforeLimitationsExpired := false} == false)

-- not a liability of decedent (P01): must be liability of the person
#guard (sectionApplies {deathDate := {year := 2020, month := 3, day := 15}, liabilityOfDecedent := false} == false)

-- filed on one-year anniversary (P01): within one year after death
#guard (filedInTime {deathDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2021, month := 3, day := 15}} == true)

-- filed day before anniversary (P01): within one year
#guard (filedInTime {deathDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2021, month := 3, day := 14}} == true)

-- filed day after anniversary (P01 P02): more than one year, no tolling
#guard (filedInTime {deathDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2021, month := 3, day := 16}} == false)

-- tolling 10 days, last day (P02 P03): 2021-03-15 + 10 = 2021-03-25
#guard (filedInTime {deathDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2021, month := 3, day := 25}, permittedTollingDays := 10} == true)

-- tolling 10 days, one over (P02 P03): past extended deadline
#guard (filedInTime {deathDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2021, month := 3, day := 26}, permittedTollingDays := 10} == false)

-- tolling across month end, last day (P02 P04): 2021-03-15 + 20 days = 2021-04-04
#guard (filedInTime {deathDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2021, month := 4, day := 4}, permittedTollingDays := 20} == true)

-- tolling across month end, one over (P02 P04): past 2021-04-04
#guard (filedInTime {deathDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2021, month := 4, day := 5}, permittedTollingDays := 20} == false)

-- tolling across leap February, last day (P02 P05): 2024-02-20 + 10 days = 2024-03-01 (Feb 2024 has 29 days)
#guard (filedInTime {deathDate := {year := 2023, month := 2, day := 20}, filingDate := {year := 2024, month := 3, day := 1}, permittedTollingDays := 10} == true)

-- tolling across leap February, one over (P02 P05): past 2024-03-01
#guard (filedInTime {deathDate := {year := 2023, month := 2, day := 20}, filingDate := {year := 2024, month := 3, day := 2}, permittedTollingDays := 10} == false)

-- year end anniversary (P01): one year after death
#guard (filedInTime {deathDate := {year := 2020, month := 12, day := 31}, filingDate := {year := 2021, month := 12, day := 31}} == true)

-- year end one over (P01): past one year
#guard (filedInTime {deathDate := {year := 2020, month := 12, day := 31}, filingDate := {year := 2022, month := 1, day := 1}} == false)

-- section not applicable, timely date (P07): section does not apply so false
#guard (filedInTime {deathDate := {year := 1992, month := 12, day := 31}, filingDate := {year := 1993, month := 6, day := 1}} == false)

-- cause not surviving, timely date (P01): section does not apply so false
#guard (filedInTime {deathDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2020, month := 6, day := 1}, causeSurvives := false} == false)

-- expired before death, timely date (P01): section does not apply so false
#guard (filedInTime {deathDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2020, month := 6, day := 1}, diedBeforeLimitationsExpired := false} == false)

-- death 1993-01-01 filed 1994-01-01 (P01 P07): applies; on anniversary
#guard (filedInTime {deathDate := {year := 1993, month := 1, day := 1}, filingDate := {year := 1994, month := 1, day := 1}} == true)

end CaliforniaLaw.CCP.S366_2
