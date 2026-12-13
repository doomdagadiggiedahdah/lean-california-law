/-!
# Vehicle Code § 23301

Status: **passed**

## The law

Stats. 2022, Ch. 871, Sec. 1 (AB 2949, 2021-22 session). In force from 2023-01-01.

**P01** Except as provided in Sections 23301.3 and 23301.5, a vehicle that enters into or upon a vehicular crossing is liable for those tolls and other charges prescribed by the California Transportation Commission.
-/

/-!
## Choices made where the text is open

- "Except as provided in Sections 23301.3 and 23301.5": I read either exception as removing the whole liability. Whether an exception removes only part of the charges (for example a HOT lane toll that stays payable under 23301.3) is left to those sections through the given facts.
- Entries before 2023-01-01 are treated as not covered by this version of the section.
- Who must pay (owner or driver) is not stated here and not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- the exceptions in 23301.3 and 23301.5 are modeled as removing all liability. Those sections might reduce or alter liability rather than remove it. The facts can only express all or nothing.
-/

namespace CaliforniaLaw.VEH.S23301

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- One vehicle trip at a vehicular crossing. -/
structure Case where
  /-- Date of entry. In force from 2023-01-01. -/
  entryDate : Date := {}
  /-- The vehicle entered into or upon a vehicular crossing. -/
  enteredCrossing : Bool := false
  /-- Toll and other charges, in cents, prescribed by the California Transportation Commission for this entry. -/
  prescribedChargesCents : Nat := 0
  /-- An exception in Section 23301.3 applies (left to that section). -/
  exception23301_3 : Bool := false
  /-- An exception in Section 23301.5 applies (left to that section). -/
  exception23301_5 : Bool := false
  deriving DecidableEq, Repr

/-- Helper: a is on or after b. -/
def dateGe (a b : Date) : Bool :=
  a.year > b.year || (a.year == b.year && (a.month > b.month || (a.month == b.month && a.day >= b.day)))

/-- Cents of tolls and charges the vehicle is liable for. 0 if not covered. Does NOT cover penalties or who (owner/driver) pays. -/
/- "Except as provided in Sections 23301.3 and 23301.5, a vehicle that enters into or upon a vehicular crossing is liable for those tolls and other charges prescribed by the California Transportation Commission."
   Reading: either exception removes the liability. -/
def tollLiabilityCents (c : Case) : Nat :=
  if dateGe c.entryDate { year := 2023, month := 1, day := 1 } && c.enteredCrossing
     && !c.exception23301_3 && !c.exception23301_5
  then c.prescribedChargesCents else 0

#guard tollLiabilityCents { entryDate := { year := 2023 }, enteredCrossing := true, prescribedChargesCents := 800 } = 800
#guard tollLiabilityCents { entryDate := { year := 2022, month := 12, day := 31 }, enteredCrossing := true, prescribedChargesCents := 800 } = 0
#guard tollLiabilityCents { entryDate := { year := 2023 }, enteredCrossing := false, prescribedChargesCents := 800 } = 0
#guard tollLiabilityCents { entryDate := { year := 2023 }, enteredCrossing := true, prescribedChargesCents := 800, exception23301_3 := true } = 0
#guard tollLiabilityCents { entryDate := { year := 2023 }, enteredCrossing := true, prescribedChargesCents := 800, exception23301_5 := true } = 0
#guard tollLiabilityCents { entryDate := { year := 2023 }, enteredCrossing := true, prescribedChargesCents := 0 } = 0
#guard tollLiabilityCents { entryDate := { year := 2024, month := 6, day := 15 }, enteredCrossing := true, prescribedChargesCents := 1 } = 1
#guard tollLiabilityCents { entryDate := { year := 2023, month := 1, day := 2 }, enteredCrossing := true, prescribedChargesCents := 500, exception23301_3 := true, exception23301_5 := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- entered crossing, 700 cents (P01): liable for prescribed tolls
#guard (tollLiabilityCents {entryDate := {year := 2024, month := 5, day := 1}, enteredCrossing := true, prescribedChargesCents := 700} == 700)

-- first day in force (P01): in force from 2023-01-01
#guard (tollLiabilityCents {entryDate := {year := 2023, month := 1, day := 1}, enteredCrossing := true, prescribedChargesCents := 500} == 500)

-- day before in force (P01): this version not yet in force
#guard (tollLiabilityCents {entryDate := {year := 2022, month := 12, day := 31}, enteredCrossing := true, prescribedChargesCents := 500} == 0)

-- day after in force (P01): in force
#guard (tollLiabilityCents {entryDate := {year := 2023, month := 1, day := 2}, enteredCrossing := true, prescribedChargesCents := 500} == 500)

-- did not enter crossing (P01): liability arises on entry
#guard (tollLiabilityCents {entryDate := {year := 2024, month := 5, day := 1}, enteredCrossing := false, prescribedChargesCents := 700} == 0)

-- 23301.3 exception (P01): excepted by 23301.3
#guard (tollLiabilityCents {entryDate := {year := 2024, month := 5, day := 1}, enteredCrossing := true, prescribedChargesCents := 700, exception23301_3 := true} == 0)

-- 23301.5 exception (P01): excepted by 23301.5
#guard (tollLiabilityCents {entryDate := {year := 2024, month := 5, day := 1}, enteredCrossing := true, prescribedChargesCents := 700, exception23301_5 := true} == 0)

-- both exceptions (P01): excepted
#guard (tollLiabilityCents {entryDate := {year := 2024, month := 5, day := 1}, enteredCrossing := true, prescribedChargesCents := 700, exception23301_3 := true, exception23301_5 := true} == 0)

-- zero prescribed charge (P01): liable only for what is prescribed
#guard (tollLiabilityCents {entryDate := {year := 2024, month := 5, day := 1}, enteredCrossing := true, prescribedChargesCents := 0} == 0)

-- one cent (P01): exact prescribed amount
#guard (tollLiabilityCents {entryDate := {year := 2024, month := 5, day := 1}, enteredCrossing := true, prescribedChargesCents := 1} == 1)

-- large charge (P01): exact prescribed amount
#guard (tollLiabilityCents {entryDate := {year := 2030, month := 12, day := 31}, enteredCrossing := true, prescribedChargesCents := 123456} == 123456)

-- not entered and exception (P01): no entry
#guard (tollLiabilityCents {entryDate := {year := 2024, month := 5, day := 1}, enteredCrossing := false, prescribedChargesCents := 700, exception23301_3 := true} == 0)

end CaliforniaLaw.VEH.S23301
