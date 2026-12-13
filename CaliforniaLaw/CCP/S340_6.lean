/-!
# Code of Civil Procedure § 340.6

Status: **passed**

## The law

Stats. 2019, Ch. 13, Sec. 2 (AB 692, 2019-20 session). In force from 2020-01-01.

**P01** (a) An action against an attorney for a wrongful act or omission, other than for actual fraud, arising in the performance of professional services shall be commenced within one year after the plaintiff discovers, or through the use of reasonable diligence should have discovered, the facts constituting the wrongful act or omission, or four years from the date of the wrongful act or omission, whichever occurs first.

**P02** If the plaintiff is required to establish the plaintiff’s factual innocence for an underlying criminal charge as an element of
the plaintiff’s claim, the action shall be commenced within two years after the plaintiff achieves postconviction exoneration in the form of a final judicial disposition of the criminal case.

**P03** Except for a claim for which the plaintiff is required to establish the plaintiff’s factual innocence, the time for commencement of legal action shall not exceed four years except that the period shall be tolled during the time that any of the following exist:

**P04** (1) The plaintiff has not sustained actual
injury.

**P05** (2) The attorney continues to represent the plaintiff regarding the specific subject matter in which the alleged wrongful act or omission occurred.

**P06** (3) The attorney willfully conceals the facts constituting the wrongful act or omission when those facts are known to the attorney, except that this subdivision shall toll only the four-year limitation.

**P07** (4) The plaintiff is under a legal or physical disability that restricts
the plaintiff’s ability to commence legal action.

**P08** (5) A dispute between the lawyer and client concerning fees, costs, or both is pending resolution under Article 13 (commencing with Section 6200) of Chapter 4 of Division 3 of the Business and Professions Code.

**P09** As used in this paragraph, “pending” means from the date a request for arbitration is filed until 30 days after receipt of notice of the award of the arbitrators, or receipt of notice that the arbitration is otherwise terminated, whichever occurs first.

**P10** (b) In an action based upon an instrument in writing, the effective date of which depends upon some act or event of the future, the period of limitations provided for by this section shall commence to run upon the occurrence of that act or
event.
-/

/-!
## Choices made where the text is open

- P01 and P03 differ in wording: "one year" and "four years" versus "the time ... shall not exceed four years". I read the one-year and four-year limits as separate periods, with the earlier tolled end date winning.
- P02 vs P01: for factual-innocence claims I apply only the two-year-from-exoneration rule and ignore the one-year and four-year limits. Is that right?
- If a factual-innocence claim has no exoneration date, I return no deadline, so `isTimely` is true. A court may see that claim as premature or not yet ripe.
- P03 says the "period shall be tolled". I read this as extending the end date by the number of tolled days after the period starts, with overlapping tolls counted once. Tolling before the period starts has no effect. A court could read tolling differently, for example as suspending the period only while the ground exists.
- P06: concealment tolls only the four-year limit. I apply that literally.
- P10: for a written instrument whose effective date depends on a future event, I start each period at the later of its normal start date and the event date. The text only says "the period of limitations provided for by this section shall commence to run" then. It does not say which period or how it interacts with discovery.
- Anniversary dates: 29 February plus whole years becomes 28 February in non-leap years. The end of "one year after" is taken as the same calendar date a year later, inclusive.
- P09 (the 30-day fee-dispute window) is taken as already built into the Toll stop date, as the header says.
- Header gap: no field says whether a claim is "arising in the performance of professional services" or is against an attorney. The header treats both as true.
- Exact last day after tolling (how many days a toll adds, whether start/stop days are inclusive): only wide-margin tolling cases were used.
- Under P10, whether the one-year period runs from the event or from a later discovery, and whether the four-year runs from the event; exact P10 last day left out.
- Factual-innocence claim with no exoneration yet (exonerationDate none): the section gives no deadline and doesn't say if the claim is untimely or has no deadline.
- Whether the one-year/four-year limits also apply alongside the two-year exoneration rule when they would end later than it.
- Whether tolling grounds (other than the four-year cap in P03) apply to factual-innocence claims.
-/

/-!
## Points a checker marked as unclear or missing

- P03's tolling list is applied to both the one-year discovery limit and the four-year limit, with concealment (P06) applied only to the four-year limit. The P06 proviso implies that the other grounds toll both, so this is a fair reading.
- factual-innocence claims (P02) get exactly 2 years from exoneration, with no tolling and no P10 start rule. Before exoneration there is no deadline (isTimely true). This follows the 'Except for a claim...' wording in P03.
- P10 is applied as 'the period starts at the later of the normal start and the future event', for both the discovery limit and the four-year limit.
- deadlines fall on the anniversary date (inclusive), and 29 Feb plus N years in a non-leap year becomes 28 Feb.
- the fee-dispute 'pending' window (P09: 30 days after notice of award, or notice of termination, whichever first) has to be computed by the user and entered as the toll's stop date. The code does not derive it.
- walk has a fuel limit of 60000 days. Extreme tolling plus filing dates more than about 160 years out would give wrong deadlines (not realistic).
-/

namespace CaliforniaLaw.CCP.S340_6

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month, 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Ground for tolling (P03-P09). -/
inductive TollGround where
  /-- Plaintiff has not sustained actual injury (P04). Tolls both limits. -/
  | noActualInjury
  /-- Attorney continues to represent plaintiff on the specific subject matter (P05). -/
  | continuedRepresentation
  /-- Attorney willfully conceals facts known to the attorney (P06). Tolls ONLY the four-year limit. -/
  | willfulConcealment
  /-- Plaintiff under a legal or physical disability restricting ability to sue (P07). -/
  | disability
  /-- Fee/cost dispute pending under B&P Code Article 13 (Sec. 6200 ff.); pending runs from
  the arbitration request until 30 days after notice of award or termination, whichever is first (P08, P09). -/
  | feeDispute
  deriving DecidableEq, Repr

/-- A period during which a tolling ground existed (P03-P09). -/
structure Toll where
  /-- Which ground. -/
  ground : TollGround
  /-- First day the ground existed. -/
  start : Date := {}
  /-- Last day the ground existed; `none` if it still existed on the filing date
  (for feeDispute, this is already the end of the 30-day period). -/
  stop : Option Date := none
  deriving DecidableEq, Repr

/-- A claim against an attorney (P01-P10). -/
structure Case where
  /-- The claim is for actual fraud (excluded from this section) (P01). -/
  isActualFraud : Bool := false
  /-- Date of the wrongful act or omission in performing professional services (P01). -/
  wrongfulActDate : Date := {}
  /-- Date the plaintiff actually discovered, or through reasonable diligence should have
  discovered, the facts constituting the wrongful act or omission (P01). -/
  discoveryDate : Date := {}
  /-- The plaintiff must establish factual innocence of an underlying criminal charge as an
  element of the claim (P02). -/
  requiresFactualInnocence : Bool := false
  /-- Date of postconviction exoneration by final judicial disposition of the criminal
  case; `none` if not exonerated (P02). -/
  exonerationDate : Option Date := none
  /-- The action is based on a written instrument whose effective date depends on a future
  act or event (P10). -/
  basedOnInstrumentWithFutureEvent : Bool := false
  /-- Date of that act or event, when the above is true (P10). The period begins to run then. -/
  instrumentEventDate : Date := {}
  /-- Periods during which tolling grounds existed (P03-P09); may overlap. -/
  tolls : List Toll := []
  /-- Date the action is (or would be) commenced (P01). -/
  filingDate : Date := {}
  deriving DecidableEq, Repr

/-- Helper: build a date. -/
def mkDate (y m d : Nat) : Date := { year := y, month := m, day := d }

/-- Helper: leap year test. -/
def isLeapYear (y : Nat) : Bool := (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

/-- Helper: days in a month. -/
def daysInMonth (y m : Nat) : Nat :=
  match m with
  | 2 => if isLeapYear y then 29 else 28
  | 4 => 30
  | 6 => 30
  | 9 => 30
  | 11 => 30
  | _ => 31

/-- Helper: days in the months before month m of year y. -/
def daysBeforeMonth (y m : Nat) : Nat :=
  ((List.range (m - 1)).map (fun i => daysInMonth y (i + 1))).foldl (· + ·) 0

/-- Helper: a day number, increasing by one per calendar day. -/
def dayNum (d : Date) : Nat :=
  365 * (d.year - 1) + (d.year - 1) / 4 - (d.year - 1) / 100 + (d.year - 1) / 400
    + daysBeforeMonth d.year d.month + d.day

/-- Helper: the next calendar day. -/
def nextDay (d : Date) : Date :=
  if d.day < daysInMonth d.year d.month then
    { year := d.year, month := d.month, day := d.day + 1 }
  else if d.month < 12 then
    { year := d.year, month := d.month + 1, day := 1 }
  else
    { year := d.year + 1, month := 1, day := 1 }

/-- Helper: same month and day n years later (29 Feb becomes 28 Feb in a non-leap year;
see the open points above). -/
def addYears (d : Date) (n : Nat) : Date :=
  let y := d.year + n
  if d.month == 2 && d.day == 29 && !isLeapYear y then
    { year := y, month := 2, day := 28 }
  else
    { year := y, month := d.month, day := d.day }

/-- Helper: the later of two dates. -/
def laterOf (a b : Date) : Date := if dayNum a < dayNum b then b else a

/-- Helper: the earlier of two dates. -/
def earlierOf (a b : Date) : Date := if dayNum b < dayNum a then b else a

/-- Helper: whether the toll covers the day with day number x. A toll with no stop date
lasts through the filing date. -/
def tollCovers (filing : Date) (x : Nat) (t : Toll) : Bool :=
  decide (dayNum t.start ≤ x) && decide (x ≤ dayNum (t.stop.getD filing))

/-- Helper: walk forward day by day from `cur`, not counting tolled days, until `rem`
untolled days have been counted. Returns the last counted day. -/
def walk (isTolled : Date → Bool) : Nat → Nat → Date → Date
  | 0, _, cur => cur
  | fuel + 1, rem, cur =>
    if rem == 0 then cur
    else
      let nx := nextDay cur
      if isTolled nx then walk isTolled fuel rem nx
      else walk isTolled fuel (rem - 1) nx

/-- Helper: where a period of `years` years starting at `start` ends once the tolls
selected by `applies` are added (tolled days are not counted; overlapping tolls count once). -/
def limitDate (c : Case) (start : Date) (years : Nat) (applies : Toll → Bool) : Date :=
  let len := dayNum (addYears start years) - dayNum start
  let ts := c.tolls.filter applies
  walk (fun d => ts.any (tollCovers c.filingDate (dayNum d))) 60000 len start

/-- Helper: P10 - a period starts to run no earlier than the future act or event. -/
def startOf (c : Case) (d : Date) : Date :=
  if c.basedOnInstrumentWithFutureEvent then laterOf d c.instrumentEventDate else d

/-- Last day on which the action may be commenced under this section, or `none` if this
section sets no deadline (actual fraud). Uses one year from discovery or four years from
the act (whichever first), two years from exoneration for factual innocence claims, tolling
(P06 concealment tolls only the four-year limit), and P10 start rules. Does NOT cover
other statutes. -/
/- "shall be commenced within one year after the plaintiff discovers, or through the use of
reasonable diligence should have discovered, the facts ... or four years from the date of the
wrongful act or omission, whichever occurs first." "If the plaintiff is required to establish
the plaintiff's factual innocence ... the action shall be commenced within two years after the
plaintiff achieves postconviction exoneration". "Except for a claim for which the plaintiff is
required to establish ... factual innocence, the time for commencement of legal action shall not
exceed four years except that the period shall be tolled during the time that any of the
following exist" (no injury; continued representation; willful concealment, "this subdivision
shall toll only the four-year limitation"; disability; pending fee dispute). "the period of
limitations ... shall commence to run upon the occurrence of that act or event." -/
def lastDayToFile (c : Case) : Option Date :=
  if c.isActualFraud then none
  else if c.requiresFactualInnocence then c.exonerationDate.map (fun d => addYears d 2)
  else
    let oneYr := limitDate c (startOf c c.discoveryDate) 1
      (fun t => t.ground != TollGround.willfulConcealment)
    let fourYr := limitDate c (startOf c c.wrongfulActDate) 4 (fun _ => true)
    some (earlierOf oneYr fourYr)

/-- Whether the action is timely under this section: filing date is on or before the last
day; true when this section sets no deadline. -/
def isTimely (c : Case) : Bool :=
  match lastDayToFile c with
  | none => true
  | some d => decide (dayNum c.filingDate ≤ dayNum d)

#guard lastDayToFile { wrongfulActDate := mkDate 2020 3 10, discoveryDate := mkDate 2020 6 15 } == some (mkDate 2021 6 15)
#guard isTimely { wrongfulActDate := mkDate 2020 3 10, discoveryDate := mkDate 2020 6 15, filingDate := mkDate 2021 6 15 } == true
#guard isTimely { wrongfulActDate := mkDate 2020 3 10, discoveryDate := mkDate 2020 6 15, filingDate := mkDate 2021 6 16 } == false
#guard isTimely { wrongfulActDate := mkDate 2020 3 10, discoveryDate := mkDate 2020 6 15, filingDate := mkDate 2021 6 14 } == true
#guard lastDayToFile { wrongfulActDate := mkDate 2020 1 1, discoveryDate := mkDate 2023 6 1 } == some (mkDate 2024 1 1)
#guard lastDayToFile { wrongfulActDate := mkDate 2021 1 1, discoveryDate := mkDate 2021 1 1, tolls := [{ ground := TollGround.disability, start := mkDate 2021 3 1, stop := some (mkDate 2021 3 10) }] } == some (mkDate 2022 1 11)
#guard lastDayToFile { wrongfulActDate := mkDate 2021 1 1, discoveryDate := mkDate 2021 1 1, tolls := [{ ground := TollGround.willfulConcealment, start := mkDate 2021 3 1, stop := some (mkDate 2021 3 10) }] } == some (mkDate 2022 1 1)
#guard lastDayToFile { wrongfulActDate := mkDate 2021 1 1, discoveryDate := mkDate 2024 6 1, tolls := [{ ground := TollGround.willfulConcealment, start := mkDate 2021 3 1, stop := some (mkDate 2021 3 10) }] } == some (mkDate 2025 1 11)
#guard lastDayToFile { wrongfulActDate := mkDate 2021 1 1, discoveryDate := mkDate 2021 1 1, tolls := [{ ground := TollGround.noActualInjury, start := mkDate 2021 3 1, stop := some (mkDate 2021 3 10) }, { ground := TollGround.continuedRepresentation, start := mkDate 2021 3 5, stop := some (mkDate 2021 3 15) }] } == some (mkDate 2022 1 16)
#guard lastDayToFile { requiresFactualInnocence := true, exonerationDate := some (mkDate 2022 5 5) } == some (mkDate 2024 5 5)
#guard lastDayToFile { isActualFraud := true } == none
#guard isTimely { isActualFraud := true, filingDate := mkDate 2099 1 1 } == true
#guard lastDayToFile { wrongfulActDate := mkDate 2021 1 1, discoveryDate := mkDate 2021 1 1, basedOnInstrumentWithFutureEvent := true, instrumentEventDate := mkDate 2022 1 1 } == some (mkDate 2023 1 1)

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one-year from discovery is earlier (P01): one year after discovery 2022-05-20 is before four years after act 2024-03-10
#guard (lastDayToFile {wrongfulActDate := ⟨2020, 3, 10⟩, discoveryDate := ⟨2021, 5, 20⟩} == (some ⟨2022, 5, 20⟩ : Option Date))

-- filed on last day of one-year (P01): on the last day
#guard (isTimely {wrongfulActDate := ⟨2020, 3, 10⟩, discoveryDate := ⟨2021, 5, 20⟩, filingDate := ⟨2022, 5, 20⟩} == true)

-- filed one day before one-year end (P01): before the last day
#guard (isTimely {wrongfulActDate := ⟨2020, 3, 10⟩, discoveryDate := ⟨2021, 5, 20⟩, filingDate := ⟨2022, 5, 19⟩} == true)

-- filed one day after one-year end (P01): after the last day
#guard (isTimely {wrongfulActDate := ⟨2020, 3, 10⟩, discoveryDate := ⟨2021, 5, 20⟩, filingDate := ⟨2022, 5, 21⟩} == false)

-- four-year from act is earlier (P01): four years after act 2024-03-10 before one year after discovery 2024-12-01; whichever first
#guard (lastDayToFile {wrongfulActDate := ⟨2020, 3, 10⟩, discoveryDate := ⟨2023, 12, 1⟩} == (some ⟨2024, 3, 10⟩ : Option Date))

-- late discovery, filed on four-year day (P01): on last day
#guard (isTimely {wrongfulActDate := ⟨2020, 3, 10⟩, discoveryDate := ⟨2023, 12, 1⟩, filingDate := ⟨2024, 3, 10⟩} == true)

-- late discovery, filed day after four years (P01): four-year limit passed even though within one year of discovery
#guard (isTimely {wrongfulActDate := ⟨2020, 3, 10⟩, discoveryDate := ⟨2023, 12, 1⟩, filingDate := ⟨2024, 3, 11⟩} == false)

-- both limits same day (P01): both end 2024-03-10
#guard (lastDayToFile {wrongfulActDate := ⟨2020, 3, 10⟩, discoveryDate := ⟨2023, 3, 10⟩} == (some ⟨2024, 3, 10⟩ : Option Date))

-- actual fraud: no deadline (P01): actual fraud excluded from section
#guard (lastDayToFile {isActualFraud := true, wrongfulActDate := ⟨2000, 1, 1⟩, discoveryDate := ⟨2000, 1, 1⟩} == (none : Option Date))

-- actual fraud: timely (P01): section sets no deadline
#guard (isTimely {isActualFraud := true, wrongfulActDate := ⟨2000, 1, 1⟩, discoveryDate := ⟨2000, 1, 1⟩, filingDate := ⟨2020, 1, 1⟩} == true)

-- factual innocence: two years from exoneration (P02): within two years after exoneration
#guard (lastDayToFile {requiresFactualInnocence := true, exonerationDate := some ⟨2022, 6, 15⟩, wrongfulActDate := ⟨2015, 1, 1⟩, discoveryDate := ⟨2015, 1, 1⟩} == (some ⟨2024, 6, 15⟩ : Option Date))

-- factual innocence: filed on last day (P02): on last day
#guard (isTimely {requiresFactualInnocence := true, exonerationDate := some ⟨2022, 6, 15⟩, wrongfulActDate := ⟨2015, 1, 1⟩, discoveryDate := ⟨2015, 1, 1⟩, filingDate := ⟨2024, 6, 15⟩} == true)

-- factual innocence: filed day after (P02): two years after exoneration passed
#guard (isTimely {requiresFactualInnocence := true, exonerationDate := some ⟨2022, 6, 15⟩, wrongfulActDate := ⟨2015, 1, 1⟩, discoveryDate := ⟨2015, 1, 1⟩, filingDate := ⟨2024, 6, 16⟩} == false)

-- continued representation tolls one-year (P01 P03 P05): a year of tolling pushes one-year deadline to about 2022-01
#guard (isTimely {wrongfulActDate := ⟨2020, 1, 1⟩, discoveryDate := ⟨2020, 1, 1⟩, tolls := [{ground := TollGround.continuedRepresentation, start := ⟨2020, 1, 1⟩, stop := some ⟨2020, 12, 31⟩}], filingDate := ⟨2021, 6, 1⟩} == true)

-- no toll: same filing late (P01): one year after discovery ended 2021-01-01
#guard (isTimely {wrongfulActDate := ⟨2020, 1, 1⟩, discoveryDate := ⟨2020, 1, 1⟩, filingDate := ⟨2021, 6, 1⟩} == false)

-- concealment does not toll one-year (P01 P06): concealment tolls only the four-year limit; one-year ended 2021-01-01
#guard (isTimely {wrongfulActDate := ⟨2020, 1, 1⟩, discoveryDate := ⟨2020, 1, 1⟩, tolls := [{ground := TollGround.willfulConcealment, start := ⟨2020, 1, 1⟩, stop := some ⟨2020, 12, 31⟩}], filingDate := ⟨2021, 6, 1⟩} == false)

-- no actual injury tolls one-year (P01 P04): tolled about a year
#guard (isTimely {wrongfulActDate := ⟨2020, 1, 1⟩, discoveryDate := ⟨2020, 1, 1⟩, tolls := [{ground := TollGround.noActualInjury, start := ⟨2020, 1, 1⟩, stop := some ⟨2020, 12, 31⟩}], filingDate := ⟨2021, 6, 1⟩} == true)

-- concealment tolls four-year (P01 P06): four-year limit tolled almost four years; one year from discovery ends 2019-12-01
#guard (isTimely {wrongfulActDate := ⟨2015, 1, 1⟩, discoveryDate := ⟨2018, 12, 1⟩, tolls := [{ground := TollGround.willfulConcealment, start := ⟨2015, 1, 1⟩, stop := some ⟨2018, 11, 30⟩}], filingDate := ⟨2019, 11, 1⟩} == true)

-- without concealment four-year bars it (P01): four years from act ended 2019-01-01
#guard (isTimely {wrongfulActDate := ⟨2015, 1, 1⟩, discoveryDate := ⟨2018, 12, 1⟩, filingDate := ⟨2019, 11, 1⟩} == false)

-- concealment, past one-year from discovery (P01 P06): one year after discovery (2019-12-01) not tolled by concealment
#guard (isTimely {wrongfulActDate := ⟨2015, 1, 1⟩, discoveryDate := ⟨2018, 12, 1⟩, tolls := [{ground := TollGround.willfulConcealment, start := ⟨2015, 1, 1⟩, stop := some ⟨2018, 11, 30⟩}], filingDate := ⟨2019, 12, 15⟩} == false)

-- fee dispute tolls, filed within (P01 P08 P09): about 183 days tolled; deadline about 2021-07
#guard (isTimely {wrongfulActDate := ⟨2020, 1, 1⟩, discoveryDate := ⟨2020, 1, 1⟩, tolls := [{ground := TollGround.feeDispute, start := ⟨2020, 6, 1⟩, stop := some ⟨2020, 11, 30⟩}], filingDate := ⟨2021, 3, 1⟩} == true)

-- fee dispute tolls, filed too late (P01 P08 P09): tolled deadline about 2021-07 has passed
#guard (isTimely {wrongfulActDate := ⟨2020, 1, 1⟩, discoveryDate := ⟨2020, 1, 1⟩, tolls := [{ground := TollGround.feeDispute, start := ⟨2020, 6, 1⟩, stop := some ⟨2020, 11, 30⟩}], filingDate := ⟨2021, 9, 1⟩} == false)

-- ongoing disability (P01 P07): tolled the whole time up to filing
#guard (isTimely {wrongfulActDate := ⟨2020, 1, 1⟩, discoveryDate := ⟨2020, 1, 1⟩, tolls := [{ground := TollGround.disability, start := ⟨2020, 1, 1⟩, stop := none}], filingDate := ⟨2026, 1, 1⟩} == true)

-- instrument with future event: delayed start (P10): period starts 2021-07-01, so at least until 2022-07-01
#guard (isTimely {wrongfulActDate := ⟨2020, 1, 1⟩, discoveryDate := ⟨2020, 1, 1⟩, basedOnInstrumentWithFutureEvent := true, instrumentEventDate := ⟨2021, 7, 1⟩, filingDate := ⟨2022, 3, 1⟩} == true)

end CaliforniaLaw.CCP.S340_6
