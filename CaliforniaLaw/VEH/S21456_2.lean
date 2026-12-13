/-!
# Vehicle Code § 21456.2

Status: **passed**

## The law

Stats. 2022, Ch. 343, Sec. 5 (AB 1909, 2021-22 session). In force from 2024-01-01.

**P01** (a) Unless otherwise directed by a bicycle signal as provided in Section 21456.3, or as otherwise provided in subdivision (a) of Section 21456, an operator of a bicycle shall obey the provisions of this article applicable to the driver of a vehicle.

**P02** (b) Whenever an official traffic control signal exhibiting different colored bicycle symbols is shown concurrently with official traffic control signals or pedestrian control signals exhibiting different colored lights or arrows, an operator of a bicycle facing those traffic control signals shall obey the bicycle signals as provided in Section 21456.3.

**P03** (c) This section shall become operative on January 1, 2024.
-/

/-!
## Choices made where the text is open

- If a bicycle signal applies under (b) and 21456(a) also "otherwise provides", which wins? I let the bicycle signal duty win.
- "Unless otherwise directed by a bicycle signal" in (a) is read as the same condition as (b) (signal shown concurrently and operator facing it).
- When the 21456(a) exception applies, the header says the result is notOperative; this is a modelling label, not a statement that the section is inoperative.
- Which duty applies when a concurrent bicycle signal is faced and the 21456(a) exception also applies: (b) has no such exception, but the header's ordering may differ.
-/

/-!
## Points a checker marked as unclear or missing

- when 21456(a) provides otherwise, the result is notOperative; the section does not say what applies instead, so this is a fair placeholder.
- year-only operative test is exact because the operative date is January 1.
- P01's exception 'unless otherwise directed by a bicycle signal as provided in Section 21456.3' is only reachable via the P02 concurrent-display flag; a bicycle signal that directs otherwise without a concurrent vehicle/pedestrian signal cannot be expressed and yields obeyDriverRules.
- P02's requirement that the other signals exhibit 'different colored lights or arrows' and that the bicycle signal be 'official' are folded into the single bicycleSignalConcurrent flag.
-/

namespace CaliforniaLaw.VEH.S21456_2

/-- Calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2024
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- What a bicycle operator must obey (VEH 21456.2). -/
inductive Duty where
  | notOperative
  | obeyBicycleSignal
  | obeyDriverRules
  deriving DecidableEq, Repr

/-- Facts about a bicycle operator at a signal (VEH 21456.2). -/
structure Case where
  /-- Date of the event; the section operates from 2024-01-01 (P03). -/
  date : Date := {}
  /-- The person operates a bicycle (P01). -/
  isBicycleOperator : Bool := true
  /-- A bicycle signal exhibiting different colored bicycle symbols is shown concurrently with official traffic or pedestrian control signals (P02). -/
  bicycleSignalConcurrent : Bool := false
  /-- The operator faces those signals (P02). -/
  operatorFacesSignals : Bool := true
  /-- Otherwise provided in subdivision (a) of Section 21456 (P01); one yes/no decided by that section. -/
  otherwiseProvidedBy21456a : Bool := false
  deriving DecidableEq, Repr

-- "(c) This section shall become operative on January 1, 2024."  True when the date is before it.
def beforeOperative (d : Date) : Bool :=
  decide (d.year < 2024)

/-- The operator's duty: not operative before 2024-01-01 or not a bicycle operator; obey the bicycle signal when bicycle signals are shown concurrently and faced (P02); otherwise obey the driver provisions of the article unless provided otherwise by 21456(a) (P01). If the 21456(a) exception applies, the driver-rules duty does not apply and the result is notOperative. -/
-- "(a) Unless otherwise directed by a bicycle signal as provided in Section 21456.3, or as
-- otherwise provided in subdivision (a) of Section 21456, an operator of a bicycle shall obey the
-- provisions of this article applicable to the driver of a vehicle."
-- "(b) Whenever an official traffic control signal exhibiting different colored bicycle symbols is
-- shown concurrently with official traffic control signals or pedestrian control signals
-- exhibiting different colored lights or arrows, an operator of a bicycle facing those traffic
-- control signals shall obey the bicycle signals as provided in Section 21456.3."
def duty (c : Case) : Duty :=
  if beforeOperative c.date || !c.isBicycleOperator then Duty.notOperative
  else if c.bicycleSignalConcurrent && c.operatorFacesSignals then Duty.obeyBicycleSignal
  else if c.otherwiseProvidedBy21456a then Duty.notOperative
  else Duty.obeyDriverRules

#guard duty { date := { year := 2023, month := 12, day := 31 } } = Duty.notOperative
#guard duty { date := { year := 2024, month := 1, day := 1 } } = Duty.obeyDriverRules
#guard duty { date := { year := 2025, month := 6, day := 1 } } = Duty.obeyDriverRules
#guard duty { isBicycleOperator := false } = Duty.notOperative
#guard duty { bicycleSignalConcurrent := true } = Duty.obeyBicycleSignal
#guard duty { bicycleSignalConcurrent := true, operatorFacesSignals := false } = Duty.obeyDriverRules
#guard duty { bicycleSignalConcurrent := true, date := { year := 2023, month := 12, day := 31 } } = Duty.notOperative
#guard duty { otherwiseProvidedBy21456a := true } = Duty.notOperative
#guard duty { bicycleSignalConcurrent := true, otherwiseProvidedBy21456a := true } = Duty.obeyBicycleSignal

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- operative date, no bicycle signal (P01 P03): operative from Jan 1 2024
#guard (duty {date := {year := 2024, month := 1, day := 1}} == Duty.obeyDriverRules)

-- day before operative (P03): before operative date
#guard (duty {date := {year := 2023, month := 12, day := 31}} == Duty.notOperative)

-- day after operative (P01 P03): operative
#guard (duty {date := {year := 2024, month := 1, day := 2}} == Duty.obeyDriverRules)

-- earlier year, later month (P03): before 2024
#guard (duty {date := {year := 2023, month := 6, day := 15}} == Duty.notOperative)

-- later year (P01): operative
#guard (duty {date := {year := 2026, month := 3, day := 1}} == Duty.obeyDriverRules)

-- bicycle signal concurrent, facing (P02): obey bicycle signals
#guard (duty {date := {year := 2024, month := 1, day := 1}, bicycleSignalConcurrent := true, operatorFacesSignals := true} == Duty.obeyBicycleSignal)

-- bicycle signal, not facing (P01 P02): not facing, falls back to (a)
#guard (duty {date := {year := 2025, month := 5, day := 5}, bicycleSignalConcurrent := true, operatorFacesSignals := false} == Duty.obeyDriverRules)

-- bicycle signal before operative (P02 P03): not yet operative
#guard (duty {date := {year := 2023, month := 12, day := 31}, bicycleSignalConcurrent := true} == Duty.notOperative)

-- not bicycle operator (P01): applies to bicycle operators
#guard (duty {date := {year := 2024, month := 6, day := 1}, isBicycleOperator := false} == Duty.notOperative)

-- 21456(a) exception (P01): driver duty excepted
#guard (duty {date := {year := 2024, month := 6, day := 1}, otherwiseProvidedBy21456a := true} == Duty.notOperative)

-- 21456(a) exception before date (P01 P03): not operative
#guard (duty {date := {year := 2023, month := 1, day := 1}, otherwiseProvidedBy21456a := true} == Duty.notOperative)

-- default case (P01 P03): default date 2024-01-01
#guard (duty {} == Duty.obeyDriverRules)

-- not bicycle operator with signal (P02): only bicycle operators
#guard (duty {date := {year := 2024, month := 2, day := 1}, isBicycleOperator := false, bicycleSignalConcurrent := true} == Duty.notOperative)

end CaliforniaLaw.VEH.S21456_2
