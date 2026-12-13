/-!
# Code of Civil Procedure § 355

Status: **passed**

## The law

Stats. 1992, Ch. 178, Sec. 7 (SB 1496, 1991-92 session). In force from 1993-01-01.

**P01** If an action is commenced within the time prescribed therefor, and a judgment therein for the plaintiff be reversed on appeal other than on the merits, a new action may be commenced within one year after the reversal.
-/

/-!
## Choices made where the text is open

- Does "within one year after the reversal" allow a new action on the very day of the reversal? I allowed it (new date on or after the reversal date).
- Is the last day the same month and day one year later (I used this, inclusive)? For a reversal on Feb 29 I let the last day be Feb 28 of the next year; a court may read it as Mar 1.
- When is a reversal "on the merits" versus not? This is a court question; the header supplies it as one yes/no fact.
- "Reversed on appeal": the header gives only the reversal date, not the date the reversal became final (for example after a remittitur or a petition for review). I used the date given.
- New action commenced exactly on the one-year anniversary of the reversal: "within one year after" does not say whether the anniversary day counts.
- New action commenced on the same day as the reversal, or before the reversal date: "after the reversal" is unclear for these.
- Reversal on February 29 and the anniversary in a non-leap year.
-/

/-!
## Points a checker marked as unclear or missing

- 'within one year after the reversal' is read as inclusive of the anniversary date; a new action on the reversal date itself is allowed. Feb 29 reversal gives a last day of Feb 28 next year (effectively), a fair reading.
- the section does not say what 'reversal' date means (date of appellate decision vs. remittitur); the code takes a single reversalDate supplied as input.
-/

namespace CaliforniaLaw.CCP.S355

/-- Calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about an original action and a possible new action under CCP 355. -/
structure Case where
  /-- The original action was commenced within the time prescribed for it (P01). -/
  originalTimely : Bool := false
  /-- A judgment for the plaintiff was entered in the original action (P01). -/
  judgmentForPlaintiff : Bool := false
  /-- That judgment was reversed on appeal (P01). -/
  reversedOnAppeal : Bool := false
  /-- The reversal was on the merits (P01). -/
  reversalOnMerits : Bool := false
  /-- Date of the reversal (P01). -/
  reversalDate : Date := {}
  /-- Date the new action is commenced (P01). -/
  newActionDate : Date := {}
  deriving DecidableEq, Repr

-- Helpers (not part of the header).
/-- Sortable number for a date. -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- The same month and day one year later. A Feb 29 reversal gives Feb 29 of a non-leap year, which no
real date reaches, so the effective last day is Feb 28 (plainest reading, see questions). -/
def oneYearLater (d : Date) : Date := { d with year := d.year + 1 }

/-- True if a new action commenced on the new action date is allowed under this section: original timely, plaintiff's judgment reversed on appeal other than on the merits, and the new action commenced within one year after the reversal (P01). Does not cover other limitation rules. -/
/- P01: "If an action is commenced within the time prescribed therefor, and a judgment therein for the
   plaintiff be reversed on appeal other than on the merits, a new action may be commenced within one
   year after the reversal."
   "other than on the merits" attaches to the reversal. The new action date must not be before the
   reversal and not after its first anniversary (both ends inclusive). -/
def newActionAllowed (c : Case) : Bool :=
  c.originalTimely && c.judgmentForPlaintiff && c.reversedOnAppeal && !c.reversalOnMerits
    && Nat.ble (dateKey c.reversalDate) (dateKey c.newActionDate)
    && Nat.ble (dateKey c.newActionDate) (dateKey (oneYearLater c.reversalDate))

def okCase : Case :=
  { originalTimely := true, judgmentForPlaintiff := true, reversedOnAppeal := true,
    reversalOnMerits := false,
    reversalDate := { year := 2020, month := 3, day := 15 },
    newActionDate := { year := 2021, month := 3, day := 15 } }

#guard newActionAllowed okCase == true
#guard newActionAllowed { okCase with newActionDate := { year := 2021, month := 3, day := 16 } } == false
#guard newActionAllowed { okCase with newActionDate := { year := 2021, month := 3, day := 14 } } == true
#guard newActionAllowed { okCase with newActionDate := { year := 2020, month := 3, day := 15 } } == true
#guard newActionAllowed { okCase with newActionDate := { year := 2020, month := 3, day := 14 } } == false
#guard newActionAllowed { okCase with reversalOnMerits := true } == false
#guard newActionAllowed { okCase with originalTimely := false } == false
#guard newActionAllowed { okCase with reversedOnAppeal := false } == false
#guard newActionAllowed { okCase with judgmentForPlaintiff := false } == false
#guard newActionAllowed { okCase with reversalDate := { year := 2020, month := 12, day := 31 }, newActionDate := { year := 2021, month := 12, day := 31 } } == true
#guard newActionAllowed { okCase with reversalDate := { year := 2020, month := 12, day := 31 }, newActionDate := { year := 2022, month := 1, day := 1 } } == false
#guard newActionAllowed { okCase with reversalDate := { year := 2020, month := 2, day := 29 }, newActionDate := { year := 2021, month := 3, day := 1 } } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one day short of a year (P01): within one year after reversal
#guard (newActionAllowed {originalTimely := true, judgmentForPlaintiff := true, reversedOnAppeal := true, reversalOnMerits := false, reversalDate := ⟨2020, 3, 15⟩, newActionDate := ⟨2021, 3, 14⟩} == true)

-- one day over a year (P01): more than one year after reversal
#guard (newActionAllowed {originalTimely := true, judgmentForPlaintiff := true, reversedOnAppeal := true, reversalOnMerits := false, reversalDate := ⟨2020, 3, 15⟩, newActionDate := ⟨2021, 3, 16⟩} == false)

-- six months after (P01): well within one year
#guard (newActionAllowed {originalTimely := true, judgmentForPlaintiff := true, reversedOnAppeal := true, reversalOnMerits := false, reversalDate := ⟨2020, 3, 15⟩, newActionDate := ⟨2020, 9, 1⟩} == true)

-- nearly two years after (P01): beyond one year
#guard (newActionAllowed {originalTimely := true, judgmentForPlaintiff := true, reversedOnAppeal := true, reversalOnMerits := false, reversalDate := ⟨2020, 3, 15⟩, newActionDate := ⟨2022, 1, 1⟩} == false)

-- original untimely (P01): original action must be commenced within prescribed time
#guard (newActionAllowed {originalTimely := false, judgmentForPlaintiff := true, reversedOnAppeal := true, reversalOnMerits := false, reversalDate := ⟨2020, 3, 15⟩, newActionDate := ⟨2020, 9, 1⟩} == false)

-- judgment not for plaintiff (P01): requires a judgment for the plaintiff
#guard (newActionAllowed {originalTimely := true, judgmentForPlaintiff := false, reversedOnAppeal := true, reversalOnMerits := false, reversalDate := ⟨2020, 3, 15⟩, newActionDate := ⟨2020, 9, 1⟩} == false)

-- not reversed on appeal (P01): requires reversal on appeal
#guard (newActionAllowed {originalTimely := true, judgmentForPlaintiff := true, reversedOnAppeal := false, reversalOnMerits := false, reversalDate := ⟨2020, 3, 15⟩, newActionDate := ⟨2020, 9, 1⟩} == false)

-- reversed on merits (P01): reversal must be other than on the merits
#guard (newActionAllowed {originalTimely := true, judgmentForPlaintiff := true, reversedOnAppeal := true, reversalOnMerits := true, reversalDate := ⟨2020, 3, 15⟩, newActionDate := ⟨2020, 9, 1⟩} == false)

-- on merits and late (P01): two failures
#guard (newActionAllowed {originalTimely := true, judgmentForPlaintiff := true, reversedOnAppeal := true, reversalOnMerits := true, reversalDate := ⟨2020, 3, 15⟩, newActionDate := ⟨2022, 3, 15⟩} == false)

-- year end day short (P01): within one year across year boundary
#guard (newActionAllowed {originalTimely := true, judgmentForPlaintiff := true, reversedOnAppeal := true, reversalOnMerits := false, reversalDate := ⟨2020, 12, 31⟩, newActionDate := ⟨2021, 12, 30⟩} == true)

-- year end day over (P01): beyond one year
#guard (newActionAllowed {originalTimely := true, judgmentForPlaintiff := true, reversedOnAppeal := true, reversalOnMerits := false, reversalDate := ⟨2020, 12, 31⟩, newActionDate := ⟨2022, 1, 1⟩} == false)

-- month end day short (P01): within one year
#guard (newActionAllowed {originalTimely := true, judgmentForPlaintiff := true, reversedOnAppeal := true, reversalOnMerits := false, reversalDate := ⟨2020, 1, 31⟩, newActionDate := ⟨2021, 1, 30⟩} == true)

-- month end day over (P01): beyond one year
#guard (newActionAllowed {originalTimely := true, judgmentForPlaintiff := true, reversedOnAppeal := true, reversalOnMerits := false, reversalDate := ⟨2020, 1, 31⟩, newActionDate := ⟨2021, 2, 1⟩} == false)

-- next month (P01): one month after reversal
#guard (newActionAllowed {originalTimely := true, judgmentForPlaintiff := true, reversedOnAppeal := true, reversalOnMerits := false, reversalDate := ⟨2020, 3, 15⟩, newActionDate := ⟨2020, 4, 15⟩} == true)

-- nothing (P01): no conditions met
#guard (newActionAllowed {} == false)

end CaliforniaLaw.CCP.S355
