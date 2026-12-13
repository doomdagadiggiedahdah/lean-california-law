/-!
# Vehicle Code § 21954

Status: **passed**

## The law

Stats. 2022, Ch. 957, Sec. 10 (AB 2147, 2021-22 session). In force from 2023-01-01.

**P01** (a) Every pedestrian upon a roadway at any point other than within a marked crosswalk or within an unmarked crosswalk at an intersection shall yield the right-of-way to all vehicles upon the roadway so near as to constitute an immediate hazard.

**P02** (b) The provisions of this section shall not relieve the driver of a vehicle from the duty to exercise due care for the safety of any pedestrian upon a roadway.

**P03** (c) (1) A peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, shall not stop a pedestrian for a violation of
subdivision (a) unless a reasonably careful person would realize there is an immediate danger of a collision with a moving vehicle or other device moving exclusively by human power.

**P04** (2) This subdivision does not relieve a pedestrian from the duty of using due care for their safety.

**P05** (3) This subdivision does not relieve a driver of a vehicle from the duty of exercising due care for the safety of any pedestrian within the roadway.
-/

/-!
## Choices made where the text is open

- P03 says an officer "shall not stop ... unless" there is immediate danger. That is a necessary condition. The header defines officerMayStop as officer AND immediate danger, so I followed that. Whether the stop also requires an actual violation of (a) (location and hazard) is not in the header's definition, so I did not require it.
- Whether a peace officer may stop a pedestrian for reasons other than a violation of (a) is outside this section and not modelled.
- officerMayStop where a reasonably careful person sees danger but the pedestrian is in a crosswalk or no vehicle is an immediate hazard (no violation of (a)): unclear whether the function should require a violation of (a).
-/

/-!
## Points a checker marked as unclear or missing

- officerMayStop returns false for non-officers. The section places no limit on non-officers; it just does not address them. The function name confines the question to officers, so this is a fair choice.
- officerMayStop has no fact saying whether the stop is for a violation of subdivision (a). P03 limits only stops for (a) violations; stops on other grounds are outside this section, but the function treats every officer stop the same way.
-/

namespace CaliforniaLaw.VEH.S21954

/-- Where on the roadway the pedestrian is (P01). -/
inductive Location where
  /-- Within a marked crosswalk. -/
  | markedCrosswalk
  /-- Within an unmarked crosswalk at an intersection. -/
  | unmarkedCrosswalkAtIntersection
  /-- Upon the roadway at any other point. -/
  | elsewhereOnRoadway
  deriving DecidableEq, Repr

structure Case where
  /-- Where the pedestrian is upon the roadway (P01). -/
  location : Location := Location.elsewhereOnRoadway
  /-- True if a vehicle upon the roadway is so near as to constitute an immediate hazard (P01). -/
  vehicleImmediateHazard : Bool := false
  /-- True if a reasonably careful person would realize there is an immediate danger of a collision with a moving vehicle or other device moving exclusively by human power (P03). -/
  reasonablePersonSeesImmediateDanger : Bool := false
  /-- True if the person who would stop the pedestrian is a peace officer (P03). -/
  stopperIsPeaceOfficer : Bool := false
  deriving DecidableEq, Repr

/-- True if the pedestrian must yield the right-of-way to vehicles under subdivision (a) (P01). Does not cover the driver's duty of due care (P02, P05). -/
-- "Every pedestrian upon a roadway at any point other than within a marked crosswalk or within an
-- unmarked crosswalk at an intersection shall yield the right-of-way to all vehicles upon the
-- roadway so near as to constitute an immediate hazard."
def mustYield (c : Case) : Bool :=
  (match c.location with
    | Location.elsewhereOnRoadway => true
    | _ => false) && c.vehicleImmediateHazard

/-- True if a peace officer is allowed to stop the pedestrian for a violation of subdivision (a) (P03): the stopper is a peace officer and a reasonably careful person would see immediate danger of collision. Does not cover stops by non-officers or other violations. -/
-- "A peace officer ... shall not stop a pedestrian for a violation of subdivision (a) unless a
-- reasonably careful person would realize there is an immediate danger of a collision with a moving
-- vehicle or other device moving exclusively by human power."
-- As the header defines it: officer and a reasonable person would see immediate danger.
def officerMayStop (c : Case) : Bool :=
  c.stopperIsPeaceOfficer && c.reasonablePersonSeesImmediateDanger

#guard mustYield { vehicleImmediateHazard := true } = true
#guard mustYield { } = false
#guard mustYield { location := Location.markedCrosswalk, vehicleImmediateHazard := true } = false
#guard mustYield { location := Location.unmarkedCrosswalkAtIntersection, vehicleImmediateHazard := true } = false
#guard mustYield { location := Location.elsewhereOnRoadway, vehicleImmediateHazard := false } = false
#guard mustYield { location := Location.markedCrosswalk } = false
#guard officerMayStop { stopperIsPeaceOfficer := true, reasonablePersonSeesImmediateDanger := true } = true
#guard officerMayStop { stopperIsPeaceOfficer := true } = false
#guard officerMayStop { reasonablePersonSeesImmediateDanger := true } = false
#guard officerMayStop { } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- elsewhere, hazard (P01): outside crosswalk with vehicle an immediate hazard
#guard (mustYield {location := Location.elsewhereOnRoadway, vehicleImmediateHazard := true} == true)

-- elsewhere, no hazard (P01): only vehicles so near as to be an immediate hazard
#guard (mustYield {location := Location.elsewhereOnRoadway, vehicleImmediateHazard := false} == false)

-- marked crosswalk, hazard (P01): marked crosswalk excluded
#guard (mustYield {location := Location.markedCrosswalk, vehicleImmediateHazard := true} == false)

-- unmarked crosswalk at intersection, hazard (P01): unmarked crosswalk excluded
#guard (mustYield {location := Location.unmarkedCrosswalkAtIntersection, vehicleImmediateHazard := true} == false)

-- marked crosswalk, no hazard (P01): neither condition
#guard (mustYield {location := Location.markedCrosswalk} == false)

-- yield duty independent of stop limits (P01 P04): (c) limits stops, not the duty in (a)
#guard (mustYield {location := Location.elsewhereOnRoadway, vehicleImmediateHazard := true, reasonablePersonSeesImmediateDanger := false, stopperIsPeaceOfficer := true} == true)

-- officer, danger (P03): reasonably careful person would realize immediate danger
#guard (officerMayStop {vehicleImmediateHazard := true, reasonablePersonSeesImmediateDanger := true, stopperIsPeaceOfficer := true} == true)

-- officer, no danger (P03): shall not stop unless danger
#guard (officerMayStop {vehicleImmediateHazard := true, reasonablePersonSeesImmediateDanger := false, stopperIsPeaceOfficer := true} == false)

-- officer, no danger, no hazard (P03): no danger
#guard (officerMayStop {reasonablePersonSeesImmediateDanger := false, stopperIsPeaceOfficer := true} == false)

-- non-officer (P03): function requires the stopper be a peace officer
#guard (officerMayStop {vehicleImmediateHazard := true, reasonablePersonSeesImmediateDanger := true, stopperIsPeaceOfficer := false} == false)

-- officer, danger from human-powered device (P03): danger of collision with vehicle or human-powered device suffices
#guard (officerMayStop {location := Location.elsewhereOnRoadway, vehicleImmediateHazard := true, reasonablePersonSeesImmediateDanger := true, stopperIsPeaceOfficer := true} == true)

-- marked crosswalk with danger, no yield duty (P01): crosswalk excluded from (a)
#guard (mustYield {location := Location.markedCrosswalk, vehicleImmediateHazard := true, reasonablePersonSeesImmediateDanger := true} == false)

end CaliforniaLaw.VEH.S21954
