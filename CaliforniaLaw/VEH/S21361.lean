/-!
# Vehicle Code § 21361

Status: **passed with doubts**

## The law

Stats. 1974, Ch. 545. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** (a) When the outermost boundaries of two or more intersections are confined within a distance of 200 feet, the Department of Transportation in respect to state highways, and a local authority with respect to highways under its jurisdiction, shall have the power to designate a single intersection by the installation and operation of traffic signals which may be supplemented by signs or markings.

**P02** When so designated, the single intersection shall be the legal intersection for the purposes of traffic movement and regulation.

**P03** (b) Whenever a single intersection has been designated by the
Department of Transportation or by local authorities as set forth in subdivision (a), the department or such authorities may designate marked crosswalks at certain locations within the intersection or contiguous thereto, and when the marked crosswalks are established, they shall constitute the only crosswalks at the intersection.

**P04** The department or the local authorities shall erect signs prohibiting pedestrian crossing at locations which, except for the provisions of this section, would constitute unmarked crosswalks.
-/

/-!
## Doubts

- Under P03, marked crosswalks become the only crosswalks only 'when the marked crosswalks are established' at the intersection. The facts record only whether this location has a designated marked crosswalk. There is no field for whether any marked crosswalks have been established under (b) at the intersection. The doc comment of isCrosswalk ('Only marked designated crosswalks count') therefore wipes out ordinary crosswalks even where the authority never used its power under (b). The same missing fact also leaves unclear when the P04 duty to post no-crossing signs applies. For example: Caltrans signals two intersections 150 feet apart as a single intersection but never designates any marked crosswalks. A pedestrian uses a corner that would ordinarily be an unmarked crosswalk. The section leaves that crosswalk in place, but here markedCrosswalkDesignated=false, so isCrosswalk comes out false. The facts also cannot tell whether no-crossing signs are required at that corner.
-/

/-!
## Choices made where the text is open

- Is a local authority barred from designating on a state highway (and Caltrans on a local road)? The model says yes, matching "in respect to state highways" and "highways under its jurisdiction".
- Does "within a distance of 200 feet" include exactly 200 feet? The model says yes.
- Does "installation and operation of traffic signals" require signals at every intersection in the cluster, or only some? The model uses the single Bool fact as given.
- Does a marked crosswalk need to be designated by the same authority that designated the single intersection? The model uses the single Bool fact as given.
- `isLegalCrosswalk` when no single intersection has been designated: the section does not apply, and whether ordinary crosswalks exist then is left to other law.
- Whether "marked crosswalks are established" requires the intersection designation already be valid, when the marked crosswalk exists but the cluster fails the 200-foot or signal test.
-/

/-!
## Points a checker marked as unclear or missing

- 'confined within a distance of 200 feet' is read as 200 feet or less, so exactly 200 qualifies. That is a fair reading.
- The code reads the Caltrans/local split as exclusive: Caltrans acts only on state highways and a local authority only on non-state highways. The words assign each authority 'in respect to' its highways, so this is a fair reading.
- P03 makes marked crosswalks the only crosswalks only once they 'are established'. Before any are established, the code still says false for an ordinary unmarked crosswalk location, and it does not model P04's duty to erect signs.
-/

namespace CaliforniaLaw.VEH.S21361

/-- Who has jurisdiction over the highway (P01). -/
inductive Authority where
  /-- Department of Transportation, for state highways. -/
  | caltrans
  /-- A local authority, for highways under its jurisdiction. -/
  | localAuthority
  deriving DecidableEq, Repr

/-- Facts about a cluster of intersections and any crosswalk (P01-P04). -/
structure Case where
  /-- Distance in feet within which the outermost boundaries of the intersections are confined (P01). -/
  confinedDistanceFeet : Nat := 0
  /-- Number of intersections in the cluster (P01). -/
  intersectionCount : Nat := 2
  /-- The authority acting (P01). -/
  actor : Authority := .localAuthority
  /-- The highway is a state highway (P01). -/
  isStateHighway : Bool := false
  /-- Traffic signals have been installed and are operating to designate the single intersection (P01). -/
  signalsInstalledAndOperating : Bool := false
  /-- A location is a marked crosswalk designated by the authority (P03). -/
  crosswalkMarkedAndDesignated : Bool := false
  /-- The crosswalk is within the single intersection or contiguous to it (P03). -/
  crosswalkWithinOrContiguous : Bool := false
  /-- A location would be an unmarked crosswalk but for this section (P04). -/
  locationWouldBeUnmarkedCrosswalk : Bool := false
  deriving DecidableEq, Repr

/-- True if the cluster is a single legal intersection for traffic movement and regulation (P01, P02). Does NOT cover crosswalks. -/
/- "When the outermost boundaries of two or more intersections are confined within a distance of 200 feet, the Department of Transportation in respect to state highways, and a local authority with respect to highways under its jurisdiction, shall have the power to designate a single intersection by the installation and operation of traffic signals ... When so designated, the single intersection shall be the legal intersection"
   Readings: "within 200 feet" includes exactly 200; Caltrans acts only on state highways and a local authority only on non-state highways. -/
def isSingleLegalIntersection (c : Case) : Bool :=
  decide (c.confinedDistanceFeet ≤ 200) && decide (c.intersectionCount ≥ 2) &&
    c.signalsInstalledAndOperating &&
    (match c.actor with
     | Authority.caltrans => c.isStateHighway
     | Authority.localAuthority => !c.isStateHighway)

/-- True if the location is a legal crosswalk at the intersection (P03); false if it is not a crosswalk, so crossing there must be signed as prohibited (P04). Does NOT cover whether signs were actually erected. -/
/- "the department or such authorities may designate marked crosswalks at certain locations within the intersection or contiguous thereto, and when the marked crosswalks are established, they shall constitute the only crosswalks at the intersection."
   "... signs prohibiting pedestrian crossing at locations which, except for the provisions of this section, would constitute unmarked crosswalks."
   So only a designated marked crosswalk within or contiguous to a designated single intersection is legal; an unmarked location is not. -/
def isLegalCrosswalk (c : Case) : Bool :=
  isSingleLegalIntersection c && c.crosswalkMarkedAndDesignated && c.crosswalkWithinOrContiguous

#guard isSingleLegalIntersection { confinedDistanceFeet := 200, signalsInstalledAndOperating := true }
#guard !isSingleLegalIntersection { confinedDistanceFeet := 201, signalsInstalledAndOperating := true }
#guard isSingleLegalIntersection { confinedDistanceFeet := 199, signalsInstalledAndOperating := true }
#guard !isSingleLegalIntersection { confinedDistanceFeet := 100, intersectionCount := 1, signalsInstalledAndOperating := true }
#guard !isSingleLegalIntersection { confinedDistanceFeet := 100, signalsInstalledAndOperating := false }
#guard isSingleLegalIntersection { confinedDistanceFeet := 100, actor := .caltrans, isStateHighway := true, signalsInstalledAndOperating := true }
#guard !isSingleLegalIntersection { confinedDistanceFeet := 100, actor := .caltrans, isStateHighway := false, signalsInstalledAndOperating := true }
#guard !isSingleLegalIntersection { confinedDistanceFeet := 100, actor := .localAuthority, isStateHighway := true, signalsInstalledAndOperating := true }
#guard isLegalCrosswalk { confinedDistanceFeet := 100, signalsInstalledAndOperating := true, crosswalkMarkedAndDesignated := true, crosswalkWithinOrContiguous := true }
#guard !isLegalCrosswalk { confinedDistanceFeet := 100, signalsInstalledAndOperating := true, crosswalkMarkedAndDesignated := true, crosswalkWithinOrContiguous := false }
#guard !isLegalCrosswalk { confinedDistanceFeet := 100, signalsInstalledAndOperating := true, locationWouldBeUnmarkedCrosswalk := true }
#guard !isLegalCrosswalk { confinedDistanceFeet := 201, signalsInstalledAndOperating := true, crosswalkMarkedAndDesignated := true, crosswalkWithinOrContiguous := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly 200 feet, local (P01 P02): within 200 feet includes 200
#guard (isSingleLegalIntersection {confinedDistanceFeet := 200, intersectionCount := 2, actor := Authority.localAuthority, isStateHighway := false, signalsInstalledAndOperating := true} == true)

-- 201 feet (P01): beyond 200 feet
#guard (isSingleLegalIntersection {confinedDistanceFeet := 201, intersectionCount := 2, actor := Authority.localAuthority, isStateHighway := false, signalsInstalledAndOperating := true} == false)

-- 199 feet (P01 P02): within 200 feet
#guard (isSingleLegalIntersection {confinedDistanceFeet := 199, intersectionCount := 2, actor := Authority.localAuthority, isStateHighway := false, signalsInstalledAndOperating := true} == true)

-- no signals (P01): designation is by installation and operation of signals
#guard (isSingleLegalIntersection {confinedDistanceFeet := 150, intersectionCount := 2, actor := Authority.localAuthority, isStateHighway := false} == false)

-- only one intersection (P01): two or more intersections required
#guard (isSingleLegalIntersection {confinedDistanceFeet := 150, intersectionCount := 1, actor := Authority.localAuthority, isStateHighway := false, signalsInstalledAndOperating := true} == false)

-- three intersections (P01 P02): two or more
#guard (isSingleLegalIntersection {confinedDistanceFeet := 150, intersectionCount := 3, actor := Authority.localAuthority, isStateHighway := false, signalsInstalledAndOperating := true} == true)

-- Caltrans on state highway (P01 P02): department acts for state highways
#guard (isSingleLegalIntersection {confinedDistanceFeet := 180, intersectionCount := 2, actor := Authority.caltrans, isStateHighway := true, signalsInstalledAndOperating := true} == true)

-- Caltrans on non-state highway (P01): department's power is in respect to state highways
#guard (isSingleLegalIntersection {confinedDistanceFeet := 180, intersectionCount := 2, actor := Authority.caltrans, isStateHighway := false, signalsInstalledAndOperating := true} == false)

-- local authority on state highway (P01): local power only for highways under its jurisdiction; state highways belong to the department
#guard (isSingleLegalIntersection {confinedDistanceFeet := 180, intersectionCount := 2, actor := Authority.localAuthority, isStateHighway := true, signalsInstalledAndOperating := true} == false)

-- Caltrans state highway 201 feet (P01): beyond 200 feet
#guard (isSingleLegalIntersection {confinedDistanceFeet := 201, intersectionCount := 2, actor := Authority.caltrans, isStateHighway := true, signalsInstalledAndOperating := true} == false)

-- marked crosswalk within designated intersection (P03): designated marked crosswalk
#guard (isLegalCrosswalk {confinedDistanceFeet := 150, intersectionCount := 2, actor := Authority.localAuthority, isStateHighway := false, signalsInstalledAndOperating := true, crosswalkMarkedAndDesignated := true, crosswalkWithinOrContiguous := true} == true)

-- would-be unmarked crosswalk (P03 P04): marked crosswalks are the only crosswalks
#guard (isLegalCrosswalk {confinedDistanceFeet := 150, intersectionCount := 2, actor := Authority.localAuthority, isStateHighway := false, signalsInstalledAndOperating := true, locationWouldBeUnmarkedCrosswalk := true} == false)

-- marked but not within or contiguous (P03): crosswalks must be within or contiguous to the intersection
#guard (isLegalCrosswalk {confinedDistanceFeet := 150, intersectionCount := 2, actor := Authority.localAuthority, isStateHighway := false, signalsInstalledAndOperating := true, crosswalkMarkedAndDesignated := true} == false)

-- marked, within, also would be unmarked (P03): it is a designated marked crosswalk
#guard (isLegalCrosswalk {confinedDistanceFeet := 150, intersectionCount := 2, actor := Authority.localAuthority, isStateHighway := false, signalsInstalledAndOperating := true, crosswalkMarkedAndDesignated := true, crosswalkWithinOrContiguous := true, locationWouldBeUnmarkedCrosswalk := true} == true)

-- Caltrans marked crosswalk at 200 feet (P01 P03): designated intersection, designated marked crosswalk
#guard (isLegalCrosswalk {confinedDistanceFeet := 200, intersectionCount := 2, actor := Authority.caltrans, isStateHighway := true, signalsInstalledAndOperating := true, crosswalkMarkedAndDesignated := true, crosswalkWithinOrContiguous := true} == true)

-- within, not marked (P03): only marked crosswalks count
#guard (isLegalCrosswalk {confinedDistanceFeet := 150, intersectionCount := 2, actor := Authority.localAuthority, isStateHighway := false, signalsInstalledAndOperating := true, crosswalkWithinOrContiguous := true} == false)

end CaliforniaLaw.VEH.S21361
