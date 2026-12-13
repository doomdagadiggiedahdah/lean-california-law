/-!
# Vehicle Code § 23546

Status: **passed**

## The law

Stats. 2004, Ch. 550, Sec. 14 (SB 1694, 2003-04 session). In force from 2005-01-01.

**P01** (a) If a person is convicted of a violation of Section 23152 and the offense occurred within 10 years of two separate violations of Section 23103, as specified in Section 23103.5, 23152, or 23153, or any combination thereof, that resulted in convictions, that person shall be punished by imprisonment in the county jail for not less than 120 days nor more than one year and by a fine of not less than three hundred ninety dollars ($390) nor more than one thousand dollars ($1,000).

**P02** The person’s privilege to operate a motor vehicle shall be
revoked by the Department of Motor Vehicles as required in paragraph (5) of subdivision (a) of Section 13352.

**P03** The court shall require the person to surrender his or her driver’s license to the court in accordance with Section 13550.

**P04** (b) A person convicted of a violation of Section 23152 punishable under this section shall be designated as a habitual traffic offender for a period of three years, subsequent to the conviction.

**P05** The person shall be advised of this designation pursuant to subdivision (b) of Section 13350.
-/

/-!
## Choices made where the text is open

- "two separate violations": I read this as at least two qualifying priors. If three or more priors are meant to fall under a different section, this must change.
- "within 10 years of": I count only priors on or before the offense date, and exactly ten years later (same month and day) still counts. Should later violations count, and is the day-of boundary inclusive?
- The mention of Section 23103 "as specified in Section 23103.5" is taken as the header does (kind s23103Specified); the header's prior kinds also list 23152 and 23153 as counting.
- Whether a prior violation is a "separate" violation (for example, the same incident charged twice) is left to the caller.
- Fines exclude penalty assessments; DMV revocation, licence surrender and habitual-offender designation (P02-P05) are not modelled because the header has no outputs for them.
- A prior on exactly the same calendar date 10 years before the offense: unclear whether that is "within 10 years".
- Three or more qualifying priors within 10 years: unclear whether "two separate violations" means at least two or exactly two.
- Priors dated after the current offense: unclear whether they count as "within 10 years".
-/

/-!
## Points a checker marked as unclear or missing

- 'within 10 years of two separate violations' could be read symmetrically, so that a prior violation occurring after the current offense but already convicted would count. The code only counts priors dated on or before the offense. That fits 'prior' convictions and is a fair reading.
- one year is encoded as 365 days. In a leap-year span, 'one year' may be 366 days.
- the 10-year limit is computed by adding 10 to the year. For a prior dated Feb 29, the boundary falls on an invalid date (Feb 29 of a non-leap year), so Mar 1 is treated as outside. The law does not settle this.
- 'two separate violations' is read as at least two. Two priors on the same date count as separate. Prior has no field for whether violations were truly separate incidents.
- P02 (DMV revocation), P03 (licence surrender), P04 (3-year habitual traffic offender designation) and P05 (advisement) are not modeled. No function answers whether they apply or how long the designation lasts.
-/

namespace CaliforniaLaw.VEH.S23546

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2000
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Which kind of prior violation (P01). -/
inductive PriorKind where
  /-- A violation of Section 23103 as specified in Section 23103.5. -/
  | s23103Specified
  /-- A violation of Section 23152. -/
  | s23152
  /-- A violation of Section 23153. -/
  | s23153
  /-- Any other offense; does not count. -/
  | other
  deriving DecidableEq, Repr

/-- One prior violation (P01). -/
structure Prior where
  /-- Kind of violation. -/
  kind : PriorKind := PriorKind.other
  /-- Date of that prior violation. -/
  date : Date := {}
  /-- The prior violation resulted in a conviction. -/
  resultedInConviction : Bool := false
  deriving DecidableEq, Repr

/-- The current case (P01). -/
structure Case where
  /-- The person is convicted of violating Section 23152 (P01). -/
  convicted23152 : Bool := false
  /-- Date the current offense occurred (P01). -/
  offenseDate : Date := {}
  /-- Prior violations, each counted as a separate item (P01). -/
  priors : List Prior := []
  deriving DecidableEq, Repr

/-- a is on or before b. -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year) ||
  (a.year == b.year &&
    (decide (a.month < b.month) || (a.month == b.month && decide (a.day ≤ b.day))))

/-- Whether a prior is of a kind that counts. -/
def countingKind (k : PriorKind) : Bool :=
  match k with
  | PriorKind.other => false
  | _ => true

/-- A prior counts if it is of a listed kind, resulted in conviction, is not after the offense, and the
    offense is within 10 years of it (exactly ten years later still counts). -/
def qualifies (offense : Date) (p : Prior) : Bool :=
  countingKind p.kind && p.resultedInConviction && dateLe p.date offense &&
  dateLe offense { p.date with year := p.date.year + 10 }

/-- Number of qualifying priors. -/
def qualifyingCount (c : Case) : Nat :=
  c.priors.countP (qualifies c.offenseDate)

/-- Section applies: conviction under 23152 and two separate qualifying priors (read as at least two). -/
def applies (c : Case) : Bool :=
  c.convicted23152 && decide (2 ≤ qualifyingCount c)

/-- Minimum county jail time, in days, under (a); 0 if this section does not apply (P01). -/
/- "If a person is convicted of a violation of Section 23152 and the offense occurred within 10 years of two separate violations of Section 23103, as specified in Section 23103.5, 23152, or 23153, or any combination thereof, that resulted in convictions, that person shall be punished by imprisonment in the county jail for not less than 120 days nor more than one year" -/
def minJailDays (c : Case) : Nat := if applies c then 120 else 0

/-- Maximum county jail time, in days (one year = 365), under (a); 0 if this section does not
    apply (P01). -/
/- "nor more than one year" -/
def maxJailDays (c : Case) : Nat := if applies c then 365 else 0

/-- Minimum fine in cents under (a); 0 if this section does not apply (P01). Does not cover
    penalty assessments. -/
/- "a fine of not less than three hundred ninety dollars ($390)" -/
def minFineCents (c : Case) : Nat := if applies c then 39000 else 0

/-- Maximum fine in cents under (a); 0 if this section does not apply (P01). -/
/- "nor more than one thousand dollars ($1,000)" -/
def maxFineCents (c : Case) : Nat := if applies c then 100000 else 0

def pr (y m d : Nat) : Prior :=
  { kind := PriorKind.s23152, date := { year := y, month := m, day := d }, resultedInConviction := true }

def off2020 : Date := { year := 2020, month := 1, day := 1 }

#guard minJailDays { convicted23152 := true, offenseDate := off2020, priors := [pr 2010 1 1, pr 2015 6 1] } = 120
#guard maxJailDays { convicted23152 := true, offenseDate := off2020, priors := [pr 2010 1 1, pr 2015 6 1] } = 365
#guard minFineCents { convicted23152 := true, offenseDate := off2020, priors := [pr 2010 1 1, pr 2015 6 1] } = 39000
#guard maxFineCents { convicted23152 := true, offenseDate := off2020, priors := [pr 2010 1 1, pr 2015 6 1] } = 100000
-- exactly ten years: counts
#guard applies { convicted23152 := true, offenseDate := off2020, priors := [pr 2010 1 1, pr 2012 1 1] }
-- one day over ten years: does not count
#guard !applies { convicted23152 := true, offenseDate := { year := 2020, month := 1, day := 2 }, priors := [pr 2010 1 1, pr 2012 1 1] }
-- one prior only
#guard !applies { convicted23152 := true, offenseDate := off2020, priors := [pr 2015 1 1] }
#guard minJailDays { convicted23152 := true, offenseDate := off2020, priors := [pr 2015 1 1] } = 0
-- not convicted
#guard maxJailDays { convicted23152 := false, offenseDate := off2020, priors := [pr 2010 1 1, pr 2015 6 1] } = 0
-- prior without conviction
#guard !applies { convicted23152 := true, offenseDate := off2020, priors := [pr 2015 1 1, { pr 2016 1 1 with resultedInConviction := false }] }
-- other kind does not count
#guard !applies { convicted23152 := true, offenseDate := off2020, priors := [pr 2015 1 1, { pr 2016 1 1 with kind := PriorKind.other }] }
-- 23153 and 23103.5 count
#guard applies { convicted23152 := true, offenseDate := off2020, priors := [{ pr 2015 1 1 with kind := PriorKind.s23153 }, { pr 2016 1 1 with kind := PriorKind.s23103Specified }] }
-- prior after offense does not count
#guard !applies { convicted23152 := true, offenseDate := off2020, priors := [pr 2015 1 1, pr 2021 1 1] }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- two prior 23152 convictions, min jail (P01): not less than 120 days
#guard (minJailDays {convicted23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.s23152, date := {year := 2015, month := 1, day := 1}, resultedInConviction := true}, {kind := PriorKind.s23152, date := {year := 2018, month := 3, day := 10}, resultedInConviction := true}]} == 120)

-- two prior 23152 convictions, max jail (P01): not more than one year
#guard (maxJailDays {convicted23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.s23152, date := {year := 2015, month := 1, day := 1}, resultedInConviction := true}, {kind := PriorKind.s23152, date := {year := 2018, month := 3, day := 10}, resultedInConviction := true}]} == 365)

-- two prior 23152 convictions, min fine (P01): $390
#guard (minFineCents {convicted23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.s23152, date := {year := 2015, month := 1, day := 1}, resultedInConviction := true}, {kind := PriorKind.s23152, date := {year := 2018, month := 3, day := 10}, resultedInConviction := true}]} == 39000)

-- two prior 23152 convictions, max fine (P01): $1,000
#guard (maxFineCents {convicted23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.s23152, date := {year := 2015, month := 1, day := 1}, resultedInConviction := true}, {kind := PriorKind.s23152, date := {year := 2018, month := 3, day := 10}, resultedInConviction := true}]} == 100000)

-- combination 23103.5 and 23153 (P01): any combination thereof
#guard (minJailDays {convicted23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.s23103Specified, date := {year := 2016, month := 2, day := 2}, resultedInConviction := true}, {kind := PriorKind.s23153, date := {year := 2019, month := 7, day := 4}, resultedInConviction := true}]} == 120)

-- combination 23103.5 and 23152 max fine (P01): any combination thereof
#guard (maxFineCents {convicted23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.s23103Specified, date := {year := 2016, month := 2, day := 2}, resultedInConviction := true}, {kind := PriorKind.s23152, date := {year := 2019, month := 7, day := 4}, resultedInConviction := true}]} == 100000)

-- no priors (P01): requires two prior violations
#guard (minJailDays {convicted23152 := true, offenseDate := {year := 2020, month := 6, day := 15}} == 0)

-- only one prior (P01): one prior is not two
#guard (maxJailDays {convicted23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.s23152, date := {year := 2015, month := 1, day := 1}, resultedInConviction := true}]} == 0)

-- one prior not a conviction (P01): violations must have resulted in convictions
#guard (minFineCents {convicted23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.s23152, date := {year := 2015, month := 1, day := 1}, resultedInConviction := true}, {kind := PriorKind.s23152, date := {year := 2018, month := 3, day := 10}, resultedInConviction := false}]} == 0)

-- one prior other kind (P01): other offense does not count
#guard (minJailDays {convicted23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.s23152, date := {year := 2015, month := 1, day := 1}, resultedInConviction := true}, {kind := PriorKind.other, date := {year := 2018, month := 3, day := 10}, resultedInConviction := true}]} == 0)

-- not convicted of 23152 (P01): current conviction must be 23152
#guard (maxFineCents {convicted23152 := false, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.s23152, date := {year := 2015, month := 1, day := 1}, resultedInConviction := true}, {kind := PriorKind.s23152, date := {year := 2018, month := 3, day := 10}, resultedInConviction := true}]} == 0)

-- prior one day more than 10 years before (P01): prior more than 10 years before offense; only one within
#guard (minJailDays {convicted23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.s23152, date := {year := 2010, month := 6, day := 14}, resultedInConviction := true}, {kind := PriorKind.s23152, date := {year := 2018, month := 3, day := 10}, resultedInConviction := true}]} == 0)

-- prior one day less than 10 years before (P01): both priors within 10 years
#guard (minJailDays {convicted23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.s23152, date := {year := 2010, month := 6, day := 16}, resultedInConviction := true}, {kind := PriorKind.s23152, date := {year := 2018, month := 3, day := 10}, resultedInConviction := true}]} == 120)

-- prior many years outside window (P01): 15 years earlier is outside 10 years
#guard (maxJailDays {convicted23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.s23153, date := {year := 2005, month := 1, day := 1}, resultedInConviction := true}, {kind := PriorKind.s23152, date := {year := 2018, month := 3, day := 10}, resultedInConviction := true}]} == 0)

-- outside-window prior plus two inside (P01): exactly two counting priors within 10 years (2018 23152, 2014 23103.5)
#guard (maxFineCents {convicted23152 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.s23153, date := {year := 2005, month := 1, day := 1}, resultedInConviction := true}, {kind := PriorKind.s23152, date := {year := 2018, month := 3, day := 10}, resultedInConviction := true}, {kind := PriorKind.other, date := {year := 2019, month := 1, day := 1}, resultedInConviction := true}, {kind := PriorKind.s23103Specified, date := {year := 2014, month := 1, day := 1}, resultedInConviction := true}]} == 100000)

end CaliforniaLaw.VEH.S23546
