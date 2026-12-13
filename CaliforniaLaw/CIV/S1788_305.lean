/-!
# Civil Code § 1788.305

Status: **passed**

## The law

Stats. 2021, Ch. 454, Sec. 1 (AB 1405, 2021-22 session). In force from 2022-01-01.

**P01** (a) A debt settlement provider and a payment processor shall comply with this title.

**P02** (b) A consumer may bring a cause of action against a debt settlement provider and a payment processor for violation of any provision of this title in order to recover or obtain any of the following:

**P03** (1) Damages in an amount equal to the sum of the following:

**P04** (A) Statutory damages in an amount to be determined by the court of no less than one thousand dollars ($1,000) and no more than five thousand dollars ($5,000) per violation of this title.

**P05** (B) Any actual damages
sustained by the consumer as a result of the violation.

**P06** (2) Injunctive relief.
(3) Any other relief that the court deems proper.

**P07** (c) (1) In the case of any successful cause of action under this section, the court shall award costs of the action, together with reasonable attorney’s fees as determined by the court.

**P08** (2) Reasonable attorney’s fees may be awarded to a prevailing debt settlement provider and a prevailing payment processor upon a finding by the court that the consumer’s prosecution of the cause of action was not in good faith.

**P09** (d) A debt settlement provider or a prevailing payment processor shall have no civil liability for damages under this section if the
debt settlement provider or a prevailing payment processor shows by a preponderance of evidence that the violation was not intentional and resulted from a bona fide error, and occurred notwithstanding the maintenance of procedures reasonably adopted to avoid any error.

**P10** (e) A cause of action brought under this section shall be brought within four years of the latter of the following dates:

**P11** (1) The last payment by or on behalf of the consumer.

**P12** (2) The date on which the consumer discovered or reasonably should have discovered the facts giving rise to the consumer’s claim.
-/

/-!
## Choices made where the text is open

- P09 says "a debt settlement provider or a prevailing payment processor". Read as the defense applying to both defendants alike; the word "prevailing" before processor only is unclear.
- P09 removes liability "for damages"; read as removing statutory damages (modelled). Whether it also removes actual damages is not modelled.
- P10 "within four years of": filing on the exact four-year anniversary is read as timely. Leap-day anniversaries are not specially handled.
- P10/P11/P12: with a last payment, the later of the two dates is used; with no payment, the discovery date alone.
- P04 "no less than $1,000 and no more than $5,000 per violation" is applied as a total range of violations x amount; the court sets the actual figure.
- P01/P02: if the defendant is neither provider nor processor the section gives no statutory damages (zero).
- P08 "prevailing" defendants' fees and P07 costs/fees are not modelled.
- Filing exactly on the fourth anniversary of the later date (e.g. later date 2020-06-01, filed 2024-06-01): whether "within four years" includes the anniversary day is not stated.
- Filing before the later of the two dates (e.g. before discovery) is not addressed.
- P09 names "a prevailing payment processor" for the defense; whether a payment processor that has not prevailed can use the bona fide error defense is unclear, so defense cases use a provider only.
- A defendant that is neither a debt settlement provider nor a payment processor: whether statutory damages are zero is not stated by the function description.
-/

/-!
## Points a checker marked as unclear or missing

- P10 'within four years' — the code treats filing on the exact four-year anniversary as timely; a fair reading.
- P09 says 'a prevailing payment processor'; the code applies the bona fide error defense to any payment processor, without asking whether it prevailed. Requiring a processor to have 'prevailed' before it can show a defense to liability makes little sense, so the code's reading is fair.
- The model only computes the bounds on statutory damages and whether the action is timely. P05 actual damages are a field but no function uses it. The P09 defense bars all damages, including actual damages, and that result is not modeled. P07/P08 costs and fees, and P06 injunctive and other relief (which P09 does not bar), are not modeled either.
- Nothing records whether the action succeeded or whether the consumer's prosecution was not in good faith (P07/P08), so the fee-shifting rules cannot be checked.
-/

namespace CaliforniaLaw.CIV.S1788_305

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2000
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- A consumer's civil claim under Civ. Code 1788.305 (P02). -/
structure Case where
  /-- The defendant is a debt settlement provider (P01, P02). -/
  defIsProvider : Bool := false
  /-- The defendant is a payment processor (P01, P02). -/
  defIsProcessor : Bool := false
  /-- Number of separate violations of this title the consumer proves (P04). -/
  violations : Nat := 0
  /-- Consumer's actual damages from the violations, in cents (P05). -/
  actualDamagesCents : Nat := 0
  /-- The violation was not intentional (P09). -/
  notIntentional : Bool := false
  /-- The violation resulted from a bona fide error (P09). -/
  bonaFideError : Bool := false
  /-- The defendant maintained procedures reasonably adopted to avoid any error (P09). -/
  reasonableProcedures : Bool := false
  /-- The defendant showed all of the P09 elements by a preponderance of evidence (P09). -/
  shownByPreponderance : Bool := false
  /-- Date of the last payment by or on behalf of the consumer, if any (P11). -/
  lastPayment : Option Date := none
  /-- Date the consumer discovered or reasonably should have discovered the facts (P12). -/
  discoveryDate : Date := {}
  /-- Date the action was filed (P10). -/
  filingDate : Date := {}
  deriving DecidableEq, Repr

/-- Helper: orderable number for a date. -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- Helper: whether the bona fide error defense applies. All elements must hold and be shown. -/
-- "shows by a preponderance of evidence that the violation was not intentional and resulted from a bona
-- fide error, and occurred notwithstanding the maintenance of procedures reasonably adopted to avoid any error."
def defenseApplies (c : Case) : Bool :=
  c.notIntentional && c.bonaFideError && c.reasonableProcedures && c.shownByPreponderance

/-- Minimum total statutory damages in cents the court must award (P04: $1,000 per violation)
for a successful claim against a defendant not shielded by the bona fide error defense (P09).
Zero if the defense applies or there are no violations. Excludes actual damages, fees, injunctive relief. -/
-- "Statutory damages ... of no less than one thousand dollars ($1,000) and no more than five thousand
-- dollars ($5,000) per violation of this title."
def minStatutoryCents (c : Case) : Nat :=
  if (c.defIsProvider || c.defIsProcessor) && !defenseApplies c then c.violations * 100000 else 0

/-- Maximum total statutory damages in cents (P04: $5,000 per violation), zero if the
bona fide error defense applies or no violations. Excludes actual damages (P05), fees and other relief. -/
def maxStatutoryCents (c : Case) : Nat :=
  if (c.defIsProvider || c.defIsProcessor) && !defenseApplies c then c.violations * 500000 else 0

/-- Helper: the later of last payment (if any) and discovery date, as a key. -/
-- "within four years of the latter of the following dates: (1) last payment ... (2) discovery date"
def latestTriggerKey (c : Case) : Nat :=
  match c.lastPayment with
  | none => dateKey c.discoveryDate
  | some p => max (dateKey p) (dateKey c.discoveryDate)

/-- Whether the action is filed in time under P10: within four years of the later of the last
payment (P11) and the discovery date (P12). True means timely. Does not decide other defenses. -/
-- Filing on the four-year anniversary is read as timely. Four years = 40000 in key units.
def timely (c : Case) : Bool :=
  decide (dateKey c.filingDate ≤ latestTriggerKey c + 40000)

#guard minStatutoryCents { defIsProvider := true, violations := 3 } = 300000
#guard maxStatutoryCents { defIsProvider := true, violations := 3 } = 1500000
#guard minStatutoryCents { defIsProcessor := true, violations := 1 } = 100000
#guard maxStatutoryCents { defIsProcessor := true, violations := 1 } = 500000
#guard minStatutoryCents { defIsProvider := true, violations := 0 } = 0
#guard minStatutoryCents { defIsProvider := true, violations := 2, notIntentional := true, bonaFideError := true, reasonableProcedures := true, shownByPreponderance := true } = 0
#guard maxStatutoryCents { defIsProvider := true, violations := 2, notIntentional := true, bonaFideError := true, reasonableProcedures := true } = 1000000
#guard maxStatutoryCents { violations := 2 } = 0
#guard timely { discoveryDate := Date.mk 2022 3 1, filingDate := Date.mk 2026 3 1 } = true
#guard timely { discoveryDate := Date.mk 2022 3 1, filingDate := Date.mk 2026 3 2 } = false
#guard timely { discoveryDate := Date.mk 2022 3 1, filingDate := Date.mk 2026 2 28 } = true
#guard timely { lastPayment := some (Date.mk 2023 6 1), discoveryDate := Date.mk 2022 3 1, filingDate := Date.mk 2027 6 1 } = true
#guard timely { lastPayment := some (Date.mk 2023 6 1), discoveryDate := Date.mk 2022 3 1, filingDate := Date.mk 2027 6 2 } = false
#guard timely { lastPayment := some (Date.mk 2020 6 1), discoveryDate := Date.mk 2022 3 1, filingDate := Date.mk 2026 3 2 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- provider 1 violation min (P02 P04): no less than $1,000 per violation
#guard (minStatutoryCents {defIsProvider := true, violations := 1} == 100000)

-- provider 1 violation max (P02 P04): no more than $5,000 per violation
#guard (maxStatutoryCents {defIsProvider := true, violations := 1} == 500000)

-- provider 3 violations min (P04): 3 x $1,000 = $3,000
#guard (minStatutoryCents {defIsProvider := true, violations := 3} == 300000)

-- provider 3 violations max (P04): 3 x $5,000 = $15,000
#guard (maxStatutoryCents {defIsProvider := true, violations := 3} == 1500000)

-- zero violations (P04): per violation, none proved
#guard (minStatutoryCents {defIsProvider := true, violations := 0} == 0 && maxStatutoryCents {defIsProvider := true, violations := 0} == 0)

-- processor 2 violations (P02 P04): processor also liable; 2 x $1,000 and 2 x $5,000
#guard (minStatutoryCents {defIsProcessor := true, violations := 2} == 200000 && maxStatutoryCents {defIsProcessor := true, violations := 2} == 1000000)

-- actual damages not in statutory (P04 P05): actual damages are separate from statutory amount
#guard (minStatutoryCents {defIsProvider := true, violations := 1, actualDamagesCents := 70000} == 100000 && maxStatutoryCents {defIsProvider := true, violations := 1, actualDamagesCents := 70000} == 500000)

-- bona fide error defense full (P09): provider shown all elements: no civil liability for damages
#guard (minStatutoryCents {defIsProvider := true, violations := 2, notIntentional := true, bonaFideError := true, reasonableProcedures := true, shownByPreponderance := true} == 0 && maxStatutoryCents {defIsProvider := true, violations := 2, notIntentional := true, bonaFideError := true, reasonableProcedures := true, shownByPreponderance := true} == 0)

-- defense not shown by preponderance (P09 P04): defense requires showing by preponderance
#guard (minStatutoryCents {defIsProvider := true, violations := 2, notIntentional := true, bonaFideError := true, reasonableProcedures := true, shownByPreponderance := false} == 200000)

-- defense without procedures (P09 P04): procedures reasonably adopted required
#guard (maxStatutoryCents {defIsProvider := true, violations := 2, notIntentional := true, bonaFideError := true, reasonableProcedures := false, shownByPreponderance := true} == 1000000)

-- defense without bona fide error (P09 P04): bona fide error required
#guard (minStatutoryCents {defIsProvider := true, violations := 1, notIntentional := true, bonaFideError := false, reasonableProcedures := true, shownByPreponderance := true} == 100000)

-- defense but intentional (P09 P04): violation must be not intentional
#guard (maxStatutoryCents {defIsProvider := true, violations := 1, notIntentional := false, bonaFideError := true, reasonableProcedures := true, shownByPreponderance := true} == 500000)

-- one day before four years from payment (P10 P11 P12): later date is last payment 2020-06-01; within four years
#guard (timely {lastPayment := some ⟨2020, 6, 1⟩, discoveryDate := ⟨2019, 1, 1⟩, filingDate := ⟨2024, 5, 31⟩} == true)

-- one day after four years from payment (P10 P11 P12): more than four years after later date
#guard (timely {lastPayment := some ⟨2020, 6, 1⟩, discoveryDate := ⟨2019, 1, 1⟩, filingDate := ⟨2024, 6, 2⟩} == false)

-- discovery later saves claim (P10 P11 P12): late after payment+4y but within four years of later discovery date
#guard (timely {lastPayment := some ⟨2020, 6, 1⟩, discoveryDate := ⟨2021, 1, 10⟩, filingDate := ⟨2024, 12, 1⟩} == true)

-- one day before four years from discovery (P10 P12): within four years of discovery 2021-01-10
#guard (timely {lastPayment := some ⟨2020, 6, 1⟩, discoveryDate := ⟨2021, 1, 10⟩, filingDate := ⟨2025, 1, 9⟩} == true)

-- one day after four years from discovery (P10 P12): past four years of the later date
#guard (timely {lastPayment := some ⟨2020, 6, 1⟩, discoveryDate := ⟨2021, 1, 10⟩, filingDate := ⟨2025, 1, 11⟩} == false)

-- no payment, within period (P10 P12): only discovery date; within four years
#guard (timely {lastPayment := none, discoveryDate := ⟨2020, 1, 1⟩, filingDate := ⟨2023, 12, 31⟩} == true)

-- no payment, after period (P10 P12): over four years after discovery
#guard (timely {lastPayment := none, discoveryDate := ⟨2020, 1, 1⟩, filingDate := ⟨2024, 1, 2⟩} == false)

-- payment later than discovery, far late (P10 P11): five years after the later date
#guard (timely {lastPayment := some ⟨2018, 3, 15⟩, discoveryDate := ⟨2017, 5, 5⟩, filingDate := ⟨2023, 3, 15⟩} == false)

end CaliforniaLaw.CIV.S1788_305
