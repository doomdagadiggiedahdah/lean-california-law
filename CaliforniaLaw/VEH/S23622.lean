/-!
# Vehicle Code § 23622

Status: **passed**

## The law

Stats. 2004, Ch. 550, Sec. 20 (SB 1694, 2003-04 session). In force from 2005-01-01.

**P01** (a) In any case charging a violation of Section 23152 or 23153 and the offense occurred within 10 years of one or more separate violations of Section 23103, as specified in Section 23103.5, that occurred on or after January 1, 1982, 23152, or 23153, or any combination thereof, that resulted in convictions, the court shall not strike any separate conviction of those offenses for purposes of sentencing in order to avoid imposing, as part of the sentence or term of probation, the minimum time of imprisonment and the minimum fine, as provided
in this chapter, or for purposes of avoiding revocation, suspension, or restriction of the privilege to operate a motor vehicle, as provided in this code.

**P02** (b) In any case charging a violation of Section 23152 or 23153, the court shall obtain a copy of the driving record of the person charged from the Department of Motor Vehicles and may obtain any records from the Department of Justice or any other source to determine if one or more separate violations of Section 23103, as specified in Section 23103.5, that occurred on or after January 1, 1982, 23152, or 23153, or any combination thereof, that resulted in convictions, have occurred within 10 years of the charged offense.

**P03** The court may obtain, and accept as rebuttable evidence, a printout from the Department of Motor Vehicles of the driving record of the person charged, maintained by electronic and storage media pursuant to Section 1801 for the purpose of proving those separate violations.

**P04** (c) If any separate convictions of violations of Section 23152 or 23153 are reported to have occurred within 10 years of the charged offense, the court shall notify each court where any of the separate convictions occurred for the purpose of enforcing terms and conditions of probation pursuant to Section 23602.
-/

/-!
## Choices made where the text is open

- "within 10 years": I count a prior as within 10 years if the charged offense is on or before the same month and day ten years after the prior offense (inclusive), compared by year, month and day. Please confirm; Feb 29 priors are treated by month/day comparison.
- A prior dated after the charged offense is not counted (it is not a prior). The text does not say this expressly.
- P01: "on or after January 1, 1982" could attach only to the 23103 priors or to all of the listed statutes; I applied it only to 23103 (the plainest reading, as the header says).
- P01: the 10 years is measured from the date of the prior offense, not from the conviction date; the header only provides the offense date.
- Prior offense exactly 10 years (same calendar date) before the charged offense: whether "within 10 years" includes the boundary day.
- Prior offense dated after the charged offense: whether it is a "separate violation" within 10 years.
- Mix of priors inside and outside 10 years: whether "any separate conviction of those offenses" also bars striking the older ones.
-/

/-!
## Points a checker marked as unclear or missing

- 'within 10 years of' is read as looking backward only. A separate violation dated after the charged offense never counts. The words could be read both ways, but 'separate convictions' used as priors supports the code's choice.
- The 10-year boundary is inclusive on the same calendar date. A prior dated Feb 29 is compared against a nonexistent Feb 29 ten years later, so a charge on Mar 1 of that year falls outside the window. That is a fair calendar convention.
-/

namespace CaliforniaLaw.VEH.S23622

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Statute of a past conviction (P01, P02). -/
inductive PriorKind where
  /-- Violation of Vehicle Code 23103 as specified in 23103.5 (P01). -/
  | v23103_as_23103_5
  /-- Violation of Vehicle Code 23152 (P01). -/
  | v23152
  /-- Violation of Vehicle Code 23153 (P01). -/
  | v23153
  /-- Any other offense. -/
  | other
  deriving DecidableEq, Repr

/-- A past separate violation. -/
structure Prior where
  /-- Statute (P01). -/
  kind : PriorKind := PriorKind.other
  /-- The violation resulted in a conviction (P01). -/
  resultedInConviction : Bool := false
  /-- Date of the prior offense (P01). 23103 priors count only if on or after 1982-01-01. -/
  offenseDate : Date := {}
  /-- Identifier of the court where the conviction occurred; equal numbers mean the same court (P04). -/
  courtId : Nat := 0
  deriving DecidableEq, Repr

/-- The facts. -/
structure Case where
  /-- The case charges a violation of Vehicle Code 23152 or 23153 (P01, P02). -/
  chargesDUI : Bool := true
  /-- Date of the charged offense (P01). -/
  chargedOffenseDate : Date := {}
  /-- Past violations (P01-P04). -/
  priors : List Prior := []
  deriving DecidableEq, Repr

/-- a is on or before b, compared year, month, day (helper). -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year ∨ (a.year = b.year ∧ (a.month < b.month ∨ (a.month = b.month ∧ a.day ≤ b.day))))

/-- The prior offense is not after the charged offense and the charged offense is no more than
10 years after it (the same month and day ten years later is still within) (helper). -/
def withinTenYears (c : Case) (p : Prior) : Bool :=
  dateLe p.offenseDate c.chargedOffenseDate &&
    dateLe c.chargedOffenseDate { p.offenseDate with year := p.offenseDate.year + 10 }

/-- Does this prior count under (a) (helper). -/
def countsUnderA (c : Case) (p : Prior) : Bool :=
  p.resultedInConviction && withinTenYears c p &&
    (match p.kind with
     | PriorKind.v23103_as_23103_5 => dateLe { year := 1982, month := 1, day := 1 } p.offenseDate
     | PriorKind.v23152 => true
     | PriorKind.v23153 => true
     | PriorKind.other => false)

/-- Does this prior require notice to its court under (c) (helper). -/
def countsUnderC (c : Case) (p : Prior) : Bool :=
  p.resultedInConviction && withinTenYears c p &&
    (match p.kind with
     | PriorKind.v23152 => true
     | PriorKind.v23153 => true
     | _ => false)

/-- Number of past convictions (of 23103 as in 23103.5 on or after 1982-01-01, 23152, or 23153) within 10 years of the charged offense that the court must not strike for sentencing purposes under (a). 0 if the charge is not 23152/23153. Does NOT cover the sentence itself. -/
-- P01: "In any case charging a violation of Section 23152 or 23153 and the offense occurred within 10
--       years of one or more separate violations of Section 23103, as specified in Section 23103.5, that
--       occurred on or after January 1, 1982, 23152, or 23153, or any combination thereof, that resulted
--       in convictions, the court shall not strike any separate conviction of those offenses ..."
def unstrikablePriorCount (c : Case) : Nat :=
  if c.chargesDUI then (c.priors.filter (countsUnderA c)).length else 0

/-- Number of distinct courts the court must notify under (c): courts where a separate conviction of 23152 or 23153 within 10 years of the charged offense occurred. 0 if the charge is not 23152/23153. -/
-- P04: "If any separate convictions of violations of Section 23152 or 23153 are reported to have occurred
--       within 10 years of the charged offense, the court shall notify each court where any of the
--       separate convictions occurred ..."
def courtsToNotifyCount (c : Case) : Nat :=
  if c.chargesDUI then
    (((c.priors.filter (countsUnderC c)).map (fun p => p.courtId)).eraseDups).length
  else 0

#guard unstrikablePriorCount {} = 0
#guard unstrikablePriorCount { chargedOffenseDate := { year := 2020, month := 6, day := 15 }, priors := [{ kind := PriorKind.v23152, resultedInConviction := true, offenseDate := { year := 2010, month := 6, day := 15 } }] } = 1
#guard unstrikablePriorCount { chargedOffenseDate := { year := 2020, month := 6, day := 15 }, priors := [{ kind := PriorKind.v23152, resultedInConviction := true, offenseDate := { year := 2010, month := 6, day := 14 } }] } = 0
#guard unstrikablePriorCount { chargedOffenseDate := { year := 2020, month := 6, day := 15 }, priors := [{ kind := PriorKind.v23153, resultedInConviction := true, offenseDate := { year := 2010, month := 6, day := 16 } }] } = 1
#guard unstrikablePriorCount { chargedOffenseDate := { year := 2020, month := 6, day := 15 }, priors := [{ kind := PriorKind.v23153, resultedInConviction := false, offenseDate := { year := 2018, month := 1, day := 1 } }] } = 0
#guard unstrikablePriorCount { chargedOffenseDate := { year := 2020, month := 6, day := 15 }, priors := [{ kind := PriorKind.other, resultedInConviction := true, offenseDate := { year := 2018, month := 1, day := 1 } }] } = 0
#guard unstrikablePriorCount { chargesDUI := false, chargedOffenseDate := { year := 2020, month := 6, day := 15 }, priors := [{ kind := PriorKind.v23152, resultedInConviction := true, offenseDate := { year := 2018, month := 1, day := 1 } }] } = 0
#guard unstrikablePriorCount { chargedOffenseDate := { year := 1990, month := 1, day := 1 }, priors := [{ kind := PriorKind.v23103_as_23103_5, resultedInConviction := true, offenseDate := { year := 1982, month := 1, day := 1 } }] } = 1
#guard unstrikablePriorCount { chargedOffenseDate := { year := 1990, month := 1, day := 1 }, priors := [{ kind := PriorKind.v23103_as_23103_5, resultedInConviction := true, offenseDate := { year := 1981, month := 12, day := 31 } }] } = 0
#guard unstrikablePriorCount { chargedOffenseDate := { year := 2020, month := 6, day := 15 }, priors := [{ kind := PriorKind.v23152, resultedInConviction := true, offenseDate := { year := 2020, month := 6, day := 16 } }] } = 0
#guard courtsToNotifyCount {} = 0
#guard courtsToNotifyCount { chargedOffenseDate := { year := 2020, month := 6, day := 15 }, priors := [{ kind := PriorKind.v23152, resultedInConviction := true, offenseDate := { year := 2015, month := 1, day := 1 }, courtId := 1 }, { kind := PriorKind.v23153, resultedInConviction := true, offenseDate := { year := 2016, month := 1, day := 1 }, courtId := 1 }, { kind := PriorKind.v23152, resultedInConviction := true, offenseDate := { year := 2017, month := 1, day := 1 }, courtId := 2 }] } = 2
#guard courtsToNotifyCount { chargedOffenseDate := { year := 2020, month := 6, day := 15 }, priors := [{ kind := PriorKind.v23103_as_23103_5, resultedInConviction := true, offenseDate := { year := 2015, month := 1, day := 1 }, courtId := 5 }] } = 0
#guard courtsToNotifyCount { chargedOffenseDate := { year := 2020, month := 6, day := 15 }, priors := [{ kind := PriorKind.v23152, resultedInConviction := true, offenseDate := { year := 2010, month := 6, day := 14 }, courtId := 5 }] } = 0
#guard courtsToNotifyCount { chargesDUI := false, chargedOffenseDate := { year := 2020, month := 6, day := 15 }, priors := [{ kind := PriorKind.v23152, resultedInConviction := true, offenseDate := { year := 2015, month := 1, day := 1 }, courtId := 5 }] } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no priors (P01): no separate violations
#guard (unstrikablePriorCount {chargedOffenseDate := {year := 2020, month := 6, day := 1}} == 0)

-- one 23152 prior 5 years earlier (P01): within 10 years, convicted
#guard (unstrikablePriorCount {chargedOffenseDate := {year := 2020, month := 6, day := 1}, priors := [{kind := PriorKind.v23152, resultedInConviction := true, offenseDate := {year := 2015, month := 6, day := 1}}]} == 1)

-- two priors within 10 years (P01): both within 10 years
#guard (unstrikablePriorCount {chargedOffenseDate := {year := 2020, month := 6, day := 1}, priors := [{kind := PriorKind.v23152, resultedInConviction := true, offenseDate := {year := 2015, month := 6, day := 1}}, {kind := PriorKind.v23153, resultedInConviction := true, offenseDate := {year := 2018, month := 3, day := 1}, courtId := 1}]} == 2)

-- prior 12 years earlier (P01): not within 10 years
#guard (unstrikablePriorCount {chargedOffenseDate := {year := 2020, month := 6, day := 1}, priors := [{kind := PriorKind.v23152, resultedInConviction := true, offenseDate := {year := 2008, month := 6, day := 1}}]} == 0)

-- prior not convicted (P01): must have resulted in conviction
#guard (unstrikablePriorCount {chargedOffenseDate := {year := 2020, month := 6, day := 1}, priors := [{kind := PriorKind.v23152, resultedInConviction := false, offenseDate := {year := 2015, month := 6, day := 1}}]} == 0)

-- other-kind prior (P01): not a listed offense
#guard (unstrikablePriorCount {chargedOffenseDate := {year := 2020, month := 6, day := 1}, priors := [{kind := PriorKind.other, resultedInConviction := true, offenseDate := {year := 2015, month := 6, day := 1}}]} == 0)

-- 23103 prior on 1982-01-01 (P01): on or after January 1, 1982, within 10 years
#guard (unstrikablePriorCount {chargedOffenseDate := {year := 1990, month := 6, day := 1}, priors := [{kind := PriorKind.v23103_as_23103_5, resultedInConviction := true, offenseDate := {year := 1982, month := 1, day := 1}}]} == 1)

-- 23103 prior on 1981-12-31 (P01): 23103 before 1982 does not count
#guard (unstrikablePriorCount {chargedOffenseDate := {year := 1990, month := 6, day := 1}, priors := [{kind := PriorKind.v23103_as_23103_5, resultedInConviction := true, offenseDate := {year := 1981, month := 12, day := 31}}]} == 0)

-- 23152 prior in 1981 counts (P01): 1982 date limit applies only to 23103
#guard (unstrikablePriorCount {chargedOffenseDate := {year := 1990, month := 6, day := 1}, priors := [{kind := PriorKind.v23152, resultedInConviction := true, offenseDate := {year := 1981, month := 12, day := 31}}]} == 1)

-- charge not DUI (P01): applies only to 23152/23153 charges
#guard (unstrikablePriorCount {chargesDUI := false, chargedOffenseDate := {year := 2020, month := 6, day := 1}, priors := [{kind := PriorKind.v23152, resultedInConviction := true, offenseDate := {year := 2015, month := 6, day := 1}}]} == 0)

-- notify one court (P04): one 23152 conviction within 10 years
#guard (courtsToNotifyCount {chargedOffenseDate := {year := 2020, month := 6, day := 1}, priors := [{kind := PriorKind.v23152, resultedInConviction := true, offenseDate := {year := 2015, month := 6, day := 1}, courtId := 7}]} == 1)

-- two convictions same court (P04): each court notified once
#guard (courtsToNotifyCount {chargedOffenseDate := {year := 2020, month := 6, day := 1}, priors := [{kind := PriorKind.v23152, resultedInConviction := true, offenseDate := {year := 2015, month := 6, day := 1}, courtId := 7}, {kind := PriorKind.v23153, resultedInConviction := true, offenseDate := {year := 2017, month := 6, day := 1}, courtId := 7}]} == 1)

-- two convictions different courts (P04): two distinct courts
#guard (courtsToNotifyCount {chargedOffenseDate := {year := 2020, month := 6, day := 1}, priors := [{kind := PriorKind.v23152, resultedInConviction := true, offenseDate := {year := 2015, month := 6, day := 1}, courtId := 7}, {kind := PriorKind.v23153, resultedInConviction := true, offenseDate := {year := 2017, month := 6, day := 1}, courtId := 8}]} == 2)

-- 23103 not notified (P04): (c) covers only 23152/23153 convictions
#guard (courtsToNotifyCount {chargedOffenseDate := {year := 1990, month := 6, day := 1}, priors := [{kind := PriorKind.v23103_as_23103_5, resultedInConviction := true, offenseDate := {year := 1985, month := 1, day := 1}, courtId := 3}]} == 0)

-- old conviction not notified (P04): not within 10 years
#guard (courtsToNotifyCount {chargedOffenseDate := {year := 2020, month := 6, day := 1}, priors := [{kind := PriorKind.v23152, resultedInConviction := true, offenseDate := {year := 2005, month := 6, day := 1}, courtId := 3}]} == 0)

-- no conviction not notified (P04): needs a conviction
#guard (courtsToNotifyCount {chargedOffenseDate := {year := 2020, month := 6, day := 1}, priors := [{kind := PriorKind.v23153, resultedInConviction := false, offenseDate := {year := 2015, month := 6, day := 1}, courtId := 3}]} == 0)

-- notify, charge not DUI (P04): charge must be 23152/23153
#guard (courtsToNotifyCount {chargesDUI := false, chargedOffenseDate := {year := 2020, month := 6, day := 1}, priors := [{kind := PriorKind.v23152, resultedInConviction := true, offenseDate := {year := 2015, month := 6, day := 1}, courtId := 3}]} == 0)

end CaliforniaLaw.VEH.S23622
