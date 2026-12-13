/-!
# Code of Civil Procedure § 488.435

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 50. In force from 1983-07-01.

**P01** (a) To attach chattel paper, the levying officer shall comply with Section 700.100.

**P02** (b) In addition to any other rights created by a levy on chattel paper, the levy creates a lien on the defendant’s rights in specific goods subject to the chattel paper.
-/

/-!
## Choices made where the text is open

- P02: does a levy that failed to comply with Section 700.100 (P01) still create the lien? I assumed any levy made counts (the levied flag).
-/

/-!
## Points a checker marked as unclear or missing

- P01 (the levying officer must comply with Section 700.100) is not modeled. The code doesn't ask whether a defective levy still creates the lien.
-/

namespace CaliforniaLaw.CCP.S488_435

/-- Facts about a levy on chattel paper. -/
structure Case where
  /-- The property attached is chattel paper (P01). -/
  isChattelPaper : Bool := false
  /-- A levy on it has been made (P02). -/
  levied : Bool := false
  /-- The defendant has rights in specific goods subject to the chattel paper (P02). -/
  defendantHasRightsInGoods : Bool := false
  deriving DecidableEq, Repr

/-- True if the levy creates a lien on the defendant's rights in the specific goods subject to
the chattel paper (P02). Does not cover other rights the levy creates. -/
-- P02: "In addition to any other rights created by a levy on chattel paper, the levy creates a lien
--       on the defendant's rights in specific goods subject to the chattel paper."
def lienOnGoods (c : Case) : Bool :=
  c.isChattelPaper && c.levied && c.defendantHasRightsInGoods

#guard lienOnGoods {} = false
#guard lienOnGoods { isChattelPaper := true, levied := true, defendantHasRightsInGoods := true } = true
#guard lienOnGoods { levied := true, defendantHasRightsInGoods := true } = false
#guard lienOnGoods { isChattelPaper := true, defendantHasRightsInGoods := true } = false
#guard lienOnGoods { isChattelPaper := true, levied := true } = false
#guard lienOnGoods { isChattelPaper := true } = false
#guard lienOnGoods { levied := true } = false
#guard lienOnGoods { defendantHasRightsInGoods := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- levy on chattel paper, rights in goods (P02): levy creates lien on defendant's rights in goods
#guard (lienOnGoods {isChattelPaper := true, levied := true, defendantHasRightsInGoods := true} == true)

-- chattel paper not levied (P02): lien is created by the levy
#guard (lienOnGoods {isChattelPaper := true, levied := false, defendantHasRightsInGoods := true} == false)

-- levied, no rights in goods (P02): lien attaches only to defendant's rights
#guard (lienOnGoods {isChattelPaper := true, levied := true, defendantHasRightsInGoods := false} == false)

-- not chattel paper (P01 P02): rule is for levy on chattel paper
#guard (lienOnGoods {isChattelPaper := false, levied := true, defendantHasRightsInGoods := true} == false)

-- chattel paper only (P02): no levy, no rights
#guard (lienOnGoods {isChattelPaper := true} == false)

-- levied only (P02): not chattel paper, no rights
#guard (lienOnGoods {levied := true} == false)

-- rights only (P02): no levy on chattel paper
#guard (lienOnGoods {defendantHasRightsInGoods := true} == false)

-- nothing (P02): no facts
#guard (lienOnGoods {} == false)

-- all true, decide form (P02): levy creates lien
#guard (decide (lienOnGoods {isChattelPaper := true, levied := true, defendantHasRightsInGoods := true} = true))

-- not levied, negation form (P02): no levy
#guard (!lienOnGoods {isChattelPaper := true, levied := false, defendantHasRightsInGoods := false})

-- not chattel paper, no rights (P02): neither condition
#guard (!lienOnGoods {isChattelPaper := false, levied := true, defendantHasRightsInGoods := false})

-- not chattel paper, not levied, rights (P02): no levy on chattel paper
#guard (decide (lienOnGoods {isChattelPaper := false, levied := false, defendantHasRightsInGoods := true} = false))

end CaliforniaLaw.CCP.S488_435
