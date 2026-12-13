/-!
# Code of Civil Procedure § 340.2

Status: **passed**

## The law

Stats. 1979, Ch. 513. In force from between 1979-01-01 and 1981-01-01 (exact day not in files).

**P01** (a) In any civil action for injury or illness based upon exposure to asbestos, the time for the commencement of the action shall be the later of the following:

**P02** (1) Within one year after the date the plaintiff first suffered disability.

**P03** (2) Within one year after the date the plaintiff either knew, or through the exercise of reasonable diligence should have known, that such disability was caused or contributed to by such exposure.

**P04** (b) “Disability” as used in
subdivision (a) means the loss of time from work as a result of such exposure which precludes the performance of the employee’s regular occupation.

**P05** (c) In an action for the wrongful death of any plaintiff’s decedent, based upon exposure to asbestos, the time for commencement of an action shall be the later of the following:

**P06** (1) Within one year from the date of the death of the plaintiff’s decedent.

**P07** (2) Within one year from the date the plaintiff first knew, or through the exercise of reasonable diligence should have known, that the death was caused or contributed to by such exposure.
-/

/-!
## Choices made where the text is open

- "Knew or should have known" (reasonable diligence) and what counts as "disability" are fact questions for a court; I take the supplied dates as given.
- The header requires both dates, so a missing second date gives none. In law the "later of" might apply with only one date available; a person should decide.
- One year after 29 February: the header says same month and day, so I return 29 February of the next year even when it does not exist.
- Is the deadline "within one year after" the date inclusive of the anniversary day? I take the anniversary date as the last day.
- (c) wrongful death: the plaintiff's knowledge date is used; P07 says "plaintiff first knew" while (a) has no "first". Treated the same.
- A starting date of February 29: "one year after" could land on February 28 or March 1 of the next (non-leap) year, or a non-existent February 29.
- Whether a deadline exists when one date is known but the other (e.g. the knowledge date) never occurs; I treated "the later of" as needing both, per the header, but the section itself does not address it.
-/

/-!
## Points a checker marked as unclear or missing

- If only one of the two trigger dates exists (for example, disability occurred but causation is not yet known), the code returns none. Since the deadline is 'the later of' the two, it cannot be fixed until both are known, so this is fair.
- plusOneYear on Feb 29 gives Feb 29 of a non-leap year. dateLe orders it between Feb 28 and Mar 1, so a Feb 28 filing is timely and a Mar 1 filing is not. Acceptable.
- 'knew or should have known' is a single input date. The earlier of actual and constructive knowledge must be supplied by the caller.
-/

namespace CaliforniaLaw.CCP.S340_2

/-- A calendar date. -/
structure Date where
  year : Nat := 0
  month : Nat := 1
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of asbestos action. -/
inductive ActionKind where
  /-- P01-P03: civil action for injury or illness. -/
  | injury
  /-- P05-P07: wrongful death action for plaintiff's decedent. -/
  | wrongfulDeath
  deriving DecidableEq, Repr

/-- One asbestos claim (CCP 340.2). -/
structure Case where
  /-- Kind of action. -/
  kind : ActionKind := ActionKind.injury
  /-- P01: the action is based on exposure to asbestos. -/
  basedOnAsbestos : Bool := true
  /-- P02, P04: date plaintiff first suffered disability (loss of time from work as a result of
      the exposure that precludes performing the regular occupation); none if never. -/
  firstDisabilityDate : Option Date := none
  /-- P03: date plaintiff knew, or with reasonable diligence should have known, the disability
      was caused or contributed to by the exposure. -/
  disabilityCauseKnownDate : Option Date := none
  /-- P06: date of death of the decedent. -/
  deathDate : Option Date := none
  /-- P07: date plaintiff knew, or with reasonable diligence should have known, the death was
      caused or contributed to by the exposure. -/
  deathCauseKnownDate : Option Date := none
  deriving DecidableEq, Repr

/-- Date `d` is on or before date `e`. -/
def dateLe (d e : Date) : Bool :=
  decide (d.year < e.year)
  || (d.year == e.year && (decide (d.month < e.month) || (d.month == e.month && decide (d.day ≤ e.day))))

/-- Same month and day, one year later. -/
def plusOneYear (d : Date) : Date := { d with year := d.year + 1 }

/-- The later of two dates. -/
def laterDate (a b : Date) : Date := if dateLe a b then b else a

/-- Last day to commence the action: the later of the two one-year dates for the action kind
    (same month and day one year later). none if the section sets no deadline (not asbestos) or
    a needed date is missing. Does NOT cover other limitation periods or tolling. -/
-- (a) "the time for the commencement of the action shall be the later of the following:
-- (1) Within one year after the date the plaintiff first suffered disability. (2) Within one
-- year after the date the plaintiff either knew, or through the exercise of reasonable
-- diligence should have known, that such disability was caused or contributed to by such exposure."
-- (c) wrongful death: later of one year from the date of death and one year from the date the
-- plaintiff first knew or should have known the death was caused by exposure.
-- Both dates are required; if either is missing the result is none (as the header says).
def filingDeadline (c : Case) : Option Date :=
  if c.basedOnAsbestos then
    match c.kind with
    | ActionKind.injury =>
        match c.firstDisabilityDate, c.disabilityCauseKnownDate with
        | some a, some b => some (laterDate (plusOneYear a) (plusOneYear b))
        | _, _ => none
    | ActionKind.wrongfulDeath =>
        match c.deathDate, c.deathCauseKnownDate with
        | some a, some b => some (laterDate (plusOneYear a) (plusOneYear b))
        | _, _ => none
  else none

#guard filingDeadline { firstDisabilityDate := some ⟨2000, 3, 1⟩, disabilityCauseKnownDate := some ⟨2000, 3, 1⟩ } = some ⟨2001, 3, 1⟩
#guard filingDeadline { firstDisabilityDate := some ⟨2000, 3, 1⟩, disabilityCauseKnownDate := some ⟨2002, 5, 9⟩ } = some ⟨2003, 5, 9⟩
#guard filingDeadline { firstDisabilityDate := some ⟨2002, 5, 9⟩, disabilityCauseKnownDate := some ⟨2000, 3, 1⟩ } = some ⟨2003, 5, 9⟩
#guard filingDeadline { firstDisabilityDate := some ⟨2000, 3, 1⟩, disabilityCauseKnownDate := some ⟨2000, 3, 2⟩ } = some ⟨2001, 3, 2⟩
#guard filingDeadline { firstDisabilityDate := some ⟨2000, 4, 1⟩, disabilityCauseKnownDate := some ⟨2000, 3, 31⟩ } = some ⟨2001, 4, 1⟩
#guard filingDeadline { basedOnAsbestos := false, firstDisabilityDate := some ⟨2000, 3, 1⟩, disabilityCauseKnownDate := some ⟨2000, 3, 1⟩ } = none
#guard filingDeadline { firstDisabilityDate := some ⟨2000, 3, 1⟩ } = none
#guard filingDeadline { kind := .wrongfulDeath, deathDate := some ⟨2010, 1, 15⟩, deathCauseKnownDate := some ⟨2011, 6, 1⟩ } = some ⟨2012, 6, 1⟩
#guard filingDeadline { kind := .wrongfulDeath, deathDate := some ⟨2010, 12, 31⟩, deathCauseKnownDate := some ⟨2010, 1, 1⟩ } = some ⟨2011, 12, 31⟩
#guard filingDeadline { kind := .wrongfulDeath, deathDate := some ⟨2010, 12, 31⟩ } = none
#guard filingDeadline { kind := .wrongfulDeath, firstDisabilityDate := some ⟨2000, 3, 1⟩, disabilityCauseKnownDate := some ⟨2000, 3, 1⟩ } = none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- injury, knowledge later (P01 P02 P03): later of 2021-03-05 and 2021-06-10
#guard (filingDeadline {kind := ActionKind.injury, firstDisabilityDate := some {year := 2020, month := 3, day := 5}, disabilityCauseKnownDate := some {year := 2020, month := 6, day := 10}} == some ({year := 2021, month := 6, day := 10} : Date))

-- injury, disability later (P01 P02 P03): later of 2021-06-10 and 2021-03-05
#guard (filingDeadline {kind := ActionKind.injury, firstDisabilityDate := some {year := 2020, month := 6, day := 10}, disabilityCauseKnownDate := some {year := 2020, month := 3, day := 5}} == some ({year := 2021, month := 6, day := 10} : Date))

-- injury, same day (P01 P02 P03): both one-year dates equal
#guard (filingDeadline {kind := ActionKind.injury, firstDisabilityDate := some {year := 2020, month := 3, day := 5}, disabilityCauseKnownDate := some {year := 2020, month := 3, day := 5}} == some ({year := 2021, month := 3, day := 5} : Date))

-- injury, across new year (P01 P02 P03): 2021-01-01 is later than 2020-12-31
#guard (filingDeadline {kind := ActionKind.injury, firstDisabilityDate := some {year := 2019, month := 12, day := 31}, disabilityCauseKnownDate := some {year := 2020, month := 1, day := 1}} == some ({year := 2021, month := 1, day := 1} : Date))

-- injury, one day apart (P01 P02 P03): later by one day
#guard (filingDeadline {kind := ActionKind.injury, firstDisabilityDate := some {year := 2020, month := 5, day := 21}, disabilityCauseKnownDate := some {year := 2020, month := 5, day := 20}} == some ({year := 2021, month := 5, day := 21} : Date))

-- injury, later year smaller month (P01 P02 P03): year decides before month
#guard (filingDeadline {kind := ActionKind.injury, firstDisabilityDate := some {year := 2019, month := 11, day := 1}, disabilityCauseKnownDate := some {year := 2020, month := 2, day := 1}} == some ({year := 2021, month := 2, day := 1} : Date))

-- injury, no disability date (P02): needed date missing
#guard (filingDeadline {kind := ActionKind.injury, disabilityCauseKnownDate := some {year := 2020, month := 2, day := 1}} == (none : Option Date))

-- injury, not asbestos (P01): section only for asbestos
#guard (filingDeadline {kind := ActionKind.injury, basedOnAsbestos := false, firstDisabilityDate := some {year := 2020, month := 3, day := 5}, disabilityCauseKnownDate := some {year := 2020, month := 6, day := 10}} == (none : Option Date))

-- injury ignores death dates (P01): injury action uses disability dates, which are missing
#guard (filingDeadline {kind := ActionKind.injury, deathDate := some {year := 2020, month := 3, day := 5}, deathCauseKnownDate := some {year := 2020, month := 6, day := 10}} == (none : Option Date))

-- death, knowledge later (P05 P06 P07): later of 2022-04-01 and 2022-09-15
#guard (filingDeadline {kind := ActionKind.wrongfulDeath, deathDate := some {year := 2021, month := 4, day := 1}, deathCauseKnownDate := some {year := 2021, month := 9, day := 15}} == some ({year := 2022, month := 9, day := 15} : Date))

-- death, death later (P05 P06 P07): later of 2022-09-15 and 2022-04-01
#guard (filingDeadline {kind := ActionKind.wrongfulDeath, deathDate := some {year := 2021, month := 9, day := 15}, deathCauseKnownDate := some {year := 2021, month := 4, day := 1}} == some ({year := 2022, month := 9, day := 15} : Date))

-- death, knowledge years later (P05 P06 P07): 2019-01-03 later than 2016-12-20
#guard (filingDeadline {kind := ActionKind.wrongfulDeath, deathDate := some {year := 2015, month := 12, day := 20}, deathCauseKnownDate := some {year := 2018, month := 1, day := 3}} == some ({year := 2019, month := 1, day := 3} : Date))

-- death, no death date (P06): needed date missing
#guard (filingDeadline {kind := ActionKind.wrongfulDeath, deathCauseKnownDate := some {year := 2021, month := 4, day := 1}} == (none : Option Date))

-- death ignores disability dates (P05): death action uses death dates, which are missing
#guard (filingDeadline {kind := ActionKind.wrongfulDeath, firstDisabilityDate := some {year := 2020, month := 3, day := 5}, disabilityCauseKnownDate := some {year := 2020, month := 6, day := 10}} == (none : Option Date))

-- death, not asbestos (P05): section only for asbestos
#guard (filingDeadline {kind := ActionKind.wrongfulDeath, basedOnAsbestos := false, deathDate := some {year := 2021, month := 4, day := 1}, deathCauseKnownDate := some {year := 2021, month := 9, day := 15}} == (none : Option Date))

end CaliforniaLaw.CCP.S340_2
