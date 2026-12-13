/-!
# Labor Code § 1400.5

Status: **passed**

## The law

Stats. 2022, Ch. 752, Sec. 2 (AB 1601, 2021-22 session). In force from 2023-01-01.

**P01** The definitions set forth in this section shall govern the construction and meaning of the terms used in this chapter:

**P02** (a) “Covered establishment” means any industrial or commercial facility or part thereof that employs, or has employed within the preceding 12 months, 75 or more persons.

**P03** (b) “Employer” means any person, as defined by Section 18, who directly or indirectly owns and operates a covered establishment.

**P04** A parent corporation is an employer as to any covered establishment
directly owned and operated by its corporate subsidiary.

**P05** (c) “Layoff” means a separation from a position for lack of funds or lack of work.

**P06** (d) “Mass layoff” means a layoff during any 30-day period of 50 or more employees at a covered establishment.

**P07** (e) “Relocation” means the removal of all or substantially all of the industrial or commercial operations in a covered establishment to a different location 100 miles or more away.

**P08** (f) “Termination” means the cessation or substantial cessation of industrial or commercial operations in a covered establishment.

**P09** (g) (1) This chapter does not apply where the closing or layoff is the result of the completion of a particular
project or undertaking of an employer subject to Wage Order 11, regulating the Broadcasting Industry, Wage Order 12, regulating the Motion Picture Industry, or Wage Order 16, regulating Certain On-Site Occupations in the Construction, Drilling, Logging and Mining Industries, of the Industrial Welfare Commission, and the employees were hired with the understanding that their employment was limited to the duration of that project or undertaking.

**P10** (2) This chapter does not apply to employees who are employed in seasonal employment where the employees were hired with the understanding that their employment was seasonal and temporary.

**P11** (h) “Employee” means a person employed by an employer for at least 6 months of the 12 months preceding the date on which notice is required.
-/

/-!
## Choices made where the text is open

- "Substantially all" operations (relocation) and "substantial cessation" are left to the operationsRemoved flag; a person must decide how much is substantial.
- Relocation (e) refers to "a covered establishment", so I require the establishment to be covered. The header does not say so for isRelocation. Is that right?
- The exclusions in (g) say the chapter "does not apply"; I take that to mean those workers are not counted toward the 50 in a mass layoff.
- "At least 6 months of the 12 months" is read as 6 or more months.
- "Employer" (b) assumes the person is a "person" under Section 18, which is not in this section.
- Termination (f) has no header signature, so it is not modelled.
- Does "employs 75 or more persons" count all persons, or only "employees" (6+ months)? I count all persons, as the header does.
- Whether a relocation at a facility that is not a covered establishment counts: P07 says "in a covered establishment" but the function's description checks only removal and distance.
- Whether "6 months of the 12 months" is met by partial months; only whole-month counts are given.
-/

/-!
## Points a checker marked as unclear or missing

- P09 says the chapter 'does not apply where the closing or layoff is the result of' project completion. The code handles this by leaving project-limited hires out of the mass-layoff count rather than excluding the whole event. That is a fair reading of how the exclusion works.
- 'Termination' (P08) is not modelled, and 'substantially all' / 'substantial cessation' are each left as a single yes/no input.
-/

namespace CaliforniaLaw.LAB.S1400_5

/-- One person employed at the establishment. -/
structure Worker where
  /-- Months employed by the employer during the 12 months preceding the date notice is required (P11). -/
  monthsEmployedInPrior12 : Nat := 0
  /-- Separated from a position for lack of funds or lack of work during the 30-day period (P05, P06). -/
  laidOffInPeriod : Bool := false
  /-- Hired with the understanding that employment was seasonal and temporary (P10). -/
  seasonalHire : Bool := false
  /-- Employer is subject to Wage Order 11, 12 or 16, the closing or layoff results from completing a particular project, and the person was hired understanding employment lasted only for that project (P09). -/
  projectLimitedHire : Bool := false
  deriving DecidableEq, Repr

/-- An establishment, its owner, and a layoff or relocation event. -/
structure Case where
  /-- Largest number of persons employed at the facility, now or at any time in the preceding 12 months (P02). -/
  maxPersonsEmployedWithin12Months : Nat := 0
  /-- The facility is industrial or commercial (P02). -/
  isIndustrialOrCommercial : Bool := true
  /-- The person owns and operates the establishment, directly or indirectly (P03). -/
  ownsAndOperatesDirectlyOrIndirectly : Bool := false
  /-- The person is a parent corporation of a subsidiary that directly owns and operates the establishment (P04). -/
  parentOfOwningSubsidiary : Bool := false
  /-- Persons at the establishment during the 30-day period being examined (P06, P11). -/
  workers : List Worker := []
  /-- All or substantially all operations were removed to a different location (P07). -/
  operationsRemoved : Bool := false
  /-- Distance in miles to the new location (P07). -/
  distanceMiles : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the facility is a "covered establishment" (1 yes, 0 no) (P02). -/
/- (a) "'Covered establishment' means any industrial or commercial facility or part thereof that employs, or has
   employed within the preceding 12 months, 75 or more persons." -/
def isCoveredEstablishment (c : Case) : Nat :=
  if c.isIndustrialOrCommercial && Nat.ble 75 c.maxPersonsEmployedWithin12Months then 1 else 0

/-- Whether the person is an "employer" (1 yes, 0 no) (P03, P04). Assumes the person is a "person" under Section 18 and the establishment is covered; covered status is not rechecked here. -/
/- (b) "'Employer' means any person ... who directly or indirectly owns and operates a covered establishment.
   A parent corporation is an employer as to any covered establishment directly owned and operated by its
   corporate subsidiary." -/
def isEmployer (c : Case) : Nat :=
  if c.ownsAndOperatesDirectlyOrIndirectly || c.parentOfOwningSubsidiary then 1 else 0

/- (h) "'Employee' means a person employed by an employer for at least 6 months of the 12 months preceding the date
   on which notice is required." -/
def isEmployee (w : Worker) : Bool :=
  Nat.ble 6 w.monthsEmployedInPrior12

/- (c) "'Layoff' means a separation from a position for lack of funds or lack of work."
   (g) "This chapter does not apply" to project-limited hires (1) or seasonal hires (2): they are not counted. -/
def countedLayoffs (c : Case) : Nat :=
  (c.workers.filter fun w =>
    w.laidOffInPeriod && isEmployee w && !w.seasonalHire && !w.projectLimitedHire).length

/-- Whether there is a "mass layoff" (1 yes, 0 no): covered establishment, and 50 or more "employees" (6+ months of prior 12) laid off in the 30-day period, excluding seasonal and project-limited hires, who are outside the chapter (P06, P09, P10, P11). -/
/- (d) "'Mass layoff' means a layoff during any 30-day period of 50 or more employees at a covered establishment." -/
def isMassLayoff (c : Case) : Nat :=
  if isCoveredEstablishment c == 1 && Nat.ble 50 (countedLayoffs c) then 1 else 0

/-- Whether there is a "relocation" (1 yes, 0 no): all or substantially all operations moved 100 or more miles (P07). Does not cover notice duties. -/
/- (e) "'Relocation' means the removal of all or substantially all of the industrial or commercial operations in a
   covered establishment to a different location 100 miles or more away."
   Reading: the establishment must be covered. -/
def isRelocation (c : Case) : Nat :=
  if isCoveredEstablishment c == 1 && c.operationsRemoved && Nat.ble 100 c.distanceMiles then 1 else 0

/-- Helper for tests: n workers all laid off with the given months. -/
def laidOff (n months : Nat) : List Worker :=
  List.replicate n { monthsEmployedInPrior12 := months, laidOffInPeriod := true }

#guard isCoveredEstablishment { maxPersonsEmployedWithin12Months := 75 } == 1
#guard isCoveredEstablishment { maxPersonsEmployedWithin12Months := 74 } == 0
#guard isCoveredEstablishment { maxPersonsEmployedWithin12Months := 100, isIndustrialOrCommercial := false } == 0
#guard isEmployer { ownsAndOperatesDirectlyOrIndirectly := true } == 1
#guard isEmployer { parentOfOwningSubsidiary := true } == 1
#guard isEmployer {} == 0
#guard isMassLayoff { maxPersonsEmployedWithin12Months := 75, workers := laidOff 50 6 } == 1
#guard isMassLayoff { maxPersonsEmployedWithin12Months := 75, workers := laidOff 49 6 } == 0
#guard isMassLayoff { maxPersonsEmployedWithin12Months := 75, workers := laidOff 50 5 } == 0
#guard isMassLayoff { maxPersonsEmployedWithin12Months := 74, workers := laidOff 50 6 } == 0
#guard isMassLayoff { maxPersonsEmployedWithin12Months := 75, workers := laidOff 49 6 ++ [{ monthsEmployedInPrior12 := 6, laidOffInPeriod := true, seasonalHire := true }] } == 0
#guard isMassLayoff { maxPersonsEmployedWithin12Months := 75, workers := laidOff 49 6 ++ [{ monthsEmployedInPrior12 := 6, laidOffInPeriod := true, projectLimitedHire := true }] } == 0
#guard isMassLayoff { maxPersonsEmployedWithin12Months := 75, workers := laidOff 49 12 ++ [{ monthsEmployedInPrior12 := 12, laidOffInPeriod := false }] } == 0
#guard isRelocation { maxPersonsEmployedWithin12Months := 75, operationsRemoved := true, distanceMiles := 100 } == 1
#guard isRelocation { maxPersonsEmployedWithin12Months := 75, operationsRemoved := true, distanceMiles := 99 } == 0
#guard isRelocation { maxPersonsEmployedWithin12Months := 75, operationsRemoved := false, distanceMiles := 500 } == 0
#guard isRelocation { maxPersonsEmployedWithin12Months := 74, operationsRemoved := true, distanceMiles := 500 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly 75 persons (P02): 75 or more persons
#guard (isCoveredEstablishment {maxPersonsEmployedWithin12Months := 75} == 1)

-- 74 persons (P02): below 75
#guard (isCoveredEstablishment {maxPersonsEmployedWithin12Months := 74} == 0)

-- 76 persons (P02): above 75
#guard (isCoveredEstablishment {maxPersonsEmployedWithin12Months := 76} == 1)

-- not industrial or commercial (P02): must be an industrial or commercial facility
#guard (isCoveredEstablishment {maxPersonsEmployedWithin12Months := 200, isIndustrialOrCommercial := false} == 0)

-- owner-operator is employer (P03): directly or indirectly owns and operates
#guard (isEmployer {maxPersonsEmployedWithin12Months := 100, ownsAndOperatesDirectlyOrIndirectly := true} == 1)

-- parent of owning subsidiary is employer (P04): parent corporation is employer for subsidiary's establishment
#guard (isEmployer {maxPersonsEmployedWithin12Months := 100, parentOfOwningSubsidiary := true} == 1)

-- neither owner nor parent (P03 P04): no basis for employer status
#guard (isEmployer {maxPersonsEmployedWithin12Months := 100} == 0)

-- 50 eligible employees laid off (P06 P11): 50 or more employees (6 of prior 12 months) laid off in 30 days
#guard (isMassLayoff {maxPersonsEmployedWithin12Months := 100, ownsAndOperatesDirectlyOrIndirectly := true, workers := List.replicate 50 ({monthsEmployedInPrior12 := 6, laidOffInPeriod := true} : Worker)} == 1)

-- 49 employees laid off (P06): fewer than 50
#guard (isMassLayoff {maxPersonsEmployedWithin12Months := 100, ownsAndOperatesDirectlyOrIndirectly := true, workers := List.replicate 49 ({monthsEmployedInPrior12 := 6, laidOffInPeriod := true} : Worker)} == 0)

-- 51 employees laid off (P06): more than 50
#guard (isMassLayoff {maxPersonsEmployedWithin12Months := 100, ownsAndOperatesDirectlyOrIndirectly := true, workers := List.replicate 51 ({monthsEmployedInPrior12 := 12, laidOffInPeriod := true} : Worker)} == 1)

-- 50 laid off but only 5 months each (P06 P11): not employees: under 6 of 12 months
#guard (isMassLayoff {maxPersonsEmployedWithin12Months := 100, ownsAndOperatesDirectlyOrIndirectly := true, workers := List.replicate 50 ({monthsEmployedInPrior12 := 5, laidOffInPeriod := true} : Worker)} == 0)

-- 49 eligible plus one 5-month worker (P06 P11): only 49 count as employees
#guard (isMassLayoff {maxPersonsEmployedWithin12Months := 100, ownsAndOperatesDirectlyOrIndirectly := true, workers := List.replicate 49 ({monthsEmployedInPrior12 := 6, laidOffInPeriod := true} : Worker) ++ [({monthsEmployedInPrior12 := 5, laidOffInPeriod := true} : Worker)]} == 0)

-- 49 eligible plus one seasonal hire (P06 P10): seasonal temporary hires are outside the chapter
#guard (isMassLayoff {maxPersonsEmployedWithin12Months := 100, ownsAndOperatesDirectlyOrIndirectly := true, workers := List.replicate 49 ({monthsEmployedInPrior12 := 6, laidOffInPeriod := true} : Worker) ++ [({monthsEmployedInPrior12 := 6, laidOffInPeriod := true, seasonalHire := true} : Worker)]} == 0)

-- 49 eligible plus one project-limited hire (P06 P09): project-limited hires are outside the chapter
#guard (isMassLayoff {maxPersonsEmployedWithin12Months := 100, ownsAndOperatesDirectlyOrIndirectly := true, workers := List.replicate 49 ({monthsEmployedInPrior12 := 6, laidOffInPeriod := true} : Worker) ++ [({monthsEmployedInPrior12 := 6, laidOffInPeriod := true, projectLimitedHire := true} : Worker)]} == 0)

-- 50 employees present but not laid off (P05 P06): no layoff
#guard (isMassLayoff {maxPersonsEmployedWithin12Months := 100, ownsAndOperatesDirectlyOrIndirectly := true, workers := List.replicate 50 ({monthsEmployedInPrior12 := 6, laidOffInPeriod := false} : Worker)} == 0)

-- 50 laid off at uncovered establishment (P02 P06): mass layoff must be at a covered establishment
#guard (isMassLayoff {maxPersonsEmployedWithin12Months := 74, ownsAndOperatesDirectlyOrIndirectly := true, workers := List.replicate 50 ({monthsEmployedInPrior12 := 6, laidOffInPeriod := true} : Worker)} == 0)

-- moved exactly 100 miles (P07): 100 miles or more
#guard (isRelocation {maxPersonsEmployedWithin12Months := 100, operationsRemoved := true, distanceMiles := 100} == 1)

-- moved 99 miles (P07): under 100 miles
#guard (isRelocation {maxPersonsEmployedWithin12Months := 100, operationsRemoved := true, distanceMiles := 99} == 0)

-- moved 101 miles (P07): over 100 miles
#guard (isRelocation {maxPersonsEmployedWithin12Months := 100, operationsRemoved := true, distanceMiles := 101} == 1)

-- operations not removed (P07): requires removal of all or substantially all operations
#guard (isRelocation {maxPersonsEmployedWithin12Months := 100, operationsRemoved := false, distanceMiles := 300} == 0)

-- audit 1 case 0 (whole section): The person owns and operates the establishment, so P03 is met. The isEmployer function is defined to assume the establishment is covered without rechecking it, so the headcount of 74 does not change the result, and isEmployer is 1, not 0.
#guard !(isEmployer { ownsAndOperatesDirectlyOrIndirectly := true, maxPersonsEmployedWithin12Months := 74 } == 0)

-- audit 1 case 1 (whole section): Under P04 a parent of the owning subsidiary is an employer. Covered status is assumed for this function, so the headcount of 10 does not matter, and the result is 1.
#guard !(isEmployer { parentOfOwningSubsidiary := true, maxPersonsEmployedWithin12Months := 10 } == 0)

end CaliforniaLaw.LAB.S1400_5
