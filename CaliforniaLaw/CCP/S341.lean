/-!
# Code of Civil Procedure § 341

Status: **passed**

## The law

Stats. 1917, Ch. 217. In force from between 1917-01-01 and 1919-01-01 (exact day not in files).

**P01** Within six months:
An action against an officer, or officer de facto:
1.

**P02** To recover any goods, wares, merchandise, or other property, seized by any such officer in his official capacity as tax collector, or to recover the price or value of any goods, wares, merchandise, or other personal property so seized, or for damages for the seizure, detention, sale of, or injury to any goods, wares, merchandise, or other personal property seized, or for damages done to any person or property in making any such seizure.
2.

**P03** To recover stock sold for a delinquent assessment, as provided in section three hundred forty-seven of the Civil Code.
3.

**P04** To set aside or invalidate any action taken or performed by a majority of the trustees of any corporation heretofore or hereafter dissolved by operation of law, including the revivor of any such corporation.
-/

/-!
## Choices made where the text is open

- "Within six months" is read as the same day number six months after accrual, inclusive; a person should confirm the counting method (including month-end dates).
- Accrual is not defined in the section; it is taken as a supplied fact.
- The "Within six months: An action against an officer" lead-in is read as applying to all three numbered items, including items 2 and 3 (P03, P04).
- Whether "officer in his official capacity as tax collector" is required only for item 1 (P02) is read from the header; items 2 and 3 do not require it.
- Filing before accrual is treated as timely; the header has no fact for this.
- Filing on the exact six-month anniversary of accrual (e.g. accrued Jan 15, filed Jul 15): the section does not say how the day of accrual and last day are counted.
- Accrual at a month end where the six-months-later month is shorter (e.g. Aug 31 to Feb 28/29): the section does not say where the period ends.
- Filing before the accrual date: not addressed.
-/

/-!
## Points a checker marked as unclear or missing

- The section does not say when the six months start. The code uses an accrual date it is given, counts six calendar months inclusively, and clamps to the end of the month. That is a reasonable reading.
- The code says nothing about filings before accrual or about which other limitation period applies; it only answers timeliness under this section.
-/

namespace CaliforniaLaw.CCP.S341

/-- Calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat
  /-- Month 1-12. -/
  month : Nat
  /-- Day of month. -/
  day : Nat
  deriving DecidableEq, Repr

/-- Kind of action against an officer (P01-P04). -/
inductive ActionKind where
  /-- Recover property seized by the officer as tax collector, its price or value, or damages for its seizure, detention, sale, injury, or for damage done in making the seizure (P02). -/
  | taxSeizure
  /-- Recover stock sold for a delinquent assessment under Civil Code section 347 (P03). -/
  | delinquentAssessmentStock
  /-- Set aside or invalidate action by a majority of trustees of a corporation dissolved by operation of law, including revivor (P04). -/
  | dissolvedCorporationTrustees
  /-- Any other action. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one action. -/
structure Case where
  /-- Kind of action (P02-P04). -/
  kind : ActionKind := ActionKind.other
  /-- True if the defendant is an officer or officer de facto (P01). -/
  defendantIsOfficer : Bool := true
  /-- True if, for a tax seizure action, the officer acted in his official capacity as tax collector (P02). -/
  actedAsTaxCollector : Bool := false
  /-- Date the cause of action accrued (the section does not define it; supplied as a fact). -/
  accrual : Date := ⟨0, 1, 1⟩
  /-- Date the action is filed. -/
  filed : Date := ⟨0, 1, 1⟩
  deriving DecidableEq, Repr

/-- Helper: the date six calendar months after d, same day number. -/
def addSixMonths (d : Date) : Date :=
  if d.month + 6 > 12 then ⟨d.year + 1, d.month - 6, d.day⟩
  else ⟨d.year, d.month + 6, d.day⟩

/-- Helper: a is on or before b. -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year ∨ (a.year = b.year ∧ (a.month < b.month ∨ (a.month = b.month ∧ a.day ≤ b.day))))

/-- True if the action is one of the listed kinds against an officer AND is filed within six months of accrual (so is timely under this section). Returns false if the section does not apply. Does NOT cover other limitation periods. -/
-- P01: "Within six months: An action against an officer, or officer de facto"
-- P02: "seized by any such officer in his official capacity as tax collector"
-- P03: "To recover stock sold for a delinquent assessment"
-- P04: "To set aside or invalidate any action taken ... by a majority of the trustees"
-- Reading: six months = same day number six months later, inclusive; a filing before accrual
-- is treated as within the period. Month-end clamping falls out of the date comparison.
def timelyUnderSection (c : Case) : Bool :=
  let kindOk :=
    match c.kind with
    | ActionKind.taxSeizure => c.actedAsTaxCollector
    | ActionKind.delinquentAssessmentStock => true
    | ActionKind.dissolvedCorporationTrustees => true
    | ActionKind.other => false
  c.defendantIsOfficer && kindOk && dateLe c.filed (addSixMonths c.accrual)

#guard timelyUnderSection { kind := .delinquentAssessmentStock, accrual := ⟨2000, 1, 15⟩, filed := ⟨2000, 7, 15⟩ }
#guard !timelyUnderSection { kind := .delinquentAssessmentStock, accrual := ⟨2000, 1, 15⟩, filed := ⟨2000, 7, 16⟩ }
#guard timelyUnderSection { kind := .delinquentAssessmentStock, accrual := ⟨2000, 1, 15⟩, filed := ⟨2000, 7, 14⟩ }
#guard timelyUnderSection { kind := .taxSeizure, actedAsTaxCollector := true, accrual := ⟨2000, 8, 31⟩, filed := ⟨2001, 2, 28⟩ }
#guard !timelyUnderSection { kind := .taxSeizure, actedAsTaxCollector := true, accrual := ⟨2000, 8, 31⟩, filed := ⟨2001, 3, 1⟩ }
#guard !timelyUnderSection { kind := .taxSeizure, actedAsTaxCollector := false, accrual := ⟨2000, 1, 1⟩, filed := ⟨2000, 1, 2⟩ }
#guard timelyUnderSection { kind := .dissolvedCorporationTrustees, accrual := ⟨2000, 12, 1⟩, filed := ⟨2001, 6, 1⟩ }
#guard !timelyUnderSection { kind := .dissolvedCorporationTrustees, accrual := ⟨2000, 12, 1⟩, filed := ⟨2001, 6, 2⟩ }
#guard !timelyUnderSection { kind := .other, accrual := ⟨2000, 1, 1⟩, filed := ⟨2000, 1, 2⟩ }
#guard !timelyUnderSection { kind := .delinquentAssessmentStock, defendantIsOfficer := false, accrual := ⟨2000, 1, 1⟩, filed := ⟨2000, 1, 2⟩ }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- tax seizure, filed 2 months later (P01 P02): listed action within six months
#guard (timelyUnderSection {kind := ActionKind.taxSeizure, defendantIsOfficer := true, actedAsTaxCollector := true, accrual := ⟨2020, 1, 15⟩, filed := ⟨2020, 3, 15⟩} == true)

-- tax seizure, one day before six months (P01 P02): still within six months
#guard (timelyUnderSection {kind := ActionKind.taxSeizure, defendantIsOfficer := true, actedAsTaxCollector := true, accrual := ⟨2020, 1, 15⟩, filed := ⟨2020, 7, 14⟩} == true)

-- tax seizure, one day past six months (P01 P02): six months ran out on July 15
#guard (timelyUnderSection {kind := ActionKind.taxSeizure, defendantIsOfficer := true, actedAsTaxCollector := true, accrual := ⟨2020, 1, 15⟩, filed := ⟨2020, 7, 16⟩} == false)

-- tax seizure, eight months (P01 P02): well past six months
#guard (timelyUnderSection {kind := ActionKind.taxSeizure, defendantIsOfficer := true, actedAsTaxCollector := true, accrual := ⟨2020, 1, 15⟩, filed := ⟨2020, 9, 15⟩} == false)

-- across year end, just within (P01): six months from Oct 10 runs to Apr 10 next year
#guard (timelyUnderSection {kind := ActionKind.delinquentAssessmentStock, accrual := ⟨2020, 10, 10⟩, filed := ⟨2021, 4, 9⟩} == true)

-- across year end, just over (P01): past Apr 10
#guard (timelyUnderSection {kind := ActionKind.delinquentAssessmentStock, accrual := ⟨2020, 10, 10⟩, filed := ⟨2021, 4, 11⟩} == false)

-- across year end, a year later (P01): about a year
#guard (timelyUnderSection {kind := ActionKind.delinquentAssessmentStock, accrual := ⟨2020, 10, 10⟩, filed := ⟨2021, 10, 1⟩} == false)

-- tax seizure not as tax collector (P02): P02 requires seizure in official capacity as tax collector
#guard (timelyUnderSection {kind := ActionKind.taxSeizure, defendantIsOfficer := true, actedAsTaxCollector := false, accrual := ⟨2020, 1, 15⟩, filed := ⟨2020, 3, 15⟩} == false)

-- delinquent assessment stock, timely (P03): listed in P03
#guard (timelyUnderSection {kind := ActionKind.delinquentAssessmentStock, defendantIsOfficer := true, accrual := ⟨2020, 1, 15⟩, filed := ⟨2020, 5, 1⟩} == true)

-- dissolved corporation trustees, timely (P04): listed in P04
#guard (timelyUnderSection {kind := ActionKind.dissolvedCorporationTrustees, defendantIsOfficer := true, accrual := ⟨2020, 1, 15⟩, filed := ⟨2020, 5, 1⟩} == true)

-- dissolved corporation trustees, late (P04): beyond six months
#guard (timelyUnderSection {kind := ActionKind.dissolvedCorporationTrustees, defendantIsOfficer := true, accrual := ⟨2020, 1, 15⟩, filed := ⟨2020, 12, 1⟩} == false)

-- other action (P01): section does not apply to unlisted actions
#guard (timelyUnderSection {kind := ActionKind.other, defendantIsOfficer := true, accrual := ⟨2020, 1, 15⟩, filed := ⟨2020, 3, 15⟩} == false)

-- defendant not an officer (P01): only actions against an officer or officer de facto
#guard (timelyUnderSection {kind := ActionKind.delinquentAssessmentStock, defendantIsOfficer := false, accrual := ⟨2020, 1, 15⟩, filed := ⟨2020, 3, 15⟩} == false)

-- not officer, tax seizure (P01 P02): must be against officer
#guard (timelyUnderSection {kind := ActionKind.taxSeizure, defendantIsOfficer := false, actedAsTaxCollector := true, accrual := ⟨2020, 1, 15⟩, filed := ⟨2020, 3, 15⟩} == false)

end CaliforniaLaw.CCP.S341
