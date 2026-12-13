/-!
# Vehicle Code § 23560

Status: **passed**

## The law

Stats. 2004, Ch. 550, Sec. 16 (SB 1694, 2003-04 session). In force from 2005-01-01.

**P01** If a person is convicted of a violation of Section 23153 and the offense occurred within 10 years of a separate violation of Section 23103, as specified in Section 23103.5, 23152, or 23153 that resulted in a conviction, that person shall be punished by imprisonment in the state prison, or in a county jail for not less than 120 days nor more than one year, and by a fine of not less than three hundred ninety dollars ($390) nor more than five thousand dollars ($5,000).

**P02** The person’s privilege to operate a motor vehicle shall be revoked by the Department of Motor
Vehicles pursuant to paragraph (4) of subdivision (a) of Section 13352.

**P03** The court shall require the person to surrender the driver’s license to the court in accordance with Section 13550.
-/

/-!
## Choices made where the text is open

- "within 10 years of": I count exactly ten years (same month and day) as within, and require the prior to be on or before the offense date. Feb 29 priors are compared by plain day numbers. A person should confirm the counting rule (date of prior offense vs. conviction date).
- "imprisonment in the state prison, or in a county jail for not less than 120 days nor more than one year": the choice between prison and jail is left to the court; only the jail minimum is modelled.
- Whether the prior's "23103 as specified in 23103.5" is the only 23103 that counts - I follow the header (v23103Other does not count).
- The "and" between the prison/jail term and the fine: I treat both as mandatory.
- A prior dated exactly 10 years (same month and day) before the offense: whether "within 10 years" includes the anniversary date is not settled.
- A "prior" violation dated after the current offense: whether it counts as a separate violation within 10 years is not addressed.
-/

/-!
## Points a checker marked as unclear or missing

- the code requires the prior violation date to be on or before the current offense. P01's 'within 10 years of a separate violation' does not say which order they come in.
- nothing marks whether a listed prior is actually 'separate' from the current offense, so the same incident entered as a prior would count.
- the one-year county jail maximum, the state prison alternative, revocation (P02) and license surrender (P03) are not modeled.
-/

namespace CaliforniaLaw.VEH.S23560

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Which Vehicle Code violation a prior was (P01). -/
inductive PriorKind where
  /-- Section 23103, as specified in Section 23103.5. -/
  | v23103As23103_5
  /-- Section 23103 not as specified in 23103.5 (does not count). -/
  | v23103Other
  /-- Section 23152. -/
  | v23152
  /-- Section 23153. -/
  | v23153
  /-- Any other violation. -/
  | other
  deriving DecidableEq, Repr

/-- A separate earlier violation. -/
structure Prior where
  /-- Which violation it was (P01). -/
  kind : PriorKind := PriorKind.other
  /-- True if it resulted in a conviction (P01). -/
  convicted : Bool := false
  /-- Date of that earlier violation (P01). -/
  date : Date := {}
  deriving DecidableEq, Repr

/-- Facts about a person convicted under this section. -/
structure Case where
  /-- True if the person is convicted of violating Section 23153 (P01). -/
  convicted23153 : Bool := false
  /-- Date of the current offense (P01). -/
  offenseDate : Date := {}
  /-- All separate earlier violations (P01). -/
  priors : List Prior := []
  deriving DecidableEq, Repr

-- Helper: a is on or before b.
def dateLe (a b : Date) : Bool :=
  a.year < b.year
  || (a.year == b.year && (a.month < b.month || (a.month == b.month && a.day ≤ b.day)))

-- P01: "within 10 years of a separate violation of Section 23103, as specified in Section
-- 23103.5, 23152, or 23153 that resulted in a conviction"
-- Reading: the prior is on or before the offense date, and the offense is on or before the
-- 10th anniversary of the prior (exactly 10 years counts as within).
def priorQualifies (offense : Date) (p : Prior) : Bool :=
  (p.kind == PriorKind.v23103As23103_5 || p.kind == PriorKind.v23152 || p.kind == PriorKind.v23153)
  && p.convicted
  && dateLe p.date offense
  && dateLe offense { year := p.date.year + 10, month := p.date.month, day := p.date.day }

-- P01: "If a person is convicted of a violation of Section 23153 and the offense occurred within
-- 10 years of a separate violation ... that resulted in a conviction"
/-- True if this section's punishment applies: convicted of 23153 and the offense was within 10 years of a separate qualifying prior violation that resulted in conviction (P01). -/
def sectionApplies (c : Case) : Bool :=
  c.convicted23153 && c.priors.any (priorQualifies c.offenseDate)

-- P01: "a fine of not less than three hundred ninety dollars ($390)"
/-- Minimum fine in cents (39000) when the section applies, else 0 (P01). Does NOT cover penalty assessments. -/
def minFineCents (c : Case) : Nat := if sectionApplies c then 39000 else 0

-- P01: "nor more than five thousand dollars ($5,000)"
/-- Maximum fine in cents (500000) when the section applies, else 0 (P01). Does NOT cover penalty assessments. -/
def maxFineCents (c : Case) : Nat := if sectionApplies c then 500000 else 0

-- P01: "in a county jail for not less than 120 days nor more than one year"
/-- Minimum county jail days (120) if jail rather than state prison is chosen, when the section applies, else 0 (P01). The maximum jail term is one year; state prison is the alternative. -/
def minCountyJailDays (c : Case) : Nat := if sectionApplies c then 120 else 0

def testPrior (k : PriorKind) (conv : Bool) (y m d : Nat) : Prior :=
  { kind := k, convicted := conv, date := { year := y, month := m, day := d } }

def testCase (p : Prior) : Case :=
  { convicted23153 := true, offenseDate := { year := 2024, month := 6, day := 15 }, priors := [p] }

#guard sectionApplies (testCase (testPrior .v23152 true 2014 6 15))
#guard !sectionApplies (testCase (testPrior .v23152 true 2014 6 14))
#guard sectionApplies (testCase (testPrior .v23152 true 2014 6 16))
#guard sectionApplies (testCase (testPrior .v23153 true 2020 1 1))
#guard sectionApplies (testCase (testPrior .v23103As23103_5 true 2020 1 1))
#guard !sectionApplies (testCase (testPrior .v23103Other true 2020 1 1))
#guard !sectionApplies (testCase (testPrior .other true 2020 1 1))
#guard !sectionApplies (testCase (testPrior .v23152 false 2020 1 1))
#guard !sectionApplies (testCase (testPrior .v23152 true 2025 1 1))
#guard !sectionApplies { convicted23153 := false, priors := [testPrior .v23152 true 2020 1 1], offenseDate := { year := 2024, month := 6, day := 15 } }
#guard !sectionApplies { convicted23153 := true, offenseDate := { year := 2024, month := 6, day := 15 } }
#guard minFineCents (testCase (testPrior .v23152 true 2020 1 1)) == 39000
#guard maxFineCents (testCase (testPrior .v23152 true 2020 1 1)) == 500000
#guard minCountyJailDays (testCase (testPrior .v23152 true 2020 1 1)) == 120
#guard minFineCents (testCase (testPrior .v23152 true 2014 6 14)) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- prior 23152 five years earlier (P01): within 10 years of a 23152 conviction
#guard (sectionApplies {convicted23153 := true, offenseDate := {year := 2020, month := 3, day := 1}, priors := [{kind := PriorKind.v23152, convicted := true, date := {year := 2015, month := 3, day := 1}}]} == true)

-- prior 23153 (P01): 23153 is a listed prior
#guard (sectionApplies {convicted23153 := true, offenseDate := {year := 2020, month := 3, day := 1}, priors := [{kind := PriorKind.v23153, convicted := true, date := {year := 2015, month := 3, day := 1}}]} == true)

-- prior 23103 as specified in 23103.5 (P01): 23103 as specified in 23103.5 is listed
#guard (sectionApplies {convicted23153 := true, offenseDate := {year := 2020, month := 3, day := 1}, priors := [{kind := PriorKind.v23103As23103_5, convicted := true, date := {year := 2015, month := 3, day := 1}}]} == true)

-- prior 23103 not as in 23103.5 (P01): only 23103 as specified in 23103.5
#guard (sectionApplies {convicted23153 := true, offenseDate := {year := 2020, month := 3, day := 1}, priors := [{kind := PriorKind.v23103Other, convicted := true, date := {year := 2015, month := 3, day := 1}}]} == false)

-- prior other violation (P01): not a listed prior
#guard (sectionApplies {convicted23153 := true, offenseDate := {year := 2020, month := 3, day := 1}, priors := [{kind := PriorKind.other, convicted := true, date := {year := 2015, month := 3, day := 1}}]} == false)

-- prior not convicted (P01): prior must have resulted in a conviction
#guard (sectionApplies {convicted23153 := true, offenseDate := {year := 2020, month := 3, day := 1}, priors := [{kind := PriorKind.v23152, convicted := false, date := {year := 2015, month := 3, day := 1}}]} == false)

-- not convicted of 23153 (P01): requires a 23153 conviction
#guard (sectionApplies {convicted23153 := false, offenseDate := {year := 2020, month := 3, day := 1}, priors := [{kind := PriorKind.v23152, convicted := true, date := {year := 2015, month := 3, day := 1}}]} == false)

-- no priors (P01): no separate prior
#guard (sectionApplies {convicted23153 := true, offenseDate := {year := 2020, month := 3, day := 1}, priors := []} == false)

-- prior fifteen years earlier (P01): outside 10 years
#guard (sectionApplies {convicted23153 := true, offenseDate := {year := 2020, month := 1, day := 1}, priors := [{kind := PriorKind.v23152, convicted := true, date := {year := 2005, month := 1, day := 1}}]} == false)

-- prior one day short of ten years (P01): less than 10 years
#guard (sectionApplies {convicted23153 := true, offenseDate := {year := 2020, month := 3, day := 1}, priors := [{kind := PriorKind.v23152, convicted := true, date := {year := 2010, month := 3, day := 2}}]} == true)

-- prior a day-plus over ten years (P01): more than 10 years
#guard (sectionApplies {convicted23153 := true, offenseDate := {year := 2020, month := 3, day := 1}, priors := [{kind := PriorKind.v23152, convicted := true, date := {year := 2010, month := 2, day := 28}}]} == false)

-- old prior plus recent prior (P01): one qualifying prior within 10 years suffices
#guard (sectionApplies {convicted23153 := true, offenseDate := {year := 2020, month := 3, day := 1}, priors := [{kind := PriorKind.v23152, convicted := true, date := {year := 2001, month := 1, day := 1}}, {kind := PriorKind.v23153, convicted := true, date := {year := 2018, month := 6, day := 1}}]} == true)

-- min fine applies (P01): $390 minimum
#guard (minFineCents {convicted23153 := true, offenseDate := {year := 2020, month := 3, day := 1}, priors := [{kind := PriorKind.v23152, convicted := true, date := {year := 2015, month := 3, day := 1}}]} == 39000)

-- max fine applies (P01): $5,000 maximum
#guard (maxFineCents {convicted23153 := true, offenseDate := {year := 2020, month := 3, day := 1}, priors := [{kind := PriorKind.v23152, convicted := true, date := {year := 2015, month := 3, day := 1}}]} == 500000)

-- min jail applies (P01): not less than 120 days
#guard (minCountyJailDays {convicted23153 := true, offenseDate := {year := 2020, month := 3, day := 1}, priors := [{kind := PriorKind.v23152, convicted := true, date := {year := 2015, month := 3, day := 1}}]} == 120)

-- fines and jail zero when not applying (P01): section does not apply
#guard (minFineCents {convicted23153 := true, offenseDate := {year := 2020, month := 3, day := 1}, priors := []} == 0 && maxFineCents {convicted23153 := true, offenseDate := {year := 2020, month := 3, day := 1}, priors := []} == 0 && minCountyJailDays {convicted23153 := true, offenseDate := {year := 2020, month := 3, day := 1}, priors := []} == 0)

-- old prior only, jail zero (P01): prior outside 10 years
#guard (minCountyJailDays {convicted23153 := true, offenseDate := {year := 2020, month := 1, day := 1}, priors := [{kind := PriorKind.v23153, convicted := true, date := {year := 2005, month := 1, day := 1}}]} == 0)

end CaliforniaLaw.VEH.S23560
