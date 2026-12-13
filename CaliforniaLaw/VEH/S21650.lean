/-!
# Vehicle Code § 21650

Status: **passed with doubts**

## The law

Stats. 2013, Ch. 426, Sec. 2 (AB 946, 2013-14 session). In force from 2014-01-01.

**P01** Upon all highways, a vehicle shall be driven upon the right half of the roadway, except as follows:

**P02** (a) When overtaking and passing another vehicle proceeding in the same direction under the rules governing that movement.

**P03** (b) When placing a vehicle in a lawful position for, and when the vehicle is lawfully making, a left turn.

**P04** (c) When the right half of a roadway is closed to traffic under construction or repair.

**P05** (d) Upon a roadway restricted to one-way traffic.

**P06** (e) When the roadway is not of sufficient width.

**P07** (f) When the vehicle is necessarily traveling so slowly as to impede the normal movement of traffic, that portion of the highway adjacent to the right edge of the roadway may be utilized temporarily when in a condition permitting safe operation.

**P08** (g) This section does not prohibit the operation of bicycles on any shoulder of a highway, on any sidewalk, on any bicycle path within a highway, or along any crosswalk or bicycle path crossing, where the operation is not otherwise prohibited by this code or local ordinance.

**P09** (h) This section does not prohibit the operation of a transit bus on the shoulder of a state highway in conjunction with the implementation of a
program authorized pursuant to Section 148.1 of the Streets and Highways Code on state highways within the areas served by the transit services of the Monterey-Salinas Transit District or the Santa Cruz Metropolitan Transit District.
-/

/-!
## Doubts

- P08 protects bicycles on 'any shoulder' of a highway. But the `shoulder` value is defined as the right-side shoulder only, and a left-side shoulder is put in `otherOffRoadway`, which P08 does not cover. So a bicycle on a left shoulder cannot get the P08 result. For example: A cyclist rides on the left shoulder of a two-way highway or a divided highway. No ordinance or other code section prohibits it, and none of P02 to P06 applies. The section says it does not prohibit this. The facts have to use position = otherOffRoadway, and complies returns false.
-/

/-!
## Choices made where the text is open

- P07 "temporarily" is undefined in the section; I used the single `useIsTemporary` field as given. A person or court must decide what counts as temporary.
- P02 and P03 "lawful"/"under the rules governing that movement" depend on other sections; taken as given in the yes/no fields.
- P06 "not of sufficient width" is left to a court; taken from the `roadwayTooNarrow` field.
- P02 to P06 are read as lifting only the right-half duty, for any position (per the header); a person should confirm this, e.g. whether a vehicle on a median or sidewalk during an exception should count as complying.
- P08 "any shoulder" is applied to either side; P07 limits to the right edge. Confirm this difference is intended.
- P08 and P09 say "This section does not prohibit" while P07 says "may be utilized"; I treated all three as exceptions to the right-half duty. No fact seems missing in the list of facts.
- The brief's note on "seventh day" phrases does not apply to this section.
- Whether exceptions (a)–(e) (P02–P06) excuse driving off the roadway entirely (shoulder, sidewalk, median), or only driving on the roadway outside the right half; e.g. a car on the shoulder past a closed right half, or on a sidewalk while overtaking.
- Whether exceptions (a)–(e) must also meet P07's conditions (slow, safe, temporary) when the vehicle ends up on the right-edge portion.
- Whether a bicycle on a sidewalk or path that is "otherwise prohibited" violates this section (P08 only says this section does not prohibit it; the section's own duty speaks of the roadway).
- What "temporarily" in P07 means (no distance or time given).
- Whether any vehicle off the roadway outside the places P07–P09 list (e.g. a car on a sidewalk, any vehicle in a median) is governed by this section at all, since P01 speaks only of the roadway.
- Conduct before 2014-01-01 (earlier version of the section not given).
-/

/-!
## Points a checker marked as unclear or missing

- P02-P06 are coded as lifting the right-half duty wherever the vehicle is, so e.g. complies {position := Position.sidewalk, oneWayRoadway := true} = true and {position := Position.otherOffRoadway, roadwayTooNarrow := true} = true. The section only says the vehicle must be on the right half 'except as follows'. Another reading is that (d) and (e) only allow the rest of the roadway, not sidewalks or medians, and that (a)-(c) only allow the movement itself. The code states its choice, and it is a fair reading of an exception to a single duty.
- P03 says 'when placing ... in a lawful position for, and when ... lawfully making, a left turn'. The code joins the two with OR in one field (lawfulLeftTurn). The 'and' lists two covered moments, so OR is the natural reading.
- P02 'under the rules governing that movement' and P03 'lawful' are each folded into one Bool, so the lawfulness is decided outside this section. That is reasonable because the section points to other rules.
- P07 'temporarily' is one yes/no judgment (useIsTemporary). The section gives no measure, so this is acceptable.
- Position.rightEdgeStrip is defined as adjacent to the right edge, but rightEdgeOk also requires adjacentToRightEdge = true. A case with rightEdgeStrip and adjacentToRightEdge = false (inconsistent facts) gets false even when every other P07 condition holds. Facts entered correctly are not affected.
- there is no date field. Conduct before 2014-01-01 (when this version took effect) cannot be expressed; the docstring says it is not covered.
- P08's 'otherwise prohibited by this code or local ordinance' is one Bool for the whole operation; which other provisions apply cannot be expressed. This is fine for the section's own logic.
-/

namespace CaliforniaLaw.VEH.S21650

/-- What kind of vehicle is being driven (P01, P08, P09). -/
inductive VehicleKind where
  /-- A bicycle (P08). -/
  | bicycle
  /-- A transit bus (P09). -/
  | transitBus
  /-- Any other vehicle. -/
  | other
  deriving DecidableEq, Repr

/-- Where the vehicle is at the moment in question (P01, P08, P09). -/
inductive Position where
  /-- On the right half of the roadway (P01). -/
  | rightHalf
  /-- On the roadway, but not on the right half (for example the left half or over the center) (P01). -/
  | notRightHalf
  /-- On a shoulder of the highway, on either side, as the word is ordinarily understood (P08, P09; also P07 if `adjacentToRightEdge` is true). -/
  | shoulder
  /-- On a strip of the highway outside the roadway, adjacent to its right edge, that is not a shoulder, for example an unpaved dirt strip. Only P07 can apply to it (P07). -/
  | rightEdgeStrip
  /-- Anywhere else outside the roadway that is not one of the other values, for example a median (P01). -/
  | otherOffRoadway
  /-- On a sidewalk (P08). -/
  | sidewalk
  /-- On a bicycle path within a highway (P08). -/
  | bicyclePath
  /-- Along a crosswalk or a bicycle path crossing (P08). -/
  | crosswalkOrPathCrossing
  deriving DecidableEq, Repr

/-- The facts about one vehicle on one highway at one moment. -/
structure Case where
  /-- The kind of vehicle (P01, P08, P09). -/
  kind : VehicleKind := VehicleKind.other
  /-- Where the vehicle is (P01). -/
  position : Position := Position.rightHalf
  /-- The vehicle is on a highway (P01). -/
  onHighway : Bool := true
  /-- The vehicle is overtaking and passing another vehicle proceeding in the same direction, and doing so under the rules governing that movement (the other sections on overtaking decide this; one yes/no field) (P02). -/
  overtakingLawfully : Bool := false
  /-- The vehicle is placing itself in a lawful position for a left turn, or is lawfully making a left turn (a court or other sections decide "lawful"; one yes/no field) (P03). -/
  lawfulLeftTurn : Bool := false
  /-- The right half of the roadway is closed to traffic because of construction or repair (P04). -/
  rightHalfClosed : Bool := false
  /-- The roadway is restricted to one-way traffic (P05). -/
  oneWayRoadway : Bool := false
  /-- The roadway is not of sufficient width (P06). -/
  roadwayTooNarrow : Bool := false
  /-- The vehicle is necessarily traveling so slowly that it impedes the normal movement of traffic (P07). -/
  necessarilySlow : Bool := false
  /-- The vehicle's position (shoulder or strip) is the portion of the highway adjacent to the right edge of the roadway; false for a left-side shoulder (P07). -/
  adjacentToRightEdge : Bool := false
  /-- The condition of the right-edge portion permits safe operation (P07). -/
  rightEdgeSafe : Bool := false
  /-- The use of the right-edge portion is "temporary" in the sense of P07. The section does not define the word; this is one yes/no judgment by the person filling in the case, not derived from any distance or time (P07). -/
  useIsTemporary : Bool := false
  /-- The operation at this position is otherwise prohibited by the Vehicle Code or a local ordinance (P08). -/
  otherwiseProhibited : Bool := false
  /-- The highway is a state highway (P09). -/
  stateHighway : Bool := false
  /-- The bus operation is in conjunction with a program authorized under Section 148.1 of the Streets and Highways Code (P09). -/
  section148Program : Bool := false
  /-- The state highway is within the area served by the Monterey-Salinas Transit District or the Santa Cruz Metropolitan Transit District (P09). -/
  inNamedTransitDistrictArea : Bool := false
  deriving DecidableEq, Repr

/-- P02-P06: any one of the listed exceptions to the right-half duty.
"(a) When overtaking and passing another vehicle proceeding in the same direction under the rules governing that movement."
"(b) When placing a vehicle in a lawful position for, and when the vehicle is lawfully making, a left turn."
"(c) When the right half of a roadway is closed to traffic under construction or repair."
"(d) Upon a roadway restricted to one-way traffic."
"(e) When the roadway is not of sufficient width."
They lift only the duty to be on the right half (reading fixed by the header). -/
def exceptionApplies (c : Case) : Bool :=
  c.overtakingLawfully || c.lawfulLeftTurn || c.rightHalfClosed ||
    c.oneWayRoadway || c.roadwayTooNarrow

/-- P07: "When the vehicle is necessarily traveling so slowly as to impede the normal
movement of traffic, that portion of the highway adjacent to the right edge of the
roadway may be utilized temporarily when in a condition permitting safe operation."
All of: slow, adjacent to right edge, safe, temporary; position shoulder or strip.
"Temporarily" is a single yes/no field (plainest reading). -/
def rightEdgeOk (c : Case) : Bool :=
  (c.position == Position.shoulder || c.position == Position.rightEdgeStrip) &&
    c.adjacentToRightEdge && c.necessarilySlow && c.rightEdgeSafe && c.useIsTemporary

/-- P08: "This section does not prohibit the operation of bicycles on any shoulder of a
highway, on any sidewalk, on any bicycle path within a highway, or along any crosswalk
or bicycle path crossing, where the operation is not otherwise prohibited by this code
or local ordinance." -/
def bicycleOk (c : Case) : Bool :=
  c.kind == VehicleKind.bicycle && !c.otherwiseProhibited &&
    (c.position == Position.shoulder || c.position == Position.sidewalk ||
      c.position == Position.bicyclePath || c.position == Position.crosswalkOrPathCrossing)

/-- P09: "This section does not prohibit the operation of a transit bus on the shoulder
of a state highway in conjunction with the implementation of a program authorized
pursuant to Section 148.1 of the Streets and Highways Code on state highways within the
areas served by the transit services of the Monterey-Salinas Transit District or the
Santa Cruz Metropolitan Transit District." -/
def busOk (c : Case) : Bool :=
  c.kind == VehicleKind.transitBus && c.position == Position.shoulder &&
    c.stateHighway && c.section148Program && c.inNamedTransitDistrictArea

/-- Whether the vehicle's position complies with this section. A vehicle not on a highway is not covered; answer true. Otherwise true only if:
- position is `rightHalf`; or
- position is anything other than `rightHalf` and any of P02 to P06 applies (overtaking, left turn, right half closed, one-way roadway, roadway too narrow). These exceptions lift only this section's duty to be on the right half, wherever the vehicle then is (for example the shoulder past a closed right half). The section is not explicit on this; the choice made is that P02 to P06 do not need P07's conditions, and they are read as lifting the duty only, so other law that bars sidewalks or medians is not covered; or
- position is `shoulder` or `rightEdgeStrip`, adjacentToRightEdge is true, and necessarilySlow, rightEdgeSafe and useIsTemporary are all true (P07); or
- position is `shoulder` (either side), `sidewalk`, `bicyclePath` or `crosswalkOrPathCrossing`, kind is `bicycle` and not otherwiseProhibited (P08); or
- position is `shoulder` (either side), kind is `transitBus`, stateHighway, section148Program and inNamedTransitDistrictArea all true (P09).
Otherwise false. Assumes the version in force from 2014-01-01; driving before that date is NOT covered (no date field). Does NOT cover other Vehicle Code violations. -/
-- P01: "Upon all highways, a vehicle shall be driven upon the right half of the roadway, except as follows:"
def complies (c : Case) : Bool :=
  !c.onHighway || c.position == Position.rightHalf || exceptionApplies c ||
    rightEdgeOk c || bicycleOk c || busOk c

-- Tests
#guard complies {} = true
#guard complies { onHighway := false, position := Position.notRightHalf } = true
#guard complies { position := Position.notRightHalf } = false
#guard complies { position := Position.notRightHalf, overtakingLawfully := true } = true
#guard complies { position := Position.shoulder, rightHalfClosed := true } = true
#guard complies { position := Position.otherOffRoadway } = false
-- P07: all conditions met, then each one missing
#guard complies { position := Position.rightEdgeStrip, adjacentToRightEdge := true, necessarilySlow := true, rightEdgeSafe := true, useIsTemporary := true } = true
#guard complies { position := Position.rightEdgeStrip, adjacentToRightEdge := true, necessarilySlow := true, rightEdgeSafe := true, useIsTemporary := false } = false
#guard complies { position := Position.shoulder, adjacentToRightEdge := false, necessarilySlow := true, rightEdgeSafe := true, useIsTemporary := true } = false
-- P08
#guard complies { kind := VehicleKind.bicycle, position := Position.sidewalk } = true
#guard complies { kind := VehicleKind.bicycle, position := Position.sidewalk, otherwiseProhibited := true } = false
#guard complies { kind := VehicleKind.bicycle, position := Position.otherOffRoadway } = false
#guard complies { position := Position.sidewalk } = false
-- P09
#guard complies { kind := VehicleKind.transitBus, position := Position.shoulder, stateHighway := true, section148Program := true, inNamedTransitDistrictArea := true } = true
#guard complies { kind := VehicleKind.transitBus, position := Position.shoulder, stateHighway := true, section148Program := true, inNamedTransitDistrictArea := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- car on right half (P01): driven upon the right half of the roadway
#guard (complies ({ } : Case) == true)

-- car on left half, no exception (P01): must be on right half; no exception applies
#guard (complies ({ position := Position.notRightHalf } : Case) == false)

-- left half, not on a highway (P01): duty applies only upon highways
#guard (complies ({ position := Position.notRightHalf, onHighway := false } : Case) == true)

-- left half while overtaking lawfully (P01 P02): exception (a)
#guard (complies ({ position := Position.notRightHalf, overtakingLawfully := true } : Case) == true)

-- left half for lawful left turn (P01 P03): exception (b)
#guard (complies ({ position := Position.notRightHalf, lawfulLeftTurn := true } : Case) == true)

-- left half, right half closed (P01 P04): exception (c)
#guard (complies ({ position := Position.notRightHalf, rightHalfClosed := true } : Case) == true)

-- left half of one-way roadway (P01 P05): exception (d)
#guard (complies ({ position := Position.notRightHalf, oneWayRoadway := true } : Case) == true)

-- left half, roadway too narrow (P01 P06): exception (e)
#guard (complies ({ position := Position.notRightHalf, roadwayTooNarrow := true } : Case) == true)

-- slow vehicle on right shoulder, all P07 conditions (P01 P07): exception (f) fully met
#guard (complies ({ position := Position.shoulder, adjacentToRightEdge := true, necessarilySlow := true, rightEdgeSafe := true, useIsTemporary := true } : Case) == true)

-- slow vehicle on right shoulder, unsafe condition (P01 P07): (f) requires condition permitting safe operation
#guard (complies ({ position := Position.shoulder, adjacentToRightEdge := true, necessarilySlow := true, rightEdgeSafe := false, useIsTemporary := true } : Case) == false)

-- slow vehicle on right shoulder, not temporary (P01 P07): (f) allows only temporary use
#guard (complies ({ position := Position.shoulder, adjacentToRightEdge := true, necessarilySlow := true, rightEdgeSafe := true, useIsTemporary := false } : Case) == false)

-- not necessarily slow, on right shoulder (P01 P07): (f) requires necessarily traveling so slowly as to impede traffic
#guard (complies ({ position := Position.shoulder, adjacentToRightEdge := true, necessarilySlow := false, rightEdgeSafe := true, useIsTemporary := true } : Case) == false)

-- slow vehicle on right-edge dirt strip (P01 P07): (f) covers any portion of highway adjacent to right edge
#guard (complies ({ position := Position.rightEdgeStrip, adjacentToRightEdge := true, necessarilySlow := true, rightEdgeSafe := true, useIsTemporary := true } : Case) == true)

-- slow vehicle on left shoulder (P01 P07): (f) only the portion adjacent to the right edge
#guard (complies ({ position := Position.shoulder, adjacentToRightEdge := false, necessarilySlow := true, rightEdgeSafe := true, useIsTemporary := true } : Case) == false)

-- bicycle on sidewalk, not otherwise prohibited (P01 P08): (g) sidewalk
#guard (complies ({ kind := VehicleKind.bicycle, position := Position.sidewalk } : Case) == true)

-- bicycle on left shoulder (P01 P08): (g) any shoulder
#guard (complies ({ kind := VehicleKind.bicycle, position := Position.shoulder } : Case) == true)

-- bicycle along crosswalk (P01 P08): (g) crosswalk or bicycle path crossing
#guard (complies ({ kind := VehicleKind.bicycle, position := Position.crosswalkOrPathCrossing } : Case) == true)

-- bicycle on bicycle path (P01 P08): (g) bicycle path within a highway
#guard (complies ({ kind := VehicleKind.bicycle, position := Position.bicyclePath } : Case) == true)

-- bicycle on left half of roadway, no exception (P01 P08): (g) does not cover the roadway; P01 duty applies to bicycles too
#guard (complies ({ kind := VehicleKind.bicycle, position := Position.notRightHalf } : Case) == false)

-- transit bus on state highway shoulder, program, district (P01 P09): (h) all conditions met
#guard (complies ({ kind := VehicleKind.transitBus, position := Position.shoulder, stateHighway := true, section148Program := true, inNamedTransitDistrictArea := true } : Case) == true)

-- transit bus on shoulder of non-state highway (P01 P09): (h) shoulder of a state highway only
#guard (complies ({ kind := VehicleKind.transitBus, position := Position.shoulder, stateHighway := false, section148Program := true, inNamedTransitDistrictArea := true } : Case) == false)

-- transit bus on shoulder, no 148.1 program (P01 P09): (h) requires Section 148.1 program
#guard (complies ({ kind := VehicleKind.transitBus, position := Position.shoulder, stateHighway := true, section148Program := false, inNamedTransitDistrictArea := true } : Case) == false)

-- transit bus on shoulder outside named districts (P01 P09): (h) only areas served by Monterey-Salinas or Santa Cruz Metro
#guard (complies ({ kind := VehicleKind.transitBus, position := Position.shoulder, stateHighway := true, section148Program := true, inNamedTransitDistrictArea := false } : Case) == false)

end CaliforniaLaw.VEH.S21650
