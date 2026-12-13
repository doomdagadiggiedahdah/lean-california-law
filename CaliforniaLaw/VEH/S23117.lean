/-!
# Vehicle Code § 23117

Status: **passed**

## The law

Stats. 1987, Ch. 224, Sec. 1. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** (a) No person driving a motor vehicle shall transport any animal in the back of the vehicle in a space intended for any load on the vehicle on a highway unless the space is enclosed or has side and tail racks to a height of at least 46 inches extending vertically from the floor, the vehicle has installed means of preventing the animal from being discharged, or the animal is cross tethered to the vehicle, or is protected by a secured container or cage, in a manner which will prevent the animal from being thrown, falling, or jumping from the vehicle.

**P02** (b) This section does not apply to any of the following:

**P03** (1) The transportation of livestock.

**P04** (2) The transportation of a dog whose owner either owns or is employed by a ranching or farming operation who is traveling on a road in a rural area or who is traveling to and from a livestock auction.

**P05** (3) The transportation of a dog for purposes associated with ranching or farming.
-/

/-!
## Choices made where the text is open

- Does "in a manner which will prevent the animal from being thrown, falling, or jumping" qualify every listed method (enclosure, racks, installed means, tether, container) or only the container or cage? I applied it to all of them.
- Must an enclosed space also be 46 inches high? I applied the 46-inch height only to the side and tail racks.
- In P04, does "who is traveling" describe the owner or the dog? I used the dog, as the header's fields suggest.
- Is the 46-inch minimum met at exactly 46? I treated 46 as enough ("at least").
- An enclosed space, 46-inch racks, installed means, tether or cage that does not in fact prevent the animal from being thrown, falling or jumping: whether "in a manner which will prevent" qualifies every method or only the last ones is not settled.
- A non-dog animal transported for ranching or farming purposes that is not livestock: P05 is limited to dogs, but whether the animal is "livestock" is not defined.
-/

/-!
## Points a checker marked as unclear or missing

- The code applies 'in a manner which will prevent the animal from being thrown, falling, or jumping' to every protective method, including an enclosed space and racks. It could be read as qualifying only the later methods. The code's reading is fair.
- In P04, 'who is traveling' could refer to the owner or the dog. The code's single flags work under either reading.
-/

namespace CaliforniaLaw.VEH.S23117

/-- A driver transporting an animal on a highway (VEH 23117). -/
structure Case where
  /-- The person is driving a motor vehicle (P01). -/
  drivingMotorVehicle : Bool := false
  /-- The driving is on a highway (P01). -/
  onHighway : Bool := false
  /-- The animal is transported in the back of the vehicle in a space intended for any load (P01). -/
  animalInLoadSpace : Bool := false
  /-- The load space is enclosed (P01). -/
  spaceEnclosed : Bool := false
  /-- The load space has side racks (P01). -/
  hasSideRacks : Bool := false
  /-- The load space has tail racks (P01). -/
  hasTailRacks : Bool := false
  /-- Height in inches of the racks, measured vertically from the floor (P01). -/
  rackHeightInches : Nat := 0
  /-- The vehicle has installed means of preventing the animal from being discharged (P01). -/
  hasInstalledMeans : Bool := false
  /-- The animal is cross tethered to the vehicle (P01). -/
  crossTethered : Bool := false
  /-- The animal is in a secured container or cage (P01). -/
  inSecuredContainerOrCage : Bool := false
  /-- The method used prevents the animal from being thrown, falling or jumping from the vehicle (P01). -/
  preventsAnimalLeaving : Bool := false
  /-- The animal is livestock (P03). -/
  isLivestock : Bool := false
  /-- The animal is a dog (P04, P05). -/
  isDog : Bool := false
  /-- The dog's owner owns or is employed by a ranching or farming operation (P04). -/
  ownerOwnsOrWorksRanchFarm : Bool := false
  /-- The dog is traveling on a road in a rural area (P04). -/
  travelingRuralRoad : Bool := false
  /-- The dog is traveling to or from a livestock auction (P04). -/
  travelingToFromAuction : Bool := false
  /-- The dog is transported for purposes associated with ranching or farming (P05). -/
  forRanchFarmPurposes : Bool := false
  deriving DecidableEq, Repr

/-- Whether the driver violates the section: the driving and load-space conditions hold, no allowed method is used in a way that prevents the animal leaving, and no exception in (b) applies (P01-P05). Does NOT cover penalties. -/
-- P01: "No person driving a motor vehicle shall transport any animal in the back of the vehicle
-- in a space intended for any load on the vehicle on a highway unless the space is enclosed or
-- has side and tail racks to a height of at least 46 inches ..., the vehicle has installed means
-- of preventing the animal from being discharged, or the animal is cross tethered to the vehicle,
-- or is protected by a secured container or cage, in a manner which will prevent the animal from
-- being thrown, falling, or jumping from the vehicle."
-- Reading: "in a manner which will prevent..." qualifies every method; "at least 46" means >= 46
-- and applies to the racks only (not to "enclosed").
-- P03: "The transportation of livestock."
-- P04: "The transportation of a dog whose owner either owns or is employed by a ranching or
-- farming operation who is traveling on a road in a rural area or who is traveling to and from
-- a livestock auction." Reading: the "who is traveling" is the dog.
-- P05: "The transportation of a dog for purposes associated with ranching or farming."
def protectedMethod (c : Case) : Bool :=
  (c.spaceEnclosed ||
   (c.hasSideRacks && c.hasTailRacks && decide (46 ≤ c.rackHeightInches)) ||
   c.hasInstalledMeans || c.crossTethered || c.inSecuredContainerOrCage) &&
  c.preventsAnimalLeaving

def exemptTransport (c : Case) : Bool :=
  c.isLivestock ||
  (c.isDog && c.ownerOwnsOrWorksRanchFarm && (c.travelingRuralRoad || c.travelingToFromAuction)) ||
  (c.isDog && c.forRanchFarmPurposes)

def violatesSection (c : Case) : Bool :=
  c.drivingMotorVehicle && c.onHighway && c.animalInLoadSpace &&
  !(protectedMethod c) && !(exemptTransport c)

def base : Case :=
  { drivingMotorVehicle := true, onHighway := true, animalInLoadSpace := true }

#guard violatesSection base = true
#guard violatesSection {} = false
#guard violatesSection { base with onHighway := false } = false
#guard violatesSection { base with animalInLoadSpace := false } = false
#guard violatesSection { base with spaceEnclosed := true, preventsAnimalLeaving := true } = false
#guard violatesSection { base with spaceEnclosed := true } = true
#guard violatesSection { base with hasSideRacks := true, hasTailRacks := true, rackHeightInches := 46, preventsAnimalLeaving := true } = false
#guard violatesSection { base with hasSideRacks := true, hasTailRacks := true, rackHeightInches := 45, preventsAnimalLeaving := true } = true
#guard violatesSection { base with hasSideRacks := true, rackHeightInches := 50, preventsAnimalLeaving := true } = true
#guard violatesSection { base with crossTethered := true, preventsAnimalLeaving := true } = false
#guard violatesSection { base with inSecuredContainerOrCage := true, preventsAnimalLeaving := true } = false
#guard violatesSection { base with isLivestock := true } = false
#guard violatesSection { base with isDog := true, ownerOwnsOrWorksRanchFarm := true, travelingRuralRoad := true } = false
#guard violatesSection { base with isDog := true, ownerOwnsOrWorksRanchFarm := true } = true
#guard violatesSection { base with isDog := true, forRanchFarmPurposes := true } = false
#guard violatesSection { base with forRanchFarmPurposes := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- unprotected animal in truck bed (P01): no enclosure, racks, means, tether or cage
#guard (violatesSection {drivingMotorVehicle := true, onHighway := true, animalInLoadSpace := true} == true)

-- not on highway (P01): rule applies on a highway
#guard (violatesSection {drivingMotorVehicle := true, animalInLoadSpace := true} == false)

-- animal not in load space (P01): rule covers the back load space
#guard (violatesSection {drivingMotorVehicle := true, onHighway := true} == false)

-- enclosed space (P01): space enclosed
#guard (violatesSection {drivingMotorVehicle := true, onHighway := true, animalInLoadSpace := true, spaceEnclosed := true, preventsAnimalLeaving := true} == false)

-- side and tail racks 46 inches (P01): at least 46 inches
#guard (violatesSection {drivingMotorVehicle := true, onHighway := true, animalInLoadSpace := true, hasSideRacks := true, hasTailRacks := true, rackHeightInches := 46, preventsAnimalLeaving := true} == false)

-- side and tail racks 45 inches (P01): under 46 inches
#guard (violatesSection {drivingMotorVehicle := true, onHighway := true, animalInLoadSpace := true, hasSideRacks := true, hasTailRacks := true, rackHeightInches := 45, preventsAnimalLeaving := true} == true)

-- side and tail racks 47 inches (P01): over 46 inches
#guard (violatesSection {drivingMotorVehicle := true, onHighway := true, animalInLoadSpace := true, hasSideRacks := true, hasTailRacks := true, rackHeightInches := 47, preventsAnimalLeaving := true} == false)

-- side racks only, tall (P01): needs side and tail racks
#guard (violatesSection {drivingMotorVehicle := true, onHighway := true, animalInLoadSpace := true, hasSideRacks := true, rackHeightInches := 60, preventsAnimalLeaving := true} == true)

-- installed means (P01): installed means of preventing discharge
#guard (violatesSection {drivingMotorVehicle := true, onHighway := true, animalInLoadSpace := true, hasInstalledMeans := true, preventsAnimalLeaving := true} == false)

-- cross tethered (P01): cross tethered
#guard (violatesSection {drivingMotorVehicle := true, onHighway := true, animalInLoadSpace := true, crossTethered := true, preventsAnimalLeaving := true} == false)

-- secured cage (P01): secured container or cage
#guard (violatesSection {drivingMotorVehicle := true, onHighway := true, animalInLoadSpace := true, inSecuredContainerOrCage := true, preventsAnimalLeaving := true} == false)

-- prevents flag but no method (P01): none of the listed methods used
#guard (violatesSection {drivingMotorVehicle := true, onHighway := true, animalInLoadSpace := true, preventsAnimalLeaving := true} == true)

-- livestock (P02 P03): livestock excepted
#guard (violatesSection {drivingMotorVehicle := true, onHighway := true, animalInLoadSpace := true, isLivestock := true} == false)

-- ranch dog on rural road (P04): dog of ranch owner on rural road
#guard (violatesSection {drivingMotorVehicle := true, onHighway := true, animalInLoadSpace := true, isDog := true, ownerOwnsOrWorksRanchFarm := true, travelingRuralRoad := true} == false)

-- ranch dog to auction (P04): traveling to livestock auction
#guard (violatesSection {drivingMotorVehicle := true, onHighway := true, animalInLoadSpace := true, isDog := true, ownerOwnsOrWorksRanchFarm := true, travelingToFromAuction := true} == false)

-- ranch dog in city, not ranch purpose (P04): neither rural road nor auction nor ranch purpose
#guard (violatesSection {drivingMotorVehicle := true, onHighway := true, animalInLoadSpace := true, isDog := true, ownerOwnsOrWorksRanchFarm := true} == true)

-- non-ranch dog on rural road (P04): owner not tied to ranching or farming
#guard (violatesSection {drivingMotorVehicle := true, onHighway := true, animalInLoadSpace := true, isDog := true, travelingRuralRoad := true} == true)

-- dog for farming purposes (P05): purposes associated with ranching or farming
#guard (violatesSection {drivingMotorVehicle := true, onHighway := true, animalInLoadSpace := true, isDog := true, forRanchFarmPurposes := true} == false)

-- non-dog with ranch owner on rural road (P04): exception is for dogs only
#guard (violatesSection {drivingMotorVehicle := true, onHighway := true, animalInLoadSpace := true, ownerOwnsOrWorksRanchFarm := true, travelingRuralRoad := true} == true)

end CaliforniaLaw.VEH.S23117
