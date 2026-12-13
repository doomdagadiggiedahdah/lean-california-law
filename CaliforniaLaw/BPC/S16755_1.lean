/-!
# Business and Professions Code § 16755.1

Status: **passed**

## The law

Stats. 2025, Ch. 426, Sec. 2 (SB 763, 2025-26 session). In force from 2026-01-01.

**P01** (a) A civil penalty of not more than one million dollars ($1,000,000) shall be assessed and recovered in any civil action brought by the Attorney General or district attorney against any person, corporation, or business entity for each violation of this chapter.

**P02** (b) In assessing the amount of a civil penalty pursuant to this section, a court or jury shall consider any relevant circumstances presented by any of the parties to the case, including, but not limited to, all of the following:

**P03** (1) The nature and seriousness of the misconduct.

**P04** (2) The number of violations committed by the defendant.

**P05** (3) The persistence of the defendant’s misconduct.

**P06** (4) The length of time over which the defendant’s misconduct occurred.

**P07** (5) The willfulness of the defendant’s misconduct.

**P08** (6) The defendant’s assets, liabilities, and net worth.

**P09** (7) The extent to which the defendant cooperated in the Attorney General’s or district attorney’s investigation and litigation.

**P10** (c) The penalty described in this
section shall be recovered only in a civil action brought by the Attorney General or a district attorney, or by any of that person’s attorneys designated by it for that purpose, against any party that violates this chapter.

**P11** (d) A penalty collected pursuant to this section shall accrue only to the State of California or the county treasurer of the county in which the court is situated, and all proceeds retained pursuant to this section shall be deposited pursuant to subdivision (c) of Section 16755.
-/

/-!
## Choices made where the text is open

- "Not more than $1,000,000 ... for each violation": I read the cap as the per-violation figure times the number of violations. Please confirm that it is not a single cap per action.
- Zero violations gives a cap of 0. The section assumes at least one violation. Please confirm.
-/

/-!
## Points a checker marked as unclear or missing

- Attorneys designated by the AG or a DA (P10) are folded into those plaintiff values.
- The factors in (b) (P02-P09) and where proceeds go (d) (P11) are not modelled. The code computes only the per-violation maximum.
-/

namespace CaliforniaLaw.BPC.S16755_1

/-- Who brought the civil action. -/
inductive Plaintiff where
  /-- P01: the Attorney General (or designated attorneys). -/
  | attorneyGeneral
  /-- P01: a district attorney (or designated attorneys). -/
  | districtAttorney
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a civil penalty action under the antitrust chapter (BPC 16755.1). -/
structure Case where
  /-- P01, P10: who brought the civil action. -/
  plaintiff : Plaintiff := Plaintiff.other
  /-- P01: number of violations of the chapter by the defendant. -/
  violationCount : Nat := 0
  deriving DecidableEq, Repr

/-- Maximum total civil penalty in cents (P01: $1,000,000 per violation); 0 if the plaintiff is not the Attorney General or a district attorney (P10). Does NOT cover the amount actually assessed under the factors in (b), or where proceeds go. -/
-- P01: "A civil penalty of not more than one million dollars ($1,000,000) ... for each
-- violation of this chapter."
-- P10: "shall be recovered only in a civil action brought by the Attorney General or a
-- district attorney".
-- $1,000,000 = 100,000,000 cents per violation.
def maxCivilPenaltyCents (c : Case) : Nat :=
  match c.plaintiff with
  | Plaintiff.attorneyGeneral => c.violationCount * 100000000
  | Plaintiff.districtAttorney => c.violationCount * 100000000
  | Plaintiff.other => 0

#guard maxCivilPenaltyCents { plaintiff := Plaintiff.attorneyGeneral, violationCount := 1 } = 100000000
#guard maxCivilPenaltyCents { plaintiff := Plaintiff.districtAttorney, violationCount := 2 } = 200000000
#guard maxCivilPenaltyCents { plaintiff := Plaintiff.other, violationCount := 5 } = 0
#guard maxCivilPenaltyCents { plaintiff := Plaintiff.attorneyGeneral, violationCount := 0 } = 0
#guard maxCivilPenaltyCents { plaintiff := Plaintiff.attorneyGeneral, violationCount := 3 } = 300000000
#guard maxCivilPenaltyCents { plaintiff := Plaintiff.districtAttorney, violationCount := 1 } = 100000000
#guard maxCivilPenaltyCents {} = 0
#guard maxCivilPenaltyCents { plaintiff := Plaintiff.districtAttorney, violationCount := 10 } = 1000000000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- AG, one violation (P01): $1,000,000 per violation = 100,000,000 cents
#guard (maxCivilPenaltyCents {plaintiff := Plaintiff.attorneyGeneral, violationCount := 1} == 100000000)

-- DA, one violation (P01): district attorney may recover
#guard (maxCivilPenaltyCents {plaintiff := Plaintiff.districtAttorney, violationCount := 1} == 100000000)

-- AG, zero violations (P01): penalty is per violation
#guard (maxCivilPenaltyCents {plaintiff := Plaintiff.attorneyGeneral, violationCount := 0} == 0)

-- DA, two violations (P01): 2 x $1,000,000
#guard (maxCivilPenaltyCents {plaintiff := Plaintiff.districtAttorney, violationCount := 2} == 200000000)

-- AG, three violations (P01): 3 x $1,000,000
#guard (maxCivilPenaltyCents {plaintiff := Plaintiff.attorneyGeneral, violationCount := 3} == 300000000)

-- AG, ten violations (P01): 10 x $1,000,000 = $10,000,000
#guard (maxCivilPenaltyCents {plaintiff := Plaintiff.attorneyGeneral, violationCount := 10} == 1000000000)

-- private plaintiff, one violation (P10): recovered only in action by AG or DA
#guard (maxCivilPenaltyCents {plaintiff := Plaintiff.other, violationCount := 1} == 0)

-- private plaintiff, many violations (P10): recovered only in action by AG or DA
#guard (maxCivilPenaltyCents {plaintiff := Plaintiff.other, violationCount := 50} == 0)

-- DA, 100 violations (P01): 100 x 100,000,000 cents
#guard (maxCivilPenaltyCents {plaintiff := Plaintiff.districtAttorney, violationCount := 100} == 10000000000)

-- defaults (P10): other plaintiff, no violations
#guard (maxCivilPenaltyCents {} == 0)

-- AG vs DA same count equal (P01): same cap for both
#guard (maxCivilPenaltyCents {plaintiff := Plaintiff.attorneyGeneral, violationCount := 4} == maxCivilPenaltyCents {plaintiff := Plaintiff.districtAttorney, violationCount := 4})

-- DA, five violations (P01): 5 x $1,000,000
#guard (maxCivilPenaltyCents {plaintiff := Plaintiff.districtAttorney, violationCount := 5} == 500000000)

end CaliforniaLaw.BPC.S16755_1
