/-!
# Vehicle Code § 23550.5

Status: **passed**

## The law

Stats. 2014, Ch. 509, Sec. 1 (AB 2690, 2013-14 session). In force from 2015-01-01.

**P01** (a) A person is guilty of a public offense, punishable by imprisonment in the state prison or confinement in a county jail for not more than one year and by a fine of not less than three hundred ninety dollars ($390) nor more than one thousand dollars ($1,000) if that person is convicted of a violation of Section 23152 or 23153, and the offense occurred within 10 years of any of the following:

**P02** (1) A separate violation of Section 23152 that was punished as a felony under Section 23550 or this section, or both, or under former Section 23175 or former Section 23175.5,
or both.

**P03** (2) A
separate violation of Section 23153 that was punished as a felony.

**P04** (3) A separate violation of paragraph (1) of subdivision (c) of Section 192 of the Penal Code that was punished as a felony.

**P05** (b) Each person who, having previously been convicted of a violation of subdivision (a) of Section 191.5 of the Penal Code, a felony violation of subdivision (b) of Section 191.5, or a violation of subdivision (a) of Section 192.5 of the Penal Code, is subsequently convicted of a violation of Section 23152 or 23153 is guilty of a public offense punishable by imprisonment in the state prison or confinement in a county jail for not more than one year and by
a fine of not less than three hundred ninety dollars ($390) nor more than one thousand dollars ($1,000).

**P06** (c) The privilege to operate a motor vehicle of a person convicted of a violation that is punishable under subdivision (a) or (b) shall be revoked by the department pursuant to paragraph (7) of subdivision (a) of Section 13352, unless paragraph (6) of subdivision (a) of Section 13352 is also applicable, in which case the privilege shall be revoked under that provision.

**P07** The court shall require the person to surrender the driver’s license to the court in accordance with Section 13550.

**P08** (d) A person convicted of a violation of Section 23152 or 23153 that is punishable under this section
shall be designated as a habitual traffic offender for a period of three years, subsequent to the conviction.

**P09** The person shall be advised of this designation under subdivision (b) of Section 13350.
-/

/-!
## Choices made where the text is open

- "Within 10 years of" is read as: the earlier offense date is not after the current offense date and the current offense date is on or before the 10th anniversary of the earlier offense date.
- Header gap: (b) covers a "felony violation of subdivision (b) of Section 191.5" but a violation of 191.5(a) or 192.5(a) in any form. The Prior type has one kind for all three and no flag separating 191.5(b) from the others, so any convicted prior of that kind counts (punishedAsFelony is not checked).
- For (a)(1) to (a)(3), a prior counts only if punishedAsFelony is true; conviction is assumed from that.
- The (b) priors count at any time (no 10-year limit), as the text has none; the 191.5/192.5 kinds are not counted under (a).
- The imprisonment term (state prison or county jail up to one year) is not modelled; the header asks only about fines and designation.
- A qualifying felony prior exactly 10 years to the day before the current offense: whether "within 10 years" includes the anniversary is not settled.
- A pc191_5or192_5 prior with punishedAsFelony false: the kind lumps 191.5(a) (any) with 191.5(b) (felony only), so the result cannot be fixed from the facts.
- Whether (a) priors also need a conviction (the convicted flag) when they were "punished as a felony".
-/

/-!
## Points a checker marked as unclear or missing

- P01 - the code counts exactly 10 years to the day as 'within 10 years' (inclusive). That is a fair reading.
- P01 - withinTenYears is symmetric, so a separate felony-punished violation dated after the current offense also counts. Subdivision (a) says 'within 10 years of', not 'after', so this is a fair reading.
- P01 - a prior offense dated Feb 29 compares against a nonexistent Feb 29 ten years later. A current offense on Mar 1 of that year falls outside the window. This edge case is ambiguous.
- P02 - punishedAsFelony is one Bool. A 23152 prior punished as a felony under some statute other than 23550, 23550.5, former 23175 or former 23175.5 would not qualify under (a)(1), but the facts cannot express that. The field's doc comment limits its meaning accordingly.
- P05 - pc191_5or192_5 bundles 191.5(a), felony 191.5(b) and 192.5(a). The rule that a misdemeanor 191.5(b) does not count depends entirely on the user setting the kind correctly. The order of 'previously convicted' and 'subsequently convicted' is not checked against dates.
- P01/P06/P07 - the custody term (state prison, or county jail up to one year), license revocation and surrender of the license are not modelled.
-/

namespace CaliforniaLaw.VEH.S23550_5

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of earlier violation. -/
inductive PriorKind where
  /-- Violation of 23152 (P02). -/
  | v23152
  /-- Violation of 23153 (P03). -/
  | v23153
  /-- Violation of Penal Code 192(c)(1) (P04). -/
  | pc192c1
  /-- Penal Code 191.5(a), felony 191.5(b), or 192.5(a) (P05). -/
  | pc191_5or192_5
  deriving DecidableEq, Repr

/-- An earlier violation. -/
structure Prior where
  /-- Kind of violation. -/
  kind : PriorKind := PriorKind.v23152
  /-- Date of the earlier offense (P01). -/
  offenseDate : Date := {}
  /-- It was punished as a felony (P02-P04). For a 23152 prior, punished as a felony under 23550, 23550.5, former 23175 or 23175.5. -/
  punishedAsFelony : Bool := false
  /-- There was a prior conviction for it (P05). -/
  convicted : Bool := false
  deriving DecidableEq, Repr

/-- Facts for sentencing under VEH 23550.5. -/
structure Case where
  /-- Current conviction is of Section 23152 or 23153 (P01, P05). -/
  convictedOf23152or23153 : Bool := false
  /-- Date of the current offense (P01). -/
  offenseDate : Date := {}
  /-- Earlier violations (P01-P05). -/
  priors : List Prior := []
  deriving DecidableEq, Repr

/-- a is on or before b. -/
def dateLe (a b : Date) : Bool :=
  Nat.blt a.year b.year
    || (a.year == b.year && (Nat.blt a.month b.month || (a.month == b.month && Nat.ble a.day b.day)))

/- (a) "the offense occurred within 10 years of any of the following: ... A separate violation". Subdivision (a) does
   not say the separate violation must come first (unlike (b), "previously ... subsequently"), so the two dates
   may fall on either side: each is no later than the same calendar day ten years after the other
   (exactly ten years is still within). -/
def withinTenYears (prior cur : Date) : Bool :=
  dateLe cur { year := prior.year + 10, month := prior.month, day := prior.day }
    && dateLe prior { year := cur.year + 10, month := cur.month, day := cur.day }

/- (a)(1)-(4): "A separate violation of Section 23152 [or 23153, or Penal Code 192(c)(1)] that was punished as a felony". -/
def qualifiesUnderA (cur : Date) (p : Prior) : Bool :=
  (p.kind == PriorKind.v23152 || p.kind == PriorKind.v23153 || p.kind == PriorKind.pc192c1)
    && p.punishedAsFelony && withinTenYears p.offenseDate cur

/- (b) "having previously been convicted of a violation of subdivision (a) of Section 191.5 ..., a felony violation
   of subdivision (b) of Section 191.5, or ... 192.5": no time limit. -/
def qualifiesUnderB (p : Prior) : Bool :=
  p.kind == PriorKind.pc191_5or192_5 && p.convicted

/-- Whether the person is punishable under (a) or (b): a conviction plus a qualifying prior within 10 years (for (a)) or a (b) prior (any time). -/
/- (a) "convicted of a violation of Section 23152 or 23153, and the offense occurred within 10 years of any of the following"
   (b) "Each person who, having previously been convicted ..., is subsequently convicted of a violation of Section 23152 or 23153" -/
def isPunishableHere (c : Case) : Bool :=
  c.convictedOf23152or23153
    && (c.priors.any (qualifiesUnderA c.offenseDate) || c.priors.any qualifiesUnderB)

/-- Minimum fine in cents (39000) if punishable under this section, else 0. -/
/- "a fine of not less than three hundred ninety dollars ($390)" -/
def minFineCents (c : Case) : Nat :=
  if isPunishableHere c then 39000 else 0

/-- Maximum fine in cents (100000) if punishable under this section, else 0. -/
/- "nor more than one thousand dollars ($1,000)" -/
def maxFineCents (c : Case) : Nat :=
  if isPunishableHere c then 100000 else 0

/-- Years of habitual traffic offender designation after conviction (3) if punishable under this section, else 0. -/
/- (d) "shall be designated as a habitual traffic offender for a period of three years, subsequent to the conviction." -/
def habitualOffenderYears (c : Case) : Nat :=
  if isPunishableHere c then 3 else 0

/-- Helper for tests: a current case with one prior. -/
def caseWith (p : Prior) : Case :=
  { convictedOf23152or23153 := true, offenseDate := { year := 2020, month := 6, day := 1 }, priors := [p] }

#guard isPunishableHere (caseWith { kind := PriorKind.v23152, offenseDate := { year := 2010, month := 6, day := 1 }, punishedAsFelony := true })
#guard !isPunishableHere (caseWith { kind := PriorKind.v23152, offenseDate := { year := 2010, month := 5, day := 31 }, punishedAsFelony := true })
#guard isPunishableHere (caseWith { kind := PriorKind.v23152, offenseDate := { year := 2010, month := 6, day := 2 }, punishedAsFelony := true })
#guard !isPunishableHere (caseWith { kind := PriorKind.v23152, offenseDate := { year := 2015, month := 1, day := 1 }, punishedAsFelony := false })
#guard isPunishableHere (caseWith { kind := PriorKind.v23153, offenseDate := { year := 2015, month := 1, day := 1 }, punishedAsFelony := true })
#guard isPunishableHere (caseWith { kind := PriorKind.pc192c1, offenseDate := { year := 2015, month := 1, day := 1 }, punishedAsFelony := true })
#guard isPunishableHere (caseWith { kind := PriorKind.pc191_5or192_5, offenseDate := { year := 1990, month := 1, day := 1 }, convicted := true })
#guard !isPunishableHere (caseWith { kind := PriorKind.pc191_5or192_5, offenseDate := { year := 1990, month := 1, day := 1 }, convicted := false })
#guard isPunishableHere { convictedOf23152or23153 := true, offenseDate := { year := 2020, month := 1, day := 1 }, priors := [{ kind := PriorKind.v23153, offenseDate := { year := 2020, month := 6, day := 1 }, punishedAsFelony := true, convicted := true }] }
#guard !isPunishableHere { offenseDate := { year := 2020, month := 6, day := 1 }, priors := [{ kind := PriorKind.v23152, offenseDate := { year := 2019, month := 1, day := 1 }, punishedAsFelony := true }] }
#guard !isPunishableHere { convictedOf23152or23153 := true }
#guard minFineCents (caseWith { offenseDate := { year := 2019, month := 1, day := 1 }, punishedAsFelony := true }) == 39000
#guard maxFineCents (caseWith { offenseDate := { year := 2019, month := 1, day := 1 }, punishedAsFelony := true }) == 100000
#guard habitualOffenderYears (caseWith { offenseDate := { year := 2019, month := 1, day := 1 }, punishedAsFelony := true }) == 3
#guard habitualOffenderYears {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 23152 felony prior 5 years earlier (P01 P02): (a)(1)
#guard (isPunishableHere {convictedOf23152or23153 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.v23152, offenseDate := {year := 2015, month := 6, day := 15}, punishedAsFelony := true, convicted := true}]} == true)

-- 23152 felony prior - fines and designation (P01 P02 P08): $390-$1,000 fine, three years habitual offender
#guard (minFineCents {convictedOf23152or23153 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.v23152, offenseDate := {year := 2015, month := 6, day := 15}, punishedAsFelony := true, convicted := true}]} == 39000 && maxFineCents {convictedOf23152or23153 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.v23152, offenseDate := {year := 2015, month := 6, day := 15}, punishedAsFelony := true, convicted := true}]} == 100000 && habitualOffenderYears {convictedOf23152or23153 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.v23152, offenseDate := {year := 2015, month := 6, day := 15}, punishedAsFelony := true, convicted := true}]} == 3)

-- 23152 prior not a felony (P01 P02): (a)(1) requires felony punishment
#guard (isPunishableHere {convictedOf23152or23153 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.v23152, offenseDate := {year := 2015, month := 6, day := 15}, punishedAsFelony := false, convicted := true}]} == false)

-- 23153 felony prior (P01 P03): (a)(2)
#guard (isPunishableHere {convictedOf23152or23153 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.v23153, offenseDate := {year := 2016, month := 1, day := 1}, punishedAsFelony := true, convicted := true}]} == true)

-- 23153 prior not a felony (P01 P03): (a)(2) requires felony
#guard (isPunishableHere {convictedOf23152or23153 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.v23153, offenseDate := {year := 2016, month := 1, day := 1}, punishedAsFelony := false, convicted := true}]} == false)

-- PC 192(c)(1) felony prior (P01 P04): (a)(3)
#guard (isPunishableHere {convictedOf23152or23153 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.pc192c1, offenseDate := {year := 2017, month := 1, day := 1}, punishedAsFelony := true, convicted := true}]} == true)

-- PC 192(c)(1) prior not a felony (P01 P04): (a)(3) requires felony
#guard (isPunishableHere {convictedOf23152or23153 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.pc192c1, offenseDate := {year := 2017, month := 1, day := 1}, punishedAsFelony := false, convicted := true}]} == false)

-- 23152 felony prior 11 years earlier (P01 P02): outside 10 years
#guard (isPunishableHere {convictedOf23152or23153 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.v23152, offenseDate := {year := 2009, month := 6, day := 15}, punishedAsFelony := true, convicted := true}]} == false)

-- felony prior 10 years less one day earlier (P01 P02): within 10 years
#guard (isPunishableHere {convictedOf23152or23153 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.v23152, offenseDate := {year := 2010, month := 6, day := 16}, punishedAsFelony := true, convicted := true}]} == true)

-- felony prior 10 years plus one day earlier (P01 P02): more than 10 years
#guard (isPunishableHere {convictedOf23152or23153 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.v23152, offenseDate := {year := 2010, month := 6, day := 14}, punishedAsFelony := true, convicted := true}]} == false && habitualOffenderYears {convictedOf23152or23153 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.v23152, offenseDate := {year := 2010, month := 6, day := 14}, punishedAsFelony := true, convicted := true}]} == 0)

-- PC 191.5/192.5 conviction 20 years earlier (P05): (b) has no 10-year limit
#guard (isPunishableHere {convictedOf23152or23153 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.pc191_5or192_5, offenseDate := {year := 2000, month := 1, day := 1}, punishedAsFelony := true, convicted := true}]} == true && minFineCents {convictedOf23152or23153 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.pc191_5or192_5, offenseDate := {year := 2000, month := 1, day := 1}, punishedAsFelony := true, convicted := true}]} == 39000)

-- PC 191.5/192.5 prior not convicted (P05): (b) requires a previous conviction
#guard (isPunishableHere {convictedOf23152or23153 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.pc191_5or192_5, offenseDate := {year := 2015, month := 1, day := 1}, punishedAsFelony := true, convicted := false}]} == false)

-- no current 23152/23153 conviction (P01 P05): requires current conviction
#guard (isPunishableHere {convictedOf23152or23153 := false, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.v23152, offenseDate := {year := 2015, month := 6, day := 15}, punishedAsFelony := true, convicted := true}, {kind := PriorKind.pc191_5or192_5, offenseDate := {year := 2015, month := 1, day := 1}, punishedAsFelony := true, convicted := true}]} == false)

-- no priors (P01 P05): nothing qualifies
#guard (isPunishableHere {convictedOf23152or23153 := true, offenseDate := {year := 2020, month := 6, day := 15}} == false && minFineCents {convictedOf23152or23153 := true, offenseDate := {year := 2020, month := 6, day := 15}} == 0 && maxFineCents {convictedOf23152or23153 := true, offenseDate := {year := 2020, month := 6, day := 15}} == 0)

-- old felony prior plus recent non-felony prior (P01 P02 P03): neither prior qualifies: one too old, one not felony
#guard (isPunishableHere {convictedOf23152or23153 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.v23152, offenseDate := {year := 2005, month := 6, day := 15}, punishedAsFelony := true, convicted := true}, {kind := PriorKind.v23153, offenseDate := {year := 2018, month := 6, day := 15}, punishedAsFelony := false, convicted := true}]} == false)

-- old non-qualifying plus recent felony 23153 (P01 P03): one qualifying prior suffices
#guard (habitualOffenderYears {convictedOf23152or23153 := true, offenseDate := {year := 2020, month := 6, day := 15}, priors := [{kind := PriorKind.v23152, offenseDate := {year := 2005, month := 6, day := 15}, punishedAsFelony := true, convicted := true}, {kind := PriorKind.v23153, offenseDate := {year := 2018, month := 6, day := 15}, punishedAsFelony := true, convicted := true}]} == 3)

-- audit 1 case 0 (whole section): Subdivision (a) only requires the current offense to fall within 10 years of a separate violation that was punished as a felony. It does not say the separate violation must come first, while (b) does use 'previously ... subsequently'. Here the felony-punished 23153 violation is five months away and the person stands convicted of 23152/23153, so the person is punishable under this section.
#guard (isPunishableHere { convictedOf23152or23153 := true, offenseDate := ⟨2020, 1, 1⟩, priors := [{ kind := PriorKind.v23153, offenseDate := ⟨2020, 6, 1⟩, punishedAsFelony := true, convicted := true }] } == true)

end CaliforniaLaw.VEH.S23550_5
