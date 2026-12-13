/-!
# Vehicle Code § 21752

Status: **passed**

## The law

Stats. 2000, Ch. 596, Sec. 7 (AB 2909, 1999-00 session). In force from 2001-01-01.

**P01** No vehicle shall be driven to the left side of the roadway under the following conditions:

**P02** (a) When approaching or upon the crest of a grade or a curve in the highway where the driver’s view is obstructed within such distance as to create a hazard in the event another vehicle might approach from the opposite direction.

**P03** (b) When the view is obstructed upon approaching within 100 feet of any bridge, viaduct, or tunnel.

**P04** (c) When approaching within 100 feet of or when traversing any railroad grade crossing.

**P05** (d) When approaching within 100 feet of or when traversing any intersection.

**P06** This section shall not apply upon a one-way roadway.
-/

/-!
## Choices made where the text is open

- "Within 100 feet" is read as 100 feet or less (exactly 100 counts).
- In (b) the obstructed-view condition is applied only to bridges, viaducts and tunnels, not to (c) or (d).
- Whether a view is obstructed "within such distance as to create a hazard" in (a) is a fact judgment left to the crestOrCurveViewHazard flag.
- The conditions (a) to (d) are read as alternatives; any one makes left-side driving a violation.
- Being upon (traversing) a bridge, viaduct or tunnel (`feetToBridgeViaductTunnel := some 0`) with view obstructed: (b) speaks only of "approaching within 100 feet", unlike (c) and (d) which add "or when traversing".
-/

/-!
## Points a checker marked as unclear or missing

- P03-P05: 'within 100 feet' is read as 100 feet or less, so exactly 100 feet is included.
- P03: (b) covers only approaching a bridge, viaduct or tunnel, not traversing one. The code relies on the input distance and does not separate approaching from being on the structure.
-/

namespace CaliforniaLaw.VEH.S21752

/-- Facts of one moment of driving. -/
structure Case where
  /-- True if the vehicle is being driven to the left side of the roadway (P01). -/
  onLeftSide : Bool := false
  /-- True if the roadway is one-way (P06). -/
  oneWayRoadway : Bool := false
  /-- True if the vehicle is approaching or on the crest of a grade or a curve where the driver's view is obstructed within such distance as to create a hazard if another vehicle approached from the opposite direction (P02). -/
  crestOrCurveViewHazard : Bool := false
  /-- True if the driver's view is obstructed (P03). -/
  viewObstructed : Bool := false
  /-- Distance in feet to the nearest bridge, viaduct or tunnel being approached; none if not approaching one (P03). -/
  feetToBridgeViaductTunnel : Option Nat := none
  /-- Distance in feet to the nearest railroad grade crossing being approached; `some 0` if traversing it; none if neither (P04). -/
  feetToRailCrossing : Option Nat := none
  /-- Distance in feet to the nearest intersection being approached; `some 0` if traversing it; none if neither (P05). -/
  feetToIntersection : Option Nat := none
  deriving DecidableEq, Repr

/-- Helper: some distance that is within 100 feet. -/
def within100 (d : Option Nat) : Bool :=
  match d with
  | some n => decide (n ≤ 100)
  | none => false

/-- True if the driving violates this section (driving on the left side under any of conditions (a)-(d), and the roadway is not one-way). Does NOT cover penalties or other Vehicle Code sections. -/
/- P01: "No vehicle shall be driven to the left side of the roadway under the following conditions:"
   P02 (a): "When approaching or upon the crest of a grade or a curve in the highway where the driver's view is obstructed within such distance as to create a hazard ..."
   P03 (b): "When the view is obstructed upon approaching within 100 feet of any bridge, viaduct, or tunnel."
   P04 (c): "When approaching within 100 feet of or when traversing any railroad grade crossing."
   P05 (d): "When approaching within 100 feet of or when traversing any intersection."
   P06: "This section shall not apply upon a one-way roadway."
   "Within 100 feet" is read as 100 feet or less. -/
def violatesSection (c : Case) : Bool :=
  c.onLeftSide && !c.oneWayRoadway &&
    (c.crestOrCurveViewHazard ||
     (c.viewObstructed && within100 c.feetToBridgeViaductTunnel) ||
     within100 c.feetToRailCrossing ||
     within100 c.feetToIntersection)

#guard violatesSection {} = false
#guard violatesSection { onLeftSide := true } = false
#guard violatesSection { onLeftSide := true, crestOrCurveViewHazard := true } = true
#guard violatesSection { onLeftSide := true, crestOrCurveViewHazard := true, oneWayRoadway := true } = false
#guard violatesSection { onLeftSide := false, crestOrCurveViewHazard := true } = false
#guard violatesSection { onLeftSide := true, viewObstructed := true, feetToBridgeViaductTunnel := some 100 } = true
#guard violatesSection { onLeftSide := true, viewObstructed := true, feetToBridgeViaductTunnel := some 101 } = false
#guard violatesSection { onLeftSide := true, viewObstructed := false, feetToBridgeViaductTunnel := some 50 } = false
#guard violatesSection { onLeftSide := true, feetToRailCrossing := some 100 } = true
#guard violatesSection { onLeftSide := true, feetToRailCrossing := some 101 } = false
#guard violatesSection { onLeftSide := true, feetToRailCrossing := some 0 } = true
#guard violatesSection { onLeftSide := true, feetToIntersection := some 99 } = true
#guard violatesSection { onLeftSide := true, feetToIntersection := some 101 } = false
#guard violatesSection { onLeftSide := true, feetToIntersection := some 0, oneWayRoadway := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- left side at crest with view hazard (P01 P02): condition (a) met while driving on the left
#guard (violatesSection {onLeftSide := true, crestOrCurveViewHazard := true} == true)

-- crest hazard but not on left side (P01 P02): the section only forbids driving to the left side
#guard (violatesSection {onLeftSide := false, crestOrCurveViewHazard := true} == false)

-- crest hazard on one-way roadway (P02 P06): section does not apply upon a one-way roadway
#guard (violatesSection {onLeftSide := true, crestOrCurveViewHazard := true, oneWayRoadway := true} == false)

-- left side with no condition (P01): none of (a)-(d) present
#guard (violatesSection {onLeftSide := true} == false)

-- obstructed view, bridge at 100 ft (P03): within 100 feet of a bridge with view obstructed
#guard (violatesSection {onLeftSide := true, viewObstructed := true, feetToBridgeViaductTunnel := some 100} == true)

-- obstructed view, bridge at 99 ft (P03): within 100 feet
#guard (violatesSection {onLeftSide := true, viewObstructed := true, feetToBridgeViaductTunnel := some 99} == true)

-- obstructed view, bridge at 101 ft (P03): beyond 100 feet
#guard (violatesSection {onLeftSide := true, viewObstructed := true, feetToBridgeViaductTunnel := some 101} == false)

-- clear view, bridge at 50 ft (P03): (b) requires the view be obstructed
#guard (violatesSection {onLeftSide := true, viewObstructed := false, feetToBridgeViaductTunnel := some 50} == false)

-- obstructed view, no bridge or crossing (P03): obstruction alone without a bridge, viaduct or tunnel is not (b)
#guard (violatesSection {onLeftSide := true, viewObstructed := true} == false)

-- rail crossing at 100 ft (P04): within 100 feet of a railroad grade crossing
#guard (violatesSection {onLeftSide := true, feetToRailCrossing := some 100} == true)

-- rail crossing at 101 ft (P04): beyond 100 feet
#guard (violatesSection {onLeftSide := true, feetToRailCrossing := some 101} == false)

-- rail crossing at 99 ft (P04): within 100 feet
#guard (violatesSection {onLeftSide := true, feetToRailCrossing := some 99} == true)

-- traversing rail crossing (P04): traversing the crossing
#guard (violatesSection {onLeftSide := true, feetToRailCrossing := some 0} == true)

-- intersection at 100 ft (P05): within 100 feet of an intersection
#guard (violatesSection {onLeftSide := true, feetToIntersection := some 100} == true)

-- intersection at 101 ft (P05): beyond 100 feet
#guard (violatesSection {onLeftSide := true, feetToIntersection := some 101} == false)

-- traversing intersection (P05): traversing the intersection
#guard (violatesSection {onLeftSide := true, feetToIntersection := some 0} == true)

-- intersection at 50 ft on one-way roadway (P05 P06): one-way roadway exempt
#guard (violatesSection {onLeftSide := true, feetToIntersection := some 50, oneWayRoadway := true} == false)

-- rail crossing not on left side (P01 P04): not driven to the left side
#guard (violatesSection {onLeftSide := false, feetToRailCrossing := some 0} == false)

-- rail 101 ft but intersection 80 ft (P04 P05): condition (d) met even though (c) is not
#guard (violatesSection {onLeftSide := true, feetToRailCrossing := some 101, feetToIntersection := some 80} == true)

end CaliforniaLaw.VEH.S21752
