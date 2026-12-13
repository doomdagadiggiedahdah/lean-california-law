/-!
# Vehicle Code § 22105

Status: **passed**

## The law

Stats. 1972, Ch. 64. In force from between 1972-01-01 and 1974-01-01 (exact day not in files).

**P01** No person shall make a U-turn upon any highway where the driver of such vehicle does not have an unobstructed view for 200 feet in both directions along the highway and of any traffic thereon.
-/

/-!
## Choices made where the text is open

- "unobstructed view for 200 feet in both directions along the highway and of any traffic thereon" is read as needing 200 feet of clear view in each direction (both of the highway and of traffic); exactly 200 feet is enough.
- The header has one view distance per direction, so a case where the highway is visible further than the traffic on it cannot be expressed. Please confirm one distance is enough.
-/

namespace CaliforniaLaw.VEH.S22105

structure Case where
  /-- True if the U-turn is made upon a highway (P01). -/
  onHighway : Bool := true
  /-- Distance in feet of unobstructed view the driver has in one direction along the highway, of the highway and any traffic on it (P01). -/
  viewFeetDirectionA : Nat := 0
  /-- Distance in feet of unobstructed view the driver has in the opposite direction along the highway, of the highway and any traffic on it (P01). -/
  viewFeetDirectionB : Nat := 0
  deriving DecidableEq, Repr

/-- True if making the U-turn is prohibited by this section: on a highway, with less than 200 feet of unobstructed view in either direction (P01). Does not cover other U-turn rules. -/
-- "No person shall make a U-turn upon any highway where the driver of such vehicle does not have an
-- unobstructed view for 200 feet in both directions along the highway and of any traffic thereon."
-- The driver needs 200 feet in both directions; short in either one means prohibited.
def uTurnProhibited (c : Case) : Bool :=
  c.onHighway && (decide (c.viewFeetDirectionA < 200) || decide (c.viewFeetDirectionB < 200))

#guard uTurnProhibited { viewFeetDirectionA := 200, viewFeetDirectionB := 200 } == false
#guard uTurnProhibited { viewFeetDirectionA := 199, viewFeetDirectionB := 200 } == true
#guard uTurnProhibited { viewFeetDirectionA := 200, viewFeetDirectionB := 199 } == true
#guard uTurnProhibited { viewFeetDirectionA := 201, viewFeetDirectionB := 201 } == false
#guard uTurnProhibited { viewFeetDirectionA := 0, viewFeetDirectionB := 0 } == true
#guard uTurnProhibited { onHighway := false, viewFeetDirectionA := 0, viewFeetDirectionB := 0 } == false
#guard uTurnProhibited { viewFeetDirectionA := 500, viewFeetDirectionB := 100 } == true
#guard uTurnProhibited { viewFeetDirectionA := 199, viewFeetDirectionB := 199 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 200 both ways (P01): has 200 feet unobstructed view in both directions
#guard (uTurnProhibited {onHighway := true, viewFeetDirectionA := 200, viewFeetDirectionB := 200} == false)

-- 199 in A (P01): less than 200 in one direction
#guard (uTurnProhibited {onHighway := true, viewFeetDirectionA := 199, viewFeetDirectionB := 200} == true)

-- 199 in B (P01): less than 200 in one direction
#guard (uTurnProhibited {onHighway := true, viewFeetDirectionA := 200, viewFeetDirectionB := 199} == true)

-- 201 both ways (P01): more than 200 both ways
#guard (uTurnProhibited {onHighway := true, viewFeetDirectionA := 201, viewFeetDirectionB := 201} == false)

-- 199 both ways (P01): short both ways
#guard (uTurnProhibited {onHighway := true, viewFeetDirectionA := 199, viewFeetDirectionB := 199} == true)

-- long A, zero B (P01): both directions required
#guard (uTurnProhibited {onHighway := true, viewFeetDirectionA := 1000, viewFeetDirectionB := 0} == true)

-- zero A, long B (P01): both directions required
#guard (uTurnProhibited {onHighway := true, viewFeetDirectionA := 0, viewFeetDirectionB := 1000} == true)

-- not highway, short view (P01): only upon a highway
#guard (uTurnProhibited {onHighway := false, viewFeetDirectionA := 50, viewFeetDirectionB := 50} == false)

-- not highway, long view (P01): only upon a highway
#guard (uTurnProhibited {onHighway := false, viewFeetDirectionA := 500, viewFeetDirectionB := 500} == false)

-- defaults (P01): on highway with zero view
#guard (uTurnProhibited {} == true)

-- 201 and 200 (P01): both at least 200
#guard (uTurnProhibited {onHighway := true, viewFeetDirectionA := 201, viewFeetDirectionB := 200} == false)

-- not highway, one short (P01): only upon a highway
#guard (uTurnProhibited {onHighway := false, viewFeetDirectionA := 199, viewFeetDirectionB := 500} == false)

end CaliforniaLaw.VEH.S22105
