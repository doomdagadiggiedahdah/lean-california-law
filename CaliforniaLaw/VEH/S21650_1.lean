/-!
# Vehicle Code § 21650.1

Status: **passed**

## The law

Stats. 1988, Ch. 58, Sec. 2. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** A bicycle operated on a roadway, or the shoulder of a highway, shall be operated in the same direction as vehicles are required to be driven upon the roadway.
-/

/-!
## Points a checker marked as unclear or missing

- P01 measures the direction against 'the roadway' even when the bicycle is on a highway shoulder. The code uses one heading relative to the required direction, so the adjacent roadway is the implied reference. That is a fair reading.
- Whether a given spot (e.g. a bike lane, or a shoulder of a road that is not a 'highway') counts as roadway, highway shoulder or elsewhere is left to whoever fills in Place. The section does not define these terms. The code applies P01 to any shoulder classed as highwayShoulder, which matches the words.
- Where no vehicle direction is required on the roadway (e.g. no direction set by other law), the section gives no reference direction. The Heading type assumes one always exists. The section does not settle this, so it is not a counterexample.
-/

namespace CaliforniaLaw.VEH.S21650_1

/-- Where the bicycle is being operated at the moment asked about (P01). -/
inductive Place where
  /-- On a roadway (P01). -/
  | roadway
  /-- On the shoulder of a highway (P01). -/
  | highwayShoulder
  /-- Anywhere else, e.g. a separate bike path or sidewalk; P01 does not apply there. -/
  | elsewhere
  deriving DecidableEq, Repr

/-- The direction a bicycle operator is travelling, compared with the direction
vehicles are required to be driven on that roadway (that direction is set by
other sections, not P01). -/
inductive Heading where
  /-- Same direction as vehicles are required to be driven upon the roadway (P01). -/
  | sameAsRequiredVehicleDirection
  /-- Any other direction, e.g. against traffic (P01). -/
  | otherDirection
  deriving DecidableEq, Repr

/-- One occasion of a person operating a vehicle. -/
structure Case where
  /-- True if the vehicle being operated is a bicycle (P01). -/
  isBicycle : Bool := true
  /-- Where the bicycle is being operated (P01). -/
  place : Place := Place.roadway
  /-- The direction of travel of the bicycle relative to the direction vehicles
  are required to be driven upon the roadway (P01). -/
  heading : Heading := Heading.sameAsRequiredVehicleDirection
  deriving DecidableEq, Repr

/-- True if the operation described by the case complies with P01, i.e. nothing in
P01 is breached: either P01 does not apply (not a bicycle, or not on a roadway or
highway shoulder), or the bicycle is operated in the same direction as vehicles are
required to be driven upon the roadway. False means the direction requirement of P01
is breached. Does NOT cover penalties, other bicycle rules, or what direction
vehicles are required to travel. -/
-- P01: "A bicycle operated on a roadway, or the shoulder of a highway, shall be
-- operated in the same direction as vehicles are required to be driven upon the roadway."
-- Applies only to a bicycle on a roadway or highway shoulder; otherwise complies.
def complies (c : Case) : Bool :=
  if c.isBicycle && (c.place == Place.roadway || c.place == Place.highwayShoulder) then
    c.heading == Heading.sameAsRequiredVehicleDirection
  else
    true

#guard complies {} = true
#guard complies { heading := Heading.otherDirection } = false
#guard complies { place := Place.highwayShoulder } = true
#guard complies { place := Place.highwayShoulder, heading := Heading.otherDirection } = false
#guard complies { place := Place.elsewhere, heading := Heading.otherDirection } = true
#guard complies { isBicycle := false, heading := Heading.otherDirection } = true
#guard complies { isBicycle := false, place := Place.elsewhere, heading := Heading.otherDirection } = true
#guard complies { place := Place.elsewhere } = true
#guard complies { isBicycle := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- bicycle on roadway, same direction (P01): operated in the same direction as vehicles are required to be driven
#guard (complies {isBicycle := true, place := Place.roadway, heading := Heading.sameAsRequiredVehicleDirection} == true)

-- bicycle on roadway, other direction (P01): bicycle on a roadway shall be operated in the same direction; breached
#guard (complies {isBicycle := true, place := Place.roadway, heading := Heading.otherDirection} == false)

-- bicycle on highway shoulder, same direction (P01): shoulder is covered; direction is correct
#guard (complies {isBicycle := true, place := Place.highwayShoulder, heading := Heading.sameAsRequiredVehicleDirection} == true)

-- bicycle on highway shoulder, other direction (P01): shoulder of a highway is covered by P01; wrong direction breaches it
#guard (complies {isBicycle := true, place := Place.highwayShoulder, heading := Heading.otherDirection} == false)

-- bicycle elsewhere, same direction (P01): P01 only covers roadway or highway shoulder
#guard (complies {isBicycle := true, place := Place.elsewhere, heading := Heading.sameAsRequiredVehicleDirection} == true)

-- bicycle elsewhere, other direction (P01): P01 does not apply off the roadway and shoulder, so nothing is breached
#guard (complies {isBicycle := true, place := Place.elsewhere, heading := Heading.otherDirection} == true)

-- non-bicycle on roadway, same direction (P01): P01 only governs bicycles
#guard (complies {isBicycle := false, place := Place.roadway, heading := Heading.sameAsRequiredVehicleDirection} == true)

-- non-bicycle on roadway, other direction (P01): P01 only governs bicycles; other rules are out of scope
#guard (complies {isBicycle := false, place := Place.roadway, heading := Heading.otherDirection} == true)

-- non-bicycle on shoulder, same direction (P01): P01 only governs bicycles
#guard (complies {isBicycle := false, place := Place.highwayShoulder, heading := Heading.sameAsRequiredVehicleDirection} == true)

-- non-bicycle on shoulder, other direction (P01): P01 only governs bicycles
#guard (complies {isBicycle := false, place := Place.highwayShoulder, heading := Heading.otherDirection} == true)

-- non-bicycle elsewhere, same direction (P01): neither a bicycle nor on a covered place
#guard (complies {isBicycle := false, place := Place.elsewhere, heading := Heading.sameAsRequiredVehicleDirection} == true)

-- non-bicycle elsewhere, other direction (P01): neither a bicycle nor on a covered place
#guard (complies {isBicycle := false, place := Place.elsewhere, heading := Heading.otherDirection} == true)

-- defaults: bicycle, roadway, same direction (P01): default case is a bicycle on a roadway going the required direction
#guard (complies {} == true)

-- default bicycle on roadway going the other way (P01): bicycle on a roadway against the required direction breaches P01
#guard (complies {heading := Heading.otherDirection} == false)

end CaliforniaLaw.VEH.S21650_1
