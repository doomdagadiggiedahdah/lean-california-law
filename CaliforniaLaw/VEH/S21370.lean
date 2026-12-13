/-!
# Vehicle Code § 21370

Status: **passed**

## The law

Stats. 1974, Ch. 545. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** The Department of Transportation, or its duly authorized representatives with the approval of the department, while engaged in the construction of a state highway upon new alignment may restrict the use of and regulate the movement of traffic upon any highway intersecting the project at or near the place of intersection whenever such work interferes with or endangers the safe movement of traffic through the work.
-/

/-!
## Choices made where the text is open

- Does "with the approval of the department" apply only to the authorized representatives (my reading) or also to the department itself? I applied it to representatives only.
-/

/-!
## Points a checker marked as unclear or missing

- The code attaches 'with the approval of the department' to the representatives only. That is the natural grammatical reading.
-/

namespace CaliforniaLaw.VEH.S21370

/-- Facts about one proposed traffic restriction on a highway. -/
structure Case where
  /-- The actor is the Department of Transportation (P01). -/
  isDepartment : Bool := false
  /-- The actor is a duly authorized representative of the department (P01). -/
  isAuthorizedRepresentative : Bool := false
  /-- The department approved the representative's action (P01). -/
  departmentApproved : Bool := false
  /-- The actor is engaged in construction of a state highway (P01). -/
  constructingStateHighway : Bool := false
  /-- The construction is upon new alignment (P01). -/
  newAlignment : Bool := false
  /-- The highway to be restricted intersects the project (P01). -/
  highwayIntersectsProject : Bool := false
  /-- The restriction applies at or near the place of intersection (P01). -/
  atOrNearIntersection : Bool := false
  /-- The work interferes with or endangers the safe movement of traffic through the work (P01). -/
  workInterferesOrEndangersTraffic : Bool := false
  deriving DecidableEq, Repr

/-- Whether the actor may restrict the use of and regulate the movement of traffic on the intersecting highway (P01). Does NOT cover what restrictions are appropriate or other authority. -/
/- P01: "The Department of Transportation, or its duly authorized representatives with the approval of the department, while engaged in the construction of a state highway upon new alignment may restrict the use of and regulate the movement of traffic upon any highway intersecting the project at or near the place of intersection whenever such work interferes with or endangers the safe movement of traffic through the work."
   Reading: "with the approval of the department" attaches to the representatives only. -/
def mayRestrictTraffic (c : Case) : Bool :=
  (c.isDepartment || (c.isAuthorizedRepresentative && c.departmentApproved))
  && c.constructingStateHighway && c.newAlignment
  && c.highwayIntersectsProject && c.atOrNearIntersection
  && c.workInterferesOrEndangersTraffic

def baseCase : Case :=
  { isDepartment := true, constructingStateHighway := true, newAlignment := true,
    highwayIntersectsProject := true, atOrNearIntersection := true,
    workInterferesOrEndangersTraffic := true }

#guard mayRestrictTraffic baseCase == true
#guard mayRestrictTraffic {} == false
#guard mayRestrictTraffic { baseCase with isDepartment := false } == false
#guard mayRestrictTraffic { baseCase with isDepartment := false, isAuthorizedRepresentative := true } == false
#guard mayRestrictTraffic { baseCase with isDepartment := false, isAuthorizedRepresentative := true, departmentApproved := true } == true
#guard mayRestrictTraffic { baseCase with isDepartment := false, departmentApproved := true } == false
#guard mayRestrictTraffic { baseCase with newAlignment := false } == false
#guard mayRestrictTraffic { baseCase with constructingStateHighway := false } == false
#guard mayRestrictTraffic { baseCase with highwayIntersectsProject := false } == false
#guard mayRestrictTraffic { baseCase with atOrNearIntersection := false } == false
#guard mayRestrictTraffic { baseCase with workInterferesOrEndangersTraffic := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- department, all conditions (P01): all conditions met by the department
#guard (mayRestrictTraffic {isDepartment := true, constructingStateHighway := true, newAlignment := true, highwayIntersectsProject := true, atOrNearIntersection := true, workInterferesOrEndangersTraffic := true} == true)

-- department, no construction (P01): must be engaged in construction of a state highway
#guard (mayRestrictTraffic {isDepartment := true, constructingStateHighway := false, newAlignment := true, highwayIntersectsProject := true, atOrNearIntersection := true, workInterferesOrEndangersTraffic := true} == false)

-- department, not new alignment (P01): must be upon new alignment
#guard (mayRestrictTraffic {isDepartment := true, constructingStateHighway := true, newAlignment := false, highwayIntersectsProject := true, atOrNearIntersection := true, workInterferesOrEndangersTraffic := true} == false)

-- department, highway does not intersect (P01): only highways intersecting the project
#guard (mayRestrictTraffic {isDepartment := true, constructingStateHighway := true, newAlignment := true, highwayIntersectsProject := false, atOrNearIntersection := true, workInterferesOrEndangersTraffic := true} == false)

-- department, not at or near intersection (P01): only at or near the place of intersection
#guard (mayRestrictTraffic {isDepartment := true, constructingStateHighway := true, newAlignment := true, highwayIntersectsProject := true, atOrNearIntersection := false, workInterferesOrEndangersTraffic := true} == false)

-- department, work does not interfere (P01): only whenever work interferes with or endangers traffic
#guard (mayRestrictTraffic {isDepartment := true, constructingStateHighway := true, newAlignment := true, highwayIntersectsProject := true, atOrNearIntersection := true, workInterferesOrEndangersTraffic := false} == false)

-- representative with approval (P01): authorized representative with department approval
#guard (mayRestrictTraffic {isAuthorizedRepresentative := true, departmentApproved := true, constructingStateHighway := true, newAlignment := true, highwayIntersectsProject := true, atOrNearIntersection := true, workInterferesOrEndangersTraffic := true} == true)

-- representative without approval (P01): representative needs approval of the department
#guard (mayRestrictTraffic {isAuthorizedRepresentative := true, departmentApproved := false, constructingStateHighway := true, newAlignment := true, highwayIntersectsProject := true, atOrNearIntersection := true, workInterferesOrEndangersTraffic := true} == false)

-- neither department nor representative (P01): actor not authorized
#guard (mayRestrictTraffic {departmentApproved := true, constructingStateHighway := true, newAlignment := true, highwayIntersectsProject := true, atOrNearIntersection := true, workInterferesOrEndangersTraffic := true} == false)

-- department needs no approval (P01): approval requirement attaches only to representatives
#guard (decide (mayRestrictTraffic {isDepartment := true, departmentApproved := false, constructingStateHighway := true, newAlignment := true, highwayIntersectsProject := true, atOrNearIntersection := true, workInterferesOrEndangersTraffic := true} = true))

-- all defaults (P01): nothing present
#guard (mayRestrictTraffic {} == false)

-- approved representative, not new alignment (P01): new alignment required
#guard (mayRestrictTraffic {isAuthorizedRepresentative := true, departmentApproved := true, constructingStateHighway := true, newAlignment := false, highwayIntersectsProject := true, atOrNearIntersection := true, workInterferesOrEndangersTraffic := true} == false)

-- approved representative, work does not interfere (P01): interference condition required
#guard (mayRestrictTraffic {isAuthorizedRepresentative := true, departmentApproved := true, constructingStateHighway := true, newAlignment := true, highwayIntersectsProject := true, atOrNearIntersection := true, workInterferesOrEndangersTraffic := false} == false)

end CaliforniaLaw.VEH.S21370
