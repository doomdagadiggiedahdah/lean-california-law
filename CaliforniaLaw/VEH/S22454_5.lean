/-!
# Vehicle Code § 22454.5

Status: **passed**

## The law

Stats. 1990, Ch. 1296, Sec. 2 (SB 2061, 1989-90 session). In force from 1991-01-01.

**P01** Notwithstanding Section 42001, a person convicted of a first violation of Section 22454 shall be punished by a fine of not less than one hundred fifty dollars ($150) or more than two hundred fifty dollars ($250).

**P02** A person convicted of a second separate violation of Section 22454 shall be punished by a fine of not less than five hundred dollars ($500) or more than one thousand dollars ($1,000).

**P03** If a person is convicted of a third or subsequent violation of Section 22454 and the offense occurred within three years of two or more separate violations of Section 22454, the Department of Motor Vehicles shall suspend the person’s privilege to operate a motor vehicle for one year.
-/

/-!
## Choices made where the text is open

- "Not less than $150 or more than $250": read as the range $150 to $250 (same for $500 to $1,000). Please confirm.
- Is exactly three years (same month and day) "within three years"? I counted it as within.
- "Within three years of two or more separate violations": I read this as at least two prior violations, each no more than three years before the offense. It could instead mean the three-year window runs from the earliest prior, or that the priors must be within three years of each other.
- Is a prior violation counted by its offense date or by its conviction date? The header gives only one date per prior; I used it as the violation date.
- Leap-day anniversaries (Feb 29) are not handled specially.
- Third or later violation: no fine is set by this section (Section 42001 default applies). I return 0 as the header says.
- Is the one-year suspension a fixed 12 months? I used 12.
- P03: a prior violation exactly three years (to the day) before the offense — whether that is "within three years".
-/

/-!
## Points a checker marked as unclear or missing

- P03 'within three years of two or more separate violations' is read as priors on or before the offense date, no more than 3 years back, third anniversary included. The words don't say the other violations must come before the offense. A violation dated after this offense but convicted earlier would not be counted by withinThreeYears (e.g. offense 2020-06-15, other violations 2021-01-01 and 2021-02-01 -> 0). The field doc defines priors as 'earlier', so this was treated as a modelling choice, not a counterexample.
- P03 needs both a third+ conviction and two violations within three years. The code checks only the second, but two qualifying priors imply length >= 2, i.e. a third+ conviction, so the results agree.
- 'not less than $X or more than $Y' read as the inclusive range X..Y.
- P01-P03 set no fine range for a third or later conviction. The code returns 0/0, which is a sentinel for 'no fine set here', not a $0 cap.
-/

namespace CaliforniaLaw.VEH.S22454_5

/-- A calendar date (Gregorian). -/
structure Date where
  /-- Four-digit year. -/
  year : Nat
  /-- Month 1-12. -/
  month : Nat
  /-- Day of month 1-31. -/
  day : Nat
  deriving DecidableEq, Repr

/-- The person being sentenced for a conviction under Vehicle Code 22454 (P01-P03). -/
structure Case where
  /-- Date this offense under Section 22454 occurred (P03). -/
  offenseDate : Date
  /-- Dates of the person's OTHER, earlier, separate violations of Section 22454 for which they were convicted
  (the current conviction is not in this list). The list length decides first / second / third-or-later (P01-P03). -/
  priorViolationDates : List Date := []
  deriving DecidableEq, Repr

/-- Minimum fine in cents the section requires for the current conviction: 15000 for a first violation (P01),
50000 for a second separate violation (P02). Returns 0 when the section sets no fine (third or later violation). -/
/- "a person convicted of a first violation of Section 22454 shall be punished by a fine of not less than one hundred fifty dollars ($150) or more than two hundred fifty dollars ($250).
   A person convicted of a second separate violation ... not less than five hundred dollars ($500) or more than one thousand dollars ($1,000)."
   "not less than X or more than Y" is read as the range X to Y. -/
def minFineCents (c : Case) : Nat :=
  match c.priorViolationDates.length with
  | 0 => 15000
  | 1 => 50000
  | _ => 0

/-- Maximum fine in cents the section allows for the current conviction: 25000 for a first violation (P01),
100000 for a second (P02). Returns 0 when the section sets no fine (third or later). -/
/- Same quotation as above (P01, P02). -/
def maxFineCents (c : Case) : Nat :=
  match c.priorViolationDates.length with
  | 0 => 25000
  | 1 => 100000
  | _ => 0

/-- Helper: a is on or before b. -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year) ||
    (a.year == b.year && (decide (a.month < b.month) || (a.month == b.month && decide (a.day ≤ b.day))))

/-- Helper: the offense is not before the prior violation and is within three years of it (inclusive of the third anniversary). -/
def withinThreeYears (prior offense : Date) : Bool :=
  dateLe prior offense && dateLe offense { year := prior.year + 3, month := prior.month, day := prior.day }

/-- Months of DMV suspension of the privilege to operate a motor vehicle required under P03: 12 if the conviction is
a third or subsequent violation and the offense occurred within three years of two or more separate violations;
otherwise 0. Does not cover any other penalty. -/
/- "If a person is convicted of a third or subsequent violation of Section 22454 and the offense occurred within three years of two or more separate violations of Section 22454, the Department of Motor Vehicles shall suspend the person's privilege to operate a motor vehicle for one year."
   Read as: at least two prior violations each within three years before the offense (the third anniversary counts as within). -/
def suspensionMonths (c : Case) : Nat :=
  if 2 ≤ (c.priorViolationDates.filter (fun p => withinThreeYears p c.offenseDate)).length then 12 else 0

#guard minFineCents { offenseDate := ⟨2020, 6, 15⟩ } == 15000
#guard maxFineCents { offenseDate := ⟨2020, 6, 15⟩ } == 25000
#guard minFineCents { offenseDate := ⟨2020, 6, 15⟩, priorViolationDates := [⟨2019, 1, 1⟩] } == 50000
#guard maxFineCents { offenseDate := ⟨2020, 6, 15⟩, priorViolationDates := [⟨2019, 1, 1⟩] } == 100000
#guard minFineCents { offenseDate := ⟨2020, 6, 15⟩, priorViolationDates := [⟨2019, 1, 1⟩, ⟨2018, 1, 1⟩] } == 0
#guard maxFineCents { offenseDate := ⟨2020, 6, 15⟩, priorViolationDates := [⟨2019, 1, 1⟩, ⟨2018, 1, 1⟩] } == 0
#guard suspensionMonths { offenseDate := ⟨2020, 6, 15⟩ } == 0
#guard suspensionMonths { offenseDate := ⟨2020, 6, 15⟩, priorViolationDates := [⟨2019, 1, 1⟩] } == 0
#guard suspensionMonths { offenseDate := ⟨2020, 6, 15⟩, priorViolationDates := [⟨2019, 1, 1⟩, ⟨2018, 1, 1⟩] } == 12
#guard suspensionMonths { offenseDate := ⟨2020, 6, 15⟩, priorViolationDates := [⟨2017, 6, 15⟩, ⟨2018, 1, 1⟩] } == 12
#guard suspensionMonths { offenseDate := ⟨2020, 6, 15⟩, priorViolationDates := [⟨2017, 6, 14⟩, ⟨2018, 1, 1⟩] } == 0
#guard suspensionMonths { offenseDate := ⟨2020, 6, 15⟩, priorViolationDates := [⟨2010, 1, 1⟩, ⟨2012, 1, 1⟩, ⟨2019, 1, 1⟩, ⟨2018, 5, 5⟩] } == 12

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- first min (P01): $150
#guard (minFineCents {offenseDate := ⟨2023, 6, 1⟩} == 15000)

-- first max (P01): $250
#guard (maxFineCents {offenseDate := ⟨2023, 6, 1⟩} == 25000)

-- first no suspension (P03): not third
#guard (suspensionMonths {offenseDate := ⟨2023, 6, 1⟩} == 0)

-- second min (P02): $500
#guard (minFineCents {offenseDate := ⟨2023, 6, 1⟩, priorViolationDates := [(⟨2023, 1, 1⟩ : Date)]} == 50000)

-- second max (P02): $1,000
#guard (maxFineCents {offenseDate := ⟨2023, 6, 1⟩, priorViolationDates := [(⟨2023, 1, 1⟩ : Date)]} == 100000)

-- second no suspension (P02 P03): only one prior
#guard (suspensionMonths {offenseDate := ⟨2023, 6, 1⟩, priorViolationDates := [(⟨2023, 1, 1⟩ : Date)]} == 0)

-- second with old prior (P02): no time limit on second
#guard (minFineCents {offenseDate := ⟨2023, 6, 1⟩, priorViolationDates := [(⟨2010, 1, 1⟩ : Date)]} == 50000)

-- third recent suspension (P03): two priors within 3 years
#guard (suspensionMonths {offenseDate := ⟨2023, 6, 1⟩, priorViolationDates := [(⟨2022, 1, 1⟩ : Date), ⟨2022, 6, 1⟩]} == 12)

-- third min fine none (P01 P02): no fine set for third
#guard (minFineCents {offenseDate := ⟨2023, 6, 1⟩, priorViolationDates := [(⟨2022, 1, 1⟩ : Date), ⟨2022, 6, 1⟩]} == 0)

-- third max fine none (P01 P02): no fine set for third
#guard (maxFineCents {offenseDate := ⟨2023, 6, 1⟩, priorViolationDates := [(⟨2022, 1, 1⟩ : Date), ⟨2022, 6, 1⟩]} == 0)

-- third one prior old (P03): only one prior within 3 years
#guard (suspensionMonths {offenseDate := ⟨2023, 6, 1⟩, priorViolationDates := [(⟨2019, 1, 1⟩ : Date), ⟨2022, 1, 1⟩]} == 0)

-- third prior one day inside 3 years (P03): 2020-06-02 is within 3 years of 2023-06-01
#guard (suspensionMonths {offenseDate := ⟨2023, 6, 1⟩, priorViolationDates := [(⟨2020, 6, 2⟩ : Date), ⟨2022, 1, 1⟩]} == 12)

-- third prior one day outside 3 years (P03): 2020-05-31 is more than 3 years before
#guard (suspensionMonths {offenseDate := ⟨2023, 6, 1⟩, priorViolationDates := [(⟨2020, 5, 31⟩ : Date), ⟨2022, 1, 1⟩]} == 0)

-- fifth with two recent (P03): two or more within 3 years
#guard (suspensionMonths {offenseDate := ⟨2023, 6, 1⟩, priorViolationDates := [(⟨2015, 1, 1⟩ : Date), ⟨2018, 1, 1⟩, ⟨2022, 1, 1⟩, ⟨2023, 1, 1⟩]} == 12)

-- fourth with one recent (P03): only one within 3 years
#guard (suspensionMonths {offenseDate := ⟨2023, 6, 1⟩, priorViolationDates := [(⟨2015, 1, 1⟩ : Date), ⟨2016, 1, 1⟩, ⟨2022, 1, 1⟩]} == 0)

-- third all old (P03): none within 3 years
#guard (suspensionMonths {offenseDate := ⟨2023, 6, 1⟩, priorViolationDates := [(⟨2010, 1, 1⟩ : Date), ⟨2011, 1, 1⟩]} == 0)

end CaliforniaLaw.VEH.S22454_5
