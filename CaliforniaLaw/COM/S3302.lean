/-!
# Commercial Code § 3302

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) Subject to subdivision (c) and subdivision (d) of Section 3106, “holder in due course” means the holder of an instrument if both of the following apply:

**P02** (1) The instrument when issued or negotiated to the holder does not bear such apparent evidence of forgery or alteration or is not otherwise so irregular or incomplete as to call into question its authenticity.

**P03** (2) The holder took the instrument (A) for value,

**P04** (B) in good faith, (C) without notice that the instrument is overdue or has been dishonored or that there is an uncured default with respect to payment of another instrument issued as part of the same series, (D) without notice that the instrument contains an unauthorized signature or has been altered, (E) without notice of any claim to the instrument described in Section 3306, and (F) without notice that any party has a defense or claim in recoupment described in subdivision (a) of Section 3305.

**P05** (b) Notice of discharge of a party, other than discharge in an insolvency proceeding, is not notice of a defense under subdivision (a), but discharge is effective against a person who became a holder in due course with notice of the discharge.

**P06** Public filing or recording of a document does not of itself constitute notice of a defense, claim in recoupment, or claim to the instrument.

**P07** (c) Except to the extent a transferor or predecessor in interest has rights as a holder in due course, a person does not acquire rights of a holder in due course of an instrument taken (1) by legal process or by purchase in an execution, bankruptcy, or creditor’s sale or similar proceeding, (2) by purchase as part of a bulk transaction not in ordinary course of business of the transferor, or (3) as the successor in interest to an estate or other organization.

**P08** (d) If, under paragraph (1) of subdivision (a) of Section 3303, the promise of performance that is the consideration for an instrument has been partially performed, the holder may assert rights as a holder in due course of the instrument only to the fraction of the amount payable under the instrument equal to the value of the partial performance divided by the value of the promised performance.

**P09** (e) If (1) the
person entitled to enforce an instrument has only a security interest in the instrument and (2) the person obliged to pay the instrument has a defense, claim in recoupment, or claim to the instrument that may be asserted against the person who granted the security interest, the person entitled to enforce the instrument may assert rights as a holder in due course only to an amount payable under the instrument which, at the time of enforcement of the instrument, does not exceed the amount of the unpaid obligation secured.

**P10** (f) To be effective, notice shall be received at a time and in a manner that gives a reasonable opportunity to act on it.

**P11** (g) This section is subject to any law limiting status as a holder in due course in particular classes of transactions.
-/

/-!
## Choices made where the text is open

- P01: "Subject to subdivision (c) and subdivision (d) of Section 3106" could mean (c) of this section plus 3106(d), or only 3106 (c) and (d). Section 3106 is not in the files. I modelled this section's own subdivision (c) only and did not model any 3106 limit.
- P07: "Except to the extent a transferor ... has rights as a holder in due course": I read it as all-or-nothing (the taker qualifies only if the transferor is an HDC), not a partial extent.
- P08/P09: I apply both the partial-performance fraction and the security-interest cap together (the smaller result). The text does not say how they combine.
- P08: If the promised performance value is 0, I return 0. A person should confirm.
- P05: Notice of discharge is not a defense notice, but "discharge is effective against a person who became a holder in due course with notice of the discharge". That effect on the amount is not modelled (no header field for it).
- P11: Which laws limit holder-in-due-course status is not in the section; the header supplies it as one boolean.
- Header: no field for whether the holder knew of an insolvency-proceeding discharge (P05 exception); notice of such a discharge is arguably notice of a defense. Possibly missing from header.
- Acquisition by legal process, bulk transaction or succession where the transferor is a holder in due course: the person acquires the transferor's rights "as a holder in due course" (P07) but whether that makes the person itself an HDC (isHDC = 1) is not stated.
- Partial performance (P08) combined with a security-interest cap (P09): the order of applying the fraction and the cap, and whether the cap compares to the full or reduced amount, is not stated.
- Partial performance where promised value is 0 (division undefined).
-/

/-!
## Points a checker marked as unclear or missing

- P08 with a promised value of 0 gives 0, and the result is rounded down. Neither situation is addressed by the text.
- P01 makes the section subject to Section 3106(c) and (d), and the facts cannot express those limits.
- P05's second clause (a discharge is effective against an HDC who had notice of it) is not modelled in hdcAmountCents, so the amount enforceable against a discharged party is not reduced.
- One noticeTimelyAndReasonable flag covers every kind of notice. If one notice was timely and another was not, the case cannot be expressed.
-/

namespace CaliforniaLaw.COM.S3302

/-- How the instrument was acquired (P07). -/
inductive Acquisition where
  /-- Ordinary acquisition by negotiation or issue. -/
  | ordinary
  /-- By legal process or purchase in an execution, bankruptcy or creditor's sale or similar proceeding (P07 c1). -/
  | legalProcessOrSale
  /-- By purchase as part of a bulk transaction not in the transferor's ordinary course of business (P07 c2). -/
  | bulkTransaction
  /-- As successor in interest to an estate or other organization (P07 c3). -/
  | successor
  deriving DecidableEq, Repr

/-- Facts about a holder and an instrument. -/
structure Case where
  /-- The person is the holder of the instrument (P01). -/
  isHolder : Bool := true
  /-- The instrument, when issued or negotiated, bears apparent evidence of forgery or alteration or is so irregular or incomplete as to call its authenticity into question (P02). -/
  apparentlyIrregular : Bool := false
  /-- Holder took the instrument for value (P03). -/
  tookForValue : Bool := true
  /-- Holder took in good faith (P04 B). -/
  goodFaith : Bool := true
  /-- Holder had notice the instrument was overdue, dishonored, or of an uncured default on another instrument of the same series (P04 C). -/
  noticeOverdueOrDishonored : Bool := false
  /-- Holder had notice of an unauthorized signature or alteration (P04 D). -/
  noticeUnauthorizedOrAltered : Bool := false
  /-- Holder had notice of a claim to the instrument described in Section 3306 (P04 E). -/
  noticeOfClaimToInstrument : Bool := false
  /-- Holder had notice that a party has a defense or claim in recoupment under 3305(a) (P04 F). -/
  noticeOfDefenseOrRecoupment : Bool := false
  /-- The only notice is notice of discharge of a party other than in insolvency, or public filing/recording of a document (P05, P06): does not count as notice of defense; set the notice fields above to false for these. This field records that notice of discharge was received. -/
  noticeOfDischargeOnly : Bool := false
  /-- Any notice was received in time and manner giving a reasonable opportunity to act on it (P10); if false, any notice above is ineffective. -/
  noticeTimelyAndReasonable : Bool := true
  /-- How the instrument was acquired (P07). -/
  acquisition : Acquisition := Acquisition.ordinary
  /-- The transferor or predecessor in interest has rights as a holder in due course (P07). -/
  transferorIsHDC : Bool := false
  /-- A law limits holder-in-due-course status for this class of transaction (P11). -/
  lawLimitsHDCStatus : Bool := false
  /-- The consideration was a promise of performance that has been only partially performed (P08). -/
  partiallyPerformed : Bool := false
  /-- Value of the partial performance, in cents (P08). -/
  performedValueCents : Nat := 0
  /-- Value of the promised performance, in cents (P08). -/
  promisedValueCents : Nat := 0
  /-- Amount payable under the instrument, in cents (P08, P09). -/
  amountPayableCents : Nat := 0
  /-- The person entitled to enforce has only a security interest in the instrument (P09 1). -/
  onlySecurityInterest : Bool := false
  /-- The obligor has a defense, recoupment claim, or claim to the instrument assertable against the person who granted the security interest (P09 2). -/
  obligorHasDefenseAgainstGrantor : Bool := false
  /-- Unpaid obligation secured at time of enforcement, in cents (P09). -/
  unpaidSecuredCents : Nat := 0
  deriving DecidableEq, Repr

-- Helper: an effective notice of any kind in (a)(2)(C)-(F). Per (f) "To be effective, notice
-- shall be received at a time and in a manner that gives a reasonable opportunity to act on it."
-- Notice of discharge only (b) and public filing (P06) are not notice, so they add nothing.
def noticeEffective (c : Case) : Bool :=
  c.noticeTimelyAndReasonable &&
    (c.noticeOverdueOrDishonored || c.noticeUnauthorizedOrAltered
      || c.noticeOfClaimToInstrument || c.noticeOfDefenseOrRecoupment)

-- Helper: (c) "Except to the extent a transferor or predecessor in interest has rights as a
-- holder in due course, a person does not acquire rights of a holder in due course of an
-- instrument taken (1) by legal process ..., (2) by purchase as part of a bulk transaction ...,
-- or (3) as the successor in interest to an estate or other organization."
-- Plainest reading: such an acquisition qualifies only if the transferor is itself an HDC.
def acquisitionOk (c : Case) : Bool :=
  match c.acquisition with
  | Acquisition.ordinary => true
  | _ => c.transferorIsHDC

-- Helper: (d) fraction of the amount for partial performance, rounded down.
-- A promised value of 0 gives 0 (nonsensical input, plainest safe choice).
def partialAmount (c : Case) : Nat :=
  if c.partiallyPerformed then
    (if c.promisedValueCents = 0 then 0
     else c.amountPayableCents * c.performedValueCents / c.promisedValueCents)
  else c.amountPayableCents

/-- Whether the holder is a holder in due course (1 = yes, 0 = no), considering P01-P07, P10, P11. -/
-- P01: "'holder in due course' means the holder of an instrument if both of the following apply:"
-- P02: "(1) The instrument when issued or negotiated to the holder does not bear such apparent
-- evidence of forgery or alteration or is not otherwise so irregular or incomplete as to call
-- into question its authenticity."
-- P03/P04: "(2) The holder took the instrument (A) for value, (B) in good faith, (C) without
-- notice that the instrument is overdue or has been dishonored ..., (D) without notice that the
-- instrument contains an unauthorized signature or has been altered, (E) without notice of any
-- claim ... (F) without notice that any party has a defense or claim in recoupment ..."
-- P05/P06: discharge notice and public filing are not notice of a defense or claim.
-- P07: (c) as above.  P10: (f) notice effective only if reasonable opportunity to act.
-- P11: "(g) This section is subject to any law limiting status as a holder in due course in
-- particular classes of transactions."
def isHDC (c : Case) : Nat :=
  if c.isHolder && !c.apparentlyIrregular && c.tookForValue && c.goodFaith
      && !noticeEffective c && acquisitionOk c && !c.lawLimitsHDCStatus
  then 1 else 0

/-- Amount in cents of the instrument as to which holder-in-due-course rights may be asserted: 0 if not an HDC; otherwise the amount payable, reduced by partial performance (P08: amount × performed / promised, rounded down) and by the security-interest cap (P09). -/
-- P08: "the holder may assert rights as a holder in due course of the instrument only to the
-- fraction of the amount payable under the instrument equal to the value of the partial
-- performance divided by the value of the promised performance."
-- P09: "the person entitled to enforce the instrument may assert rights as a holder in due course
-- only to an amount payable under the instrument which, at the time of enforcement of the
-- instrument, does not exceed the amount of the unpaid obligation secured."
-- Both limits apply together (the smaller wins).
def hdcAmountCents (c : Case) : Nat :=
  if isHDC c = 0 then 0
  else
    let a := partialAmount c
    if c.onlySecurityInterest && c.obligorHasDefenseAgainstGrantor
    then min a c.unpaidSecuredCents else a

#guard isHDC {} = 1
#guard isHDC { isHolder := false } = 0
#guard isHDC { apparentlyIrregular := true } = 0
#guard isHDC { tookForValue := false } = 0
#guard isHDC { goodFaith := false } = 0
#guard isHDC { noticeOverdueOrDishonored := true } = 0
#guard isHDC { noticeOverdueOrDishonored := true, noticeTimelyAndReasonable := false } = 1
#guard isHDC { noticeOfDischargeOnly := true } = 1
#guard isHDC { acquisition := Acquisition.bulkTransaction } = 0
#guard isHDC { acquisition := Acquisition.bulkTransaction, transferorIsHDC := true } = 1
#guard isHDC { acquisition := Acquisition.successor } = 0
#guard isHDC { lawLimitsHDCStatus := true } = 0
#guard hdcAmountCents { amountPayableCents := 10000 } = 10000
#guard hdcAmountCents { amountPayableCents := 10000, isHolder := false } = 0
#guard hdcAmountCents { amountPayableCents := 10000, partiallyPerformed := true, performedValueCents := 1, promisedValueCents := 3 } = 3333
#guard hdcAmountCents { amountPayableCents := 10000, partiallyPerformed := true, performedValueCents := 3, promisedValueCents := 3 } = 10000
#guard hdcAmountCents { amountPayableCents := 10000, onlySecurityInterest := true, obligorHasDefenseAgainstGrantor := true, unpaidSecuredCents := 10000 } = 10000
#guard hdcAmountCents { amountPayableCents := 10000, onlySecurityInterest := true, obligorHasDefenseAgainstGrantor := true, unpaidSecuredCents := 9999 } = 9999
#guard hdcAmountCents { amountPayableCents := 10000, onlySecurityInterest := true, obligorHasDefenseAgainstGrantor := true, unpaidSecuredCents := 10001 } = 10000
#guard hdcAmountCents { amountPayableCents := 10000, onlySecurityInterest := true, unpaidSecuredCents := 5000 } = 10000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary holder for value in good faith (P01 P02 P03 P04): all conditions of (a) met
#guard (isHDC {} == 1)

-- not a holder (P01): must be holder
#guard (isHDC {isHolder := false} == 0)

-- apparently irregular (P02): apparent forgery/irregularity defeats status
#guard (isHDC {apparentlyIrregular := true} == 0)

-- not for value (P03): must take for value
#guard (isHDC {tookForValue := false} == 0)

-- not in good faith (P04): must take in good faith
#guard (isHDC {goodFaith := false} == 0)

-- notice overdue (P04): (C)
#guard (isHDC {noticeOverdueOrDishonored := true} == 0)

-- notice of alteration (P04): (D)
#guard (isHDC {noticeUnauthorizedOrAltered := true} == 0)

-- notice of claim (P04): (E)
#guard (isHDC {noticeOfClaimToInstrument := true} == 0)

-- notice of defense (P04): (F)
#guard (isHDC {noticeOfDefenseOrRecoupment := true} == 0)

-- notice of defense not timely (P04 P10): notice not effective without reasonable opportunity to act
#guard (isHDC {noticeOfDefenseOrRecoupment := true, noticeTimelyAndReasonable := false} == 1)

-- notice overdue not timely (P04 P10): ineffective notice
#guard (isHDC {noticeOverdueOrDishonored := true, noticeTimelyAndReasonable := false} == 1)

-- notice of discharge only (P05): notice of discharge is not notice of a defense
#guard (isHDC {noticeOfDischargeOnly := true} == 1)

-- legal process acquisition (P07): no HDC rights by legal process/execution sale
#guard (isHDC {acquisition := Acquisition.legalProcessOrSale} == 0)

-- bulk transaction (P07): bulk transaction outside ordinary course
#guard (isHDC {acquisition := Acquisition.bulkTransaction} == 0)

-- successor in interest (P07): successor to estate or organization
#guard (isHDC {acquisition := Acquisition.successor} == 0)

-- law limits status (P11): section subject to limiting law
#guard (isHDC {lawLimitsHDCStatus := true} == 0)

-- full amount (P01): no reductions
#guard (hdcAmountCents {amountPayableCents := 100000} == 100000)

-- not HDC amount zero (P03): not a holder in due course
#guard (hdcAmountCents {tookForValue := false, amountPayableCents := 100000} == 0)

-- partial performance 30 percent (P08): 100000 * 3000 / 10000 = 30000
#guard (hdcAmountCents {amountPayableCents := 100000, partiallyPerformed := true, performedValueCents := 3000, promisedValueCents := 10000} == 30000)

-- partial performance rounding (P08): 1000/3 = 333.33, rounded down
#guard (hdcAmountCents {amountPayableCents := 1000, partiallyPerformed := true, performedValueCents := 1, promisedValueCents := 3} == 333)

-- security cap below amount (P09): limited to unpaid obligation secured
#guard (hdcAmountCents {amountPayableCents := 100000, onlySecurityInterest := true, obligorHasDefenseAgainstGrantor := true, unpaidSecuredCents := 40000} == 40000)

-- security cap exactly amount (P09): amount does not exceed unpaid obligation
#guard (hdcAmountCents {amountPayableCents := 100000, onlySecurityInterest := true, obligorHasDefenseAgainstGrantor := true, unpaidSecuredCents := 100000} == 100000)

-- security cap above amount (P09): cannot exceed amount payable
#guard (hdcAmountCents {amountPayableCents := 100000, onlySecurityInterest := true, obligorHasDefenseAgainstGrantor := true, unpaidSecuredCents := 100001} == 100000)

-- security interest but no defense (P09): both conditions of (e) required
#guard (hdcAmountCents {amountPayableCents := 100000, onlySecurityInterest := true, obligorHasDefenseAgainstGrantor := false, unpaidSecuredCents := 40000} == 100000)

end CaliforniaLaw.COM.S3302
