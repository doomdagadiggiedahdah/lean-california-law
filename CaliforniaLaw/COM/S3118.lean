/-!
# Commercial Code § 3118

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) Except as provided in subdivision (e), an action to enforce the obligation of a party to pay a note payable at a definite time shall be commenced within six years after the due date or dates stated in the note or, if a due date is accelerated, within six years after the accelerated due date.

**P02** (b) Except as provided in subdivision (d) or (e), if demand for payment is made to the maker of a note payable on demand, an action to enforce the obligation of a party to pay the note
shall be commenced within six years after the demand.

**P03** If no demand for payment is made to the maker, an action to enforce the note is barred if neither principal nor interest on the note has been paid for a continuous period of 10 years.

**P04** (c) Except as provided in subdivision (d), an action to enforce the obligation of a party to an unaccepted draft to pay the draft shall be commenced within three years after dishonor of the draft or 10 years after the date of the draft, whichever period expires first.

**P05** (d) An action to enforce the obligation of the acceptor of a certified check or the issuer of a teller’s check, cashier’s check, or traveler’s check shall be commenced within three years after demand for payment is made to the acceptor or issuer, as the case may be.

**P06** (e) An action to enforce the obligation of a party to
a certificate of deposit to pay the instrument shall be commenced within six years after demand for payment is made to the maker, but if the instrument states a due date and the maker is not required to pay before that date, the six-year period begins when a demand for payment is in effect and the due date has passed.

**P07** (f) An action to enforce the obligation of a party to pay an accepted draft, other than a certified check, shall be commenced (1) within six years after the due date or dates stated in the draft or acceptance if the obligation of the acceptor is payable at a definite time, or (2) within six years after the date of the acceptance if the obligation of the acceptor is payable on demand.

**P08** (g) Unless governed by other law regarding claims for indemnity or contribution, an action (1) for conversion of an instrument, for money had and received, or like action based on
conversion, (2) for breach of warranty, or (3) to enforce an obligation, duty, or right arising under this division and not governed by this section shall be commenced within three years after the cause of action accrues.
-/

/-!
## Choices made where the text is open

- 29 February: when the start date is 29 Feb and the end year is not a leap year, I used 28 Feb. Someone should confirm (1 March is the other reading).
- P06 (certificate of deposit with a due date and no duty to pay earlier): I read "the period begins when a demand is in effect and the due date has passed" as the later of the demand date and the due date. If the demand is not in effect, or a date is missing, I return no deadline. Please confirm.
- P06 (other certificates of deposit): the six years run from `demandDate`. With no demand, I return no deadline. The text has no 10-year bar like P03 for these.
- P01: `dueDate` is taken as the date for the installment sued on. I did not model several due dates in one case. If the due date was accelerated, I used the accelerated date even if it falls later than the stated one.
- P03: I read "neither principal nor interest paid for 10 years" as barred on `unpaidSince` plus 10 years. If any payment was made since `unpaidSince`, I return no deadline. The text says nothing about a later 10-year period starting from that payment, and `unpaidSince` is assumed to already hold the date of the last payment.
- P02/P03: if a demand was made on a demand note, I used only P02 (six years after the demand) and ignored P03.
- P04: if there was no dishonor, I used the draft date plus 10 years. If there was a dishonor, I used the earlier of the dishonor date plus 3 years and the draft date plus 10 years.
- Header: there is no field for a demand note's demand made but later withdrawn, and no field for several due dates. I did not add either.
- P08: the header has no field for when the cause of action accrues beyond `accrualDate`. Whether discovery or tolling rules change that is left to other law.
- P06: CD with a stated due date that the maker need not pay before, demand made before the due date. "The due date has passed" could mean the period begins on the due date or on the day after, so the deadline could be due date + 6 years or that plus one day.
- P06: CD with demand on exactly the due date (not payable before due date): has the due date "passed" that day or not.
- P06: CD where a demand was made but is no longer in effect (withdrawn), with a due date that the maker need not pay before: unclear whether the period never began (none) or still runs from the earlier demand.
- P01/P07: note or draft with several installment due dates: the Case carries one due date only, so it is unclear which installment is meant.
- Any event date on 29 February: the header leaves the + years result to the rule writer.
-/

/-!
## Points a checker marked as unclear or missing

- P06 - cdDemandInEffect is a single present-tense Bool with no date. If a CD demand was in effect when the due date passed and was later withdrawn, the six-year period had already begun under P06, but the facts can only say cdDemandInEffect := false, and the code returns none. The facts also can't express a later demand that comes into effect on a different date than demandDate.
- P03 - the model cannot express a demand note where 10 continuous years of non-payment had already run before a demand was later made. Once demandDate is some, the code applies only P02 (6 years after demand), so a bar that already arose under P03 is lost. Whether a late demand revives the claim isn't addressed in the text.
-/

namespace CaliforniaLaw.COM.S3118

/-- A calendar date (Gregorian). Source: all pieces count periods in years from an event date. -/
structure Date where
  /-- Four-digit year, e.g. 1995. -/
  year : Nat := 0
  /-- Month number 1 to 12. -/
  month : Nat := 1
  /-- Day of month, 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- The kind of instrument (or claim) the action is about. Exactly one applies.
    Source: P01 to P08. -/
inductive Kind where
  /-- A note payable at a definite time (P01). -/
  | noteDefiniteTime
  /-- A note payable on demand (P02, P03). -/
  | noteOnDemand
  /-- A draft that has NOT been accepted; action against a party to it, e.g. the drawer (P04).
      Does not include certified, teller's, cashier's or traveler's checks. -/
  | unacceptedDraft
  /-- A certified check (action against the acceptor), or a teller's check, cashier's check or
      traveler's check (action against the issuer) (P05). -/
  | certifiedOrOfficialCheck
  /-- A certificate of deposit (P06). -/
  | certificateOfDeposit
  /-- An accepted draft other than a certified check; action against a party to it (P07). -/
  | acceptedDraft
  /-- An action under P08(g): conversion of an instrument, money had and received or like action
      based on conversion, breach of warranty, or enforcing an obligation, duty or right arising
      under this division not governed by the rest of this section. -/
  | otherAction
  deriving DecidableEq, Repr

/-- When an accepted draft's acceptor is obliged to pay. Only used when kind is `acceptedDraft`.
    Source: P07. -/
inductive AcceptorPayable where
  /-- Acceptor's obligation is payable at a definite time (P07(1)). -/
  | definiteTime
  /-- Acceptor's obligation is payable on demand (P07(2)). -/
  | onDemand
  deriving DecidableEq, Repr

/-- The facts of one case: one action on one instrument or claim. -/
structure Case where
  /-- Which kind of instrument or claim is sued on. Source: P01 to P08. -/
  kind : Kind := Kind.noteDefiniteTime
  /-- Date a demand for payment was made to the maker / acceptor / issuer, if any.
      `none` if no demand was made. Used for demand notes (P02, P03), certified and official
      checks (P05) and certificates of deposit (P06). -/
  demandDate : Option Date := none
  /-- The due date stated in the instrument (or, for an accepted draft payable at a definite
      time, in the draft or acceptance), for the installment or obligation sued on.
      `none` if none is stated. Used for P01, P06, P07(1). -/
  dueDate : Option Date := none
  /-- The date the due date was accelerated to, if it was accelerated; `none` otherwise.
      Source: P01. -/
  acceleratedDueDate : Option Date := none
  /-- Date the unaccepted draft was dishonored; `none` if not dishonored. Source: P04. -/
  dishonorDate : Option Date := none
  /-- The date written on the draft. Source: P04. -/
  draftDate : Date := {}
  /-- Date the draft was accepted. Source: P07(2). -/
  acceptanceDate : Date := {}
  /-- How the acceptor of an accepted draft is obliged to pay. Source: P07. -/
  acceptorPayable : AcceptorPayable := AcceptorPayable.definiteTime
  /-- Certificate of deposit only: true if the instrument states a due date AND the maker is not
      required to pay before that date. Source: P06. -/
  cdNotPayableBeforeDueDate : Bool := false
  /-- Certificate of deposit only: true if a demand for payment is in effect (made and not
      withdrawn). Source: P06. -/
  cdDemandInEffect : Bool := false
  /-- Demand note with no demand made (P03): the first day of the continuous period during
      which neither principal nor interest has been paid (e.g. the date of the last payment of
      either, or the note date if never paid). Source: P03. -/
  unpaidSince : Date := {}
  /-- Demand note: true if neither principal nor interest has been paid at any time since
      `unpaidSince` (continuous period). If false, P03 gives no bar. Source: P03. -/
  noPaymentSinceUnpaidSince : Bool := true
  /-- `otherAction` only: the date the cause of action accrued. Source: P08. -/
  accrualDate : Date := {}
  /-- `otherAction` only: true if the claim is governed by other law regarding claims for
      indemnity or contribution (then P08 does not apply). Source: P08. -/
  governedByIndemnityOrContributionLaw : Bool := false
  deriving DecidableEq, Repr

/-- Helper: leap year test. -/
def isLeap (y : Nat) : Bool :=
  (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

/-- Helper: same month and day, `n` years later. A 29 February falling in a non-leap year
    becomes 28 February (plainest reading; see the open points above). -/
def addYears (d : Date) (n : Nat) : Date :=
  let y := d.year + n
  if d.month == 2 && d.day == 29 && !isLeap y then
    { year := y, month := 2, day := 28 }
  else
    { d with year := y }

/-- Helper: `a` is on or before `b`. -/
def dateLe (a b : Date) : Bool :=
  a.year < b.year ||
  (a.year == b.year && (a.month < b.month || (a.month == b.month && a.day ≤ b.day)))

/-- Helper: the earlier of two dates. -/
def earlierDate (a b : Date) : Date := if dateLe a b then a else b

/-- Helper: the later of two dates. -/
def laterDate (a b : Date) : Date := if dateLe a b then b else a

/-- The last day on which the action may be commenced under this section: the relevant
    event date plus the stated number of years, same month and day (the rule writer decides
    any 29 February case). For P04, the earlier of the two dates. For P03 (demand note, no
    demand made) the date on which the action becomes barred, i.e. `unpaidSince` plus 10 years.
    `none` means this section yields no deadline (e.g. demand note with a demand not yet made
    and payment made within 10 years; unaccepted draft not dishonored and still within the
    10-year limit is NOT none, the 10-year date applies; claims governed by indemnity or
    contribution law; or required event dates missing). It does NOT cover whether the action
    was in fact commenced, tolling, or other law.
-/
-- P01: "shall be commenced within six years after the due date or dates stated in the note or,
-- if a due date is accelerated, within six years after the accelerated due date."
-- P02: "if demand for payment is made to the maker of a note payable on demand, ... within six
-- years after the demand."
-- P03: "If no demand for payment is made to the maker, an action to enforce the note is barred
-- if neither principal nor interest on the note has been paid for a continuous period of 10 years."
-- P04: "within three years after dishonor of the draft or 10 years after the date of the draft,
-- whichever period expires first."
-- P05: "within three years after demand for payment is made to the acceptor or issuer".
-- P06: "within six years after demand for payment is made to the maker, but if the instrument
-- states a due date and the maker is not required to pay before that date, the six-year period
-- begins when a demand for payment is in effect and the due date has passed." (later of the two)
-- P07: "(1) within six years after the due date ... if ... payable at a definite time, or (2)
-- within six years after the date of the acceptance if ... payable on demand."
-- P08: "Unless governed by other law regarding claims for indemnity or contribution, ... within
-- three years after the cause of action accrues."
def filingDeadline (c : Case) : Option Date :=
  match c.kind with
  | Kind.noteDefiniteTime =>
    match c.acceleratedDueDate with
    | some a => some (addYears a 6)
    | none => (c.dueDate).map (fun d => addYears d 6)
  | Kind.noteOnDemand =>
    match c.demandDate with
    | some d => some (addYears d 6)
    | none => if c.noPaymentSinceUnpaidSince then some (addYears c.unpaidSince 10) else none
  | Kind.unacceptedDraft =>
    let tenYear := addYears c.draftDate 10
    match c.dishonorDate with
    | some h => some (earlierDate (addYears h 3) tenYear)
    | none => some tenYear
  | Kind.certifiedOrOfficialCheck =>
    (c.demandDate).map (fun d => addYears d 3)
  | Kind.certificateOfDeposit =>
    if c.cdNotPayableBeforeDueDate then
      match c.demandDate, c.dueDate with
      | some d, some due => if c.cdDemandInEffect then some (addYears (laterDate d due) 6) else none
      | _, _ => none
    else
      (c.demandDate).map (fun d => addYears d 6)
  | Kind.acceptedDraft =>
    match c.acceptorPayable with
    | AcceptorPayable.definiteTime => (c.dueDate).map (fun d => addYears d 6)
    | AcceptorPayable.onDemand => some (addYears c.acceptanceDate 6)
  | Kind.otherAction =>
    if c.governedByIndemnityOrContributionLaw then none
    else some (addYears c.accrualDate 3)

-- Tests
#guard (filingDeadline { kind := Kind.noteDefiniteTime, dueDate := some ⟨2000, 5, 1⟩ }) = some ⟨2006, 5, 1⟩
#guard (filingDeadline { kind := Kind.noteDefiniteTime, dueDate := some ⟨2000, 5, 1⟩, acceleratedDueDate := some ⟨2001, 1, 1⟩ }) = some ⟨2007, 1, 1⟩
#guard (filingDeadline { kind := Kind.noteDefiniteTime }) = none
#guard (filingDeadline { kind := Kind.noteOnDemand, demandDate := some ⟨2010, 3, 15⟩ }) = some ⟨2016, 3, 15⟩
#guard (filingDeadline { kind := Kind.noteOnDemand, unpaidSince := ⟨2000, 1, 1⟩ }) = some ⟨2010, 1, 1⟩
#guard (filingDeadline { kind := Kind.noteOnDemand, unpaidSince := ⟨2000, 1, 1⟩, noPaymentSinceUnpaidSince := false }) = none
#guard (filingDeadline { kind := Kind.unacceptedDraft, draftDate := ⟨2000, 1, 1⟩ }) = some ⟨2010, 1, 1⟩
#guard (filingDeadline { kind := Kind.unacceptedDraft, draftDate := ⟨2000, 1, 1⟩, dishonorDate := some ⟨2007, 1, 1⟩ }) = some ⟨2010, 1, 1⟩
#guard (filingDeadline { kind := Kind.unacceptedDraft, draftDate := ⟨2000, 1, 1⟩, dishonorDate := some ⟨2002, 6, 1⟩ }) = some ⟨2005, 6, 1⟩
#guard (filingDeadline { kind := Kind.certifiedOrOfficialCheck, demandDate := some ⟨2020, 2, 29⟩ }) = some ⟨2023, 2, 28⟩
#guard (filingDeadline { kind := Kind.certificateOfDeposit, demandDate := some ⟨2000, 1, 1⟩ }) = some ⟨2006, 1, 1⟩
#guard (filingDeadline { kind := Kind.certificateOfDeposit, demandDate := some ⟨2000, 1, 1⟩, dueDate := some ⟨2002, 1, 1⟩, cdNotPayableBeforeDueDate := true, cdDemandInEffect := true }) = some ⟨2008, 1, 1⟩
#guard (filingDeadline { kind := Kind.certificateOfDeposit, demandDate := some ⟨2003, 1, 1⟩, dueDate := some ⟨2002, 1, 1⟩, cdNotPayableBeforeDueDate := true, cdDemandInEffect := true }) = some ⟨2009, 1, 1⟩
#guard (filingDeadline { kind := Kind.acceptedDraft, acceptorPayable := AcceptorPayable.onDemand, acceptanceDate := ⟨2001, 7, 4⟩ }) = some ⟨2007, 7, 4⟩
#guard (filingDeadline { kind := Kind.acceptedDraft, dueDate := some ⟨2001, 7, 4⟩ }) = some ⟨2007, 7, 4⟩
#guard (filingDeadline { kind := Kind.otherAction, accrualDate := ⟨2015, 12, 31⟩ }) = some ⟨2018, 12, 31⟩
#guard (filingDeadline { kind := Kind.otherAction, accrualDate := ⟨2015, 12, 31⟩, governedByIndemnityOrContributionLaw := true }) = none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- definite-time note, due date (P01): six years after the stated due date
#guard (decide (filingDeadline {kind := Kind.noteDefiniteTime, dueDate := some ⟨2000, 3, 15⟩} = some ⟨2006, 3, 15⟩))

-- definite-time note, accelerated (P01): if accelerated, six years after the accelerated due date
#guard (decide (filingDeadline {kind := Kind.noteDefiniteTime, dueDate := some ⟨2003, 3, 15⟩, acceleratedDueDate := some ⟨2001, 5, 10⟩} = some ⟨2007, 5, 10⟩))

-- definite-time note, no due date (P01): required event date missing gives none
#guard (decide (filingDeadline {kind := Kind.noteDefiniteTime} = (none : Option Date)))

-- demand note, demand made (P02): six years after the demand
#guard (decide (filingDeadline {kind := Kind.noteOnDemand, demandDate := some ⟨2005, 7, 1⟩} = some ⟨2011, 7, 1⟩))

-- demand note, demand made, unpaid long before (P02 P03): P03 only applies if no demand is made; P02 governs
#guard (decide (filingDeadline {kind := Kind.noteOnDemand, demandDate := some ⟨2005, 7, 1⟩, unpaidSince := ⟨1990, 1, 1⟩, noPaymentSinceUnpaidSince := true} = some ⟨2011, 7, 1⟩))

-- demand note, no demand, unpaid (P03): barred after continuous 10 years with no payment
#guard (decide (filingDeadline {kind := Kind.noteOnDemand, unpaidSince := ⟨2000, 1, 10⟩, noPaymentSinceUnpaidSince := true} = some ⟨2010, 1, 10⟩))

-- demand note, no demand, payment made (P03): period not continuous, P03 gives no bar
#guard (decide (filingDeadline {kind := Kind.noteOnDemand, unpaidSince := ⟨2000, 1, 10⟩, noPaymentSinceUnpaidSince := false} = (none : Option Date)))

-- unaccepted draft, early dishonor (P04): 3 years after dishonor (2008-06-01) expires before 10 years after draft date (2010-01-01)
#guard (decide (filingDeadline {kind := Kind.unacceptedDraft, draftDate := ⟨2000, 1, 1⟩, dishonorDate := some ⟨2005, 6, 1⟩} = some ⟨2008, 6, 1⟩))

-- unaccepted draft, late dishonor (P04): 10 years after draft date (2010-01-01) expires before 2011-06-01
#guard (decide (filingDeadline {kind := Kind.unacceptedDraft, draftDate := ⟨2000, 1, 1⟩, dishonorDate := some ⟨2008, 6, 1⟩} = some ⟨2010, 1, 1⟩))

-- unaccepted draft, dishonor exactly 7 years (P04): both periods end 2010-01-01
#guard (decide (filingDeadline {kind := Kind.unacceptedDraft, draftDate := ⟨2000, 1, 1⟩, dishonorDate := some ⟨2007, 1, 1⟩} = some ⟨2010, 1, 1⟩))

-- unaccepted draft, dishonor one day under 7 years (P04): 2009-12-31 is earlier than 2010-01-01
#guard (decide (filingDeadline {kind := Kind.unacceptedDraft, draftDate := ⟨2000, 1, 1⟩, dishonorDate := some ⟨2006, 12, 31⟩} = some ⟨2009, 12, 31⟩))

-- unaccepted draft, dishonor one day over 7 years (P04): 2010-01-01 is earlier than 2010-01-02
#guard (decide (filingDeadline {kind := Kind.unacceptedDraft, draftDate := ⟨2000, 1, 1⟩, dishonorDate := some ⟨2007, 1, 2⟩} = some ⟨2010, 1, 1⟩))

-- unaccepted draft, not dishonored (P04): 10-year limit from draft date still applies (header)
#guard (decide (filingDeadline {kind := Kind.unacceptedDraft, draftDate := ⟨2000, 1, 1⟩} = some ⟨2010, 1, 1⟩))

-- certified/official check, demand (P05): three years after demand
#guard (decide (filingDeadline {kind := Kind.certifiedOrOfficialCheck, demandDate := some ⟨2010, 4, 20⟩} = some ⟨2013, 4, 20⟩))

-- certified/official check, no demand (P05): no demand, no event date
#guard (decide (filingDeadline {kind := Kind.certifiedOrOfficialCheck} = (none : Option Date)))

-- CD, plain demand (P06): six years after demand
#guard (decide (filingDeadline {kind := Kind.certificateOfDeposit, demandDate := some ⟨2010, 4, 20⟩, cdDemandInEffect := true} = some ⟨2016, 4, 20⟩))

-- CD, due date passed before demand (P06): period begins when demand in effect and due date passed: the demand date
#guard (decide (filingDeadline {kind := Kind.certificateOfDeposit, demandDate := some ⟨2010, 4, 20⟩, dueDate := some ⟨2009, 1, 1⟩, cdNotPayableBeforeDueDate := true, cdDemandInEffect := true} = some ⟨2016, 4, 20⟩))

-- CD, no demand (P06): no demand made, no event date
#guard (decide (filingDeadline {kind := Kind.certificateOfDeposit} = (none : Option Date)))

-- accepted draft, definite time (P07): six years after due date, not acceptance
#guard (decide (filingDeadline {kind := Kind.acceptedDraft, acceptorPayable := AcceptorPayable.definiteTime, dueDate := some ⟨2003, 9, 9⟩, acceptanceDate := ⟨2001, 2, 2⟩} = some ⟨2009, 9, 9⟩))

-- accepted draft, on demand (P07): six years after acceptance
#guard (decide (filingDeadline {kind := Kind.acceptedDraft, acceptorPayable := AcceptorPayable.onDemand, acceptanceDate := ⟨2004, 2, 2⟩, dueDate := some ⟨2006, 5, 5⟩} = some ⟨2010, 2, 2⟩))

-- other action (P08): three years after accrual
#guard (decide (filingDeadline {kind := Kind.otherAction, accrualDate := ⟨2015, 11, 30⟩} = some ⟨2018, 11, 30⟩))

-- other action, indemnity law (P08): governed by other law, P08 does not apply
#guard (decide (filingDeadline {kind := Kind.otherAction, accrualDate := ⟨2015, 11, 30⟩, governedByIndemnityOrContributionLaw := true} = (none : Option Date)))

end CaliforniaLaw.COM.S3118
