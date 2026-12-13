/-!
# Penal Code § 487

Status: **passed**

## The law

Stats. 2024, Ch. 168, Sec. 2 (AB 2943, 2023-24 session). In force from 2025-01-01.

**P01** Grand theft is theft committed in any of the following cases:

**P02** (a) When the money, labor, real property, or personal property taken is of a value exceeding nine hundred fifty dollars ($950), except as provided in subdivision (b).

**P03** (b) Notwithstanding subdivision (a), grand theft is committed in any of the following cases:

**P04** (1) (A) When domestic fowls, avocados, olives, citrus or deciduous fruits, other fruits, vegetables, nuts, artichokes, or other farm crops are taken of a value exceeding two hundred fifty dollars ($250).

**P05** (B) For the purposes of establishing that the value
of domestic fowls, avocados, olives, citrus or deciduous fruits, other fruits, vegetables, nuts, artichokes, or other farm crops under this paragraph exceeds two hundred fifty dollars ($250), that value may be shown by the presentation of credible evidence which establishes that on the day of the theft domestic fowls, avocados, olives, citrus or deciduous fruits, other fruits, vegetables, nuts, artichokes, or other farm crops of the same variety and weight exceeded two hundred fifty dollars ($250) in wholesale value.

**P06** (2) When fish, shellfish, mollusks, crustaceans, kelp, algae, or other aquacultural products are taken from a commercial or research operation which is producing that product, of a value exceeding two hundred fifty dollars ($250).

**P07** (3) Where the money, labor, real property, or personal property is taken by a servant, agent, or employee from their principal or employer
and aggregates nine hundred fifty dollars ($950) or more in any 12 consecutive month period.

**P08** (c) When the property is taken from the person of another.

**P09** (d) When the property taken is any of the following:

**P10** (1) An automobile.
(2) A firearm.

**P11** (e) If the value of the money, labor, real property, or personal property taken exceeds nine hundred fifty dollars ($950) over the course of distinct but related acts, including acts committed against multiple victims or in counties other than the county of the current offense, the
value of the money, labor, real property, or personal property taken may properly be aggregated to charge a count of grand theft, if the acts are motivated by one intention, one general impulse, and one plan.

**P12** Evidence that distinct acts are motivated by one intention, one general impulse, and one plan may include, but is not limited to, evidence that the acts involve the same defendant or defendants, are substantially similar in nature, or occur within a 90-day period.
-/

/-!
## Choices made where the text is open

- P02 "except as provided in subdivision (b)": I read (b) as only adding lower-threshold cases, so any act over $950 is grand theft even if it is a farm or aquacultural item. Please confirm.
- P05 wholesale evidence: I treat the act as over $250 if its own value OR the wholesale value is over $250 (the text says value "may be shown" this way). Confirm it is an alternative and not a replacement.
- P07 12 consecutive month period: I read it as a window starting on the date of any act and ending the day before the same calendar date a year later. Confirm how a window starting on 29 February is counted.
- P07 acts from different employers are never combined, and an empty employer name is treated like any other name. Confirm.
- P07 only counts acts flagged takenByEmployeeFromEmployer; other acts are not added to the employee total.
- P11 aggregates ALL acts in the case once the finding is true, with no picking of a subset, and requires the total to exceed $950 (not equal). Confirm.
- P11 "properly be aggregated": I read this as permitting a grand theft count (true), not as leaving it to discretion.
- The list of facts has no flag that an act was in a different county or against a different victim; P11 says that does not matter, so I ignore it. Not missing, but noted.
- A farm product whose own value and wholesale-value evidence disagree (e.g. value $300 but wholesale evidence $200): P05 says value "may be shown" by wholesale evidence, but does not say which governs when they conflict.
- A single act by an employee from their employer of exactly $950: P07 says "aggregates $950 or more", but it is unclear whether one act alone "aggregates", while P02 needs more than $950.
- Two employee acts exactly 12 months apart (e.g. 2025-01-15 and 2026-01-15): whether both fall in "any 12 consecutive month period" depends on how the period's ends are counted.
- Farm or aquacultural acts aggregated under P11 with one plan: whether the $250 limit of (b) applies to the total, or only the $950 limit of (e).
- Employee acts from the same employer within 12 months where some acts are not by an employee: whether only the employee acts count toward the P07 total.
-/

/-!
## Points a checker marked as unclear or missing

- P11/P12: `oneIntentionImpulsePlan` is a single yes/no finding for ALL acts in the Case. The facts cannot say that only a subset of the acts share one plan. A subset that is related and over $950, mixed with unrelated acts, is only handled correctly if the caller passes just that subset. P12's evidence factors (same defendant, similarity, 90 days) are folded into the finding and are not computed, which fits P12's 'may include'.
- P11 also requires the acts to be 'distinct but related'. The model folds this into the same boolean and does not check it separately.
-/

namespace CaliforniaLaw.PEN.S487

/-- A calendar date (Gregorian). Used to decide whether acts fall in the same
12 consecutive month period (P07). -/
structure Date where
  /-- Four-digit year, e.g. 2025. -/
  year : Nat := 2025
  /-- Month number 1 to 12. -/
  month : Nat := 1
  /-- Day of month 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- One act of taking property (one alleged taking), by the defendant. -/
structure Act where
  /-- Date on which the property was taken (P07, P12). -/
  date : Date := {}
  /-- Value of the money, labor, real property, or personal property taken by this act,
  in cents (P02, P04, P06, P07, P11). $950 = 95000 cents. -/
  valueCents : Nat := 0
  /-- True if the property taken is domestic fowls, avocados, olives, citrus or deciduous
  fruits, other fruits, vegetables, nuts, artichokes, or other farm crops (P04). -/
  isFarmProduct : Bool := false
  /-- For a farm product (P05): wholesale value in cents, on the day of the theft, of
  farm products of the same variety and weight as those taken, shown by credible evidence.
  `none` if no such evidence was presented. Ignored when `isFarmProduct` is false. -/
  wholesaleValueCents : Option Nat := none
  /-- True if the property taken is fish, shellfish, mollusks, crustaceans, kelp, algae,
  or other aquacultural products (P06). -/
  isAquacultural : Bool := false
  /-- True if the aquacultural products were taken from a commercial or research operation
  which is producing that product (P06). Ignored when `isAquacultural` is false. -/
  fromProducingOperation : Bool := false
  /-- True if the taker was a servant, agent, or employee and took the property from their
  principal or employer (P07). -/
  takenByEmployeeFromEmployer : Bool := false
  /-- Name/identifier of the principal or employer victim, when
  `takenByEmployeeFromEmployer` is true (P07). Acts are only combined under P07 if
  the employer is the same. -/
  employer : String := ""
  /-- True if the property was taken from the person of another (P08). -/
  fromPersonOfAnother : Bool := false
  /-- True if the property taken is an automobile (P10 (1)). -/
  isAutomobile : Bool := false
  /-- True if the property taken is a firearm (P10 (2)). -/
  isFirearm : Bool := false
  deriving DecidableEq, Repr

/-- The facts of one case: the acts of taking charged against one defendant, to be
considered for a single count of grand theft. -/
structure Case where
  /-- The acts of taking, in any order. One element means a single theft. -/
  acts : List Act := []
  /-- True if the fact-finder finds that all the acts are distinct but related and are
  motivated by one intention, one general impulse, and one plan (P11). Evidence such as
  same defendant, substantially similar acts, or acts within a 90-day period (P12) is
  folded into this single yes/no finding. Irrelevant when there is only one act. -/
  oneIntentionImpulsePlan : Bool := false
  deriving DecidableEq, Repr

/-- "a" is strictly earlier than "b". -/
def dateLt (a b : Date) : Bool :=
  a.year < b.year ||
  (a.year == b.year && (a.month < b.month || (a.month == b.month && a.day < b.day)))

/-- d lies in the 12 months starting on date s: s <= d and d is before the same
calendar date one year later. -/
def inWindow (s d : Date) : Bool :=
  !(dateLt d s) && dateLt d { year := s.year + 1, month := s.month, day := s.day }

/-- Sum of the values of a list of acts, in cents. -/
def totalValue (as : List Act) : Nat :=
  as.foldl (fun s a => s + a.valueCents) 0

/-- P02: "of a value exceeding nine hundred fifty dollars ($950)".
Reading: (b) only adds cases, so any act over $950 qualifies. -/
def overGeneral (a : Act) : Bool := a.valueCents > 95000

/-- P04/P05: "domestic fowls, avocados, ... or other farm crops are taken of a value
exceeding two hundred fifty dollars ($250)"; the value "may be shown" by wholesale
evidence "of the same variety and weight [that] exceeded two hundred fifty dollars".
Reading: either the value itself or the wholesale value exceeds $250. -/
def farmGrand (a : Act) : Bool :=
  a.isFarmProduct &&
  (a.valueCents > 25000 ||
    (match a.wholesaleValueCents with
     | some w => w > 25000
     | none => false))

/-- P06: "fish, shellfish, ... are taken from a commercial or research operation which is
producing that product, of a value exceeding two hundred fifty dollars ($250)". -/
def aquaGrand (a : Act) : Bool :=
  a.isAquacultural && a.fromProducingOperation && a.valueCents > 25000

/-- P07: "taken by a servant, agent, or employee from their principal or employer and
aggregates nine hundred fifty dollars ($950) or more in any 12 consecutive month period."
Some employee act starts a 12 month window; same-employer employee acts in it total
95000 cents or more. -/
def employeeAggregate (acts : List Act) : Bool :=
  let emp := acts.filter (fun a => a.takenByEmployeeFromEmployer)
  emp.any (fun s =>
    totalValue (emp.filter (fun a => a.employer == s.employer && inWindow s.date a.date))
      >= 95000)

/-- Whether the taking(s) in the case amount to grand theft under this section, as a single
count: true if any single act meets (a), (b)(1), (b)(2), (c) or (d); or the acts by an
employee from the same employer aggregate $950 or more in some 12 consecutive month
period (b)(3); or the acts, found to be one intention/impulse/plan, together exceed $950
(e). It does NOT cover petty theft, degree of punishment, whether any taking was a theft
at all (intent etc.), or how many counts may be charged. -/
-- P08: "When the property is taken from the person of another."
-- P10: "(1) An automobile. (2) A firearm."
-- P11: "If the value ... taken exceeds ... ($950) over the course of distinct but related
-- acts ... may properly be aggregated ... if the acts are motivated by one intention,
-- one general impulse, and one plan."
def isGrandTheft (c : Case) : Bool :=
  c.acts.any (fun a =>
    overGeneral a || farmGrand a || aquaGrand a ||
    a.fromPersonOfAnother || a.isAutomobile || a.isFirearm) ||
  employeeAggregate c.acts ||
  (c.oneIntentionImpulsePlan && totalValue c.acts > 95000)

-- Tests
#guard isGrandTheft { acts := [{ valueCents := 95001 }] } == true
#guard isGrandTheft { acts := [{ valueCents := 95000 }] } == false
#guard isGrandTheft { acts := [{ valueCents := 94999 }] } == false
#guard isGrandTheft { acts := [{ valueCents := 25001, isFarmProduct := true }] } == true
#guard isGrandTheft { acts := [{ valueCents := 25000, isFarmProduct := true }] } == false
#guard isGrandTheft { acts := [{ valueCents := 100, isFarmProduct := true, wholesaleValueCents := some 25001 }] } == true
#guard isGrandTheft { acts := [{ valueCents := 25001, isAquacultural := true }] } == false
#guard isGrandTheft { acts := [{ valueCents := 25001, isAquacultural := true, fromProducingOperation := true }] } == true
#guard isGrandTheft { acts := [{ valueCents := 1, fromPersonOfAnother := true }] } == true
#guard isGrandTheft { acts := [{ valueCents := 1, isFirearm := true }] } == true
#guard isGrandTheft { acts := [{ valueCents := 1, isAutomobile := true }] } == true
-- employee: exactly $950 in window, same employer
#guard isGrandTheft { acts := [
  { valueCents := 50000, takenByEmployeeFromEmployer := true, employer := "X",
    date := { year := 2025, month := 1, day := 1 } },
  { valueCents := 45000, takenByEmployeeFromEmployer := true, employer := "X",
    date := { year := 2025, month := 12, day := 31 } }] } == true
-- second act exactly one year later: outside the window
#guard isGrandTheft { acts := [
  { valueCents := 50000, takenByEmployeeFromEmployer := true, employer := "X",
    date := { year := 2025, month := 1, day := 1 } },
  { valueCents := 45000, takenByEmployeeFromEmployer := true, employer := "X",
    date := { year := 2026, month := 1, day := 1 } }] } == false
-- different employers: not combined
#guard isGrandTheft { acts := [
  { valueCents := 50000, takenByEmployeeFromEmployer := true, employer := "X" },
  { valueCents := 45000, takenByEmployeeFromEmployer := true, employer := "Y" }] } == false
-- (e): one plan, total 95001 vs 95000
#guard isGrandTheft { oneIntentionImpulsePlan := true, acts := [{ valueCents := 50000 }, { valueCents := 45001 }] } == true
#guard isGrandTheft { oneIntentionImpulsePlan := true, acts := [{ valueCents := 50000 }, { valueCents := 45000 }] } == false
#guard isGrandTheft { oneIntentionImpulsePlan := false, acts := [{ valueCents := 50000 }, { valueCents := 45001 }] } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- single act $950.01 (P01 P02): value exceeds $950
#guard (isGrandTheft { acts := [{ valueCents := 95001 }] } == true)

-- single act exactly $950 (P02): $950 does not exceed $950
#guard (isGrandTheft { acts := [{ valueCents := 95000 }] } == false)

-- single act $949.99 (P02): under $950
#guard (isGrandTheft { acts := [{ valueCents := 94999 }] } == false)

-- no acts (P01): nothing taken, no case applies
#guard (isGrandTheft { acts := [] } == false)

-- farm crop $250.01 (P04): farm crops exceeding $250
#guard (isGrandTheft { acts := [{ valueCents := 25001, isFarmProduct := true }] } == true)

-- farm crop exactly $250 (P04): $250 does not exceed $250, and under $950
#guard (isGrandTheft { acts := [{ valueCents := 25000, isFarmProduct := true }] } == false)

-- farm crop wholesale evidence $250.01 (P04 P05): value over $250 may be shown by wholesale value of same variety and weight
#guard (isGrandTheft { acts := [{ valueCents := 20000, isFarmProduct := true, wholesaleValueCents := some 25001 }] } == true)

-- farm crop wholesale evidence exactly $250 (P04 P05): neither value exceeds $250
#guard (isGrandTheft { acts := [{ valueCents := 25000, isFarmProduct := true, wholesaleValueCents := some 25000 }] } == false)

-- aquacultural from producing operation $250.01 (P06): exceeds $250 from producing operation
#guard (isGrandTheft { acts := [{ valueCents := 25001, isAquacultural := true, fromProducingOperation := true }] } == true)

-- aquacultural from producing operation exactly $250 (P06): $250 does not exceed $250
#guard (isGrandTheft { acts := [{ valueCents := 25000, isAquacultural := true, fromProducingOperation := true }] } == false)

-- aquacultural not from operation $300 (P02 P06): (b)(2) requires commercial or research operation; under $950
#guard (isGrandTheft { acts := [{ valueCents := 30000, isAquacultural := true, fromProducingOperation := false }] } == false)

-- aquacultural not from operation $950.01 (P02 P06): (a) still applies above $950
#guard (isGrandTheft { acts := [{ valueCents := 95001, isAquacultural := true, fromProducingOperation := false }] } == true)

-- from person, low value (P08): taken from the person of another, any value
#guard (isGrandTheft { acts := [{ valueCents := 100, fromPersonOfAnother := true }] } == true)

-- automobile low value (P09 P10): automobile, any value
#guard (isGrandTheft { acts := [{ valueCents := 100, isAutomobile := true }] } == true)

-- firearm low value (P09 P10): firearm, any value
#guard (isGrandTheft { acts := [{ valueCents := 100, isFirearm := true }] } == true)

-- employee two acts total exactly $950 within 12 months (P07): aggregates $950 or more in 12 consecutive months
#guard (isGrandTheft { acts := [{ date := { year := 2025, month := 1, day := 15 }, valueCents := 47500, takenByEmployeeFromEmployer := true, employer := "Acme" }, { date := { year := 2025, month := 6, day := 15 }, valueCents := 47500, takenByEmployeeFromEmployer := true, employer := "Acme" }] } == true)

-- employee two acts total $949.99 within 12 months (P07): under $950 aggregate; no one-plan finding
#guard (isGrandTheft { acts := [{ date := { year := 2025, month := 1, day := 15 }, valueCents := 47500, takenByEmployeeFromEmployer := true, employer := "Acme" }, { date := { year := 2025, month := 6, day := 15 }, valueCents := 47499, takenByEmployeeFromEmployer := true, employer := "Acme" }] } == false)

-- employee two acts $950 total 17 months apart (P07): no 12 consecutive month period contains both acts
#guard (isGrandTheft { acts := [{ date := { year := 2025, month := 1, day := 15 }, valueCents := 47500, takenByEmployeeFromEmployer := true, employer := "Acme" }, { date := { year := 2026, month := 6, day := 15 }, valueCents := 47500, takenByEmployeeFromEmployer := true, employer := "Acme" }] } == false)

-- employee acts, different employers, no plan (P07): not from the same employer; no one-plan finding; each under $950
#guard (isGrandTheft { acts := [{ date := { year := 2025, month := 1, day := 15 }, valueCents := 50000, takenByEmployeeFromEmployer := true, employer := "Acme" }, { date := { year := 2025, month := 2, day := 15 }, valueCents := 50000, takenByEmployeeFromEmployer := true, employer := "Beta" }] } == false)

-- employee exactly $950 with one plan (P07 P11): (e) fails at exactly $950 but (b)(3) applies at $950 or more
#guard (isGrandTheft { acts := [{ date := { year := 2025, month := 1, day := 15 }, valueCents := 47500, takenByEmployeeFromEmployer := true, employer := "Acme" }, { date := { year := 2025, month := 2, day := 15 }, valueCents := 47500, takenByEmployeeFromEmployer := true, employer := "Acme" }], oneIntentionImpulsePlan := true } == true)

-- related acts $950.01 one plan (P11): aggregate exceeds $950 with one intention, impulse, plan
#guard (isGrandTheft { acts := [{ valueCents := 50000 }, { valueCents := 45001 }], oneIntentionImpulsePlan := true } == true)

-- related acts exactly $950 one plan (P11): $950 does not exceed $950
#guard (isGrandTheft { acts := [{ valueCents := 50000 }, { valueCents := 45000 }], oneIntentionImpulsePlan := true } == false)

-- related acts $950.01 no plan (P11): aggregation needs one intention, impulse, plan; each act under $950
#guard (isGrandTheft { acts := [{ valueCents := 50000 }, { valueCents := 45001 }], oneIntentionImpulsePlan := false } == false)

-- different employers aggregated with one plan (P07 P11): (e) allows multiple victims; $1000 exceeds $950
#guard (isGrandTheft { acts := [{ valueCents := 50000, takenByEmployeeFromEmployer := true, employer := "Acme" }, { valueCents := 50000, takenByEmployeeFromEmployer := true, employer := "Beta" }], oneIntentionImpulsePlan := true } == true)

end CaliforniaLaw.PEN.S487
