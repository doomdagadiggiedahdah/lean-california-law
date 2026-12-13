/-!
# Business and Professions Code § 17206.2

Status: **passed**

## The law

Stats. 2022, Ch. 620, Sec. 2 (SB 1311, 2021-22 session). In force from 2023-01-01.

**P01** (a) (1) In addition to any liability for a civil penalty pursuant to Section 17206, a person who violates this chapter, if the act or acts of unfair competition are perpetrated against one or more service members or veterans, may be liable for a civil penalty not to exceed two thousand five hundred dollars ($2,500) for each violation, which may be assessed and recovered in a civil action as prescribed in Section 17206.

**P02** (2) Any civil penalty shall be paid as prescribed by subdivisions (b) and (c) of Section 17206.

**P03** (b) As used in this section, the following terms have the following meanings:

**P04** (1) “Service member” means a person who is a member of the Army, Navy, Air Force, Marine Corps, Space Force, or Coast Guard, or the active militia of this state.

**P05** (2) “Veteran” means a person who was formerly a service member.
-/

/-!
## Choices made where the text is open

- P01 "may be liable ... not to exceed": modelled as a cap per violation; the actual amount is for the court.
- P01 "each violation" when one violation hits several service members or veterans: read as one $2,500 cap per violation, not per victim.
- P01 "in addition to" Section 17206: the Section 17206 penalty is not modelled.
- P05 "formerly a service member": whether discharge type matters is not stated; any former member counts.
- P04 "the active militia of this state": not further defined in this section.
-/

/-!
## Points a checker marked as unclear or missing

- The code gives no additional penalty for violations dated before 2023-01-01. The section text sets no such cutoff; it appears only in the in-force header. Gating on the effective date is a fair reading.
- Victim status is judged as of the date of the act. P01/P05 do not say at what time status is measured; this is a fair choice.
- Status is a pre-classified enum, so the facts cannot express the P04 branch list (for example another state's militia, or an inactive militia). The classification is left to whoever fills in the facts.
-/

namespace CaliforniaLaw.BPC.S17206_2

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month, 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Status of a victim of unfair competition, judged as of the date the violation was committed (not later). -/
inductive Status where
  /-- Member of the Army, Navy, Air Force, Marine Corps, Space Force, Coast Guard, or the state's active militia, at the time of the act (P04). -/
  | ServiceMember
  /-- Formerly a service member at the time of the act (P05). -/
  | Veteran
  /-- Neither at the time of the act. -/
  | Other
  deriving DecidableEq, Repr

/-- One violation of the unfair competition chapter. -/
structure Violation where
  /-- Date the act(s) of unfair competition were committed. The section is in force from 2023-01-01; violations committed before that date carry no additional penalty (P01). -/
  date : Date := {}
  /-- Status of each person against whom the act(s) were perpetrated, as of the date of the violation (P01, P04, P05). -/
  victims : List Status := []
  deriving DecidableEq, Repr

/-- Facts about violations of the chapter (P01-P05). -/
structure Case where
  /-- The violations committed by the person (P01). -/
  violations : List Violation := []
  deriving DecidableEq, Repr

-- Helper: a victim who is a service member (P04) or veteran (P05).
def isServiceMemberOrVeteran (s : Status) : Bool :=
  match s with
  | Status.ServiceMember => true
  | Status.Veteran => true
  | Status.Other => false

/-- The maximum additional civil penalty, in cents, under this section (P01): $2,500 (250000 cents) for each violation committed on or after 2023-01-01 that was perpetrated against one or more service members or veterans (status as of the act). Does NOT include the separate Section 17206 penalty, and "may be liable" means this is a cap, not a mandatory amount. -/
-- "if the act or acts of unfair competition are perpetrated against one or more service members or veterans, may be liable for a civil penalty not to exceed two thousand five hundred dollars ($2,500) for each violation"
-- "Service member" means a person who is a member of the Army, Navy, Air Force, Marine Corps, Space Force, or Coast Guard, or the active militia of this state. "Veteran" means a person who was formerly a service member.
def maxAdditionalPenaltyCents (c : Case) : Nat :=
  c.violations.foldl
    (fun acc v =>
      if decide (v.date.year ≥ 2023) && v.victims.any isServiceMemberOrVeteran
      then acc + 250000 else acc) 0

#guard maxAdditionalPenaltyCents {} = 0
#guard maxAdditionalPenaltyCents { violations := [{ date := { year := 2023, month := 1, day := 1 }, victims := [Status.ServiceMember] }] } = 250000
#guard maxAdditionalPenaltyCents { violations := [{ date := { year := 2022, month := 12, day := 31 }, victims := [Status.ServiceMember] }] } = 0
#guard maxAdditionalPenaltyCents { violations := [{ date := { year := 2024, month := 5, day := 5 }, victims := [Status.Veteran] }] } = 250000
#guard maxAdditionalPenaltyCents { violations := [{ date := { year := 2024, month := 5, day := 5 }, victims := [Status.Other] }] } = 0
#guard maxAdditionalPenaltyCents { violations := [{ date := { year := 2024, month := 5, day := 5 }, victims := [] }] } = 0
#guard maxAdditionalPenaltyCents { violations := [{ date := { year := 2024, month := 5, day := 5 }, victims := [Status.Other, Status.Veteran, Status.ServiceMember] }] } = 250000
#guard maxAdditionalPenaltyCents { violations := [
    { date := { year := 2023, month := 6, day := 1 }, victims := [Status.Veteran] },
    { date := { year := 2023, month := 7, day := 1 }, victims := [Status.ServiceMember] },
    { date := { year := 2023, month := 8, day := 1 }, victims := [Status.Other] },
    { date := { year := 2021, month := 8, day := 1 }, victims := [Status.Veteran] }] } = 500000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no violations (P01): nothing to penalize
#guard (maxAdditionalPenaltyCents {violations := []} == 0)

-- service member on effective date (P01 P04): in force 2023-01-01; $2,500 per violation
#guard (maxAdditionalPenaltyCents {violations := [{date := {year := 2023, month := 1, day := 1}, victims := [Status.ServiceMember]}]} == 250000)

-- service member day before effective date (P01): before section in force
#guard (maxAdditionalPenaltyCents {violations := [{date := {year := 2022, month := 12, day := 31}, victims := [Status.ServiceMember]}]} == 0)

-- veteran day after effective date (P01 P05): veteran counts
#guard (maxAdditionalPenaltyCents {violations := [{date := {year := 2023, month := 1, day := 2}, victims := [Status.Veteran]}]} == 250000)

-- veteran Dec 2022 (P01): before in force
#guard (maxAdditionalPenaltyCents {violations := [{date := {year := 2022, month := 12, day := 1}, victims := [Status.Veteran]}]} == 0)

-- veteran Feb 2023 (P01 P05): after in force
#guard (maxAdditionalPenaltyCents {violations := [{date := {year := 2023, month := 2, day := 1}, victims := [Status.Veteran]}]} == 250000)

-- other victim only (P01): not against a service member or veteran
#guard (maxAdditionalPenaltyCents {violations := [{date := {year := 2024, month := 6, day := 1}, victims := [Status.Other]}]} == 0)

-- no victims listed (P01): no service member or veteran victim
#guard (maxAdditionalPenaltyCents {violations := [{date := {year := 2024, month := 6, day := 1}, victims := []}]} == 0)

-- mixed victims one violation (P01): one or more service members or veterans
#guard (maxAdditionalPenaltyCents {violations := [{date := {year := 2024, month := 6, day := 1}, victims := [Status.Other, Status.Veteran]}]} == 250000)

-- many qualifying victims one violation (P01): penalty is per violation, not per victim
#guard (maxAdditionalPenaltyCents {violations := [{date := {year := 2024, month := 6, day := 1}, victims := [Status.ServiceMember, Status.Veteran, Status.ServiceMember]}]} == 250000)

-- two qualifying violations (P01): 2 x 250000
#guard (maxAdditionalPenaltyCents {violations := [{date := {year := 2024, month := 6, day := 1}, victims := [Status.ServiceMember]}, {date := {year := 2025, month := 1, day := 1}, victims := [Status.Veteran]}]} == 500000)

-- three violations one qualifying (P01): only the third qualifies
#guard (maxAdditionalPenaltyCents {violations := [{date := {year := 2022, month := 6, day := 1}, victims := [Status.ServiceMember]}, {date := {year := 2024, month := 1, day := 1}, victims := [Status.Other]}, {date := {year := 2024, month := 3, day := 1}, victims := [Status.Veteran]}]} == 250000)

end CaliforniaLaw.BPC.S17206_2
