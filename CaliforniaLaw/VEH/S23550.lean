/-!
# Vehicle Code § 23550

Status: **passed**

## The law

Stats. 2011, Ch. 15, Sec. 614 (AB 109, 2011-12 session). In force from 2011-10-01.

**P01** (a) If a person is convicted of a violation of Section 23152 and the offense occurred within 10 years of three or more separate violations of Section 23103, as specified in Section 23103.5, or Section 23152 or 23153, or any combination thereof, that resulted in convictions, that person shall be punished by imprisonment pursuant to subdivision (h) of Section 1170 of the Penal
Code, or in a county jail for not less than 180 days nor more than one year, and by a fine of not less than three hundred ninety dollars ($390) nor more than one thousand dollars ($1,000).

**P02** The person’s privilege to operate a motor vehicle shall be revoked by the Department of Motor Vehicles pursuant to paragraph (7) of subdivision (a) of Section 13352.

**P03** The court shall require the person to surrender the driver’s license to the court in accordance with Section 13550.

**P04** (b) A person convicted of a violation of Section 23152 punishable under this section shall be designated as a habitual traffic offender for a period of three years, subsequent to the conviction.

**P05** The person shall be advised of this designation pursuant to subdivision (b) of Section 13350.
-/

/-!
## Choices made where the text is open

- "Within 10 years of" is read as: the earlier offense date is not after the current offense date, and the current offense date is on or before the 10th anniversary of the earlier offense date. A person could instead measure from conviction dates or from the current conviction date.
- The three or more priors are counted from the Prior list, each treated as a separate violation; a Prior with resultedInConviction false or isQualifyingSection false is not counted.
- The alternative of imprisonment under Penal Code 1170(h) and the "not more than one year" jail cap are not modelled (header only has minimum jail days).
- Whether the conviction for the current 23152 must itself be later than the priors' convictions is not stated; not required here.
- A prior offense exactly 10 years to the day before the current offense: whether "within 10 years" includes that exact anniversary is not settled by the words.
- A "prior" whose offense date is after the current offense: whether it counts toward the three is not settled.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'the offense occurred within 10 years of three or more separate violations' - read literally this has no direction, but the code counts only violations on or before the current offense date. A violation committed after the current offense that still led to a conviction is excluded. Counting only earlier violations is a fair reading of a repeat-offender enhancement.
- P01 - the 10-year window is measured from offense date to offense date by adding 10 to the calendar year, and the end day is included. For a prior dated Feb 29, the end date becomes a non-existent Feb 29 of a non-leap year: Feb 28 counts, Mar 1 does not. This is defensible.
- P01 - the facts can't tell whether violations are 'separate' (e.g. two counts from one incident). Every list entry is treated as separate.
- P01 - the alternative of imprisonment under Penal Code 1170(h), the one-year jail maximum, the DMV revocation (P02), license surrender (P03) and the advisement (P05) are not modeled. Only the jail minimum, the fine range and the offender designation are covered.
-/

namespace CaliforniaLaw.VEH.S23550

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- A separate earlier violation that resulted in a conviction (P01). -/
structure Prior where
  /-- Date of the earlier offense (P01). -/
  offenseDate : Date := {}
  /-- It was a violation of Section 23103 as specified in 23103.5, or of 23152 or 23153 (P01). -/
  isQualifyingSection : Bool := false
  /-- It resulted in a conviction (P01). -/
  resultedInConviction : Bool := false
  deriving DecidableEq, Repr

/-- Facts for sentencing under VEH 23550. -/
structure Case where
  /-- The person is convicted of a violation of Section 23152 (P01). -/
  convictedOf23152 : Bool := false
  /-- Date of the current offense (P01). -/
  offenseDate : Date := {}
  /-- Separate earlier violations (P01). -/
  priors : List Prior := []
  deriving DecidableEq, Repr

/-- Minimum jail days under (a) if the section applies (conviction of 23152 with three or more qualifying priors within 10 years of the offense): 180. None if the section does not apply. Does not cover the alternative of imprisonment under Penal Code 1170(h). -/
/- "(a) If a person is convicted of a violation of Section 23152 and the offense occurred within 10 years of three or more separate violations of Section 23103, as specified in Section 23103.5, or Section 23152 or 23153, or any combination thereof, that resulted in convictions, that person shall be punished by imprisonment ... or in a county jail for not less than 180 days nor more than one year"
   Reading: "within 10 years" = earlier offense date <= current offense date <= earlier date + 10 years (see the open points above). -/
def minJailDays (c : Case) : Option Nat :=
  if c.convictedOf23152 && decide (3 ≤ (c.priors.filter (fun p => p.isQualifyingSection && p.resultedInConviction && within10 p.offenseDate c.offenseDate)).length) then some 180 else none
where
  within10 (prior cur : Date) : Bool :=
    let key := fun (d : Date) => d.year * 10000 + d.month * 100 + d.day
    decide (key prior ≤ key cur) && decide (key cur ≤ key { prior with year := prior.year + 10 })

/-- Minimum fine in cents under (a) if the section applies (39000); None if it does not apply. -/
/- "and by a fine of not less than three hundred ninety dollars ($390)" -/
def minFineCents (c : Case) : Option Nat :=
  if (minJailDays c).isSome then some 39000 else none

/-- Maximum fine in cents under (a) if the section applies (100000); None if it does not apply. -/
/- "nor more than one thousand dollars ($1,000)" -/
def maxFineCents (c : Case) : Option Nat :=
  if (minJailDays c).isSome then some 100000 else none

/-- Years of habitual traffic offender designation after the conviction under (b); 0 if the section does not apply. -/
/- "(b) A person convicted of a violation of Section 23152 punishable under this section shall be designated as a habitual traffic offender for a period of three years, subsequent to the conviction." -/
def habitualOffenderYears (c : Case) : Nat :=
  if (minJailDays c).isSome then 3 else 0

-- Tests
#guard minJailDays { convictedOf23152 := true, offenseDate := ⟨2025, 6, 1⟩, priors := List.replicate 3 ({ offenseDate := ⟨2015, 6, 1⟩, isQualifyingSection := true, resultedInConviction := true } : Prior) } == some 180
#guard minJailDays { convictedOf23152 := true, offenseDate := ⟨2025, 6, 2⟩, priors := List.replicate 3 ({ offenseDate := ⟨2015, 6, 1⟩, isQualifyingSection := true, resultedInConviction := true } : Prior) } == none
#guard minJailDays { convictedOf23152 := true, offenseDate := ⟨2025, 5, 31⟩, priors := List.replicate 3 ({ offenseDate := ⟨2015, 6, 1⟩, isQualifyingSection := true, resultedInConviction := true } : Prior) } == some 180
#guard minJailDays { convictedOf23152 := true, offenseDate := ⟨2020, 1, 1⟩, priors := List.replicate 2 ({ offenseDate := ⟨2018, 6, 1⟩, isQualifyingSection := true, resultedInConviction := true } : Prior) } == none
#guard minJailDays { convictedOf23152 := false, offenseDate := ⟨2020, 1, 1⟩, priors := List.replicate 3 ({ offenseDate := ⟨2018, 6, 1⟩, isQualifyingSection := true, resultedInConviction := true } : Prior) } == none
#guard minJailDays { convictedOf23152 := true, offenseDate := ⟨2020, 1, 1⟩, priors := List.replicate 3 ({ offenseDate := ⟨2018, 6, 1⟩, isQualifyingSection := true, resultedInConviction := false } : Prior) } == none
#guard minJailDays { convictedOf23152 := true, offenseDate := ⟨2020, 1, 1⟩, priors := List.replicate 4 ({ offenseDate := ⟨2018, 6, 1⟩, isQualifyingSection := true, resultedInConviction := true } : Prior) } == some 180
#guard minJailDays { convictedOf23152 := true, offenseDate := ⟨2020, 1, 1⟩, priors := List.replicate 3 ({ offenseDate := ⟨2021, 6, 1⟩, isQualifyingSection := true, resultedInConviction := true } : Prior) } == none
#guard minFineCents { convictedOf23152 := true, offenseDate := ⟨2020, 1, 1⟩, priors := List.replicate 3 ({ offenseDate := ⟨2018, 6, 1⟩, isQualifyingSection := true, resultedInConviction := true } : Prior) } == some 39000
#guard maxFineCents { convictedOf23152 := true, offenseDate := ⟨2020, 1, 1⟩, priors := List.replicate 3 ({ offenseDate := ⟨2018, 6, 1⟩, isQualifyingSection := true, resultedInConviction := true } : Prior) } == some 100000
#guard habitualOffenderYears { convictedOf23152 := true, offenseDate := ⟨2020, 1, 1⟩, priors := List.replicate 3 ({ offenseDate := ⟨2018, 6, 1⟩, isQualifyingSection := true, resultedInConviction := true } : Prior) } == 3
#guard habitualOffenderYears {} == 0
#guard minFineCents {} == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- three qualifying priors within 10 years - jail (P01): 23152 conviction with three separate convicted priors within 10 years: county jail not less than 180 days
#guard (minJailDays {convictedOf23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{offenseDate := {year := 2012, month := 3, day := 1}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2015, month := 5, day := 5}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2018, month := 8, day := 8}, isQualifyingSection := true, resultedInConviction := true}]} == some 180)

-- three qualifying priors - min fine (P01): fine not less than $390
#guard (minFineCents {convictedOf23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{offenseDate := {year := 2012, month := 3, day := 1}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2015, month := 5, day := 5}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2018, month := 8, day := 8}, isQualifyingSection := true, resultedInConviction := true}]} == some 39000)

-- three qualifying priors - max fine (P01): fine not more than $1,000
#guard (maxFineCents {convictedOf23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{offenseDate := {year := 2012, month := 3, day := 1}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2015, month := 5, day := 5}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2018, month := 8, day := 8}, isQualifyingSection := true, resultedInConviction := true}]} == some 100000)

-- three qualifying priors - habitual offender 3 years (P01 P04): designated habitual traffic offender for three years
#guard (habitualOffenderYears {convictedOf23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{offenseDate := {year := 2012, month := 3, day := 1}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2015, month := 5, day := 5}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2018, month := 8, day := 8}, isQualifyingSection := true, resultedInConviction := true}]} == 3)

-- only two priors - no jail minimum (P01): needs three or more; two is one under
#guard (minJailDays {convictedOf23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{offenseDate := {year := 2015, month := 5, day := 5}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2018, month := 8, day := 8}, isQualifyingSection := true, resultedInConviction := true}]} == (none : Option Nat))

-- only two priors - no designation (P01 P04): not punishable under this section
#guard (habitualOffenderYears {convictedOf23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{offenseDate := {year := 2015, month := 5, day := 5}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2018, month := 8, day := 8}, isQualifyingSection := true, resultedInConviction := true}]} == 0)

-- only two priors - no max fine (P01): section does not apply
#guard (maxFineCents {convictedOf23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{offenseDate := {year := 2015, month := 5, day := 5}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2018, month := 8, day := 8}, isQualifyingSection := true, resultedInConviction := true}]} == (none : Option Nat))

-- four priors within 10 years (P01): three or more; four is over
#guard (minJailDays {convictedOf23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{offenseDate := {year := 2011, month := 1, day := 1}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2012, month := 3, day := 1}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2015, month := 5, day := 5}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2018, month := 8, day := 8}, isQualifyingSection := true, resultedInConviction := true}]} == some 180)

-- one of three priors is a non-qualifying section (P01): only two violations of 23103/23152/23153
#guard (minJailDays {convictedOf23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{offenseDate := {year := 2012, month := 3, day := 1}, isQualifyingSection := false, resultedInConviction := true}, {offenseDate := {year := 2015, month := 5, day := 5}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2018, month := 8, day := 8}, isQualifyingSection := true, resultedInConviction := true}]} == (none : Option Nat))

-- one of three priors did not result in conviction (P01): priors must have resulted in convictions
#guard (minJailDays {convictedOf23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{offenseDate := {year := 2012, month := 3, day := 1}, isQualifyingSection := true, resultedInConviction := false}, {offenseDate := {year := 2015, month := 5, day := 5}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2018, month := 8, day := 8}, isQualifyingSection := true, resultedInConviction := true}]} == (none : Option Nat))

-- not convicted of 23152 (P01 P04): section requires a current 23152 conviction
#guard (minJailDays {convictedOf23152 := false, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{offenseDate := {year := 2012, month := 3, day := 1}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2015, month := 5, day := 5}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2018, month := 8, day := 8}, isQualifyingSection := true, resultedInConviction := true}]} == (none : Option Nat) && habitualOffenderYears {convictedOf23152 := false, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{offenseDate := {year := 2012, month := 3, day := 1}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2015, month := 5, day := 5}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2018, month := 8, day := 8}, isQualifyingSection := true, resultedInConviction := true}]} == 0)

-- one prior 11 years before (P01): only two within 10 years
#guard (minJailDays {convictedOf23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{offenseDate := {year := 2009, month := 6, day := 15}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2015, month := 5, day := 5}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2018, month := 8, day := 8}, isQualifyingSection := true, resultedInConviction := true}]} == (none : Option Nat))

-- one prior 10 years less one day before (P01): 2010-06-16 to 2020-06-15 is under 10 years, so within
#guard (minJailDays {convictedOf23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{offenseDate := {year := 2010, month := 6, day := 16}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2015, month := 5, day := 5}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2018, month := 8, day := 8}, isQualifyingSection := true, resultedInConviction := true}]} == some 180)

-- one prior 10 years plus one day before (P01): 2010-06-14 is more than 10 years before; only two within
#guard (minJailDays {convictedOf23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{offenseDate := {year := 2010, month := 6, day := 14}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2015, month := 5, day := 5}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2018, month := 8, day := 8}, isQualifyingSection := true, resultedInConviction := true}]} == (none : Option Nat))

-- four priors, one too old, three within (P01): three priors still within 10 years
#guard (minFineCents {convictedOf23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{offenseDate := {year := 2005, month := 1, day := 1}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2012, month := 3, day := 1}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2015, month := 5, day := 5}, isQualifyingSection := true, resultedInConviction := true}, {offenseDate := {year := 2018, month := 8, day := 8}, isQualifyingSection := true, resultedInConviction := true}]} == some 39000)

end CaliforniaLaw.VEH.S23550
