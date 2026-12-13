/-!
# Vehicle Code § 23225

Status: **passed**

## The law

Stats. 2019, Ch. 497, Sec. 276 (AB 991, 2019-20 session). In force from 2020-01-01.

**P01** (a) (1) It is unlawful for the registered owner of any motor vehicle to keep in a motor vehicle, when the vehicle is upon any highway or on lands, as described in subdivision (c) of Section 23220, any bottle, can, or other receptacle containing any alcoholic beverage that has been opened, or a seal broken, or the contents of which have been partially removed, unless the container is kept in the trunk of the vehicle.

**P02** (2) If the vehicle is not equipped with a trunk and is not an off-highway motor vehicle subject to identification, as defined in Section 38012, the bottle, can, or other receptacle described in paragraph (1) shall be kept in some other area of the vehicle that is not normally occupied by the
driver or passengers.

**P03** For the purposes of this paragraph, a utility compartment or glove compartment shall be deemed to be within the area occupied by the driver and passengers.

**P04** (3) If the vehicle is not equipped with a trunk and is an off-highway motor vehicle subject to identification, as defined in subdivision (a) of Section 38012, the bottle, can, or other receptacle described in paragraph (1) shall be kept in a locked container.

**P05** As used in this paragraph, “locked container” means a secure container that is fully enclosed and locked by a padlock, key lock, combination lock, or similar locking device.

**P06** (b) Subdivision (a) is also applicable to a driver of a motor vehicle if the registered owner is not present in the vehicle.

**P07** (c) This section shall not apply to the living quarters of a housecar or
camper.
-/

/-!
## Choices made where the text is open

- A vehicle that has a trunk: I read (a)(1) as allowing only the trunk. A locked container elsewhere in such a vehicle is treated as unlawful. Confirm.
- A vehicle with no trunk and not off-highway: only "otherAreaNotOccupied" complies; a locked container in an occupied area is not treated as compliant. Confirm.
- Facts that contradict each other (location = trunk but hasTrunk = false) are treated as non-compliant. The header does not forbid this combination.
- Subd. (b) covers a driver "if the registered owner is not present"; I assume the isDriverOwnerAbsent flag already settles who the driver is and that the owner is absent.
- Whether the (c) living-quarters exemption covers a vehicle in the off-highway case is not stated; I apply it to all cases.
- Vehicle without trunk that is not an off-highway vehicle, container in a locked container: whether that locked container counts as an area not normally occupied by driver or passengers.
-/

/-!
## Points a checker marked as unclear or missing

- With a trunk, the code accepts only the trunk (P01 'unless ... kept in the trunk'); this matches the words.
- Location is a single enum, so a locked container kept in the trunk, or a locked container in a non-occupied area of a non-OHV with no trunk, cannot be described as both.
- There is no separate fact that the receptacle contains an alcoholic beverage; it is folded into containerOpened.
-/

namespace CaliforniaLaw.VEH.S23225

/-- Where in the vehicle an opened container is kept (P01-P05). -/
inductive Location where
  /-- In the trunk (P01). -/
  | trunk
  /-- In a locked container: fully enclosed and locked by padlock, key lock, combination lock or similar device (P05). -/
  | lockedContainer
  /-- In a utility compartment or glove compartment, which counts as an area occupied by driver and passengers (P03). -/
  | utilityOrGloveCompartment
  /-- In another area not normally occupied by the driver or passengers (P02). -/
  | otherAreaNotOccupied
  /-- In an area occupied by the driver or passengers. -/
  | occupiedArea
  deriving DecidableEq, Repr

/-- Facts about one motor vehicle and one alcoholic-beverage container. -/
structure Case where
  /-- True if the person asked about is the registered owner (P01). -/
  isRegisteredOwner : Bool := false
  /-- True if the person asked about is the driver and the registered owner is not present in the vehicle (P06). -/
  isDriverOwnerAbsent : Bool := false
  /-- True if the vehicle is upon a highway or on lands described in Section 23220(c) (P01). -/
  onHighwayOrCoveredLands : Bool := true
  /-- True if the container has been opened, has a broken seal, or has had contents partially removed (P01). -/
  containerOpened : Bool := true
  /-- True if the vehicle is equipped with a trunk (P02, P04). -/
  hasTrunk : Bool := true
  /-- True if the vehicle is an off-highway motor vehicle subject to identification under Section 38012 (P02, P04). -/
  isOffHighwayVehicle : Bool := false
  /-- True if the container is kept in the living quarters of a housecar or camper (P07). -/
  inLivingQuarters : Bool := false
  /-- Where the container is kept (P01-P05). -/
  location : Location := .trunk
  deriving DecidableEq, Repr

-- Helper: where the container must be kept.
-- (a)(1) "unless the container is kept in the trunk of the vehicle."
-- (a)(2) no trunk and not an identified off-highway vehicle: "kept in some other area of the
--        vehicle that is not normally occupied by the driver or passengers" (glove/utility
--        compartments are deemed occupied, so they do not comply).
-- (a)(3) no trunk and an off-highway vehicle: "kept in a locked container".
-- A vehicle with a trunk must use the trunk (reading chosen; see the open points above).
def locationCompliant (c : Case) : Bool :=
  if c.hasTrunk then c.location == Location.trunk
  else if c.isOffHighwayVehicle then c.location == Location.lockedContainer
  else c.location == Location.otherAreaNotOccupied

/-- 1 if the person asked about commits the unlawful act of keeping the opened container in the vehicle contrary to this section, 0 otherwise. Does not cover penalties or other offenses such as drinking while driving. -/
-- (a) "It is unlawful for the registered owner of any motor vehicle to keep ... any bottle, can,
--     or other receptacle containing any alcoholic beverage that has been opened ..."
-- (b) "Subdivision (a) is also applicable to a driver of a motor vehicle if the registered owner
--     is not present in the vehicle."
-- (c) "This section shall not apply to the living quarters of a housecar or camper."
def isUnlawful (c : Case) : Nat :=
  if (c.isRegisteredOwner || c.isDriverOwnerAbsent) && c.onHighwayOrCoveredLands
      && c.containerOpened && !c.inLivingQuarters && !locationCompliant c then 1 else 0

#guard isUnlawful { isRegisteredOwner := true } == 0
#guard isUnlawful { isRegisteredOwner := true, location := Location.occupiedArea } == 1
#guard isUnlawful { isRegisteredOwner := true, location := Location.utilityOrGloveCompartment } == 1
#guard isUnlawful { isRegisteredOwner := true, location := Location.lockedContainer } == 1
#guard isUnlawful { isRegisteredOwner := true, hasTrunk := false, location := Location.otherAreaNotOccupied } == 0
#guard isUnlawful { isRegisteredOwner := true, hasTrunk := false, location := Location.utilityOrGloveCompartment } == 1
#guard isUnlawful { isRegisteredOwner := true, hasTrunk := false, isOffHighwayVehicle := true, location := Location.lockedContainer } == 0
#guard isUnlawful { isRegisteredOwner := true, hasTrunk := false, isOffHighwayVehicle := true, location := Location.otherAreaNotOccupied } == 1
#guard isUnlawful { isDriverOwnerAbsent := true, location := Location.occupiedArea } == 1
#guard isUnlawful { location := Location.occupiedArea } == 0
#guard isUnlawful { isRegisteredOwner := true, location := Location.occupiedArea, inLivingQuarters := true } == 0
#guard isUnlawful { isRegisteredOwner := true, location := Location.occupiedArea, containerOpened := false } == 0
#guard isUnlawful { isRegisteredOwner := true, location := Location.occupiedArea, onHighwayOrCoveredLands := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- owner, container in trunk (P01): trunk is allowed
#guard (isUnlawful {isRegisteredOwner := true, location := Location.trunk} == 0)

-- owner, has trunk, occupied area (P01): not in trunk
#guard (isUnlawful {isRegisteredOwner := true, location := Location.occupiedArea} == 1)

-- owner, has trunk, locked container (P01 P04): locked-container rule only for vehicles without trunk
#guard (isUnlawful {isRegisteredOwner := true, hasTrunk := true, location := Location.lockedContainer} == 1)

-- owner, has trunk, other unoccupied area (P01 P02): (2) only when no trunk
#guard (isUnlawful {isRegisteredOwner := true, hasTrunk := true, location := Location.otherAreaNotOccupied} == 1)

-- no trunk, not OHV, other unoccupied area (P02): (2) satisfied
#guard (isUnlawful {isRegisteredOwner := true, hasTrunk := false, location := Location.otherAreaNotOccupied} == 0)

-- no trunk, not OHV, glove compartment (P02 P03): glove compartment deemed occupied area
#guard (isUnlawful {isRegisteredOwner := true, hasTrunk := false, location := Location.utilityOrGloveCompartment} == 1)

-- no trunk, not OHV, occupied area (P02): occupied area
#guard (isUnlawful {isRegisteredOwner := true, hasTrunk := false, location := Location.occupiedArea} == 1)

-- no trunk, OHV, locked container (P04 P05): (3) satisfied
#guard (isUnlawful {isRegisteredOwner := true, hasTrunk := false, isOffHighwayVehicle := true, location := Location.lockedContainer} == 0)

-- no trunk, OHV, other unoccupied area (P04): OHV must use locked container
#guard (isUnlawful {isRegisteredOwner := true, hasTrunk := false, isOffHighwayVehicle := true, location := Location.otherAreaNotOccupied} == 1)

-- no trunk, OHV, glove compartment (P04): not a locked container
#guard (isUnlawful {isRegisteredOwner := true, hasTrunk := false, isOffHighwayVehicle := true, location := Location.utilityOrGloveCompartment} == 1)

-- not on highway or covered lands (P01): location condition not met
#guard (isUnlawful {isRegisteredOwner := true, onHighwayOrCoveredLands := false, location := Location.occupiedArea} == 0)

-- container not opened (P01): only opened containers
#guard (isUnlawful {isRegisteredOwner := true, containerOpened := false, location := Location.occupiedArea} == 0)

-- living quarters of housecar (P07): (c) exclusion
#guard (isUnlawful {isRegisteredOwner := true, inLivingQuarters := true, location := Location.occupiedArea} == 0)

-- driver, owner absent, occupied area (P01 P06): (b) extends to driver
#guard (isUnlawful {isDriverOwnerAbsent := true, location := Location.occupiedArea} == 1)

-- driver, owner absent, trunk (P01 P06): trunk is allowed
#guard (isUnlawful {isDriverOwnerAbsent := true, location := Location.trunk} == 0)

-- neither owner nor driver with owner absent (P01 P06): section reaches only owner or such driver
#guard (isUnlawful {isRegisteredOwner := false, isDriverOwnerAbsent := false, location := Location.occupiedArea} == 0)

-- driver owner absent, living quarters (P06 P07): (c) exclusion
#guard (isUnlawful {isDriverOwnerAbsent := true, inLivingQuarters := true, location := Location.occupiedArea} == 0)

end CaliforniaLaw.VEH.S23225
