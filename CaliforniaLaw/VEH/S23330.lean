/-!
# Vehicle Code § 23330

Status: **passed**

## The law

Stats. 1999, Ch. 722, Sec. 8 (SB 441, 1999-00 session). In force from 2000-01-01.

**P01** Except where a special permit has been obtained from the Department of Transportation under the provisions of Article 6 (commencing with Section 35780) of Chapter 5 of Division 15, none of the following shall be permitted on any vehicular crossing:

**P02** (a) Animals while being led or driven, even though tethered or harnessed.

**P03** (b) Bicycles, motorized bicycles, or motorized scooters, unless the department by signs indicates that bicycles, motorized bicycles, or motorized scooters, or any combination thereof, are permitted upon all or any portion of the vehicular crossing.

**P04** (c) Vehicles having a total width of vehicle or load exceeding 102 inches.

**P05** (d) Vehicles carrying items prohibited by regulations promulgated by the Department of Transportation.
-/

/-!
## Choices made where the text is open

- Does the special permit lift all four prohibitions (my reading) or only the ones that Article 6 permits cover (such as oversize loads)?
- Is a bicycle or scooter also a "vehicle" for the width and prohibited-items rules? I treat Thing as exclusive, so bicycles are only governed by P03.
- "Animals ... even though tethered or harnessed": I treat all such animals as prohibited, whether or not they pull a vehicle.
- A bicycle or scooter permitted by signs but wider than 102 inches or carrying prohibited items: whether it counts as a "vehicle" under (c)/(d).
- A Thing.other with width over 102 inches or carrying prohibited items: whether it is a vehicle.
-/

/-!
## Points a checker marked as unclear or missing

- P01 the special-permit exception is applied to all four items, including animals and bicycles; the text's 'none of the following' supports that.
- whether the signs cover the specific type of cycle and the portion of the crossing in use is collapsed into one boolean (signsPermitIt).
-/

namespace CaliforniaLaw.VEH.S23330

/-- What is trying to use the vehicular crossing (P02 to P05). -/
inductive Thing where
  /-- Animals being led or driven, even if tethered or harnessed (P02). -/
  | animalLedOrDriven
  /-- A bicycle, motorized bicycle or motorized scooter (P03). -/
  | bicycleOrScooter
  /-- A vehicle (P04, P05). -/
  | vehicle
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- One thing seeking to use a vehicular crossing. -/
structure Case where
  /-- What it is. -/
  thing : Thing := Thing.other
  /-- A special permit was obtained from the Department of Transportation under Article 6 (Section 35780 ff.) (P01). -/
  specialPermit : Bool := false
  /-- The department's signs indicate that this kind of bicycle, motorized bicycle or motorized scooter is permitted on the part of the crossing used (P03). -/
  signsPermitIt : Bool := false
  /-- Total width of vehicle or load, in inches (P04). -/
  widthInches : Nat := 0
  /-- The vehicle carries items prohibited by Department of Transportation regulations (P05). -/
  carriesRegulationProhibitedItems : Bool := false
  deriving DecidableEq, Repr

/-- Whether this thing is prohibited from the crossing (true means not permitted). Does NOT cover what the department's regulations list or other crossing rules. -/
-- P01: "Except where a special permit has been obtained ..., none of the following shall be permitted on any vehicular crossing:"
-- P02: animals led or driven. P03: bicycles etc. "unless the department by signs indicates that [they] are permitted". P04: "total width of vehicle or load exceeding 102 inches". P05: vehicles carrying regulation-prohibited items.
-- Reading: the permit exception covers all four items.
def prohibitedOnCrossing (c : Case) : Bool :=
  if c.specialPermit then false
  else
    match c.thing with
    | Thing.animalLedOrDriven => true
    | Thing.bicycleOrScooter => !c.signsPermitIt
    | Thing.vehicle => decide (102 < c.widthInches) || c.carriesRegulationProhibitedItems
    | Thing.other => false

#guard prohibitedOnCrossing { thing := Thing.animalLedOrDriven }
#guard !prohibitedOnCrossing { thing := Thing.animalLedOrDriven, specialPermit := true }
#guard prohibitedOnCrossing { thing := Thing.bicycleOrScooter }
#guard !prohibitedOnCrossing { thing := Thing.bicycleOrScooter, signsPermitIt := true }
#guard !prohibitedOnCrossing { thing := Thing.vehicle, widthInches := 102 }
#guard prohibitedOnCrossing { thing := Thing.vehicle, widthInches := 103 }
#guard !prohibitedOnCrossing { thing := Thing.vehicle, widthInches := 101 }
#guard !prohibitedOnCrossing { thing := Thing.vehicle, widthInches := 103, specialPermit := true }
#guard prohibitedOnCrossing { thing := Thing.vehicle, widthInches := 90, carriesRegulationProhibitedItems := true }
#guard !prohibitedOnCrossing { thing := Thing.vehicle, widthInches := 90, carriesRegulationProhibitedItems := true, specialPermit := true }
#guard !prohibitedOnCrossing { thing := Thing.other, widthInches := 200 }
#guard prohibitedOnCrossing { thing := Thing.bicycleOrScooter, signsPermitIt := false, specialPermit := false, widthInches := 10 }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- animal led (P01 P02): (a)
#guard (prohibitedOnCrossing {thing := Thing.animalLedOrDriven} == true)

-- animal with special permit (P01 P02): except where special permit
#guard (prohibitedOnCrossing {thing := Thing.animalLedOrDriven, specialPermit := true} == false)

-- bicycle, no signs (P03): (b)
#guard (prohibitedOnCrossing {thing := Thing.bicycleOrScooter} == true)

-- bicycle, signs permit (P03): unless signs indicate permitted
#guard (prohibitedOnCrossing {thing := Thing.bicycleOrScooter, signsPermitIt := true} == false)

-- bicycle, special permit (P01 P03): special permit exception
#guard (prohibitedOnCrossing {thing := Thing.bicycleOrScooter, specialPermit := true} == false)

-- vehicle 102 inches (P04): exceeding 102 only
#guard (prohibitedOnCrossing {thing := Thing.vehicle, widthInches := 102} == false)

-- vehicle 103 inches (P04): exceeds 102
#guard (prohibitedOnCrossing {thing := Thing.vehicle, widthInches := 103} == true)

-- vehicle 101 inches (P04): under limit
#guard (prohibitedOnCrossing {thing := Thing.vehicle, widthInches := 101} == false)

-- vehicle 103 with permit (P01 P04): special permit
#guard (prohibitedOnCrossing {thing := Thing.vehicle, widthInches := 103, specialPermit := true} == false)

-- vehicle with prohibited items (P05): (d)
#guard (prohibitedOnCrossing {thing := Thing.vehicle, widthInches := 80, carriesRegulationProhibitedItems := true} == true)

-- prohibited items with permit (P01 P05): special permit
#guard (prohibitedOnCrossing {thing := Thing.vehicle, widthInches := 80, carriesRegulationProhibitedItems := true, specialPermit := true} == false)

-- ordinary vehicle (P04 P05): nothing applies
#guard (prohibitedOnCrossing {thing := Thing.vehicle, widthInches := 80} == false)

-- other thing (P01): not listed
#guard (prohibitedOnCrossing {thing := Thing.other} == false)

-- wide and prohibited items (P04 P05): both
#guard (prohibitedOnCrossing {thing := Thing.vehicle, widthInches := 120, carriesRegulationProhibitedItems := true} == true)

-- wide vehicle, signs irrelevant (P03 P04): signs only for bicycles/scooters
#guard (prohibitedOnCrossing {thing := Thing.vehicle, widthInches := 110, signsPermitIt := true} == true)

-- animal, signs irrelevant (P02 P03): signs exception only for (b)
#guard (prohibitedOnCrossing {thing := Thing.animalLedOrDriven, signsPermitIt := true} == true)

end CaliforniaLaw.VEH.S23330
