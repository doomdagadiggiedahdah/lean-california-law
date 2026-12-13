/-!
# Civil Code § 1695.7

Status: **passed**

## The law

Stats. 2003, Ch. 74, Sec. 1 (SB 455, 2003-04 session). In force from 2004-01-01.

**P01** An equity seller may bring an action for the recovery of damages or other equitable relief against an equity purchaser for a violation of any subdivision of Section 1695.6 or Section 1695.13.

**P02** The equity seller shall recover actual damages plus reasonable attorneys’ fees and costs.

**P03** In addition, the court may award exemplary damages or equitable relief, or both, if the court deems such award proper, but in any event shall award exemplary damages in an amount not less than three times the equity seller’s actual damages for any violation of paragraph (3) of
subdivision (b) of Section 1695.6 or Section 1695.13; or the court may award a civil penalty of up to two thousand five hundred dollars ($2,500), but it may not award both exemplary damages and a civil penalty.

**P04** Any action brought pursuant to this section shall be commenced within four years after the date of the alleged violation.
-/

/-!
## Choices made where the text is open

- P03: "shall award exemplary damages ... not less than three times ...; or the court may award a civil penalty ... but it may not award both". Does the "or" let the court award only a civil penalty (no exemplary damages) even for a serious violation? I followed the header: serious means a mandatory minimum of 3x actual damages.
- P03: the $2,500 civil penalty cap, the discretionary exemplary damages and equitable relief are not modelled (header excludes them).
- P04: "within four years after the date of the alleged violation": I treat filing on the fourth anniversary as timely. I only test the upper bound, so a filing date before the violation date counts as timely.
- P04: a violation on 29 February is treated as having a limit of 29 February four years later (always a leap year). No other leap-year handling.
- P01: the header has no fact for whether a violation of Section 1695.6 or 1695.13 occurred or whether the plaintiff is an equity seller; the functions assume it.
- Filing on the exact four-year anniversary (e.g. violation 2020-03-15, filing 2024-03-15): whether "within four years after" includes that day.
- Violation on February 29 and the anniversary in a non-leap year.
- Filing date before the violation date.
-/

/-!
## Points a checker marked as unclear or missing

- For a violation of 1695.6(b)(3) or 1695.13, P03 makes exemplary damages of at least 3x actual damages mandatory, yet offers a civil penalty 'or' and forbids awarding both. The code keeps the mandatory minimum, which is a fair reading.
- The four-year limit is computed by adding 4 to the year, with the anniversary day inclusive. That is a fair reading of 'within four years after'.
- The civil penalty (up to $2,500), discretionary exemplary damages, and equitable relief are not modeled.
-/

namespace CaliforniaLaw.CIV.S1695_7

/-- A calendar date. -/
structure Date where
  year : Nat := 2000
  month : Nat := 1
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about an equity seller's action against an equity purchaser (Civ. Code 1695.7). -/
structure Case where
  /-- Violation is of paragraph (3) of subdivision (b) of Section 1695.6 or of Section 1695.13 (P03). -/
  isSerious : Bool := false
  /-- The equity seller's actual damages, in cents (P02, P03). -/
  actualDamagesCents : Nat := 0
  /-- Reasonable attorneys' fees, in cents (P02). -/
  attorneyFeesCents : Nat := 0
  /-- Costs, in cents (P02). -/
  costsCents : Nat := 0
  /-- Date of the alleged violation (P04). -/
  violationDate : Date := {}
  /-- Date the action was commenced (P04). -/
  filingDate : Date := {}
  deriving DecidableEq, Repr

/-- Minimum compensatory recovery in cents: actual damages plus attorneys' fees and costs (P02). Does NOT include exemplary damages, civil penalty or equitable relief. -/
-- "The equity seller shall recover actual damages plus reasonable attorneys' fees and costs."
def mandatoryRecoveryCents (c : Case) : Nat :=
  c.actualDamagesCents + c.attorneyFeesCents + c.costsCents

/-- Minimum exemplary damages in cents the court must award: three times actual damages if serious violation, else 0 (P03). The court may award exemplary damages or a civil penalty instead, not both; this does NOT cover that discretion. -/
-- "in any event shall award exemplary damages in an amount not less than three times the
-- equity seller's actual damages for any violation of paragraph (3) of subdivision (b) of
-- Section 1695.6 or Section 1695.13"
-- Reading: the "or the court may award a civil penalty" clause is not read as letting the court
-- skip the mandatory minimum for a serious violation (see the open points above).
def minExemplaryCents (c : Case) : Nat :=
  if c.isSerious then 3 * c.actualDamagesCents else 0

/-- Whether the action was commenced within four years after the date of the violation (P04). -/
-- "shall be commenced within four years after the date of the alleged violation."
-- Reading: filing on the fourth anniversary is still timely; only an upper bound is tested.
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year) ||
  (a.year == b.year && (decide (a.month < b.month) || (a.month == b.month && decide (a.day ≤ b.day))))

def actionTimely (c : Case) : Bool :=
  dateLe c.filingDate
    { year := c.violationDate.year + 4, month := c.violationDate.month, day := c.violationDate.day }

def v1 : Date := { year := 2020, month := 3, day := 15 }

#guard mandatoryRecoveryCents { actualDamagesCents := 100, attorneyFeesCents := 20, costsCents := 5 } == 125
#guard mandatoryRecoveryCents {} == 0
#guard minExemplaryCents { isSerious := true, actualDamagesCents := 100 } == 300
#guard minExemplaryCents { isSerious := false, actualDamagesCents := 100 } == 0
#guard minExemplaryCents { isSerious := true, actualDamagesCents := 0 } == 0
#guard actionTimely { violationDate := v1, filingDate := { year := 2024, month := 3, day := 15 } } == true
#guard actionTimely { violationDate := v1, filingDate := { year := 2024, month := 3, day := 16 } } == false
#guard actionTimely { violationDate := v1, filingDate := { year := 2024, month := 3, day := 14 } } == true
#guard actionTimely { violationDate := v1, filingDate := { year := 2024, month := 4, day := 1 } } == false
#guard actionTimely { violationDate := v1, filingDate := { year := 2025, month := 1, day := 1 } } == false
#guard actionTimely { violationDate := v1, filingDate := { year := 2021, month := 1, day := 1 } } == true
#guard actionTimely { violationDate := { year := 2020, month := 2, day := 29 }, filingDate := { year := 2024, month := 2, day := 29 } } == true
#guard actionTimely { violationDate := { year := 2020, month := 2, day := 29 }, filingDate := { year := 2024, month := 3, day := 1 } } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- mandatory recovery sum (P02): 100000 + 30000 + 5000
#guard (mandatoryRecoveryCents {actualDamagesCents := 100000, attorneyFeesCents := 30000, costsCents := 5000} == 135000)

-- mandatory recovery serious same (P02): excludes exemplary damages
#guard (mandatoryRecoveryCents {isSerious := true, actualDamagesCents := 100000, attorneyFeesCents := 30000, costsCents := 5000} == 135000)

-- mandatory recovery zero (P02): nothing to recover
#guard (mandatoryRecoveryCents {} == 0)

-- mandatory fees only (P02): fees recoverable
#guard (mandatoryRecoveryCents {attorneyFeesCents := 25000} == 25000)

-- serious violation exemplary (P03): three times actual
#guard (minExemplaryCents {isSerious := true, actualDamagesCents := 100000} == 300000)

-- non-serious exemplary (P03): minimum only for listed violations
#guard (minExemplaryCents {isSerious := false, actualDamagesCents := 100000} == 0)

-- serious odd amount (P03): 3 x 33333
#guard (minExemplaryCents {isSerious := true, actualDamagesCents := 33333} == 99999)

-- serious zero damages (P03): 3 x 0
#guard (minExemplaryCents {isSerious := true} == 0)

-- serious exemplary ignores fees (P03): based on actual damages only
#guard (minExemplaryCents {isSerious := true, actualDamagesCents := 1000, attorneyFeesCents := 50000, costsCents := 2000} == 3000)

-- filed same day (P04): within four years
#guard (actionTimely {violationDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2020, month := 3, day := 15}} == true)

-- one day before anniversary (P04): under four years
#guard (actionTimely {violationDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2024, month := 3, day := 14}} == true)

-- one day after anniversary (P04): over four years
#guard (actionTimely {violationDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2024, month := 3, day := 16}} == false)

-- five years later (P04): well over four years
#guard (actionTimely {violationDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2025, month := 1, day := 1}} == false)

-- month before anniversary (P04): under four years
#guard (actionTimely {violationDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2024, month := 2, day := 15}} == true)

-- month after anniversary (P04): over four years
#guard (actionTimely {violationDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2024, month := 4, day := 1}} == false)

-- three years later (P04): under four years
#guard (actionTimely {violationDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2023, month := 12, day := 31}} == true)

end CaliforniaLaw.CIV.S1695_7
