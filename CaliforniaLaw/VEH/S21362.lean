/-!
# Vehicle Code § 21362

Status: **passed**

## The law

Stats. 1959, Ch. 450. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Railroad warning approach signs shall be erected by local authorities upon the right-hand side of each approach of every highway under their jurisdiction to a grade crossing of a railroad or electric interurban railway at a reasonable distance from the crossing.
-/

/-!
## Choices made where the text is open

- "At a reasonable distance from the crossing" is left to judgment and not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- right-hand-side placement and 'reasonable distance' are not modelled; the function only counts required signs.
-/

namespace CaliforniaLaw.VEH.S21362

/-- Kind of railway crossing (P01). -/
inductive CrossingKind where
  /-- Grade crossing of a railroad. -/
  | railroad
  /-- Grade crossing of an electric interurban railway. -/
  | electricInterurban
  /-- Not a grade crossing of either (for example, grade-separated). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one highway and a railway crossing (VEH 21362). -/
structure Case where
  /-- P01: the highway is under the jurisdiction of the local authority in question. -/
  highwayUnderLocalJurisdiction : Bool := true
  /-- P01: kind of crossing. -/
  crossing : CrossingKind := CrossingKind.railroad
  /-- P01: number of approaches of the highway to the crossing. -/
  approachCount : Nat := 1
  deriving DecidableEq, Repr

/-- Number of railroad warning approach signs the local authority must erect, one on the right-hand side of each approach (P01). 0 if the highway is not under its jurisdiction or the crossing is not a grade crossing of a railroad or electric interurban railway. Does NOT cover the exact distance from the crossing ("reasonable distance"). -/
-- "Railroad warning approach signs shall be erected by local authorities upon the
-- right-hand side of each approach of every highway under their jurisdiction to a grade
-- crossing of a railroad or electric interurban railway"
def requiredSignCount (c : Case) : Nat :=
  if c.highwayUnderLocalJurisdiction then
    match c.crossing with
    | CrossingKind.railroad => c.approachCount
    | CrossingKind.electricInterurban => c.approachCount
    | CrossingKind.other => 0
  else 0

#guard requiredSignCount {} == 1
#guard requiredSignCount { approachCount := 2 } == 2
#guard requiredSignCount { approachCount := 0 } == 0
#guard requiredSignCount { approachCount := 1 } == 1
#guard requiredSignCount { crossing := CrossingKind.electricInterurban, approachCount := 2 } == 2
#guard requiredSignCount { crossing := CrossingKind.other, approachCount := 2 } == 0
#guard requiredSignCount { highwayUnderLocalJurisdiction := false, approachCount := 2 } == 0
#guard requiredSignCount { approachCount := 4 } == 4

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- defaults: railroad, one approach (P01): one sign per approach
#guard (requiredSignCount {} == 1)

-- railroad, two approaches (P01): each approach
#guard (requiredSignCount {crossing := CrossingKind.railroad, approachCount := 2} == 2)

-- railroad, three approaches (P01): each approach
#guard (requiredSignCount {crossing := CrossingKind.railroad, approachCount := 3} == 3)

-- railroad, four approaches (P01): each approach
#guard (requiredSignCount {crossing := CrossingKind.railroad, approachCount := 4} == 4)

-- electric interurban, one approach (P01): electric interurban railway covered
#guard (requiredSignCount {crossing := CrossingKind.electricInterurban, approachCount := 1} == 1)

-- electric interurban, two approaches (P01): each approach
#guard (requiredSignCount {crossing := CrossingKind.electricInterurban, approachCount := 2} == 2)

-- other crossing (P01): not a grade crossing of a railroad or interurban
#guard (requiredSignCount {crossing := CrossingKind.other, approachCount := 2} == 0)

-- not under local jurisdiction, railroad (P01): only highways under their jurisdiction
#guard (requiredSignCount {highwayUnderLocalJurisdiction := false, crossing := CrossingKind.railroad, approachCount := 2} == 0)

-- not under local jurisdiction, electric (P01): only highways under their jurisdiction
#guard (requiredSignCount {highwayUnderLocalJurisdiction := false, crossing := CrossingKind.electricInterurban, approachCount := 1} == 0)

-- other crossing and not local (P01): neither condition
#guard (requiredSignCount {highwayUnderLocalJurisdiction := false, crossing := CrossingKind.other, approachCount := 3} == 0)

-- zero approaches (P01): one per approach, none
#guard (requiredSignCount {crossing := CrossingKind.railroad, approachCount := 0} == 0)

-- other crossing, one approach (P01): not covered crossing
#guard (requiredSignCount {crossing := CrossingKind.other, approachCount := 1} == 0)

end CaliforniaLaw.VEH.S21362
