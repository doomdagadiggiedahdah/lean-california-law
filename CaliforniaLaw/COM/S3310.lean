/-!
# Commercial Code § 3310

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) Unless otherwise agreed, if a certified check, cashier’s check, or teller’s check is taken for an obligation, the obligation is discharged to the same extent discharge would result if an amount of money equal to the amount of the instrument were taken in payment of the obligation.

**P02** Discharge of the obligation does not affect any liability that the obligor may have as an indorser of the instrument.

**P03** (b) Unless otherwise agreed and except as provided in subdivision (a), if a note
or an uncertified check is taken for an obligation, the obligation is suspended to the same extent the obligation would be discharged if an amount of money equal to the amount of the instrument were taken, and the following rules apply:

**P04** (1) In the case of an uncertified check, suspension of the obligation continues until dishonor of the check or until it is paid or certified.

**P05** Payment or certification of the check results in discharge of the obligation to the extent of the amount of the check.

**P06** (2) In the case of a note, suspension of the obligation continues until dishonor of the note or until it is paid.

**P07** Payment of the note results in discharge of the obligation to the extent of the payment.

**P08** (3) Except as provided in paragraph (4), if the check or note is dishonored and the obligee of the obligation for which the
instrument was taken is the person entitled to enforce the instrument, the obligee may enforce either the instrument or the obligation.

**P09** In the case of an instrument of a third person which is negotiated to the obligee by the obligor, discharge of the obligor on the instrument also discharges the obligation.

**P10** (4) If the person entitled to enforce the instrument taken for an obligation is a person other than the obligee, the obligee may not enforce the obligation to the extent the obligation is suspended.

**P11** If the obligee is the person entitled to enforce the instrument but no longer has possession of it because it was lost, stolen, or destroyed, the obligation may not be enforced to the extent of the amount payable on the instrument, and to that extent the obligee’s rights against the obligor are limited to enforcement of the instrument.

**P12** (c) If an instrument other than one described
in subdivision (a) or (b) is taken for an obligation, the effect is (1) that stated in subdivision (a) if the instrument is one on which a bank is liable as maker or acceptor, or (2) that stated in subdivision (b) in any other case.
-/

/-!
## Choices made where the text is open

- P09: the text says discharge of the obligor on a third person's instrument "also discharges the obligation" without giving the extent. Modelled as the instrument amount, capped at the obligation, for suspension-type instruments in any status.
- P10: "to the extent the obligation is suspended" after dishonor is unclear, since P04/P06 say suspension ends on dishonor. Modelled: if another person is entitled to enforce, the instrument amount (capped at the obligation) stays unenforceable by the obligee.
- P11: the lost/stolen/destroyed rule is applied only after dishonor (before dishonor the obligation is already suspended). It is also reported as suspended.
- P03/P07: for a note or other non-check instrument, payment discharges the amount actually paid (paidCents, capped at the obligation); for an uncertified check, payment or certification discharges the amount of the check. A "certified" status on a note or other instrument is treated as still outstanding.
- P12: "other instrument" kinds are mapped via the header's otherBankLiable (discharge) and otherInstrument (suspension). Partial payment of a check is not modelled (header has no fact for it).
- P02: indorser liability is not modelled.
- If the instrument amount exceeds the obligation, the excess is ignored (discharge capped at the obligation); the text does not say.
- When the parties "agreed otherwise", the section does not say what the discharged/suspended/enforceable amounts are.
- Whether the part of the obligation exceeding the instrument amount (e.g. 60000 check for 100000 obligation) counts as "enforceable" before dishonor.
- After dishonor where a person other than the obligee is entitled to enforce (P10), whether the obligation is still "suspended" and by how much.
- P09: how much of the obligation is discharged when the obligor is discharged on a third person's instrument, and how that interacts with dishonor.
- A paid uncertified check where paidCents differs from the instrument amount (P05 speaks of "amount of the check").
- Lost/stolen instrument after dishonor: whether enforcement of the obligation is barred entirely or only to the amount payable.
-/

/-!
## Points a checker marked as unclear or missing

- P09 sits inside paragraph (3), which deals with dishonor. The code applies third-party discharge whatever the instrument's status, and only up to min(obligation, instrument amount). P09 just says 'also discharges the obligation' with no amount. Both choices are defensible.
- P10 and P11 say the obligation can't be enforced 'to the extent suspended' or 'to the extent of the amount payable'. After dishonor, the code keeps the instrument's amount (capped at the obligation) unenforceable. That is a fair reading.
- for a note, any payment (Status.paid) ends the suspension and discharges only the amount paid (P07), so the unpaid balance becomes enforceable. Whether a partial payment counts as 'paid' for P06 isn't clear.
- 'unless otherwise agreed' is one Bool that gives zero discharge and zero suspension. What the parties actually agreed can't be expressed, and it would change the amounts.
-/

namespace CaliforniaLaw.COM.S3310

/-- Kind of instrument taken for the obligation (P01, P03, P12). -/
inductive Kind where
  /-- Certified check (P01). -/
  | certifiedCheck
  /-- Cashier's check (P01). -/
  | cashiersCheck
  /-- Teller's check (P01). -/
  | tellersCheck
  /-- Uncertified check (P03). -/
  | uncertifiedCheck
  /-- Note (P03). -/
  | note
  /-- Another instrument on which a bank is liable as maker or acceptor (P12). -/
  | otherBankLiable
  /-- Any other instrument (P12). -/
  | otherInstrument
  deriving DecidableEq, Repr

/-- What has happened to the instrument. -/
inductive Status where
  /-- Not yet paid, certified, or dishonored (P04, P06). -/
  | outstanding
  /-- Dishonored (P04, P06, P08). -/
  | dishonored
  /-- Paid (P05, P07). -/
  | paid
  /-- Uncertified check later certified (P05). -/
  | certified
  deriving DecidableEq, Repr

/-- Who is entitled to enforce the instrument (P08, P10). -/
inductive Enforcer where
  /-- The obligee of the obligation (P08). -/
  | obligee
  /-- A person other than the obligee (P10). -/
  | otherPerson
  deriving DecidableEq, Repr

/-- One obligation paid by an instrument. -/
structure Case where
  /-- Kind of instrument (P01, P03, P12). -/
  kind : Kind := Kind.otherInstrument
  /-- Parties agreed otherwise than this section provides (P01, P03). -/
  agreedOtherwise : Bool := false
  /-- Amount of the obligation, in cents. -/
  obligationCents : Nat := 0
  /-- Face amount of the instrument, in cents (P01, P03). -/
  instrumentCents : Nat := 0
  /-- Current status of the instrument. -/
  status : Status := Status.outstanding
  /-- Amount actually paid on the instrument, in cents (P07). -/
  paidCents : Nat := 0
  /-- Who is entitled to enforce the instrument (P08, P10). -/
  enforcer : Enforcer := Enforcer.obligee
  /-- The obligee is the person entitled to enforce but lost, had stolen, or had destroyed the instrument (P11). -/
  instrumentLostStolenDestroyed : Bool := false
  /-- The instrument is of a third person and was negotiated to the obligee by the obligor (P09). -/
  thirdPartyInstrumentNegotiatedByObligor : Bool := false
  /-- The obligor has been discharged on that instrument (P09). -/
  obligorDischargedOnInstrument : Bool := false
  deriving DecidableEq, Repr

-- Helper. P01 and P12(1): certified, cashier's, teller's checks, and other instruments on which a
-- bank is liable as maker or acceptor, are treated as money (discharge).
def isDischargeKind (k : Kind) : Bool :=
  match k with
  | Kind.certifiedCheck => true
  | Kind.cashiersCheck => true
  | Kind.tellersCheck => true
  | Kind.otherBankLiable => true
  | Kind.uncertifiedCheck => false
  | Kind.note => false
  | Kind.otherInstrument => false

-- Helper. "an amount of money equal to the amount of the instrument": the instrument amount, capped
-- at the obligation (a discharge cannot exceed the obligation).
def equalAmount (c : Case) : Nat :=
  min c.obligationCents c.instrumentCents

-- Helper. P09: "In the case of an instrument of a third person which is negotiated to the obligee by
-- the obligor, discharge of the obligor on the instrument also discharges the obligation."
def thirdPartyDischarge (c : Case) : Bool :=
  c.thirdPartyInstrumentNegotiatedByObligor && c.obligorDischargedOnInstrument

-- Helper. Is the suspension (P03) still in force for a suspension-kind instrument?
-- P04/P06: suspension continues "until dishonor ... or until it is paid" (check: or certified).
-- P10: if another person is entitled to enforce, the obligee "may not enforce the obligation to the
-- extent the obligation is suspended". P11: lost/stolen/destroyed instrument, obligation may not be
-- enforced to the extent of the amount payable on the instrument.
def stillSuspended (c : Case) : Bool :=
  match c.status with
  | Status.outstanding => true
  | Status.certified => !(c.kind == Kind.uncertifiedCheck)
  | Status.paid => false
  | Status.dishonored => c.enforcer == Enforcer.otherPerson || c.instrumentLostStolenDestroyed

/-- Cents of the obligation discharged (extinguished) by the instrument at this point. Does not cover the obligor's separate liability as indorser (P02). -/
-- P01: "Unless otherwise agreed, if a certified check, cashier's check, or teller's check is taken for an
-- obligation, the obligation is discharged to the same extent discharge would result if an amount of
-- money equal to the amount of the instrument were taken in payment of the obligation."
-- P05: "Payment or certification of the check results in discharge of the obligation to the extent of
-- the amount of the check." P07: "Payment of the note results in discharge ... to the extent of the payment."
-- P12: other instrument: bank liable as maker or acceptor -> (a), otherwise -> (b).
def dischargedCents (c : Case) : Nat :=
  if c.agreedOtherwise then 0
  else if isDischargeKind c.kind then equalAmount c
  else if thirdPartyDischarge c then equalAmount c
  else
    match c.status with
    | Status.paid =>
        if c.kind == Kind.uncertifiedCheck then equalAmount c
        else min c.obligationCents c.paidCents
    | Status.certified =>
        if c.kind == Kind.uncertifiedCheck then equalAmount c else 0
    | _ => 0

/-- Cents of the obligation currently suspended (not discharged, not enforceable while suspension lasts). Does not cover indorser liability. -/
-- P03: "Unless otherwise agreed and except as provided in subdivision (a), if a note or an uncertified
-- check is taken for an obligation, the obligation is suspended to the same extent the obligation would
-- be discharged if an amount of money equal to the amount of the instrument were taken".
def suspendedCents (c : Case) : Nat :=
  if c.agreedOtherwise || isDischargeKind c.kind || thirdPartyDischarge c then 0
  else if stillSuspended c then equalAmount c
  else 0

/-- Cents of the obligation the obligee may enforce as the obligation itself (rather than only through the instrument) at this point. -/
-- P08: "if the check or note is dishonored and the obligee ... is the person entitled to enforce the
-- instrument, the obligee may enforce either the instrument or the obligation."
-- Remaining obligation = obligation less what is discharged less what is suspended.
def enforceableObligationCents (c : Case) : Nat :=
  c.obligationCents - dischargedCents c - suspendedCents c

#guard dischargedCents ({ kind := Kind.cashiersCheck, obligationCents := 10000, instrumentCents := 10000 } : Case) = 10000
#guard enforceableObligationCents ({ kind := Kind.cashiersCheck, obligationCents := 10000, instrumentCents := 10000 } : Case) = 0
#guard dischargedCents ({ kind := Kind.tellersCheck, obligationCents := 10000, instrumentCents := 9999 } : Case) = 9999
#guard enforceableObligationCents ({ kind := Kind.tellersCheck, obligationCents := 10000, instrumentCents := 9999 } : Case) = 1
#guard dischargedCents ({ kind := Kind.certifiedCheck, obligationCents := 10000, instrumentCents := 10001 } : Case) = 10000
#guard dischargedCents ({ kind := Kind.otherBankLiable, obligationCents := 10000, instrumentCents := 10000 } : Case) = 10000
#guard dischargedCents ({ kind := Kind.cashiersCheck, agreedOtherwise := true, obligationCents := 10000, instrumentCents := 10000 } : Case) = 0
#guard enforceableObligationCents ({ kind := Kind.cashiersCheck, agreedOtherwise := true, obligationCents := 10000, instrumentCents := 10000 } : Case) = 10000
#guard suspendedCents ({ kind := Kind.uncertifiedCheck, obligationCents := 10000, instrumentCents := 10000 } : Case) = 10000
#guard dischargedCents ({ kind := Kind.uncertifiedCheck, obligationCents := 10000, instrumentCents := 10000 } : Case) = 0
#guard enforceableObligationCents ({ kind := Kind.uncertifiedCheck, obligationCents := 10000, instrumentCents := 10000 } : Case) = 0
#guard dischargedCents ({ kind := Kind.uncertifiedCheck, obligationCents := 10000, instrumentCents := 10000, status := Status.paid } : Case) = 10000
#guard suspendedCents ({ kind := Kind.uncertifiedCheck, obligationCents := 10000, instrumentCents := 10000, status := Status.paid } : Case) = 0
#guard dischargedCents ({ kind := Kind.uncertifiedCheck, obligationCents := 10000, instrumentCents := 10000, status := Status.certified } : Case) = 10000
#guard suspendedCents ({ kind := Kind.note, obligationCents := 10000, instrumentCents := 10000, status := Status.dishonored } : Case) = 0
#guard enforceableObligationCents ({ kind := Kind.note, obligationCents := 10000, instrumentCents := 10000, status := Status.dishonored } : Case) = 10000
#guard enforceableObligationCents ({ kind := Kind.note, obligationCents := 10000, instrumentCents := 10000, status := Status.dishonored, enforcer := Enforcer.otherPerson } : Case) = 0
#guard enforceableObligationCents ({ kind := Kind.note, obligationCents := 10000, instrumentCents := 10000, status := Status.dishonored, instrumentLostStolenDestroyed := true } : Case) = 0
#guard dischargedCents ({ kind := Kind.note, obligationCents := 10000, instrumentCents := 10000, status := Status.paid, paidCents := 4000 } : Case) = 4000
#guard enforceableObligationCents ({ kind := Kind.note, obligationCents := 10000, instrumentCents := 10000, status := Status.paid, paidCents := 4000 } : Case) = 6000
#guard dischargedCents ({ kind := Kind.note, obligationCents := 10000, instrumentCents := 10000, thirdPartyInstrumentNegotiatedByObligor := true, obligorDischargedOnInstrument := true } : Case) = 10000
#guard dischargedCents ({ kind := Kind.otherInstrument, obligationCents := 10000, instrumentCents := 10000 } : Case) = 0
#guard suspendedCents ({ kind := Kind.otherInstrument, obligationCents := 10000, instrumentCents := 10000 } : Case) = 10000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- certified check equal amount discharges (P01): same as taking equal money: full discharge
#guard (dischargedCents {kind := Kind.certifiedCheck, obligationCents := 100000, instrumentCents := 100000} == 100000)

-- certified check nothing suspended (P01): subdivision (a) discharges, does not suspend
#guard (suspendedCents {kind := Kind.certifiedCheck, obligationCents := 100000, instrumentCents := 100000} == 0)

-- cashier's check smaller than obligation (P01): money of 60000 would discharge 60000
#guard (dischargedCents {kind := Kind.cashiersCheck, obligationCents := 100000, instrumentCents := 60000} == 60000)

-- teller's check larger than obligation (P01): money of 150000 discharges the whole 100000 obligation, no more
#guard (dischargedCents {kind := Kind.tellersCheck, obligationCents := 100000, instrumentCents := 150000} == 100000)

-- uncertified check outstanding suspends (P03 P04): suspended to the extent equal money would discharge, until dishonor/payment/certification
#guard (suspendedCents {kind := Kind.uncertifiedCheck, obligationCents := 100000, instrumentCents := 100000, status := Status.outstanding} == 100000)

-- uncertified check outstanding not discharged (P03 P04): only suspended, not discharged, before payment
#guard (dischargedCents {kind := Kind.uncertifiedCheck, obligationCents := 100000, instrumentCents := 100000, status := Status.outstanding} == 0)

-- uncertified check outstanding not enforceable (P03 P04): whole obligation suspended
#guard (enforceableObligationCents {kind := Kind.uncertifiedCheck, obligationCents := 100000, instrumentCents := 100000, status := Status.outstanding} == 0)

-- uncertified check smaller, outstanding (P03 P04): suspended to extent of instrument amount
#guard (suspendedCents {kind := Kind.uncertifiedCheck, obligationCents := 100000, instrumentCents := 60000, status := Status.outstanding} == 60000)

-- uncertified check paid discharges (P05): payment discharges to extent of amount of check
#guard (dischargedCents {kind := Kind.uncertifiedCheck, obligationCents := 100000, instrumentCents := 100000, status := Status.paid, paidCents := 100000} == 100000)

-- uncertified check paid nothing suspended (P04 P05): suspension ends on payment
#guard (suspendedCents {kind := Kind.uncertifiedCheck, obligationCents := 100000, instrumentCents := 100000, status := Status.paid, paidCents := 100000} == 0)

-- uncertified check certified discharges (P05): certification discharges to extent of check
#guard (dischargedCents {kind := Kind.uncertifiedCheck, obligationCents := 100000, instrumentCents := 100000, status := Status.certified} == 100000)

-- uncertified check dishonored, obligee enforces obligation (P04 P08): after dishonor obligee entitled to enforce may enforce the obligation
#guard (enforceableObligationCents {kind := Kind.uncertifiedCheck, obligationCents := 100000, instrumentCents := 100000, status := Status.dishonored, enforcer := Enforcer.obligee} == 100000)

-- uncertified check dishonored, not discharged (P04 P08): dishonor does not discharge
#guard (dischargedCents {kind := Kind.uncertifiedCheck, obligationCents := 100000, instrumentCents := 100000, status := Status.dishonored} == 0)

-- note outstanding suspends (P03 P06): note suspends until dishonor or payment
#guard (suspendedCents {kind := Kind.note, obligationCents := 100000, instrumentCents := 100000, status := Status.outstanding} == 100000)

-- note partly paid (P07): payment of note discharges to the extent of the payment
#guard (dischargedCents {kind := Kind.note, obligationCents := 100000, instrumentCents := 100000, status := Status.paid, paidCents := 40000} == 40000)

-- note fully paid (P07): discharge to extent of payment
#guard (dischargedCents {kind := Kind.note, obligationCents := 100000, instrumentCents := 100000, status := Status.paid, paidCents := 100000} == 100000)

-- note dishonored, obligee enforces (P06 P08): obligee may enforce either instrument or obligation
#guard (enforceableObligationCents {kind := Kind.note, obligationCents := 100000, instrumentCents := 100000, status := Status.dishonored, enforcer := Enforcer.obligee} == 100000)

-- other instrument with bank liable (P12 P01): bank liable as maker/acceptor gets effect of (a)
#guard (dischargedCents {kind := Kind.otherBankLiable, obligationCents := 100000, instrumentCents := 100000} == 100000)

-- other instrument suspends (P12 P03): any other instrument gets effect of (b)
#guard (suspendedCents {kind := Kind.otherInstrument, obligationCents := 100000, instrumentCents := 100000, status := Status.outstanding} == 100000)

-- other instrument not discharged (P12 P03): (b) suspends rather than discharges
#guard (dischargedCents {kind := Kind.otherInstrument, obligationCents := 100000, instrumentCents := 100000, status := Status.outstanding} == 0)

-- outstanding, other person enforcer (P10): obligee may not enforce obligation to the extent suspended
#guard (enforceableObligationCents {kind := Kind.uncertifiedCheck, obligationCents := 100000, instrumentCents := 100000, status := Status.outstanding, enforcer := Enforcer.otherPerson} == 0)

-- note lost by obligee (P11): obligation not enforceable to extent of amount payable on instrument
#guard (enforceableObligationCents {kind := Kind.note, obligationCents := 100000, instrumentCents := 100000, status := Status.outstanding, instrumentLostStolenDestroyed := true} == 0)

end CaliforniaLaw.COM.S3310
