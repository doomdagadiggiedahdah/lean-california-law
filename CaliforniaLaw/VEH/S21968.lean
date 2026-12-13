/-!
# Vehicle Code § 21968

Status: **passed**

## The law

Stats. 2015, Ch. 777, Sec. 6 (AB 604, 2015-16 session). In force from 2016-01-01.

**P01** (a) A motorized skateboard shall not be propelled on any sidewalk, roadway, or any other part of a highway or on any bikeway, bicycle path or trail, equestrian trail, or hiking or recreational trail.

**P02** (b) For purposes of this section, an electrically motorized board, as defined in Section 313.5, is not a motorized skateboard.
-/

/-!
## Choices made where the text is open

- P01 "bicycle path or trail": read as "bicycle path" and "bicycle trail" (two places); could instead mean "bicycle path" or any trail.
- P01 "any other part of a highway": read as any part of a highway not listed, so private property is the only unlisted place.
- P02: if a device is flagged both as a motorized skateboard and as an electrically motorized board, P02 wins and propulsion is not prohibited.
-/

namespace CaliforniaLaw.VEH.S21968

/-- Where the board is being propelled (P01). -/
inductive Place where
  | sidewalk
  | roadway
  /-- Any other part of a highway. -/
  | otherPartOfHighway
  | bikeway
  | bicyclePath
  | bicycleTrail
  | equestrianTrail
  | hikingTrail
  | recreationalTrail
  /-- Any place not listed (for example private property). -/
  | other
  deriving DecidableEq, Repr

/-- One board being propelled (Veh. Code 21968). -/
structure Case where
  /-- True if the device is a motorized skateboard (P01). -/
  isMotorizedSkateboard : Bool := true
  /-- True if the device is an electrically motorized board as defined in Section 313.5 (P02). -/
  isElectricallyMotorizedBoard : Bool := false
  /-- Where it is propelled (P01). -/
  place : Place := .sidewalk
  deriving DecidableEq, Repr

/-- Helper: the place is one listed in P01. -/
def placeListed (p : Place) : Bool :=
  match p with
  | Place.other => false
  | _ => true

/-- True if propelling the device at that place is prohibited by this section (P01, P02). Does NOT cover other laws or penalties. -/
/- P01 "A motorized skateboard shall not be propelled on any sidewalk, roadway, or any other part of a highway or on any bikeway, bicycle path or trail, equestrian trail, or hiking or recreational trail."
   P02 "For purposes of this section, an electrically motorized board, as defined in Section 313.5, is not a motorized skateboard." -/
def propulsionProhibited (c : Case) : Bool :=
  c.isMotorizedSkateboard && !c.isElectricallyMotorizedBoard && placeListed c.place

#guard propulsionProhibited { }
#guard propulsionProhibited { place := .roadway }
#guard propulsionProhibited { place := .otherPartOfHighway }
#guard propulsionProhibited { place := .bikeway }
#guard propulsionProhibited { place := .bicyclePath }
#guard propulsionProhibited { place := .bicycleTrail }
#guard propulsionProhibited { place := .equestrianTrail }
#guard propulsionProhibited { place := .hikingTrail }
#guard propulsionProhibited { place := .recreationalTrail }
#guard !propulsionProhibited { place := .other }
#guard !propulsionProhibited { isElectricallyMotorizedBoard := true }
#guard !propulsionProhibited { isMotorizedSkateboard := false }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sidewalk (P01): sidewalk listed
#guard (propulsionProhibited { place := Place.sidewalk } == true)

-- roadway (P01): roadway listed
#guard (propulsionProhibited { place := Place.roadway } == true)

-- other part of highway (P01): any other part of a highway
#guard (propulsionProhibited { place := Place.otherPartOfHighway } == true)

-- bikeway (P01): bikeway listed
#guard (propulsionProhibited { place := Place.bikeway } == true)

-- bicycle path (P01): bicycle path listed
#guard (propulsionProhibited { place := Place.bicyclePath } == true)

-- bicycle trail (P01): bicycle trail listed
#guard (propulsionProhibited { place := Place.bicycleTrail } == true)

-- equestrian trail (P01): equestrian trail listed
#guard (propulsionProhibited { place := Place.equestrianTrail } == true)

-- hiking trail (P01): hiking trail listed
#guard (propulsionProhibited { place := Place.hikingTrail } == true)

-- recreational trail (P01): recreational trail listed
#guard (propulsionProhibited { place := Place.recreationalTrail } == true)

-- other place (P01): place not listed
#guard (propulsionProhibited { place := Place.other } == false)

-- electrically motorized board on sidewalk (P02): electrically motorized board is not a motorized skateboard
#guard (propulsionProhibited { isElectricallyMotorizedBoard := true, place := Place.sidewalk } == false)

-- electrically motorized board on roadway (P02): not a motorized skateboard
#guard (propulsionProhibited { isElectricallyMotorizedBoard := true, place := Place.roadway } == false)

-- not a motorized skateboard (P01): section covers motorized skateboards only
#guard (propulsionProhibited { isMotorizedSkateboard := false, place := Place.sidewalk } == false)

end CaliforniaLaw.VEH.S21968
