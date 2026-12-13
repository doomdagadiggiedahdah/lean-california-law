/-!
# Vehicle Code § 23500

Status: **passed**

## The law

Stats. 1998, Ch. 118, Sec. 84 (SB 1186, 1997-98 session). In force from 1999-07-01.

**P01** This chapter applies to the imposition of penalties and sanctions by the courts on persons who were less than 21 years of age at the time of the commission of the driving while under the influence offenses described in Chapter 12 (commencing with Section 23100) of Division 11.
-/

namespace CaliforniaLaw.VEH.S23500

/-- Facts about one person sanctioned for a DUI offense (VEH 23500). -/
structure Case where
  /-- The person's age in whole years at the time of committing the offense (P01). -/
  ageAtOffenseYears : Nat := 0
  /-- The offense is a driving-under-the-influence offense described in Chapter 12 (commencing with Section 23100) of Division 11 (P01). -/
  isChapter12DuiOffense : Bool := false
  /-- The penalty or sanction is imposed by a court (P01). -/
  imposedByCourt : Bool := false
  deriving DecidableEq, Repr

/-- True if this chapter applies to the penalties and sanctions in the case (P01). -/
-- "This chapter applies to the imposition of penalties and sanctions by the courts on
-- persons who were less than 21 years of age at the time of the commission of the driving
-- while under the influence offenses described in Chapter 12."
def chapterApplies (c : Case) : Bool :=
  decide (c.ageAtOffenseYears < 21) && c.isChapter12DuiOffense && c.imposedByCourt

#guard chapterApplies { ageAtOffenseYears := 20, isChapter12DuiOffense := true, imposedByCourt := true }
#guard !(chapterApplies { ageAtOffenseYears := 21, isChapter12DuiOffense := true, imposedByCourt := true })
#guard chapterApplies { ageAtOffenseYears := 0, isChapter12DuiOffense := true, imposedByCourt := true }
#guard !(chapterApplies { ageAtOffenseYears := 22, isChapter12DuiOffense := true, imposedByCourt := true })
#guard !(chapterApplies { ageAtOffenseYears := 20, isChapter12DuiOffense := false, imposedByCourt := true })
#guard !(chapterApplies { ageAtOffenseYears := 20, isChapter12DuiOffense := true, imposedByCourt := false })
#guard !(chapterApplies {})
#guard chapterApplies { ageAtOffenseYears := 18, isChapter12DuiOffense := true, imposedByCourt := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- age 20, DUI, court (P01): less than 21 at time of offense
#guard (chapterApplies {ageAtOffenseYears := 20, isChapter12DuiOffense := true, imposedByCourt := true} == true)

-- age exactly 21 (P01): must be less than 21
#guard (chapterApplies {ageAtOffenseYears := 21, isChapter12DuiOffense := true, imposedByCourt := true} == false)

-- age 22 (P01): not under 21
#guard (chapterApplies {ageAtOffenseYears := 22, isChapter12DuiOffense := true, imposedByCourt := true} == false)

-- age 19 (P01): under 21
#guard (chapterApplies {ageAtOffenseYears := 19, isChapter12DuiOffense := true, imposedByCourt := true} == true)

-- age 17 (P01): under 21
#guard (chapterApplies {ageAtOffenseYears := 17, isChapter12DuiOffense := true, imposedByCourt := true} == true)

-- age 0 (P01): under 21
#guard (chapterApplies {ageAtOffenseYears := 0, isChapter12DuiOffense := true, imposedByCourt := true} == true)

-- age 20, not a Chapter 12 offense (P01): must be a Chapter 12 DUI offense
#guard (chapterApplies {ageAtOffenseYears := 20, isChapter12DuiOffense := false, imposedByCourt := true} == false)

-- age 20, not imposed by court (P01): chapter covers penalties imposed by the courts
#guard (chapterApplies {ageAtOffenseYears := 20, isChapter12DuiOffense := true, imposedByCourt := false} == false)

-- age 20, neither offense nor court (P01): missing offense and court
#guard (chapterApplies {ageAtOffenseYears := 20} == false)

-- age 25 (P01): not under 21
#guard (chapterApplies {ageAtOffenseYears := 25, isChapter12DuiOffense := true, imposedByCourt := true} == false)

-- age 21, not offense (P01): fails age and offense
#guard (chapterApplies {ageAtOffenseYears := 21, isChapter12DuiOffense := false, imposedByCourt := true} == false)

-- age 18, DUI, not court (P01): not imposed by a court
#guard (chapterApplies {ageAtOffenseYears := 18, isChapter12DuiOffense := true, imposedByCourt := false} == false)

end CaliforniaLaw.VEH.S23500
