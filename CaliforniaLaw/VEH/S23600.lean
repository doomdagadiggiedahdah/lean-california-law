/-!
# Vehicle Code § 23600

Status: **passed**

## The law

Stats. 1999, Ch. 22, Sec. 40.6 (SB 24, 1999-00 session). In force from 1999-07-01.

**P01** (a) If any person is convicted of a violation of Section 23152 or 23153, the court shall not stay or suspend pronouncement of sentencing, and shall pronounce sentence in conjunction with the conviction in a reasonable time, including time for receipt of any presentence investigation report ordered pursuant to Section 23655.

**P02** (b) If any person is convicted of a violation of Section 23152 or 23153 and is granted probation, the terms and conditions of
probation shall include, but not be limited to, the following:

**P03** (1) Notwithstanding Section 1203a of the Penal Code, a period of probation not less than three nor more than five years; provided, however, that if the maximum sentence provided for the offense may exceed five years in the state prison, the period during which the sentence may be suspended and terms of probation enforced may be for a longer period than three years but may not exceed the maximum time for which sentence of imprisonment may be pronounced.

**P04** (2) A requirement that the person shall not drive a vehicle with any measurable amount of alcohol in his or her blood.

**P05** (3) A requirement that the person, if arrested for a violation of Section 23152 or 23153, shall not refuse to submit to a chemical test of his or her blood, breath, or urine, pursuant to
Section 23612, for the purpose of determining the alcoholic content of his or her blood.

**P06** (4) A requirement that the person shall not commit any criminal offense.

**P07** (c) The court shall not absolve a person who is convicted of a violation of Section 23152 or 23153 from the obligation of spending the minimum time in confinement, if any, or of paying the minimum fine imposed by law.

**P08** (d) In addition to any other provision of law, if any person violates paragraph (2) or (3) of subdivision (b) and the person had a blood alcohol concentration of over 0.04 percent as determined by a chemical test, the court shall revoke or terminate the person’s probation as provided by Section 23602, regardless of any other proceeding, and shall only grant a new term of probation of not more than five years on the added condition that the
person be confined in the county jail for not less than 48 hours for each of these violations of probation, except in unusual cases where the interests of justice would best be served if this additional condition were not imposed.
-/

/-!
## Choices made where the text is open

- Longer probation term (P03): read as capped at the prison maximum only when that maximum is over 60 months; otherwise 60 months. The text says "longer period than three years", read here as allowed up to that maximum.
- P08: "over 0.04 percent" read as strictly more than 0.04 (41 thousandths or above). A refusal (b)(3) counts only if a chemical test result over 0.04 exists; confirm that is meant.
- P08: whether a case is "unusual" where justice is better served is the court's call; it is taken as a given fact. The exception is read as removing the whole added jail condition, not just for one violation.
- P08: the 48 hours is counted per qualifying violation and summed; confirm no cap on total.
- P03: "Notwithstanding Section 1203a" is not modelled.
- Whether, once one (b)(2)/(b)(3) violation with BAC over 0.04 triggers (d), other (b)(2)/(b)(3) violations at or under 0.04 or with no test also count as "each of these violations" for 48 hours.
- Whether the proviso for offenses with a maximum sentence over five years changes the three-year minimum probation term.
-/

/-!
## Points a checker marked as unclear or missing

- maxProbationMonths takes the full prison maximum as the cap when it exceeds 60 months, and uses 'exceed five years' as > 60 months. That is a fair reading of P03.
- BAC is stored in whole thousandths of a percent. A test result such as 0.0405% cannot be expressed, but it is 'over 0.04 percent'.
- P01 (no stay of sentencing), P04-P06 as conditions, P07 (minimum confinement and fine), the mandatory revocation itself, and the 5-year cap on the new term under P08 are not modeled.
-/

namespace CaliforniaLaw.VEH.S23600

/-- Which probation condition (P04-P06) a probationer violated. -/
inductive ViolationKind where
  /-- Violated (b)(2): drove with any measurable alcohol in blood (P04). -/
  | droveWithAlcohol
  /-- Violated (b)(3): refused a chemical test under Section 23612 (P05). -/
  | refusedChemicalTest
  /-- Violated (b)(4) or any other condition (P06). -/
  | other
  deriving DecidableEq, Repr

/-- One violation of probation (P08). -/
structure Violation where
  /-- Which condition was violated. -/
  kind : ViolationKind := ViolationKind.other
  /-- Blood alcohol concentration from a chemical test, in thousandths of a percent
      (0.04 percent = 40); `none` if no chemical test result exists (P08). -/
  bacThousandthsPercent : Option Nat := none
  deriving DecidableEq, Repr

/-- A person convicted of Section 23152 or 23153 and granted probation (P02). -/
structure Case where
  /-- Maximum prison sentence the offense carries, in months (P03). Use 0 if no state prison term. -/
  maxStatePrisonMonths : Nat := 0
  /-- Violations of probation by this person that the court is dealing with (P08). -/
  violations : List Violation := []
  /-- The court finds this is an unusual case where the interests of justice are best served
      by not imposing the added jail condition (P08). -/
  unusualCaseInterestsOfJustice : Bool := false
  deriving DecidableEq, Repr

/-- A violation of (b)(2) or (b)(3) with a chemical-test BAC over 0.04 percent (P08). -/
def qualifyingViolation (v : Violation) : Bool :=
  (v.kind == ViolationKind.droveWithAlcohol || v.kind == ViolationKind.refusedChemicalTest) &&
  (match v.bacThousandthsPercent with
   | some b => decide (b > 40)
   | none => false)

/-- Shortest allowed probation term, in months (P03). Does not cover other conditions. -/
-- "a period of probation not less than three nor more than five years"
def minProbationMonths (c : Case) : Nat :=
  36

/-- Longest allowed probation term, in months (P03), including the longer-sentence
    alternative. Does not cover other probation limits. -/
-- "... provided, however, that if the maximum sentence provided for the offense may
-- exceed five years in the state prison, the period ... may be for a longer period than
-- three years but may not exceed the maximum time for which sentence of imprisonment
-- may be pronounced."
-- Reading: if the prison maximum exceeds 60 months, the cap is that maximum; else 60.
def maxProbationMonths (c : Case) : Nat :=
  if c.maxStatePrisonMonths > 60 then c.maxStatePrisonMonths else 60

/-- Minimum total hours of county jail that must be imposed as an added condition of a new
    probation term after revoking probation under (d), counting 48 hours per qualifying
    violation (violation of (b)(2) or (b)(3) with BAC over 0.04 percent); 0 if the
    exception for unusual cases applies. Does not cover other sentencing. -/
-- "if any person violates paragraph (2) or (3) of subdivision (b) and the person had a
-- blood alcohol concentration of over 0.04 percent as determined by a chemical test,
-- the court shall revoke or terminate the person's probation ... and shall only grant
-- a new term of probation of not more than five years on the added condition that the
-- person be confined in the county jail for not less than 48 hours for each of these
-- violations of probation, except in unusual cases where the interests of justice would
-- best be served if this additional condition were not imposed."
-- Reading: the "unusual cases" exception removes the whole added condition.
def minAddedJailHours (c : Case) : Nat :=
  if c.unusualCaseInterestsOfJustice then 0
  else 48 * (c.violations.filter qualifyingViolation).length

#guard minProbationMonths {} = 36
#guard maxProbationMonths { maxStatePrisonMonths := 0 } = 60
#guard maxProbationMonths { maxStatePrisonMonths := 60 } = 60
#guard maxProbationMonths { maxStatePrisonMonths := 61 } = 61
#guard maxProbationMonths { maxStatePrisonMonths := 96 } = 96
#guard maxProbationMonths { maxStatePrisonMonths := 59 } = 60
#guard minAddedJailHours { violations := [{ kind := ViolationKind.droveWithAlcohol, bacThousandthsPercent := some 41 }] } = 48
#guard minAddedJailHours { violations := [{ kind := ViolationKind.droveWithAlcohol, bacThousandthsPercent := some 40 }] } = 0
#guard minAddedJailHours { violations := [{ kind := ViolationKind.refusedChemicalTest, bacThousandthsPercent := none }] } = 0
#guard minAddedJailHours { violations := [{ kind := ViolationKind.droveWithAlcohol, bacThousandthsPercent := some 80 }, { kind := ViolationKind.refusedChemicalTest, bacThousandthsPercent := some 50 }] } = 96
#guard minAddedJailHours { unusualCaseInterestsOfJustice := true, violations := [{ kind := ViolationKind.droveWithAlcohol, bacThousandthsPercent := some 80 }] } = 0
#guard minAddedJailHours { violations := [{ kind := ViolationKind.other, bacThousandthsPercent := some 200 }] } = 0
#guard minAddedJailHours {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- minimum probation, no prison term (P03): not less than three years
#guard (minProbationMonths {maxStatePrisonMonths := 0} == 36)

-- minimum probation, long prison term (P03): proviso allows longer than three years, minimum unchanged
#guard (minProbationMonths {maxStatePrisonMonths := 120} == 36)

-- maximum probation, no prison (P03): not more than five years
#guard (maxProbationMonths {maxStatePrisonMonths := 0} == 60)

-- maximum probation, 48-month prison max (P03): prison max does not exceed five years
#guard (maxProbationMonths {maxStatePrisonMonths := 48} == 60)

-- maximum probation, prison max exactly 60 (P03): may not exceed five years is not met
#guard (maxProbationMonths {maxStatePrisonMonths := 60} == 60)

-- maximum probation, prison max 61 (P03): exceeds five years; up to maximum sentence
#guard (maxProbationMonths {maxStatePrisonMonths := 61} == 61)

-- maximum probation, prison max 120 (P03): up to maximum sentence
#guard (maxProbationMonths {maxStatePrisonMonths := 120} == 120)

-- no violations (P08): nothing
#guard (minAddedJailHours {violations := []} == 0)

-- drove with alcohol, BAC 0.041 (P04 P08): over 0.04 percent
#guard (minAddedJailHours {violations := [{kind := ViolationKind.droveWithAlcohol, bacThousandthsPercent := some 41}]} == 48)

-- drove with alcohol, BAC exactly 0.04 (P08): must be over 0.04
#guard (minAddedJailHours {violations := [{kind := ViolationKind.droveWithAlcohol, bacThousandthsPercent := some 40}]} == 0)

-- drove with alcohol, BAC 0.039 (P08): not over 0.04
#guard (minAddedJailHours {violations := [{kind := ViolationKind.droveWithAlcohol, bacThousandthsPercent := some 39}]} == 0)

-- drove with alcohol, no test result (P08): BAC must be determined by chemical test
#guard (minAddedJailHours {violations := [{kind := ViolationKind.droveWithAlcohol, bacThousandthsPercent := none}]} == 0)

-- refused chemical test, BAC 0.08 (P05 P08): violation of (b)(3) with BAC over 0.04
#guard (minAddedJailHours {violations := [{kind := ViolationKind.refusedChemicalTest, bacThousandthsPercent := some 80}]} == 48)

-- other violation with high BAC (P06 P08): only (b)(2) or (b)(3)
#guard (minAddedJailHours {violations := [{kind := ViolationKind.other, bacThousandthsPercent := some 100}]} == 0)

-- two qualifying plus an other (P08): 48 hours for each of the two
#guard (minAddedJailHours {violations := [{kind := ViolationKind.droveWithAlcohol, bacThousandthsPercent := some 90}, {kind := ViolationKind.other, bacThousandthsPercent := some 90}, {kind := ViolationKind.refusedChemicalTest, bacThousandthsPercent := some 50}]} == 96)

-- unusual case exception (P08): condition not imposed in unusual cases
#guard (minAddedJailHours {violations := [{kind := ViolationKind.droveWithAlcohol, bacThousandthsPercent := some 90}], unusualCaseInterestsOfJustice := true} == 0)

-- three qualifying (P08): 3 x 48
#guard (minAddedJailHours {violations := [{kind := ViolationKind.droveWithAlcohol, bacThousandthsPercent := some 41}, {kind := ViolationKind.droveWithAlcohol, bacThousandthsPercent := some 150}, {kind := ViolationKind.droveWithAlcohol, bacThousandthsPercent := some 60}]} == 144)

end CaliforniaLaw.VEH.S23600
