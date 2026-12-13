/-!
# Vehicle Code § 21374

Status: **passed**

## The law

Stats. 1976, Ch. 472. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** A local authority may mark or paint the surface of any street or highway under its jurisdiction, or of any state highway, with the approval of the Department of Transportation, with lines, arrows, or other suitable symbols for the purpose of directing visitors and tourists to local points of interest.

**P02** No such marking shall be of a color or configuration which, as determined by the Department of Transportation, would cause it to be confused with an official traffic control device.
-/

/-!
## Choices made where the text is open

- P01: "with the approval of the Department of Transportation" could apply to all markings or only to state highways; I applied it only to state highways (as the header suggests).
- P02: the ban applies only when the Department has determined the marking would be confused; an undetermined marking is treated as not confusable.
- A marking on a street under the local authority's own jurisdiction without Department of Transportation approval: "with the approval of the Department of Transportation" may attach only to "any state highway" or to the whole list.
-/

/-!
## Points a checker marked as unclear or missing

- 'with the approval of the Department of Transportation' could attach only to 'any state highway' or to both kinds of road. The model requires approval only for state highways; the comma placement supports that reading.
- The confusion bar works only after Caltrans actually makes a determination; a confusable marking with no Caltrans determination is treated as permitted.
-/

namespace CaliforniaLaw.VEH.S21374

/-- Kind of road surface being marked (P01). -/
inductive RoadKind where
  /-- A street or highway under the local authority's jurisdiction (P01). -/
  | localStreet
  /-- A state highway (P01). -/
  | stateHighway
  /-- Any other road (not covered by P01). -/
  | other
  deriving DecidableEq, Repr

/-- A proposed pavement marking by a local authority. -/
structure Case where
  /-- Whether the marker is a local authority (P01). -/
  isLocalAuthority : Bool := true
  /-- Kind of road surface marked (P01). -/
  road : RoadKind := RoadKind.localStreet
  /-- Whether the Department of Transportation approved the marking (P01; needed for state highways). -/
  caltransApproved : Bool := false
  /-- Whether the marking is lines, arrows, or other suitable symbols whose purpose is directing visitors and tourists to local points of interest (P01). -/
  isTouristDirectionMarking : Bool := true
  /-- Whether the Department of Transportation has determined the marking's color or configuration would cause it to be confused with an official traffic control device (P02). -/
  caltransFindsConfusable : Bool := false
  deriving DecidableEq, Repr

/-- Whether the local authority is permitted to make this marking under this section. True means permitted. Does not cover other legal requirements. -/
-- "A local authority may mark or paint the surface of any street or highway under its jurisdiction,
-- or of any state highway, with the approval of the Department of Transportation, with lines,
-- arrows, or other suitable symbols for the purpose of directing visitors and tourists to local
-- points of interest. No such marking shall be of a color or configuration which, as determined by
-- the Department of Transportation, would cause it to be confused with an official traffic control
-- device."
-- Reading: "with the approval of the Department" attaches to state highways only.
def markingPermitted (c : Case) : Bool :=
  c.isLocalAuthority && c.isTouristDirectionMarking && !c.caltransFindsConfusable &&
  (match c.road with
   | RoadKind.localStreet => true
   | RoadKind.stateHighway => c.caltransApproved
   | RoadKind.other => false)

#guard markingPermitted {} == true
#guard markingPermitted { road := RoadKind.stateHighway } == false
#guard markingPermitted { road := RoadKind.stateHighway, caltransApproved := true } == true
#guard markingPermitted { road := RoadKind.other, caltransApproved := true } == false
#guard markingPermitted { isLocalAuthority := false } == false
#guard markingPermitted { isTouristDirectionMarking := false } == false
#guard markingPermitted { caltransFindsConfusable := true } == false
#guard markingPermitted { road := RoadKind.stateHighway, caltransApproved := true, caltransFindsConfusable := true } == false
#guard markingPermitted { caltransApproved := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- local street, approved, tourist (P01): local authority may mark its streets
#guard (markingPermitted {road := RoadKind.localStreet, caltransApproved := true} == true)

-- state highway, approved (P01): state highway with Department approval
#guard (markingPermitted {road := RoadKind.stateHighway, caltransApproved := true} == true)

-- state highway, not approved (P01): state highway needs Department approval
#guard (markingPermitted {road := RoadKind.stateHighway, caltransApproved := false} == false)

-- state highway, approved, confusable (P01 P02): no marking confusable with official device
#guard (markingPermitted {road := RoadKind.stateHighway, caltransApproved := true, caltransFindsConfusable := true} == false)

-- local street, approved, confusable (P02): confusable marking prohibited
#guard (markingPermitted {road := RoadKind.localStreet, caltransApproved := true, caltransFindsConfusable := true} == false)

-- local street, not tourist marking (P01): purpose must be directing visitors to local points of interest
#guard (markingPermitted {road := RoadKind.localStreet, caltransApproved := true, isTouristDirectionMarking := false} == false)

-- not local authority (P01): permission given to a local authority
#guard (markingPermitted {isLocalAuthority := false, road := RoadKind.localStreet, caltransApproved := true} == false)

-- other road, approved (P01): only its own streets or state highways
#guard (markingPermitted {road := RoadKind.other, caltransApproved := true} == false)

-- state highway, approved, not tourist (P01): wrong purpose
#guard (markingPermitted {road := RoadKind.stateHighway, caltransApproved := true, isTouristDirectionMarking := false} == false)

-- not local authority, state highway approved (P01): not a local authority
#guard (markingPermitted {isLocalAuthority := false, road := RoadKind.stateHighway, caltransApproved := true} == false)

-- state highway, not approved, confusable (P01 P02): both conditions fail
#guard (markingPermitted {road := RoadKind.stateHighway, caltransApproved := false, caltransFindsConfusable := true} == false)

-- other road, not approved (P01): road not covered
#guard (markingPermitted {road := RoadKind.other, caltransApproved := false} == false)

end CaliforniaLaw.VEH.S21374
