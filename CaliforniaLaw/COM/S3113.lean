/-!
# Commercial Code § 3113

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) An instrument may be antedated or postdated.

**P02** The date stated determines the time of payment if the instrument is payable at a fixed period after date.

**P03** Except as provided in subdivision (c) of Section 4401, an instrument payable on demand is not payable before the date of the instrument.

**P04** (b) If an instrument is undated, its date is the date of its issue or, in the case of an unissued instrument, the date it first comes into possession of a holder.
-/

/-!
## Choices made where the text is open

- P03 (demand instrument not payable before its date, except Section 4401(c)): the header has a field section4401cApplies but no signature uses it. A function for this may be missing from the header; I did not add one.
- P02 "fixed period after date": due day is date plus period days, not counting the date itself. Month or year periods are not modelled (the header gives days only).
- P02 for an undated instrument: the (b) date is used as the date for counting.
- Whether "date of its issue" can differ from the day first held is left to the header facts.
-/

/-!
## Points a checker marked as unclear or missing

- The P03 rule (a demand instrument is not payable before its date, except under Section 4401(c)) is not modelled. section4401cApplies is never used, so the code cannot say whether a demand instrument is payable on a given day.
- The period is in days only. 'Fixed period after date' stated in months or years cannot be expressed.
-/

namespace CaliforniaLaw.COM.S3113

/-- A calendar day counted as a whole-day number on one common calendar (all days in a case use the same numbering). -/
abbrev DayNo := Nat

/-- When an instrument is payable (P02, P03). -/
inductive PayableKind where
  /-- Payable on demand (P03). -/
  | onDemand
  /-- Payable at a fixed period after its date (P02). -/
  | fixedPeriodAfterDate
  /-- Payable some other way (e.g. fixed calendar date); the section says nothing special. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one instrument. -/
structure Case where
  /-- The date stated on the instrument, if any (P01, P04). `none` means undated. This may be antedated or postdated; it is still the stated date. -/
  statedDate : Option DayNo := none
  /-- Whether the instrument has been issued (P04). -/
  issued : Bool := true
  /-- Day the instrument was issued (P04). Only meaningful if `issued`. -/
  issueDate : DayNo := 0
  /-- Day the instrument first came into the possession of a holder (P04). Used for an unissued instrument. -/
  firstHolderPossessionDate : DayNo := 0
  /-- How the instrument is payable (P02, P03). -/
  payableKind : PayableKind := PayableKind.other
  /-- For `fixedPeriodAfterDate`: the period after date, in days (P02). -/
  periodDays : Nat := 0
  /-- Whether the exception in Section 4401(c) applies (P03). A court/other-section question; one yes/no. -/
  section4401cApplies : Bool := false
  deriving DecidableEq, Repr

/-- The date of the instrument as a day number (P01, P04): the stated date if dated; if undated, the issue date when issued, otherwise the day it first came into a holder's possession. Does NOT cover payment timing. -/
-- "An instrument may be antedated or postdated." (the stated date is the date, even if not the real day)
-- "If an instrument is undated, its date is the date of its issue or, in the case of an unissued instrument, the date it first comes into possession of a holder."
def instrumentDate (c : Case) : Nat :=
  match c.statedDate with
  | some d => d
  | none => if c.issued then c.issueDate else c.firstHolderPossessionDate

/-- For an instrument payable at a fixed period after date: the day number on which that period ends, counted in days from the instrument's date (P02); `none` if the instrument is not so payable. Does NOT cover demand instruments or the Section 4401(c) exception. -/
-- "The date stated determines the time of payment if the instrument is payable at a fixed period after date."
-- Reading: due day = instrument date + period days (an undated instrument uses its (b) date).
def fixedPeriodDueDay (c : Case) : Option Nat :=
  match c.payableKind with
  | PayableKind.fixedPeriodAfterDate => some (instrumentDate c + c.periodDays)
  | _ => none

#guard instrumentDate { statedDate := some 100, issueDate := 50 } = 100
#guard instrumentDate { statedDate := some 10, issueDate := 50 } = 10
#guard instrumentDate { statedDate := some 100, issueDate := 50 } = 100
#guard instrumentDate { statedDate := none, issued := true, issueDate := 50, firstHolderPossessionDate := 70 } = 50
#guard instrumentDate { statedDate := none, issued := false, issueDate := 50, firstHolderPossessionDate := 70 } = 70
#guard instrumentDate { statedDate := some 0, issueDate := 50 } = 0
#guard fixedPeriodDueDay { statedDate := some 100, payableKind := PayableKind.fixedPeriodAfterDate, periodDays := 30, issueDate := 50 } = some 130
#guard fixedPeriodDueDay { statedDate := some 100, payableKind := PayableKind.fixedPeriodAfterDate, periodDays := 0 } = some 100
#guard fixedPeriodDueDay { statedDate := none, issueDate := 50, payableKind := PayableKind.fixedPeriodAfterDate, periodDays := 30 } = some 80
#guard fixedPeriodDueDay { statedDate := none, issued := false, firstHolderPossessionDate := 70, payableKind := PayableKind.fixedPeriodAfterDate, periodDays := 5 } = some 75
#guard fixedPeriodDueDay { statedDate := some 100, payableKind := PayableKind.onDemand, periodDays := 30 } = none
#guard fixedPeriodDueDay { statedDate := some 100, payableKind := PayableKind.other, periodDays := 30 } = none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- postdated stated date (P01): may be postdated; stated date controls
#guard (instrumentDate {statedDate := some 100, issueDate := 50} == 100)

-- antedated stated date (P01): may be antedated
#guard (instrumentDate {statedDate := some 100, issueDate := 200} == 100)

-- undated issued (P04): date of issue
#guard (instrumentDate {statedDate := none, issued := true, issueDate := 150, firstHolderPossessionDate := 170} == 150)

-- undated unissued (P04): first comes into holder possession
#guard (instrumentDate {statedDate := none, issued := false, issueDate := 150, firstHolderPossessionDate := 170} == 170)

-- dated unissued (P01 P04): (b) only for undated
#guard (instrumentDate {statedDate := some 90, issued := false, firstHolderPossessionDate := 170} == 90)

-- fixed period 30 (P02): 100+30
#guard (fixedPeriodDueDay {statedDate := some 100, payableKind := PayableKind.fixedPeriodAfterDate, periodDays := 30} == some 130)

-- fixed period postdated (P01 P02): stated date determines time
#guard (fixedPeriodDueDay {statedDate := some 100, issueDate := 50, payableKind := PayableKind.fixedPeriodAfterDate, periodDays := 30} == some 130)

-- fixed period antedated (P01 P02): stated date determines time
#guard (fixedPeriodDueDay {statedDate := some 100, issueDate := 120, payableKind := PayableKind.fixedPeriodAfterDate, periodDays := 30} == some 130)

-- fixed period zero days (P02): 100+0
#guard (fixedPeriodDueDay {statedDate := some 100, payableKind := PayableKind.fixedPeriodAfterDate, periodDays := 0} == some 100)

-- fixed period undated issued (P02 P04): date is issue date; 200+10
#guard (fixedPeriodDueDay {statedDate := none, issued := true, issueDate := 200, payableKind := PayableKind.fixedPeriodAfterDate, periodDays := 10} == some 210)

-- fixed period undated unissued (P02 P04): date is first possession; 300+5
#guard (fixedPeriodDueDay {statedDate := none, issued := false, issueDate := 200, firstHolderPossessionDate := 300, payableKind := PayableKind.fixedPeriodAfterDate, periodDays := 5} == some 305)

-- on demand (P02 P03): not fixed period
#guard (fixedPeriodDueDay {statedDate := some 100, payableKind := PayableKind.onDemand, periodDays := 30} == (none : Option Nat))

-- other kind (P02): not fixed period
#guard (fixedPeriodDueDay {statedDate := some 100, payableKind := PayableKind.other, periodDays := 30} == (none : Option Nat))

end CaliforniaLaw.COM.S3113
