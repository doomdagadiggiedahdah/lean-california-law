/-!
# Vehicle Code § 22103

Status: **passed**

## The law

Stats. 1970, Ch. 620. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** No person in a residence district shall make a U-turn when any other vehicle is approaching from either direction within 200 feet, except at an intersection when the approaching vehicle is controlled by an official traffic control device.
-/

/-!
## Choices made where the text is open

- "within 200 feet" is read as 200 feet or less (exactly 200 is prohibited). Please confirm.
- The exception "at an intersection when the approaching vehicle is controlled by an official traffic control device" is read vehicle by vehicle: another uncontrolled vehicle within 200 feet still makes the U-turn prohibited. It could be read as excusing the whole U-turn.
- The section does not define "residence district" or "U-turn"; the header supplies them as facts.
-/

namespace CaliforniaLaw.VEH.S22103

/-- One other vehicle approaching the person making a U-turn (P01). -/
structure ApproachingVehicle where
  /-- Distance in feet between this vehicle and the U-turning vehicle (P01: "within 200 feet"). -/
  distanceFeet : Nat := 0
  /-- True if this vehicle is controlled by an official traffic control device (P01 exception). -/
  controlledByOfficialDevice : Bool := false
  deriving DecidableEq, Repr

/-- The situation of a person making or about to make a U-turn. -/
structure Case where
  /-- True if the U-turn is made in a residence district (P01). -/
  inResidenceDistrict : Bool := false
  /-- True if the U-turn is made at an intersection (P01 exception). -/
  atIntersection : Bool := false
  /-- Every other vehicle approaching from either direction (P01). Vehicles not approaching are not listed. -/
  approaching : List ApproachingVehicle := []
  deriving DecidableEq, Repr

/-- True if the U-turn is prohibited by P01 (a person in a residence district may not U-turn while another approaching vehicle is within 200 feet, except at an intersection when that approaching vehicle is controlled by an official traffic control device). Does NOT cover penalties or other U-turn rules. -/
/- "No person in a residence district shall make a U-turn when any other vehicle is approaching from
either direction within 200 feet, except at an intersection when the approaching vehicle is controlled
by an official traffic control device."
Reading: "within 200 feet" includes exactly 200; the exception is judged vehicle by vehicle (it needs
both an intersection and that vehicle being controlled by a device). -/
def uTurnProhibited (c : Case) : Bool :=
  c.inResidenceDistrict &&
    c.approaching.any (fun v =>
      decide (v.distanceFeet ≤ 200) && !(c.atIntersection && v.controlledByOfficialDevice))

#guard !uTurnProhibited {}
#guard uTurnProhibited { inResidenceDistrict := true, approaching := [{ distanceFeet := 200 }] }
#guard !uTurnProhibited { inResidenceDistrict := true, approaching := [{ distanceFeet := 201 }] }
#guard uTurnProhibited { inResidenceDistrict := true, approaching := [{ distanceFeet := 199 }] }
#guard !uTurnProhibited { inResidenceDistrict := true }
#guard !uTurnProhibited { approaching := [{ distanceFeet := 50 }] }
#guard !uTurnProhibited { inResidenceDistrict := true, atIntersection := true, approaching := [{ distanceFeet := 50, controlledByOfficialDevice := true }] }
#guard uTurnProhibited { inResidenceDistrict := true, atIntersection := false, approaching := [{ distanceFeet := 50, controlledByOfficialDevice := true }] }
#guard uTurnProhibited { inResidenceDistrict := true, atIntersection := true, approaching := [{ distanceFeet := 50 }] }
#guard uTurnProhibited { inResidenceDistrict := true, atIntersection := true, approaching := [{ distanceFeet := 50, controlledByOfficialDevice := true }, { distanceFeet := 100 }] }
#guard !uTurnProhibited { inResidenceDistrict := true, atIntersection := true, approaching := [{ distanceFeet := 50, controlledByOfficialDevice := true }, { distanceFeet := 300 }] }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- residence, vehicle at 200 ft (P01): within 200 feet
#guard (uTurnProhibited {inResidenceDistrict := true, approaching := [{distanceFeet := 200}]} == true)

-- residence, vehicle at 199 ft (P01): within 200 feet
#guard (uTurnProhibited {inResidenceDistrict := true, approaching := [{distanceFeet := 199}]} == true)

-- residence, vehicle at 201 ft (P01): beyond 200 feet
#guard (uTurnProhibited {inResidenceDistrict := true, approaching := [{distanceFeet := 201}]} == false)

-- residence, vehicle at 0 ft (P01): within 200 feet
#guard (uTurnProhibited {inResidenceDistrict := true, approaching := [{distanceFeet := 0}]} == true)

-- not residence district (P01): rule applies only in residence district
#guard (uTurnProhibited {inResidenceDistrict := false, approaching := [{distanceFeet := 50}]} == false)

-- residence, no approaching vehicles (P01): no vehicle approaching
#guard (uTurnProhibited {inResidenceDistrict := true} == false)

-- intersection, controlled vehicle (P01): exception applies
#guard (uTurnProhibited {inResidenceDistrict := true, atIntersection := true, approaching := [{distanceFeet := 100, controlledByOfficialDevice := true}]} == false)

-- intersection, uncontrolled vehicle (P01): exception needs control device
#guard (uTurnProhibited {inResidenceDistrict := true, atIntersection := true, approaching := [{distanceFeet := 100}]} == true)

-- not intersection, controlled vehicle (P01): exception only at an intersection
#guard (uTurnProhibited {inResidenceDistrict := true, atIntersection := false, approaching := [{distanceFeet := 100, controlledByOfficialDevice := true}]} == true)

-- intersection, one controlled one not, both within (P01): uncontrolled vehicle within 200 ft
#guard (uTurnProhibited {inResidenceDistrict := true, atIntersection := true, approaching := [{distanceFeet := 100, controlledByOfficialDevice := true}, {distanceFeet := 150}]} == true)

-- intersection, both controlled (P01): every vehicle within is controlled
#guard (uTurnProhibited {inResidenceDistrict := true, atIntersection := true, approaching := [{distanceFeet := 100, controlledByOfficialDevice := true}, {distanceFeet := 20, controlledByOfficialDevice := true}]} == false)

-- intersection, uncontrolled far, controlled near (P01): uncontrolled one not within 200 ft
#guard (uTurnProhibited {inResidenceDistrict := true, atIntersection := true, approaching := [{distanceFeet := 300}, {distanceFeet := 100, controlledByOfficialDevice := true}]} == false)

-- two vehicles both beyond (P01): none within 200 ft
#guard (uTurnProhibited {inResidenceDistrict := true, approaching := [{distanceFeet := 250}, {distanceFeet := 201}]} == false)

-- one far, one at 200 (P01): one within 200 ft
#guard (uTurnProhibited {inResidenceDistrict := true, approaching := [{distanceFeet := 500}, {distanceFeet := 200}]} == true)

-- intersection, uncontrolled at 201 (P01): beyond 200 ft
#guard (uTurnProhibited {inResidenceDistrict := true, atIntersection := true, approaching := [{distanceFeet := 201}]} == false)

end CaliforniaLaw.VEH.S22103
