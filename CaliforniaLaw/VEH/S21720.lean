/-!
# Vehicle Code § 21720

Status: **passed**

## The law

Stats. 2005, Ch. 323, Sec. 3 (AB 1051, 2005-06 session). In force from 2006-01-01.

**P01** A pocket bike shall not be operated on a sidewalk, roadway, or any other part of a highway, or on a bikeway, bicycle path or trail, equestrian trail, hiking or recreational trail, or on public lands open to off-highway motor vehicle use.
-/

/-!
## Choices made where the text is open

- "Pocket bike" is defined elsewhere. The header gives it as one yes/no fact.
- The header's `other` place covers everything not listed, such as private property. I treat it as not prohibited by this section.
- Exemptions or other laws that might apply are outside this section.
-/

namespace CaliforniaLaw.VEH.S21720

/-- Where the pocket bike is being operated (P01). -/
inductive Place where
  /-- A sidewalk. -/
  | sidewalk
  /-- A roadway. -/
  | roadway
  /-- Any other part of a highway. -/
  | otherHighwayPart
  /-- A bikeway. -/
  | bikeway
  /-- A bicycle path or trail. -/
  | bicyclePathOrTrail
  /-- An equestrian trail. -/
  | equestrianTrail
  /-- A hiking or recreational trail. -/
  | hikingOrRecreationalTrail
  /-- Public lands open to off-highway motor vehicle use. -/
  | publicOhvLands
  /-- Any place not listed (for example private property). -/
  | other
  deriving DecidableEq, Repr

/-- One instance of operating a vehicle (P01). -/
structure Case where
  /-- The vehicle is a pocket bike (definition is in another section; one yes/no) (P01). -/
  isPocketBike : Bool := false
  /-- The pocket bike is being operated (not merely present or parked) (P01). -/
  isBeingOperated : Bool := false
  /-- Where it is operated (P01). -/
  place : Place := Place.other
  deriving DecidableEq, Repr

/-- Whether this operation is prohibited by this section (P01). Does NOT cover penalties
or any other law or exemption. -/
/- "A pocket bike shall not be operated on a sidewalk, roadway, or any other part of a
highway, or on a bikeway, bicycle path or trail, equestrian trail, hiking or recreational
trail, or on public lands open to off-highway motor vehicle use." -/
def operationProhibited (c : Case) : Bool :=
  c.isPocketBike && c.isBeingOperated &&
    (match c.place with
     | Place.other => false
     | _ => true)

#guard operationProhibited { isPocketBike := true, isBeingOperated := true, place := Place.sidewalk } == true
#guard operationProhibited { isPocketBike := true, isBeingOperated := true, place := Place.roadway } == true
#guard operationProhibited { isPocketBike := true, isBeingOperated := true, place := Place.otherHighwayPart } == true
#guard operationProhibited { isPocketBike := true, isBeingOperated := true, place := Place.bikeway } == true
#guard operationProhibited { isPocketBike := true, isBeingOperated := true, place := Place.bicyclePathOrTrail } == true
#guard operationProhibited { isPocketBike := true, isBeingOperated := true, place := Place.equestrianTrail } == true
#guard operationProhibited { isPocketBike := true, isBeingOperated := true, place := Place.hikingOrRecreationalTrail } == true
#guard operationProhibited { isPocketBike := true, isBeingOperated := true, place := Place.publicOhvLands } == true
#guard operationProhibited { isPocketBike := true, isBeingOperated := true, place := Place.other } == false
#guard operationProhibited { isPocketBike := true, isBeingOperated := false, place := Place.roadway } == false
#guard operationProhibited { isPocketBike := false, isBeingOperated := true, place := Place.roadway } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sidewalk (P01): listed
#guard (operationProhibited {isPocketBike := true, isBeingOperated := true, place := Place.sidewalk} == true)

-- roadway (P01): listed
#guard (operationProhibited {isPocketBike := true, isBeingOperated := true, place := Place.roadway} == true)

-- other part of highway (P01): listed
#guard (operationProhibited {isPocketBike := true, isBeingOperated := true, place := Place.otherHighwayPart} == true)

-- bikeway (P01): listed
#guard (operationProhibited {isPocketBike := true, isBeingOperated := true, place := Place.bikeway} == true)

-- bicycle path (P01): listed
#guard (operationProhibited {isPocketBike := true, isBeingOperated := true, place := Place.bicyclePathOrTrail} == true)

-- equestrian trail (P01): listed
#guard (operationProhibited {isPocketBike := true, isBeingOperated := true, place := Place.equestrianTrail} == true)

-- hiking trail (P01): listed
#guard (operationProhibited {isPocketBike := true, isBeingOperated := true, place := Place.hikingOrRecreationalTrail} == true)

-- public OHV lands (P01): listed
#guard (operationProhibited {isPocketBike := true, isBeingOperated := true, place := Place.publicOhvLands} == true)

-- unlisted place (P01): not listed
#guard (operationProhibited {isPocketBike := true, isBeingOperated := true, place := Place.other} == false)

-- not a pocket bike on sidewalk (P01): only pocket bikes
#guard (operationProhibited {isPocketBike := false, isBeingOperated := true, place := Place.sidewalk} == false)

-- not operated on roadway (P01): only operation is barred
#guard (operationProhibited {isPocketBike := true, isBeingOperated := false, place := Place.roadway} == false)

-- default (P01): not a pocket bike, not operated
#guard (operationProhibited {} == false)

-- not pocket bike, unlisted (P01): neither condition
#guard (operationProhibited {isPocketBike := false, isBeingOperated := true, place := Place.other} == false)

end CaliforniaLaw.VEH.S21720
