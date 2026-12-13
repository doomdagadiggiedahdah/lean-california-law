/-!
# Civil Code § 1785.33

Status: **passed**

## The law

Stats. 1997, Ch. 768, Sec. 5 (AB 156, 1997-98 session). In force from 1998-07-01.

**P01** An action to enforce any liability created under this chapter may be brought in any appropriate court of competent jurisdiction within two years from the date the plaintiff knew of, or should have known of, the violation of this title, but not more than seven years from the earliest date on which liability could have arisen, except that where a defendant has materially and willfully misrepresented any information required under this chapter to be disclosed to a consumer and the information so misrepresented is material to the establishment of the
defendant’s liability to the consumer under this chapter, the action may be brought at any time within two years after the discovery by the consumer of the misrepresentation.
-/

/-!
## Choices made where the text is open

- When the misrepresentation exception applies, I read it as replacing both the two-year and the seven-year limits (so only "two years after discovery" counts). It could instead be read as an extra route that leaves the seven-year cap in place.
- If the exception's facts are present but no discovery date is given, the ordinary limits are used.
- "Two years from" and "seven years from" are counted as the same month and day, n years later; the last day counts as in time. A Feb 29 start date is not given special treatment.
- Whether the plaintiff "should have known" and whether the misrepresentation was "willful" and "material" are taken as given facts.
- Filing exactly on the two-year (or seven-year) calendar anniversary: whether "within two years" / "not more than seven years" includes the anniversary day itself.
- When the misrepresentation exception applies, whether the action is also still timely under the normal two-year/seven-year rule if filed more than two years after discovery (whether the exception replaces or adds to the general rule).
- Leap-day dates (Feb 29) and how anniversaries are counted from them.
-/

/-!
## Points a checker marked as unclear or missing

- the clock runs from when the plaintiff knew or should have known of the violation. The model takes one date, the earliest. That is a fair reading.
- 'except that ... may be brought at any time within two years after discovery' could replace the general rule when the misrepresentation conditions are met, rather than add to it; the code takes the OR (exception only extends time), a fair reading.
- anniversary boundary is included (filing on the second/seventh anniversary is timely); fair.
-/

namespace CaliforniaLaw.CIV.S1785_33

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2020. -/
  year : Nat := 2000
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- One action to enforce liability under the chapter (CIV 1785.33, P01). -/
structure Case where
  /-- Date the action is brought (filed) (P01). -/
  filingDate : Date := {}
  /-- Earliest date the plaintiff knew or should have known of the violation (P01). -/
  knewOrShouldHaveKnownDate : Date := {}
  /-- Earliest date on which liability could have arisen (P01). -/
  earliestLiabilityDate : Date := {}
  /-- The defendant materially and willfully misrepresented information required under the chapter to be disclosed to the consumer (P01). -/
  willfulMaterialMisrepresentation : Bool := false
  /-- The misrepresented information is material to establishing the defendant's liability to the consumer under the chapter (P01). -/
  misrepresentationMaterialToLiability : Bool := false
  /-- Date the consumer discovered the misrepresentation, if it was discovered (P01). -/
  misrepresentationDiscoveryDate : Option Date := none
  deriving DecidableEq, Repr

/-- Helper: a is on or before b. -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year)
    || (a.year == b.year
        && (decide (a.month < b.month) || (a.month == b.month && decide (a.day ≤ b.day))))

/-- Helper: same month and day, n years later (no leap-day adjustment). -/
def addYears (d : Date) (n : Nat) : Date := { d with year := d.year + n }

/- "within two years from the date the plaintiff knew of, or should have known of, the violation of this title, but not more than seven years from the earliest date on which liability could have arisen"
Both limits must hold: filing on or before the second anniversary of knowledge AND on or before the seventh anniversary of the earliest liability date. -/
def withinGeneralLimits (c : Case) : Bool :=
  dateLe c.filingDate (addYears c.knewOrShouldHaveKnownDate 2)
    && dateLe c.filingDate (addYears c.earliestLiabilityDate 7)

/- "except that where a defendant has materially and willfully misrepresented any information required under this chapter to be disclosed to a consumer and the information so misrepresented is material to the establishment of the defendant's liability to the consumer under this chapter, the action may be brought at any time within two years after the discovery by the consumer of the misrepresentation."
The exception needs the willful misrepresentation, materiality to liability, and a discovery date; then filing on or before two years after discovery. -/
def withinMisrepresentationLimit (c : Case) : Bool :=
  match c.misrepresentationDiscoveryDate with
  | some disc =>
      c.willfulMaterialMisrepresentation && c.misrepresentationMaterialToLiability
        && dateLe c.filingDate (addYears disc 2)
  | none => false

/- Reading chosen: the action is in time if EITHER the general limits are met OR the exception's limit is met (the exception can only add time; the header says "or"). -/
/-- True if the action is filed in time under CIV 1785.33: within two years of knowledge/should-have-known and not over seven years from the earliest liability date; or, if the misrepresentation exception applies, within two years after discovery of the misrepresentation. Does NOT cover whether the court is appropriate or whether liability exists. -/
def filedInTime (c : Case) : Bool :=
  withinGeneralLimits c || withinMisrepresentationLimit c

def d (y m dd : Nat) : Date := { year := y, month := m, day := dd }

#guard filedInTime {} = true
#guard filedInTime { filingDate := d 2022 1 1, knewOrShouldHaveKnownDate := d 2020 1 1, earliestLiabilityDate := d 2018 1 1 } = true
#guard filedInTime { filingDate := d 2022 1 2, knewOrShouldHaveKnownDate := d 2020 1 1, earliestLiabilityDate := d 2018 1 1 } = false
#guard filedInTime { filingDate := d 2022 1 1, knewOrShouldHaveKnownDate := d 2021 6 1, earliestLiabilityDate := d 2015 1 1 } = true
#guard filedInTime { filingDate := d 2022 1 2, knewOrShouldHaveKnownDate := d 2021 6 1, earliestLiabilityDate := d 2015 1 1 } = false
#guard filedInTime { filingDate := d 2022 1 1, knewOrShouldHaveKnownDate := d 2021 6 1, earliestLiabilityDate := d 2014 12 31 } = false
#guard filedInTime { filingDate := d 2025 5 1, knewOrShouldHaveKnownDate := d 2010 1 1, earliestLiabilityDate := d 2010 1 1, willfulMaterialMisrepresentation := true, misrepresentationMaterialToLiability := true, misrepresentationDiscoveryDate := some (d 2023 5 1) } = true
#guard filedInTime { filingDate := d 2025 5 2, knewOrShouldHaveKnownDate := d 2010 1 1, earliestLiabilityDate := d 2010 1 1, willfulMaterialMisrepresentation := true, misrepresentationMaterialToLiability := true, misrepresentationDiscoveryDate := some (d 2023 5 1) } = false
#guard filedInTime { filingDate := d 2025 5 1, knewOrShouldHaveKnownDate := d 2010 1 1, earliestLiabilityDate := d 2010 1 1, willfulMaterialMisrepresentation := true, misrepresentationMaterialToLiability := false, misrepresentationDiscoveryDate := some (d 2023 5 1) } = false
#guard filedInTime { filingDate := d 2025 5 1, knewOrShouldHaveKnownDate := d 2010 1 1, earliestLiabilityDate := d 2010 1 1, willfulMaterialMisrepresentation := true, misrepresentationMaterialToLiability := true, misrepresentationDiscoveryDate := none } = false
#guard filedInTime { filingDate := d 2025 5 1, knewOrShouldHaveKnownDate := d 2010 1 1, earliestLiabilityDate := d 2010 1 1, willfulMaterialMisrepresentation := false, misrepresentationMaterialToLiability := true, misrepresentationDiscoveryDate := some (d 2023 5 1) } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 1 year after knowledge, inside 7 years (P01): within two years of knowledge and under seven years from liability
#guard (filedInTime {earliestLiabilityDate := {year := 2019, month := 1, day := 1}, knewOrShouldHaveKnownDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2021, month := 3, day := 15}} == true)

-- few months after knowledge (P01): well within both limits
#guard (filedInTime {earliestLiabilityDate := {year := 2019, month := 1, day := 1}, knewOrShouldHaveKnownDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2020, month := 6, day := 1}} == true)

-- one day before 2-year anniversary of knowledge (P01): still within two years
#guard (filedInTime {earliestLiabilityDate := {year := 2019, month := 1, day := 1}, knewOrShouldHaveKnownDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2022, month := 3, day := 14}} == true)

-- one day after 2-year anniversary of knowledge (P01): more than two years after knowledge
#guard (filedInTime {earliestLiabilityDate := {year := 2019, month := 1, day := 1}, knewOrShouldHaveKnownDate := {year := 2020, month := 3, day := 15}, filingDate := {year := 2022, month := 3, day := 16}} == false)

-- one day before 7-year limit (P01): under seven years from liability and within two years of knowledge
#guard (filedInTime {earliestLiabilityDate := {year := 2010, month := 6, day := 1}, knewOrShouldHaveKnownDate := {year := 2016, month := 6, day := 1}, filingDate := {year := 2017, month := 5, day := 31}} == true)

-- one day after 7-year limit (P01): more than seven years from earliest liability even though within two years of knowledge
#guard (filedInTime {earliestLiabilityDate := {year := 2010, month := 6, day := 1}, knewOrShouldHaveKnownDate := {year := 2016, month := 6, day := 1}, filingDate := {year := 2017, month := 6, day := 2}} == false)

-- late knowledge, 8 years after liability (P01): seven-year cap bars it
#guard (filedInTime {earliestLiabilityDate := {year := 2010, month := 6, day := 1}, knewOrShouldHaveKnownDate := {year := 2018, month := 1, day := 1}, filingDate := {year := 2018, month := 6, day := 1}} == false)

-- misrepresentation exception, 1 year after discovery, 16 years after liability (P01): exception: any time within two years after discovery
#guard (filedInTime {earliestLiabilityDate := {year := 2005, month := 1, day := 1}, knewOrShouldHaveKnownDate := {year := 2006, month := 1, day := 1}, willfulMaterialMisrepresentation := true, misrepresentationMaterialToLiability := true, misrepresentationDiscoveryDate := some {year := 2020, month := 1, day := 10}, filingDate := {year := 2021, month := 1, day := 9}} == true)

-- exception, one day before 2 years after discovery (P01): within two years after discovery
#guard (filedInTime {earliestLiabilityDate := {year := 2005, month := 1, day := 1}, knewOrShouldHaveKnownDate := {year := 2006, month := 1, day := 1}, willfulMaterialMisrepresentation := true, misrepresentationMaterialToLiability := true, misrepresentationDiscoveryDate := some {year := 2020, month := 1, day := 10}, filingDate := {year := 2022, month := 1, day := 9}} == true)

-- exception, one day after 2 years after discovery (P01): past two years after discovery and past normal limits
#guard (filedInTime {earliestLiabilityDate := {year := 2005, month := 1, day := 1}, knewOrShouldHaveKnownDate := {year := 2006, month := 1, day := 1}, willfulMaterialMisrepresentation := true, misrepresentationMaterialToLiability := true, misrepresentationDiscoveryDate := some {year := 2020, month := 1, day := 10}, filingDate := {year := 2022, month := 1, day := 11}} == false)

-- willful but not material to liability (P01): exception needs both conditions; normal limits expired
#guard (filedInTime {earliestLiabilityDate := {year := 2005, month := 1, day := 1}, knewOrShouldHaveKnownDate := {year := 2006, month := 1, day := 1}, willfulMaterialMisrepresentation := true, misrepresentationMaterialToLiability := false, misrepresentationDiscoveryDate := some {year := 2020, month := 1, day := 10}, filingDate := {year := 2021, month := 1, day := 9}} == false)

-- material to liability but not willful misrepresentation (P01): exception needs both conditions; normal limits expired
#guard (filedInTime {earliestLiabilityDate := {year := 2005, month := 1, day := 1}, knewOrShouldHaveKnownDate := {year := 2006, month := 1, day := 1}, willfulMaterialMisrepresentation := false, misrepresentationMaterialToLiability := true, misrepresentationDiscoveryDate := some {year := 2020, month := 1, day := 10}, filingDate := {year := 2021, month := 1, day := 9}} == false)

-- exception flags but no discovery, normal limits expired (P01): no discovery date to run from; normal limits expired
#guard (filedInTime {earliestLiabilityDate := {year := 2005, month := 1, day := 1}, knewOrShouldHaveKnownDate := {year := 2006, month := 1, day := 1}, willfulMaterialMisrepresentation := true, misrepresentationMaterialToLiability := true, misrepresentationDiscoveryDate := none, filingDate := {year := 2021, month := 1, day := 9}} == false)

-- exception flags, no discovery, within normal limits (P01): normal two-year/seven-year rule satisfied
#guard (filedInTime {earliestLiabilityDate := {year := 2019, month := 1, day := 1}, knewOrShouldHaveKnownDate := {year := 2020, month := 3, day := 15}, willfulMaterialMisrepresentation := true, misrepresentationMaterialToLiability := true, misrepresentationDiscoveryDate := none, filingDate := {year := 2021, month := 3, day := 15}} == true)

-- audit 1 case 0 (whole section): Filing in 2023 is within two years of knowledge (mid-2021) and within seven years of 2020, so the general rule is met. The misrepresentation clause says the action 'may' also be brought within two years of discovery. That extends the time to sue; it does not replace the general period, so the expired discovery window does not bar a suit that is timely under the general rule.
#guard (filedInTime { filingDate := { year := 2023 }, knewOrShouldHaveKnownDate := { year := 2021, month := 6 }, earliestLiabilityDate := { year := 2020 }, willfulMaterialMisrepresentation := true, misrepresentationMaterialToLiability := true, misrepresentationDiscoveryDate := some { year := 2020, month := 6 } } == true)

end CaliforniaLaw.CIV.S1785_33
