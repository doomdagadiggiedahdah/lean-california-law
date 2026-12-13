/-!
# Vehicle Code § 22106

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** No person shall start a vehicle stopped, standing, or parked on a highway, nor shall any person back a vehicle on a highway until such movement can be made with reasonable safety.
-/

namespace CaliforniaLaw.VEH.S22106

/-- The movement being made (P01). -/
inductive Movement where
  /-- Starting a vehicle that is stopped, standing, or parked on a highway. -/
  | startFromStopped
  /-- Backing a vehicle on a highway. -/
  | backing
  /-- Any other movement. -/
  | other
  deriving DecidableEq, Repr

structure Case where
  /-- The movement being made (P01). -/
  movement : Movement := Movement.other
  /-- True if the movement is on a highway (P01). -/
  onHighway : Bool := true
  /-- True if the movement can be made with reasonable safety at that time. A judgment question treated as one yes/no (P01). -/
  reasonablySafe : Bool := true
  deriving DecidableEq, Repr

/-- True if making the movement now is prohibited by this section: starting or backing on a highway when it cannot be made with reasonable safety (P01). Does not cover penalties or other laws. -/
-- "No person shall start a vehicle stopped, standing, or parked on a highway, nor shall any
-- person back a vehicle on a highway until such movement can be made with reasonable safety."
-- Prohibited only while the movement cannot be made with reasonable safety.
def prohibited (c : Case) : Bool :=
  c.onHighway && !c.reasonablySafe &&
    (match c.movement with
     | Movement.startFromStopped => true
     | Movement.backing => true
     | Movement.other => false)

#guard prohibited { movement := Movement.startFromStopped, reasonablySafe := false } = true
#guard prohibited { movement := Movement.backing, reasonablySafe := false } = true
#guard prohibited { movement := Movement.startFromStopped, reasonablySafe := true } = false
#guard prohibited { movement := Movement.backing, reasonablySafe := true } = false
#guard prohibited { movement := Movement.other, reasonablySafe := false } = false
#guard prohibited { movement := Movement.backing, onHighway := false, reasonablySafe := false } = false
#guard prohibited { movement := Movement.startFromStopped, onHighway := false, reasonablySafe := false } = false
#guard prohibited {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- start from parked, highway, unsafe (P01): cannot start until reasonably safe
#guard (prohibited {movement := Movement.startFromStopped, onHighway := true, reasonablySafe := false} == true)

-- start from parked, highway, safe (P01): safe movement allowed
#guard (prohibited {movement := Movement.startFromStopped, onHighway := true, reasonablySafe := true} == false)

-- backing, highway, unsafe (P01): cannot back until reasonably safe
#guard (prohibited {movement := Movement.backing, onHighway := true, reasonablySafe := false} == true)

-- backing, highway, safe (P01): safe movement allowed
#guard (prohibited {movement := Movement.backing, onHighway := true, reasonablySafe := true} == false)

-- other movement, highway, unsafe (P01): section covers only starting and backing
#guard (prohibited {movement := Movement.other, onHighway := true, reasonablySafe := false} == false)

-- other movement, highway, safe (P01): not covered
#guard (prohibited {movement := Movement.other, onHighway := true, reasonablySafe := true} == false)

-- start, off highway, unsafe (P01): only on a highway
#guard (prohibited {movement := Movement.startFromStopped, onHighway := false, reasonablySafe := false} == false)

-- backing, off highway, unsafe (P01): only on a highway
#guard (prohibited {movement := Movement.backing, onHighway := false, reasonablySafe := false} == false)

-- other, off highway, unsafe (P01): not covered
#guard (prohibited {movement := Movement.other, onHighway := false, reasonablySafe := false} == false)

-- start, off highway, safe (P01): not covered
#guard (prohibited {movement := Movement.startFromStopped, onHighway := false, reasonablySafe := true} == false)

-- backing, off highway, safe (P01): not covered
#guard (prohibited {movement := Movement.backing, onHighway := false, reasonablySafe := true} == false)

-- defaults (P01): other movement, safe
#guard (prohibited {} == false)

end CaliforniaLaw.VEH.S22106
