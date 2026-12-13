/-!
# Vehicle Code § 21100

Status: **passed**

## The law

Stats. 2023, Ch. 803, Sec. 1 (AB 436, 2023-24 session). In force from 2024-01-01.

**P01** Local authorities may adopt rules and regulations by ordinance or resolution regarding all of the following matters:

**P02** (a) Regulating or prohibiting a procession or assemblage on the highways.

**P03** (b) Licensing and regulating the operation of vehicles for hire and drivers of passenger vehicles for hire.

**P04** (c) Regulating traffic by means of traffic officers.

**P05** (d) Regulating traffic by means of official traffic control devices meeting the requirements of Section 21400.

**P06** (e) (1) Regulating traffic by means of a person given temporary or permanent appointment for that duty by the local authority when official traffic control devices are disabled or otherwise inoperable, at the scene of an accident or disaster, or at a location that may require traffic direction for orderly traffic flow.

**P07** (2) A person shall not be appointed pursuant to this subdivision unless and until the local authority has submitted to the commissioner or to the chief law enforcement officer exercising jurisdiction in the enforcement of traffic laws within the area in which the person is to perform the duty, for review, a proposed program of instruction for the training of a person for that duty and unless and until the commissioner or other chief law enforcement officer approves the proposed program.

**P08** The commissioner or other chief
law enforcement officer shall approve a proposed program if they reasonably determine that the program will provide sufficient training for persons assigned to perform the duty described in this subdivision.

**P09** (f) Regulating traffic at the site of road or street construction or maintenance by a person authorized for that duty by the local authority.

**P10** (g) (1) Licensing and regulating the operation of tow truck service or tow truck drivers whose principal place of business or employment is within the jurisdiction of the local authority, excepting the operation and operators of any auto dismantlers’ tow vehicle licensed under Section 11505 or any tow truck operated by a repossessing agency licensed under Chapter 11 (commencing with Section 7500) of Division 3 of
the Business and Professions Code and its registered employees.

**P11** (2) The Legislature finds that the safety and welfare of the general public is promoted by permitting local authorities to regulate tow truck service companies and operators by requiring licensure, insurance, and proper training in the safe operation of towing equipment, thereby ensuring against towing mistakes that may lead to violent confrontation, stranding motorists in dangerous situations, impeding the expedited vehicle recovery, and wasting state and local law enforcement’s limited resources.

**P12** (3) This subdivision does not limit the authority of a city or city and county pursuant to Section 12111.

**P13** (h) Operation of bicycles and, as specified in Section
21114.5, electric carts by physically disabled persons or persons 50 years of age or older, on public sidewalks.

**P14** (i) Providing for the appointment of nonstudent school crossing guards for the protection of persons who are crossing a street or highway in the vicinity of a school or while returning thereafter to a place of safety.

**P15** (j) Regulating the methods of deposit of garbage and refuse in streets and highways for collection by the local authority or by any person authorized by the local authority.

**P16** (k) Regulating or authorizing the removal by peace officers of vehicles unlawfully parked in a fire lane, as described in Section 22500.1, on private property.

**P17** A removal pursuant to this subdivision shall be consistent,
to the extent possible, with the procedures for removal and storage set forth in Chapter 10 (commencing with Section 22650).
( l ) Regulating mobile billboard advertising displays, as defined in Section 395.5, including the establishment of penalties, which may include, but are not limited to, removal of the mobile billboard advertising display, civil penalties, and misdemeanor criminal penalties for a violation of the ordinance or resolution.

**P18** The ordinance or resolution may establish a minimum distance that a mobile billboard advertising display shall be moved after a specified time period.

**P19** (m) Licensing and regulating the operation of pedicabs for hire, as defined in Section 467.5, and operators of pedicabs for hire, including requiring one or more of the following
documents:

**P20** (1) A valid California driver’s license.

**P21** (2) Proof of successful completion of a bicycle safety training course certified by the League of American Bicyclists or an equivalent organization as determined by the local authority.

**P22** (3) A valid California identification card and proof of successful completion of the written portion of the California driver’s license examination administered by the department.

**P23** The department shall administer, without charging a fee, the original driver’s license written examination on traffic laws and signs to a person who states that they are, or intend to become, a pedicab operator and who holds a valid California identification card or has successfully completed an application for a
California identification card.

**P24** If the person achieves a passing score on the examination, the department shall issue a certificate of successful completion of the examination bearing the person’s name and identification card number.

**P25** The certificate shall not serve in lieu of successful completion of the required examination administered as part of any subsequent application for a driver’s license.

**P26** The department is not required to enter the results of the examination into the computerized record of the person’s identification card or otherwise retain a record of the examination or results.

**P27** (n) (1) This section does not authorize a local authority to enact or enforce an ordinance or resolution that establishes a violation if a violation for the same or similar conduct is provided in this code, nor does it authorize a
local authority to enact or enforce an ordinance or resolution that assesses a fine, penalty, assessment, or fee for a violation if a fine, penalty, assessment, or fee for a violation involving the same or similar conduct is provided in this code.

**P28** (2) This section does not preclude a local authority from enacting parking ordinances pursuant to existing authority in Chapter 9 (commencing with Section 22500) of Division 11.

**P29** (o) (1) Regulating advertising signs on motor vehicles parked or left standing upon a public street.

**P30** The ordinance or resolution may establish a minimum distance that the advertising sign shall be moved after a specified time period.

**P31** (2) Paragraph (1) does not apply to any of the
following:

**P32** (A) Advertising signs that are permanently affixed to the body of, an integral part of, or a fixture of a motor vehicle for permanent decoration, identification, or display and that do not extend beyond the overall length, width, or height of the vehicle.

**P33** (B) If the license plate frame is installed in compliance with Section 5201, paper advertisements issued by a dealer contained within that license plate frame or any advertisements on that license plate frame.

**P34** (3) As used in paragraph (2), “permanently affixed” means any of the following:

**P35** (A) Painted directly on the body of a motor vehicle.

**P36** (B) Applied as a decal on the body of a motor vehicle.

**P37** (C) Placed in a location on the body of a motor vehicle that was specifically designed by a vehicle manufacturer, as defined in Section 672, and licensed pursuant to Section 11701, in compliance with both state and federal law or guidelines, for the express purpose of containing an advertising sign.
-/

/-!
## Choices made where the text is open

- (h) "bicycles and ... electric carts by physically disabled persons or persons 50 years of age or older": the header reads the age/disability qualifier as attaching to electric carts only; I follow it and authorize bicycle regulation for all riders.
- (o)(2)(A) "permanently affixed to the body of, an integral part of, or a fixture of a motor vehicle": I read it as any one of painted, decal, manufacturer-designed location, or integral part or fixture, all combined with permanent decoration/identification/display and within the vehicle's dimensions. Whether the "permanent decoration" and dimension conditions also apply to integral parts is unclear.
- A sign exempt under (o)(2) is treated as outside the (o) authority, so `localMayAdopt` is false for it.
- (n)(2) parking ordinances: I return true for a Chapter 9 parking ordinance even if it duplicates a code penalty, because (n)(2) refers to separate "existing authority"; the section does not say how (n)(1) and (n)(2) interact.
- (n)(1) is applied to every matter, including (e) and (k); the header gives one duplicate flag.
- (e)(1) "when official traffic control devices are disabled ..., at the scene of an accident or disaster, or at a location that may require traffic direction": read as three alternatives (header boolean).
- (g)(1) "excepting" attaches to both operation and operators of the excluded vehicles; I read it as removing them from the tow-truck authority.
- The (m) list of documents is "one or more of the following"; I do not model which documents.
- The "reasonably determine" approval standard in P08 is left to the commissioner and not modelled.
- A Chapter 9 parking ordinance (isParkingOrdinanceUnderCh9) that duplicates a Vehicle Code penalty or is for an unlisted matter: (n)(2) says this section does not preclude it, but the authority comes from Chapter 9, not this section, so whether `localMayAdopt` is true is unclear.
- A painted/decal sign within the vehicle's dimensions but not "for permanent decoration, identification, or display": it depends on whether that phrase qualifies all of (o)(2)(A).
- `mayAppointTrafficPersons` when the matter is not appointedTrafficPerson or the setting does not qualify.
-/

/-!
## Points a checker marked as unclear or missing

- P13 'bicycles and, as specified in Section 21114.5, electric carts by physically disabled persons or persons 50 years of age or older'. The code applies the age/disability qualifier to electric carts only, so it allows any sidewalk-bicycle regulation. The comma placement supports this reading.
- P28 says only that this section 'does not preclude' Chapter 9 parking ordinances. The code returns true for any parking ordinance, including Matter.other and duplicating ordinances. That treats 'not precluded' as 'may adopt', even though the authority itself comes from Chapter 9, not this section.
- P07's 'submitted ... and ... approves' becomes the single field trainingProgramApproved. Approval implies an earlier submission, so this reading is fair. The code also treats P07 as limiting appointments only, not adoption of the (e) ordinance, which the text supports.
- P13 limits sidewalk electric-cart regulation to carts operated by physically disabled persons or persons 50 or older (per 21114.5). Case has no field for the operator's disability or age, so localMayAdopt {matter := sidewalkElectricCarts} is true even for an ordinance about carts driven by able-bodied persons under 50.
- P27 has two separate limbs (duplicating a violation; duplicating a fine/penalty/assessment/fee). Both are folded into one field, duplicatesVehicleCodePenalty. With the current rule the result is the same, but you can't record which limb applies.
- P12 (a city's authority under Section 12111 is not limited) and P17's removal-procedure consistency requirement are not modelled. P16/P29's location limits (fire lane on private property; vehicle parked on a public street) live only in the Matter descriptions and have no facts of their own.
-/

namespace CaliforniaLaw.VEH.S21100

/-- The subject matter a local ordinance or resolution would regulate (P02-P30). -/
inductive Matter where
  /-- P02(a): processions or assemblages on highways. -/
  | procession
  /-- P03(b): vehicles for hire and passenger-vehicle-for-hire drivers. -/
  | vehiclesForHire
  /-- P04(c): traffic regulation by traffic officers. -/
  | trafficOfficers
  /-- P05(d): traffic regulation by official traffic control devices meeting Section 21400. -/
  | controlDevices
  /-- P06(e): traffic regulation by a person appointed by the local authority. See Case.appointmentSettingQualifies. -/
  | appointedTrafficPerson
  /-- P09(f): traffic at road or street construction or maintenance sites by an authorized person. -/
  | constructionSiteTraffic
  /-- P10(g): licensing/regulating tow truck service or tow truck drivers. -/
  | towTruck
  /-- P13(h): operation of bicycles on public sidewalks (by any riders; the age/disability qualifier is read as attaching to electric carts only). -/
  | sidewalkBicycles
  /-- P13(h): operation of electric carts on public sidewalks, as specified in Section 21114.5, by physically disabled persons or persons 50 or older. -/
  | sidewalkElectricCarts
  /-- P14(i): appointing nonstudent school crossing guards. -/
  | schoolCrossingGuards
  /-- P15(j): methods of depositing garbage and refuse in streets for collection. -/
  | garbageDeposit
  /-- P16(k): removal by peace officers of vehicles unlawfully parked in a fire lane on private property. -/
  | fireLaneRemoval
  /-- P17-P18(l): mobile billboard advertising displays. -/
  | mobileBillboard
  /-- P19(m): pedicabs for hire and their operators. -/
  | pedicab
  /-- P29(o): advertising signs on motor vehicles parked or left standing on a public street. -/
  | vehicleAdvertisingSign
  /-- Any other matter not listed in this section. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a proposed local ordinance or resolution. -/
structure Case where
  /-- The matter regulated. -/
  matter : Matter := Matter.other
  /-- P10(g)(1): the tow operation is an auto dismantlers' tow vehicle licensed under Section 11505, or a tow truck of a licensed repossessing agency (or its registered employees). -/
  towExcludedOperator : Bool := false
  /-- P10(g)(1): the tow truck service/driver's principal place of business or employment is within the local authority's jurisdiction. -/
  towBusinessInJurisdiction : Bool := true
  /-- P06(e)(1): for appointedTrafficPerson, the setting is one of: official traffic control devices disabled or inoperable; the scene of an accident or disaster; or a location that may require traffic direction for orderly traffic flow. -/
  appointmentSettingQualifies : Bool := false
  /-- P07-P08(e)(2): the commissioner or chief law enforcement officer has approved the local authority's training program. This gates only the appointment of persons, not adoption of the ordinance. -/
  trainingProgramApproved : Bool := false
  /-- P32(o)(2)(A): for vehicleAdvertisingSign, the sign is for permanent decoration, identification or display. -/
  signForPermanentDecorationIdentificationDisplay : Bool := false
  /-- P32(o)(2)(A): the sign does not extend beyond the vehicle's overall length, width or height. -/
  signWithinVehicleDimensions : Bool := false
  /-- P35(o)(3)(A): the sign is painted directly on the body of the vehicle. -/
  signPaintedOnBody : Bool := false
  /-- P36(o)(3)(B): the sign is applied as a decal on the body of the vehicle. -/
  signDecalOnBody : Bool := false
  /-- P37(o)(3)(C): the sign is placed in a location on the body specifically designed by a vehicle manufacturer (Section 672, licensed under Section 11701), in compliance with state and federal law or guidelines, for the express purpose of containing an advertising sign. -/
  signInManufacturerDesignedLocation : Bool := false
  /-- P32(o)(2)(A): the sign is an integral part of, or a fixture of, the vehicle (independent of the "permanently affixed" definition). -/
  signIntegralPartOrFixture : Bool := false
  /-- P33(o)(2)(B): the sign is a dealer paper advertisement in, or an advertisement on, a license plate frame installed in compliance with Section 5201. -/
  signOnCompliantLicensePlateFrame : Bool := false
  /-- P27(n)(1): the ordinance establishes a violation, or assesses a fine, penalty, assessment or fee, for conduct for which this code already provides a violation or fine/penalty (same or similar conduct). -/
  duplicatesVehicleCodePenalty : Bool := false
  /-- P28(n)(2): the ordinance is a parking ordinance under Chapter 9 (Section 22500 et seq.) of Division 11. -/
  isParkingOrdinanceUnderCh9 : Bool := false
  deriving DecidableEq, Repr

/-- Whether the local authority may adopt/enforce the ordinance or resolution under this section (true = authorized). Does NOT depend on trainingProgramApproved (which gates only appointments), and does NOT cover other authority (e.g. Section 12111) beyond treating Chapter 9 parking ordinances as not precluded. -/
/- P01: "Local authorities may adopt rules and regulations by ordinance or resolution regarding all of the following matters:" (a)-(o) as listed.
   P10: tow trucks "whose principal place of business or employment is within the jurisdiction of the local authority, excepting the operation and operators of any auto dismantlers' tow vehicle ... or any tow truck operated by a repossessing agency".
   P06: appointed persons "when official traffic control devices are disabled or otherwise inoperable, at the scene of an accident or disaster, or at a location that may require traffic direction".
   P27: "This section does not authorize a local authority to enact or enforce an ordinance or resolution that establishes a violation if a violation for the same or similar conduct is provided in this code". P28: "This section does not preclude a local authority from enacting parking ordinances pursuant to existing authority in Chapter 9".
   P31-P37: paragraph (1) (advertising signs) "does not apply to" signs permanently affixed (painted, decal, or manufacturer-designed location) or integral/fixture, for permanent decoration, identification or display and within the vehicle's dimensions, or on a compliant license plate frame. -/
def localMayAdopt (c : Case) : Bool :=
  if c.isParkingOrdinanceUnderCh9 then true
  else if c.duplicatesVehicleCodePenalty then false
  else
    match c.matter with
    | Matter.towTruck => !c.towExcludedOperator && c.towBusinessInJurisdiction
    | Matter.appointedTrafficPerson => c.appointmentSettingQualifies
    | Matter.vehicleAdvertisingSign =>
      let affixedOrIntegral :=
        c.signPaintedOnBody || c.signDecalOnBody || c.signInManufacturerDesignedLocation
          || c.signIntegralPartOrFixture
      let exemptA :=
        affixedOrIntegral && c.signForPermanentDecorationIdentificationDisplay
          && c.signWithinVehicleDimensions
      let exemptB := c.signOnCompliantLicensePlateFrame
      !(exemptA || exemptB)
    | Matter.other => false
    | _ => true

/-- Whether the local authority may appoint persons for traffic direction under (e) (P07): true only once the training program is approved. Does NOT cover whether the ordinance itself is authorized. -/
/- P07: "A person shall not be appointed pursuant to this subdivision unless and until ... the commissioner or other chief law enforcement officer approves the proposed program." -/
def mayAppointTrafficPersons (c : Case) : Bool := c.trainingProgramApproved

#guard localMayAdopt { matter := Matter.procession } == true
#guard localMayAdopt { matter := Matter.other } == false
#guard localMayAdopt { matter := Matter.towTruck } == true
#guard localMayAdopt { matter := Matter.towTruck, towExcludedOperator := true } == false
#guard localMayAdopt { matter := Matter.towTruck, towBusinessInJurisdiction := false } == false
#guard localMayAdopt { matter := Matter.appointedTrafficPerson } == false
#guard localMayAdopt { matter := Matter.appointedTrafficPerson, appointmentSettingQualifies := true } == true
#guard localMayAdopt { matter := Matter.appointedTrafficPerson, appointmentSettingQualifies := true, trainingProgramApproved := false } == true
#guard localMayAdopt { matter := Matter.pedicab, duplicatesVehicleCodePenalty := true } == false
#guard localMayAdopt { matter := Matter.other, isParkingOrdinanceUnderCh9 := true } == true
#guard localMayAdopt { matter := Matter.vehicleAdvertisingSign } == true
#guard localMayAdopt { matter := Matter.vehicleAdvertisingSign, signDecalOnBody := true, signForPermanentDecorationIdentificationDisplay := true, signWithinVehicleDimensions := true } == false
#guard localMayAdopt { matter := Matter.vehicleAdvertisingSign, signDecalOnBody := true, signForPermanentDecorationIdentificationDisplay := true, signWithinVehicleDimensions := false } == true
#guard localMayAdopt { matter := Matter.vehicleAdvertisingSign, signOnCompliantLicensePlateFrame := true } == false
#guard localMayAdopt { matter := Matter.sidewalkBicycles } == true
#guard mayAppointTrafficPersons {} == false
#guard mayAppointTrafficPersons { trainingProgramApproved := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- procession (P01 P02): listed matter (a)
#guard (localMayAdopt {matter := Matter.procession} == true)

-- unlisted matter (P01): not listed
#guard (localMayAdopt {matter := Matter.other} == false)

-- procession duplicating code penalty (P27): (n)(1) bars duplicating violations
#guard (localMayAdopt {matter := Matter.procession, duplicatesVehicleCodePenalty := true} == false)

-- pedicab (P19): listed matter (m)
#guard (localMayAdopt {matter := Matter.pedicab} == true)

-- fire lane duplicate (P16 P27): (n)(1)
#guard (localMayAdopt {matter := Matter.fireLaneRemoval, duplicatesVehicleCodePenalty := true} == false)

-- tow truck local business (P10): within jurisdiction
#guard (localMayAdopt {matter := Matter.towTruck, towBusinessInJurisdiction := true, towExcludedOperator := false} == true)

-- tow truck outside jurisdiction (P10): principal place of business not in jurisdiction
#guard (localMayAdopt {matter := Matter.towTruck, towBusinessInJurisdiction := false} == false)

-- tow excluded operator (P10): dismantler/repossessor excepted
#guard (localMayAdopt {matter := Matter.towTruck, towBusinessInJurisdiction := true, towExcludedOperator := true} == false)

-- appointed person qualifying setting, no approval (P06 P07): approval gates only appointments
#guard (localMayAdopt {matter := Matter.appointedTrafficPerson, appointmentSettingQualifies := true, trainingProgramApproved := false} == true)

-- appointed person non-qualifying setting (P06): setting not one listed in (e)(1)
#guard (localMayAdopt {matter := Matter.appointedTrafficPerson, appointmentSettingQualifies := false, trainingProgramApproved := true} == false)

-- may appoint with approval (P07): program approved
#guard (mayAppointTrafficPersons {matter := Matter.appointedTrafficPerson, appointmentSettingQualifies := true, trainingProgramApproved := true} == true)

-- may not appoint without approval (P07): unless and until approved
#guard (mayAppointTrafficPersons {matter := Matter.appointedTrafficPerson, appointmentSettingQualifies := true, trainingProgramApproved := false} == false)

-- electric carts (P13): (h)
#guard (localMayAdopt {matter := Matter.sidewalkElectricCarts} == true)

-- plain ad sign on parked vehicle (P29): (o)(1)
#guard (localMayAdopt {matter := Matter.vehicleAdvertisingSign} == true)

-- painted sign within dimensions (P31 P32 P35): excepted by (o)(2)(A)
#guard (localMayAdopt {matter := Matter.vehicleAdvertisingSign, signPaintedOnBody := true, signForPermanentDecorationIdentificationDisplay := true, signWithinVehicleDimensions := true} == false)

-- painted sign beyond dimensions (P32): extends beyond vehicle, not excepted
#guard (localMayAdopt {matter := Matter.vehicleAdvertisingSign, signPaintedOnBody := true, signForPermanentDecorationIdentificationDisplay := true, signWithinVehicleDimensions := false} == true)

-- decal sign within dimensions (P32 P36): decal is permanently affixed
#guard (localMayAdopt {matter := Matter.vehicleAdvertisingSign, signDecalOnBody := true, signForPermanentDecorationIdentificationDisplay := true, signWithinVehicleDimensions := true} == false)

-- manufacturer location sign (P32 P37): permanently affixed (C)
#guard (localMayAdopt {matter := Matter.vehicleAdvertisingSign, signInManufacturerDesignedLocation := true, signForPermanentDecorationIdentificationDisplay := true, signWithinVehicleDimensions := true} == false)

-- integral fixture sign (P32): integral part or fixture
#guard (localMayAdopt {matter := Matter.vehicleAdvertisingSign, signIntegralPartOrFixture := true, signForPermanentDecorationIdentificationDisplay := true, signWithinVehicleDimensions := true} == false)

-- non-affixed sign within dimensions (P29 P32): not affixed, not excepted
#guard (localMayAdopt {matter := Matter.vehicleAdvertisingSign, signForPermanentDecorationIdentificationDisplay := true, signWithinVehicleDimensions := true} == true)

-- license plate frame ad (P33): (o)(2)(B)
#guard (localMayAdopt {matter := Matter.vehicleAdvertisingSign, signOnCompliantLicensePlateFrame := true} == false)

-- mobile billboard (P17): (l)
#guard (localMayAdopt {matter := Matter.mobileBillboard} == true)

end CaliforniaLaw.VEH.S21100
