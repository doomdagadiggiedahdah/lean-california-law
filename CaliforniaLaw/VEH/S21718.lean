/-!
# Vehicle Code § 21718

Status: **passed**

## The law

Stats. 1997, Ch. 945, Sec. 17 (AB 1561, 1997-98 session). In force from 1998-01-01.

**P01** (a) No person shall stop, park, or leave standing any vehicle upon a freeway which has full control of access and no crossings at grade except:

**P02** (1) When necessary to avoid injury or damage to persons or property.

**P03** (2) When required by law or in obedience to a peace officer or official traffic control device.

**P04** (3) When any person is actually engaged in maintenance or construction on freeway property or any employee of a public agency is actually engaged in the performance of official duties.

**P05** (4) When any vehicle is so disabled that it is impossible to avoid temporarily stopping and another vehicle has been summoned to render assistance to the disabled vehicle or driver of the disabled vehicle.

**P06** This paragraph applies when the vehicle summoned to render assistance is a vehicle owned by the donor of free emergency assistance that has been summoned by display upon or within a disabled vehicle of a placard or sign given to the driver of the disabled vehicle by the donor for the specific purpose of summoning assistance, other than towing service, from the donor.

**P07** (5) Where stopping, standing, or parking is specifically permitted.

**P08** However, buses may not stop on freeways unless sidewalks are provided with shoulders of sufficient width to permit stopping without interfering with the normal movement of traffic and without the possibility of crossing over fast lanes to reach the bus stop.

**P09** (6) Where necessary for any person to report a traffic accident or other situation or incident to a peace officer or any person specified in paragraph (3), either directly or by means of an emergency telephone or similar device.

**P10** (7) When necessary for the purpose of rapid removal of impediments to traffic by the owner or operator of a tow truck operating under an agreement with the Department of the California Highway Patrol.

**P11** (b) A conviction of a violation of this section is a conviction involving the safe operation of a motor vehicle upon the highway if a notice to appear for the violation was issued by a peace officer described in Section 830.1 or 830.2 of the Penal Code.
-/

/-!
## Choices made where the text is open

- P08: "buses may not stop on freeways unless sidewalks are provided with shoulders ..." follows paragraph (5). I applied it only to paragraph (5) (a bus stopping where permitted needs the sidewalk shoulder). It could instead be read as limiting a bus under every exception (for example a disabled bus under (4)). Please decide.
- P06: the donor placard/sign summoning is folded into the single header fact assistanceVehicleSummoned.
- P09: the header says the person reported to a peace officer "or a person in P04"; taken as the single fact necessaryToReportIncident.
- P11: a conviction counts only if the conviction fact and the officer-notice fact are both true; no check that the conviction is of this section beyond convictedOfViolation.
- Whether the bus restriction in P08 limits only exception (5) or bars bus stops generally, e.g. a bus stopping to avoid injury without sufficient sidewalk shoulders.
- P06 ("This paragraph applies when the vehicle summoned ... is a vehicle owned by the donor") may restrict exception (4) to donor vehicles only; the header merges both into one field.
- conviction_is_safe_operation when there is no conviction at all.
-/

/-!
## Points a checker marked as unclear or missing

- The code applies P08's bus restriction ('buses may not stop on freeways unless sidewalks are provided with shoulders ...') only inside paragraph (5). A broader reading would also limit buses stopping under other exceptions. Since the sentence sits within paragraph (5), the code's reading is fair.
- 'full control of access and no crossings at grade' is one Bool, and the P06 donor-placard details are folded into assistanceVehicleSummoned. The facts cannot express the parts separately.
-/

namespace CaliforniaLaw.VEH.S21718

/-- Facts about stopping, parking, or standing on a freeway (VEH 21718). -/
structure Case where
  /-- The road is a freeway with full control of access and no crossings at grade (P01). -/
  isFullControlFreeway : Bool := false
  /-- The person stopped, parked, or left a vehicle standing on it (P01). -/
  stoppedParkedOrStanding : Bool := false
  /-- It was necessary to avoid injury or damage to persons or property (P02). -/
  necessaryToAvoidInjuryOrDamage : Bool := false
  /-- Stopping was required by law or in obedience to a peace officer or official traffic control device (P03). -/
  requiredByLawOrOfficerOrSign : Bool := false
  /-- The person was actually engaged in maintenance or construction on freeway property, or was a public agency employee actually performing official duties (P04). -/
  maintenanceOrPublicEmployeeDuty : Bool := false
  /-- The vehicle was so disabled that temporarily stopping was impossible to avoid (P05). -/
  vehicleDisabledImpossibleToAvoidStop : Bool := false
  /-- Another vehicle had been summoned to help the disabled vehicle or its driver (including by a donor's placard or sign as in P06) (P05-P06). -/
  assistanceVehicleSummoned : Bool := false
  /-- Stopping, standing, or parking was specifically permitted at the place (P07). -/
  specificallyPermitted : Bool := false
  /-- The vehicle is a bus (P08). -/
  vehicleIsBus : Bool := false
  /-- Sidewalks are provided with shoulders wide enough to stop without interfering with normal traffic and without the possibility of crossing over fast lanes to reach the stop (P08). -/
  busStopHasSufficientSidewalkShoulder : Bool := false
  /-- Stopping was necessary to report a traffic accident or other situation to a peace officer or a person in P04, directly or by emergency phone or similar device (P09). -/
  necessaryToReportIncident : Bool := false
  /-- The owner or operator of a tow truck operating under an agreement with the California Highway Patrol stopped for the purpose of rapid removal of impediments to traffic (P10). -/
  towTruckRapidRemovalUnderCHPAgreement : Bool := false
  /-- The person was convicted of violating this section (P11). -/
  convictedOfViolation : Bool := false
  /-- A notice to appear for the violation was issued by a peace officer described in Penal Code 830.1 or 830.2 (P11). -/
  noticeIssuedBy830_1Or830_2Officer : Bool := false
  deriving DecidableEq, Repr

/- Helper: some exception in (a)(1)-(7) applies.
   (1) "When necessary to avoid injury or damage to persons or property."
   (2) "When required by law or in obedience to a peace officer or official traffic control device."
   (3) "When any person is actually engaged in maintenance or construction on freeway property or any employee of a public agency is actually engaged in the performance of official duties."
   (4) "When any vehicle is so disabled that it is impossible to avoid temporarily stopping and another vehicle has been summoned" (both needed)
   (5) "Where stopping, standing, or parking is specifically permitted. However, buses may not stop on freeways unless sidewalks are provided with shoulders of sufficient width ..."
       Reading: the bus limit narrows paragraph (5) only (it sits inside that paragraph).
   (6) "Where necessary for any person to report a traffic accident or other situation ..."
   (7) "When necessary for the purpose of rapid removal of impediments to traffic by the owner or operator of a tow truck operating under an agreement with the Department of the California Highway Patrol." -/
def exceptionApplies (c : Case) : Bool :=
  c.necessaryToAvoidInjuryOrDamage
    || c.requiredByLawOrOfficerOrSign
    || c.maintenanceOrPublicEmployeeDuty
    || (c.vehicleDisabledImpossibleToAvoidStop && c.assistanceVehicleSummoned)
    || (c.specificallyPermitted && (!c.vehicleIsBus || c.busStopHasSufficientSidewalkShoulder))
    || c.necessaryToReportIncident
    || c.towTruckRapidRemovalUnderCHPAgreement

/-- 1 if stopping, parking, or standing on the freeway violates this section (no exception applies), else 0 (P01-P10).
Does NOT cover penalties. -/
/- "(a) No person shall stop, park, or leave standing any vehicle upon a freeway which has full control of access and no crossings at grade except: ..." -/
def violates_section (c : Case) : Nat :=
  if c.isFullControlFreeway && c.stoppedParkedOrStanding && !exceptionApplies c then 1 else 0

/-- 1 if a conviction under this section counts as a conviction involving the safe operation of a motor vehicle upon the highway, else 0 (P11). -/
/- "(b) A conviction of a violation of this section is a conviction involving the safe operation of a motor vehicle upon the highway if a notice to appear for the violation was issued by a peace officer described in Section 830.1 or 830.2 of the Penal Code." -/
def conviction_is_safe_operation (c : Case) : Nat :=
  if c.convictedOfViolation && c.noticeIssuedBy830_1Or830_2Officer then 1 else 0

def stopped : Case := { isFullControlFreeway := true, stoppedParkedOrStanding := true }

#guard violates_section stopped = 1
#guard violates_section ({} : Case) = 0
#guard violates_section { stopped with isFullControlFreeway := false } = 0
#guard violates_section { stopped with stoppedParkedOrStanding := false } = 0
#guard violates_section { stopped with necessaryToAvoidInjuryOrDamage := true } = 0
#guard violates_section { stopped with requiredByLawOrOfficerOrSign := true } = 0
#guard violates_section { stopped with maintenanceOrPublicEmployeeDuty := true } = 0
#guard violates_section { stopped with vehicleDisabledImpossibleToAvoidStop := true } = 1
#guard violates_section { stopped with assistanceVehicleSummoned := true } = 1
#guard violates_section { stopped with vehicleDisabledImpossibleToAvoidStop := true, assistanceVehicleSummoned := true } = 0
#guard violates_section { stopped with specificallyPermitted := true } = 0
#guard violates_section { stopped with specificallyPermitted := true, vehicleIsBus := true } = 1
#guard violates_section { stopped with specificallyPermitted := true, vehicleIsBus := true, busStopHasSufficientSidewalkShoulder := true } = 0
#guard violates_section { stopped with necessaryToReportIncident := true } = 0
#guard violates_section { stopped with towTruckRapidRemovalUnderCHPAgreement := true } = 0
#guard conviction_is_safe_operation ({} : Case) = 0
#guard conviction_is_safe_operation ({ convictedOfViolation := true } : Case) = 0
#guard conviction_is_safe_operation ({ noticeIssuedBy830_1Or830_2Officer := true } : Case) = 0
#guard conviction_is_safe_operation ({ convictedOfViolation := true, noticeIssuedBy830_1Or830_2Officer := true } : Case) = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain stop on freeway (P01): no exception
#guard (violates_section {isFullControlFreeway := true, stoppedParkedOrStanding := true} == 1)

-- not full control freeway (P01): only full-control freeways
#guard (violates_section {stoppedParkedOrStanding := true} == 0)

-- did not stop (P01): no stopping
#guard (violates_section {isFullControlFreeway := true} == 0)

-- avoid injury (P02): exception (1)
#guard (violates_section {isFullControlFreeway := true, stoppedParkedOrStanding := true, necessaryToAvoidInjuryOrDamage := true} == 0)

-- required by officer (P03): exception (2)
#guard (violates_section {isFullControlFreeway := true, stoppedParkedOrStanding := true, requiredByLawOrOfficerOrSign := true} == 0)

-- maintenance work (P04): exception (3)
#guard (violates_section {isFullControlFreeway := true, stoppedParkedOrStanding := true, maintenanceOrPublicEmployeeDuty := true} == 0)

-- disabled and help summoned (P05): exception (4), both parts
#guard (violates_section {isFullControlFreeway := true, stoppedParkedOrStanding := true, vehicleDisabledImpossibleToAvoidStop := true, assistanceVehicleSummoned := true} == 0)

-- disabled, no help summoned (P05): exception (4) needs summoned assistance
#guard (violates_section {isFullControlFreeway := true, stoppedParkedOrStanding := true, vehicleDisabledImpossibleToAvoidStop := true} == 1)

-- help summoned, not disabled (P05): exception (4) needs disabled vehicle
#guard (violates_section {isFullControlFreeway := true, stoppedParkedOrStanding := true, assistanceVehicleSummoned := true} == 1)

-- specifically permitted, not bus (P07): exception (5)
#guard (violates_section {isFullControlFreeway := true, stoppedParkedOrStanding := true, specificallyPermitted := true} == 0)

-- bus permitted, insufficient shoulder (P07 P08): buses may not stop unless sidewalks with shoulders
#guard (violates_section {isFullControlFreeway := true, stoppedParkedOrStanding := true, specificallyPermitted := true, vehicleIsBus := true} == 1)

-- bus permitted, sufficient shoulder (P07 P08): bus condition met
#guard (violates_section {isFullControlFreeway := true, stoppedParkedOrStanding := true, specificallyPermitted := true, vehicleIsBus := true, busStopHasSufficientSidewalkShoulder := true} == 0)

-- report incident (P09): exception (6)
#guard (violates_section {isFullControlFreeway := true, stoppedParkedOrStanding := true, necessaryToReportIncident := true} == 0)

-- tow truck CHP agreement (P10): exception (7)
#guard (violates_section {isFullControlFreeway := true, stoppedParkedOrStanding := true, towTruckRapidRemovalUnderCHPAgreement := true} == 0)

-- bus plain stop (P01): no exception
#guard (violates_section {isFullControlFreeway := true, stoppedParkedOrStanding := true, vehicleIsBus := true} == 1)

-- conviction with 830.1/830.2 notice (P11): notice by such officer
#guard (conviction_is_safe_operation {convictedOfViolation := true, noticeIssuedBy830_1Or830_2Officer := true} == 1)

-- conviction without such notice (P11): notice requirement not met
#guard (conviction_is_safe_operation {convictedOfViolation := true} == 0)

end CaliforniaLaw.VEH.S21718
