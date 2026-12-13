/-!
# Labor Code § 1296

Status: **passed**

## The law

Stats. 1995, Ch. 91, Sec. 106 (SB 975, 1995-96 session). In force from 1996-01-01.

**P01** The Division of Labor Standards Enforcement may, after a hearing, determine whether any particular trade, process of manufacture, or occupation, in which the employment of minors is not already forbidden by law, or whether any particular method of carrying on the trade, process of manufacture, or occupation is sufficiently dangerous to the lives or limbs or injurious to the health or morals of minors to justify their exclusion therefrom.

**P02** No minor shall be employed or permitted to work in any occupation thus determined to be dangerous or injurious to minors.

**P03** Any determination hereunder may be reviewed by the superior court.
-/

/-!
## Choices made where the text is open

- If employment in the occupation is already forbidden by other law, the Division's power in P01 does not apply, so this section is read as not forbidding it (it adds nothing). Please confirm.
- A determination the superior court set aside is treated as no determination. What happens while review is pending, or if the court only modifies it? The header has no fact for this.
- "After a hearing" is taken as a required condition for a valid determination.
-/

/-!
## Points a checker marked as unclear or missing

- A determination set aside by the superior court on review (P03) is treated as no determination. The section only says determinations may be reviewed, so this is a fair reading.
- If employment of minors was already forbidden by other law, the code says this section does not forbid it (the other law does). This is consistent with P01's scope limit.
-/

namespace CaliforniaLaw.LAB.S1296

/-- Facts about one minor's employment, under LAB 1296. -/
structure Case where
  /-- The person working is a minor (P02). -/
  isMinor : Bool := true
  /-- The Division of Labor Standards Enforcement, after a hearing, determined that the trade, process of manufacture, occupation, or method of carrying it on in which the minor works is sufficiently dangerous to the lives or limbs, or injurious to the health or morals, of minors to justify their exclusion (P01, P02). -/
  divisionDeterminedDangerous : Bool := false
  /-- The determination was made after a hearing (P01). -/
  determinedAfterHearing : Bool := false
  /-- The employment of minors in that occupation was not already forbidden by other law (P01). -/
  notAlreadyForbiddenByOtherLaw : Bool := true
  /-- The minor's work is in the occupation or method covered by the determination (P02). -/
  workIsCoveredByDetermination : Bool := false
  /-- The superior court, on review, set aside the determination (P03). -/
  courtSetAsideDetermination : Bool := false
  deriving DecidableEq, Repr

-- Helper. "The Division ... may, after a hearing, determine whether any particular trade,
-- ... in which the employment of minors is not already forbidden by law, ... is sufficiently
-- dangerous ... to justify their exclusion" and "Any determination hereunder may be reviewed
-- by the superior court." A set-aside determination is treated as no determination.
def determinationValid (c : Case) : Bool :=
  c.divisionDeterminedDangerous && c.determinedAfterHearing
    && c.notAlreadyForbiddenByOtherLaw && !c.courtSetAsideDetermination

/-- True if this section forbids the minor to be employed or permitted to work in the occupation (P02). Does NOT cover prohibitions arising from any other law. -/
-- "No minor shall be employed or permitted to work in any occupation thus determined to be
-- dangerous or injurious to minors."
def minorWorkForbidden (c : Case) : Bool :=
  c.isMinor && c.workIsCoveredByDetermination && determinationValid c

#guard minorWorkForbidden { divisionDeterminedDangerous := true, determinedAfterHearing := true, workIsCoveredByDetermination := true } == true
#guard minorWorkForbidden { isMinor := false, divisionDeterminedDangerous := true, determinedAfterHearing := true, workIsCoveredByDetermination := true } == false
#guard minorWorkForbidden { divisionDeterminedDangerous := true, determinedAfterHearing := false, workIsCoveredByDetermination := true } == false
#guard minorWorkForbidden { divisionDeterminedDangerous := false, determinedAfterHearing := true, workIsCoveredByDetermination := true } == false
#guard minorWorkForbidden { divisionDeterminedDangerous := true, determinedAfterHearing := true, workIsCoveredByDetermination := false } == false
#guard minorWorkForbidden { divisionDeterminedDangerous := true, determinedAfterHearing := true, workIsCoveredByDetermination := true, courtSetAsideDetermination := true } == false
#guard minorWorkForbidden { divisionDeterminedDangerous := true, determinedAfterHearing := true, workIsCoveredByDetermination := true, notAlreadyForbiddenByOtherLaw := false } == false
#guard minorWorkForbidden {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01 P02): minor in occupation determined dangerous after hearing
#guard (minorWorkForbidden {isMinor := true, divisionDeterminedDangerous := true, determinedAfterHearing := true, notAlreadyForbiddenByOtherLaw := true, workIsCoveredByDetermination := true, courtSetAsideDetermination := false} == true)

-- adult (P02): only minors
#guard (minorWorkForbidden {isMinor := false, divisionDeterminedDangerous := true, determinedAfterHearing := true, notAlreadyForbiddenByOtherLaw := true, workIsCoveredByDetermination := true, courtSetAsideDetermination := false} == false)

-- no determination (P01 P02): no occupation thus determined
#guard (minorWorkForbidden {isMinor := true, divisionDeterminedDangerous := false, determinedAfterHearing := true, notAlreadyForbiddenByOtherLaw := true, workIsCoveredByDetermination := true, courtSetAsideDetermination := false} == false)

-- no hearing (P01): determination must be after a hearing
#guard (minorWorkForbidden {isMinor := true, divisionDeterminedDangerous := true, determinedAfterHearing := false, notAlreadyForbiddenByOtherLaw := true, workIsCoveredByDetermination := true, courtSetAsideDetermination := false} == false)

-- work not covered (P02): not in the occupation thus determined
#guard (minorWorkForbidden {isMinor := true, divisionDeterminedDangerous := true, determinedAfterHearing := true, notAlreadyForbiddenByOtherLaw := true, workIsCoveredByDetermination := false, courtSetAsideDetermination := false} == false)

-- set aside by court (P03): determination no longer stands
#guard (minorWorkForbidden {isMinor := true, divisionDeterminedDangerous := true, determinedAfterHearing := true, notAlreadyForbiddenByOtherLaw := true, workIsCoveredByDetermination := true, courtSetAsideDetermination := true} == false)

-- already forbidden by other law (P01): Division determines only occupations not already forbidden; this section does not cover other law
#guard (minorWorkForbidden {isMinor := true, divisionDeterminedDangerous := true, determinedAfterHearing := true, notAlreadyForbiddenByOtherLaw := false, workIsCoveredByDetermination := true, courtSetAsideDetermination := false} == false)

-- default case (P02): no determination
#guard (minorWorkForbidden {} == false)

-- no hearing and not covered (P01 P02): two conditions fail
#guard (minorWorkForbidden {isMinor := true, divisionDeterminedDangerous := true, determinedAfterHearing := false, notAlreadyForbiddenByOtherLaw := true, workIsCoveredByDetermination := false} == false)

-- adult and set aside (P02 P03): two conditions fail
#guard (minorWorkForbidden {isMinor := false, divisionDeterminedDangerous := true, determinedAfterHearing := true, workIsCoveredByDetermination := true, courtSetAsideDetermination := true} == false)

-- covered but no determination or hearing (P01 P02): nothing determined
#guard (minorWorkForbidden {isMinor := true, divisionDeterminedDangerous := false, determinedAfterHearing := false, workIsCoveredByDetermination := true} == false)

-- met with defaults for minor and other-law (P01 P02): defaults: minor, not already forbidden, not set aside
#guard (minorWorkForbidden {divisionDeterminedDangerous := true, determinedAfterHearing := true, workIsCoveredByDetermination := true} == true)

end CaliforniaLaw.LAB.S1296
