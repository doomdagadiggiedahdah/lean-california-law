/-!
# Commercial Code § 4303

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 39 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) Any knowledge, notice, or stop-payment order received by, legal process served upon, or setoff exercised by a payor bank comes too late to terminate, suspend, or modify the bank’s right or duty to pay an item or to charge its customer’s account for the item if the knowledge, notice, stop-payment order, or legal process is received or served and a reasonable time for the bank to act thereon expires or the setoff is exercised after the earliest of the following:

**P02** (1) The bank accepts or certifies the item.

**P03** (2) The bank pays the item in cash.

**P04** (3) The bank settles for the item without having a right to revoke the settlement under statute, clearing house rule, or agreement.

**P05** (4) The bank becomes accountable for the amount of the item under Section 4302 dealing with the payor bank’s responsibility for late return of items.

**P06** (5) With
respect to checks, a cutoff hour no earlier than one hour after the opening of the next banking day after the banking day on which the bank received the check and no later than the close of that next banking day or, if no cutoff hour is fixed, the close of the next banking day after the banking day on which the bank received the check.

**P07** (b) Subject to subdivision (a), items may be accepted, paid, certified, or charged to the indicated account of its customer in any order.
-/

/-!
## Choices made where the text is open

- The header says the event counts only if "received before" the earliest event, but P01 only requires that the reasonable time expire (or setoff be exercised) after it. I followed P01: too late when event + reasonable time is strictly after the earliest event, regardless of when received. Please confirm.
- "received or served and a reasonable time ... expires or the setoff is exercised": the grouping of "and"/"or" is not fully clear; I read it as two alternatives (notice-type events use the expiry of reasonable time; setoff uses its exercise time).
- "After" is read as strictly after; expiry exactly at the earliest event is not too late.
- What counts as a "reasonable time" and the cutoff hour minute are supplied by the asker.
- If the check cutoff is absent or the item is not a check, item (5) is ignored.
- The reasonable time expires (or the setoff is exercised) in exactly the same minute as the earliest listed event: "after" could mean strictly later, but at minute granularity the order is not clear.
- The event is received after the earliest listed event: P01 makes it too late, but the header says the event "counts only if received before" the earliest event, which could be read the other way.
- An item that is a check but has no cutoff minute supplied (`checkCutoffMinute := none`).
-/

/-!
## Points a checker marked as unclear or missing

- P01 'after the earliest' is read as strictly after (t > e); an expiry at the same minute as the earliest milestone is not too late. That is a fair reading of 'after'.
- P06 cutoff-hour limits (no earlier than one hour after opening, no later than close of the next banking day) and the fallback when no cutoff hour is fixed are not checked; the asker supplies checkCutoffMinute. A check with checkCutoffMinute = none is treated as having no milestone (5), although the statute always supplies one (close of the next banking day).
- P07 (order of payment) is not modeled.
-/

namespace CaliforniaLaw.COM.S4303

/-- Facts about one item and one late-arriving knowledge, notice, stop-payment order, legal
process or setoff. All times are minutes counted on one common clock chosen by the asker. -/
structure Case where
  /-- Minute at which the bank received the knowledge/notice/stop-payment order/legal process,
  or at which the setoff was exercised (P01). -/
  eventMinute : Nat := 0
  /-- Minutes a reasonable time for the bank to act on the event lasts (P01). The event
  counts only if received before, and this time expires after, the earliest listed event. -/
  reasonableTimeMinutes : Nat := 0
  /-- True if the event is a setoff (then only the exercise time matters, not a reasonable
  time to act) (P01). -/
  isSetoff : Bool := false
  /-- Minute the bank accepted or certified the item, if it did (P02). -/
  acceptedOrCertifiedMinute : Option Nat := none
  /-- Minute the bank paid the item in cash, if it did (P03). -/
  paidInCashMinute : Option Nat := none
  /-- Minute the bank settled for the item without a right to revoke the settlement under
  statute, clearing house rule or agreement, if it did (P04). -/
  finalSettlementMinute : Option Nat := none
  /-- Minute the bank became accountable for the item under Section 4302 (late return), if
  it did (P05). -/
  accountableMinute : Option Nat := none
  /-- The item is a check (P06). -/
  isCheck : Bool := false
  /-- Minute of the cutoff hour for checks (P06): fixed no earlier than one hour after the
  opening of, and no later than the close of, the next banking day after the day the bank
  received the check; or, if no cutoff hour is fixed, the close of that next banking day.
  The asker supplies the resulting minute. -/
  checkCutoffMinute : Option Nat := none
  deriving DecidableEq, Repr

/-- Smaller of two optional minutes, ignoring absent ones. -/
def minOpt (a b : Option Nat) : Option Nat :=
  match a, b with
  | none, x => x
  | x, none => x
  | some x, some y => some (min x y)

/- "after the earliest of the following: (1) The bank accepts or certifies the item. (2) The
bank pays the item in cash. (3) The bank settles for the item without having a right to revoke
the settlement ... (4) The bank becomes accountable for the amount of the item under Section
4302 ... (5) With respect to checks, a cutoff hour ... or, if no cutoff hour is fixed, the close
of the next banking day ..." The cutoff (5) counts only for checks. -/
def earliestEvent (c : Case) : Option Nat :=
  minOpt
    (minOpt (minOpt c.acceptedOrCertifiedMinute c.paidInCashMinute)
            (minOpt c.finalSettlementMinute c.accountableMinute))
    (if c.isCheck then c.checkCutoffMinute else none)

/-- Answer 1 if the event comes too late to terminate, suspend or modify the bank's right or
duty to pay the item or charge the customer's account (P01), else 0. Does NOT cover
Section 4302 liability, or the order in which items may be paid (P07). -/
/- "... comes too late ... if the knowledge, notice, stop-payment order, or legal process is
received or served and a reasonable time for the bank to act thereon expires or the setoff is
exercised after the earliest of the following" -- the moment tested is the end of the
reasonable time (event + reasonable time), or for a setoff the exercise moment; it must be
strictly after the earliest event. With no listed event, nothing comes too late. -/
def comesTooLate (c : Case) : Nat :=
  match earliestEvent c with
  | none => 0
  | some e =>
    let t := if c.isSetoff then c.eventMinute else c.eventMinute + c.reasonableTimeMinutes
    if t > e then 1 else 0

#guard comesTooLate { eventMinute := 50, reasonableTimeMinutes := 50, acceptedOrCertifiedMinute := some 100 } == 0
#guard comesTooLate { eventMinute := 50, reasonableTimeMinutes := 51, acceptedOrCertifiedMinute := some 100 } == 1
#guard comesTooLate { eventMinute := 50, reasonableTimeMinutes := 49, acceptedOrCertifiedMinute := some 100 } == 0
#guard comesTooLate { eventMinute := 100, isSetoff := true, paidInCashMinute := some 100 } == 0
#guard comesTooLate { eventMinute := 101, isSetoff := true, paidInCashMinute := some 100 } == 1
#guard comesTooLate { eventMinute := 500 } == 0
#guard comesTooLate { eventMinute := 150, checkCutoffMinute := some 100 } == 0
#guard comesTooLate { eventMinute := 150, isCheck := true, checkCutoffMinute := some 100 } == 1
#guard comesTooLate { eventMinute := 150, paidInCashMinute := some 300, accountableMinute := some 100 } == 1
#guard comesTooLate { eventMinute := 100, reasonableTimeMinutes := 10, finalSettlementMinute := some 109, paidInCashMinute := some 400 } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no listed event at all (P01): nothing to come too late after
#guard (comesTooLate {eventMinute := 100, reasonableTimeMinutes := 10} == 0)

-- acceptance at 200, time expires 150 (P01 P02): reasonable time expires before acceptance
#guard (comesTooLate {eventMinute := 100, reasonableTimeMinutes := 50, acceptedOrCertifiedMinute := some 200} == 0)

-- acceptance at 200, time expires 201 (P01 P02): expires one minute after acceptance
#guard (comesTooLate {eventMinute := 100, reasonableTimeMinutes := 101, acceptedOrCertifiedMinute := some 200} == 1)

-- acceptance at 200, time expires 199 (P01 P02): expires one minute before acceptance
#guard (comesTooLate {eventMinute := 100, reasonableTimeMinutes := 99, acceptedOrCertifiedMinute := some 200} == 0)

-- cash payment before time expires (P01 P03): expires 130, after cash payment at 120
#guard (comesTooLate {eventMinute := 100, reasonableTimeMinutes := 30, paidInCashMinute := some 120} == 1)

-- final settlement 120, expires 121 (P01 P04): one minute after final settlement
#guard (comesTooLate {eventMinute := 100, reasonableTimeMinutes := 21, finalSettlementMinute := some 120} == 1)

-- final settlement 120, expires 119 (P01 P04): one minute before final settlement
#guard (comesTooLate {eventMinute := 100, reasonableTimeMinutes := 19, finalSettlementMinute := some 120} == 0)

-- earliest is accountability (P01 P04 P05): earliest of the events (140) governs; expires 150
#guard (comesTooLate {eventMinute := 100, reasonableTimeMinutes := 50, finalSettlementMinute := some 500, accountableMinute := some 140} == 1)

-- only late final settlement (P01 P04): expires 150, before 500
#guard (comesTooLate {eventMinute := 100, reasonableTimeMinutes := 50, finalSettlementMinute := some 500} == 0)

-- check cutoff passed (P01 P06): check cutoff at 140, expires 150
#guard (comesTooLate {eventMinute := 100, reasonableTimeMinutes := 50, isCheck := true, checkCutoffMinute := some 140} == 1)

-- check cutoff not reached (P01 P06): expires 130, before cutoff
#guard (comesTooLate {eventMinute := 100, reasonableTimeMinutes := 30, isCheck := true, checkCutoffMinute := some 140} == 0)

-- cutoff ignored for non-check (P01 P06): (5) applies only to checks
#guard (comesTooLate {eventMinute := 100, reasonableTimeMinutes := 50, isCheck := false, checkCutoffMinute := some 140} == 0)

-- setoff after acceptance (P01 P02): setoff exercised after acceptance
#guard (comesTooLate {eventMinute := 201, isSetoff := true, acceptedOrCertifiedMinute := some 200} == 1)

-- setoff before acceptance, long reasonable time (P01 P02): setoff timing is by exercise, not reasonable time
#guard (comesTooLate {eventMinute := 199, reasonableTimeMinutes := 1000, isSetoff := true, acceptedOrCertifiedMinute := some 200} == 0)

-- setoff after accountability (P01 P05): exercised after earliest event
#guard (comesTooLate {eventMinute := 150, isSetoff := true, accountableMinute := some 140, finalSettlementMinute := some 300} == 1)

-- several events, earliest cash 250, expires 260 (P01 P02 P03 P06): earliest is 250
#guard (comesTooLate {eventMinute := 100, reasonableTimeMinutes := 160, acceptedOrCertifiedMinute := some 300, paidInCashMinute := some 250, isCheck := true, checkCutoffMinute := some 400} == 1)

-- several events, expires 240 (P01 P02 P03 P06): expires before earliest event 250
#guard (comesTooLate {eventMinute := 100, reasonableTimeMinutes := 140, acceptedOrCertifiedMinute := some 300, paidInCashMinute := some 250, isCheck := true, checkCutoffMinute := some 400} == 0)

end CaliforniaLaw.COM.S4303
