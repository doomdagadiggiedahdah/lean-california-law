/-!
# Vehicle Code § 21951

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Whenever any vehicle has stopped at a marked crosswalk or at any unmarked crosswalk at an intersection to permit a pedestrian to cross the roadway the driver of any other vehicle approaching from the rear shall not overtake and pass the stopped vehicle.
-/

/-!
## Choices made where the text is open

- "to permit a pedestrian to cross the roadway" is read as the reason the first vehicle stopped (a required fact). It could be read as only describing the usual stop; a court might decide.
- "Unmarked crosswalk at an intersection" depends on what counts as an unmarked crosswalk; the header supplies it as a fact.
-/

namespace CaliforniaLaw.VEH.S21951

/-- Facts about a vehicle approaching a stopped vehicle at a crosswalk. -/
structure Case where
  /-- The first vehicle has stopped at a marked crosswalk (P01). -/
  stoppedAtMarkedCrosswalk : Bool := false
  /-- The first vehicle has stopped at an unmarked crosswalk at an intersection (P01). -/
  stoppedAtUnmarkedCrosswalkAtIntersection : Bool := false
  /-- The first vehicle stopped to permit a pedestrian to cross the roadway (P01). -/
  stoppedToLetPedestrianCross : Bool := false
  /-- The other vehicle is approaching the stopped vehicle from the rear (P01). -/
  approachingFromRear : Bool := false
  deriving DecidableEq, Repr

/-- True if the approaching driver is prohibited from overtaking and passing the stopped vehicle.
Does NOT cover penalties or other pedestrian right-of-way rules. -/
/- "Whenever any vehicle has stopped at a marked crosswalk or at any unmarked crosswalk at an
intersection to permit a pedestrian to cross the roadway the driver of any other vehicle approaching
from the rear shall not overtake and pass the stopped vehicle."
Reading: "at a marked crosswalk or at any unmarked crosswalk at an intersection" is the location
condition; the purpose (to permit a pedestrian to cross) and approach from the rear are also required. -/
def passingProhibited (c : Case) : Bool :=
  (c.stoppedAtMarkedCrosswalk || c.stoppedAtUnmarkedCrosswalkAtIntersection) &&
    c.stoppedToLetPedestrianCross && c.approachingFromRear

#guard !passingProhibited {}
#guard passingProhibited { stoppedAtMarkedCrosswalk := true, stoppedToLetPedestrianCross := true, approachingFromRear := true }
#guard passingProhibited { stoppedAtUnmarkedCrosswalkAtIntersection := true, stoppedToLetPedestrianCross := true, approachingFromRear := true }
#guard !passingProhibited { stoppedToLetPedestrianCross := true, approachingFromRear := true }
#guard !passingProhibited { stoppedAtMarkedCrosswalk := true, approachingFromRear := true }
#guard !passingProhibited { stoppedAtMarkedCrosswalk := true, stoppedToLetPedestrianCross := true }
#guard passingProhibited { stoppedAtMarkedCrosswalk := true, stoppedAtUnmarkedCrosswalkAtIntersection := true, stoppedToLetPedestrianCross := true, approachingFromRear := true }
#guard !passingProhibited { stoppedAtUnmarkedCrosswalkAtIntersection := true, approachingFromRear := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- marked crosswalk, pedestrian, from rear (P01): all elements met
#guard (passingProhibited {stoppedAtMarkedCrosswalk := true, stoppedToLetPedestrianCross := true, approachingFromRear := true} == true)

-- unmarked intersection crosswalk, pedestrian, from rear (P01): unmarked crosswalk at intersection also covered
#guard (passingProhibited {stoppedAtUnmarkedCrosswalkAtIntersection := true, stoppedToLetPedestrianCross := true, approachingFromRear := true} == true)

-- both crosswalk flags (P01): either crosswalk suffices
#guard (passingProhibited {stoppedAtMarkedCrosswalk := true, stoppedAtUnmarkedCrosswalkAtIntersection := true, stoppedToLetPedestrianCross := true, approachingFromRear := true} == true)

-- no crosswalk (P01): must be stopped at a crosswalk
#guard (passingProhibited {stoppedToLetPedestrianCross := true, approachingFromRear := true} == false)

-- marked, not for pedestrian (P01): stop must be to permit pedestrian
#guard (passingProhibited {stoppedAtMarkedCrosswalk := true, approachingFromRear := true} == false)

-- marked, pedestrian, not from rear (P01): only vehicles approaching from rear
#guard (passingProhibited {stoppedAtMarkedCrosswalk := true, stoppedToLetPedestrianCross := true} == false)

-- unmarked, not for pedestrian (P01): stop must be to permit pedestrian
#guard (passingProhibited {stoppedAtUnmarkedCrosswalkAtIntersection := true, approachingFromRear := true} == false)

-- unmarked, pedestrian, not from rear (P01): only from rear
#guard (passingProhibited {stoppedAtUnmarkedCrosswalkAtIntersection := true, stoppedToLetPedestrianCross := true} == false)

-- all false (P01): no element
#guard (passingProhibited {} == false)

-- only marked crosswalk (P01): missing pedestrian and rear
#guard (passingProhibited {stoppedAtMarkedCrosswalk := true} == false)

-- only from rear (P01): no qualifying stop
#guard (passingProhibited {approachingFromRear := true} == false)

-- only pedestrian (P01): no crosswalk, not from rear
#guard (passingProhibited {stoppedToLetPedestrianCross := true} == false)

end CaliforniaLaw.VEH.S21951
