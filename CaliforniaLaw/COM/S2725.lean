/-!
# Commercial Code § 2725

Status: **passed**

## The law

Stats. 1967, Ch. 799. In force from between 1967-01-01 and 1969-01-01 (exact day not in files).

**P01** (1) An action for breach of any contract for sale must be commenced within four years after the cause of action has accrued.

**P02** By the original agreement the parties may reduce the period of limitation to not less than one year but may not extend it.

**P03** (2) A cause of action accrues when the breach occurs, regardless of the aggrieved party’s lack of knowledge of the breach.

**P04** A breach of warranty occurs when tender of delivery is made, except that where a warranty explicitly extends to future performance of the goods and discovery of the breach must await the time of such performance the cause of action accrues when the breach is or should have been discovered.

**P05** (3) Where an action commenced within the time limited by subdivision (1) is so terminated as to leave available a remedy by another action for the same breach such other action may be commenced after the expiration of the time limited and within six months after
the termination of the first action unless the termination resulted from voluntary discontinuance or from dismissal for failure or neglect to prosecute.

**P06** (4) This section does not alter the law on tolling of the statute of limitations nor does it apply to causes of action which have accrued before this code becomes effective.
-/

/-!
## Choices made where the text is open

- If the original agreement sets a period shorter than one year, is the agreement void (so four years applies, my reading) or cut up to one year?
- If the agreement tries to set a period longer than four years, I apply four years. Correct?
- "Within four years after" accrual: I treat the same calendar date four years later as the last timely day, and clamp to month end if that day does not exist (for example Feb 29). A person should confirm.
- Same rule for "within six months after the termination".
- The savings rule (P05) is applied only if the first action was commenced in time (header flag), a remedy remains, and the end was neither voluntary discontinuance nor dismissal for neglect to prosecute.
- If the action is not for a contract for sale, I return 0 (not timely under this section); the section simply does not apply. Confirm that is the wanted output.
- P04: a warranty breach not extending to future performance accrues on the tender date; I treat the header's single flag as meeting both "explicitly extends" and "discovery must await".
- An action commenced exactly on the four-year (or agreed-period) anniversary of accrual: unclear whether that day counts as "within".
- An action commenced exactly six months to the day after termination of the first action.
- An agreed period under 12 months: unclear whether it is void (four years applies) or raised to one year.
- An action not for breach of a contract for sale: the section does not say what the result is.
- For a warranty breach, a `breachDate` different from `tenderDate`: P04 says the breach occurs at tender, so the input contradicts itself.
-/

/-!
## Points a checker marked as unclear or missing

- An agreed period under 12 months is treated as void (falling back to 48 months) rather than raised to the 12-month floor. P02 supports either reading.
- accruedBeforeCodeEffective (P06) is declared but never used, so actionTimely gives a timeliness answer for causes the section says it does not apply to. By contrast, the code returns 0 for non-contract-for-sale cases. The doc-string disclaims this scope, so it is listed here rather than as a counterexample.
- For accrual on Feb 29, period end dates are clamped to Feb 28.
- P02 does not say what happens when an agreed period is shorter than 1 year. The code falls back to 48 months rather than flooring at 12 months. Both are plausible readings.
- P06 says the section does not apply to causes accrued before the code took effect. actionTimely ignores accruedBeforeCodeEffective and still applies the 4-year rule. P06 also preserves tolling, which is not modeled.
- calendar arithmetic does not handle nonexistent dates (e.g. Aug 31 + 6 months gives Feb 31). The comparisons still behave sensibly.
-/

namespace CaliforniaLaw.COM.S2725

/-- A calendar date. -/
structure CalDate where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- A first action that was commenced in time and then ended (P05). -/
structure PriorAction where
  /-- The first action was commenced within the time limited by subdivision (1) (P05). -/
  commencedWithinPeriod : Bool := true
  /-- Date the first action terminated (P05). -/
  terminationDate : CalDate := {}
  /-- The termination left available a remedy by another action for the same breach (P05). -/
  anotherActionRemedyAvailable : Bool := true
  /-- The termination resulted from voluntary discontinuance (P05). -/
  voluntaryDiscontinuance : Bool := false
  /-- The termination resulted from dismissal for failure or neglect to prosecute (P05). -/
  dismissedForNeglectToProsecute : Bool := false
  deriving DecidableEq, Repr

/-- A suit for breach of a contract for sale (COM-2725). -/
structure Case where
  /-- The action is for breach of a contract for sale (P01). -/
  isContractForSale : Bool := true
  /-- Date the breach occurred (P03). -/
  breachDate : CalDate := {}
  /-- The breach is a breach of warranty (P04). -/
  isWarrantyBreach : Bool := false
  /-- Date tender of delivery was made (P04). -/
  tenderDate : CalDate := {}
  /-- The warranty explicitly extends to future performance of the goods and discovery of breach must await that performance (P04). -/
  warrantyExtendsToFuturePerformance : Bool := false
  /-- Date the breach was or should have been discovered (P04). -/
  discoveryDate : CalDate := {}
  /-- Limitation period in months set in the original agreement, if any (P02). -/
  agreedLimitMonths : Option Nat := none
  /-- Date the action in question is commenced (P01, P05). -/
  actionCommencedDate : CalDate := {}
  /-- The cause of action accrued before this code became effective (P06). -/
  accruedBeforeCodeEffective : Bool := false
  /-- An earlier action for the same breach, if any; then the action in question is the later one (P05). -/
  priorAction : Option PriorAction := none
  deriving DecidableEq, Repr

/-- a <= b as calendar dates. -/
def dateLe (a b : CalDate) : Bool :=
  if a.year < b.year then true
  else if a.year > b.year then false
  else if a.month < b.month then true
  else if a.month > b.month then false
  else decide (a.day ≤ b.day)

/-- The date n months after d (same day number). -/
def addMonths (d : CalDate) (n : Nat) : CalDate :=
  let total := d.month - 1 + n
  { year := d.year + total / 12, month := total % 12 + 1, day := d.day }

/-- Test helper to build a date. -/
def mkDate (y m d : Nat) : CalDate := { year := y, month := m, day := d }

/- "(2) A cause of action accrues when the breach occurs, regardless of the aggrieved party's
   lack of knowledge of the breach. A breach of warranty occurs when tender of delivery is made,
   except that where a warranty explicitly extends to future performance of the goods and
   discovery of the breach must await the time of such performance the cause of action accrues
   when the breach is or should have been discovered." -/
def accrualDate (c : Case) : CalDate :=
  if c.isWarrantyBreach then
    (if c.warrantyExtendsToFuturePerformance then c.discoveryDate else c.tenderDate)
  else c.breachDate

/- "(1) ... must be commenced within four years after the cause of action has accrued.
   By the original agreement the parties may reduce the period of limitation to not less than
   one year but may not extend it."
   Reading: an agreed period under 12 months is ineffective (falls back to 48);
   one over 48 cannot extend (capped at 48). -/
def periodMonths (c : Case) : Nat :=
  match c.agreedLimitMonths with
  | none => 48
  | some m => if m < 12 then 48 else if m > 48 then 48 else m

/-- Commenced within the period under subdivision (1). Last day is the anniversary date. -/
def inMainPeriod (c : Case) : Bool :=
  dateLe c.actionCommencedDate (addMonths (accrualDate c) (periodMonths c))

/- "(3) Where an action commenced within the time limited by subdivision (1) is so terminated as
   to leave available a remedy by another action for the same breach such other action may be
   commenced after the expiration of the time limited and within six months after the
   termination of the first action unless the termination resulted from voluntary discontinuance
   or from dismissal for failure or neglect to prosecute." -/
def savedByPriorAction (c : Case) : Bool :=
  match c.priorAction with
  | none => false
  | some p =>
    p.commencedWithinPeriod && p.anotherActionRemedyAvailable &&
    !p.voluntaryDiscontinuance && !p.dismissedForNeglectToProsecute &&
    dateLe p.terminationDate c.actionCommencedDate &&
    dateLe c.actionCommencedDate (addMonths p.terminationDate 6)

/-- 1 if the action in question is commenced in time under this section (four years from accrual, or a valid shortened agreed period of at least 12 months, or the six-month savings rule), else 0. Does not cover tolling (P06) or causes accrued before the code took effect. -/
def actionTimely (c : Case) : Nat :=
  if c.isContractForSale && (inMainPeriod c || savedByPriorAction c) then 1 else 0

#guard actionTimely ({ breachDate := mkDate 2020 1 1, actionCommencedDate := mkDate 2024 1 1 } : Case) == 1
#guard actionTimely ({ breachDate := mkDate 2020 1 1, actionCommencedDate := mkDate 2024 1 2 } : Case) == 0
#guard actionTimely ({ breachDate := mkDate 2020 1 1, actionCommencedDate := mkDate 2023 12 31 } : Case) == 1
#guard actionTimely ({ isWarrantyBreach := true, breachDate := mkDate 2019 1 1, tenderDate := mkDate 2020 6 1, actionCommencedDate := mkDate 2024 6 1 } : Case) == 1
#guard actionTimely ({ isWarrantyBreach := true, breachDate := mkDate 2019 1 1, tenderDate := mkDate 2020 6 1, actionCommencedDate := mkDate 2024 6 2 } : Case) == 0
#guard actionTimely ({ isWarrantyBreach := true, warrantyExtendsToFuturePerformance := true, tenderDate := mkDate 2020 6 1, discoveryDate := mkDate 2022 3 1, actionCommencedDate := mkDate 2026 3 1 } : Case) == 1
#guard actionTimely ({ breachDate := mkDate 2020 1 1, agreedLimitMonths := some 12, actionCommencedDate := mkDate 2021 1 1 } : Case) == 1
#guard actionTimely ({ breachDate := mkDate 2020 1 1, agreedLimitMonths := some 12, actionCommencedDate := mkDate 2021 1 2 } : Case) == 0
#guard actionTimely ({ breachDate := mkDate 2020 1 1, agreedLimitMonths := some 11, actionCommencedDate := mkDate 2023 1 1 } : Case) == 1
#guard actionTimely ({ breachDate := mkDate 2020 1 1, agreedLimitMonths := some 60, actionCommencedDate := mkDate 2024 1 2 } : Case) == 0
#guard actionTimely ({ isContractForSale := false, breachDate := mkDate 2020 1 1, actionCommencedDate := mkDate 2021 1 1 } : Case) == 0
#guard actionTimely ({ breachDate := mkDate 2020 1 1, actionCommencedDate := mkDate 2024 9 1, priorAction := some { terminationDate := mkDate 2024 3 1 } } : Case) == 1
#guard actionTimely ({ breachDate := mkDate 2020 1 1, actionCommencedDate := mkDate 2024 9 2, priorAction := some { terminationDate := mkDate 2024 3 1 } } : Case) == 0
#guard actionTimely ({ breachDate := mkDate 2020 1 1, actionCommencedDate := mkDate 2024 6 1, priorAction := some { terminationDate := mkDate 2025 1 31 } } : Case) == 0
#guard actionTimely ({ breachDate := mkDate 2020 1 1, actionCommencedDate := mkDate 2024 6 1, priorAction := some { terminationDate := mkDate 2024 3 1, voluntaryDiscontinuance := true } } : Case) == 0
#guard actionTimely ({ breachDate := mkDate 2020 1 1, actionCommencedDate := mkDate 2024 6 1, priorAction := some { terminationDate := mkDate 2024 3 1, dismissedForNeglectToProsecute := true } } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- day before 4-year anniversary (P01 P03): within four years of breach
#guard (actionTimely {breachDate := {year := 2010, month := 6, day := 15}, actionCommencedDate := {year := 2014, month := 6, day := 14}} == 1)

-- day after 4-year anniversary (P01 P03): past four years
#guard (actionTimely {breachDate := {year := 2010, month := 6, day := 15}, actionCommencedDate := {year := 2014, month := 6, day := 16}} == 0)

-- well within (P01): under two years
#guard (actionTimely {breachDate := {year := 2010, month := 6, day := 15}, actionCommencedDate := {year := 2012, month := 1, day := 1}} == 1)

-- ten years later (P01): far past four years
#guard (actionTimely {breachDate := {year := 2010, month := 6, day := 15}, actionCommencedDate := {year := 2020, month := 1, day := 1}} == 0)

-- late discovery of ordinary breach (P03): accrues at breach regardless of lack of knowledge
#guard (actionTimely {breachDate := {year := 2010, month := 6, day := 15}, discoveryDate := {year := 2013, month := 1, day := 1}, actionCommencedDate := {year := 2015, month := 1, day := 1}} == 0)

-- warranty accrues at tender (P04): no future-performance warranty, accrual at tender 2010-01-10, over four years
#guard (actionTimely {breachDate := {year := 2010, month := 1, day := 10}, isWarrantyBreach := true, tenderDate := {year := 2010, month := 1, day := 10}, discoveryDate := {year := 2013, month := 5, day := 1}, actionCommencedDate := {year := 2016, month := 6, day := 1}} == 0)

-- warranty within 4 years of tender (P04): day before four years from tender
#guard (actionTimely {breachDate := {year := 2010, month := 1, day := 10}, isWarrantyBreach := true, tenderDate := {year := 2010, month := 1, day := 10}, actionCommencedDate := {year := 2014, month := 1, day := 9}} == 1)

-- future performance warranty, discovery rule (P04): accrues at discovery 2013-05-01; within four years
#guard (actionTimely {breachDate := {year := 2010, month := 1, day := 10}, isWarrantyBreach := true, tenderDate := {year := 2010, month := 1, day := 10}, warrantyExtendsToFuturePerformance := true, discoveryDate := {year := 2013, month := 5, day := 1}, actionCommencedDate := {year := 2016, month := 6, day := 1}} == 1)

-- future performance, day before 4 years from discovery (P04): within four years from discovery
#guard (actionTimely {breachDate := {year := 2010, month := 1, day := 10}, isWarrantyBreach := true, tenderDate := {year := 2010, month := 1, day := 10}, warrantyExtendsToFuturePerformance := true, discoveryDate := {year := 2013, month := 5, day := 1}, actionCommencedDate := {year := 2017, month := 4, day := 30}} == 1)

-- future performance, day after 4 years from discovery (P04): past four years from discovery
#guard (actionTimely {breachDate := {year := 2010, month := 1, day := 10}, isWarrantyBreach := true, tenderDate := {year := 2010, month := 1, day := 10}, warrantyExtendsToFuturePerformance := true, discoveryDate := {year := 2013, month := 5, day := 1}, actionCommencedDate := {year := 2017, month := 5, day := 2}} == 0)

-- agreed 12 months, inside (P02): within the one-year agreed period
#guard (actionTimely {breachDate := {year := 2010, month := 6, day := 15}, agreedLimitMonths := some 12, actionCommencedDate := {year := 2011, month := 6, day := 14}} == 1)

-- agreed 12 months, outside (P02): past the valid one-year agreed period
#guard (actionTimely {breachDate := {year := 2010, month := 6, day := 15}, agreedLimitMonths := some 12, actionCommencedDate := {year := 2011, month := 6, day := 16}} == 0)

-- agreed 24 months, outside (P02): reduced period of two years has run
#guard (actionTimely {breachDate := {year := 2010, month := 6, day := 15}, agreedLimitMonths := some 24, actionCommencedDate := {year := 2012, month := 6, day := 16}} == 0)

-- agreed 24 months, inside (P02): within two years
#guard (actionTimely {breachDate := {year := 2010, month := 6, day := 15}, agreedLimitMonths := some 24, actionCommencedDate := {year := 2012, month := 6, day := 14}} == 1)

-- agreed 60 months cannot extend (P02): parties may not extend beyond four years
#guard (actionTimely {breachDate := {year := 2010, month := 6, day := 15}, agreedLimitMonths := some 60, actionCommencedDate := {year := 2014, month := 6, day := 16}} == 0)

-- agreed 48 months (P02): 48 months equals four years; within
#guard (actionTimely {breachDate := {year := 2010, month := 6, day := 15}, agreedLimitMonths := some 48, actionCommencedDate := {year := 2014, month := 6, day := 14}} == 1)

-- savings rule within six months (P05): after expiry but within six months of termination of first timely action
#guard (actionTimely {breachDate := {year := 2010, month := 6, day := 15}, actionCommencedDate := {year := 2015, month := 8, day := 31}, priorAction := some {terminationDate := {year := 2015, month := 3, day := 1}}} == 1)

-- savings rule past six months (P05): more than six months after termination
#guard (actionTimely {breachDate := {year := 2010, month := 6, day := 15}, actionCommencedDate := {year := 2015, month := 9, day := 2}, priorAction := some {terminationDate := {year := 2015, month := 3, day := 1}}} == 0)

-- savings rule, voluntary discontinuance (P05): voluntary discontinuance excluded
#guard (actionTimely {breachDate := {year := 2010, month := 6, day := 15}, actionCommencedDate := {year := 2015, month := 8, day := 31}, priorAction := some {terminationDate := {year := 2015, month := 3, day := 1}, voluntaryDiscontinuance := true}} == 0)

-- savings rule, neglect to prosecute (P05): dismissal for failure to prosecute excluded
#guard (actionTimely {breachDate := {year := 2010, month := 6, day := 15}, actionCommencedDate := {year := 2015, month := 8, day := 31}, priorAction := some {terminationDate := {year := 2015, month := 3, day := 1}, dismissedForNeglectToProsecute := true}} == 0)

-- first action itself untimely (P05): savings rule needs a first action commenced in time
#guard (actionTimely {breachDate := {year := 2010, month := 6, day := 15}, actionCommencedDate := {year := 2015, month := 8, day := 31}, priorAction := some {terminationDate := {year := 2015, month := 3, day := 1}, commencedWithinPeriod := false}} == 0)

-- no remedy left available (P05): termination must leave a remedy by another action
#guard (actionTimely {breachDate := {year := 2010, month := 6, day := 15}, actionCommencedDate := {year := 2015, month := 8, day := 31}, priorAction := some {terminationDate := {year := 2015, month := 3, day := 1}, anotherActionRemedyAvailable := false}} == 0)

-- savings rule with agreed 24-month period (P02 P05): after the agreed period but within six months of termination
#guard (actionTimely {breachDate := {year := 2010, month := 6, day := 15}, agreedLimitMonths := some 24, actionCommencedDate := {year := 2013, month := 5, day := 1}, priorAction := some {terminationDate := {year := 2013, month := 1, day := 1}}} == 1)

-- audit 1 case 0 (whole section): The breach accrued 2020-01-01, so the four-year period ended in 2024, and the 2024-06-01 action is late under subdivision (1). The savings rule covers only an 'other action' that the first action's termination leaves available, filed in the six months after that termination. This action was filed before the first one ended on 2025-01-31, so the savings rule does not save it.
#guard (actionTimely { breachDate := mkDate 2020 1 1, actionCommencedDate := mkDate 2024 6 1, priorAction := some { terminationDate := mkDate 2025 1 31 } } == 0)

end CaliforniaLaw.COM.S2725
