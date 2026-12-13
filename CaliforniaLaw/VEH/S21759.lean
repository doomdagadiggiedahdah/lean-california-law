/-!
# Vehicle Code § 21759

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** The driver of any vehicle approaching any horse drawn vehicle, any ridden animal, or any livestock shall exercise proper control of his vehicle and shall reduce speed or stop as may appear necessary or as may be signalled or otherwise requested by any person driving, riding or in charge of the animal or livestock in order to avoid frightening and to safeguard the animal or livestock and to insure the safety of any person driving or riding the animal or in charge of the livestock.
-/

/-!
## Choices made where the text is open

- "as may appear necessary or as may be signalled or otherwise requested": I read the two triggers as alternatives (either one creates the duty). Confirm.
- Whether reducing speed or stopping "appears necessary" is a judgment for a court; the header treats it as a yes/no fact.
- The duty to "exercise proper control" is separate and not modelled (header limits the function to slow/stop).
-/

namespace CaliforniaLaw.VEH.S21759

/-- What the vehicle is approaching (P01). -/
inductive Approached where
  /-- A horse drawn vehicle. -/
  | horseDrawnVehicle
  /-- A ridden animal. -/
  | riddenAnimal
  /-- Livestock. -/
  | livestock
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a driver approaching an animal or animal-drawn vehicle (VEH 21759). -/
structure Case where
  /-- What the driver is approaching (P01). -/
  approached : Approached := Approached.other
  /-- A person driving, riding or in charge of the animal or livestock signalled or otherwise requested that the driver slow or stop (P01). -/
  signalledOrRequested : Bool := false
  /-- Reducing speed or stopping appears necessary to avoid frightening and to safeguard the animal or livestock and to insure the safety of any person driving, riding or in charge (a judgment treated as one yes/no fact) (P01). -/
  appearsNecessary : Bool := false
  deriving DecidableEq, Repr

/--True if the driver must reduce speed or stop (P01): approaching a horse drawn vehicle, ridden animal or livestock, and it appears necessary or was signalled or requested. Does NOT cover the separate duty to exercise proper control, or penalties. -/
-- "The driver of any vehicle approaching any horse drawn vehicle, any ridden animal,
-- or any livestock ... shall reduce speed or stop as may appear necessary or as may be
-- signalled or otherwise requested by any person driving, riding or in charge of the animal"
-- Reading: "necessary" OR "signalled/requested" each trigger the duty (plainest reading).
def mustReduceSpeedOrStop (c : Case) : Bool :=
  (c.approached != Approached.other) && (c.appearsNecessary || c.signalledOrRequested)

#guard mustReduceSpeedOrStop {} == false
#guard mustReduceSpeedOrStop { approached := Approached.livestock, appearsNecessary := true } == true
#guard mustReduceSpeedOrStop { approached := Approached.horseDrawnVehicle, signalledOrRequested := true } == true
#guard mustReduceSpeedOrStop { approached := Approached.riddenAnimal, signalledOrRequested := true } == true
#guard mustReduceSpeedOrStop { approached := Approached.riddenAnimal } == false
#guard mustReduceSpeedOrStop { approached := Approached.other, appearsNecessary := true, signalledOrRequested := true } == false
#guard mustReduceSpeedOrStop { approached := Approached.horseDrawnVehicle, appearsNecessary := true } == true
#guard mustReduceSpeedOrStop { approached := Approached.livestock } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- horse drawn vehicle, appears necessary (P01): as may appear necessary
#guard (mustReduceSpeedOrStop {approached := Approached.horseDrawnVehicle, appearsNecessary := true} == true)

-- horse drawn vehicle, signalled (P01): as may be signalled
#guard (mustReduceSpeedOrStop {approached := Approached.horseDrawnVehicle, signalledOrRequested := true} == true)

-- horse drawn vehicle, neither (P01): no need and no signal
#guard (mustReduceSpeedOrStop {approached := Approached.horseDrawnVehicle} == false)

-- ridden animal, signalled (P01): rider requested
#guard (mustReduceSpeedOrStop {approached := Approached.riddenAnimal, signalledOrRequested := true} == true)

-- ridden animal, appears necessary (P01): appears necessary
#guard (mustReduceSpeedOrStop {approached := Approached.riddenAnimal, appearsNecessary := true} == true)

-- ridden animal, neither (P01): no trigger
#guard (mustReduceSpeedOrStop {approached := Approached.riddenAnimal} == false)

-- livestock, both (P01): either trigger suffices
#guard (mustReduceSpeedOrStop {approached := Approached.livestock, appearsNecessary := true, signalledOrRequested := true} == true)

-- livestock, signalled only (P01): person in charge requested
#guard (mustReduceSpeedOrStop {approached := Approached.livestock, signalledOrRequested := true} == true)

-- livestock, neither (P01): no trigger
#guard (mustReduceSpeedOrStop {approached := Approached.livestock} == false)

-- other thing, both triggers (P01): section covers only listed animals and vehicles
#guard (mustReduceSpeedOrStop {approached := Approached.other, appearsNecessary := true, signalledOrRequested := true} == false)

-- other thing, necessary (P01): not covered
#guard (mustReduceSpeedOrStop {approached := Approached.other, appearsNecessary := true} == false)

-- other thing, nothing (P01): not covered
#guard (mustReduceSpeedOrStop {approached := Approached.other} == false)

end CaliforniaLaw.VEH.S21759
