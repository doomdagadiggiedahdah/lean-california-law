/-!
# Commercial Code § 3108

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) A promise or order is “payable on demand” if it (1) states that it is payable on demand or at sight, or otherwise indicates that it is payable at the will of the holder, or (2) does not state any time of payment.

**P02** (b) A promise or order is “payable at a definite time” if it is payable on elapse of a definite period of time after sight or acceptance or at a fixed date or dates or at a time or times readily ascertainable at the time the promise or order is issued, subject to
rights of (1) prepayment, (2) acceleration, (3) extension at the option of the holder, or (4) extension to a further definite time at the option of the maker or acceptor or automatically upon or after a specified act or event.

**P03** (c) If an instrument, payable at a fixed date, is also payable upon demand made before the fixed date, the instrument is payable on demand until the fixed date and, if demand for payment is not made before that date, becomes payable at a definite time on the fixed date.
-/

/-!
## Choices made where the text is open

- P03: if demand was made before the fixed date, the text does not say how the instrument is classified afterwards. I keep it on demand (also after the fixed date).
- P03: "until the fixed date" and "on the fixed date": I treat the fixed day itself as definite time (asOfDay < fixedDay means on demand; asOfDay >= fixedDay means definite time when no demand was made).
- P01/P02: if an instrument both states on demand and also lists a fixed date, I classify it on demand (P01 first); the header asks callers to avoid this except for the P03 case.
- P02: the header only has a flag for an indefinite maker extension; any other indefinite or uncertain term is treated as not definite via the lack of the three time flags.
- P01(a)(2): "does not state any time of payment" is read from statesAnyTimeOfPayment = false, even if other time flags are set (the header does not forbid it).
- P03 instrument on or after the fixed date when demand was made before the fixed date: the section does not say how it is then classified.
- Instrument that both states "on demand" and a fixed date without P03 structure: overlapping classifications not resolved.
-/

/-!
## Points a checker marked as unclear or missing

- P02 does not say what happens when the maker has a right to extend to an indefinite time. The code returns 'neither', which follows fairly from that right being missing from the listed exceptions.
- If demand was made before the fixed date, P03 does not say how to classify the instrument on or after that date. The code keeps it as on demand, which is one fair reading.
- In the P03 branch, the code returns definiteTime on the fixed date even if extensionToIndefiniteTimeAtMakerOption is set. P03 literally says it 'becomes payable at a definite time on the fixed date', so this is defensible.
- Inconsistent inputs (for example, statesAnyTimeOfPayment false together with payableAtFixedDates true) are settled in favor of on demand. The facts do not rule such combinations out.
-/

namespace CaliforniaLaw.COM.S3108

/-- When is a promise or order payable (COM 3108). Days are day numbers on one calendar count. -/
inductive Payability where
  /-- Payable on demand. -/
  | onDemand
  /-- Payable at a definite time. -/
  | definiteTime
  /-- Neither. -/
  | neither
  deriving DecidableEq, Repr

structure Case where
  /-- P01(a)(1): states it is payable on demand or at sight. If the instrument is payable at a fixed date AND on demand before it (P03), set the P03 fields and leave this false. -/
  statesOnDemandOrSight : Bool := false
  /-- P01(a)(1): otherwise indicates payable at the will of the holder (same caveat as above). -/
  payableAtWillOfHolder : Bool := false
  /-- P01(a)(2): states any time of payment. -/
  statesAnyTimeOfPayment : Bool := true
  /-- P02: payable on elapse of a definite period after sight or acceptance. -/
  payableAfterDefinitePeriod : Bool := false
  /-- P02: payable at a fixed date or dates. -/
  payableAtFixedDates : Bool := false
  /-- P02: payable at a time readily ascertainable when issued. -/
  payableAtAscertainableTime : Bool := false
  /-- P02: the maker or acceptor may extend at their option to an indefinite time (not a further definite time, and not automatic upon a specified act or event). -/
  extensionToIndefiniteTimeAtMakerOption : Bool := false
  /-- P03: the fixed date, if payable at a fixed date and also on demand before it. -/
  fixedDay : Option Nat := none
  /-- P03: the instrument is also payable on demand made before the fixed date. -/
  alsoPayableOnDemandBeforeFixedDate : Bool := false
  /-- P03: demand for payment was made before the fixed date. -/
  demandMadeBeforeFixedDate : Bool := false
  /-- P03: the day as of which the question is asked. -/
  asOfDay : Nat := 0
  deriving DecidableEq, Repr

-- (a) "payable on demand" if it (1) states that it is payable on demand or at sight, or
-- otherwise indicates that it is payable at the will of the holder, or (2) does not state any
-- time of payment.
-- (b) "payable at a definite time" if it is payable on elapse of a definite period of time after
-- sight or acceptance or at a fixed date or dates or at a time or times readily ascertainable at
-- the time the promise or order is issued, subject to rights of (1) prepayment, (2) acceleration,
-- (3) extension at the option of the holder, or (4) extension to a further definite time at the
-- option of the maker or acceptor or automatically upon or after a specified act or event.
-- Those four rights do not defeat definite time; an indefinite maker extension does.
def classifyGeneral (c : Case) : Payability :=
  if c.statesOnDemandOrSight || c.payableAtWillOfHolder || !c.statesAnyTimeOfPayment then
    Payability.onDemand
  else if (c.payableAfterDefinitePeriod || c.payableAtFixedDates || c.payableAtAscertainableTime)
      && !c.extensionToIndefiniteTimeAtMakerOption then
    Payability.definiteTime
  else
    Payability.neither

/-- Classification of the instrument as of `asOfDay`. Prepayment, acceleration, holder extension, and extension to a further definite time (P02) do not stop it being definite time; an indefinite maker extension does. -/
-- (c) "If an instrument, payable at a fixed date, is also payable upon demand made before the
-- fixed date, the instrument is payable on demand until the fixed date and, if demand for
-- payment is not made before that date, becomes payable at a definite time on the fixed date."
-- Reading: before the fixed day -> on demand; on or after the fixed day -> definite time unless
-- demand was made before it (then it stays on demand; the text is silent, see questions).
def classify (c : Case) : Payability :=
  match c.fixedDay with
  | some d =>
    if c.alsoPayableOnDemandBeforeFixedDate then
      if c.demandMadeBeforeFixedDate || decide (c.asOfDay < d) then Payability.onDemand
      else Payability.definiteTime
    else classifyGeneral c
  | none => classifyGeneral c

#guard classify {} == Payability.neither
#guard classify { statesOnDemandOrSight := true } == Payability.onDemand
#guard classify { payableAtWillOfHolder := true } == Payability.onDemand
#guard classify { statesAnyTimeOfPayment := false } == Payability.onDemand
#guard classify { payableAtFixedDates := true } == Payability.definiteTime
#guard classify { payableAfterDefinitePeriod := true } == Payability.definiteTime
#guard classify { payableAtAscertainableTime := true } == Payability.definiteTime
#guard classify { payableAtFixedDates := true, extensionToIndefiniteTimeAtMakerOption := true } == Payability.neither
#guard classify { payableAtFixedDates := true, fixedDay := some 100, alsoPayableOnDemandBeforeFixedDate := true, asOfDay := 99 } == Payability.onDemand
#guard classify { payableAtFixedDates := true, fixedDay := some 100, alsoPayableOnDemandBeforeFixedDate := true, asOfDay := 100 } == Payability.definiteTime
#guard classify { payableAtFixedDates := true, fixedDay := some 100, alsoPayableOnDemandBeforeFixedDate := true, asOfDay := 101 } == Payability.definiteTime
#guard classify { payableAtFixedDates := true, fixedDay := some 100, alsoPayableOnDemandBeforeFixedDate := true, demandMadeBeforeFixedDate := true, asOfDay := 150 } == Payability.onDemand
#guard classify { payableAtFixedDates := true, fixedDay := some 100, asOfDay := 50 } == Payability.definiteTime

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- states on demand (P01): (a)(1)
#guard (classify {statesOnDemandOrSight := true} == Payability.onDemand)

-- at will of holder (P01): (a)(1)
#guard (classify {payableAtWillOfHolder := true} == Payability.onDemand)

-- no time of payment (P01): (a)(2)
#guard (classify {statesAnyTimeOfPayment := false} == Payability.onDemand)

-- definite period after sight (P02): (b)
#guard (classify {payableAfterDefinitePeriod := true} == Payability.definiteTime)

-- fixed date (P02): (b)
#guard (classify {payableAtFixedDates := true} == Payability.definiteTime)

-- ascertainable time (P02): (b)
#guard (classify {payableAtAscertainableTime := true} == Payability.definiteTime)

-- fixed date with indefinite maker extension (P01 P02): states a time, not on demand, and extension not among permitted rights
#guard (classify {payableAtFixedDates := true, extensionToIndefiniteTimeAtMakerOption := true} == Payability.neither)

-- states a time but not definite (P01 P02): states time but none of (b) forms and not on demand
#guard (classify {} == Payability.neither)

-- P03 day before fixed date (P03): payable on demand until the fixed date
#guard (classify {payableAtFixedDates := true, fixedDay := some 100, alsoPayableOnDemandBeforeFixedDate := true, asOfDay := 99} == Payability.onDemand)

-- P03 well before fixed date (P03): before fixed date
#guard (classify {payableAtFixedDates := true, fixedDay := some 100, alsoPayableOnDemandBeforeFixedDate := true, asOfDay := 10} == Payability.onDemand)

-- P03 on fixed date, no demand (P03): becomes definite time on the fixed date
#guard (classify {payableAtFixedDates := true, fixedDay := some 100, alsoPayableOnDemandBeforeFixedDate := true, demandMadeBeforeFixedDate := false, asOfDay := 100} == Payability.definiteTime)

-- P03 after fixed date, no demand (P03): after fixed date with no demand
#guard (classify {payableAtFixedDates := true, fixedDay := some 100, alsoPayableOnDemandBeforeFixedDate := true, demandMadeBeforeFixedDate := false, asOfDay := 101} == Payability.definiteTime)

end CaliforniaLaw.COM.S3108
