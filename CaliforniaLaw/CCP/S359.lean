/-!
# Code of Civil Procedure § 359

Status: **passed**

## The law

Stats. 1978, Ch. 1305. In force from between 1978-01-01 and 1980-01-01 (exact day not in files).

**P01** This title does not affect actions against directors, shareholders, or members of a corporation, to recover a penalty or forfeiture imposed, or to enforce a liability created by law; but such actions must be brought within three years after the discovery by the aggrieved party of the facts upon which the penalty or forfeiture attached, or the liability was created.
-/

/-!
## Choices made where the text is open

- "Within three years after discovery": I treat filing on or before the third anniversary of discovery as timely. A court could count it differently.
- The section applies only when the defendant is a director, shareholder or member AND the claim is a penalty/forfeiture or a liability created by law. Whether "imposed" modifies only "penalty or forfeiture" is unclear.
- When the section does not apply, isTimely returns false, as the header says. That is not a finding that the action is late under other rules.
- If the discovery date is Feb 29, the third anniversary is compared as (year+3, Feb, 29) without adjustment.
- Filing exactly on the third anniversary of discovery: the section does not say whether "within three years after" includes the anniversary day.
- Discovery on February 29 and the anniversary in a non-leap year.
- Filing dated before the discovery date.
-/

/-!
## Points a checker marked as unclear or missing

- If discovery is on Feb 29, the third anniversary is computed as Feb 29 of a non-leap year. As a result, Feb 28 is timely and Mar 1 is not. The section does not settle this, and Feb 28 is a defensible choice.
- The section says 'within three years after the discovery'. The code treats a filing on the third anniversary as timely, which is a fair reading.
-/

namespace CaliforniaLaw.CCP.S359

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2000
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Who the action is against (P01). -/
inductive Defendant where
  /-- A director, shareholder, or member of a corporation. -/
  | directorShareholderMember
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- What the action seeks (P01). -/
inductive Claim where
  /-- Recover a penalty or forfeiture imposed by law. -/
  | penaltyOrForfeiture
  /-- Enforce a liability created by law. -/
  | liabilityCreatedByLaw
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about an action (CCP 359). -/
structure Case where
  /-- Who the defendant is (P01). -/
  defendant : Defendant := Defendant.directorShareholderMember
  /-- What the action seeks (P01). -/
  claim : Claim := Claim.penaltyOrForfeiture
  /-- Date the aggrieved party discovered the facts on which the penalty or forfeiture attached or the liability was created (P01). -/
  discoveredOn : Date := {}
  /-- Date the action was brought (P01). -/
  filedOn : Date := {}
  deriving DecidableEq, Repr

/-- Helper: a is on or before b. -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year) ||
    (decide (a.year = b.year) &&
      (decide (a.month < b.month) ||
        (decide (a.month = b.month) && decide (a.day ≤ b.day))))

/-- Whether this section's three-year rule governs the action (P01). -/
-- "This title does not affect actions against directors, shareholders, or members of a
-- corporation, to recover a penalty or forfeiture imposed, or to enforce a liability created by law"
-- Reading: defendant is a director/shareholder/member AND claim is one of the two kinds.
def sectionApplies (c : Case) : Bool :=
  (c.defendant == Defendant.directorShareholderMember) &&
    (c.claim == Claim.penaltyOrForfeiture || c.claim == Claim.liabilityCreatedByLaw)

/-- Whether the action was brought within three years after discovery (P01); false if the section does not apply. Does not cover other limitation rules. -/
-- "such actions must be brought within three years after the discovery by the aggrieved party
-- of the facts upon which the penalty or forfeiture attached, or the liability was created."
-- Plainest reading: filing on or before the third anniversary of discovery is timely.
def isTimely (c : Case) : Bool :=
  sectionApplies c &&
    dateLe c.filedOn { year := c.discoveredOn.year + 3, month := c.discoveredOn.month, day := c.discoveredOn.day }

#guard sectionApplies {} = true
#guard sectionApplies { defendant := Defendant.other } = false
#guard sectionApplies { claim := Claim.other } = false
#guard sectionApplies { claim := Claim.liabilityCreatedByLaw } = true
#guard isTimely { discoveredOn := Date.mk 2020 5 10, filedOn := Date.mk 2023 5 10 } = true
#guard isTimely { discoveredOn := Date.mk 2020 5 10, filedOn := Date.mk 2023 5 11 } = false
#guard isTimely { discoveredOn := Date.mk 2020 5 10, filedOn := Date.mk 2023 5 9 } = true
#guard isTimely { discoveredOn := Date.mk 2020 5 10, filedOn := Date.mk 2023 6 1 } = false
#guard isTimely { discoveredOn := Date.mk 2020 5 10, filedOn := Date.mk 2022 12 31 } = true
#guard isTimely { defendant := Defendant.other } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- director, penalty (P01): action against director to recover penalty
#guard (sectionApplies {} == true)

-- director, liability created by law (P01): enforce liability created by law
#guard (sectionApplies {claim := Claim.liabilityCreatedByLaw} == true)

-- director, other claim (P01): not penalty/forfeiture/liability
#guard (sectionApplies {claim := Claim.other} == false)

-- other defendant (P01): not director, shareholder, or member
#guard (sectionApplies {defendant := Defendant.other} == false)

-- filed same day as discovery (P01): within three years
#guard (isTimely {discoveredOn := {year := 2020, month := 3, day := 15}, filedOn := {year := 2020, month := 3, day := 15}} == true)

-- filed one day before third anniversary (P01): within three years
#guard (isTimely {discoveredOn := {year := 2020, month := 3, day := 15}, filedOn := {year := 2023, month := 3, day := 14}} == true)

-- filed one day after third anniversary (P01): beyond three years
#guard (isTimely {discoveredOn := {year := 2020, month := 3, day := 15}, filedOn := {year := 2023, month := 3, day := 16}} == false)

-- filed after two years (P01): within three years
#guard (isTimely {claim := Claim.liabilityCreatedByLaw, discoveredOn := {year := 2020, month := 6, day := 1}, filedOn := {year := 2022, month := 6, day := 1}} == true)

-- filed four years later (P01): beyond three years
#guard (isTimely {discoveredOn := {year := 2020, month := 6, day := 1}, filedOn := {year := 2024, month := 6, day := 1}} == false)

-- late in year, next year filing (P01): within three years
#guard (isTimely {discoveredOn := {year := 2020, month := 12, day := 31}, filedOn := {year := 2023, month := 12, day := 30}} == true)

-- timely but section does not apply (P01): false if section does not apply
#guard (isTimely {defendant := Defendant.other, discoveredOn := {year := 2020, month := 3, day := 15}, filedOn := {year := 2021, month := 3, day := 15}} == false)

-- timely but other claim (P01): false if section does not apply
#guard (isTimely {claim := Claim.other, discoveredOn := {year := 2020, month := 3, day := 15}, filedOn := {year := 2021, month := 3, day := 15}} == false)

end CaliforniaLaw.CCP.S359
