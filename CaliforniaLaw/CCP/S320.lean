/-!
# Code of Civil Procedure § 320

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** No entry upon real estate is deemed sufficient or valid as a claim, unless an action be commenced thereupon within one year after making such entry, and within five years from the time when the right to make it descended or accrued.
-/

/-!
## Choices made where the text is open

- Does "within one year after" require the action to be on or after the entry date? I only check the upper limits.
- Is the last day counted as the same calendar date one/five years later (e.g. entry 2000-03-01, last day 2001-03-01)? I assumed yes; Feb 29 entries are not handled.
- Action commenced exactly on the one-year anniversary of the entry, or exactly five years to the day after the right accrued: "within one year after" / "within five years from" does not say whether the anniversary day itself counts.
- Action commenced on the same day as, or before, the entry: unclear whether that is "within one year after making such entry".
- Dates involving February 29 (anniversary falling on a non-existent day).
-/

/-!
## Points a checker marked as unclear or missing

- The code checks only the upper limits. An action dated before the entry or before accrual would be accepted. P01 implies the action is 'upon' an already-made entry, so the facts would not normally show this.
- For an entry or accrual on Feb 29, addYears gives a non-existent Feb 29 in the target year. The effect is that a Feb 28 filing is valid and a Mar 1 filing is not. That is a defensible way to count.
-/

namespace CaliforniaLaw.CCP.S320

/-- A calendar date. -/
structure Date where
  year : Nat := 0
  month : Nat := 1
  day : Nat := 1
  deriving DecidableEq, Repr

structure Case where
  /-- Date the entry upon the real estate was made (P01). -/
  entryDate : Date := {}
  /-- Date the right to make the entry descended or accrued (P01). -/
  rightAccruedDate : Date := {}
  /-- Date an action was commenced upon the entry; `none` if no action was commenced (P01). -/
  actionCommencedDate : Option Date := none
  deriving DecidableEq, Repr

/-- a is on or before b. -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year) ||
    (decide (a.year = b.year) &&
      (decide (a.month < b.month) || (decide (a.month = b.month) && decide (a.day ≤ b.day))))

/-- Same month and day, n years later (Feb 29 not specially handled). -/
def addYears (d : Date) (n : Nat) : Date := { d with year := d.year + n }

/-- True if the entry is sufficient and valid as a claim: an action was commenced within one year after the entry AND within five years from the time the right accrued (P01). Does not cover whether the claim succeeds. -/
-- "No entry upon real estate is deemed sufficient or valid as a claim, unless an action be
-- commenced thereupon within one year after making such entry, and within five years from
-- the time when the right to make it descended or accrued."
-- Both time limits must be met ("and"). Only upper limits are checked (plainest reading).
def entryValidAsClaim (c : Case) : Bool :=
  match c.actionCommencedDate with
  | none => false
  | some a => dateLe a (addYears c.entryDate 1) && dateLe a (addYears c.rightAccruedDate 5)

def d (y m dd : Nat) : Date := { year := y, month := m, day := dd }

#guard entryValidAsClaim { entryDate := d 2000 3 1, rightAccruedDate := d 2000 3 1, actionCommencedDate := some (d 2001 3 1) : Case } = true
#guard entryValidAsClaim { entryDate := d 2000 3 1, rightAccruedDate := d 2000 3 1, actionCommencedDate := some (d 2001 3 2) : Case } = false
#guard entryValidAsClaim { entryDate := d 2000 3 1, rightAccruedDate := d 2000 3 1, actionCommencedDate := some (d 2001 2 28) : Case } = true
#guard entryValidAsClaim { entryDate := d 2000 3 1, rightAccruedDate := d 2000 3 1, actionCommencedDate := none : Case } = false
#guard entryValidAsClaim { entryDate := d 2000 1 1, rightAccruedDate := d 1996 1 1, actionCommencedDate := some (d 2000 6 1) : Case } = true
#guard entryValidAsClaim { entryDate := d 2000 1 1, rightAccruedDate := d 1995 1 1, actionCommencedDate := some (d 2000 1 1) : Case } = true
#guard entryValidAsClaim { entryDate := d 2000 1 1, rightAccruedDate := d 1995 1 1, actionCommencedDate := some (d 2000 1 2) : Case } = false
#guard entryValidAsClaim { entryDate := d 2000 1 1, rightAccruedDate := d 1995 1 1, actionCommencedDate := some (d 2000 6 1) : Case } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- action well within both limits (P01): one month after entry, six months after accrual
#guard (entryValidAsClaim {entryDate := ⟨2020, 6, 1⟩, rightAccruedDate := ⟨2020, 1, 1⟩, actionCommencedDate := some ⟨2020, 7, 1⟩} == true)

-- no action commenced (P01): entry is not valid unless an action is commenced
#guard (entryValidAsClaim {entryDate := ⟨2020, 6, 1⟩, rightAccruedDate := ⟨2020, 1, 1⟩, actionCommencedDate := (none : Option Date)} == false)

-- one day before one-year anniversary of entry (P01): within one year after entry and within five years of accrual
#guard (entryValidAsClaim {entryDate := ⟨2020, 3, 10⟩, rightAccruedDate := ⟨2018, 1, 1⟩, actionCommencedDate := some ⟨2021, 3, 9⟩} == true)

-- one day after one-year anniversary of entry (P01): more than one year after entry
#guard (entryValidAsClaim {entryDate := ⟨2020, 3, 10⟩, rightAccruedDate := ⟨2018, 1, 1⟩, actionCommencedDate := some ⟨2021, 3, 11⟩} == false)

-- weeks after one-year anniversary of entry (P01): more than one year after entry
#guard (entryValidAsClaim {entryDate := ⟨2020, 3, 10⟩, rightAccruedDate := ⟨2018, 1, 1⟩, actionCommencedDate := some ⟨2021, 4, 1⟩} == false)

-- year-end entry, action day before anniversary (P01): within one year of entry, within five years of accrual
#guard (entryValidAsClaim {entryDate := ⟨2020, 12, 31⟩, rightAccruedDate := ⟨2020, 12, 1⟩, actionCommencedDate := some ⟨2021, 12, 30⟩} == true)

-- year-end entry, action day after anniversary (P01): anniversary is 2021-12-31; 2022-01-01 is past one year
#guard (entryValidAsClaim {entryDate := ⟨2020, 12, 31⟩, rightAccruedDate := ⟨2020, 12, 1⟩, actionCommencedDate := some ⟨2022, 1, 1⟩} == false)

-- day before five years from accrual (P01): five years from 2016-03-01 is 2021-03-01; action before that and within one year of entry
#guard (entryValidAsClaim {entryDate := ⟨2021, 1, 1⟩, rightAccruedDate := ⟨2016, 3, 1⟩, actionCommencedDate := some ⟨2021, 2, 28⟩} == true)

-- day after five years from accrual (P01): within one year of entry but more than five years from accrual
#guard (entryValidAsClaim {entryDate := ⟨2021, 1, 1⟩, rightAccruedDate := ⟨2016, 3, 1⟩, actionCommencedDate := some ⟨2021, 3, 2⟩} == false)

-- year-end accrual, action day before five years (P01): five years from 2015-12-31 is 2020-12-31
#guard (entryValidAsClaim {entryDate := ⟨2020, 6, 1⟩, rightAccruedDate := ⟨2015, 12, 31⟩, actionCommencedDate := some ⟨2020, 12, 30⟩} == true)

-- year-end accrual, action day after five years (P01): more than five years from accrual though within a year of entry
#guard (entryValidAsClaim {entryDate := ⟨2020, 6, 1⟩, rightAccruedDate := ⟨2015, 12, 31⟩, actionCommencedDate := some ⟨2021, 1, 1⟩} == false)

-- both limits exceeded (P01): over one year after entry and over five years after accrual
#guard (entryValidAsClaim {entryDate := ⟨2010, 1, 1⟩, rightAccruedDate := ⟨2005, 1, 1⟩, actionCommencedDate := some ⟨2012, 6, 1⟩} == false)

-- over one year after entry, within five years of accrual (P01): both limits must be met; one-year limit fails
#guard (entryValidAsClaim {entryDate := ⟨2015, 1, 1⟩, rightAccruedDate := ⟨2014, 1, 1⟩, actionCommencedDate := some ⟨2016, 6, 1⟩} == false)

end CaliforniaLaw.CCP.S320
