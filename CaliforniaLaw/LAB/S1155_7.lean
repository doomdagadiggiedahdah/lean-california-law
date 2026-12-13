/-!
# Labor Code § 1155.7

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** Nothing in this chapter shall be construed to apply or be applicable to any labor organization in its representation of workers who are not agricultural employees.

**P02** Any such labor organization shall continue to be governed in its intrastate activities for nonagricultural workers by Section 923 and applicable judicial precedents.
-/

/-!
## Choices made where the text is open

- P02 governs only intrastate activity for non-agricultural workers; the text does not say what governs interstate activity. Modelled as: not governed by Section 923 through this section.
- For a party that is not a labor organization, the section is silent; chapterApplies returns true (this section does not exclude it). Please confirm.
- "applicable judicial precedents" cannot be modelled; only the Section 923 link is.
- Whether `chapterApplies` is true for a labor organization representing agricultural employees: P01 only says the chapter does not apply to non-agricultural representation; it does not itself say the chapter applies to agricultural representation.
- Whether `chapterApplies` is true or false for a party that is not a labor organization: P01 says nothing about such parties.
-/

/-!
## Points a checker marked as unclear or missing

- for a party that is not a labor organization, chapterApplies returns true, meaning this section does not exclude it. That is a fair 'section says nothing' default.
-/

namespace CaliforniaLaw.LAB.S1155_7

/-- Facts about a labor organization's activity (LAB 1155.7). -/
structure Case where
  /-- P01: the party is a labor organization. -/
  isLaborOrganization : Bool := true
  /-- P01: the workers it is representing are agricultural employees. -/
  representsAgriculturalEmployees : Bool := false
  /-- P02: the activity in question is intrastate activity. -/
  isIntrastateActivity : Bool := true
  deriving DecidableEq, Repr

/-- Whether the chapter applies to the labor organization in its representation of these workers (P01). Does NOT cover other law. -/
-- "Nothing in this chapter shall be construed to apply or be applicable to any labor
-- organization in its representation of workers who are not agricultural employees."
-- Reading: the chapter is switched off only for a labor organization representing
-- non-agricultural workers. Anyone else: this section says nothing, so true.
def chapterApplies (c : Case) : Bool :=
  !(c.isLaborOrganization && !c.representsAgriculturalEmployees)

/-- Whether the labor organization is governed by Section 923 and applicable judicial precedents for this activity (P02). Does NOT cover agricultural workers. -/
-- "Any such labor organization shall continue to be governed in its intrastate activities
-- for nonagricultural workers by Section 923 and applicable judicial precedents."
-- "Any such" = a labor organization representing non-agricultural workers.
def governedBySection923 (c : Case) : Bool :=
  c.isLaborOrganization && !c.representsAgriculturalEmployees && c.isIntrastateActivity

#guard chapterApplies ({} : Case) = false
#guard chapterApplies ({ representsAgriculturalEmployees := true } : Case) = true
#guard chapterApplies ({ isLaborOrganization := false } : Case) = true
#guard chapterApplies ({ isIntrastateActivity := false } : Case) = false
#guard governedBySection923 ({} : Case) = true
#guard governedBySection923 ({ representsAgriculturalEmployees := true } : Case) = false
#guard governedBySection923 ({ isIntrastateActivity := false } : Case) = false
#guard governedBySection923 ({ isLaborOrganization := false } : Case) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- non-ag representation, defaults: chapter does not apply (P01): chapter not construed to apply to a labor organization representing non-agricultural workers
#guard (chapterApplies {} == false)

-- non-ag representation, explicit facts: chapter does not apply (P01): P01 exclusion
#guard (chapterApplies {isLaborOrganization := true, representsAgriculturalEmployees := false, isIntrastateActivity := true} == false)

-- non-ag representation, interstate: chapter still does not apply (P01): P01 has no intrastate limit
#guard (chapterApplies {isLaborOrganization := true, representsAgriculturalEmployees := false, isIntrastateActivity := false} == false)

-- non-ag intrastate, defaults: governed by 923 (P02): such labor organization continues to be governed in intrastate activities for nonagricultural workers by Section 923
#guard (governedBySection923 {} == true)

-- non-ag intrastate, explicit: governed by 923 (P01 P02): P02
#guard (governedBySection923 {isLaborOrganization := true, representsAgriculturalEmployees := false, isIntrastateActivity := true} == true)

-- non-ag interstate: P02 does not reach (P02): P02 covers only intrastate activities
#guard (governedBySection923 {isLaborOrganization := true, representsAgriculturalEmployees := false, isIntrastateActivity := false} == false)

-- agricultural workers: P02 does not reach (P02): P02 covers only nonagricultural workers
#guard (governedBySection923 {isLaborOrganization := true, representsAgriculturalEmployees := true, isIntrastateActivity := true} == false)

-- agricultural and interstate: P02 does not reach (P02): neither condition of P02 met
#guard (governedBySection923 {isLaborOrganization := true, representsAgriculturalEmployees := true, isIntrastateActivity := false} == false)

-- not a labor organization: P02 does not reach (P01 P02): P02 speaks of any such labor organization
#guard (governedBySection923 {isLaborOrganization := false, representsAgriculturalEmployees := false, isIntrastateActivity := true} == false)

-- not a labor organization, interstate (P02): no condition of P02 met
#guard (governedBySection923 {isLaborOrganization := false, representsAgriculturalEmployees := false, isIntrastateActivity := false} == false)

-- combined: non-ag intrastate excluded from chapter and governed by 923 (P01 P02): both pieces together
#guard ((!chapterApplies {} && governedBySection923 {}) == true)

-- combined: non-ag interstate excluded from chapter, not governed via P02 (P01 P02): P01 exclusion regardless; P02 intrastate only
#guard ((!chapterApplies {isIntrastateActivity := false} && !governedBySection923 {isIntrastateActivity := false}) == true)

end CaliforniaLaw.LAB.S1155_7
