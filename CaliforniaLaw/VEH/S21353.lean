/-!
# Vehicle Code § 21353

Status: **passed**

## The law

Stats. 1981, Ch. 413, Sec. 2. In force from between 1981-01-01 and 1983-01-01 (exact day not in files).

**P01** No local authority, except by permission of the Department of Transportation, shall erect or maintain any stop sign or traffic control signal in such manner as to require the traffic on any state highway to stop before entering or crossing any intersecting highway or any railroad grade crossing.
-/

/-!
## Points a checker marked as unclear or missing

- Erecting and maintaining are not distinguished. Both are prohibited the same way, so this does not change any answer.
- The facts bundle 'state highway' into the stop flags. A sign stopping a local road where it meets a state highway can only be expressed by setting both flags false, which correctly gives not prohibited.
-/

namespace CaliforniaLaw.VEH.S21353

/-- Facts about a stop sign or traffic control signal (P01). -/
structure Case where
  /-- The party that erects or maintains the sign or signal is a local authority (P01). -/
  isLocalAuthority : Bool := true
  /-- The sign or signal is a stop sign or traffic control signal (P01). -/
  isStopSignOrSignal : Bool := true
  /-- It requires traffic on a state highway to stop before entering or crossing an intersecting highway (P01). -/
  stopsStateHighwayAtIntersectingHighway : Bool := false
  /-- It requires traffic on a state highway to stop before entering or crossing a railroad grade crossing (P01). -/
  stopsStateHighwayAtRailCrossing : Bool := false
  /-- The Department of Transportation has given permission for it (P01). -/
  hasDepartmentPermission : Bool := false
  deriving DecidableEq, Repr

/-- True if the local authority's erecting or maintaining the sign or signal is prohibited by the section (P01). Does not cover other laws or penalties. -/
-- P01: "No local authority, except by permission of the Department of Transportation,
-- shall erect or maintain any stop sign or traffic control signal in such manner as to
-- require the traffic on any state highway to stop before entering or crossing any
-- intersecting highway or any railroad grade crossing."
-- The exception (permission) attaches to the whole prohibition.
def isProhibited (c : Case) : Bool :=
  c.isLocalAuthority && c.isStopSignOrSignal
    && (c.stopsStateHighwayAtIntersectingHighway || c.stopsStateHighwayAtRailCrossing)
    && !c.hasDepartmentPermission

#guard isProhibited {} == false
#guard isProhibited { stopsStateHighwayAtIntersectingHighway := true } == true
#guard isProhibited { stopsStateHighwayAtRailCrossing := true } == true
#guard isProhibited { stopsStateHighwayAtIntersectingHighway := true, hasDepartmentPermission := true } == false
#guard isProhibited { stopsStateHighwayAtRailCrossing := true, hasDepartmentPermission := true } == false
#guard isProhibited { stopsStateHighwayAtIntersectingHighway := true, isLocalAuthority := false } == false
#guard isProhibited { stopsStateHighwayAtIntersectingHighway := true, isStopSignOrSignal := false } == false
#guard isProhibited { stopsStateHighwayAtIntersectingHighway := true, stopsStateHighwayAtRailCrossing := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- stop at intersecting highway no permission (P01): local authority stop sign on state highway without Caltrans permission
#guard (isProhibited {stopsStateHighwayAtIntersectingHighway := true} == true)

-- stop at rail crossing no permission (P01): requires stop before railroad grade crossing
#guard (isProhibited {stopsStateHighwayAtRailCrossing := true} == true)

-- both stops no permission (P01): either suffices
#guard (isProhibited {stopsStateHighwayAtIntersectingHighway := true, stopsStateHighwayAtRailCrossing := true} == true)

-- intersecting with permission (P01): except by permission of the Department
#guard (isProhibited {stopsStateHighwayAtIntersectingHighway := true, hasDepartmentPermission := true} == false)

-- rail with permission (P01): except by permission
#guard (isProhibited {stopsStateHighwayAtRailCrossing := true, hasDepartmentPermission := true} == false)

-- both with permission (P01): permission covers it
#guard (isProhibited {stopsStateHighwayAtIntersectingHighway := true, stopsStateHighwayAtRailCrossing := true, hasDepartmentPermission := true} == false)

-- does not stop state highway (P01): no requirement for state highway traffic to stop
#guard (isProhibited {} == false)

-- not local authority (P01): section binds only local authorities
#guard (isProhibited {isLocalAuthority := false, stopsStateHighwayAtIntersectingHighway := true} == false)

-- not stop sign or signal (P01): section covers only stop signs or traffic control signals
#guard (isProhibited {isStopSignOrSignal := false, stopsStateHighwayAtIntersectingHighway := true} == false)

-- not local not sign (P01): neither element met
#guard (isProhibited {isLocalAuthority := false, isStopSignOrSignal := false, stopsStateHighwayAtRailCrossing := true} == false)

-- not local rail crossing (P01): not a local authority
#guard (isProhibited {isLocalAuthority := false, stopsStateHighwayAtRailCrossing := true} == false)

-- permission alone (P01): no state highway stop required
#guard (isProhibited {hasDepartmentPermission := true} == false)

end CaliforniaLaw.VEH.S21353
