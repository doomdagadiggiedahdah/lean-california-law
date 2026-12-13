/-!
# Labor Code § 1307

Status: **passed**

## The law

Stats. 1965, Ch. 157. In force from between 1965-01-01 and 1967-01-01 (exact day not in files).

**P01** All minors coming within the provisions of Division 9 (commencing with Section 10501) of the Education Code shall be placed or delivered into the custody of the school district authorities of the county or city in which they are found illegally at work.
-/

/-!
## Choices made where the text is open

- P01: the section does not say who must do the placing, or whether this applies when the minor is lawfully at work. I read the duty as applying whenever both header facts are true.
-/

/-!
## Points a checker marked as unclear or missing

- The facts do not say which district is the custodian: the school district authorities of the county or city where the minor was found. This does not affect the yes/no answer.
-/

namespace CaliforniaLaw.LAB.S1307

/-- Facts about a minor (P01). -/
structure Case where
  /-- The minor comes within Division 9 (commencing with Section 10501) of the Education Code (P01). -/
  withinEducationCodeDivision9 : Bool := false
  /-- The minor is found illegally at work (P01). -/
  foundIllegallyAtWork : Bool := false
  deriving DecidableEq, Repr

/-- True if the minor must be placed or delivered into the custody of the school district authorities of the county or city where found (P01). Does not cover which district. -/
-- P01: "All minors coming within the provisions of Division 9 (commencing with Section 10501) of the Education
-- Code shall be placed or delivered into the custody of the school district authorities of the county or city
-- in which they are found illegally at work."
def mustPlaceWithSchoolDistrict (c : Case) : Bool :=
  c.withinEducationCodeDivision9 && c.foundIllegallyAtWork

#guard mustPlaceWithSchoolDistrict { withinEducationCodeDivision9 := true, foundIllegallyAtWork := true } == true
#guard mustPlaceWithSchoolDistrict { withinEducationCodeDivision9 := true } == false
#guard mustPlaceWithSchoolDistrict { foundIllegallyAtWork := true } == false
#guard mustPlaceWithSchoolDistrict {} == false
#guard mustPlaceWithSchoolDistrict { withinEducationCodeDivision9 := false, foundIllegallyAtWork := false } == false
#guard mustPlaceWithSchoolDistrict { withinEducationCodeDivision9 := true, foundIllegallyAtWork := false } == false
#guard mustPlaceWithSchoolDistrict { withinEducationCodeDivision9 := false, foundIllegallyAtWork := true } == false
#guard mustPlaceWithSchoolDistrict { withinEducationCodeDivision9 := true, foundIllegallyAtWork := true } != false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- covered minor found illegally at work (P01): shall be placed with school district authorities
#guard (mustPlaceWithSchoolDistrict { withinEducationCodeDivision9 := true, foundIllegallyAtWork := true } == true)

-- covered minor, not at work illegally (P01): must be found illegally at work
#guard (mustPlaceWithSchoolDistrict { withinEducationCodeDivision9 := true } == false)

-- illegally at work, not within Division 9 (P01): only minors within Division 9
#guard (mustPlaceWithSchoolDistrict { foundIllegallyAtWork := true } == false)

-- neither (P01): no condition met
#guard (mustPlaceWithSchoolDistrict {} == false)

-- both, decide form (P01): both conditions
#guard (decide (mustPlaceWithSchoolDistrict { withinEducationCodeDivision9 := true, foundIllegallyAtWork := true } = true))

-- covered only, explicit false (P01): not illegally at work
#guard (mustPlaceWithSchoolDistrict { withinEducationCodeDivision9 := true, foundIllegallyAtWork := false } == false)

-- at work only, explicit false (P01): not within Division 9
#guard (mustPlaceWithSchoolDistrict { withinEducationCodeDivision9 := false, foundIllegallyAtWork := true } == false)

-- both explicit false (P01): no condition met
#guard (mustPlaceWithSchoolDistrict { withinEducationCodeDivision9 := false, foundIllegallyAtWork := false } == false)

-- both vs covered only differ (P01): being found illegally at work matters
#guard (mustPlaceWithSchoolDistrict { withinEducationCodeDivision9 := true, foundIllegallyAtWork := true } != mustPlaceWithSchoolDistrict { withinEducationCodeDivision9 := true })

-- both vs at work only differ (P01): Division 9 coverage matters
#guard (mustPlaceWithSchoolDistrict { withinEducationCodeDivision9 := true, foundIllegallyAtWork := true } != mustPlaceWithSchoolDistrict { foundIllegallyAtWork := true })

-- covered only, negated (P01): not found illegally at work
#guard (!(mustPlaceWithSchoolDistrict { withinEducationCodeDivision9 := true }))

-- both, plain (P01): both conditions
#guard (mustPlaceWithSchoolDistrict { withinEducationCodeDivision9 := true, foundIllegallyAtWork := true })

end CaliforniaLaw.LAB.S1307
