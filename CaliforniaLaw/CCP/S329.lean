/-!
# Code of Civil Procedure § 329

Status: **passed**

## The law

Stats. 1981, Ch. 714, Sec. 68. In force from between 1981-01-01 and 1983-01-01 (exact day not in files).

**P01** The time within which an action for the foreclosure of a lien securing an assessment against real property for street improvements, the proceedings for which are prescribed by legislation of any political unit other than the state, may be commenced, shall be two years from and after the date on which the assessment, or any bond secured thereby, or the last installment of the assessment or bond, shall be due, or, as to existing rights of action not heretofore barred, one year after the effective date hereof, whichever time is later.

**P02** After that time, if the lien has not been otherwise removed, the lien ceases to exist and the assessment is conclusively
presumed to be paid.

**P03** The official having charge of the records of the assessment shall mark it “Conclusively presumed paid,” if, at the expiration of the time within which such action might be brought he has received no written notice of the pendency of the action.
-/

/-!
## Choices made where the text is open

- "Two years from and after the date": I take the last day to sue to be the second anniversary of the due date (an action on that day is in time; the time has expired from the next day). The same for "one year after the effective date". Leap-day dates are not specially handled.
- "At the expiration of the time" (P03): read as the time being expired once `asOf` is after the last day.
- The "whichever time is later" choice: I use the one-year-after-effective-date alternative only when `existingRightNotBarred` is true, as the text ties it to "existing rights of action not heretofore barred".
- An action commenced after the deadline does not save the lien; an action commenced "in time" is judged only by its commencement date, not by whether it is still pending.
- Under P03, I do not check whether an action was actually commenced in time; only whether the official got written notice. If an action was timely but no notice reached the official, the official must still mark it, as the text says.
- Whether P02 (lien ceases) applies when the official received notice of a pending action but no action was actually commenced is not stated; I follow the facts (no action in time means the lien ceases).
- Last due date of February 29: what "two years from and after" that date is (Feb 28 or Mar 1) is not settled.
- Whether "two years from and after the date" ends on the anniversary or the day before; answers here follow the header's definition (anniversary is the last day).
- Marking duty when the lien was otherwise removed (e.g. paid) and no notice of action received: P03 does not say.
-/

/-!
## Points a checker marked as unclear or missing

- P02 — read literally, the lien ceases after the time runs unless it was 'otherwise removed'. The section does not say that an action commenced in time keeps the lien alive. The code adds that exception (actionInTime), which is a sensible reading of a limitations period.
- P01 — 'two years from and after the date' is coded with the anniversary as the last day. This is fair.
- P02 — what happens to the lien if a timely action is later dismissed cannot be expressed with these facts.
-/

namespace CaliforniaLaw.CCP.S329

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month, 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- A lien securing a street-improvement assessment (P01-P03). -/
structure Case where
  /-- The lien secures an assessment against real property for street improvements (P01). -/
  isStreetImprovementAssessmentLien : Bool := true
  /-- The proceedings are prescribed by legislation of a political unit other than the state (P01). -/
  byNonStatepoliticalUnit : Bool := true
  /-- Date on which the assessment, or any bond secured by it, or the last installment of the assessment or bond, is due; use the latest of these (P01). -/
  lastDueDate : Date := {}
  /-- The right of action already existed and was not barred before the section's effective date (P01 "existing rights of action not heretofore barred"). -/
  existingRightNotBarred : Bool := false
  /-- The section's effective date (P01 "one year after the effective date hereof"). -/
  effectiveDate : Date := {}
  /-- The date as of which the question is asked. -/
  asOf : Date := {}
  /-- Date on which an action to foreclose the lien was actually commenced; none if no action was commenced. Whether it was in time is for the functions to work out against the deadline (P01). -/
  actionCommencedOn : Option Date := none
  /-- The lien was otherwise removed (for example paid or released) other than by this section (P02). -/
  lienOtherwiseRemoved : Bool := false
  /-- The official in charge of the records of the assessment received written notice of the pendency of an action by the time the period to sue expired (P03). -/
  officialReceivedNoticeOfAction : Bool := false
  deriving DecidableEq, Repr

/-- Helper: strictly earlier date. -/
def dateLt (a b : Date) : Bool :=
  decide (a.year < b.year) ||
  (a.year == b.year && (decide (a.month < b.month) || (a.month == b.month && decide (a.day < b.day))))

/-- Helper: earlier or same date. -/
def dateLe (a b : Date) : Bool := !dateLt b a

/-- Helper: later of two dates. -/
def dateMax (a b : Date) : Date := if dateLt a b then b else a

/-- Helper: the same calendar day, `n` years later. -/
def addYears (d : Date) (n : Nat) : Date := { year := d.year + n, month := d.month, day := d.day }

/-- Last day to commence a foreclosure action: the later of two years after `lastDueDate` and, if `existingRightNotBarred`, one year after `effectiveDate` (P01). None if the section does not apply (not a street-improvement assessment lien, or not by a non-state political unit). Does NOT say whether any action was in time. -/
-- "shall be two years from and after the date on which the assessment, or any bond secured thereby, or the last
-- installment of the assessment or bond, shall be due, or, as to existing rights of action not heretofore barred, one year
-- after the effective date hereof, whichever time is later."
-- Reading: the one-year alternative is only available for existing rights not barred; the last day is the anniversary.
def filingDeadline (c : Case) : Option Date :=
  if c.isStreetImprovementAssessmentLien && c.byNonStatepoliticalUnit then
    let twoYears := addYears c.lastDueDate 2
    if c.existingRightNotBarred then some (dateMax twoYears (addYears c.effectiveDate 1))
    else some twoYears
  else none

/-- Helper: the time to sue has expired as of `asOf` (the section applies and `asOf` is after the last day). -/
def timeExpired (c : Case) : Bool :=
  match filingDeadline c with
  | none => false
  | some d => dateLt d c.asOf

/-- Helper: an action was commenced on or before the deadline. -/
def actionInTime (c : Case) : Bool :=
  match filingDeadline c, c.actionCommencedOn with
  | some d, some a => dateLe a d
  | _, _ => false

/-- True when, as of `asOf`, the deadline has passed without a foreclosure action commenced on or before it and the lien was not otherwise removed, so under P02 the lien has ceased to exist and the assessment is conclusively presumed paid. False if the section does not apply, an action was commenced in time, the deadline has not passed, or the lien was otherwise removed. -/
-- "After that time, if the lien has not been otherwise removed, the lien ceases to exist and the assessment is
-- conclusively presumed to be paid."
def lienCeased (c : Case) : Bool :=
  timeExpired c && !actionInTime c && !c.lienOtherwiseRemoved

/-- True when, as of `asOf`, the time to sue has expired and the official received no written notice of a pending action, so the official must mark the assessment "Conclusively presumed paid" (P03). Does NOT cover liens otherwise removed. -/
-- "The official having charge of the records of the assessment shall mark it 'Conclusively presumed paid,' if, at the
-- expiration of the time within which such action might be brought he has received no written notice of the pendency of
-- the action."
def mustMarkPaid (c : Case) : Bool :=
  timeExpired c && !c.officialReceivedNoticeOfAction

-- Tests
def base : Case :=
  { lastDueDate := { year := 2000, month := 6, day := 15 }
    effectiveDate := { year := 1981, month := 1, day := 1 }
    asOf := { year := 2002, month := 6, day := 16 } }

#guard filingDeadline base == some { year := 2002, month := 6, day := 15 }
#guard filingDeadline { base with existingRightNotBarred := true, effectiveDate := { year := 2001, month := 1, day := 1 } } == some { year := 2002, month := 6, day := 15 }
#guard filingDeadline { base with existingRightNotBarred := true, lastDueDate := { year := 1980, month := 1, day := 1 }, effectiveDate := { year := 1981, month := 6, day := 1 } } == some { year := 1982, month := 6, day := 1 }
#guard filingDeadline { base with existingRightNotBarred := false, lastDueDate := { year := 1980, month := 1, day := 1 }, effectiveDate := { year := 1981, month := 6, day := 1 } } == some { year := 1982, month := 1, day := 1 }
#guard filingDeadline { base with isStreetImprovementAssessmentLien := false } == none
#guard filingDeadline { base with byNonStatepoliticalUnit := false } == none
#guard lienCeased { base with asOf := { year := 2002, month := 6, day := 15 } } == false
#guard lienCeased base == true
#guard lienCeased { base with actionCommencedOn := some { year := 2002, month := 6, day := 15 } } == false
#guard lienCeased { base with actionCommencedOn := some { year := 2002, month := 6, day := 16 } } == true
#guard lienCeased { base with lienOtherwiseRemoved := true } == false
#guard lienCeased { base with isStreetImprovementAssessmentLien := false } == false
#guard mustMarkPaid base == true
#guard mustMarkPaid { base with officialReceivedNoticeOfAction := true } == false
#guard mustMarkPaid { base with asOf := { year := 2002, month := 6, day := 15 } } == false
#guard mustMarkPaid { base with byNonStatepoliticalUnit := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- deadline two years after last due (P01): 2020-05-10 plus two years
#guard (filingDeadline {lastDueDate := {year := 2020, month := 5, day := 10}, effectiveDate := {year := 1982, month := 1, day := 1}, asOf := {year := 2021, month := 1, day := 1}} == some ({year := 2022, month := 5, day := 10} : Date))

-- existing right: two-year date later (P01): 1983-03-01 later than 1983-01-01
#guard (filingDeadline {lastDueDate := {year := 1981, month := 3, day := 1}, existingRightNotBarred := true, effectiveDate := {year := 1982, month := 1, day := 1}, asOf := {year := 1982, month := 1, day := 1}} == some ({year := 1983, month := 3, day := 1} : Date))

-- existing right: one year after effective later (P01): 1983-01-01 later than 1982-06-01
#guard (filingDeadline {lastDueDate := {year := 1980, month := 6, day := 1}, existingRightNotBarred := true, effectiveDate := {year := 1982, month := 1, day := 1}, asOf := {year := 1982, month := 1, day := 1}} == some ({year := 1983, month := 1, day := 1} : Date))

-- not existing right: effective date ignored (P01): only two-year rule
#guard (filingDeadline {lastDueDate := {year := 1980, month := 6, day := 1}, existingRightNotBarred := false, effectiveDate := {year := 1982, month := 1, day := 1}, asOf := {year := 1982, month := 1, day := 1}} == some ({year := 1982, month := 6, day := 1} : Date))

-- deadline: not street improvement lien (P01): section does not apply
#guard (filingDeadline {isStreetImprovementAssessmentLien := false, lastDueDate := {year := 2020, month := 5, day := 10}} == (none : Option Date))

-- deadline: state legislation (P01): only non-state political units
#guard (filingDeadline {byNonStatepoliticalUnit := false, lastDueDate := {year := 2020, month := 5, day := 10}} == (none : Option Date))

-- ceased: on deadline day (P02): time not yet passed
#guard (lienCeased {lastDueDate := {year := 2020, month := 5, day := 10}, asOf := {year := 2022, month := 5, day := 10}} == false)

-- ceased: day after deadline (P02): after that time lien ceases
#guard (lienCeased {lastDueDate := {year := 2020, month := 5, day := 10}, asOf := {year := 2022, month := 5, day := 11}} == true)

-- ceased: action on last day (P01 P02): action commenced in time
#guard (lienCeased {lastDueDate := {year := 2020, month := 5, day := 10}, asOf := {year := 2022, month := 6, day := 1}, actionCommencedOn := some {year := 2022, month := 5, day := 10}} == false)

-- ceased: action one day late (P01 P02): late action does not save lien
#guard (lienCeased {lastDueDate := {year := 2020, month := 5, day := 10}, asOf := {year := 2022, month := 6, day := 1}, actionCommencedOn := some {year := 2022, month := 5, day := 11}} == true)

-- ceased: otherwise removed (P02): if not otherwise removed
#guard (lienCeased {lastDueDate := {year := 2020, month := 5, day := 10}, asOf := {year := 2023, month := 1, day := 1}, lienOtherwiseRemoved := true} == false)

-- ceased: section not applicable (P01 P02): section does not apply
#guard (lienCeased {byNonStatepoliticalUnit := false, lastDueDate := {year := 2020, month := 5, day := 10}, asOf := {year := 2023, month := 1, day := 1}} == false)

-- ceased: existing right extends time (P01 P02): deadline 1983-01-01 not passed
#guard (lienCeased {lastDueDate := {year := 1980, month := 6, day := 1}, existingRightNotBarred := true, effectiveDate := {year := 1982, month := 1, day := 1}, asOf := {year := 1982, month := 7, day := 1}} == false)

-- ceased: same dates without existing right (P01 P02): deadline 1982-06-01 passed
#guard (lienCeased {lastDueDate := {year := 1980, month := 6, day := 1}, existingRightNotBarred := false, effectiveDate := {year := 1982, month := 1, day := 1}, asOf := {year := 1982, month := 7, day := 1}} == true)

-- mark: expired, no notice (P03): time expired, no notice
#guard (mustMarkPaid {lastDueDate := {year := 2020, month := 5, day := 10}, asOf := {year := 2022, month := 5, day := 11}} == true)

-- mark: expired, notice received (P03): notice received
#guard (mustMarkPaid {lastDueDate := {year := 2020, month := 5, day := 10}, asOf := {year := 2022, month := 5, day := 11}, officialReceivedNoticeOfAction := true} == false)

-- mark: on deadline day (P03): not yet expired
#guard (mustMarkPaid {lastDueDate := {year := 2020, month := 5, day := 10}, asOf := {year := 2022, month := 5, day := 10}} == false)

-- mark: action commenced but no notice (P03): P03 turns only on written notice to official
#guard (mustMarkPaid {lastDueDate := {year := 2020, month := 5, day := 10}, asOf := {year := 2022, month := 5, day := 11}, actionCommencedOn := some {year := 2021, month := 1, day := 1}} == true)

-- mark: section not applicable (P03): section does not apply
#guard (mustMarkPaid {isStreetImprovementAssessmentLien := false, lastDueDate := {year := 2020, month := 5, day := 10}, asOf := {year := 2023, month := 1, day := 1}} == false)

end CaliforniaLaw.CCP.S329
