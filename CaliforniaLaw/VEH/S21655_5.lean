/-!
# Vehicle Code § 21655.5

Status: **passed**

## The law

Stats. 2017, Ch. 392, Sec. 2 (SB 406, 2017-18 session). In force from 2018-01-01.

**P01** (a) The Department of Transportation and local authorities, with respect to highways under their respective jurisdictions, may authorize or permit exclusive or preferential use of highway lanes for high-occupancy vehicles.

**P02** Prior to establishing the lanes, competent engineering estimates shall be made of the effect of the lanes on safety, congestion, and highway capacity.

**P03** (b) The Department of Transportation and local authorities, with respect to highways under their respective jurisdictions, shall place and maintain, or cause to be placed and maintained, signs and other official traffic control devices to designate the exclusive or preferential lanes, to
advise motorists of the applicable vehicle occupancy levels, and, except where ramp metering and bypass lanes are regulated with the activation of traffic signals, to advise motorists of the hours of high-occupancy vehicle usage.

**P04** A person shall not drive a vehicle upon those lanes except in conformity with the instructions imparted by the official traffic control devices.

**P05** A motorcycle, a mass transit vehicle, a blood transport vehicle that is clearly and identifiably marked as such on all sides of the vehicle, or a paratransit vehicle that is clearly and identifiably marked on all sides of the vehicle with the name of the paratransit provider may be operated upon those exclusive or preferential use lanes unless specifically prohibited by a traffic control device.

**P06** (c) When responding to an existing emergency or breakdown in which a mass transit vehicle is blocking an exclusive or preferential use lane, a clearly marked mass transit vehicle, mass transit supervisor’s vehicle, or mass transit maintenance vehicle that is responding to the emergency or breakdown may be operated in the segment of the exclusive or preferential use lane being blocked by the mass transit vehicle, regardless of the number of persons in the vehicle responding to the emergency or breakdown, if both vehicles are owned or operated by the same agency, and that agency provides public mass transit services.

**P07** (d) For purposes of this section, the following definitions apply:

**P08** (1) “Blood transport vehicle” means a vehicle
owned and operated by the American Red Cross or a blood bank that is transporting blood between collection points and hospitals or storage centers.

**P09** (2) “Mass transit vehicle” means a transit bus regularly used to transport paying passengers in mass transit service.

**P10** (3) “Paratransit vehicle” as defined in Section 462.

**P11** (e) It is the intent of the Legislature, in amending this section, to stimulate and encourage the development of ways and means of relieving traffic congestion on California highways and, at the same time, to encourage individual citizens to pool their vehicular resources and thereby conserve fuel and lessen emission of air pollutants.

**P12** (f) The provisions of this section regarding mass transit vehicles and paratransit vehicles shall only apply if the Director of Transportation determines that the application will not subject the state to a reduction in the amount of federal aid for highways.

**P13** (g) The authority for a blood transport vehicle to use exclusive or preferential lanes in accordance with subdivision (b) shall only be operative under either of the following circumstances:

**P14** (1) The Director of Transportation determines that the use of those lanes by those vehicles will not cause a reduction of federal aid
funds for highways or otherwise be inconsistent with federal law or regulations, or with any agreement between the state and a federal agency or department, and the director posts that determination on the Department of Transportation’s Internet Web site.

**P15** (2) The Federal Highway Administration of the United States Department of Transportation, upon the request of the director, makes that determination and the director posts the determination on the Department of Transportation’s Internet Web site.
-/

/-!
## Choices made where the text is open

- Does the federal-aid condition in (f) also apply to the mass transit responder exception in (c)? I assumed yes.
- Does a device prohibition on a motorcycle, bus, blood or paratransit vehicle also override ordinary occupancy conformity? I assumed yes. It is not applied to the (c) responder.
- When the restriction is not in effect, I treat every vehicle as free to use the lane.
- Paratransit is defined by reference to Section 462, which is outside this section; I rely on the header kind.
- Header gap: no field says whether the motorcycle/vehicle markings requirements are met; the kind is assumed to include them.
- Mass transit responder (P06) when the Director has not made the P12 federal-aid determination: unclear whether P06 is one of the "provisions regarding mass transit vehicles" limited by P12.
- Mass transit responder when a traffic control device specifically prohibits it: P06 does not repeat P05's "unless specifically prohibited" proviso.
- A motorcycle, blood transport or paratransit vehicle that meets the occupancy level but is specifically prohibited by a device: whether the occupancy rule still lets it in.
- Whether the device-prohibition flag has any effect for ordinary vehicles.
-/

/-!
## Points a checker marked as unclear or missing

- The code applies the P12 federal-aid condition to the P06 emergency responder. P12 covers 'provisions regarding mass transit vehicles', and P06 concerns a blocking mass transit vehicle. That is a fair reading, though a supervisor's or maintenance vehicle is arguably not itself a 'mass transit vehicle'.
- A device that specifically prohibits a listed kind also defeats ordinary occupancy compliance for that kind. This is consistent with P04 (drive only in conformity with the devices).
- The VehicleKind constructors fold in the definitional and marking conditions: marked on all sides, Red Cross/blood bank owned AND operated, currently transporting blood, regularly used for paying passengers. So no case can test whether these are each required.
-/

namespace CaliforniaLaw.VEH.S21655_5

/-- Kind of vehicle wanting to use an exclusive or preferential (high-occupancy) lane (P05, P06, P08-P10). -/
inductive VehicleKind where
  /-- Any vehicle not listed below. -/
  | ordinary
  /-- A motorcycle (P05). -/
  | motorcycle
  /-- A transit bus regularly used to transport paying passengers in mass transit service (P09). -/
  | massTransit
  /-- A vehicle owned and operated by the American Red Cross or a blood bank, transporting blood between collection points and hospitals or storage centers, clearly and identifiably marked on all sides (P05, P08). -/
  | bloodTransport
  /-- A paratransit vehicle as defined in Section 462, clearly and identifiably marked on all sides with the provider's name (P05, P10). -/
  | paratransit
  /-- A clearly marked mass transit vehicle, mass transit supervisor's vehicle, or mass transit maintenance vehicle responding to an emergency or breakdown (P06). -/
  | massTransitResponder
  deriving DecidableEq, Repr

structure Case where
  /-- Kind of vehicle (see VehicleKind). -/
  kind : VehicleKind := VehicleKind.ordinary
  /-- Number of persons in the vehicle, including the driver (P06). -/
  occupants : Nat := 1
  /-- Minimum number of occupants required by the official traffic control devices for the lane (P03). -/
  requiredOccupants : Nat := 2
  /-- True if the lane's high-occupancy restriction is in effect at the time (hours shown by the traffic control devices) (P03). -/
  restrictionInEffect : Bool := true
  /-- True if the traffic control devices specifically prohibit this kind of vehicle (motorcycle, mass transit, blood transport or paratransit) from the lane (P05). -/
  deviceSpecificallyProhibitsKind : Bool := false
  /-- True if the Director of Transportation has determined that applying the mass transit and paratransit provisions will not reduce federal aid for highways (P12). -/
  directorFederalAidOkForTransit : Bool := false
  /-- True if the blood transport vehicle authority is operative: the Director determined no reduction of federal aid or inconsistency with federal law and posted it on the Department's website, or the Federal Highway Administration so determined on the director's request and the director posted it (P13-P15). -/
  bloodTransportOperative : Bool := false
  /-- For a massTransitResponder: true if it is responding to an existing emergency or breakdown in which a mass transit vehicle is blocking the lane (P06). -/
  respondingToBlockage : Bool := false
  /-- For a massTransitResponder: true if both it and the blocking mass transit vehicle are owned or operated by the same agency and that agency provides public mass transit services (P06). -/
  sameAgencyProvidesTransit : Bool := false
  /-- For a massTransitResponder: true if it is operating in the segment of the lane being blocked by the mass transit vehicle (P06). -/
  inBlockedSegment : Bool := false
  deriving DecidableEq, Repr

-- "A person shall not drive a vehicle upon those lanes except in conformity with the
-- instructions imparted by the official traffic control devices."
-- Conforming = restriction not in effect, or enough occupants.
def conformsToOccupancy (c : Case) : Bool :=
  !c.restrictionInEffect || decide (c.requiredOccupants ≤ c.occupants)

-- "A motorcycle, a mass transit vehicle, a blood transport vehicle ... or a paratransit vehicle
-- ... may be operated upon those ... lanes unless specifically prohibited by a traffic control
-- device." (b); "(f) The provisions ... regarding mass transit vehicles and paratransit
-- vehicles shall only apply if the Director ... determines ..."; "(g) The authority for a blood
-- transport vehicle ... shall only be operative under either of the following circumstances".
-- (c): responder "regardless of the number of persons", if same agency and agency provides
-- public mass transit. I apply (f) to the responder too (it is a mass transit vehicle).
-- The device prohibition is not applied to the responder, as (c) does not mention it.
def exceptionApplies (c : Case) : Bool :=
  match c.kind with
  | VehicleKind.ordinary => false
  | VehicleKind.motorcycle => !c.deviceSpecificallyProhibitsKind
  | VehicleKind.massTransit => c.directorFederalAidOkForTransit && !c.deviceSpecificallyProhibitsKind
  | VehicleKind.paratransit => c.directorFederalAidOkForTransit && !c.deviceSpecificallyProhibitsKind
  | VehicleKind.bloodTransport => c.bloodTransportOperative && !c.deviceSpecificallyProhibitsKind
  | VehicleKind.massTransitResponder =>
      c.directorFederalAidOkForTransit && c.respondingToBlockage &&
        c.sameAgencyProvidesTransit && c.inBlockedSegment

/-- True if the vehicle may lawfully be driven in the exclusive or preferential lane under this section (P04-P06, P12-P15): conforms to occupancy rule when in effect, or qualifies under an exception. Does not cover who may establish lanes, signs, or any other traffic law. -/
-- A device that specifically prohibits one of the four listed kinds is treated as an
-- instruction that also defeats occupancy conformity for that kind.
def mayUseLane (c : Case) : Bool :=
  let listedKind :=
    c.kind == VehicleKind.motorcycle || c.kind == VehicleKind.massTransit ||
    c.kind == VehicleKind.bloodTransport || c.kind == VehicleKind.paratransit
  if listedKind && c.deviceSpecificallyProhibitsKind then false
  else conformsToOccupancy c || exceptionApplies c

#guard mayUseLane {} = false
#guard mayUseLane { occupants := 2 } = true
#guard mayUseLane { occupants := 1, requiredOccupants := 1 } = true
#guard mayUseLane { restrictionInEffect := false } = true
#guard mayUseLane { kind := VehicleKind.motorcycle } = true
#guard mayUseLane { kind := VehicleKind.motorcycle, deviceSpecificallyProhibitsKind := true } = false
#guard mayUseLane { kind := VehicleKind.massTransit } = false
#guard mayUseLane { kind := VehicleKind.massTransit, directorFederalAidOkForTransit := true } = true
#guard mayUseLane { kind := VehicleKind.paratransit, directorFederalAidOkForTransit := true, deviceSpecificallyProhibitsKind := true } = false
#guard mayUseLane { kind := VehicleKind.bloodTransport } = false
#guard mayUseLane { kind := VehicleKind.bloodTransport, bloodTransportOperative := true } = true
#guard mayUseLane { kind := VehicleKind.massTransitResponder, directorFederalAidOkForTransit := true, respondingToBlockage := true, sameAgencyProvidesTransit := true, inBlockedSegment := true } = true
#guard mayUseLane { kind := VehicleKind.massTransitResponder, directorFederalAidOkForTransit := true, respondingToBlockage := true, sameAgencyProvidesTransit := false, inBlockedSegment := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary car, 1 of 2 required (P04): below the occupancy level while restriction in effect
#guard (mayUseLane {kind := VehicleKind.ordinary, occupants := 1, requiredOccupants := 2} == false)

-- ordinary car, exactly 2 of 2 (P04): meets the occupancy level
#guard (mayUseLane {kind := VehicleKind.ordinary, occupants := 2, requiredOccupants := 2} == true)

-- ordinary car, 3 of 3 (P04): meets the occupancy level
#guard (mayUseLane {kind := VehicleKind.ordinary, occupants := 3, requiredOccupants := 3} == true)

-- ordinary car, 2 of 3 (P04): one under the occupancy level
#guard (mayUseLane {kind := VehicleKind.ordinary, occupants := 2, requiredOccupants := 3} == false)

-- ordinary car alone, restriction not in effect (P03 P04): outside the hours of high-occupancy usage
#guard (mayUseLane {kind := VehicleKind.ordinary, occupants := 1, requiredOccupants := 2, restrictionInEffect := false} == true)

-- motorcycle, one rider (P05): motorcycles may use the lanes
#guard (mayUseLane {kind := VehicleKind.motorcycle, occupants := 1, requiredOccupants := 2} == true)

-- motorcycle, specifically prohibited (P05): unless specifically prohibited by a traffic control device
#guard (mayUseLane {kind := VehicleKind.motorcycle, occupants := 1, requiredOccupants := 2, deviceSpecificallyProhibitsKind := true} == false)

-- motorcycle, restriction not in effect (P04 P05): allowed anyway
#guard (mayUseLane {kind := VehicleKind.motorcycle, occupants := 1, requiredOccupants := 2, restrictionInEffect := false} == true)

-- mass transit bus, driver only, director ok (P05 P12): mass transit exception operative
#guard (mayUseLane {kind := VehicleKind.massTransit, occupants := 1, requiredOccupants := 2, directorFederalAidOkForTransit := true} == true)

-- mass transit bus, driver only, no director determination (P05 P12): mass transit provisions apply only with director determination
#guard (mayUseLane {kind := VehicleKind.massTransit, occupants := 1, requiredOccupants := 2, directorFederalAidOkForTransit := false} == false)

-- mass transit bus, director ok but specifically prohibited (P05): specifically prohibited by device
#guard (mayUseLane {kind := VehicleKind.massTransit, occupants := 1, requiredOccupants := 2, directorFederalAidOkForTransit := true, deviceSpecificallyProhibitsKind := true} == false)

-- mass transit bus full of passengers, no director determination (P04): conforms to the occupancy level anyway
#guard (mayUseLane {kind := VehicleKind.massTransit, occupants := 20, requiredOccupants := 2, directorFederalAidOkForTransit := false} == true)

-- paratransit, driver only, director ok (P05 P12): paratransit exception operative
#guard (mayUseLane {kind := VehicleKind.paratransit, occupants := 1, requiredOccupants := 2, directorFederalAidOkForTransit := true} == true)

-- paratransit, driver only, no director determination (P05 P12): paratransit provisions apply only with director determination
#guard (mayUseLane {kind := VehicleKind.paratransit, occupants := 1, requiredOccupants := 2, directorFederalAidOkForTransit := false} == false)

-- blood transport, operative (P05 P13 P14): blood transport authority operative
#guard (mayUseLane {kind := VehicleKind.bloodTransport, occupants := 1, requiredOccupants := 2, bloodTransportOperative := true} == true)

-- blood transport, not operative (P05 P13): authority only operative under P14 or P15
#guard (mayUseLane {kind := VehicleKind.bloodTransport, occupants := 1, requiredOccupants := 2, bloodTransportOperative := false} == false)

-- blood transport, not operative though transit determination made (P12 P13): transit determination does not cover blood transport
#guard (mayUseLane {kind := VehicleKind.bloodTransport, occupants := 1, requiredOccupants := 2, bloodTransportOperative := false, directorFederalAidOkForTransit := true} == false)

-- blood transport, operative but prohibited (P05): specifically prohibited by device
#guard (mayUseLane {kind := VehicleKind.bloodTransport, occupants := 1, requiredOccupants := 2, bloodTransportOperative := true, deviceSpecificallyProhibitsKind := true} == false)

-- responder, all P06 conditions, alone (P06): regardless of number of persons
#guard (mayUseLane {kind := VehicleKind.massTransitResponder, occupants := 1, requiredOccupants := 2, respondingToBlockage := true, sameAgencyProvidesTransit := true, inBlockedSegment := true, directorFederalAidOkForTransit := true} == true)

-- responder outside blocked segment, alone (P06): only in the blocked segment
#guard (mayUseLane {kind := VehicleKind.massTransitResponder, occupants := 1, requiredOccupants := 2, respondingToBlockage := true, sameAgencyProvidesTransit := true, inBlockedSegment := false, directorFederalAidOkForTransit := true} == false)

-- responder from different agency, alone (P06): both vehicles must belong to same transit agency
#guard (mayUseLane {kind := VehicleKind.massTransitResponder, occupants := 1, requiredOccupants := 2, respondingToBlockage := true, sameAgencyProvidesTransit := false, inBlockedSegment := true, directorFederalAidOkForTransit := true} == false)

-- responder not responding to blockage, alone (P06): must be responding to emergency or breakdown blocking the lane
#guard (mayUseLane {kind := VehicleKind.massTransitResponder, occupants := 1, requiredOccupants := 2, respondingToBlockage := false, sameAgencyProvidesTransit := true, inBlockedSegment := true, directorFederalAidOkForTransit := true} == false)

end CaliforniaLaw.VEH.S21655_5
