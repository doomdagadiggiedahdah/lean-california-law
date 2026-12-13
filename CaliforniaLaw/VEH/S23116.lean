/-!
# Vehicle Code § 23116

Status: **passed**

## The law

Stats. 2000, Ch. 308, Sec. 2 (AB 602, 1999-00 session). In force from 2001-01-01.

**P01** (a) No person driving a pickup truck or a flatbed motortruck on a highway shall transport any person in or on the back of the truck.

**P02** (b) No person shall ride in or on the back of a truck or flatbed motortruck being driven on a highway.

**P03** (c) Subdivisions (a) and (b) do not apply if the person in the back of the truck is secured with a restraint system.

**P04** The restraint system shall meet or exceed the federal motor vehicle safety standards published in Sections 571.207, 571.209, and 571.210 of Title 49 of the Code of Federal Regulations.

**P05** (d) Subdivisions (a), (b), and (c) do not apply to any person transporting one or more persons in the back of a truck or flatbed motortruck owned by a farmer or rancher, if that vehicle is used exclusively within the boundaries of lands owned or managed by that farmer or rancher, including the incidental use of that vehicle on not more than one mile of highway between one part of the farm or ranch to another part of that farm or ranch.

**P06** (e) Subdivisions (a), (b), and (c) do not apply if the person in the back of the truck or the flatbed is being transported in an emergency response situation by a public agency or pursuant to the direction or authority of a public agency.

**P07** As used in this subdivision, “emergency response situation” means instances in which necessary measures are needed in order to prevent injury or death to persons or to prevent, confine, or mitigate damage or destruction to property.

**P08** (f) Subdivisions (a) and (b) do not apply if the person in the back of the truck or flatbed motortruck is being transported in a parade that is supervised by a law enforcement agency and the speed of the truck while in the parade does not exceed eight miles per hour.
-/

/-!
## Choices made where the text is open

- P01 and P02: (a) names "a pickup truck or a flatbed motortruck" and (b) says "a truck or flatbed motortruck". I read (b) as covering any truck, including other trucks, but (a) only pickups and flatbeds.
- P03-P04: I required both a restraint system and that it meets the federal standards for exception (c).
- P05: I read "not more than one mile" as at most 5280 feet. The farm exception also needs the exclusive-use fact.
- P05: exception (d) is said to cover (a), (b) and (c), so I applied it to both driver and rider.
- P06: the exception needs both a public agency (or its direction or authority) and an emergency response situation. The text can also be read as requiring only one of them.
- P07: whether a situation is one where measures are "needed" is left to a court. I take the header flag as given.
- P08: the parade exception (f) covers (a) and (b) only, but (c) is not a separate offence, so this makes no difference to the result.
- Whether the farm/ranch exception (d) excuses the rider under (b): it says subdivisions (a)-(c) "do not apply to any person transporting" persons, which names the transporter, not the rider.
-/

/-!
## Points a checker marked as unclear or missing

- P05 says (d) applies 'to any person transporting' persons. The code also exempts the rider under (b). That reading is fair, because (d) says it displaces (b) as well.
- whether the farm's highway use runs 'between one part of the farm or ranch to another part' is folded into usedExclusivelyOnOwnLands. It is not a separate fact.
-/

namespace CaliforniaLaw.VEH.S23116

/-- Kind of vehicle (P01-P02). -/
inductive VehicleKind where
  | pickup
  | flatbedMotortruck
  | otherTruck
  | notATruck
  deriving DecidableEq, Repr

/-- Facts about one trip with a person in the back of a truck. -/
structure Case where
  /-- Vehicle kind (P01, P02). -/
  vehicle : VehicleKind := .notATruck
  /-- The truck is being driven on a highway (P01-P02). -/
  onHighway : Bool := false
  /-- A person is in or on the back of the truck (P01-P02). -/
  personInBack : Bool := false
  /-- The person is secured with a restraint system (P03). -/
  restrained : Bool := false
  /-- The restraint system meets or exceeds 49 CFR 571.207, 571.209 and 571.210 (P04). -/
  restraintMeetsFederalStandards : Bool := false
  /-- Truck is owned by a farmer or rancher (P05). -/
  ownedByFarmerOrRancher : Bool := false
  /-- Truck is used exclusively within lands owned or managed by that farmer or rancher, apart from incidental highway use (P05). -/
  usedExclusivelyOnOwnLands : Bool := false
  /-- Highway distance driven between parts of the farm or ranch, in feet (1 mile = 5280 feet) (P05). -/
  highwayFeetUsed : Nat := 0
  /-- Person is transported by a public agency or under its direction or authority (P06). -/
  byOrUnderPublicAgency : Bool := false
  /-- It is an emergency response situation: measures needed to prevent injury or death or to prevent, confine, or mitigate property damage (P06-P07). -/
  emergencyResponse : Bool := false
  /-- Truck is in a parade (P08). -/
  inParade : Bool := false
  /-- The parade is supervised by a law enforcement agency (P08). -/
  paradeSupervisedByLawEnforcement : Bool := false
  /-- Truck speed in the parade, miles per hour (P08). -/
  paradeSpeedMph : Nat := 0
  deriving DecidableEq, Repr

-- P03/P04 (c): "do not apply if the person in the back of the truck is secured with a restraint system. The
-- restraint system shall meet or exceed the federal motor vehicle safety standards ..."
-- Reading: the exception needs both a restraint and that it meets the standards.
def restraintOk (c : Case) : Bool :=
  c.restrained && c.restraintMeetsFederalStandards

-- P05 (d): "owned by a farmer or rancher, if that vehicle is used exclusively within the boundaries of lands
-- owned or managed by that farmer or rancher, including the incidental use of that vehicle on not more than one
-- mile of highway". One mile = 5280 feet; exactly 5280 is still "not more than".
def farmExempt (c : Case) : Bool :=
  c.ownedByFarmerOrRancher && c.usedExclusivelyOnOwnLands && decide (c.highwayFeetUsed ≤ 5280)

-- P06/P07 (e): "being transported in an emergency response situation by a public agency or pursuant to the
-- direction or authority of a public agency."
def emergencyExempt (c : Case) : Bool :=
  c.byOrUnderPublicAgency && c.emergencyResponse

-- P08 (f): "being transported in a parade that is supervised by a law enforcement agency and the speed of the
-- truck while in the parade does not exceed eight miles per hour."
def paradeExempt (c : Case) : Bool :=
  c.inParade && c.paradeSupervisedByLawEnforcement && decide (c.paradeSpeedMph ≤ 8)

-- Exceptions (c), (d), (e) apply to (a) and (b); (f) applies to (a) and (b) only (not (c)).
def anyExempt (c : Case) : Bool :=
  restraintOk c || farmExempt c || emergencyExempt c || paradeExempt c

/-- True if the driver violates subdivision (a) (transporting a person in the back of a pickup or flatbed on a highway), after exceptions (c)-(f). Does not cover penalties. -/
-- P01 (a): "No person driving a pickup truck or a flatbed motortruck on a highway shall transport any person in
-- or on the back of the truck."
def driverViolates (c : Case) : Bool :=
  (c.vehicle == .pickup || c.vehicle == .flatbedMotortruck) && c.onHighway && c.personInBack && !anyExempt c

/-- True if the rider violates subdivision (b) (riding in the back of a truck or flatbed on a highway), after exceptions (c)-(f). Does not cover penalties. -/
-- P02 (b): "No person shall ride in or on the back of a truck or flatbed motortruck being driven on a highway."
-- Reading: "a truck" covers any truck (pickup, flatbed, other truck).
def riderViolates (c : Case) : Bool :=
  (c.vehicle == .pickup || c.vehicle == .flatbedMotortruck || c.vehicle == .otherTruck)
    && c.onHighway && c.personInBack && !anyExempt c

#guard driverViolates { vehicle := .pickup, onHighway := true, personInBack := true } == true
#guard driverViolates { vehicle := .flatbedMotortruck, onHighway := true, personInBack := true } == true
#guard driverViolates { vehicle := .otherTruck, onHighway := true, personInBack := true } == false
#guard riderViolates { vehicle := .otherTruck, onHighway := true, personInBack := true } == true
#guard riderViolates { vehicle := .notATruck, onHighway := true, personInBack := true } == false
#guard riderViolates { vehicle := .pickup, onHighway := false, personInBack := true } == false
#guard driverViolates { vehicle := .pickup, onHighway := true } == false
#guard driverViolates { vehicle := .pickup, onHighway := true, personInBack := true, restrained := true, restraintMeetsFederalStandards := true } == false
#guard driverViolates { vehicle := .pickup, onHighway := true, personInBack := true, restrained := true } == true
#guard driverViolates { vehicle := .pickup, onHighway := true, personInBack := true, ownedByFarmerOrRancher := true, usedExclusivelyOnOwnLands := true, highwayFeetUsed := 5280 } == false
#guard driverViolates { vehicle := .pickup, onHighway := true, personInBack := true, ownedByFarmerOrRancher := true, usedExclusivelyOnOwnLands := true, highwayFeetUsed := 5281 } == true
#guard riderViolates { vehicle := .pickup, onHighway := true, personInBack := true, byOrUnderPublicAgency := true, emergencyResponse := true } == false
#guard riderViolates { vehicle := .pickup, onHighway := true, personInBack := true, byOrUnderPublicAgency := true } == true
#guard riderViolates { vehicle := .pickup, onHighway := true, personInBack := true, inParade := true, paradeSupervisedByLawEnforcement := true, paradeSpeedMph := 8 } == false
#guard riderViolates { vehicle := .pickup, onHighway := true, personInBack := true, inParade := true, paradeSupervisedByLawEnforcement := true, paradeSpeedMph := 9 } == true
#guard riderViolates { vehicle := .pickup, onHighway := true, personInBack := true, inParade := true, paradeSpeedMph := 5 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- pickup on highway, person in back (P01): subdivision (a)
#guard (driverViolates { vehicle := .pickup, onHighway := true, personInBack := true } == true)

-- flatbed on highway, person in back (P01): subdivision (a)
#guard (driverViolates { vehicle := .flatbedMotortruck, onHighway := true, personInBack := true } == true)

-- other truck, driver (P01): (a) covers only pickups and flatbeds
#guard (driverViolates { vehicle := .otherTruck, onHighway := true, personInBack := true } == false)

-- other truck, rider (P02): (b) covers any truck
#guard (riderViolates { vehicle := .otherTruck, onHighway := true, personInBack := true } == true)

-- pickup, rider (P02): (b)
#guard (riderViolates { vehicle := .pickup, onHighway := true, personInBack := true } == true)

-- not a truck, rider (P02): not a truck
#guard (riderViolates { vehicle := .notATruck, onHighway := true, personInBack := true } == false)

-- not on highway (P01 P02): only on a highway
#guard (driverViolates { vehicle := .pickup, personInBack := true } == false && riderViolates { vehicle := .pickup, personInBack := true } == false)

-- restrained to federal standards (P03 P04): (c) exception
#guard (driverViolates { vehicle := .pickup, onHighway := true, personInBack := true, restrained := true, restraintMeetsFederalStandards := true } == false && riderViolates { vehicle := .pickup, onHighway := true, personInBack := true, restrained := true, restraintMeetsFederalStandards := true } == false)

-- restrained, below federal standards (P03 P04): restraint system shall meet the federal standards
#guard (driverViolates { vehicle := .pickup, onHighway := true, personInBack := true, restrained := true } == true)

-- farm truck, 5280 feet of highway (P05): not more than one mile
#guard (driverViolates { vehicle := .pickup, onHighway := true, personInBack := true, ownedByFarmerOrRancher := true, usedExclusivelyOnOwnLands := true, highwayFeetUsed := 5280 } == false)

-- farm truck, 5281 feet of highway (P05): more than one mile
#guard (driverViolates { vehicle := .pickup, onHighway := true, personInBack := true, ownedByFarmerOrRancher := true, usedExclusivelyOnOwnLands := true, highwayFeetUsed := 5281 } == true)

-- farm truck, 5279 feet of highway (P05): under one mile
#guard (driverViolates { vehicle := .flatbedMotortruck, onHighway := true, personInBack := true, ownedByFarmerOrRancher := true, usedExclusivelyOnOwnLands := true, highwayFeetUsed := 5279 } == false)

-- farmer truck not used exclusively on lands (P05): must be used exclusively within the lands
#guard (driverViolates { vehicle := .pickup, onHighway := true, personInBack := true, ownedByFarmerOrRancher := true, highwayFeetUsed := 100 } == true)

-- not owned by farmer (P05): must be owned by a farmer or rancher
#guard (driverViolates { vehicle := .pickup, onHighway := true, personInBack := true, usedExclusivelyOnOwnLands := true, highwayFeetUsed := 100 } == true)

-- emergency by public agency (P06 P07): (e) exception
#guard (driverViolates { vehicle := .pickup, onHighway := true, personInBack := true, byOrUnderPublicAgency := true, emergencyResponse := true } == false && riderViolates { vehicle := .pickup, onHighway := true, personInBack := true, byOrUnderPublicAgency := true, emergencyResponse := true } == false)

-- emergency, no public agency (P06): must be by or under a public agency
#guard (riderViolates { vehicle := .pickup, onHighway := true, personInBack := true, emergencyResponse := true } == true)

-- public agency, no emergency (P06): must be an emergency response situation
#guard (driverViolates { vehicle := .pickup, onHighway := true, personInBack := true, byOrUnderPublicAgency := true } == true)

-- supervised parade at 8 mph (P08): does not exceed eight mph
#guard (driverViolates { vehicle := .flatbedMotortruck, onHighway := true, personInBack := true, inParade := true, paradeSupervisedByLawEnforcement := true, paradeSpeedMph := 8 } == false && riderViolates { vehicle := .flatbedMotortruck, onHighway := true, personInBack := true, inParade := true, paradeSupervisedByLawEnforcement := true, paradeSpeedMph := 8 } == false)

-- supervised parade at 9 mph (P08): exceeds eight mph
#guard (driverViolates { vehicle := .flatbedMotortruck, onHighway := true, personInBack := true, inParade := true, paradeSupervisedByLawEnforcement := true, paradeSpeedMph := 9 } == true)

-- supervised parade at 7 mph, rider (P08): under eight mph
#guard (riderViolates { vehicle := .pickup, onHighway := true, personInBack := true, inParade := true, paradeSupervisedByLawEnforcement := true, paradeSpeedMph := 7 } == false)

-- unsupervised parade at 5 mph (P08): parade must be supervised by law enforcement
#guard (driverViolates { vehicle := .pickup, onHighway := true, personInBack := true, inParade := true, paradeSpeedMph := 5 } == true)

-- no one in back (P01 P02): no person transported
#guard (driverViolates { vehicle := .pickup, onHighway := true } == false)

-- parade speed 8 but not in parade (P08): must be in a parade
#guard (riderViolates { vehicle := .pickup, onHighway := true, personInBack := true, paradeSupervisedByLawEnforcement := true, paradeSpeedMph := 8 } == true)

end CaliforniaLaw.VEH.S23116
