/-!
# Vehicle Code § 21959

Status: **passed**

## The law

Stats. 1972, Ch. 46. In force from between 1972-01-01 and 1974-01-01 (exact day not in files).

**P01** It is unlawful for any person to ski or toboggan on or across any roadway in such a manner as to interfere with the movement of vehicles thereon.

**P02** A person on skis proceeding on or across a highway at a pace no greater than a walk is not within the prohibition of this section and shall be considered to be a pedestrian with all the rights and duties thereof as prescribed in this code.
-/

/-!
## Choices made where the text is open

- "Roadway" (P01) and "highway" (P02) are different words; I treat them as the same place, as the header does.
- What counts as "interfere with the movement of vehicles" is for a court; the case supplies it as a yes/no fact.
- P02 says a slow skier is "not within the prohibition"; I apply that even if the skier interferes with vehicles. Pedestrian rights and duties themselves are not modelled.
- P01 speaks of a "roadway" and P02 of a "highway"; a skier on a part of a highway that is not roadway (e.g. shoulder) cannot be separated in the single onOrAcrossRoadway field, so such cases are left out.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says 'roadway' and P02 says 'highway'; the code uses one flag for both. A walking-pace skier on a highway but off the roadway is not modeled separately, but P01 would not reach them anyway.
-/

namespace CaliforniaLaw.VEH.S21959

/-- Activity of a person on a roadway. -/
inductive Activity where
  /-- Skiing (P01, P02). -/
  | ski
  /-- Tobogganing (P01). -/
  | toboggan
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- A person on or across a roadway. -/
structure Case where
  /-- What the person is doing (P01). -/
  activity : Activity := Activity.other
  /-- True if on or across a roadway/highway (P01, P02). -/
  onOrAcrossRoadway : Bool := true
  /-- True if the activity interferes with the movement of vehicles (P01). -/
  interferesWithVehicles : Bool := false
  /-- True if proceeding at a pace no greater than a walk (P02). -/
  atWalkingPaceOrSlower : Bool := false
  deriving DecidableEq, Repr

/-- True if the person is considered a pedestrian with a pedestrian's rights and duties under P02 (skier at walking pace or slower on or across a highway). -/
-- "A person on skis proceeding on or across a highway at a pace no greater than a walk ...
-- shall be considered to be a pedestrian with all the rights and duties thereof"
-- Reading: "highway" in P02 and "roadway" in P01 are both the header's onOrAcrossRoadway.
def treatedAsPedestrian (c : Case) : Bool :=
  c.activity == Activity.ski && c.onOrAcrossRoadway && c.atWalkingPaceOrSlower

/-- True if the person's conduct is unlawful under P01. Does NOT cover penalties. -/
-- P01: "It is unlawful for any person to ski or toboggan on or across any roadway in such a manner
-- as to interfere with the movement of vehicles thereon."
-- P02: a skier at walking pace "is not within the prohibition of this section".
def isUnlawful (c : Case) : Bool :=
  (c.activity == Activity.ski || c.activity == Activity.toboggan)
    && c.onOrAcrossRoadway && c.interferesWithVehicles && !treatedAsPedestrian c

#guard isUnlawful { activity := Activity.ski, interferesWithVehicles := true } = true
#guard isUnlawful { activity := Activity.toboggan, interferesWithVehicles := true } = true
#guard isUnlawful { activity := Activity.ski, interferesWithVehicles := false } = false
#guard isUnlawful { activity := Activity.ski, interferesWithVehicles := true, atWalkingPaceOrSlower := true } = false
#guard isUnlawful { activity := Activity.toboggan, interferesWithVehicles := true, atWalkingPaceOrSlower := true } = true
#guard isUnlawful { activity := Activity.other, interferesWithVehicles := true } = false
#guard isUnlawful { activity := Activity.ski, onOrAcrossRoadway := false, interferesWithVehicles := true } = false
#guard treatedAsPedestrian { activity := Activity.ski, atWalkingPaceOrSlower := true } = true
#guard treatedAsPedestrian { activity := Activity.ski, atWalkingPaceOrSlower := false } = false
#guard treatedAsPedestrian { activity := Activity.toboggan, atWalkingPaceOrSlower := true } = false
#guard treatedAsPedestrian { activity := Activity.ski, onOrAcrossRoadway := false, atWalkingPaceOrSlower := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- skiing fast, interfering (P01): ski interfering with vehicles
#guard (isUnlawful {activity := Activity.ski, onOrAcrossRoadway := true, interferesWithVehicles := true, atWalkingPaceOrSlower := false} == true)

-- toboggan interfering (P01): toboggan interfering
#guard (isUnlawful {activity := Activity.toboggan, onOrAcrossRoadway := true, interferesWithVehicles := true} == true)

-- skiing, no interference (P01): must interfere
#guard (isUnlawful {activity := Activity.ski, onOrAcrossRoadway := true, interferesWithVehicles := false} == false)

-- toboggan, no interference (P01): must interfere
#guard (isUnlawful {activity := Activity.toboggan, onOrAcrossRoadway := true, interferesWithVehicles := false} == false)

-- other activity interfering (P01): only ski or toboggan
#guard (isUnlawful {activity := Activity.other, onOrAcrossRoadway := true, interferesWithVehicles := true} == false)

-- skier at walking pace interfering (P01 P02): P02: not within the prohibition
#guard (isUnlawful {activity := Activity.ski, onOrAcrossRoadway := true, interferesWithVehicles := true, atWalkingPaceOrSlower := true} == false)

-- toboggan at walking pace interfering (P01 P02): P02 only covers persons on skis
#guard (isUnlawful {activity := Activity.toboggan, onOrAcrossRoadway := true, interferesWithVehicles := true, atWalkingPaceOrSlower := true} == true)

-- skiing interfering, not on roadway (P01): must be on or across roadway
#guard (isUnlawful {activity := Activity.ski, onOrAcrossRoadway := false, interferesWithVehicles := true} == false)

-- skier at walk is pedestrian (P02): P02
#guard (treatedAsPedestrian {activity := Activity.ski, onOrAcrossRoadway := true, atWalkingPaceOrSlower := true} == true)

-- skier at walk interfering is pedestrian (P02): P02 has no interference condition
#guard (treatedAsPedestrian {activity := Activity.ski, onOrAcrossRoadway := true, interferesWithVehicles := true, atWalkingPaceOrSlower := true} == true)

-- skier faster than walk (P02): pace greater than a walk
#guard (treatedAsPedestrian {activity := Activity.ski, onOrAcrossRoadway := true, atWalkingPaceOrSlower := false} == false)

-- toboggan at walk not pedestrian (P02): P02 only skis
#guard (treatedAsPedestrian {activity := Activity.toboggan, onOrAcrossRoadway := true, atWalkingPaceOrSlower := true} == false)

-- skier at walk off the highway (P02): must be on or across a highway
#guard (treatedAsPedestrian {activity := Activity.ski, onOrAcrossRoadway := false, atWalkingPaceOrSlower := true} == false)

-- other activity at walk (P02): not on skis
#guard (treatedAsPedestrian {activity := Activity.other, onOrAcrossRoadway := true, atWalkingPaceOrSlower := true} == false)

end CaliforniaLaw.VEH.S21959
