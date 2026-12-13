/-!
# Labor Code § 1156.5

Status: **passed**

## The law

Stats. 2023, Ch. 7, Sec. 10 (AB 113, 2023-24 session). In force from 2023-05-15.

**P01** (a) The board shall not direct an election or conduct a review of any majority support petition in any bargaining unit where a valid election has been held or majority support petition has been reviewed by the board in the immediately preceding 12-month period.

**P02** (b) This section shall remain in effect only until January 1,
2028, and as of that date is repealed.
-/

/-!
## Choices made where the text is open

- P01: does a prior election or review exactly one year before the request still fall in the "immediately preceding 12-month period"? I said yes (barred on the one-year anniversary, free the day after).
- P01: the "valid" requirement is read as applying only to the election, not to the petition review. Confirm.
- P01: a prior event dated after the request date is ignored (not "preceding").
- P02: the section is repealed "as of" 2028-01-01. I treated 2028-01-01 itself as not barred.
- P01: the header has no flag for whether a prior petition review was valid or for which unit; I assumed the dates already refer to this bargaining unit.
- Election or review exactly 12 months earlier to the calendar day (e.g. 2024-03-15 vs 2025-03-15): whether that date falls within the "immediately preceding 12-month period".
- Election or review on the same day as the request: whether it counts as "preceding".
- Requests before the section took effect (2023-05-15).
-/

/-!
## Points a checker marked as unclear or missing

- the code counts a request exactly one year after the prior event as still inside 'the immediately preceding 12-month period'.
- the header says the section is in force from 2023-05-15. The code applies the bar to requests before that date too. The section text itself sets only the 2028-01-01 end date (P02), which the code handles: no bar from that date on.
- the Case records only the most recent election and whether it was valid. Suppose the most recent election in the past 12 months was invalid, but an earlier election in the same 12 months was valid. P01 bars the board, but these facts cannot express the earlier election, so the code says not barred.
-/

namespace CaliforniaLaw.LAB.S1156_5

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2024. -/
  year : Nat := 2024
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a request that the board direct an election or review a majority support petition in one bargaining unit (LAB 1156.5). -/
structure Case where
  /-- Date on which the board would direct the election or conduct the petition review (P01). -/
  requestDate : Date := {}
  /-- Date of the most recent election held in this bargaining unit, if any (P01). -/
  priorElectionDate : Option Date := none
  /-- True if that prior election was a valid election (P01). -/
  priorElectionValid : Bool := true
  /-- Date the board last reviewed a majority support petition in this bargaining unit, if any (P01). -/
  priorPetitionReviewDate : Option Date := none
  deriving DecidableEq, Repr

/-- Helper: a is on or before b. -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year)
  || (a.year == b.year && (decide (a.month < b.month) || (a.month == b.month && decide (a.day ≤ b.day))))

/-- Helper: the date one year after d (same month and day). -/
def plusYear (d : Date) : Date := { d with year := d.year + 1 }

/-- "in the immediately preceding 12-month period": the prior date is not after the request and the request is no later than one year after it.
Reading chosen: exactly one year later still counts as inside the period (see questions). -/
def withinYear (prior req : Date) : Bool :=
  dateLe prior req && dateLe req (plusYear prior)

/-- "(a) The board shall not direct an election or conduct a review of any majority support petition in any bargaining unit where a valid election has been held or majority support petition has been reviewed by the board in the immediately preceding 12-month period."
"(b) This section shall remain in effect only until January 1, 2028, and as of that date is repealed." So no bar from 2028-01-01. -/
def boardBarred (c : Case) : Bool :=
  if dateLe { year := 2028, month := 1, day := 1 } c.requestDate then false
  else
    (c.priorElectionValid &&
      (match c.priorElectionDate with
       | some d => withinYear d c.requestDate
       | none => false))
    || (match c.priorPetitionReviewDate with
        | some d => withinYear d c.requestDate
        | none => false)

#guard boardBarred {} = false
#guard boardBarred { requestDate := ⟨2025, 6, 1⟩, priorElectionDate := some ⟨2025, 1, 1⟩ } = true
#guard boardBarred { requestDate := ⟨2026, 1, 1⟩, priorElectionDate := some ⟨2025, 1, 1⟩ } = true
#guard boardBarred { requestDate := ⟨2026, 1, 2⟩, priorElectionDate := some ⟨2025, 1, 1⟩ } = false
#guard boardBarred { requestDate := ⟨2025, 12, 31⟩, priorElectionDate := some ⟨2025, 1, 1⟩ } = true
#guard boardBarred { requestDate := ⟨2025, 6, 1⟩, priorElectionDate := some ⟨2025, 1, 1⟩, priorElectionValid := false } = false
#guard boardBarred { requestDate := ⟨2025, 6, 1⟩, priorPetitionReviewDate := some ⟨2025, 1, 1⟩ } = true
#guard boardBarred { requestDate := ⟨2025, 6, 1⟩, priorPetitionReviewDate := some ⟨2024, 1, 1⟩ } = false
#guard boardBarred { requestDate := ⟨2027, 12, 31⟩, priorElectionDate := some ⟨2027, 6, 1⟩ } = true
#guard boardBarred { requestDate := ⟨2028, 1, 1⟩, priorElectionDate := some ⟨2027, 6, 1⟩ } = false
#guard boardBarred { requestDate := ⟨2025, 1, 1⟩, priorElectionDate := some ⟨2025, 6, 1⟩ } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no prior election or review (P01): nothing in preceding 12 months
#guard (boardBarred {requestDate := (⟨2025, 6, 1⟩ : Date)} == false)

-- valid election one day under 12 months (P01): within preceding 12 months
#guard (boardBarred {requestDate := (⟨2025, 3, 14⟩ : Date), priorElectionDate := some (⟨2024, 3, 15⟩ : Date)} == true)

-- valid election one day over 12 months (P01): outside preceding 12 months
#guard (boardBarred {requestDate := (⟨2025, 3, 16⟩ : Date), priorElectionDate := some (⟨2024, 3, 15⟩ : Date)} == false)

-- valid election 6 months ago (P01): within 12 months
#guard (boardBarred {requestDate := (⟨2025, 6, 1⟩ : Date), priorElectionDate := some (⟨2024, 12, 1⟩ : Date)} == true)

-- invalid election 6 months ago (P01): only a valid election bars
#guard (boardBarred {requestDate := (⟨2025, 6, 1⟩ : Date), priorElectionDate := some (⟨2024, 12, 1⟩ : Date), priorElectionValid := false} == false)

-- petition reviewed 3 months ago (P01): petition reviewed within 12 months
#guard (boardBarred {requestDate := (⟨2025, 6, 1⟩ : Date), priorPetitionReviewDate := some (⟨2025, 3, 1⟩ : Date)} == true)

-- petition reviewed one day under 12 months (P01): within 12 months
#guard (boardBarred {requestDate := (⟨2026, 8, 9⟩ : Date), priorPetitionReviewDate := some (⟨2025, 8, 10⟩ : Date)} == true)

-- petition reviewed one day over 12 months (P01): outside 12 months
#guard (boardBarred {requestDate := (⟨2026, 8, 11⟩ : Date), priorPetitionReviewDate := some (⟨2025, 8, 10⟩ : Date)} == false)

-- old election, recent petition review (P01): either event bars
#guard (boardBarred {requestDate := (⟨2025, 6, 1⟩ : Date), priorElectionDate := some (⟨2023, 6, 1⟩ : Date), priorPetitionReviewDate := some (⟨2025, 1, 1⟩ : Date)} == true)

-- invalid election, recent petition review (P01): petition review still bars
#guard (boardBarred {requestDate := (⟨2025, 6, 1⟩ : Date), priorElectionDate := some (⟨2025, 1, 1⟩ : Date), priorElectionValid := false, priorPetitionReviewDate := some (⟨2025, 2, 1⟩ : Date)} == true)

-- both old (P01): both over 12 months ago
#guard (boardBarred {requestDate := (⟨2025, 6, 1⟩ : Date), priorElectionDate := some (⟨2023, 1, 1⟩ : Date), priorPetitionReviewDate := some (⟨2024, 1, 1⟩ : Date)} == false)

-- day before repeal (P01 P02): section still in effect
#guard (boardBarred {requestDate := (⟨2027, 12, 31⟩ : Date), priorElectionDate := some (⟨2027, 6, 1⟩ : Date)} == true)

-- repeal date (P02): repealed as of January 1, 2028
#guard (boardBarred {requestDate := (⟨2028, 1, 1⟩ : Date), priorElectionDate := some (⟨2027, 6, 1⟩ : Date)} == false)

-- after repeal (P02): repealed
#guard (boardBarred {requestDate := (⟨2028, 1, 2⟩ : Date), priorPetitionReviewDate := some (⟨2027, 12, 1⟩ : Date)} == false)

end CaliforniaLaw.LAB.S1156_5
