/-!
# Vehicle Code § 21230

Status: **passed**

## The law

Stats. 1999, Ch. 722, Sec. 5 (SB 441, 1999-00 session). In force from 2000-01-01.

**P01** Notwithstanding any other provision of law, a motorized scooter may be operated on a bicycle path or trail or bikeway, unless the local authority or the governing body of a local agency having jurisdiction over that path, trail, or bikeway prohibits that operation by ordinance.
-/

/-!
## Points a checker marked as unclear or missing

- P01 — prohibitedByOrdinance combines three elements: the right body (local authority or local agency governing body), jurisdiction over that path, and an ordinance. The field doc requires all three, matching the text.
-/

namespace CaliforniaLaw.VEH.S21230

/-- Facts about operating a motorized scooter on a bicycle path, trail or bikeway (P01). -/
structure Case where
  /-- The scooter is a motorized scooter (P01). -/
  isMotorizedScooter : Bool := true
  /-- The place of operation is a bicycle path, trail or bikeway (P01). -/
  onBicyclePathTrailOrBikeway : Bool := true
  /-- The local authority or governing body of the local agency having jurisdiction over that path, trail or bikeway has prohibited such operation by ordinance (P01). A mere rule that is not an ordinance is false. -/
  prohibitedByOrdinance : Bool := false
  deriving DecidableEq, Repr

/-- True if state law permits operating the scooter on that bicycle path, trail or bikeway (P01). Does NOT cover other rules (helmets, age, speed, roadways) or other places. If not a motorized scooter on such a path, false (the section does not grant permission). -/
-- "Notwithstanding any other provision of law, a motorized scooter may be operated on a
-- bicycle path or trail or bikeway, unless the local authority or the governing body of a
-- local agency having jurisdiction over that path, trail, or bikeway prohibits that
-- operation by ordinance."
-- "unless" attaches to the permission: an ordinance prohibition removes it.
def scooterMayOperate (c : Case) : Bool :=
  c.isMotorizedScooter && c.onBicyclePathTrailOrBikeway && !c.prohibitedByOrdinance

#guard scooterMayOperate {} == true
#guard scooterMayOperate { prohibitedByOrdinance := true } == false
#guard scooterMayOperate { isMotorizedScooter := false } == false
#guard scooterMayOperate { onBicyclePathTrailOrBikeway := false } == false
#guard scooterMayOperate { onBicyclePathTrailOrBikeway := false, prohibitedByOrdinance := true } == false
#guard scooterMayOperate { isMotorizedScooter := false, prohibitedByOrdinance := true } == false
#guard scooterMayOperate { isMotorizedScooter := true, onBicyclePathTrailOrBikeway := true, prohibitedByOrdinance := false } == true
#guard scooterMayOperate { isMotorizedScooter := false, onBicyclePathTrailOrBikeway := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- scooter on path, no ordinance (P01): permitted by default
#guard (scooterMayOperate {} == true)

-- explicit fields, no ordinance (P01): permitted
#guard (scooterMayOperate {isMotorizedScooter := true, onBicyclePathTrailOrBikeway := true, prohibitedByOrdinance := false} == true)

-- prohibited by ordinance (P01): local ordinance prohibits
#guard (scooterMayOperate {prohibitedByOrdinance := true} == false)

-- not a motorized scooter (P01): section only covers motorized scooters
#guard (scooterMayOperate {isMotorizedScooter := false} == false)

-- not on path (P01): section only covers paths, trails, bikeways
#guard (scooterMayOperate {onBicyclePathTrailOrBikeway := false} == false)

-- not scooter and prohibited (P01): neither
#guard (scooterMayOperate {isMotorizedScooter := false, prohibitedByOrdinance := true} == false)

-- not on path and prohibited (P01): neither
#guard (scooterMayOperate {onBicyclePathTrailOrBikeway := false, prohibitedByOrdinance := true} == false)

-- neither scooter nor path (P01): outside section
#guard (scooterMayOperate {isMotorizedScooter := false, onBicyclePathTrailOrBikeway := false} == false)

-- all false (P01): outside section
#guard (scooterMayOperate {isMotorizedScooter := false, onBicyclePathTrailOrBikeway := false, prohibitedByOrdinance := true} == false)

-- decide form permitted (P01): permitted
#guard (decide (scooterMayOperate {isMotorizedScooter := true, onBicyclePathTrailOrBikeway := true} = true))

-- decide form prohibited (P01): ordinance
#guard (decide (scooterMayOperate {isMotorizedScooter := true, onBicyclePathTrailOrBikeway := true, prohibitedByOrdinance := true} = false))

-- mere rule is not ordinance (P01): only an ordinance removes permission
#guard (scooterMayOperate {isMotorizedScooter := true, onBicyclePathTrailOrBikeway := true, prohibitedByOrdinance := false} != false)

end CaliforniaLaw.VEH.S21230
