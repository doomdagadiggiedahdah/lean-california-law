/-!
# Civil Code § 1917.615

Status: **passed**

## The law

Stats. 2010, Ch. 697, Sec. 12 (SB 189, 2009-10 session). In force from 2012-07-01.

**P01** The lien of a shared appreciation loan for seniors, including the total loan obligation, shall attach from the time of the recordation of the deed of trust securing the loan, and the lien, including the lien of the total loan obligation accrued or to be accrued, shall have priority over any other lien or encumbrance affecting the property secured by the shared appreciation instrument and
recorded after the time of recordation of the shared appreciation instrument.

**P02** However, nothing in this section or Section 1917.614 shall preclude a junior lien or encumbrance subordinate to the total loan obligation of the shared appreciation loan for seniors.

**P03** In no case may a junior lien achieve priority over the lien securing the total loan obligation of the shared appreciation loan, provided that nothing in this section shall be construed to supersede Section 8450.
-/

/-!
## Choices made where the text is open

- Same-day recordation: the text says "time" of recordation but the header only has dates. I treat the same day as not decided here, as the header says.
- A junior lien subordinate to the loan: I give the loan priority only if the competing lien was recorded later; being subordinate does not by itself decide anything. A competing lien recorded earlier but subordinate by agreement is not decided here.
- Section 8450 liens are not decided here; the text of Section 8450 is not provided.
- Section 1917.614 is referred to but not provided.
- A competing lien that is a subordinate junior lien (P02/P03 "in no case may a junior lien achieve priority") but was recorded before or on the same day as the loan deed: P03 suggests the loan still ranks first, while P01 and the header limit priority to liens recorded after.
- A Section 8450 lien that is also flagged as a subordinate junior lien.
-/

/-!
## Points a checker marked as unclear or missing

- Section 8450 liens are left undecided here, which fits the proviso that this section does not supersede Section 8450.
- recordation is modeled by date only. P01 speaks of 'the time of recordation', so a competing lien recorded later on the same day cannot be distinguished and is returned as notDecidedHere.
-/

namespace CaliforniaLaw.CIV.S1917_615

/-- A calendar date. -/
structure Date where
  year : Nat := 0
  month : Nat := 0
  day : Nat := 0
  deriving DecidableEq, Repr

/-- Result of a priority question. -/
inductive Priority where
  /-- The shared appreciation loan's lien has priority (P01, P03). -/
  | loanLienFirst
  /-- This section does not give the loan priority; the other lien may rank first. -/
  | notDecidedHere
  deriving DecidableEq, Repr

/-- Facts about one shared appreciation loan for seniors and one competing lien. Money in cents. -/
structure Case where
  /-- True if the loan is a shared appreciation loan for seniors (P01). -/
  isSharedAppreciationLoanForSeniors : Bool := false
  /-- Date the deed of trust securing the loan was recorded (P01). -/
  loanDeedRecordedOn : Date := {}
  /-- Date the competing lien or encumbrance was recorded (P01). -/
  competingRecordedOn : Date := {}
  /-- True if the competing lien is one governed by Section 8450 (P03). One yes/no left to that section. -/
  competingLienIsSection8450 : Bool := false
  /-- True if the competing lien is a junior lien or encumbrance subordinate to the total loan obligation (P02). -/
  competingIsSubordinateJunior : Bool := false
  /-- Cents of the loan obligation already accrued (P01). -/
  accruedObligationCents : Nat := 0
  /-- Cents of the loan obligation still to be accrued (P01). -/
  toBeAccruedObligationCents : Nat := 0
  deriving DecidableEq, Repr

/- Helper: strictly earlier date. -/
def dateLt (a b : Date) : Bool :=
  decide (a.year < b.year)
    || (a.year == b.year && (decide (a.month < b.month) || (a.month == b.month && decide (a.day < b.day))))

/-- Whether the loan lien ranks ahead of the competing lien under this section. A competing lien recorded before, or on the same day as, the loan deed is not decided here. Section 8450 liens are not decided here. -/
/- P01: "the lien ... shall have priority over any other lien or encumbrance affecting the property ... and recorded after the time of recordation of the shared appreciation instrument."
   P03: "In no case may a junior lien achieve priority over the lien securing the total loan obligation ..., provided that nothing in this section shall be construed to supersede Section 8450."
   P02/P03: a competing lien that is a junior lien subordinate to the total loan obligation can in no case have priority, whatever its recording date, so the loan ranks first.
   Reading: same-day recording is not "after", so not decided here (only dates are available, not times). -/
def priorityOverCompeting (c : Case) : Priority :=
  if c.isSharedAppreciationLoanForSeniors && !c.competingLienIsSection8450
      && (dateLt c.loanDeedRecordedOn c.competingRecordedOn || c.competingIsSubordinateJunior) then
    Priority.loanLienFirst
  else Priority.notDecidedHere

/-- Cents of total loan obligation (accrued plus to be accrued) secured by the lien from recordation (P01). 0 if not a shared appreciation loan for seniors. -/
/- P01: "The lien of a shared appreciation loan for seniors, including the total loan obligation, shall attach from the time of the recordation ... including the lien of the total loan obligation accrued or to be accrued". -/
def securedObligationCents (c : Case) : Nat :=
  if c.isSharedAppreciationLoanForSeniors then
    c.accruedObligationCents + c.toBeAccruedObligationCents
  else 0

#guard priorityOverCompeting { isSharedAppreciationLoanForSeniors := true, loanDeedRecordedOn := { year := 2020, month := 1, day := 1 }, competingRecordedOn := { year := 2020, month := 1, day := 2 } } = Priority.loanLienFirst
#guard priorityOverCompeting { isSharedAppreciationLoanForSeniors := true, loanDeedRecordedOn := { year := 2020, month := 1, day := 1 }, competingRecordedOn := { year := 2020, month := 1, day := 1 } } = Priority.notDecidedHere
#guard priorityOverCompeting { isSharedAppreciationLoanForSeniors := true, loanDeedRecordedOn := { year := 2020, month := 1, day := 2 }, competingRecordedOn := { year := 2020, month := 1, day := 1 } } = Priority.notDecidedHere
#guard priorityOverCompeting { isSharedAppreciationLoanForSeniors := true, loanDeedRecordedOn := { year := 2020, month := 1, day := 31 }, competingRecordedOn := { year := 2020, month := 2, day := 1 } } = Priority.loanLienFirst
#guard priorityOverCompeting { isSharedAppreciationLoanForSeniors := true, loanDeedRecordedOn := { year := 2020, month := 12, day := 31 }, competingRecordedOn := { year := 2021, month := 1, day := 1 } } = Priority.loanLienFirst
#guard priorityOverCompeting { isSharedAppreciationLoanForSeniors := false, loanDeedRecordedOn := { year := 2020, month := 1, day := 1 }, competingRecordedOn := { year := 2021, month := 1, day := 1 } } = Priority.notDecidedHere
#guard priorityOverCompeting { isSharedAppreciationLoanForSeniors := true, competingLienIsSection8450 := true, loanDeedRecordedOn := { year := 2020, month := 1, day := 1 }, competingRecordedOn := { year := 2021, month := 1, day := 1 } } = Priority.notDecidedHere
#guard priorityOverCompeting { isSharedAppreciationLoanForSeniors := true, loanDeedRecordedOn := { year := 2020, month := 5, day := 10 }, competingRecordedOn := { year := 2020, month := 5, day := 9 }, competingIsSubordinateJunior := true } = Priority.loanLienFirst
#guard priorityOverCompeting { isSharedAppreciationLoanForSeniors := true, loanDeedRecordedOn := { year := 2020, month := 5, day := 10 }, competingRecordedOn := { year := 2020, month := 5, day := 9 } } = Priority.notDecidedHere
#guard securedObligationCents { isSharedAppreciationLoanForSeniors := true, accruedObligationCents := 1000, toBeAccruedObligationCents := 500 } = 1500
#guard securedObligationCents { isSharedAppreciationLoanForSeniors := true } = 0
#guard securedObligationCents { isSharedAppreciationLoanForSeniors := false, accruedObligationCents := 1000, toBeAccruedObligationCents := 500 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- competing recorded one day after (P01): recorded after the shared appreciation instrument
#guard (priorityOverCompeting {isSharedAppreciationLoanForSeniors := true, loanDeedRecordedOn := ⟨2020, 5, 10⟩, competingRecordedOn := ⟨2020, 5, 11⟩} == Priority.loanLienFirst)

-- competing recorded same day (P01): same day not decided here per header
#guard (priorityOverCompeting {isSharedAppreciationLoanForSeniors := true, loanDeedRecordedOn := ⟨2020, 5, 10⟩, competingRecordedOn := ⟨2020, 5, 10⟩} == Priority.notDecidedHere)

-- competing recorded one day before (P01): priority only over liens recorded after
#guard (priorityOverCompeting {isSharedAppreciationLoanForSeniors := true, loanDeedRecordedOn := ⟨2020, 5, 10⟩, competingRecordedOn := ⟨2020, 5, 9⟩} == Priority.notDecidedHere)

-- competing recorded next year, earlier month (P01): later date
#guard (priorityOverCompeting {isSharedAppreciationLoanForSeniors := true, loanDeedRecordedOn := ⟨2020, 5, 10⟩, competingRecordedOn := ⟨2021, 1, 1⟩} == Priority.loanLienFirst)

-- competing recorded previous year, later month (P01): earlier date
#guard (priorityOverCompeting {isSharedAppreciationLoanForSeniors := true, loanDeedRecordedOn := ⟨2020, 5, 10⟩, competingRecordedOn := ⟨2019, 12, 31⟩} == Priority.notDecidedHere)

-- competing recorded next month, earlier day (P01): later date
#guard (priorityOverCompeting {isSharedAppreciationLoanForSeniors := true, loanDeedRecordedOn := ⟨2020, 5, 10⟩, competingRecordedOn := ⟨2020, 6, 1⟩} == Priority.loanLienFirst)

-- not a shared appreciation loan for seniors (P01): section applies only to such loans
#guard (priorityOverCompeting {isSharedAppreciationLoanForSeniors := false, loanDeedRecordedOn := ⟨2020, 5, 10⟩, competingRecordedOn := ⟨2020, 6, 1⟩} == Priority.notDecidedHere)

-- Section 8450 lien recorded after (P03): section does not supersede Section 8450
#guard (priorityOverCompeting {isSharedAppreciationLoanForSeniors := true, loanDeedRecordedOn := ⟨2020, 5, 10⟩, competingRecordedOn := ⟨2020, 6, 1⟩, competingLienIsSection8450 := true} == Priority.notDecidedHere)

-- subordinate junior recorded after (P02 P03): junior lien allowed but cannot achieve priority
#guard (priorityOverCompeting {isSharedAppreciationLoanForSeniors := true, loanDeedRecordedOn := ⟨2020, 5, 10⟩, competingRecordedOn := ⟨2020, 6, 1⟩, competingIsSubordinateJunior := true} == Priority.loanLienFirst)

-- secured obligation accrued plus to be accrued (P01): total loan obligation accrued or to be accrued
#guard (securedObligationCents {isSharedAppreciationLoanForSeniors := true, accruedObligationCents := 100000, toBeAccruedObligationCents := 50000} == 150000)

-- only accrued (P01): total
#guard (securedObligationCents {isSharedAppreciationLoanForSeniors := true, accruedObligationCents := 12345, toBeAccruedObligationCents := 0} == 12345)

-- only to be accrued (P01): lien includes obligation to be accrued
#guard (securedObligationCents {isSharedAppreciationLoanForSeniors := true, accruedObligationCents := 0, toBeAccruedObligationCents := 98765} == 98765)

-- not such a loan (P01): header: 0 if not a shared appreciation loan for seniors
#guard (securedObligationCents {isSharedAppreciationLoanForSeniors := false, accruedObligationCents := 100000, toBeAccruedObligationCents := 50000} == 0)

-- audit 1 case 0 (whole section): On recording date alone, P01 does not give the loan priority over a lien recorded the day before. But the competing lien here is stipulated to be a junior lien subordinate to the total loan obligation. P03 says "in no case" may such a lien gain priority, so the loan lien ranks first. Section 8450 is not involved.
#guard (priorityOverCompeting { isSharedAppreciationLoanForSeniors := true, loanDeedRecordedOn := { year := 2020, month := 5, day := 10 }, competingRecordedOn := { year := 2020, month := 5, day := 9 }, competingIsSubordinateJunior := true } == Priority.loanLienFirst)

end CaliforniaLaw.CIV.S1917_615
