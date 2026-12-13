/-!
# Civil Code § 1788.1

Status: **passed**

## The law

Stats. 2024, Ch. 522, Sec. 1 (SB 1286, 2023-24 session). In force from 2025-01-01.

**P01** (a) The Legislature makes the following findings:

**P02** (1) The banking and credit system and grantors of credit to consumers are dependent upon the collection of just and owing debts.

**P03** Unfair or deceptive collection practices undermine the public confidence, which is essential to the continued functioning of the banking and credit system and sound extensions of credit to consumers and small businesses.

**P04** (2) There is need to ensure that debt collectors and debtors exercise their responsibilities to one another with fairness, honesty and due regard for the rights of the other.

**P05** (b) It is the purpose of this title to prohibit debt collectors from engaging in unfair or deceptive acts or practices in the collection of consumer debts and small business debts and to require debtors to act fairly in entering into and honoring those debts, as specified in this title.

**P06** (c) Nothing in this title is intended to create or impose an additional licensing requirement under Division 25 (commencing with Section 100000) of the Financial Code on a debt collector with respect to the collection of covered commercial debt or covered commercial credit.

**P07** (d) The provisions of this title related to covered commercial credit or covered commercial debt
apply to covered commercial credit or covered commercial debt entered into, renewed, sold, or assigned on or after July 1, 2025.
-/

/-!
## Choices made where the text is open

- "Entered into, renewed, sold, or assigned on or after July 1, 2025" is read as: any one of the four dates being on or after July 1, 2025 is enough. It could instead mean the debt must have been entered into on or after that date, or that the latest event must be on or after it.
- "On or after July 1, 2025" includes July 1, 2025 itself.
- For a debt that is not covered commercial debt, the function returns 0 as the header describes, although the section does not say that consumer debt provisions do not apply.
- A debt with no dates at all returns 0.
-/

/-!
## Points a checker marked as unclear or missing

- P07 - renewedDate holds only the last renewal. Since any renewal on or after July 1, 2025 means the last one is too, nothing is lost.
- P01-P06 - findings, purpose and the no-new-licensing statement are not modeled. They decide no question the facts can pose.
-/

namespace CaliforniaLaw.CIV.S1788_1

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2025
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a debt or credit under the title (CIV 1788.1). -/
structure Case where
  /-- P07: the debt or credit is covered commercial debt or covered commercial credit (as defined elsewhere in the title). If false (e.g. consumer debt), subdivision (d)'s date rule does not apply. -/
  isCoveredCommercial : Bool := true
  /-- P07: date the debt or credit was entered into. -/
  enteredDate : Option Date := none
  /-- P07: date the debt or credit was last renewed, if ever. -/
  renewedDate : Option Date := none
  /-- P07: date the debt or credit was sold, if ever. -/
  soldDate : Option Date := none
  /-- P07: date the debt or credit was assigned, if ever. -/
  assignedDate : Option Date := none
  deriving DecidableEq, Repr

/-- P07: 1 if the title's provisions on covered commercial debt/credit apply to this debt, i.e. it is covered commercial and it was entered into, renewed, sold, or assigned on or after July 1, 2025 (any one of those dates suffices); 0 otherwise. Does NOT cover whether the debt is covered commercial debt itself nor any prohibition's content. -/
/- "(d) The provisions of this title related to covered commercial credit or covered commercial debt apply to covered commercial credit or covered commercial debt entered into, renewed, sold, or assigned on or after July 1, 2025."
   Reading: any one of the four dates on or after July 1, 2025 suffices (see the open points above). -/
def commercialProvisionsApply (c : Case) : Nat :=
  let onOrAfter := fun (o : Option Date) =>
    match o with
    | none => false
    | some d => decide (20250701 ≤ d.year * 10000 + d.month * 100 + d.day)
  if c.isCoveredCommercial
      && (onOrAfter c.enteredDate || onOrAfter c.renewedDate
          || onOrAfter c.soldDate || onOrAfter c.assignedDate) then 1 else 0

-- Tests
#guard commercialProvisionsApply { enteredDate := some ⟨2025, 7, 1⟩ } == 1
#guard commercialProvisionsApply { enteredDate := some ⟨2025, 6, 30⟩ } == 0
#guard commercialProvisionsApply { enteredDate := some ⟨2025, 7, 2⟩ } == 1
#guard commercialProvisionsApply { enteredDate := some ⟨2024, 7, 1⟩ } == 0
#guard commercialProvisionsApply { enteredDate := some ⟨2026, 1, 1⟩ } == 1
#guard commercialProvisionsApply { enteredDate := some ⟨2020, 1, 1⟩, renewedDate := some ⟨2025, 7, 1⟩ } == 1
#guard commercialProvisionsApply { enteredDate := some ⟨2020, 1, 1⟩, soldDate := some ⟨2025, 8, 1⟩ } == 1
#guard commercialProvisionsApply { enteredDate := some ⟨2020, 1, 1⟩, assignedDate := some ⟨2025, 12, 31⟩ } == 1
#guard commercialProvisionsApply { enteredDate := some ⟨2020, 1, 1⟩, renewedDate := some ⟨2025, 6, 30⟩ } == 0
#guard commercialProvisionsApply { isCoveredCommercial := false, enteredDate := some ⟨2026, 1, 1⟩ } == 0
#guard commercialProvisionsApply {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- entered July 1, 2025 (P07): on or after July 1, 2025
#guard (commercialProvisionsApply {enteredDate := some {year := 2025, month := 7, day := 1}} == 1)

-- entered June 30, 2025 (P07): one day before
#guard (commercialProvisionsApply {enteredDate := some {year := 2025, month := 6, day := 30}} == 0)

-- entered July 2, 2025 (P07): after
#guard (commercialProvisionsApply {enteredDate := some {year := 2025, month := 7, day := 2}} == 1)

-- entered 2030 (P07): after
#guard (commercialProvisionsApply {enteredDate := some {year := 2030, month := 1, day := 1}} == 1)

-- entered Dec 31, 2024 (P07): before
#guard (commercialProvisionsApply {enteredDate := some {year := 2024, month := 12, day := 31}} == 0)

-- old, renewed July 1, 2025 (P07): renewed on or after
#guard (commercialProvisionsApply {enteredDate := some {year := 2020, month := 1, day := 1}, renewedDate := some {year := 2025, month := 7, day := 1}} == 1)

-- old, renewed June 30, 2025 (P07): renewed before
#guard (commercialProvisionsApply {enteredDate := some {year := 2020, month := 1, day := 1}, renewedDate := some {year := 2025, month := 6, day := 30}} == 0)

-- old, sold Aug 2025 (P07): sold on or after
#guard (commercialProvisionsApply {enteredDate := some {year := 2020, month := 1, day := 1}, soldDate := some {year := 2025, month := 8, day := 15}} == 1)

-- old, assigned 2026 (P07): assigned on or after
#guard (commercialProvisionsApply {enteredDate := some {year := 2020, month := 1, day := 1}, assignedDate := some {year := 2026, month := 3, day := 1}} == 1)

-- all events before cutoff (P07): none on or after July 1, 2025
#guard (commercialProvisionsApply {enteredDate := some {year := 2020, month := 1, day := 1}, renewedDate := some {year := 2024, month := 1, day := 1}, soldDate := some {year := 2025, month := 6, day := 30}, assignedDate := some {year := 2025, month := 5, day := 1}} == 0)

-- not covered commercial (P07): only covered commercial debt/credit
#guard (commercialProvisionsApply {isCoveredCommercial := false, enteredDate := some {year := 2026, month := 1, day := 1}} == 0)

-- no dates at all (P07): no event on or after the date
#guard (commercialProvisionsApply {} == 0)

-- only assigned, on July 1 2025 (P07): assigned on the date
#guard (commercialProvisionsApply {assignedDate := some {year := 2025, month := 7, day := 1}} == 1)

end CaliforniaLaw.CIV.S1788_1
