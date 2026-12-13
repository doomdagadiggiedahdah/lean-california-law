/-!
# Vehicle Code § 22450

Status: **passed**

## The law

Stats. 2007, Ch. 630, Sec. 8 (AB 1728, 2007-08 session). In force from 2008-01-01.

**P01** (a) The driver of any vehicle approaching a stop sign at the entrance to, or within, an intersection shall stop at a limit line, if marked, otherwise before entering the crosswalk on the near side of the intersection.

**P02** If there is no limit line or crosswalk, the driver shall stop at the entrance to the intersecting roadway.

**P03** (b) The driver of a vehicle approaching a stop sign at a railroad grade crossing shall stop at a limit line, if marked, otherwise before crossing the first track or entrance to the railroad grade crossing.

**P04** (c) Notwithstanding any other provision of law, a local authority may adopt rules and regulations by ordinance or resolution providing for the placement of a stop sign at any location on a highway under its jurisdiction where the stop sign would enhance traffic safety.
-/

/-!
## Choices made where the text is open

- P04: "where the stop sign would enhance traffic safety" is a judgment left to the local authority or a court. I used the single yes/no field wouldEnhanceTrafficSafety as given. Who decides it?
- P04: I read "may adopt rules ... by ordinance or resolution" as needing all three facts (highway under its jurisdiction, adopted by ordinance or resolution, enhances safety). Confirm.
- P01/P02: "no limit line or crosswalk" in P02 is read as the fallback after P01 (limit line first, then crosswalk, then entrance to the intersecting roadway).
- P01: if a stop sign is at an intersection but absent (stopSignPresent false), I return notCovered. Confirm.
- Whether P04 authority depends on a stop sign already being in place (`stopSignPresent`): P04 speaks of "placement", so a sign not yet there seems fine, but the section does not say whether an existing sign changes anything. Left out.
- A railroad grade crossing that is also within an intersection: the `Location` type allows only one value, and the section does not say whether P01/P02 or P03 controls. Left out.
- Under P02, "no limit line or crosswalk" when a crosswalk exists only on the far side: the `crosswalkOnNearSide` field only records the near side, so whether a far-side crosswalk alone triggers P02 is not captured. Left out.
-/

/-!
## Points a checker marked as unclear or missing

- Location is a single choice, so a stop sign at a railroad grade crossing that is also at or within an intersection cannot be expressed. In that case P01/P02 and P03 could both apply (limit line, or the crosswalk/roadway entrance vs. the first track). The code must pick one, though the words may require both duties or a choice between them.
-/

namespace CaliforniaLaw.VEH.S22450

/-- Where the driver is approaching a stop sign. -/
inductive Location where
  /-- Stop sign at the entrance to, or within, an intersection (P01, P02). -/
  | intersection
  /-- Stop sign at a railroad grade crossing (P03). -/
  | railroadCrossing
  /-- Any other place (the section requires nothing there). -/
  | other
  deriving DecidableEq, Repr

/-- The facts about one approach to a stop sign (and one proposed sign). -/
structure Case where
  /-- Where the vehicle is approaching a stop sign (P01, P03). -/
  location : Location := Location.intersection
  /-- True if the driver is approaching a stop sign that is actually in place
      (P01, P03). False means there is no stop sign for this driver. -/
  stopSignPresent : Bool := true
  /-- True if a limit line is marked at this stop sign, whether at the intersection
      or at the railroad grade crossing (P01, P03). -/
  limitLineMarked : Bool := false
  /-- True if there is a crosswalk on the near side of the intersection
      (P01, P02). Whether a crosswalk exists is taken as a plain fact; the
      section does not define it. Only relevant at intersections. -/
  crosswalkOnNearSide : Bool := false
  /-- True if the proposed stop-sign location is on a highway under the
      jurisdiction of the local authority that wants to place it (P04). -/
  highwayUnderLocalJurisdiction : Bool := false
  /-- True if the local authority adopted the rule by ordinance or resolution
      (P04). False if it acted some other way. -/
  adoptedByOrdinanceOrResolution : Bool := false
  /-- True if the stop sign at this location would enhance traffic safety (P04).
      The section leaves this judgment open; it is a single yes/no field
      giving the answer to that question. -/
  wouldEnhanceTrafficSafety : Bool := false
  deriving DecidableEq, Repr

/-- Where the driver must stop. -/
inductive StopPoint where
  /-- At the marked limit line (P01, P03). -/
  | limitLine
  /-- Before entering the crosswalk on the near side of the intersection (P01). -/
  | beforeCrosswalk
  /-- At the entrance to the intersecting roadway (P02). -/
  | entranceToIntersectingRoadway
  /-- Before crossing the first track or the entrance to the railroad grade
      crossing (P03). -/
  | beforeFirstTrackOrCrossingEntrance
  /-- The section sets no stopping place for this case (no stop sign, or a
      location other than an intersection or railroad grade crossing). -/
  | notCovered
  deriving DecidableEq, Repr

/-- The place where the driver approaching the stop sign must stop, under P01 to
    P03. A marked limit line takes priority; at intersections, otherwise the
    near-side crosswalk, otherwise the entrance to the intersecting roadway. It
    does NOT cover penalties, right-of-way after stopping, or the P04 question
    of whether a sign may be placed. -/
-- P01: "shall stop at a limit line, if marked, otherwise before entering the
--   crosswalk on the near side of the intersection."
-- P02: "If there is no limit line or crosswalk, the driver shall stop at the
--   entrance to the intersecting roadway."
-- P03: "shall stop at a limit line, if marked, otherwise before crossing the
--   first track or entrance to the railroad grade crossing."
-- Plain reading: P02 is the last fallback after P01. No sign means notCovered.
def stopPoint (c : Case) : StopPoint :=
  if c.stopSignPresent = false then StopPoint.notCovered
  else
    match c.location with
    | Location.intersection =>
      if c.limitLineMarked then StopPoint.limitLine
      else if c.crosswalkOnNearSide then StopPoint.beforeCrosswalk
      else StopPoint.entranceToIntersectingRoadway
    | Location.railroadCrossing =>
      if c.limitLineMarked then StopPoint.limitLine
      else StopPoint.beforeFirstTrackOrCrossingEntrance
    | Location.other => StopPoint.notCovered

/-- True if under P04 the local authority may place the stop sign at this
    location by ordinance or resolution: the highway is under its jurisdiction,
    it acted by ordinance or resolution, and the sign would enhance traffic
    safety. It does NOT cover the driver's duty to stop, or any other limits
    outside this section. -/
-- P04: "a local authority may adopt rules and regulations by ordinance or
--   resolution providing for the placement of a stop sign at any location on a
--   highway under its jurisdiction where the stop sign would enhance traffic
--   safety." All three conditions are required (plain reading).
def localAuthorityMayPlaceSign (c : Case) : Bool :=
  c.highwayUnderLocalJurisdiction && c.adoptedByOrdinanceOrResolution &&
    c.wouldEnhanceTrafficSafety

#guard stopPoint {} == StopPoint.entranceToIntersectingRoadway
#guard stopPoint { limitLineMarked := true } == StopPoint.limitLine
#guard stopPoint { limitLineMarked := true, crosswalkOnNearSide := true } == StopPoint.limitLine
#guard stopPoint { crosswalkOnNearSide := true } == StopPoint.beforeCrosswalk
#guard stopPoint { location := Location.railroadCrossing } == StopPoint.beforeFirstTrackOrCrossingEntrance
#guard stopPoint { location := Location.railroadCrossing, limitLineMarked := true } == StopPoint.limitLine
#guard stopPoint { location := Location.railroadCrossing, crosswalkOnNearSide := true } == StopPoint.beforeFirstTrackOrCrossingEntrance
#guard stopPoint { location := Location.other, limitLineMarked := true } == StopPoint.notCovered
#guard stopPoint { stopSignPresent := false, limitLineMarked := true } == StopPoint.notCovered
#guard localAuthorityMayPlaceSign { highwayUnderLocalJurisdiction := true, adoptedByOrdinanceOrResolution := true, wouldEnhanceTrafficSafety := true } == true
#guard localAuthorityMayPlaceSign { highwayUnderLocalJurisdiction := false, adoptedByOrdinanceOrResolution := true, wouldEnhanceTrafficSafety := true } == false
#guard localAuthorityMayPlaceSign { highwayUnderLocalJurisdiction := true, adoptedByOrdinanceOrResolution := false, wouldEnhanceTrafficSafety := true } == false
#guard localAuthorityMayPlaceSign { highwayUnderLocalJurisdiction := true, adoptedByOrdinanceOrResolution := true, wouldEnhanceTrafficSafety := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- intersection, limit line, no crosswalk (P01): P01: stop at a limit line, if marked
#guard (stopPoint ({ location := Location.intersection, limitLineMarked := true, crosswalkOnNearSide := false } : Case) == StopPoint.limitLine)

-- intersection, limit line and crosswalk (P01): P01: marked limit line comes first; crosswalk only 'otherwise'
#guard (stopPoint ({ location := Location.intersection, limitLineMarked := true, crosswalkOnNearSide := true } : Case) == StopPoint.limitLine)

-- intersection, crosswalk, no limit line (P01): P01: otherwise before entering the near-side crosswalk
#guard (stopPoint ({ location := Location.intersection, limitLineMarked := false, crosswalkOnNearSide := true } : Case) == StopPoint.beforeCrosswalk)

-- intersection, neither limit line nor crosswalk (P01 P02): P02: no limit line or crosswalk, stop at entrance to intersecting roadway
#guard (stopPoint ({ location := Location.intersection, limitLineMarked := false, crosswalkOnNearSide := false } : Case) == StopPoint.entranceToIntersectingRoadway)

-- railroad, limit line (P03): P03: stop at a limit line, if marked
#guard (stopPoint ({ location := Location.railroadCrossing, limitLineMarked := true } : Case) == StopPoint.limitLine)

-- railroad, no limit line (P03): P03: otherwise before the first track or crossing entrance
#guard (stopPoint ({ location := Location.railroadCrossing, limitLineMarked := false } : Case) == StopPoint.beforeFirstTrackOrCrossingEntrance)

-- railroad, no limit line, crosswalk flag set (P03): P03 says nothing about crosswalks; crosswalk only matters at intersections
#guard (stopPoint ({ location := Location.railroadCrossing, limitLineMarked := false, crosswalkOnNearSide := true } : Case) == StopPoint.beforeFirstTrackOrCrossingEntrance)

-- railroad, limit line, crosswalk flag set (P03): P03: marked limit line
#guard (stopPoint ({ location := Location.railroadCrossing, limitLineMarked := true, crosswalkOnNearSide := true } : Case) == StopPoint.limitLine)

-- intersection, no stop sign (P01): P01 applies only to a driver approaching a stop sign
#guard (stopPoint ({ location := Location.intersection, stopSignPresent := false, limitLineMarked := true, crosswalkOnNearSide := true } : Case) == StopPoint.notCovered)

-- railroad, no stop sign (P03): P03 applies only to a driver approaching a stop sign
#guard (stopPoint ({ location := Location.railroadCrossing, stopSignPresent := false, limitLineMarked := false } : Case) == StopPoint.notCovered)

-- other location with stop sign and limit line (P01 P03): section sets stopping places only at intersections and railroad grade crossings
#guard (stopPoint ({ location := Location.other, stopSignPresent := true, limitLineMarked := true } : Case) == StopPoint.notCovered)

-- other location, nothing marked (P01 P03): no stopping place set outside intersections and railroad crossings
#guard (stopPoint ({ location := Location.other } : Case) == StopPoint.notCovered)

-- P04 all conditions met (P04): highway under its jurisdiction, ordinance/resolution, enhances safety
#guard (localAuthorityMayPlaceSign ({ highwayUnderLocalJurisdiction := true, adoptedByOrdinanceOrResolution := true, wouldEnhanceTrafficSafety := true } : Case) == true)

-- P04 not its jurisdiction (P04): must be a highway under its jurisdiction
#guard (localAuthorityMayPlaceSign ({ highwayUnderLocalJurisdiction := false, adoptedByOrdinanceOrResolution := true, wouldEnhanceTrafficSafety := true } : Case) == false)

-- P04 not by ordinance or resolution (P04): rules must be adopted by ordinance or resolution
#guard (localAuthorityMayPlaceSign ({ highwayUnderLocalJurisdiction := true, adoptedByOrdinanceOrResolution := false, wouldEnhanceTrafficSafety := true } : Case) == false)

-- P04 would not enhance safety (P04): only where the sign would enhance traffic safety
#guard (localAuthorityMayPlaceSign ({ highwayUnderLocalJurisdiction := true, adoptedByOrdinanceOrResolution := true, wouldEnhanceTrafficSafety := false } : Case) == false)

-- P04 nothing met (P04): none of the P04 conditions met
#guard (localAuthorityMayPlaceSign ({} : Case) == false)

-- P04 only safety met (P04): jurisdiction and ordinance/resolution both missing
#guard (localAuthorityMayPlaceSign ({ highwayUnderLocalJurisdiction := false, adoptedByOrdinanceOrResolution := false, wouldEnhanceTrafficSafety := true } : Case) == false)

-- P04 at other location (P04): P04: any location on a highway under its jurisdiction, not only intersections
#guard (localAuthorityMayPlaceSign ({ location := Location.other, highwayUnderLocalJurisdiction := true, adoptedByOrdinanceOrResolution := true, wouldEnhanceTrafficSafety := true } : Case) == true)

-- P04 at railroad crossing (P04): P04: any location; limit line irrelevant
#guard (localAuthorityMayPlaceSign ({ location := Location.railroadCrossing, limitLineMarked := true, highwayUnderLocalJurisdiction := true, adoptedByOrdinanceOrResolution := true, wouldEnhanceTrafficSafety := true } : Case) == true)

-- P04 fields do not affect stop point (P01 P04): driver's stopping place under P01 does not depend on P04 facts
#guard (stopPoint ({ location := Location.intersection, crosswalkOnNearSide := true, highwayUnderLocalJurisdiction := true, adoptedByOrdinanceOrResolution := true, wouldEnhanceTrafficSafety := true } : Case) == StopPoint.beforeCrosswalk)

end CaliforniaLaw.VEH.S22450
