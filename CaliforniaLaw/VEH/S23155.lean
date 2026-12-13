/-!
# Vehicle Code § 23155

Status: **passed**

## The law

Stats. 2019, Ch. 610, Sec. 1 (AB 397, 2019-20 session). In force from 2020-01-01.

**P01** Beginning January 1, 2022, when a disposition described in Section 13151 of the Penal
Code is a conviction for a violation of subdivision (f) of Section 23152 or subdivision (f) of Section 23153 for which cannabis was the sole drug, the disposition report shall state that the convicted offense was due to cannabis.
-/

/-!
## Choices made where the text is open

- "Beginning January 1, 2022" is compared with the report date (as the header gives), and January 1, 2022 itself is included. The text could instead mean the date of the disposition or conviction. Confirm.
- Every conviction under 23152(f) or 23153(f) with cannabis as sole drug is assumed to be a disposition "described in Section 13151"; that section is not in the file.
- "cannabis was the sole drug" is taken as a given fact; who determines it is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- 'Beginning January 1, 2022' is measured against the report date. It could instead be the disposition or conviction date. The code's choice is a fair reading.
-/

namespace CaliforniaLaw.VEH.S23155

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Subdivision of the offense. -/
inductive Offense where
  /-- Section 23152(f) (P01). -/
  | s23152f
  /-- Section 23153(f) (P01). -/
  | s23153f
  /-- Any other offense. -/
  | other
  deriving DecidableEq, Repr

/-- A disposition reported under Penal Code 13151. -/
structure Case where
  /-- Date the disposition report is made (P01: applies beginning January 1, 2022). -/
  reportDate : Date := {}
  /-- True if the disposition is a conviction (P01). -/
  isConviction : Bool := false
  /-- Offense convicted of (P01). -/
  offense : Offense := Offense.other
  /-- True if cannabis was the sole drug (P01). -/
  cannabisSoleDrug : Bool := false
  deriving DecidableEq, Repr

/-- Sortable key for a date. -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- True if the disposition report must state that the convicted offense was due to cannabis. Does NOT cover other report contents. -/
-- "Beginning January 1, 2022, when a disposition described in Section 13151 of the Penal Code is a
-- conviction for a violation of subdivision (f) of Section 23152 or subdivision (f) of Section
-- 23153 for which cannabis was the sole drug, the disposition report shall state that the
-- convicted offense was due to cannabis."
-- The "or" is between the two offenses; the date is compared with the report date, inclusive of
-- January 1, 2022.
def mustStateCannabis (c : Case) : Bool :=
  Nat.ble 20220101 (dateKey c.reportDate) && c.isConviction &&
  (c.offense == Offense.s23152f || c.offense == Offense.s23153f) && c.cannabisSoleDrug

def base : Case :=
  { reportDate := { year := 2022, month := 1, day := 1 }, isConviction := true,
    offense := Offense.s23152f, cannabisSoleDrug := true }

#guard mustStateCannabis base == true
#guard mustStateCannabis { base with offense := Offense.s23153f } == true
#guard mustStateCannabis { base with offense := Offense.other } == false
#guard mustStateCannabis { base with reportDate := { year := 2021, month := 12, day := 31 } } == false
#guard mustStateCannabis { base with reportDate := { year := 2022, month := 1, day := 2 } } == true
#guard mustStateCannabis { base with reportDate := { year := 2030, month := 6, day := 15 } } == true
#guard mustStateCannabis { base with isConviction := false } == false
#guard mustStateCannabis { base with cannabisSoleDrug := false } == false
#guard mustStateCannabis {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Jan 1 2022, 23152(f) (P01): beginning January 1, 2022
#guard (mustStateCannabis {reportDate := {year := 2022, month := 1, day := 1}, isConviction := true, offense := Offense.s23152f, cannabisSoleDrug := true} == true)

-- Dec 31 2021 (P01): before January 1, 2022
#guard (mustStateCannabis {reportDate := {year := 2021, month := 12, day := 31}, isConviction := true, offense := Offense.s23152f, cannabisSoleDrug := true} == false)

-- Jan 2 2022 (P01): after start date
#guard (mustStateCannabis {reportDate := {year := 2022, month := 1, day := 2}, isConviction := true, offense := Offense.s23152f, cannabisSoleDrug := true} == true)

-- Jan 1 2021 (P01): before start date
#guard (mustStateCannabis {reportDate := {year := 2021, month := 1, day := 1}, isConviction := true, offense := Offense.s23152f, cannabisSoleDrug := true} == false)

-- Feb 1 2022 (P01): after start date
#guard (mustStateCannabis {reportDate := {year := 2022, month := 2, day := 1}, isConviction := true, offense := Offense.s23152f, cannabisSoleDrug := true} == true)

-- 23153(f) 2025 (P01): 23153(f) also covered
#guard (mustStateCannabis {reportDate := {year := 2025, month := 6, day := 1}, isConviction := true, offense := Offense.s23153f, cannabisSoleDrug := true} == true)

-- 23153(f) 2020 (P01): before start date
#guard (mustStateCannabis {reportDate := {year := 2020, month := 6, day := 1}, isConviction := true, offense := Offense.s23153f, cannabisSoleDrug := true} == false)

-- other offense (P01): only 23152(f) or 23153(f)
#guard (mustStateCannabis {reportDate := {year := 2023, month := 1, day := 1}, isConviction := true, offense := Offense.other, cannabisSoleDrug := true} == false)

-- not a conviction (P01): disposition must be a conviction
#guard (mustStateCannabis {reportDate := {year := 2023, month := 1, day := 1}, isConviction := false, offense := Offense.s23152f, cannabisSoleDrug := true} == false)

-- cannabis not sole drug (P01): cannabis must be the sole drug
#guard (mustStateCannabis {reportDate := {year := 2023, month := 1, day := 1}, isConviction := true, offense := Offense.s23153f, cannabisSoleDrug := false} == false)

-- not sole, before date (P01): fails two conditions
#guard (mustStateCannabis {reportDate := {year := 2021, month := 6, day := 1}, isConviction := true, offense := Offense.s23152f, cannabisSoleDrug := false} == false)

-- 2030 (P01): requirement continues
#guard (mustStateCannabis {reportDate := {year := 2030, month := 12, day := 31}, isConviction := true, offense := Offense.s23152f, cannabisSoleDrug := true} == true)

end CaliforniaLaw.VEH.S23155
