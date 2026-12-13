/-!
# Labor Code § 1156.2

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** The bargaining unit shall be all the agricultural employees of an employer.

**P02** If the agricultural employees of the employer are employed in two or more noncontiguous geographical areas, the board shall determine the appropriate unit or units of agricultural employees in which a secret ballot election shall be conducted.
-/

/-!
## Choices made where the text is open

- The second sentence (board decides) is read as an exception to "the bargaining unit shall be all the agricultural employees"; the text does not say so expressly.
- Which units the board picks, and whether the board may pick a single all-employee unit, is left to the board.
- The enactment date is only known to lie between 1975-01-01 and 1977-01-01.
-/

/-!
## Points a checker marked as unclear or missing

- The model does not say which unit(s) the board picks under P02; it only says who decides. The statute itself leaves that to the board.
-/

namespace CaliforniaLaw.LAB.S1156_2

/-- Facts about one employer's agricultural employees. -/
structure Case where
  /-- The employer's agricultural employees work in two or more noncontiguous geographical
  areas (P02). -/
  noncontiguousAreas : Bool := false
  deriving DecidableEq, Repr

/-- How the bargaining unit is fixed. -/
inductive UnitRule where
  /-- The unit is all the employer's agricultural employees (P01). -/
  | allEmployees
  /-- The board determines the appropriate unit or units for secret ballot election (P02). -/
  | boardDetermines
  deriving DecidableEq, Repr

/-- Who or what fixes the bargaining unit. Does NOT say which units the board picks. -/
/- "The bargaining unit shall be all the agricultural employees of an employer. If the
agricultural employees of the employer are employed in two or more noncontiguous geographical
areas, the board shall determine the appropriate unit or units of agricultural employees in
which a secret ballot election shall be conducted." The second sentence is read as the
exception to the first. -/
def unitRule (c : Case) : UnitRule :=
  if c.noncontiguousAreas then UnitRule.boardDetermines else UnitRule.allEmployees

#guard unitRule {} == UnitRule.allEmployees
#guard unitRule { noncontiguousAreas := false } == UnitRule.allEmployees
#guard unitRule { noncontiguousAreas := true } == UnitRule.boardDetermines
#guard unitRule { noncontiguousAreas := true } != UnitRule.allEmployees
#guard unitRule { noncontiguousAreas := false } != UnitRule.boardDetermines
#guard decide (unitRule {} = UnitRule.allEmployees)
#guard decide (unitRule { noncontiguousAreas := true } = UnitRule.boardDetermines)
#guard (unitRule { noncontiguousAreas := true } == unitRule {}) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default single area (P01): unit is all agricultural employees
#guard (unitRule {} == UnitRule.allEmployees)

-- contiguous explicit (P01): not noncontiguous
#guard (unitRule {noncontiguousAreas := false} == UnitRule.allEmployees)

-- noncontiguous (P02): board determines unit or units
#guard (unitRule {noncontiguousAreas := true} == UnitRule.boardDetermines)

-- noncontiguous not all-employees (P01 P02): board rule replaces default
#guard ((unitRule {noncontiguousAreas := true} == UnitRule.allEmployees) == false)

-- contiguous not board (P01 P02): board role only for noncontiguous areas
#guard ((unitRule {noncontiguousAreas := false} == UnitRule.boardDetermines) == false)

-- noncontiguous via decide (P02): two or more noncontiguous areas
#guard (decide (unitRule {noncontiguousAreas := true} = UnitRule.boardDetermines))

-- contiguous via decide (P01): default rule
#guard (decide (unitRule {noncontiguousAreas := false} = UnitRule.allEmployees))

-- anonymous constructor true (P02): noncontiguous
#guard (unitRule (⟨true⟩ : Case) == UnitRule.boardDetermines)

-- anonymous constructor false (P01): contiguous
#guard (unitRule (⟨false⟩ : Case) == UnitRule.allEmployees)

-- rules differ between cases (P01 P02): the two situations get different rules
#guard ((unitRule {noncontiguousAreas := true} == unitRule {noncontiguousAreas := false}) == false)

-- default not board (P01): default is all employees
#guard ((unitRule {} == UnitRule.boardDetermines) == false)

-- noncontiguous decide not all (P02): board determines
#guard (decide (unitRule {noncontiguousAreas := true} ≠ UnitRule.allEmployees))

end CaliforniaLaw.LAB.S1156_2
