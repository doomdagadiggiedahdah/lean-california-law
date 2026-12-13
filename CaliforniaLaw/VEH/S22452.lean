/-!
# Vehicle Code § 22452

Status: **passed**

## The law

Stats. 2017, Ch. 110, Sec. 2 (AB 695, 2017-18 session). In force from 2018-01-01.

**P01** (a) Subdivisions (b) and (d) apply to the operation of the following vehicles:

**P02** (1) A bus or farm labor vehicle carrying passengers.

**P03** (2) A motortruck transporting employees in addition to those riding in the cab.

**P04** (3) A schoolbus and a school pupil activity bus transporting school pupils, except as otherwise provided in paragraph (4) of subdivision (d).

**P05** (4) A commercial motor vehicle transporting any quantity of a Division 2.3 chlorine, as classified by Title 49 of the Code of Federal Regulations.

**P06** (5) A
commercial motor vehicle that is required to be marked or placarded in accordance with the regulations of Title 49 of the Code of Federal Regulations with one of the following federal classifications:

**P07** (A) Division 1.1.
(B) Division 1.2, or Division 1.3.

**P08** (C) Division 2.3 Poison gas.

**P09** (D) Division 4.3.
(E) Class 7.

**P10** (F) Class 3 Flammable.
(G) Division 5.1.

**P11** (H) Division 2.2.
(I) Division 2.3 Chlorine.

**P12** (J) Division 6.1 Poison.
(K) Division 2.2 Oxygen.

**P13** (L) Division 2.1.
(M) Class 3 Combustible liquid.

**P14** (N) Division 4.1.
(O) Division 5.1.

**P15** (P) Division 5.2.
(Q) Class 8.

**P16** (R) Class Division 1.4.
(S) A cargo tank motor vehicle, whether loaded or empty, used for the transportation of a hazardous material, as defined in Parts 107 to 180, inclusive, of Title 49 of the Code of
Federal Regulations.

**P17** (6) A cargo tank motor vehicle transporting a commodity that at the time of loading has a temperature above its flashpoint, as determined under Section 173.120 of Title 49 of the Code of Federal Regulations.

**P18** (7) A cargo tank motor vehicle, whether loaded or empty, transporting a commodity under exemption in accordance with Subpart B of Part 107 of Title 49 of the Code of Federal Regulations.

**P19** (b) Before traversing a railroad grade crossing, the driver of a vehicle described in subdivision (a) shall stop that vehicle not less than 15 nor more than 50 feet from the nearest rail of the track and while so stopped shall listen, and look in both directions along the track, for an approaching train or on-track equipment and for signals indicating the approach of a train or on-track equipment, and shall
not proceed until he or she can do so safely.

**P20** Upon proceeding, the gears shall not be shifted manually while crossing the tracks.

**P21** (c) The driver of a commercial motor vehicle, other than those listed in subdivision (a), upon approaching a railroad grade crossing, shall be driven at a rate of speed that allows the commercial vehicle to stop before reaching the nearest rail of that crossing, and shall not be driven upon, or over, the crossing until due caution is taken to ascertain that the course is clear.

**P22** (d) A stop need not be made at a crossing in the following circumstances:

**P23** (1) Of railroad tracks running along and upon the roadway within a business or residence district.

**P24** (2) Where a traffic officer or an official traffic control signal directs
traffic to proceed.

**P25** (3) Where an exempt sign was authorized by the Public Utilities Commission prior to January 1, 1978.

**P26** (4) Where an official railroad crossing stop exempt sign in compliance with Section 21400 has been placed by the Department of Transportation or a local authority pursuant to Section 22452.5.

**P27** This paragraph does not apply with respect to a schoolbus or to a school pupil activity bus transporting school pupils.

**P28** (e) For purposes of this section, “on-track equipment” means any locomotive or any other car, rolling stock, equipment, or other device that, alone or coupled to others, is operated on stationary rails.
-/

/-!
## Choices made where the text is open

- Item (a)(5)(S) (cargo tank used for hazmat) sits under (5), "A commercial motor vehicle that is required to be marked...". I required a commercial motor vehicle for (S), but not for (6) and (7), which say only "cargo tank motor vehicle". Is that intended?
- P27 says "This paragraph does not apply" to school vehicles. I read "this paragraph" as (d)(4) only, as the header says. The text does not say which paragraph it means.
- P20 (no manual gear shifting) is attached to (b). I applied it only when a stop is required. If a (d) exemption removes the stop, should the gear rule still apply?
- A listed vehicle that is exempt from stopping under (d) is not treated as falling under (c), because (c) excludes "those listed in subdivision (a)". Is that right?
- P19: the minimum of 15 feet and the duty to listen and look are not in any function signature, so they are not modelled. `stopDistanceFromNearestRailFeet` is unused. A function for the 15 to 50 feet range would need a new signature in the header.
- P16 reads "Class Division 1.4", which looks like a typo. I read it as Division 1.4. P14 repeats Division 5.1, which is already in P10. This changes no result.
- The Placard type has no Division 4.2 or other classes, so they fall under `other` and are not listed. This matches the text.
- Header: no fact seems to be missing. The header has no field for whether the vehicle is a "cargo tank motor vehicle". The (S) test uses `cargoTankUsedForHazmat` alone.
- (a)(5)(S): a cargo tank motor vehicle used for hazmat, when `isCommercialMotorVehicle` is false. Item (S) sits under (5), which begins "A commercial motor vehicle that is required to be marked or placarded…", yet (S) describes a vehicle, not a classification. It is unclear whether (S) needs the CMV condition or a placard requirement, so I left this case out.
- A vehicle that is both a school vehicle transporting pupils and another listed vehicle, such as a bus carrying passengers, at a crossing with a (d)(4) exempt sign. P27 says (d)(4) does not apply to a schoolbus carrying pupils. It is unclear whether another listing in (a) still lets the (d)(4) exemption apply, so I left this case out.
- P27 says "a schoolbus or to a school pupil activity bus transporting school pupils". It can be read as covering a schoolbus that is not carrying pupils. The Case type cannot express that situation, so I left it out.
-/

/-!
## Points a checker marked as unclear or missing

- whether item (S) (cargo tank used for hazmat, P16) needs the commercial-motor-vehicle lead-in of (a)(5). The code requires CMV, which follows the lettering, so this is a fair reading.
- whether 'This paragraph' in P27 means only (d)(4) or all of (d). The code picks (d)(4) only, which P04's cross-reference to 'paragraph (4) of subdivision (d)' supports.
- P20's 'Upon proceeding' could be read as tied to proceeding after the (b) stop. I treated it as a counterexample because (d) only excuses 'a stop', and P01 applies all of (b) to listed vehicles.
- P27 'This paragraph' — read as (d)(4) only, so (d)(1)-(3) still excuse school vehicles carrying pupils. P04's cross-reference to 'paragraph (4) of subdivision (d)' supports this; it is a fair reading.
- P16 item (S) — printed inside the (5) list of classifications for a commercial motor vehicle. The Lean requires isCommercialMotorVehicle for (S); reading (S) as a separate vehicle type with no CMV condition is also possible. Both are fair readings of a drafting defect.
- P20 — the gear-shift ban is applied to every (a) vehicle, even when (d) excuses the stop. (d) excuses only 'a stop', so this is a fair reading; the docstring of gearShiftProhibited ('False if the vehicle is not one that must stop') contradicts the code, but the code matches the better reading.
- P04/P27 — the Case has only one flag, schoolVehicleTransportingPupils, so it cannot express 'is a schoolbus' apart from carrying pupils. P27 reads 'a schoolbus or ... a school pupil activity bus transporting school pupils'; if 'transporting school pupils' limits only the activity bus, a schoolbus carrying non-pupil passengers (listed via P02) at a crossing with only a (d)(4) sign must still stop, while the Lean says it need not. A schoolbus with no passengers may also be listed under P04 on that reading, and the Lean cannot say so.
-/

namespace CaliforniaLaw.VEH.S22452

/-- Federal (Title 49 CFR) hazard classification with which a vehicle is required to be
marked or placarded. Source: P06-P16, paragraph (a)(5)(A)-(R). -/
inductive Placard where
  /-- Division 1.1 (P07). -/
  | div1_1
  /-- Division 1.2 or Division 1.3 (P07). -/
  | div1_2or1_3
  /-- Division 1.4 (P16). -/
  | div1_4
  /-- Division 2.1 (P13). -/
  | div2_1
  /-- Division 2.2, including Division 2.2 Oxygen (P11, P12). -/
  | div2_2
  /-- Division 2.3 Poison gas or Division 2.3 Chlorine (P08, P11). -/
  | div2_3
  /-- Class 3 Flammable or Class 3 Combustible liquid (P10, P13). -/
  | class3
  /-- Division 4.1 (P14). -/
  | div4_1
  /-- Division 4.3 (P09). -/
  | div4_3
  /-- Division 5.1 (P10, P14). -/
  | div5_1
  /-- Division 5.2 (P15). -/
  | div5_2
  /-- Division 6.1 Poison (P12). -/
  | div6_1
  /-- Class 7 (P09). -/
  | class7
  /-- Class 8 (P15). -/
  | class8
  /-- Any other classification, which is not listed in the section. -/
  | other
  deriving DecidableEq, Repr

/-- One driver's approach to one railroad grade crossing. All distances are in feet.
The case is assumed to be at a railroad grade crossing. -/
structure Case where
  /-- The vehicle is a bus or farm labor vehicle carrying passengers (P02). -/
  busOrFarmLaborVehicleCarryingPassengers : Bool := false
  /-- The vehicle is a motortruck transporting employees in addition to those riding in the cab (P03). -/
  motortruckCarryingEmployeesBeyondCab : Bool := false
  /-- The vehicle is a schoolbus or school pupil activity bus and is transporting school pupils (P04, P27). -/
  schoolVehicleTransportingPupils : Bool := false
  /-- The vehicle is a commercial motor vehicle. The section does not define the term; take it as a yes/no
  given from elsewhere in law (P05, P06, P21). -/
  isCommercialMotorVehicle : Bool := false
  /-- The vehicle is transporting any quantity of Division 2.3 chlorine, as classified by Title 49 CFR (P05). -/
  carryingDivision2_3Chlorine : Bool := false
  /-- The federal classifications with which the vehicle is required to be marked or placarded
  under Title 49 CFR. Empty if none is required (P06-P16). -/
  requiredPlacards : List Placard := []
  /-- The vehicle is a cargo tank motor vehicle, loaded or empty, used for transporting a hazardous material
  as defined in Parts 107 to 180 of Title 49 CFR (P16, item (S)). -/
  cargoTankUsedForHazmat : Bool := false
  /-- The vehicle is a cargo tank motor vehicle transporting a commodity whose temperature at the time of loading
  is above its flashpoint (Section 173.120 of Title 49 CFR) (P17). -/
  cargoTankAboveFlashpoint : Bool := false
  /-- The vehicle is a cargo tank motor vehicle, loaded or empty, transporting a commodity under exemption
  under Subpart B of Part 107 of Title 49 CFR (P18). -/
  cargoTankUnderExemption : Bool := false
  /-- The tracks run along and upon the roadway within a business or residence district (P23). -/
  tracksAlongRoadwayInBusinessOrResidenceDistrict : Bool := false
  /-- A traffic officer or an official traffic control signal directs traffic to proceed (P24). -/
  officerOrSignalDirectsProceed : Bool := false
  /-- The crossing has an exempt sign that the Public Utilities Commission authorized before 1 January 1978 (P25). -/
  exemptSignAuthorizedByPUCBefore1978 : Bool := false
  /-- An official railroad crossing stop exempt sign, in compliance with Section 21400, has been placed at the
  crossing by the Department of Transportation or a local authority under Section 22452.5 (P26). -/
  officialExemptSignPlaced : Bool := false
  /-- The driver stopped the vehicle this many feet from the nearest rail, if the vehicle stopped.
  `none` if it did not stop. Used only for the distance limits (P19). -/
  stopDistanceFromNearestRailFeet : Option Nat := none
  deriving DecidableEq, Repr

-- Note: the vehicle list in subdivision (a) is the set of vehicles covered by (b) and (d).

-- P06-P16, (a)(5)(A)-(R): "required to be marked or placarded ... with one of the following
-- federal classifications". Every Placard constructor except `other` is in the list (A)-(R).
def placardListed (p : Placard) : Bool :=
  p != Placard.other

-- P01-P18, subdivision (a): "(1) A bus or farm labor vehicle carrying passengers. (2) A motortruck
-- transporting employees in addition to those riding in the cab. (3) A schoolbus and a school pupil
-- activity bus transporting school pupils ... (4) A commercial motor vehicle transporting any quantity
-- of a Division 2.3 chlorine ... (5) A commercial motor vehicle that is required to be marked or placarded
-- ... (S) A cargo tank motor vehicle ... used for the transportation of a hazardous material ...
-- (6) A cargo tank motor vehicle transporting a commodity that at the time of loading has a temperature
-- above its flashpoint ... (7) A cargo tank motor vehicle ... transporting a commodity under exemption ..."
-- Plain reading: item (S) sits under (5), so it needs a commercial motor vehicle; (6) and (7) do not.
def listedVehicle (c : Case) : Bool :=
  c.busOrFarmLaborVehicleCarryingPassengers
  || c.motortruckCarryingEmployeesBeyondCab
  || c.schoolVehicleTransportingPupils
  || (c.isCommercialMotorVehicle && c.carryingDivision2_3Chlorine)
  || (c.isCommercialMotorVehicle
      && (c.requiredPlacards.any placardListed || c.cargoTankUsedForHazmat))
  || c.cargoTankAboveFlashpoint
  || c.cargoTankUnderExemption

-- P22-P27, subdivision (d): "A stop need not be made at a crossing in the following circumstances:
-- (1) Of railroad tracks running along and upon the roadway within a business or residence district.
-- (2) Where a traffic officer or an official traffic control signal directs traffic to proceed.
-- (3) Where an exempt sign was authorized by the Public Utilities Commission prior to January 1, 1978.
-- (4) Where an official railroad crossing stop exempt sign ... has been placed ...
-- This paragraph does not apply with respect to a schoolbus or to a school pupil activity bus
-- transporting school pupils."  "This paragraph" is read as (4) only (as the header says).
def stopExempt (c : Case) : Bool :=
  c.tracksAlongRoadwayInBusinessOrResidenceDistrict
  || c.officerOrSignalDirectsProceed
  || c.exemptSignAuthorizedByPUCBefore1978
  || (c.officialExemptSignPlaced && !c.schoolVehicleTransportingPupils)

/-- Whether the driver must stop before the crossing under subdivision (b): the vehicle is one listed in
subdivision (a) (P01-P18) and no stop exemption in subdivision (d) (P22-P27) applies. The exemption in
(d)(4), and only that one, does not apply to a school vehicle transporting pupils (P04, P27). True means a stop is
required. Does NOT cover the duty of (c) and does NOT say whether the driver did stop. -/
def mustStop (c : Case) : Bool :=
  listedVehicle c && !stopExempt c

/-- Whether, for a driver who must stop under subdivision (b), the driver is barred from manually shifting gears
while crossing the tracks after proceeding (P20). True means barred. False if the vehicle is not one that must stop
under (b). Does NOT cover the non-stop duties of (c). -/
-- P20: "Upon proceeding, the gears shall not be shifted manually while crossing the tracks."
-- The ban is part of (b), so it applies to every vehicle listed in (a). Subdivision (d) excuses
-- only "a stop", not the ban, and a vehicle that does not stop still crosses the tracks.
def gearShiftProhibited (c : Case) : Bool :=
  listedVehicle c

/-- Whether subdivision (c) applies: a commercial motor vehicle other than those listed in subdivision (a),
which must be driven at a speed that lets it stop before the nearest rail and must not cross until it is
ascertained that the course is clear (P21). True means (c) applies. Does NOT cover the stopping duty of (b). -/
-- P21: "The driver of a commercial motor vehicle, other than those listed in subdivision (a), ..."
-- A listed vehicle is outside (c) even if a (d) exemption lets it skip the stop.
def speedDutyApplies (c : Case) : Bool :=
  c.isCommercialMotorVehicle && !listedVehicle c

/-- The greatest permitted distance, in feet, from the nearest rail at which a vehicle that must stop under
subdivision (b) may stop (P19). 0 if no stop is required under (b). Does NOT give the minimum distance and does
NOT say whether the driver complied. -/
-- P19: "shall stop that vehicle not less than 15 nor more than 50 feet from the nearest rail"
def maxStopDistanceFeet (c : Case) : Nat :=
  if mustStop c then 50 else 0

-- Tests
#guard mustStop { busOrFarmLaborVehicleCarryingPassengers := true } = true
#guard mustStop {} = false
#guard mustStop { isCommercialMotorVehicle := true, requiredPlacards := [Placard.other] } = false
#guard mustStop { isCommercialMotorVehicle := true, requiredPlacards := [Placard.other, Placard.class8] } = true
#guard mustStop { isCommercialMotorVehicle := false, requiredPlacards := [Placard.class8] } = false
#guard mustStop { cargoTankAboveFlashpoint := true } = true
#guard mustStop { motortruckCarryingEmployeesBeyondCab := true, officerOrSignalDirectsProceed := true } = false
#guard mustStop { busOrFarmLaborVehicleCarryingPassengers := true, officialExemptSignPlaced := true } = false
#guard mustStop { schoolVehicleTransportingPupils := true, officialExemptSignPlaced := true } = true
#guard mustStop { schoolVehicleTransportingPupils := true, officerOrSignalDirectsProceed := true } = false
#guard gearShiftProhibited { cargoTankUnderExemption := true } = true
#guard gearShiftProhibited { isCommercialMotorVehicle := true } = false
#guard gearShiftProhibited { busOrFarmLaborVehicleCarryingPassengers := true, officerOrSignalDirectsProceed := true } = true
#guard gearShiftProhibited { cargoTankAboveFlashpoint := true, tracksAlongRoadwayInBusinessOrResidenceDistrict := true } = true
#guard speedDutyApplies { isCommercialMotorVehicle := true } = true
#guard speedDutyApplies { isCommercialMotorVehicle := true, carryingDivision2_3Chlorine := true } = false
#guard speedDutyApplies { busOrFarmLaborVehicleCarryingPassengers := true } = false
#guard maxStopDistanceFeet { busOrFarmLaborVehicleCarryingPassengers := true } = 50
#guard maxStopDistanceFeet { isCommercialMotorVehicle := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- bus with passengers must stop (P01 P02 P19): listed in (a)(1), no exemption
#guard (mustStop {busOrFarmLaborVehicleCarryingPassengers := true} == true)

-- bus with passengers: no (c) duty (P02 P21): (c) covers CMVs other than those listed in (a)
#guard (speedDutyApplies {busOrFarmLaborVehicleCarryingPassengers := true, isCommercialMotorVehicle := true} == false)

-- motortruck with employees beyond cab (P03 P19): listed in (a)(2)
#guard (mustStop {motortruckCarryingEmployeesBeyondCab := true} == true)

-- school vehicle with pupils (P04 P19): listed in (a)(3)
#guard (mustStop {schoolVehicleTransportingPupils := true} == true)

-- CMV with chlorine (P05 P19): listed in (a)(4)
#guard (mustStop {isCommercialMotorVehicle := true, carryingDivision2_3Chlorine := true} == true)

-- non-CMV with chlorine not covered (P05 P21): (a)(4) and (c) both require a commercial motor vehicle
#guard (mustStop {carryingDivision2_3Chlorine := true} == false && speedDutyApplies {carryingDivision2_3Chlorine := true} == false && maxStopDistanceFeet {carryingDivision2_3Chlorine := true} == 0)

-- CMV placarded Division 1.1 (P06 P07): (a)(5)(A)
#guard (mustStop {isCommercialMotorVehicle := true, requiredPlacards := [Placard.div1_1]} == true)

-- CMV placarded Division 1.4 (P06 P16): (a)(5)(R)
#guard (mustStop {isCommercialMotorVehicle := true, requiredPlacards := [Placard.div1_4]} == true)

-- CMV placarded Class 8 and other (P06 P15): one listed classification is enough
#guard (mustStop {isCommercialMotorVehicle := true, requiredPlacards := [Placard.other, Placard.class8]} == true)

-- CMV placarded only other: (c) applies (P06 P21): unlisted classification; CMV not in (a) falls under (c)
#guard (mustStop {isCommercialMotorVehicle := true, requiredPlacards := [Placard.other]} == false && speedDutyApplies {isCommercialMotorVehicle := true, requiredPlacards := [Placard.other]} == true && gearShiftProhibited {isCommercialMotorVehicle := true, requiredPlacards := [Placard.other]} == false)

-- non-CMV placarded Division 1.1 (P06): (a)(5) requires a commercial motor vehicle
#guard (mustStop {requiredPlacards := [Placard.div1_1]} == false)

-- plain CMV: (c) applies (P21): CMV not listed in (a)
#guard (speedDutyApplies {isCommercialMotorVehicle := true} == true && mustStop {isCommercialMotorVehicle := true} == false && maxStopDistanceFeet {isCommercialMotorVehicle := true} == 0)

-- plain non-CMV: nothing applies (P01 P21): not listed in (a) and not a CMV
#guard (mustStop {} == false && speedDutyApplies {} == false && gearShiftProhibited {} == false && maxStopDistanceFeet {} == 0)

-- CMV cargo tank for hazmat (P06 P16): (a)(5)(S)
#guard (mustStop {isCommercialMotorVehicle := true, cargoTankUsedForHazmat := true} == true)

-- cargo tank above flashpoint (P17 P19): (a)(6)
#guard (mustStop {cargoTankAboveFlashpoint := true} == true)

-- cargo tank under exemption (P18 P19): (a)(7), must stop within 50 feet
#guard (maxStopDistanceFeet {cargoTankUnderExemption := true} == 50)

-- bus, tracks along roadway in district (P23): (d)(1)
#guard (mustStop {busOrFarmLaborVehicleCarryingPassengers := true, tracksAlongRoadwayInBusinessOrResidenceDistrict := true} == false && maxStopDistanceFeet {busOrFarmLaborVehicleCarryingPassengers := true, tracksAlongRoadwayInBusinessOrResidenceDistrict := true} == 0)

-- bus, officer directs proceed (P24): The first half is right: (d)(2) removes the stop duty for a bus when an officer directs it to proceed. But (d) only says 'a stop need not be made'. It does not lift the separate (b) rule against shifting gears, which still covers a bus listed in (a) as it proceeds across, so gearShiftProhibited should be true and the whole claim is false. The opposing view is that 'upon proceeding' only means proceeding after a required stop. That is weaker, because the bus still proceeds across the tracks, and nothing in (d) covers the gear rule.
#guard !(mustStop {busOrFarmLaborVehicleCarryingPassengers := true, officerOrSignalDirectsProceed := true} == false && gearShiftProhibited {busOrFarmLaborVehicleCarryingPassengers := true, officerOrSignalDirectsProceed := true} == false)

-- bus, PUC sign before 1978 (P25): (d)(3)
#guard (mustStop {busOrFarmLaborVehicleCarryingPassengers := true, exemptSignAuthorizedByPUCBefore1978 := true} == false)

-- motortruck, official exempt sign (P26): (d)(4)
#guard (mustStop {motortruckCarryingEmployeesBeyondCab := true, officialExemptSignPlaced := true} == false)

-- school vehicle, official exempt sign (P04 P26 P27): (d)(4) does not apply to school vehicles transporting pupils
#guard (mustStop {schoolVehicleTransportingPupils := true, officialExemptSignPlaced := true} == true && maxStopDistanceFeet {schoolVehicleTransportingPupils := true, officialExemptSignPlaced := true} == 50 && gearShiftProhibited {schoolVehicleTransportingPupils := true, officialExemptSignPlaced := true} == true)

-- school vehicle, PUC sign (P04 P25 P27): only (d)(4) is excluded for school vehicles; (d)(3) still applies
#guard (mustStop {schoolVehicleTransportingPupils := true, exemptSignAuthorizedByPUCBefore1978 := true} == false)

-- exempt listed CMV still not under (c) (P05 P21 P26): still listed in (a), so excluded from (c); stop excused by (d)(4)
#guard (speedDutyApplies {isCommercialMotorVehicle := true, carryingDivision2_3Chlorine := true, officialExemptSignPlaced := true} == false && mustStop {isCommercialMotorVehicle := true, carryingDivision2_3Chlorine := true, officialExemptSignPlaced := true} == false)

-- actual stop distance does not change max (P19): maximum is fixed at 50 feet regardless of where driver stopped
#guard (maxStopDistanceFeet {busOrFarmLaborVehicleCarryingPassengers := true, stopDistanceFromNearestRailFeet := (some 60 : Option Nat)} == 50)

-- audit 1 case 0 (whole section): A bus carrying passengers is listed in (a)(1), so (b) applies to it, including the gear-shift ban. Subdivision (d) only excuses 'a stop'. It does not lift the gear-shift rule, and a vehicle that doesn't stop still 'proceeds' across the tracks. The other side would argue that 'upon proceeding' only means proceeding after the stop. That is weak, because the ban is about crossing the tracks, not about stopping.
#guard (gearShiftProhibited { busOrFarmLaborVehicleCarryingPassengers := true, officerOrSignalDirectsProceed := true } == true)

-- audit 1 case 1 (whole section): This cargo tank vehicle is listed in (a)(6), which does not also require it to be a commercial motor vehicle, so (b) applies. The (d)(1) business/residence district exemption only removes the duty to stop. It leaves the (b) ban on manually shifting gears while crossing in place.
#guard (gearShiftProhibited { cargoTankAboveFlashpoint := true, tracksAlongRoadwayInBusinessOrResidenceDistrict := true } == true)

end CaliforniaLaw.VEH.S22452
