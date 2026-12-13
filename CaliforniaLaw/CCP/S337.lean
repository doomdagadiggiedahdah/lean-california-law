/-!
# Code of Civil Procedure § 337

Status: **passed with doubts**

## The law

Stats. 2018, Ch. 247, Sec. 2 (AB 1526, 2017-18 session). In force from 2019-01-01.

**P01** Within four years:
(a) An action upon any contract, obligation or liability founded upon an instrument in writing, except as provided in Section 336a; provided, that the time within which any action for a money judgment for the balance due upon an obligation for the payment of which a deed of trust or mortgage with power of sale upon real property or any interest therein was
given as security, following the exercise of the power of sale in such deed of trust or mortgage, may be brought shall not extend beyond three months after the time of sale under such deed of trust or mortgage.

**P02** (b) An action to recover (1) upon a book account whether consisting of one or more entries; (2) upon an account stated based upon an account in writing, but the acknowledgment of the account stated need not be in writing; (3) a balance due upon a mutual, open and current account, the items of which are in writing; provided, however, that if an account stated is based upon an account of one item, the time shall begin to run from the date of the item, and if an account stated is based upon an account of more than one item, the time shall begin to run from the date of the last item.

**P03** (c) An action based upon the rescission of a contract in writing.

**P04** The time begins to run from
the date upon which the facts that entitle the aggrieved party to rescind occurred.

**P05** Where the ground for rescission is fraud or mistake, the time shall not begin to run until the discovery by the aggrieved party of the facts constituting the fraud or mistake.

**P06** Where the ground for rescission is misrepresentation under Section 359 of the Insurance Code, the time shall not begin to run until the representation becomes false.

**P07** (d) When the period in which an action must be commenced under this section has run, a person shall not bring suit or initiate an arbitration or other legal proceeding to collect the debt.

**P08** The period in which an action may be commenced under this section shall only be extended pursuant to Section 360.
-/

/-!
## Doubts

- The last blind check still disagreed: P08 allows the period to be EXTENDED under Section 360. It cannot be shortened. Here the four-year period from 2020-01-01 runs to 2024-01-01, so filing on 2023-01-01 is in time. lastFilingDate replaces the period with extendedUntil without checking that it is later than the ordinary deadline, so a so-called extension ends the period early and the action is reported barred.
-/

/-!
## Choices made where the text is open

- Last day: I read "within four years" as the same calendar date four years after the start date being the last day to file (filing on that date is allowed; the next day is barred). Please confirm (CCP 12 and 12a day counting are not in the source).
- Leap day: a start date of 29 February with a non-leap target year (e.g. 2096 to 2100) is moved to 28 February. The text does not say. Please confirm.
- Three months after sale: if the sale day does not exist in the target month (e.g. 30 November plus 3 months gives February) I use the last day of that month. The text does not say.
- within336a: the header says the period does not apply if within336a, but the Case comment ties it only to P01(a). I apply it only to kind writtenInstrument; for other kinds it is ignored. Please confirm.
- The three-month deficiency cap is applied only to kind writtenInstrument (as in P01(a)), and when extendedUnder360 the extendedUntil date replaces both the four-year date and the cap, as the header states. Whether a Section 360 extension can go past the cap is a legal question.
- P05: I use the discovery date as the start, even if it were earlier than the date of the facts in P04. I did not take the later of the two.
- P07: barred is judged only by filingDate being after the last filing date. Whether a time-barred debt can still be sued on for other reasons is out of scope.
- The header has no field for tolling or for the start of the period for deficiency actions other than the accrual date. I think nothing needed is missing.
- Start date on February 29 (e.g. 2020-02-29): the section does not say whether four years later is February 28 or March 1.
- Three months after a sale late in a month (e.g. 2020-11-30): the section does not say whether the cap is February 28/29 or early March.
- A Section 360 extension together with the deficiency proviso: the section does not say whether the extension can go beyond three months after the sale.
- A Section 360 `extendedUntil` that is earlier than the ordinary four-year date: P08 only allows extension, so it is unclear whether the earlier date would apply.
- The deficiency proviso or `within336a` set on a kind other than written instrument: both appear only in P01(a), so it is unclear whether they affect (b) or (c) actions.
- Account stated with item dates not listed in date order: "last item" could mean the latest date or the last one entered.
- Fraud or mistake discovered before the facts date, or a representation that became false before it: the section does not say which date controls.
-/

/-!
## Points a checker marked as unclear or missing

- P02(b)(2): an account stated with no item dates (empty accountItemDates) gives startDate = none, so isBarred = 0 (never barred). The section always requires an account with at least one item, so the facts can describe a case the section cannot decide, and the code then silently says 'not barred'.
- P01(a), P02(b)(1), P02(b)(3): the section gives no start date. The code uses an externally supplied accrualDate.
- Section 336a and Section 360 are not in the source. Each is reduced to one Bool (within336a, extendedUnder360) plus a date.
- P07 limits the bar to suits or proceedings 'to collect the debt'. isBarred applies the same result to every covered action (e.g. rescission), and there is no field for the purpose of the proceeding. The four-year 'within' rule in P01-P03 bars late actions anyway, so this rarely changes the answer.
-/

namespace CaliforniaLaw.CCP.S337

/-- A calendar date (Gregorian). -/
structure Date where
  /-- Four-digit year, e.g. 2020. -/
  year : Nat := 2000
  /-- Month number 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- The kind of action sued upon (P01-P03). -/
inductive ActionKind where
  /-- P01(a): contract, obligation or liability founded upon an instrument in writing. -/
  | writtenInstrument
  /-- P02(b)(1): recovery upon a book account (one or more entries). -/
  | bookAccount
  /-- P02(b)(2): recovery upon an account stated based upon an account in writing
      (the acknowledgment itself need not be in writing). -/
  | accountStated
  /-- P02(b)(3): balance due upon a mutual, open and current account whose items are in writing. -/
  | mutualOpenAccount
  /-- P03(c): action based upon rescission of a contract in writing. -/
  | rescissionOfWrittenContract
  /-- Any other kind of action; this section's four-year period does not apply. -/
  | other
  deriving DecidableEq, Repr

/-- The ground for rescission (P04-P06). Only relevant when the action is
    `rescissionOfWrittenContract`. -/
inductive RescissionGround where
  /-- P05: the ground is fraud. -/
  | fraud
  /-- P05: the ground is mistake. -/
  | mistake
  /-- P06: the ground is misrepresentation under Insurance Code Section 359. -/
  | insuranceMisrepresentation
  /-- Any other ground (P04: time runs from the date the facts entitling rescission occurred). -/
  | otherGround
  deriving DecidableEq, Repr

/-- The facts of one case. -/
structure Case where
  /-- Kind of action being brought (P01-P03). -/
  kind : ActionKind := ActionKind.other
  /-- P01(a): true if the action is one provided for in Section 336a (then P01(a) does not apply).
      Section 336a is not in the source; this is a single yes/no. -/
  within336a : Bool := false
  /-- P01(a) proviso: true if the action is for a money judgment for the balance due on an obligation
      secured by a deed of trust or mortgage with power of sale on real property (or an interest in it),
      brought after the power of sale was exercised. -/
  deficiencyAfterPowerOfSale : Bool := false
  /-- Date of the sale under the deed of trust or mortgage; only meaningful when
      `deficiencyAfterPowerOfSale` is true. -/
  saleDate : Date := {}
  /-- Date the cause of action accrued under law outside this section. Used as the start date for
      `writtenInstrument`, `bookAccount` and `mutualOpenAccount`, since this section gives no
      start date for them. -/
  accrualDate : Date := {}
  /-- P02(b)(2) accounts stated: dates of every item in the underlying written account
      (one entry per item). Empty if not applicable. For one item, time runs from that item's date;
      for several, from the date of the last (latest) item. -/
  accountItemDates : List Date := []
  /-- P04: date the facts entitling the aggrieved party to rescind occurred. -/
  rescissionFactsDate : Date := {}
  /-- Ground for rescission (P05, P06). -/
  rescissionGround : RescissionGround := RescissionGround.otherGround
  /-- P05: date the aggrieved party discovered the facts constituting the fraud or mistake.
      Meaningful only for fraud or mistake grounds. -/
  discoveryDate : Date := {}
  /-- P06: date the representation became false. Meaningful only for the
      insuranceMisrepresentation ground. -/
  representationFalseDate : Date := {}
  /-- P08: the period has been extended under Section 360 (a yes/no; Section 360 is not in the source). -/
  extendedUnder360 : Bool := false
  /-- P08: if `extendedUnder360`, the last date to commence the action as extended under Section 360.
      Otherwise unused. -/
  extendedUntil : Date := {}
  /-- Date on which the action is (or would be) commenced, or suit, arbitration or other proceeding
      to collect the debt is initiated (P07). -/
  filingDate : Date := {}
  deriving DecidableEq, Repr

-- Helpers (not from the law).

/-- Leap year in the Gregorian calendar. -/
def isLeap (y : Nat) : Bool :=
  (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

/-- Number of days in a month. -/
def daysInMonth (y m : Nat) : Nat :=
  if m == 2 then (if isLeap y then 29 else 28)
  else if m == 4 || m == 6 || m == 9 || m == 11 then 30
  else 31

/-- `a` is on or before `b`. -/
def dateLe (a b : Date) : Bool :=
  if a.year < b.year then true
  else if a.year > b.year then false
  else if a.month < b.month then true
  else if a.month > b.month then false
  else a.day ≤ b.day

/-- The earlier of two dates. -/
def earlierDate (a b : Date) : Date :=
  if dateLe a b then a else b

/-- The later of two dates. P05 and P06 only delay the P04 start ("shall not begin to run until"),
    so the start is the later of the P04 date and the discovery / falsity date. -/
def laterDate (a b : Date) : Date :=
  if dateLe a b then b else a

/-- The same calendar date `n` years later; a day that does not exist (29 Feb) becomes the
    last day of the month. Assumption, see the open points above. -/
def addYears (d : Date) (n : Nat) : Date :=
  let y := d.year + n
  { year := y, month := d.month, day := if d.day > daysInMonth y d.month then daysInMonth y d.month else d.day }

/-- The same day `n` months later (n at most 12); day clamped to the month's length.
    Assumption, see the open points above. -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.month + n
  let y := if t > 12 then d.year + 1 else d.year
  let m := if t > 12 then t - 12 else t
  { year := y, month := m, day := if d.day > daysInMonth y m then daysInMonth y m else d.day }

/-- The latest date in a list of item dates (`none` if empty). -/
def latestItem (l : List Date) : Option Date :=
  match l with
  | [] => none
  | d :: ds => some (ds.foldl (fun acc x => if dateLe acc x then x else acc) d)

/-- Three months after the sale date. -/
def threeMonthCap (c : Case) : Date := addMonths c.saleDate 3

-- P02(b)(2): "if an account stated is based upon an account of one item, the time shall begin to run
-- from the date of the item, and if an account stated is based upon an account of more than one item,
-- the time shall begin to run from the date of the last item."
-- P04: "The time begins to run from the date upon which the facts that entitle the aggrieved party to rescind occurred."
-- P05: "Where the ground for rescission is fraud or mistake, the time shall not begin to run until the
-- discovery by the aggrieved party of the facts constituting the fraud or mistake."
-- P06: "Where the ground for rescission is misrepresentation under Section 359 of the Insurance Code,
-- the time shall not begin to run until the representation becomes false."
-- P01(a), P02(b)(1) and (3): this section gives no start date, so `accrualDate` is used (per header).
/-- The date on which the limitation period begins to run under this section, per the kind of action:
    account stated: date of the only item, or of the last item (`none` if no item dates are given);
    rescission: P04 date, or the discovery date (fraud/mistake), or the date the representation became
    false (Insurance Code 359); written instrument, book account, mutual account: `accrualDate`.
    Returns `none` for `ActionKind.other` or an account stated with no items.
    It does NOT cover any Section 360 extension or the three-month deficiency cap. -/
def startDate (c : Case) : Option Date :=
  match c.kind with
  | ActionKind.writtenInstrument => some c.accrualDate
  | ActionKind.bookAccount => some c.accrualDate
  | ActionKind.mutualOpenAccount => some c.accrualDate
  | ActionKind.accountStated => latestItem c.accountItemDates
  | ActionKind.rescissionOfWrittenContract =>
    match c.rescissionGround with
    | RescissionGround.fraud => some (laterDate c.rescissionFactsDate c.discoveryDate)
    | RescissionGround.mistake => some (laterDate c.rescissionFactsDate c.discoveryDate)
    | RescissionGround.insuranceMisrepresentation =>
      some (laterDate c.rescissionFactsDate c.representationFalseDate)
    | RescissionGround.otherGround => some c.rescissionFactsDate
  | ActionKind.other => none

-- P01: "Within four years: (a) An action upon any contract, obligation or liability founded upon an
-- instrument in writing, except as provided in Section 336a; provided, that the time within which any
-- action for a money judgment for the balance due upon an obligation ... following the exercise of the
-- power of sale ... may be brought shall not extend beyond three months after the time of sale".
-- P02/P03: "Within four years: (b) ... (c) An action based upon the rescission of a contract in writing."
-- P08: "The period in which an action may be commenced under this section shall only be extended
-- pursuant to Section 360." (extendedUntil replaces the date, per header.)
/-- The last date, in days/months/year terms as a Date, on which the action may still be commenced
    under this section: four years after `startDate`, except that a deficiency action after a power of
    sale (P01(a) proviso) may not extend beyond three months after `saleDate`; if `extendedUnder360`,
    `extendedUntil` applies instead (P08). `none` if this section's period does not apply
    (kind `other`, or within336a, or no start date). It does NOT say whether the claim is otherwise valid. -/
def lastFilingDate (c : Case) : Option Date :=
  if c.kind == ActionKind.writtenInstrument && c.within336a then none
  else
    match startDate c with
    | none => none
    | some s =>
      let fourYears := addYears s 4
      let base :=
        if c.kind == ActionKind.writtenInstrument && c.deficiencyAfterPowerOfSale then
          earlierDate fourYears (threeMonthCap c)
        else fourYears
      -- P08: Section 360 can only EXTEND, never shorten, so take the later date.
      if c.extendedUnder360 then some (laterDate base c.extendedUntil)
      else some base

-- P07: "When the period in which an action must be commenced under this section has run, a person shall
-- not bring suit or initiate an arbitration or other legal proceeding to collect the debt."
/-- Whether, on `filingDate`, the period has run so that under P07 a person may not bring suit,
    initiate arbitration or other legal proceeding to collect the debt: 1 if barred, 0 if not barred
    (including when this section's period does not apply). It does NOT cover other defenses. -/
def isBarred (c : Case) : Nat :=
  match lastFilingDate c with
  | none => 0
  | some d => if dateLe c.filingDate d then 0 else 1

-- Tests
-- exactly on the fourth anniversary: not barred
#guard isBarred { kind := ActionKind.writtenInstrument, accrualDate := { year := 2020, month := 3, day := 15 }, filingDate := { year := 2024, month := 3, day := 15 } } == 0
-- one day over: barred
#guard isBarred { kind := ActionKind.writtenInstrument, accrualDate := { year := 2020, month := 3, day := 15 }, filingDate := { year := 2024, month := 3, day := 16 } } == 1
-- one day under: not barred
#guard isBarred { kind := ActionKind.writtenInstrument, accrualDate := { year := 2020, month := 3, day := 15 }, filingDate := { year := 2024, month := 3, day := 14 } } == 0
-- leap day
#guard lastFilingDate { kind := ActionKind.bookAccount, accrualDate := { year := 2096, month := 2, day := 29 } } == some { year := 2100, month := 2, day := 28 }
-- deficiency cap: three months after sale
#guard isBarred { kind := ActionKind.writtenInstrument, deficiencyAfterPowerOfSale := true, saleDate := { year := 2020, month := 6, day := 30 }, accrualDate := { year := 2020, month := 1, day := 1 }, filingDate := { year := 2020, month := 9, day := 30 } } == 0
#guard isBarred { kind := ActionKind.writtenInstrument, deficiencyAfterPowerOfSale := true, saleDate := { year := 2020, month := 6, day := 30 }, accrualDate := { year := 2020, month := 1, day := 1 }, filingDate := { year := 2020, month := 10, day := 1 } } == 1
-- cap across year end with clamped day
#guard lastFilingDate { kind := ActionKind.writtenInstrument, deficiencyAfterPowerOfSale := true, saleDate := { year := 2020, month := 11, day := 30 }, accrualDate := { year := 2020, month := 1, day := 1 } } == some { year := 2021, month := 2, day := 28 }
-- account stated: last item
#guard startDate { kind := ActionKind.accountStated, accountItemDates := [{ year := 2019, month := 1, day := 1 }, { year := 2020, month := 5, day := 5 }, { year := 2019, month := 9, day := 9 }] } == some { year := 2020, month := 5, day := 5 }
-- account stated, no items
#guard startDate { kind := ActionKind.accountStated } == none
-- fraud: discovery date
#guard lastFilingDate { kind := ActionKind.rescissionOfWrittenContract, rescissionGround := RescissionGround.fraud, rescissionFactsDate := { year := 2018, month := 1, day := 1 }, discoveryDate := { year := 2021, month := 7, day := 1 } } == some { year := 2025, month := 7, day := 1 }
-- insurance misrepresentation: date the representation became false
#guard startDate { kind := ActionKind.rescissionOfWrittenContract, rescissionGround := RescissionGround.insuranceMisrepresentation, representationFalseDate := { year := 2022, month := 2, day := 2 } } == some { year := 2022, month := 2, day := 2 }
-- P06 only delays: falsity date earlier than the P04 date does not move the start earlier
#guard isBarred { kind := ActionKind.rescissionOfWrittenContract, rescissionGround := RescissionGround.insuranceMisrepresentation, representationFalseDate := { year := 2018, month := 1, day := 1 }, rescissionFactsDate := { year := 2020, month := 1, day := 1 }, filingDate := { year := 2023, month := 1, day := 1 } } == 0
#guard startDate { kind := ActionKind.rescissionOfWrittenContract, rescissionGround := RescissionGround.mistake, discoveryDate := { year := 2018, month := 1, day := 1 }, rescissionFactsDate := { year := 2020, month := 1, day := 1 } } == some { year := 2020, month := 1, day := 1 }
-- other kind: not covered, not barred
#guard isBarred { kind := ActionKind.other, filingDate := { year := 2099, month := 1, day := 1 } } == 0
-- section 360 extension
#guard lastFilingDate { kind := ActionKind.writtenInstrument, extendedUnder360 := true, extendedUntil := { year := 2030, month := 1, day := 1 } } == some { year := 2030, month := 1, day := 1 }
-- an extension date earlier than the four years does not shorten the period
#guard isBarred { kind := ActionKind.writtenInstrument, accrualDate := { year := 2020, month := 1, day := 1 }, extendedUnder360 := true, extendedUntil := { year := 2021, month := 1, day := 1 }, filingDate := { year := 2023, month := 1, day := 1 } } == 0
-- within 336a: this section does not apply
#guard lastFilingDate { kind := ActionKind.writtenInstrument, within336a := true } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- start: written instrument uses accrual date (P01): section gives no start date for (a); header says accrualDate
#guard (decide (startDate ({kind := .writtenInstrument, accrualDate := ⟨2020, 3, 15⟩} : Case) = (some ⟨2020, 3, 15⟩ : Option Date)))

-- start: book account uses accrual date (P02): (b)(1) has no special start date
#guard (decide (startDate ({kind := .bookAccount, accrualDate := ⟨2018, 11, 2⟩} : Case) = (some ⟨2018, 11, 2⟩ : Option Date)))

-- start: other kind is none (P01 P02 P03): section's period does not apply
#guard (decide (startDate ({kind := .other, accrualDate := ⟨2020, 3, 15⟩} : Case) = (none : Option Date)))

-- start: account stated, one item (P02): one item: time runs from the date of the item
#guard (decide (startDate ({kind := .accountStated, accrualDate := ⟨2018, 1, 1⟩, accountItemDates := [⟨2019, 6, 1⟩]} : Case) = (some ⟨2019, 6, 1⟩ : Option Date)))

-- start: account stated, several items (P02): more than one item: time runs from the date of the last item
#guard (decide (startDate ({kind := .accountStated, accrualDate := ⟨2018, 1, 1⟩, accountItemDates := [⟨2018, 2, 1⟩, ⟨2018, 7, 20⟩, ⟨2019, 3, 5⟩]} : Case) = (some ⟨2019, 3, 5⟩ : Option Date)))

-- start: account stated, no items (P02): header: none when no item dates
#guard (decide (startDate ({kind := .accountStated, accrualDate := ⟨2018, 1, 1⟩} : Case) = (none : Option Date)))

-- start: rescission, other ground (P03 P04): runs from date the facts entitling rescission occurred
#guard (decide (startDate ({kind := .rescissionOfWrittenContract, rescissionGround := .otherGround, rescissionFactsDate := ⟨2018, 5, 5⟩, discoveryDate := ⟨2019, 1, 1⟩} : Case) = (some ⟨2018, 5, 5⟩ : Option Date)))

-- start: rescission for fraud runs from discovery (P03 P04 P05): fraud: not until discovery
#guard (decide (startDate ({kind := .rescissionOfWrittenContract, rescissionGround := .fraud, rescissionFactsDate := ⟨2015, 1, 1⟩, discoveryDate := ⟨2019, 8, 8⟩} : Case) = (some ⟨2019, 8, 8⟩ : Option Date)))

-- start: rescission for mistake runs from discovery (P03 P05): mistake: not until discovery
#guard (decide (startDate ({kind := .rescissionOfWrittenContract, rescissionGround := .mistake, rescissionFactsDate := ⟨2016, 4, 4⟩, discoveryDate := ⟨2017, 9, 30⟩} : Case) = (some ⟨2017, 9, 30⟩ : Option Date)))

-- start: rescission for Ins. Code 359 misrepresentation (P03 P06): not until the representation becomes false
#guard (decide (startDate ({kind := .rescissionOfWrittenContract, rescissionGround := .insuranceMisrepresentation, rescissionFactsDate := ⟨2016, 4, 4⟩, discoveryDate := ⟨2016, 5, 5⟩, representationFalseDate := ⟨2018, 10, 12⟩} : Case) = (some ⟨2018, 10, 12⟩ : Option Date)))

-- last: written instrument four years (P01): four years after start
#guard (decide (lastFilingDate ({kind := .writtenInstrument, accrualDate := ⟨2020, 3, 15⟩} : Case) = (some ⟨2024, 3, 15⟩ : Option Date)))

-- last: mutual open account four years (P02): four years after start
#guard (decide (lastFilingDate ({kind := .mutualOpenAccount, accrualDate := ⟨2017, 8, 21⟩} : Case) = (some ⟨2021, 8, 21⟩ : Option Date)))

-- last: within 336a is none (P01): except as provided in Section 336a
#guard (decide (lastFilingDate ({kind := .writtenInstrument, within336a := true, accrualDate := ⟨2020, 3, 15⟩} : Case) = (none : Option Date)))

-- last: deficiency capped at three months after sale (P01): shall not extend beyond three months after sale; 2021-04-10 is before 2024-03-15
#guard (decide (lastFilingDate ({kind := .writtenInstrument, deficiencyAfterPowerOfSale := true, accrualDate := ⟨2020, 3, 15⟩, saleDate := ⟨2021, 1, 10⟩} : Case) = (some ⟨2021, 4, 10⟩ : Option Date)))

-- last: deficiency cap does not lengthen four years (P01): four years ends 2019-06-01, earlier than sale+3 months 2019-08-10; proviso only limits
#guard (decide (lastFilingDate ({kind := .writtenInstrument, deficiencyAfterPowerOfSale := true, accrualDate := ⟨2015, 6, 1⟩, saleDate := ⟨2019, 5, 10⟩} : Case) = (some ⟨2019, 6, 1⟩ : Option Date)))

-- last: extended under 360 (P08): extended pursuant to Section 360
#guard (decide (lastFilingDate ({kind := .writtenInstrument, accrualDate := ⟨2015, 1, 1⟩, extendedUnder360 := true, extendedUntil := ⟨2021, 6, 30⟩} : Case) = (some ⟨2021, 6, 30⟩ : Option Date)))

-- barred: filed on last day (P01 P07): last day 2024-03-15 not yet run
#guard (isBarred ({kind := .writtenInstrument, accrualDate := ⟨2020, 3, 15⟩, filingDate := ⟨2024, 3, 15⟩} : Case) == 0)

-- barred: filed one day before last day (P01 P07): within four years
#guard (isBarred ({kind := .writtenInstrument, accrualDate := ⟨2020, 3, 15⟩, filingDate := ⟨2024, 3, 14⟩} : Case) == 0)

-- barred: filed one day after last day (P01 P07): period has run
#guard (isBarred ({kind := .writtenInstrument, accrualDate := ⟨2020, 3, 15⟩, filingDate := ⟨2024, 3, 16⟩} : Case) == 1)

-- barred: deficiency one day after cap (P01 P07): beyond three months after sale even though within four years
#guard (isBarred ({kind := .writtenInstrument, deficiencyAfterPowerOfSale := true, accrualDate := ⟨2020, 3, 15⟩, saleDate := ⟨2021, 1, 10⟩, filingDate := ⟨2021, 4, 11⟩} : Case) == 1)

-- barred: deficiency on cap day (P01 P07): exactly three months after sale
#guard (isBarred ({kind := .writtenInstrument, deficiencyAfterPowerOfSale := true, accrualDate := ⟨2020, 3, 15⟩, saleDate := ⟨2021, 1, 10⟩, filingDate := ⟨2021, 4, 10⟩} : Case) == 0)

-- barred: fraud rescission counts from discovery (P03 P05 P07): last day 2023-08-08 from discovery; facts date 2010 irrelevant
#guard (isBarred ({kind := .rescissionOfWrittenContract, rescissionGround := .fraud, rescissionFactsDate := ⟨2010, 1, 1⟩, discoveryDate := ⟨2019, 8, 8⟩, filingDate := ⟨2023, 8, 9⟩} : Case) == 1 && isBarred ({kind := .rescissionOfWrittenContract, rescissionGround := .fraud, rescissionFactsDate := ⟨2010, 1, 1⟩, discoveryDate := ⟨2019, 8, 8⟩, filingDate := ⟨2023, 8, 8⟩} : Case) == 0)

-- barred: account stated from last item (P02 P07): last item 2019-03-05, period ends 2023-03-05
#guard (isBarred ({kind := .accountStated, accrualDate := ⟨2018, 1, 1⟩, accountItemDates := [⟨2018, 2, 1⟩, ⟨2019, 3, 5⟩], filingDate := ⟨2023, 3, 5⟩} : Case) == 0 && isBarred ({kind := .accountStated, accrualDate := ⟨2018, 1, 1⟩, accountItemDates := [⟨2018, 2, 1⟩, ⟨2019, 3, 5⟩], filingDate := ⟨2023, 3, 6⟩} : Case) == 1)

-- barred: 360 extension, other kind, 336a not barred (P01 P07 P08): extended period not run; section's period does not apply to other kinds or 336a actions
#guard (isBarred ({kind := .writtenInstrument, accrualDate := ⟨2015, 1, 1⟩, extendedUnder360 := true, extendedUntil := ⟨2021, 6, 30⟩, filingDate := ⟨2021, 6, 1⟩} : Case) == 0 && isBarred ({kind := .other, accrualDate := ⟨2000, 1, 1⟩, filingDate := ⟨2020, 1, 1⟩} : Case) == 0 && isBarred ({kind := .writtenInstrument, within336a := true, accrualDate := ⟨2000, 1, 1⟩, filingDate := ⟨2020, 1, 1⟩} : Case) == 0)

-- audit 1 case 0 (whole section): P06 only delays the start ("shall not begin to run until"); it does not move it earlier than the P04 start. So time runs from the later date, 2020-01-01; the four years end in 2024, and a 2023-01-01 filing is not barred, so isBarred = 0.
#guard (isBarred { kind := ActionKind.rescissionOfWrittenContract, rescissionGround := RescissionGround.insuranceMisrepresentation, representationFalseDate := { year := 2018, month := 1, day := 1 }, rescissionFactsDate := { year := 2020, month := 1, day := 1 }, filingDate := { year := 2023, month := 1, day := 1 } } == 0)

-- audit 2 case 0 (whole section): The action accrued 2020-01-01, so the four-year period runs to 2024-01-01, and filing on 2023-01-01 is inside it. P08 lets Section 360 only extend the period, not shorten it, so a Section 360 date of 2021-01-01 cannot cut the four years short; the suit is not barred under P07.
#guard (isBarred { kind := ActionKind.writtenInstrument, accrualDate := { year := 2020, month := 1, day := 1 }, extendedUnder360 := true, extendedUntil := { year := 2021, month := 1, day := 1 }, filingDate := { year := 2023, month := 1, day := 1 } } == 0)

end CaliforniaLaw.CCP.S337
