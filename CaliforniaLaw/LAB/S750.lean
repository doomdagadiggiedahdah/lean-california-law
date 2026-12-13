/-!
# Labor Code § 750

Status: **passed**

## The law

Stats. 1995, Ch. 903, Sec. 1 (AB 739, 1995-96 session). In force from 1996-01-01.

**P01** (a) Except as otherwise provided in this chapter, no employee may be employed for a period that exceeds eight hours within any 24-hour period and the hours of employment of any workday shall be consecutive, excluding intermissions for meals, for all persons who are employed or engaged in work in any of the following:

**P02** (1) Underground mines.
(2) Smelters and plants for the reduction or refining of ores or metals.

**P03** (b) No provision of this chapter applies to quarries or other operations for the extraction of nonmetallic minerals, including, but not limited to, sand, gravel, and rock.

**P04** (c) No provision of this chapter applies to an employee who is employed in an executive, administrative, or professional capacity, or employed as an outside salesperson.
-/

/-!
## Choices made where the text is open

- "Except as otherwise provided in this chapter": I assumed that when another provision provides otherwise (header flag), this section sets no limit and no consecutive-hours rule. A provision might change only part of the rule. Which part is left to a person.
- The limit is eight hours "within any 24-hour period", with no stated start point for the period. I model only the 480-minute cap.
- "Executive, administrative, or professional capacity" and "outside salesperson" are not defined in this section. The header flags are taken as given.
- Underground mine or smelter employee for whom another provision of the chapter "otherwise provides": the section does not say what limit (if any) then applies, so the result of maxMinutesIn24Hours / hoursMustBeConsecutive is not fixed by this section's words.
-/

/-!
## Points a checker marked as unclear or missing

- 'Except as otherwise provided in this chapter' (P01) is modelled as one flag that removes both the hour limit and the consecutive-hours rule. The rest of the chapter is not in the file.
- The code gives the limit (480 minutes) and says hours must be consecutive. It never takes actual hours worked or break types as input, so it cannot itself decide whether a violation happened. Exactly 480 minutes is correctly at the limit, because the text says 'exceeds eight hours'.
-/

namespace CaliforniaLaw.LAB.S750

/-- Kind of work place (P01-P03). -/
inductive Workplace where
  /-- Underground mine (P02). -/
  | undergroundMine
  /-- Smelter or plant for the reduction or refining of ores or metals (P02). -/
  | smelterOrOreRefining
  /-- Quarry or other operation for extracting nonmetallic minerals such as sand, gravel and rock (P03). -/
  | quarryOrNonmetallicExtraction
  /-- Any other work place. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one employee (LAB 750). -/
structure Case where
  /-- Where the employee is employed or engaged in work (P01-P03). -/
  workplace : Workplace := Workplace.other
  /-- True if the employee is employed in an executive, administrative or professional capacity (P04). -/
  executiveAdministrativeOrProfessional : Bool := false
  /-- True if the employee is employed as an outside salesperson (P04). -/
  outsideSalesperson : Bool := false
  /-- True if another provision of this chapter provides otherwise for the employee (P01). -/
  otherwiseProvidedInChapter : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the section applies to the employee at all.
(b) "No provision of this chapter applies to quarries or other operations for the extraction of
nonmetallic minerals" and (c) "No provision of this chapter applies to an employee who is employed
in an executive, administrative, or professional capacity, or employed as an outside salesperson."
Only underground mines and smelters/refiners are covered by (a). -/
def covered (c : Case) : Bool :=
  !c.executiveAdministrativeOrProfessional && !c.outsideSalesperson &&
  !c.otherwiseProvidedInChapter &&
  (match c.workplace with
   | Workplace.undergroundMine => true
   | Workplace.smelterOrOreRefining => true
   | Workplace.quarryOrNonmetallicExtraction => false
   | Workplace.other => false)

/-- The most minutes the employee may be employed within any 24-hour period under this section. `none` means this section sets no limit for the employee. It does NOT cover pay or overtime. -/
-- P01: "Except as otherwise provided in this chapter, no employee may be employed for a period that
-- exceeds eight hours within any 24-hour period ... in any of the following: (1) Underground mines.
-- (2) Smelters and plants for the reduction or refining of ores or metals."
-- Eight hours = 480 minutes.
def maxMinutesIn24Hours (c : Case) : Option Nat :=
  if covered c then some 480 else none

/-- True if the hours of employment of a workday must be consecutive, excluding intermissions for meals. It does NOT cover how long meal breaks must be. -/
-- P01: "the hours of employment of any workday shall be consecutive, excluding intermissions for
-- meals, for all persons who are employed or engaged in work in any of the following"
def hoursMustBeConsecutive (c : Case) : Bool :=
  covered c

#guard maxMinutesIn24Hours { workplace := Workplace.undergroundMine } == some 480
#guard maxMinutesIn24Hours { workplace := Workplace.smelterOrOreRefining } == some 480
#guard maxMinutesIn24Hours { workplace := Workplace.other } == none
#guard maxMinutesIn24Hours { workplace := Workplace.quarryOrNonmetallicExtraction } == none
#guard maxMinutesIn24Hours { workplace := Workplace.undergroundMine, executiveAdministrativeOrProfessional := true } == none
#guard maxMinutesIn24Hours { workplace := Workplace.undergroundMine, outsideSalesperson := true } == none
#guard maxMinutesIn24Hours { workplace := Workplace.undergroundMine, otherwiseProvidedInChapter := true } == none
#guard hoursMustBeConsecutive { workplace := Workplace.smelterOrOreRefining } == true
#guard hoursMustBeConsecutive { workplace := Workplace.quarryOrNonmetallicExtraction } == false
#guard hoursMustBeConsecutive { workplace := Workplace.undergroundMine, outsideSalesperson := true } == false
#guard hoursMustBeConsecutive {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- underground mine limit (P01 P02): eight hours = 480 minutes in 24 hours
#guard (maxMinutesIn24Hours {workplace := Workplace.undergroundMine} == some 480)

-- smelter limit (P01 P02): eight hours = 480 minutes
#guard (maxMinutesIn24Hours {workplace := Workplace.smelterOrOreRefining} == some 480)

-- quarry no limit (P03): chapter does not apply to quarries
#guard (maxMinutesIn24Hours {workplace := Workplace.quarryOrNonmetallicExtraction} == (none : Option Nat))

-- other workplace no limit (P01): only listed workplaces covered
#guard (maxMinutesIn24Hours {workplace := Workplace.other} == (none : Option Nat))

-- mine executive (P04): executive/admin/professional exempt
#guard (maxMinutesIn24Hours {workplace := Workplace.undergroundMine, executiveAdministrativeOrProfessional := true} == (none : Option Nat))

-- smelter outside salesperson (P04): outside salesperson exempt
#guard (maxMinutesIn24Hours {workplace := Workplace.smelterOrOreRefining, outsideSalesperson := true} == (none : Option Nat))

-- mine executive with other chapter provision (P01 P04): no provision of the chapter applies to executives
#guard (maxMinutesIn24Hours {workplace := Workplace.undergroundMine, executiveAdministrativeOrProfessional := true, otherwiseProvidedInChapter := true} == (none : Option Nat))

-- other workplace with other chapter provision (P01): this section sets no limit outside listed workplaces
#guard (maxMinutesIn24Hours {workplace := Workplace.other, otherwiseProvidedInChapter := true} == (none : Option Nat))

-- mine consecutive (P01 P02): workday hours consecutive excluding meals
#guard (hoursMustBeConsecutive {workplace := Workplace.undergroundMine} == true)

-- smelter consecutive (P01 P02): listed workplace
#guard (hoursMustBeConsecutive {workplace := Workplace.smelterOrOreRefining} == true)

-- quarry not consecutive (P03): chapter inapplicable to quarries
#guard (hoursMustBeConsecutive {workplace := Workplace.quarryOrNonmetallicExtraction} == false)

-- other not consecutive (P01): not a listed workplace
#guard (hoursMustBeConsecutive {workplace := Workplace.other} == false)

-- mine outside salesperson consecutive (P04): outside salesperson exempt
#guard (hoursMustBeConsecutive {workplace := Workplace.undergroundMine, outsideSalesperson := true} == false)

-- smelter professional consecutive (P04): professional exempt
#guard (hoursMustBeConsecutive {workplace := Workplace.smelterOrOreRefining, executiveAdministrativeOrProfessional := true} == false)

-- quarry executive (P03 P04): both exclusions
#guard (maxMinutesIn24Hours {workplace := Workplace.quarryOrNonmetallicExtraction, executiveAdministrativeOrProfessional := true} == (none : Option Nat))

end CaliforniaLaw.LAB.S750
