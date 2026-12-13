/-!
# Vehicle Code § 23301.5

Status: **passed**

## The law

Stats. 2025, Ch. 87, Sec. 1 (AB 1114, 2025-26 session). In force from 2026-01-01.

**P01** (a) An authorized emergency vehicle is exempt from any requirement to pay a toll or other charge on a vehicular crossing, toll highway, or high-occupancy toll (HOT) lane, including the requirements of Section 23301, if all of the following conditions are satisfied:

**P02** (1) The authorized emergency vehicle is properly displaying an exempt California license plate, and is properly identified or marked as an authorized emergency vehicle, including, but not limited to, displaying an external surface-mounted red warning light, blue warning light, or both, and displaying either of the following:

**P03** (A) Public agency
identification, including, but not limited to, “Fire Department,” “Sheriff,” or “Police.”

**P04** (B) “Ambulance.”
(2) (A) The vehicle is being driven while responding to or returning from an urgent or emergency call, engaged in an urgent or emergency response, or engaging in a fire station coverage assignment directly related to an emergency response.

**P05** (B) For purposes of this paragraph, an “urgent” response or call means an incident or circumstance that requires an immediate response to a public safety-related incident, but does not warrant the use of emergency warning lights. “Urgent” does not include any personal use, commuting, training, or administrative uses.

**P06** (C) Notwithstanding subparagraph (A), an authorized emergency vehicle, when returning from an urgent or emergency call, or from being engaged in an urgent or emergency response, or from engaging in a fire station coverage assignment directly related to an emergency response, shall not be exempt from any requirement to pay a toll or other charge imposed while traveling on a HOT lane.

**P07** (3) The driver of the vehicle determines that the use of the toll facility shall likely improve the availability or response and arrival time of the authorized emergency vehicle and its delivery of essential public safety services.

**P08** (b) If the operator of a toll facility elects to send a bill or invoice to the public agency for the use of the toll facility by an authorized emergency
vehicle, exempt pursuant to subdivision (a), the fire chief, police chief, county sheriff, head of the public agency, ambulance corporation chief executive, or their designee, is authorized to certify in writing that the authorized emergency vehicle was responding to or returning from an emergency call or response and is exempt from the payment of the toll or other charge in accordance with this section.

**P09** The letter shall be accepted by the toll operator in lieu of payment and is a public document.

**P10** (c) An authorized emergency vehicle that does not comply with this section is not exempt from the requirement to pay a toll or other charge on a toll highway, vehicular crossing, or HOT lane.

**P11** Upon information and belief of the toll operator that an authorized emergency vehicle is not in compliance with this section, the fire chief, police chief,
county sheriff, head of the public agency,
ambulance corporation chief executive, or their designee, upon the written request of the owner or operator of the toll facility, shall provide or otherwise make accessible to the toll operator the dispatch records or log books relevant to the time period when the vehicle was in use on the toll highway, vehicular crossing, or HOT lane.

**P12** (d) Upon the request of a private or public local emergency service provider, an owner or operator of a toll facility shall enter into an agreement to establish mutually agreed upon terms for the use of the toll facility by the emergency service provider, including, but not limited to, being exempt from toll payment.

**P13** This section shall not prohibit the owner or operator of a toll facility from having a policy that meets or exceeds this section.

**P14** If at any time an emergency service provider or
the owner or operator of a toll facility opts to terminate an agreement regarding the payment and processing of tolls or other charges, this section shall apply to the emergency service provider and the toll facility.

**P15** An agreement between an emergency service provider and the owner or operator of a toll facility does not exempt other emergency service providers not named in the original agreement and the toll facility from the requirements of this section when those other emergency service providers use a toll facility in the jurisdiction of the owner or operator of the toll facility.

**P16** (e) Sections 23302 and 23302.5 do not apply to authorized emergency vehicles exempt pursuant to this section.

**P17** (f) As used in this section, “toll facility” includes a toll road, HOT lane, toll bridge,
toll highway, a vehicular crossing for which payment of a toll or charge is required, or any other toll facility.
-/

/-!
## Choices made where the text is open

- Fire station coverage: does it need an urgent or emergency call kind as well? I let it count on its own, whatever callKind is.
- Fire station coverage on a HOT lane: P06 bars only "returning from" coverage. I treated movement fireStationCoverage on a HOT lane as exempt. Is that right?
- The header has no field for "returning from fire station coverage", so Movement.returning stands for all returns. Is a separate field needed?
- "Properly displaying" the plate and "properly identified or marked" are taken as given in the Bool fields. A court may decide what counts.
- Emergency or urgent call with movement `other`: P04 also covers being "engaged in an urgent or emergency response", which may or may not fit `other`.
- Fire station coverage assignment with call kind `urgent` or `neither`: the assignment must be "directly related to an emergency response", and how callKind interacts with that is unclear.
-/

/-!
## Points a checker marked as unclear or missing

- The P02 marking test ('including, but not limited to,' red or blue lights) is folded into one Bool, properlyMarkedWithWarningLights. The text arguably does not require the lights themselves.
- There is no way to represent 'returning from a fire station coverage assignment'. P04 exempts only 'engaging in' coverage, and P06 mentions returning from coverage only to deny the exemption on HOT lanes. The Movement enum cannot tell this case apart from returning from a call.
- Exemptions by agreement or operator policy (P12-P15), certification letters (P08-P09), dispatch records (P11), and the non-application of 23302/23302.5 (P16) are not modeled.
-/

namespace CaliforniaLaw.VEH.S23301_5

/-- Kind of call or response the vehicle is on (P04, P05). -/
inductive CallKind where
  /-- An emergency call or emergency response (P04). -/
  | emergency
  /-- An urgent call: an incident needing an immediate public-safety response but not emergency warning lights (P05). -/
  | urgent
  /-- Neither, including personal use, commuting, training, or administrative use (P05). -/
  | neither
  deriving DecidableEq, Repr

/-- What the vehicle is doing with respect to the call (P04, P06). -/
inductive Movement where
  /-- Responding to the call (P04). -/
  | responding
  /-- Returning from the call (P04, P06). -/
  | returning
  /-- Engaging in a fire station coverage assignment directly related to an emergency response (P04). -/
  | fireStationCoverage
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- One trip of a vehicle on one toll facility (VEH 23301.5). -/
structure Case where
  /-- The vehicle is an authorized emergency vehicle (P01). -/
  isAuthorizedEmergencyVehicle : Bool := false
  /-- The vehicle is properly displaying an exempt California license plate (P02). -/
  displaysExemptPlate : Bool := false
  /-- The vehicle is properly identified or marked as an authorized emergency vehicle, including an external surface-mounted red and/or blue warning light (P02). -/
  properlyMarkedWithWarningLights : Bool := false
  /-- The vehicle displays public agency identification (such as "Fire Department," "Sheriff," "Police") or "Ambulance" (P02-P03). -/
  displaysAgencyIdOrAmbulance : Bool := false
  /-- Kind of call or response the vehicle is on (P04-P05). -/
  callKind : CallKind := CallKind.neither
  /-- What the vehicle is doing in relation to the call (P04, P06). -/
  movement : Movement := Movement.other
  /-- The driver determined that use of the toll facility will likely improve availability or response and arrival time and delivery of essential public safety services (P07). -/
  driverDeterminedImprovesResponse : Bool := false
  /-- The toll is charged on a high-occupancy toll (HOT) lane (P01, P06, P17). -/
  onHotLane : Bool := false
  deriving DecidableEq, Repr

/-- True if the vehicle is exempt from the toll or charge on this facility under subdivision (a) of VEH 23301.5. Does NOT cover separate agreements under (d), a toll operator's own more generous policy, billing and certification letters, or Sections 23302 and 23302.5. -/
/-
  "(a) An authorized emergency vehicle is exempt from any requirement to pay a toll or other
  charge ... if all of the following conditions are satisfied: (1) ... properly displaying an
  exempt California license plate, and is properly identified or marked ... displaying either
  of the following: (A) Public agency identification ... (B) 'Ambulance.' (2)(A) The vehicle
  is being driven while responding to or returning from an urgent or emergency call, engaged
  in an urgent or emergency response, or engaging in a fire station coverage assignment
  directly related to an emergency response. ... (C) Notwithstanding subparagraph (A), an
  authorized emergency vehicle, when returning from ... shall not be exempt from any
  requirement to pay a toll or other charge imposed while traveling on a HOT lane. (3) The
  driver of the vehicle determines that the use of the toll facility shall likely improve ..."
  "(c) An authorized emergency vehicle that does not comply with this section is not exempt"

  Reading chosen: responding/returning need an emergency or urgent call; fire station
  coverage counts on its own (it is "directly related to an emergency response" by its
  wording). Returning on a HOT lane is never exempt; responding or coverage on a HOT lane
  stays exempt. All conditions must hold together.
-/
def tollExempt (c : Case) : Bool :=
  let callOk : Bool :=
    match c.movement with
    | Movement.responding => c.callKind != CallKind.neither
    | Movement.returning => c.callKind != CallKind.neither && !c.onHotLane
    | Movement.fireStationCoverage => true
    | Movement.other => false
  c.isAuthorizedEmergencyVehicle && c.displaysExemptPlate && c.properlyMarkedWithWarningLights
    && c.displaysAgencyIdOrAmbulance && callOk && c.driverDeterminedImprovesResponse

def baseEv : Case :=
  { isAuthorizedEmergencyVehicle := true, displaysExemptPlate := true,
    properlyMarkedWithWarningLights := true, displaysAgencyIdOrAmbulance := true,
    callKind := CallKind.emergency, movement := Movement.responding,
    driverDeterminedImprovesResponse := true, onHotLane := false }

#guard tollExempt baseEv
#guard !tollExempt { baseEv with isAuthorizedEmergencyVehicle := false }
#guard !tollExempt { baseEv with displaysExemptPlate := false }
#guard !tollExempt { baseEv with properlyMarkedWithWarningLights := false }
#guard !tollExempt { baseEv with displaysAgencyIdOrAmbulance := false }
#guard !tollExempt { baseEv with driverDeterminedImprovesResponse := false }
#guard tollExempt { baseEv with callKind := CallKind.urgent }
#guard !tollExempt { baseEv with callKind := CallKind.neither }
#guard tollExempt { baseEv with movement := Movement.returning }
#guard !tollExempt { baseEv with movement := Movement.returning, onHotLane := true }
#guard tollExempt { baseEv with onHotLane := true }
#guard tollExempt { baseEv with movement := Movement.fireStationCoverage }
#guard !tollExempt { baseEv with movement := Movement.other }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- emergency responding, all conditions (P01 P02 P04 P07): all conditions satisfied
#guard (tollExempt {isAuthorizedEmergencyVehicle := true, displaysExemptPlate := true, properlyMarkedWithWarningLights := true, displaysAgencyIdOrAmbulance := true, callKind := CallKind.emergency, movement := Movement.responding, driverDeterminedImprovesResponse := true} == true)

-- urgent responding (P04 P05): urgent calls qualify
#guard (tollExempt {isAuthorizedEmergencyVehicle := true, displaysExemptPlate := true, properlyMarkedWithWarningLights := true, displaysAgencyIdOrAmbulance := true, callKind := CallKind.urgent, movement := Movement.responding, driverDeterminedImprovesResponse := true} == true)

-- neither call, responding (P04 P05): personal/commuting/training/admin not urgent
#guard (tollExempt {isAuthorizedEmergencyVehicle := true, displaysExemptPlate := true, properlyMarkedWithWarningLights := true, displaysAgencyIdOrAmbulance := true, callKind := CallKind.neither, movement := Movement.responding, driverDeterminedImprovesResponse := true} == false)

-- emergency returning, not HOT (P04 P06): returning from emergency qualifies off HOT lanes
#guard (tollExempt {isAuthorizedEmergencyVehicle := true, displaysExemptPlate := true, properlyMarkedWithWarningLights := true, displaysAgencyIdOrAmbulance := true, callKind := CallKind.emergency, movement := Movement.returning, driverDeterminedImprovesResponse := true, onHotLane := false} == true)

-- emergency returning on HOT lane (P06): returning on HOT lane not exempt
#guard (tollExempt {isAuthorizedEmergencyVehicle := true, displaysExemptPlate := true, properlyMarkedWithWarningLights := true, displaysAgencyIdOrAmbulance := true, callKind := CallKind.emergency, movement := Movement.returning, driverDeterminedImprovesResponse := true, onHotLane := true} == false)

-- urgent returning on HOT lane (P06): returning on HOT lane not exempt
#guard (tollExempt {isAuthorizedEmergencyVehicle := true, displaysExemptPlate := true, properlyMarkedWithWarningLights := true, displaysAgencyIdOrAmbulance := true, callKind := CallKind.urgent, movement := Movement.returning, driverDeterminedImprovesResponse := true, onHotLane := true} == false)

-- urgent returning not HOT (P04): returning from urgent call qualifies
#guard (tollExempt {isAuthorizedEmergencyVehicle := true, displaysExemptPlate := true, properlyMarkedWithWarningLights := true, displaysAgencyIdOrAmbulance := true, callKind := CallKind.urgent, movement := Movement.returning, driverDeterminedImprovesResponse := true} == true)

-- emergency responding on HOT lane (P01 P06): HOT carve-out only for returning
#guard (tollExempt {isAuthorizedEmergencyVehicle := true, displaysExemptPlate := true, properlyMarkedWithWarningLights := true, displaysAgencyIdOrAmbulance := true, callKind := CallKind.emergency, movement := Movement.responding, driverDeterminedImprovesResponse := true, onHotLane := true} == true)

-- fire station coverage (P04): coverage assignment related to emergency response
#guard (tollExempt {isAuthorizedEmergencyVehicle := true, displaysExemptPlate := true, properlyMarkedWithWarningLights := true, displaysAgencyIdOrAmbulance := true, callKind := CallKind.emergency, movement := Movement.fireStationCoverage, driverDeterminedImprovesResponse := true} == true)

-- fire station coverage on HOT lane (P04 P06): engaging (not returning from) coverage; HOT carve-out does not apply
#guard (tollExempt {isAuthorizedEmergencyVehicle := true, displaysExemptPlate := true, properlyMarkedWithWarningLights := true, displaysAgencyIdOrAmbulance := true, callKind := CallKind.emergency, movement := Movement.fireStationCoverage, driverDeterminedImprovesResponse := true, onHotLane := true} == true)

-- no exempt plate (P02): exempt plate required
#guard (tollExempt {isAuthorizedEmergencyVehicle := true, displaysExemptPlate := false, properlyMarkedWithWarningLights := true, displaysAgencyIdOrAmbulance := true, callKind := CallKind.emergency, movement := Movement.responding, driverDeterminedImprovesResponse := true} == false)

-- not properly marked (P02): marking required
#guard (tollExempt {isAuthorizedEmergencyVehicle := true, displaysExemptPlate := true, properlyMarkedWithWarningLights := false, displaysAgencyIdOrAmbulance := true, callKind := CallKind.emergency, movement := Movement.responding, driverDeterminedImprovesResponse := true} == false)

-- no agency ID or Ambulance (P02 P03 P04): must display agency ID or Ambulance
#guard (tollExempt {isAuthorizedEmergencyVehicle := true, displaysExemptPlate := true, properlyMarkedWithWarningLights := true, displaysAgencyIdOrAmbulance := false, callKind := CallKind.emergency, movement := Movement.responding, driverDeterminedImprovesResponse := true} == false)

-- driver did not determine improvement (P07): driver determination required
#guard (tollExempt {isAuthorizedEmergencyVehicle := true, displaysExemptPlate := true, properlyMarkedWithWarningLights := true, displaysAgencyIdOrAmbulance := true, callKind := CallKind.emergency, movement := Movement.responding, driverDeterminedImprovesResponse := false} == false)

-- not authorized emergency vehicle (P01): only authorized emergency vehicles
#guard (tollExempt {isAuthorizedEmergencyVehicle := false, displaysExemptPlate := true, properlyMarkedWithWarningLights := true, displaysAgencyIdOrAmbulance := true, callKind := CallKind.emergency, movement := Movement.responding, driverDeterminedImprovesResponse := true} == false)

-- neither call, other movement (P04 P10): no qualifying use
#guard (tollExempt {isAuthorizedEmergencyVehicle := true, displaysExemptPlate := true, properlyMarkedWithWarningLights := true, displaysAgencyIdOrAmbulance := true, callKind := CallKind.neither, movement := Movement.other, driverDeterminedImprovesResponse := true} == false)

-- default case (P01 P10): nothing satisfied
#guard (tollExempt {} == false)

end CaliforniaLaw.VEH.S23301_5
