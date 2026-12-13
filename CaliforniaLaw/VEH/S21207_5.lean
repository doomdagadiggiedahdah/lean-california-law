/-!
# Vehicle Code § 21207.5

Status: **passed**

## The law

Stats. 2022, Ch. 343, Sec. 1 (AB 1909, 2021-22 session). In force from 2023-01-01.

**P01** (a) Notwithstanding Sections 21207 and 23127 of this code, or any other law, a motorized bicycle shall not be operated on a bicycle path or trail, bikeway, bicycle lane established pursuant to Section 21207, equestrian trail, or hiking or recreational trail, unless it is within or adjacent to a roadway or unless the local authority or the governing body of a public agency having jurisdiction over the path or trail permits, by ordinance, that operation.

**P02** (b) The local authority or governing body of a public agency having jurisdiction over an equestrian trail, or hiking or recreational trail, may prohibit, by ordinance, the operation of an electric bicycle or any class of electric
bicycle on that trail.

**P03** (c) The Department of Parks and Recreation may prohibit the operation of an electric bicycle or any class of electric bicycle on any bicycle path or trail within the department’s jurisdiction.
-/

/-!
## Choices made where the text is open

- P01: "bicycle path or trail" is read as one place kind (bicyclePathOrTrail); the text could be read as "bicycle path" or "trail" separately.
- P01: whether the "within or adjacent to a roadway" exception and the ordinance permission each apply to every listed place; the rule applies both to all listed places.
- P03: the department's prohibition is applied whenever the header fact says the place is within its jurisdiction and the department prohibits electric bicycles there; the place kind field is not also checked.
- P02: a local ordinance under (b) is applied only to equestrian and hiking or recreational trails, as the text says; ordinances for other places are not modelled.
- Whether the Parks Department's power under P03 ("any bicycle path or trail") reaches equestrian or hiking/recreational trails within its jurisdiction, or only bicycle paths or trails.
- Whether a Parks Department prohibition flag counts when the place is not marked as within its jurisdiction.
-/

/-!
## Points a checker marked as unclear or missing

- the (c) test checks only inParksDepartmentJurisdiction and does not check place == bicyclePathOrTrail. It relies on the field's definition, which says the place is a bicycle path or trail. Whether 'bicycle path or trail' means any trail is ambiguous in P03.
-/

namespace CaliforniaLaw.VEH.S21207_5

/-- Kind of bicycle (VEH 21207.5). -/
inductive BikeKind where
  | motorizedBicycle
  | electricBicycleClass1
  | electricBicycleClass2
  | electricBicycleClass3
  | otherBicycle
  deriving DecidableEq, Repr

/-- Kind of path or trail. -/
inductive PlaceKind where
  | bicyclePathOrTrail
  | bikeway
  | bicycleLaneUnder21207
  | equestrianTrail
  | hikingOrRecreationalTrail
  | other
  deriving DecidableEq, Repr

/-- Facts about a bicycle operated on a path or trail (VEH 21207.5). -/
structure Case where
  /-- Kind of bicycle operated (P01-P03). -/
  bike : BikeKind := BikeKind.otherBicycle
  /-- Kind of place (P01-P03). -/
  place : PlaceKind := PlaceKind.other
  /-- The place is within or adjacent to a roadway (P01). -/
  withinOrAdjacentToRoadway : Bool := false
  /-- The local authority or governing body of the public agency with jurisdiction permits motorized bicycle operation there by ordinance (P01). -/
  ordinancePermitsMotorized : Bool := false
  /-- The local authority or governing body with jurisdiction over an equestrian, hiking or recreational trail prohibited, by ordinance, electric bicycles or this class (P02). -/
  ordinanceProhibitsElectric : Bool := false
  /-- The place is a bicycle path or trail within the jurisdiction of the Department of Parks and Recreation (P03). -/
  inParksDepartmentJurisdiction : Bool := false
  /-- The Department of Parks and Recreation prohibits electric bicycles, or this class, there (P03). -/
  parksDepartmentProhibitsElectric : Bool := false
  deriving DecidableEq, Repr

/-- True iff operation of a motorized bicycle at this place is barred by subdivision (a): barred on listed paths and trails unless within or adjacent to a roadway or permitted by ordinance (P01). False for other bicycle kinds. -/
-- P01: "a motorized bicycle shall not be operated on a bicycle path or trail, bikeway, bicycle lane established pursuant to Section 21207, equestrian trail, or hiking or recreational trail, unless it is within or adjacent to a roadway or unless the local authority or the governing body of a public agency having jurisdiction over the path or trail permits, by ordinance, that operation."
-- Both "unless" clauses are exceptions to the ban; either one lifts it.
def motorizedBicycleBarred (c : Case) : Bool :=
  let listedPlace : Bool := (match c.place with | PlaceKind.other => false | _ => true)
  (c.bike == BikeKind.motorizedBicycle) && listedPlace
    && !c.withinOrAdjacentToRoadway && !c.ordinancePermitsMotorized

/-- True iff operation of an electric bicycle (of the given class) at this place is prohibited under subdivision (b) or (c) (P02, P03). Does not cover other laws. -/
-- P02: "(b) The local authority or governing body ... having jurisdiction over an equestrian trail, or hiking or recreational trail, may prohibit, by ordinance, the operation of an electric bicycle or any class of electric bicycle on that trail."
-- P03: "(c) The Department of Parks and Recreation may prohibit the operation of an electric bicycle or any class of electric bicycle on any bicycle path or trail within the department's jurisdiction."
-- The header fields already say the prohibition covers this bicycle or its class.
def electricBicycleProhibited (c : Case) : Bool :=
  let isElectric : Bool := (match c.bike with
    | BikeKind.electricBicycleClass1 => true
    | BikeKind.electricBicycleClass2 => true
    | BikeKind.electricBicycleClass3 => true
    | _ => false)
  let trailOrd : Bool :=
    (c.place == PlaceKind.equestrianTrail || c.place == PlaceKind.hikingOrRecreationalTrail)
      && c.ordinanceProhibitsElectric
  let parksBar : Bool := c.inParksDepartmentJurisdiction && c.parksDepartmentProhibitsElectric
  isElectric && (trailOrd || parksBar)

#guard motorizedBicycleBarred { bike := BikeKind.motorizedBicycle, place := PlaceKind.bikeway } == true
#guard motorizedBicycleBarred { bike := BikeKind.motorizedBicycle, place := PlaceKind.bikeway, withinOrAdjacentToRoadway := true } == false
#guard motorizedBicycleBarred { bike := BikeKind.motorizedBicycle, place := PlaceKind.equestrianTrail, ordinancePermitsMotorized := true } == false
#guard motorizedBicycleBarred { bike := BikeKind.motorizedBicycle, place := PlaceKind.other } == false
#guard motorizedBicycleBarred { bike := BikeKind.otherBicycle, place := PlaceKind.bikeway } == false
#guard motorizedBicycleBarred { bike := BikeKind.electricBicycleClass1, place := PlaceKind.bikeway } == false
#guard motorizedBicycleBarred { bike := BikeKind.motorizedBicycle, place := PlaceKind.hikingOrRecreationalTrail } == true
#guard motorizedBicycleBarred { bike := BikeKind.motorizedBicycle, place := PlaceKind.bicycleLaneUnder21207 } == true
#guard electricBicycleProhibited { bike := BikeKind.electricBicycleClass2, place := PlaceKind.equestrianTrail, ordinanceProhibitsElectric := true } == true
#guard electricBicycleProhibited { bike := BikeKind.electricBicycleClass2, place := PlaceKind.equestrianTrail, ordinanceProhibitsElectric := false } == false
#guard electricBicycleProhibited { bike := BikeKind.electricBicycleClass3, place := PlaceKind.hikingOrRecreationalTrail, ordinanceProhibitsElectric := true } == true
#guard electricBicycleProhibited { bike := BikeKind.electricBicycleClass1, place := PlaceKind.bicyclePathOrTrail, inParksDepartmentJurisdiction := true, parksDepartmentProhibitsElectric := true } == true
#guard electricBicycleProhibited { bike := BikeKind.electricBicycleClass1, place := PlaceKind.bicyclePathOrTrail, inParksDepartmentJurisdiction := true, parksDepartmentProhibitsElectric := false } == false
#guard electricBicycleProhibited { bike := BikeKind.motorizedBicycle, place := PlaceKind.equestrianTrail, ordinanceProhibitsElectric := true } == false
#guard electricBicycleProhibited { bike := BikeKind.electricBicycleClass1, place := PlaceKind.bikeway, ordinanceProhibitsElectric := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- motorized on bikeway (P01): shall not be operated on a bikeway
#guard (motorizedBicycleBarred {bike := BikeKind.motorizedBicycle, place := PlaceKind.bikeway} == true)

-- motorized on bicycle lane (P01): bicycle lane under 21207 is listed
#guard (motorizedBicycleBarred {bike := BikeKind.motorizedBicycle, place := PlaceKind.bicycleLaneUnder21207} == true)

-- motorized on hiking trail (P01): hiking or recreational trail is listed
#guard (motorizedBicycleBarred {bike := BikeKind.motorizedBicycle, place := PlaceKind.hikingOrRecreationalTrail} == true)

-- motorized on equestrian trail (P01): equestrian trail is listed
#guard (motorizedBicycleBarred {bike := BikeKind.motorizedBicycle, place := PlaceKind.equestrianTrail} == true)

-- motorized path adjacent to roadway (P01): unless within or adjacent to a roadway
#guard (motorizedBicycleBarred {bike := BikeKind.motorizedBicycle, place := PlaceKind.bicyclePathOrTrail, withinOrAdjacentToRoadway := true} == false)

-- motorized trail permitted by ordinance (P01): unless permitted by ordinance
#guard (motorizedBicycleBarred {bike := BikeKind.motorizedBicycle, place := PlaceKind.equestrianTrail, ordinancePermitsMotorized := true} == false)

-- motorized on other place (P01): not a listed path or trail
#guard (motorizedBicycleBarred {bike := BikeKind.motorizedBicycle, place := PlaceKind.other} == false)

-- electric class 1 on bikeway not motorized-barred (P01): subdivision (a) concerns motorized bicycles only
#guard (motorizedBicycleBarred {bike := BikeKind.electricBicycleClass1, place := PlaceKind.bikeway} == false)

-- class 2 on hiking trail prohibited by ordinance (P02): local authority prohibited by ordinance
#guard (electricBicycleProhibited {bike := BikeKind.electricBicycleClass2, place := PlaceKind.hikingOrRecreationalTrail, ordinanceProhibitsElectric := true} == true)

-- class 3 on equestrian trail prohibited by ordinance (P02): local authority prohibited by ordinance
#guard (electricBicycleProhibited {bike := BikeKind.electricBicycleClass3, place := PlaceKind.equestrianTrail, ordinanceProhibitsElectric := true} == true)

-- class 3 on equestrian trail no ordinance (P02): no prohibition adopted
#guard (electricBicycleProhibited {bike := BikeKind.electricBicycleClass3, place := PlaceKind.equestrianTrail} == false)

-- class 1 on bikeway with local ordinance flag (P02): subdivision (b) covers only equestrian, hiking or recreational trails
#guard (electricBicycleProhibited {bike := BikeKind.electricBicycleClass1, place := PlaceKind.bikeway, ordinanceProhibitsElectric := true} == false)

-- class 1 on parks bicycle path prohibited (P03): Parks Department prohibited on path within its jurisdiction
#guard (electricBicycleProhibited {bike := BikeKind.electricBicycleClass1, place := PlaceKind.bicyclePathOrTrail, inParksDepartmentJurisdiction := true, parksDepartmentProhibitsElectric := true} == true)

-- parks path, no prohibition (P03): department has not prohibited
#guard (electricBicycleProhibited {bike := BikeKind.electricBicycleClass1, place := PlaceKind.bicyclePathOrTrail, inParksDepartmentJurisdiction := true} == false)

-- motorized bicycle not an electric bicycle (P02): subdivision (b) is about electric bicycles
#guard (electricBicycleProhibited {bike := BikeKind.motorizedBicycle, place := PlaceKind.hikingOrRecreationalTrail, ordinanceProhibitsElectric := true} == false)

-- ordinary bicycle on parks path (P03): only electric bicycles covered
#guard (electricBicycleProhibited {bike := BikeKind.otherBicycle, place := PlaceKind.bicyclePathOrTrail, inParksDepartmentJurisdiction := true, parksDepartmentProhibitsElectric := true} == false)

-- ordinary bicycle on bikeway not motorized-barred (P01): only motorized bicycles covered
#guard (motorizedBicycleBarred {bike := BikeKind.otherBicycle, place := PlaceKind.bikeway} == false)

end CaliforniaLaw.VEH.S21207_5
