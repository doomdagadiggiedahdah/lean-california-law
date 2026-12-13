/-!
# Vehicle Code § 23111

Status: **passed**

## The law

Stats. 1970, Ch. 1548. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** No person in any vehicle and no pedestrian shall throw or discharge from or upon any road or highway or adjoining area, public or private, any lighted or nonlighted cigarette, cigar, match, or any flaming or glowing substance.

**P02** This section shall be known as the Paul Buzzo Act.
-/

/-!
## Choices made where the text is open

- "lighted or nonlighted" could be read as applying only to cigarette, or to cigarette, cigar and match. I applied it to all three, as the header does.
- Someone who is neither in a vehicle nor a pedestrian (for example a person in a building or on a horse) is treated as not covered. Is a person on a bicycle or horse a "pedestrian" or "in a vehicle"? That is left to a court.
- "Adjoining area" has no limit on how far it extends; the header gives one yes/no value.
-/

/-!
## Points a checker marked as unclear or missing

- 'from or upon' is folded into a single place field. Throwing from the road onto somewhere else is covered if the user picks roadOrHighway, which the field's doc allows.
-/

namespace CaliforniaLaw.VEH.S23111

/-- Who threw or discharged the item (P01). -/
inductive Actor where
  /-- A person in a vehicle. -/
  | inVehicle
  /-- A pedestrian. -/
  | pedestrian
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- What was thrown (P01). -/
inductive Thing where
  /-- Cigarette, lighted or not. -/
  | cigarette
  /-- Cigar, lighted or not. -/
  | cigar
  /-- Match, lighted or not. -/
  | match_
  /-- Any other flaming or glowing substance. -/
  | flamingOrGlowing
  /-- Anything else (not flaming or glowing). -/
  | other
  deriving DecidableEq, Repr

/-- Where it landed or was thrown from/upon (P01). -/
inductive Place where
  /-- Any road or highway. -/
  | roadOrHighway
  /-- Adjoining area to a road or highway, public or private. -/
  | adjoiningArea
  /-- Anywhere else. -/
  | elsewhere
  deriving DecidableEq, Repr

/-- One act of throwing or discharging (P01). -/
structure Case where
  /-- Who did it. -/
  actor : Actor := Actor.other
  /-- What was thrown. -/
  thing : Thing := Thing.other
  /-- Where the item was thrown or discharged from or upon. -/
  place : Place := Place.elsewhere
  /-- The item was actually thrown or discharged. -/
  threwOrDischarged : Bool := true
  deriving DecidableEq, Repr

-- Helpers: each part of the sentence.
def actorCovered (a : Actor) : Bool :=
  match a with
  | Actor.inVehicle => true
  | Actor.pedestrian => true
  | Actor.other => false

def thingCovered (t : Thing) : Bool :=
  match t with
  | Thing.cigarette => true
  | Thing.cigar => true
  | Thing.match_ => true
  | Thing.flamingOrGlowing => true
  | Thing.other => false

def placeCovered (p : Place) : Bool :=
  match p with
  | Place.roadOrHighway => true
  | Place.adjoiningArea => true
  | Place.elsewhere => false

/-- True if the act is prohibited by the section. Does NOT cover penalties. -/
-- "No person in any vehicle and no pedestrian shall throw or discharge from or upon any road or highway or adjoining area, public or private, any lighted or nonlighted cigarette, cigar, match, or any flaming or glowing substance."
-- "lighted or nonlighted" attaches to cigarette, cigar and match; "flaming or glowing" is the separate catch-all.
def isProhibited (c : Case) : Bool :=
  c.threwOrDischarged && actorCovered c.actor && thingCovered c.thing && placeCovered c.place

#guard isProhibited { actor := Actor.inVehicle, thing := Thing.cigarette, place := Place.roadOrHighway } = true
#guard isProhibited { actor := Actor.pedestrian, thing := Thing.cigar, place := Place.adjoiningArea } = true
#guard isProhibited { actor := Actor.pedestrian, thing := Thing.match_, place := Place.roadOrHighway } = true
#guard isProhibited { actor := Actor.inVehicle, thing := Thing.flamingOrGlowing, place := Place.adjoiningArea } = true
#guard isProhibited { actor := Actor.other, thing := Thing.cigarette, place := Place.roadOrHighway } = false
#guard isProhibited { actor := Actor.inVehicle, thing := Thing.other, place := Place.roadOrHighway } = false
#guard isProhibited { actor := Actor.inVehicle, thing := Thing.cigarette, place := Place.elsewhere } = false
#guard isProhibited { actor := Actor.inVehicle, thing := Thing.cigarette, place := Place.roadOrHighway, threwOrDischarged := false } = false
#guard isProhibited {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- driver flicks cigarette onto road (P01): person in vehicle, cigarette, road
#guard (isProhibited {actor := Actor.inVehicle, thing := Thing.cigarette, place := Place.roadOrHighway} == true)

-- pedestrian cigar adjoining area (P01): adjoining area included
#guard (isProhibited {actor := Actor.pedestrian, thing := Thing.cigar, place := Place.adjoiningArea} == true)

-- vehicle match adjoining area (P01): match included
#guard (isProhibited {actor := Actor.inVehicle, thing := Thing.match_, place := Place.adjoiningArea} == true)

-- pedestrian glowing substance road (P01): flaming or glowing substance
#guard (isProhibited {actor := Actor.pedestrian, thing := Thing.flamingOrGlowing, place := Place.roadOrHighway} == true)

-- pedestrian match road (P01): match by pedestrian
#guard (isProhibited {actor := Actor.pedestrian, thing := Thing.match_, place := Place.roadOrHighway} == true)

-- vehicle cigar road (P01): cigar from vehicle
#guard (isProhibited {actor := Actor.inVehicle, thing := Thing.cigar, place := Place.roadOrHighway} == true)

-- other actor cigarette road (P01): only persons in vehicles and pedestrians
#guard (isProhibited {actor := Actor.other, thing := Thing.cigarette, place := Place.roadOrHighway} == false)

-- other actor glowing adjoining (P01): actor not covered
#guard (isProhibited {actor := Actor.other, thing := Thing.flamingOrGlowing, place := Place.adjoiningArea} == false)

-- vehicle other thing road (P01): item not covered
#guard (isProhibited {actor := Actor.inVehicle, thing := Thing.other, place := Place.roadOrHighway} == false)

-- pedestrian other thing adjoining (P01): item not covered
#guard (isProhibited {actor := Actor.pedestrian, thing := Thing.other, place := Place.adjoiningArea} == false)

-- vehicle cigarette elsewhere (P01): not road or adjoining area
#guard (isProhibited {actor := Actor.inVehicle, thing := Thing.cigarette, place := Place.elsewhere} == false)

-- vehicle glowing elsewhere (P01): not road or adjoining area
#guard (isProhibited {actor := Actor.inVehicle, thing := Thing.flamingOrGlowing, place := Place.elsewhere} == false)

-- not thrown (P01): nothing thrown or discharged
#guard (isProhibited {actor := Actor.inVehicle, thing := Thing.cigarette, place := Place.roadOrHighway, threwOrDischarged := false} == false)

end CaliforniaLaw.VEH.S23111
