/-!
# Civil Code § 1748.83

Status: **passed**

## The law

Stats. 2023, Ch. 718, Sec. 3 (SB 644, 2023-24 session). In force from 2024-01-01.

**P01** (a) An action for a violation of this chapter may be brought only by any of the following:

**P02** (1) The Attorney General.

**P03** (2) A district attorney.
(3) A city attorney of a city having a population in excess of 750,000.

**P04** (4) A county counsel of any county within which a city has a population in excess of 750,000.

**P05** (5) With the consent of the district attorney, a city prosecutor in a city that has a full-time city prosecutor.

**P06** (b) In
an action alleging a violation of this chapter, the court shall assess a civil penalty of not more than ten thousand dollars ($10,000) for each violation.

**P07** In determining the amount of the civil penalty, the court shall consider any of the relevant circumstances presented by any of the parties to the case, including, but not limited to, all of the following:

**P08** (1) The nature and seriousness of the misconduct.

**P09** (2) The number of violations.

**P10** (3) The persistence of the misconduct.

**P11** (4) The length of time over which the misconduct occurred.

**P12** (5) The willfulness of the misconduct.

**P13** (6) The defendant’s assets, liabilities, and net
worth.

**P14** (c) Each day that a defendant remains in violation of this chapter shall constitute a single violation.

**P15** (d) The duties and obligations imposed by this chapter are cumulative with any other duties or obligations imposed under other law and shall not be construed to relieve any party from any duties or obligations imposed under other law.
-/

/-!
## Choices made where the text is open

- Should the maximum penalty be 0 when the plaintiff may not bring the action? The header does not say so, and I did not apply that limit.
- If a defendant commits several violations on the same day, are they one violation or several? The header models days per violation, so I summed the days across all listed violations.
- The amount actually chosen within the cap depends on the P07-P13 factors and is left to the court.
- Whether the maximum penalty should be 0 when the plaintiff could not bring the action.
-/

/-!
## Points a checker marked as unclear or missing

- maxCivilPenaltyCents adds up days across the listed violations. If two violations overlap on the same day, it counts each separately. P14 doesn't say whether that is right, and counting each is a fair reading.
- an entry of 0 in violationDays contributes nothing. The field's documentation requires at least 1, so this is an input precondition, not a mistake in the rule.
- the P07-P13 factors and P15 (cumulative duties) are not modelled. They don't affect the maximum or who has standing.
-/

namespace CaliforniaLaw.CIV.S1748_83

/-- Who brings the action (CIV 1748.83 P01-P05). -/
inductive Plaintiff where
  /-- The Attorney General. -/
  | attorneyGeneral
  /-- A district attorney. -/
  | districtAttorney
  /-- A city attorney. -/
  | cityAttorney
  /-- A county counsel. -/
  | countyCounsel
  /-- A city prosecutor. -/
  | cityProsecutor
  /-- Anyone else, including private persons. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one action under this chapter. -/
structure Case where
  /-- Who brings the action (P01). -/
  plaintiff : Plaintiff := Plaintiff.other
  /-- Population of the city of the city attorney or city prosecutor (P03, P05). -/
  cityPopulation : Nat := 0
  /-- A city has a population over 750,000 within the county of the county counsel (P04). -/
  countyHasCityOver750000 : Bool := false
  /-- The district attorney consented to the city prosecutor's action (P05). -/
  districtAttorneyConsents : Bool := false
  /-- The city has a full-time city prosecutor (P05). -/
  cityHasFullTimeProsecutor : Bool := false
  /-- For each violation found, the number of days the defendant remained in violation (at least 1); each day is a single violation (P14). -/
  violationDays : List Nat := []
  deriving DecidableEq, Repr

/-- Whether this plaintiff may bring the action (P01-P05). -/
-- "An action for a violation of this chapter may be brought only by any of the following:
--  (1) The Attorney General. (2) A district attorney. (3) A city attorney of a city having a
--  population in excess of 750,000. (4) A county counsel of any county within which a city has a
--  population in excess of 750,000. (5) With the consent of the district attorney, a city
--  prosecutor in a city that has a full-time city prosecutor."
-- Reading: no population test is applied to the city prosecutor, since (5) has none.
def mayBringAction (c : Case) : Bool :=
  match c.plaintiff with
  | Plaintiff.attorneyGeneral => true
  | Plaintiff.districtAttorney => true
  | Plaintiff.cityAttorney => decide (c.cityPopulation > 750000)
  | Plaintiff.countyCounsel => c.countyHasCityOver750000
  | Plaintiff.cityProsecutor => c.districtAttorneyConsents && c.cityHasFullTimeProsecutor
  | Plaintiff.other => false

/-- Maximum total civil penalty in cents the court shall assess (P06, P14): $10,000 (1,000,000 cents) per violation, each day being one violation. Does NOT cover the amount actually chosen under the P07-P13 factors. -/
-- "the court shall assess a civil penalty of not more than ten thousand dollars ($10,000) for each
--  violation." and "Each day that a defendant remains in violation of this chapter shall constitute
--  a single violation."
-- Reading: not limited by who the plaintiff is.
def maxCivilPenaltyCents (c : Case) : Nat :=
  (c.violationDays.foldl (fun acc d => acc + d) 0) * 1000000

#guard mayBringAction { plaintiff := Plaintiff.attorneyGeneral } == true
#guard mayBringAction { plaintiff := Plaintiff.districtAttorney } == true
#guard mayBringAction { plaintiff := Plaintiff.cityAttorney, cityPopulation := 750001 } == true
#guard mayBringAction { plaintiff := Plaintiff.cityAttorney, cityPopulation := 750000 } == false
#guard mayBringAction { plaintiff := Plaintiff.cityAttorney, cityPopulation := 749999 } == false
#guard mayBringAction { plaintiff := Plaintiff.countyCounsel, countyHasCityOver750000 := true } == true
#guard mayBringAction { plaintiff := Plaintiff.countyCounsel } == false
#guard mayBringAction { plaintiff := Plaintiff.cityProsecutor, districtAttorneyConsents := true, cityHasFullTimeProsecutor := true } == true
#guard mayBringAction { plaintiff := Plaintiff.cityProsecutor, districtAttorneyConsents := true } == false
#guard mayBringAction { plaintiff := Plaintiff.cityProsecutor, cityHasFullTimeProsecutor := true } == false
#guard mayBringAction { plaintiff := Plaintiff.other } == false
#guard maxCivilPenaltyCents {} == 0
#guard maxCivilPenaltyCents { violationDays := [1] } == 1000000
#guard maxCivilPenaltyCents { violationDays := [3] } == 3000000
#guard maxCivilPenaltyCents { violationDays := [1, 2] } == 3000000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- attorney general (P02): listed
#guard (mayBringAction { plaintiff := Plaintiff.attorneyGeneral } == true)

-- district attorney (P03): listed
#guard (mayBringAction { plaintiff := Plaintiff.districtAttorney } == true)

-- city attorney 750,000 exactly (P03): must be in excess of 750,000
#guard (mayBringAction { plaintiff := Plaintiff.cityAttorney, cityPopulation := 750000 } == false)

-- city attorney 750,001 (P03): in excess of 750,000
#guard (mayBringAction { plaintiff := Plaintiff.cityAttorney, cityPopulation := 750001 } == true)

-- city attorney 749,999 (P03): below threshold
#guard (mayBringAction { plaintiff := Plaintiff.cityAttorney, cityPopulation := 749999 } == false)

-- county counsel with big city (P04): county contains city over 750,000
#guard (mayBringAction { plaintiff := Plaintiff.countyCounsel, countyHasCityOver750000 := true } == true)

-- county counsel without big city (P04): no such city
#guard (mayBringAction { plaintiff := Plaintiff.countyCounsel, countyHasCityOver750000 := false } == false)

-- city prosecutor with consent full-time (P05): both conditions met; population irrelevant
#guard (mayBringAction { plaintiff := Plaintiff.cityProsecutor, districtAttorneyConsents := true, cityHasFullTimeProsecutor := true } == true)

-- city prosecutor no consent (P05): needs DA consent
#guard (mayBringAction { plaintiff := Plaintiff.cityProsecutor, cityPopulation := 1000000, districtAttorneyConsents := false, cityHasFullTimeProsecutor := true } == false)

-- city prosecutor not full-time (P05): needs full-time city prosecutor
#guard (mayBringAction { plaintiff := Plaintiff.cityProsecutor, districtAttorneyConsents := true, cityHasFullTimeProsecutor := false } == false)

-- private person (P01): only listed plaintiffs
#guard (mayBringAction { plaintiff := Plaintiff.other, cityPopulation := 1000000, countyHasCityOver750000 := true, districtAttorneyConsents := true, cityHasFullTimeProsecutor := true } == false)

-- one day one violation (P06 P14): $10,000 per violation
#guard (maxCivilPenaltyCents { plaintiff := Plaintiff.attorneyGeneral, violationDays := [1] } == 1000000)

-- days sum (P06 P14): 5 days = 5 violations x $10,000
#guard (maxCivilPenaltyCents { plaintiff := Plaintiff.attorneyGeneral, violationDays := [3, 2] } == 5000000)

-- no violations (P06): no violations
#guard (maxCivilPenaltyCents { plaintiff := Plaintiff.attorneyGeneral, violationDays := [] } == 0)

-- ten days (P06 P14): 10 x $10,000 = $100,000
#guard (maxCivilPenaltyCents { plaintiff := Plaintiff.districtAttorney, violationDays := [10] } == 10000000)

end CaliforniaLaw.CIV.S1748_83
