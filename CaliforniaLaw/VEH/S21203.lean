/-!
# Vehicle Code § 21203

Status: **passed**

## The law

Stats. 1981, Ch. 813, Sec. 11. In force from between 1981-01-01 and 1983-01-01 (exact day not in files).

**P01** No person riding upon any motorcycle, motorized bicycle, bicycle, coaster, roller skates, sled, or toy vehicle shall attach the same or himself to any streetcar or vehicle on the roadway.
-/

/-!
## Choices made where the text is open

- "on the roadway" could describe the streetcar or vehicle, or where the person attaches; I used the vehicle (as in the header).
- "attach the same or himself": I treat attaching either the thing ridden or the person as the same conduct (as in the header).
-/

/-!
## Points a checker marked as unclear or missing

- 'on the roadway' could describe the rider or the vehicle. The code attaches it to the vehicle, which is a fair reading.
-/

namespace CaliforniaLaw.VEH.S21203

/-- What the person is riding upon (P01). `other` means anything not listed in the section (for example a car or a pedestrian on foot). -/
inductive Ridden where
  | motorcycle
  | motorizedBicycle
  | bicycle
  | coaster
  | rollerSkates
  | sled
  | toyVehicle
  | other
  deriving DecidableEq, Repr

structure Case where
  /-- What the person is riding upon (P01). -/
  ridden : Ridden := Ridden.other
  /-- True if the person attached either the thing they ride or themselves to a streetcar or vehicle (P01). -/
  attached : Bool := false
  /-- True if the streetcar or vehicle attached to is on the roadway (P01). -/
  onRoadway : Bool := false
  deriving DecidableEq, Repr

/-- True if the conduct is prohibited by this section (P01). Does not cover penalties or any other law. -/
-- "No person riding upon any motorcycle, motorized bicycle, bicycle, coaster, roller skates,
-- sled, or toy vehicle shall attach the same or himself to any streetcar or vehicle on the roadway."
-- Reading: "on the roadway" describes the streetcar or vehicle (as the header says).
def prohibited (c : Case) : Bool :=
  !(c.ridden == Ridden.other) && c.attached && c.onRoadway

#guard prohibited { ridden := Ridden.bicycle, attached := true, onRoadway := true } = true
#guard prohibited { ridden := Ridden.motorcycle, attached := true, onRoadway := true } = true
#guard prohibited { ridden := Ridden.toyVehicle, attached := true, onRoadway := true } = true
#guard prohibited { ridden := Ridden.rollerSkates, attached := true, onRoadway := false } = false
#guard prohibited { ridden := Ridden.sled, attached := false, onRoadway := true } = false
#guard prohibited { ridden := Ridden.other, attached := true, onRoadway := true } = false
#guard prohibited { ridden := Ridden.coaster, attached := true, onRoadway := true } = true
#guard prohibited { ridden := Ridden.motorizedBicycle, attached := true, onRoadway := true } = true
#guard prohibited {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- motorcycle attached on roadway (P01): motorcycle listed; attached to vehicle on roadway
#guard (prohibited {ridden := Ridden.motorcycle, attached := true, onRoadway := true} == true)

-- motorized bicycle attached on roadway (P01): motorized bicycle listed
#guard (prohibited {ridden := Ridden.motorizedBicycle, attached := true, onRoadway := true} == true)

-- bicycle attached on roadway (P01): bicycle listed
#guard (prohibited {ridden := Ridden.bicycle, attached := true, onRoadway := true} == true)

-- coaster attached on roadway (P01): coaster listed
#guard (prohibited {ridden := Ridden.coaster, attached := true, onRoadway := true} == true)

-- roller skates attached on roadway (P01): roller skates listed
#guard (prohibited {ridden := Ridden.rollerSkates, attached := true, onRoadway := true} == true)

-- sled attached on roadway (P01): sled listed
#guard (prohibited {ridden := Ridden.sled, attached := true, onRoadway := true} == true)

-- toy vehicle attached on roadway (P01): toy vehicle listed
#guard (prohibited {ridden := Ridden.toyVehicle, attached := true, onRoadway := true} == true)

-- other conveyance attached on roadway (P01): only listed conveyances are covered
#guard (prohibited {ridden := Ridden.other, attached := true, onRoadway := true} == false)

-- bicycle not attached (P01): no attaching
#guard (prohibited {ridden := Ridden.bicycle, attached := false, onRoadway := true} == false)

-- bicycle attached, vehicle not on roadway (P01): vehicle must be on the roadway
#guard (prohibited {ridden := Ridden.bicycle, attached := true, onRoadway := false} == false)

-- sled neither attached nor on roadway (P01): neither condition
#guard (prohibited {ridden := Ridden.sled} == false)

-- other not attached (P01): nothing listed, no attaching
#guard (prohibited {ridden := Ridden.other, attached := false, onRoadway := true} == false)

-- roller skates attached, not on roadway (P01): vehicle must be on the roadway
#guard (prohibited {ridden := Ridden.rollerSkates, attached := true, onRoadway := false} == false)

end CaliforniaLaw.VEH.S21203
