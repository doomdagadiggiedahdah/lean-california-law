/-!
# Vehicle Code § 22505

Status: **passed**

## The law

Stats. 1987, Ch. 455, Sec. 2. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** (a) The Department of Transportation with respect to highways under its jurisdiction may place signs or markings prohibiting or restricting the stopping, standing, or parking of vehicles, including, but not limited to, vehicles which are six feet or more in height (including any load thereon), in any of the following areas and under the following conditions:

**P02** (1) In areas where, in its opinion, stopping, standing, or parking is dangerous to those using the highway or where the stopping, standing, or parking of vehicles would unduly interfere with the free movement of
traffic thereon.

**P03** (2) In areas within one-half mile of the boundary of any unit of the state park system which the Director of Conservation has determined are unusually high fire hazard areas, upon notification of the Department of Transportation of such determination by the Director of Conservation.

**P04** (3) In areas within one-half mile of the boundary of any unit of the state park system which the county health officer has determined are areas where a substantial public health hazard would result if camping were allowed, upon notification of the Department of Transportation of such determination by the county health officer.

**P05** (b) No person shall stop, park, or leave standing any vehicle in violation of the restrictions stated on the signs or markings.

**P06** (c) This section does not apply to any of the following:

**P07** (1) Public utility vehicles while performing a work operation.

**P08** (2) The driver of any vehicle which is disabled in such a manner and to such an extent that it is impossible to avoid stopping, parking, or leaving the disabled vehicle standing on the roadway.
-/

/-!
## Choices made where the text is open

- Must signs have been validly placed under (a) for (b) to apply? The text of (b) says only "in violation of the restrictions stated on the signs", so I did not require it.
- Does "(c) This section does not apply" also remove the Department's power to place signs for these vehicles? I applied the exemptions only to the driver's violation.
- "Public utility vehicles while performing a work operation" and "impossible to avoid" are taken as already settled in the header flags.
- Header: the vehicle-height ("six feet or more") examples in (a) are not a fact in the header; I treated them as non-limiting.
- Whether a driver violates (b) when signs are posted but the Department had no authority under (a) to place them (e.g. not a state highway, or no listed condition).
-/

/-!
## Points a checker marked as unclear or missing

- violates_restriction does not require that the signs were validly placeable under (a). (b) speaks only of 'restrictions stated on the signs or markings', so this is a fair reading.
-/

namespace CaliforniaLaw.VEH.S22505

/-- Facts about restrictions on stopping, standing or parking on a state highway (VEH 22505). -/
structure Case where
  /-- The highway is under the jurisdiction of the Department of Transportation (P01). -/
  stateHighway : Bool := false
  /-- In the Department's opinion, stopping/standing/parking there is dangerous to highway users (P02). -/
  dangerous : Bool := false
  /-- In the Department's opinion, it would unduly interfere with the free movement of traffic (P02). -/
  interferesWithTraffic : Bool := false
  /-- The area is within one-half mile of a state park system unit boundary (P03, P04). -/
  nearStatePark : Bool := false
  /-- The Director of Conservation determined the area is an unusually high fire hazard area and notified the Department (P03). -/
  fireHazardDetermined : Bool := false
  /-- The county health officer determined a substantial public health hazard would result if camping were allowed, and notified the Department (P04). -/
  healthHazardDetermined : Bool := false
  /-- The Department has placed signs or markings restricting the stopping, standing or parking that apply to this vehicle (P01, P05). -/
  signsPlaced : Bool := false
  /-- The vehicle is stopped, parked or left standing in the restricted area, in violation of the restriction on the signs (P05). -/
  vehicleInRestrictedArea : Bool := false
  /-- The vehicle is a public utility vehicle performing a work operation (P07). -/
  publicUtilityWorking : Bool := false
  /-- The vehicle is disabled so that it is impossible to avoid stopping, parking or leaving it standing on the roadway (P08). -/
  disabledUnavoidable : Bool := false
  deriving DecidableEq, Repr

/-- Whether the Department may place restricting signs or markings in this area (P01-P04). Does NOT cover a violation by a driver. -/
-- "(a) The Department of Transportation with respect to highways under its jurisdiction may place
-- signs or markings ... in any of the following areas": (1) dangerous OR unduly interferes;
-- (2) within one-half mile of a state park unit and determined high fire hazard; (3) within
-- one-half mile and determined substantial public health hazard. Any one area suffices.
def may_place_signs (c : Case) : Bool :=
  c.stateHighway
    && (c.dangerous || c.interferesWithTraffic
        || (c.nearStatePark && (c.fireHazardDetermined || c.healthHazardDetermined)))

/-- Whether the person violates subdivision (b) by stopping, parking or leaving the vehicle standing, taking into account the exemptions in (c) (P05-P08). -/
-- "(b) No person shall stop, park, or leave standing any vehicle in violation of the restrictions
-- stated on the signs or markings." "(c) This section does not apply to ... (1) Public utility
-- vehicles while performing a work operation. (2) The driver of any vehicle which is disabled ...
-- impossible to avoid stopping". Either exemption removes the violation.
-- Reading: the violation does not separately require that the signs were validly placeable
-- (see the open points above).
def violates_restriction (c : Case) : Bool :=
  c.signsPlaced && c.vehicleInRestrictedArea
    && !c.publicUtilityWorking && !c.disabledUnavoidable

#guard may_place_signs { stateHighway := true, dangerous := true } == true
#guard may_place_signs { stateHighway := true, interferesWithTraffic := true } == true
#guard may_place_signs { stateHighway := true } == false
#guard may_place_signs { stateHighway := false, dangerous := true } == false
#guard may_place_signs { stateHighway := true, nearStatePark := true, fireHazardDetermined := true } == true
#guard may_place_signs { stateHighway := true, nearStatePark := true, healthHazardDetermined := true } == true
#guard may_place_signs { stateHighway := true, nearStatePark := true } == false
#guard may_place_signs { stateHighway := true, nearStatePark := false, fireHazardDetermined := true } == false
#guard violates_restriction { signsPlaced := true, vehicleInRestrictedArea := true } == true
#guard violates_restriction { signsPlaced := false, vehicleInRestrictedArea := true } == false
#guard violates_restriction { signsPlaced := true, vehicleInRestrictedArea := false } == false
#guard violates_restriction { signsPlaced := true, vehicleInRestrictedArea := true, publicUtilityWorking := true } == false
#guard violates_restriction { signsPlaced := true, vehicleInRestrictedArea := true, disabledUnavoidable := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- dangerous on state highway (P01 P02): area dangerous in the Department's opinion
#guard (may_place_signs {stateHighway := true, dangerous := true} == true)

-- interferes with traffic (P01 P02): unduly interferes with traffic
#guard (may_place_signs {stateHighway := true, interferesWithTraffic := true} == true)

-- fire hazard near park (P03): P03
#guard (may_place_signs {stateHighway := true, nearStatePark := true, fireHazardDetermined := true} == true)

-- health hazard near park (P04): P04
#guard (may_place_signs {stateHighway := true, nearStatePark := true, healthHazardDetermined := true} == true)

-- fire hazard not near park (P03): must be within one-half mile
#guard (may_place_signs {stateHighway := true, nearStatePark := false, fireHazardDetermined := true} == false)

-- health hazard not near park (P04): must be within one-half mile
#guard (may_place_signs {stateHighway := true, nearStatePark := false, healthHazardDetermined := true} == false)

-- near park, no determination (P03 P04): needs a determination
#guard (may_place_signs {stateHighway := true, nearStatePark := true} == false)

-- not state highway (P01): only highways under its jurisdiction
#guard (may_place_signs {stateHighway := false, dangerous := true, interferesWithTraffic := true} == false)

-- no condition (P01): none of the listed conditions
#guard (may_place_signs {stateHighway := true} == false)

-- violation (P05): stopped in violation of signs
#guard (violates_restriction {stateHighway := true, dangerous := true, signsPlaced := true, vehicleInRestrictedArea := true} == true)

-- no signs (P05): no restriction stated on signs
#guard (violates_restriction {stateHighway := true, dangerous := true, signsPlaced := false, vehicleInRestrictedArea := true} == false)

-- not in restricted area (P05): not stopped in violation
#guard (violates_restriction {stateHighway := true, dangerous := true, signsPlaced := true, vehicleInRestrictedArea := false} == false)

-- public utility working (P06 P07): section does not apply
#guard (violates_restriction {stateHighway := true, dangerous := true, signsPlaced := true, vehicleInRestrictedArea := true, publicUtilityWorking := true} == false)

-- disabled vehicle (P06 P08): section does not apply
#guard (violates_restriction {stateHighway := true, dangerous := true, signsPlaced := true, vehicleInRestrictedArea := true, disabledUnavoidable := true} == false)

-- both exemptions (P07 P08): exempt
#guard (violates_restriction {stateHighway := true, dangerous := true, signsPlaced := true, vehicleInRestrictedArea := true, publicUtilityWorking := true, disabledUnavoidable := true} == false)

-- violation near park fire area (P03 P05): valid sign, vehicle in violation
#guard (violates_restriction {stateHighway := true, nearStatePark := true, fireHazardDetermined := true, signsPlaced := true, vehicleInRestrictedArea := true} == true)

end CaliforniaLaw.VEH.S22505
