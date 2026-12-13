/-!
# Labor Code § 1102.61

Status: **passed**

## The law

Stats. 2017, Ch. 460, Sec. 3 (SB 306, 2017-18 session). In force from 2018-01-01.

**P01** In any civil action or administrative proceeding brought pursuant to Section 1102.5, an employee may petition the superior court in any county wherein the violation in question is alleged to have occurred, or wherein the person resides or transacts business, for appropriate temporary or preliminary injunctive relief as set forth in Section 1102.62.
-/

/-!
## Choices made where the text is open

- "wherein the person resides or transacts business": "the person" is not identified in the text. I took it to be the person the petition is against (as the header says).
- "alleged to have occurred": I treat the alleged violation counties as given facts without checking whether the allegation is made in good faith.
-/

/-!
## Points a checker marked as unclear or missing

- 'the person' has no antecedent in the section. The code reads it as the person the petition is against, which is a fair reading.
- a civil action and an administrative proceeding are merged into one flag. Either one suffices, so no answer changes.
-/

namespace CaliforniaLaw.LAB.S1102_61

/-- A petition for temporary or preliminary injunctive relief (P01). -/
structure Case where
  /-- A civil action or administrative proceeding brought under Labor Code 1102.5 exists (P01). -/
  actionUnder1102_5Exists : Bool := false
  /-- The petitioner is an employee (P01). -/
  petitionerIsEmployee : Bool := false
  /-- Counties where the violation is alleged to have occurred (P01). -/
  violationCounties : List String := []
  /-- Counties where the person (the one the petition is against) resides (P01). -/
  personResidenceCounties : List String := []
  /-- Counties where that person transacts business (P01). -/
  personBusinessCounties : List String := []
  /-- County of the superior court where the petition is filed (P01). -/
  filingCounty : String := ""
  deriving DecidableEq, Repr

/-- 1 if the employee may petition the superior court of the filing county for temporary or preliminary injunctive relief (action exists, petitioner is an employee, and filing county is a county of the violation, residence or business of the person); else 0. Does NOT cover whether relief is granted (Section 1102.62). -/
-- "In any civil action or administrative proceeding brought pursuant to Section 1102.5, an
-- employee may petition the superior court in any county wherein the violation in question is
-- alleged to have occurred, or wherein the person resides or transacts business, for
-- appropriate temporary or preliminary injunctive relief as set forth in Section 1102.62."
def mayPetitionInCounty (c : Case) : Nat :=
  if c.actionUnder1102_5Exists && c.petitionerIsEmployee &&
     (c.violationCounties.contains c.filingCounty ||
      c.personResidenceCounties.contains c.filingCounty ||
      c.personBusinessCounties.contains c.filingCounty) then 1 else 0

#guard mayPetitionInCounty {} == 0
#guard mayPetitionInCounty { actionUnder1102_5Exists := true, petitionerIsEmployee := true,violationCounties := ["Alameda"], filingCounty := "Alameda" } == 1
#guard mayPetitionInCounty { actionUnder1102_5Exists := true, petitionerIsEmployee := true,personResidenceCounties := ["Kern"], filingCounty := "Kern" } == 1
#guard mayPetitionInCounty { actionUnder1102_5Exists := true, petitionerIsEmployee := true,personBusinessCounties := ["Fresno", "Napa"], filingCounty := "Napa" } == 1
#guard mayPetitionInCounty { actionUnder1102_5Exists := true, petitionerIsEmployee := true,violationCounties := ["Alameda"], filingCounty := "Marin" } == 0
#guard mayPetitionInCounty { actionUnder1102_5Exists := false, petitionerIsEmployee := true,violationCounties := ["Alameda"], filingCounty := "Alameda" } == 0
#guard mayPetitionInCounty { actionUnder1102_5Exists := true, petitionerIsEmployee := false,violationCounties := ["Alameda"], filingCounty := "Alameda" } == 0
#guard mayPetitionInCounty { actionUnder1102_5Exists := true, petitionerIsEmployee := true,filingCounty := "Alameda" } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- filed in violation county (P01): county where violation alleged to have occurred
#guard (mayPetitionInCounty {actionUnder1102_5Exists := true, petitionerIsEmployee := true, violationCounties := ["Fresno"], filingCounty := "Fresno"} == 1)

-- filed in residence county (P01): county where the person resides
#guard (mayPetitionInCounty {actionUnder1102_5Exists := true, petitionerIsEmployee := true, violationCounties := ["Fresno"], personResidenceCounties := ["Kern"], filingCounty := "Kern"} == 1)

-- filed in business county (P01): county where the person transacts business
#guard (mayPetitionInCounty {actionUnder1102_5Exists := true, petitionerIsEmployee := true, violationCounties := ["Fresno"], personBusinessCounties := ["Marin", "Napa"], filingCounty := "Napa"} == 1)

-- filed in unrelated county (P01): not a listed county
#guard (mayPetitionInCounty {actionUnder1102_5Exists := true, petitionerIsEmployee := true, violationCounties := ["Fresno"], personResidenceCounties := ["Kern"], personBusinessCounties := ["Napa"], filingCounty := "Yolo"} == 0)

-- no 1102.5 action (P01): only in an action or proceeding brought under 1102.5
#guard (mayPetitionInCounty {actionUnder1102_5Exists := false, petitionerIsEmployee := true, violationCounties := ["Fresno"], filingCounty := "Fresno"} == 0)

-- petitioner not employee (P01): an employee may petition
#guard (mayPetitionInCounty {actionUnder1102_5Exists := true, petitionerIsEmployee := false, violationCounties := ["Fresno"], filingCounty := "Fresno"} == 0)

-- neither action nor employee (P01): both conditions missing
#guard (mayPetitionInCounty {violationCounties := ["Fresno"], filingCounty := "Fresno"} == 0)

-- all lists empty (P01): no qualifying county
#guard (mayPetitionInCounty {actionUnder1102_5Exists := true, petitionerIsEmployee := true, filingCounty := "Fresno"} == 0)

-- county in all three lists (P01): qualifies on any ground
#guard (mayPetitionInCounty {actionUnder1102_5Exists := true, petitionerIsEmployee := true, violationCounties := ["Kern"], personResidenceCounties := ["Kern"], personBusinessCounties := ["Kern"], filingCounty := "Kern"} == 1)

-- second violation county (P01): any county where violation alleged
#guard (mayPetitionInCounty {actionUnder1102_5Exists := true, petitionerIsEmployee := true, violationCounties := ["Fresno", "Tulare"], filingCounty := "Tulare"} == 1)

-- residence county but not employee (P01): petitioner must be employee
#guard (mayPetitionInCounty {actionUnder1102_5Exists := true, petitionerIsEmployee := false, personResidenceCounties := ["Kern"], filingCounty := "Kern"} == 0)

-- business county but no action (P01): action under 1102.5 needed
#guard (mayPetitionInCounty {actionUnder1102_5Exists := false, petitionerIsEmployee := true, personBusinessCounties := ["Napa"], filingCounty := "Napa"} == 0)

end CaliforniaLaw.LAB.S1102_61
