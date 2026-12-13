/-!
# Commercial Code § 3304

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) An instrument payable on demand becomes overdue at the earliest of the following times:

**P02** (1) On the day after the day demand for payment is duly made.

**P03** (2) If the instrument is a check, 90 days after its date.

**P04** (3) If the instrument is not a check, when the instrument has been outstanding for a period of time after its date which is unreasonably long
under the circumstances of the particular case in light of the nature of the instrument and usage of the trade.

**P05** (b) With respect to an instrument payable at a definite time the following rules apply:

**P06** (1) If the principal is payable in installments and a due date has not been accelerated, the instrument becomes overdue upon default under the instrument for nonpayment of an installment, and the instrument remains overdue until the default is cured.

**P07** (2) If the principal is not payable in installments and the due date has not been accelerated, the instrument becomes overdue on the day after the due date.

**P08** (3) If a due date with respect to principal has been accelerated, the instrument becomes overdue on the day after the accelerated due date.

**P09** (c) Unless the due date of principal has been accelerated, an instrument does not become overdue if there is default in payment of interest but no default in payment of principal.
-/

/-!
## Choices made where the text is open

- P03: "90 days after its date" is read as overdue when asOfDay is at least instrumentDay + 90 (the 90th day after the date counts).
- P02/P08: "the day after" is read as asOfDay >= day + 1, so overdue stays true afterwards.
- P06/P08: if installments exist and the due date was accelerated, acceleration governs (b)(3) and installment defaults are ignored. Confirm.
- P06: an installment instrument that is not accelerated is overdue only through listed installment defaults, not by passing its final due date; (b)(2) applies only when principal is not in installments.
- P04: the unreasonably long judgment is taken from the header flag; courts decide it.
- P01: a demand instrument is overdue on any day once one of the three times has been reached, and stays overdue.
- An installment instrument whose principal is later accelerated: whether an earlier installment default still makes it overdue before the day after the accelerated due date.
- An installment instrument with no default: whether it becomes overdue after its final due date passes without any recorded installment default (P07 speaks only of non-installment instruments).
-/

/-!
## Points a checker marked as unclear or missing

- P09 (interest-only default) is enforced only through the field doc, which says installmentDefaults lists principal defaults only. There is no separate interest-default fact.
- outstandingUnreasonablyLong is a judgment taken as of asOfDay (P04). This is a fair way to model a fact-based standard.
- acceleratedDueDay is static, and the day on which acceleration happened is not a fact. For an installment instrument, P06 can apply on days before acceleration occurred (overdue on an uncured default). The model nonetheless treats any accelerated instrument under P08 on every asked day, so those earlier days are judged as if acceleration had already happened.
-/

namespace CaliforniaLaw.COM.S3304

/-- How the instrument is payable (P01, P05). -/
inductive Payable where
  /-- Payable on demand (P01). -/
  | onDemand
  /-- Payable at a definite time (P05). -/
  | atDefiniteTime
  deriving DecidableEq, Repr

/-- One default in paying an installment of principal (P06). -/
structure InstallmentDefault where
  /-- Day number on which the default occurred. -/
  defaultDay : Nat := 0
  /-- Day number on which the default was cured; `none` if never cured. The default counts as outstanding on days from `defaultDay` up to but not including `curedDay` (P06). -/
  curedDay : Option Nat := none
  deriving DecidableEq, Repr

/-- Facts about one instrument, asked about on one day. All days are day numbers on one common calendar count (P01-P09). -/
structure Case where
  /-- The day on which overdue status is asked about. -/
  asOfDay : Nat := 0
  /-- How the instrument is payable. -/
  payable : Payable := Payable.onDemand
  /-- The instrument is a check (P03, P04). -/
  isCheck : Bool := false
  /-- The date of the instrument, as a day number (P03). -/
  instrumentDay : Nat := 0
  /-- Demand instrument: the day on which demand for payment was duly made; `none` if none (P02). -/
  demandDay : Option Nat := none
  /-- Non-check demand instrument: as of `asOfDay` it has been outstanding unreasonably long after its date, given its nature and trade usage; a one yes/no judgment (P04). -/
  outstandingUnreasonablyLong : Bool := false
  /-- Definite-time instrument: the principal is payable in installments (P06). -/
  principalInInstallments : Bool := false
  /-- Definite-time instrument: the principal's due date (final due date if not installments), as a day number (P07). -/
  dueDay : Nat := 0
  /-- Definite-time instrument: if the due date of principal has been accelerated, the accelerated due date; `none` if not accelerated (P06-P08). -/
  acceleratedDueDay : Option Nat := none
  /-- All defaults in paying installments of principal (P06). Default in interest only is not listed and never makes an instrument overdue unless principal is accelerated (P09). -/
  installmentDefaults : List InstallmentDefault := []
  deriving DecidableEq, Repr

-- (a) demand instrument: overdue at the earliest of (1) the day after demand duly made,
-- (2) if a check, 90 days after its date, (3) if not a check, when outstanding unreasonably
-- long. Overdue on a day iff any of these times has been reached.
def demandOverdue (c : Case) : Bool :=
  (match c.demandDay with
   | some d => decide (d + 1 ≤ c.asOfDay)
   | none => false) ||
  (c.isCheck && decide (c.instrumentDay + 90 ≤ c.asOfDay)) ||
  (!c.isCheck && c.outstandingUnreasonablyLong)

-- (b)(1) installments, not accelerated: overdue upon default until cured.
def installmentOverdue (c : Case) : Bool :=
  c.installmentDefaults.any fun d =>
    decide (d.defaultDay ≤ c.asOfDay) &&
      (match d.curedDay with
       | some k => decide (c.asOfDay < k)
       | none => true)

-- (b) definite time. (3) accelerated: day after the accelerated due date.
-- (2) not installments: day after the due date. (c) interest defaults are never listed.
def definiteOverdue (c : Case) : Bool :=
  match c.acceleratedDueDay with
  | some a => decide (a + 1 ≤ c.asOfDay)
  | none =>
    if c.principalInInstallments then installmentOverdue c
    else decide (c.dueDay + 1 ≤ c.asOfDay)

/-- Whether the instrument is overdue on `asOfDay`: 1 = overdue, 0 = not. Does NOT cover the effect of being overdue. -/
def isOverdueOnDay (c : Case) : Nat :=
  let b := match c.payable with
    | Payable.onDemand => demandOverdue c
    | Payable.atDefiniteTime => definiteOverdue c
  if b then 1 else 0

#guard isOverdueOnDay ({} : Case) = 0
#guard isOverdueOnDay { asOfDay := 10, demandDay := some 10 } = 0
#guard isOverdueOnDay { asOfDay := 11, demandDay := some 10 } = 1
#guard isOverdueOnDay { asOfDay := 189, isCheck := true, instrumentDay := 100 } = 0
#guard isOverdueOnDay { asOfDay := 190, isCheck := true, instrumentDay := 100 } = 1
#guard isOverdueOnDay { asOfDay := 5, outstandingUnreasonablyLong := true } = 1
#guard isOverdueOnDay { asOfDay := 5, isCheck := true, outstandingUnreasonablyLong := true } = 0
#guard isOverdueOnDay { asOfDay := 50, payable := Payable.atDefiniteTime, dueDay := 50 } = 0
#guard isOverdueOnDay { asOfDay := 51, payable := Payable.atDefiniteTime, dueDay := 50 } = 1
#guard isOverdueOnDay { asOfDay := 30, payable := Payable.atDefiniteTime, dueDay := 50, acceleratedDueDay := some 30 } = 0
#guard isOverdueOnDay { asOfDay := 31, payable := Payable.atDefiniteTime, dueDay := 50, acceleratedDueDay := some 30 } = 1
#guard isOverdueOnDay { asOfDay := 20, payable := Payable.atDefiniteTime, principalInInstallments := true, dueDay := 50, installmentDefaults := [{ defaultDay := 20, curedDay := some 25 }] } = 1
#guard isOverdueOnDay { asOfDay := 25, payable := Payable.atDefiniteTime, principalInInstallments := true, dueDay := 50, installmentDefaults := [{ defaultDay := 20, curedDay := some 25 }] } = 0
#guard isOverdueOnDay { asOfDay := 19, payable := Payable.atDefiniteTime, principalInInstallments := true, dueDay := 50, installmentDefaults := [{ defaultDay := 20 }] } = 0
#guard isOverdueOnDay { asOfDay := 60, payable := Payable.atDefiniteTime, principalInInstallments := true, dueDay := 50 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- demand made, same day (P02): overdue on day after demand
#guard (isOverdueOnDay {asOfDay := 10, demandDay := some 10} == 0)

-- demand made, next day (P02): day after demand
#guard (isOverdueOnDay {asOfDay := 11, demandDay := some 10} == 1)

-- demand made, long after (P02): stays overdue
#guard (isOverdueOnDay {asOfDay := 50, demandDay := some 10} == 1)

-- check day 89 (P03): under 90 days after date
#guard (isOverdueOnDay {asOfDay := 89, isCheck := true} == 0)

-- check day 90 (P03): 90 days after date
#guard (isOverdueOnDay {asOfDay := 90, isCheck := true} == 1)

-- check dated 100, day 191 (P03): 100+90=190, past
#guard (isOverdueOnDay {asOfDay := 191, isCheck := true, instrumentDay := 100} == 1)

-- check dated 100, day 189 (P03): 100+90=190 not yet
#guard (isOverdueOnDay {asOfDay := 189, isCheck := true, instrumentDay := 100} == 0)

-- check, earliest is demand (P01 P02 P03): earliest of the times
#guard (isOverdueOnDay {asOfDay := 21, isCheck := true, demandDay := some 20} == 1)

-- check, earliest is 90 days (P01 P02 P03): 90 days passes before demand
#guard (isOverdueOnDay {asOfDay := 95, isCheck := true, demandDay := some 100} == 1)

-- check, unreasonably long flag ignored (P03 P04): (3) only for non-checks
#guard (isOverdueOnDay {asOfDay := 30, isCheck := true, outstandingUnreasonablyLong := true} == 0)

-- non-check unreasonably long (P04): (3)
#guard (isOverdueOnDay {asOfDay := 30, outstandingUnreasonablyLong := true} == 1)

-- non-check day 500 not unreasonable (P03 P04): 90-day rule only for checks
#guard (isOverdueOnDay {asOfDay := 500} == 0)

-- definite time, due day (P07): overdue on day after due date
#guard (isOverdueOnDay {asOfDay := 100, payable := Payable.atDefiniteTime, dueDay := 100} == 0)

-- definite time, day after due (P07): day after due date
#guard (isOverdueOnDay {asOfDay := 101, payable := Payable.atDefiniteTime, dueDay := 100} == 1)

-- definite time, before due (P07): not yet due
#guard (isOverdueOnDay {asOfDay := 99, payable := Payable.atDefiniteTime, dueDay := 100} == 0)

-- accelerated, day of accelerated due (P08): overdue day after accelerated date
#guard (isOverdueOnDay {asOfDay := 30, payable := Payable.atDefiniteTime, dueDay := 100, acceleratedDueDay := some 30} == 0)

-- accelerated, day after (P08): day after accelerated due date
#guard (isOverdueOnDay {asOfDay := 31, payable := Payable.atDefiniteTime, dueDay := 100, acceleratedDueDay := some 30} == 1)

-- installment default before (P06): no default yet
#guard (isOverdueOnDay {asOfDay := 9, payable := Payable.atDefiniteTime, principalInInstallments := true, dueDay := 100, installmentDefaults := [{defaultDay := 10, curedDay := some 20}]} == 0)

-- installment default day (P06): overdue upon default
#guard (isOverdueOnDay {asOfDay := 10, payable := Payable.atDefiniteTime, principalInInstallments := true, dueDay := 100, installmentDefaults := [{defaultDay := 10, curedDay := some 20}]} == 1)

-- installment day before cure (P06): remains overdue until cured
#guard (isOverdueOnDay {asOfDay := 19, payable := Payable.atDefiniteTime, principalInInstallments := true, dueDay := 100, installmentDefaults := [{defaultDay := 10, curedDay := some 20}]} == 1)

-- installment cure day (P06): cured
#guard (isOverdueOnDay {asOfDay := 20, payable := Payable.atDefiniteTime, principalInInstallments := true, dueDay := 100, installmentDefaults := [{defaultDay := 10, curedDay := some 20}]} == 0)

-- installment uncured (P06): never cured
#guard (isOverdueOnDay {asOfDay := 60, payable := Payable.atDefiniteTime, principalInInstallments := true, dueDay := 100, installmentDefaults := [{defaultDay := 10}]} == 1)

-- installments, no default (P06 P09): no principal default (interest default does not count)
#guard (isOverdueOnDay {asOfDay := 60, payable := Payable.atDefiniteTime, principalInInstallments := true, dueDay := 100} == 0)

-- installments, second default (P06): second uncured default
#guard (isOverdueOnDay {asOfDay := 45, payable := Payable.atDefiniteTime, principalInInstallments := true, dueDay := 100, installmentDefaults := [{defaultDay := 10, curedDay := some 20}, {defaultDay := 40}]} == 1)

end CaliforniaLaw.COM.S3304
