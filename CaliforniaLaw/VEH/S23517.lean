/-!
# Vehicle Code § 23517

Status: **passed**

## The law

Stats. 2022, Ch. 81, Sec. 5 (AB 2198, 2021-22 session). In force from 2023-01-01.

**P01** (a) To the extent that personnel and facilities are made available to the court, the court may include a requirement for supervised visitation by the defendant or ward to all, or any, of the following:

**P02** (1) A trauma facility, as defined in Section 1798.160 of the Health and Safety Code, a base hospital designated pursuant to Section 1798.100 or 1798.101 of the Health and Safety Code, or a general acute care hospital having a basic emergency medical services special permit issued pursuant to subdivision (c) of Section 1277 of the Health and Safety Code that regularly receives victims of vehicle crashes, between the hours of 10 p.m. and 2 a.m.
on a Friday or Saturday night to observe appropriate victims of vehicle crashes involving drinking drivers, under the supervision of any of the following:

**P03** (A) A registered nurse trained in providing emergency trauma care or prehospital advanced life support.

**P04** (B) An emergency room physician.

**P05** (C) An emergency medical technician-paramedic or an emergency medical technician II.

**P06** (2) If approved by the county coroner, the county coroner’s office or the county morgue to observe appropriate victims of vehicle crashes involving drinking drivers, under the supervision of the coroner or a deputy coroner.

**P07** (b) As used in this section, “appropriate victims” means victims whose condition is determined by the visitation supervisor to demonstrate the results of crashes involving drinking drivers without being excessively gruesome or traumatic to the probationer.

**P08** (c) If persons trained in counseling or substance abuse are made available to the court, the court may coordinate the visitation program or the visitations at any facility designated in subdivision (a) through those persons.

**P09** (d) Any visitation shall include, before any observation of victims or disabled persons by the probationer, a comprehensive counseling session with the visitation supervisor at which the supervisor shall explain and discuss the experiences that may be encountered during the visitation in order
to ascertain whether the visitation is appropriate for the probationer.

**P10** (e) If at any time, whether before or during a visitation, the supervisor of the probationer determines that the visitation may be or is traumatic or otherwise inappropriate for the probationer, or is uncertain whether the visitation may be traumatic or inappropriate, the visitation shall be terminated without prejudice to the probationer.

**P11** (f) Prior to the court including a requirement for supervised visitation, pursuant to subdivision (a), the court shall consider the speed of the vehicle, the severity of any injuries sustained as a result of the violation, and whether the defendant or ward was engaged in a speed competition, as defined in Section 23109.
-/

/-!
## Choices made where the text is open

- Does "that regularly receives victims of vehicle crashes" and the 10 p.m.-2 a.m. Friday/Saturday window apply to all three hospital kinds, or only to the last (general acute care hospital)? I applied both to all three.
- Is the court's consideration of speed, injury severity and speed competition (subdivision (f)) a condition of the court's power, as modelled, or only a procedural duty?
- Must "appropriate victims" be required for the coroner option too? I required it, since P06 uses the same phrase.
- Is the 10 p.m.-2 a.m. "Friday or Saturday night" window meant to include early Saturday/Sunday morning hours? The header gives this as one fact, so I did not decide it.
- A trauma facility or base hospital that does not regularly receive crash victims: "that regularly receives victims of vehicle crashes" may modify only the general acute care hospital or all three facility types.
- A trauma facility or base hospital visit outside the Friday/Saturday 10 p.m.-2 a.m. window: the time phrase follows the last-listed facility and could be read as attaching only to it.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'that regularly receives victims of vehicle crashes' could attach only to the general acute care hospital that comes right before it. The code applies it to trauma facilities and base hospitals too. That is a fair reading of the series.
- P11 says the court 'shall consider' the factors before including the requirement. The code makes that consideration a condition of the court's power, which is reasonable.
- 'all, or any, of the following' — the Case holds one facility, so a requirement covering both a hospital and the coroner's office has to be checked one facility at a time. That gives the same answers.
-/

namespace CaliforniaLaw.VEH.S23517

/-- Kind of place where the supervised visitation would occur (P02, P06). -/
inductive FacilityKind where
  /-- A trauma facility as defined in Health and Safety Code 1798.160 (P02). -/
  | traumaFacility
  /-- A base hospital designated under Health and Safety Code 1798.100 or 1798.101 (P02). -/
  | baseHospital
  /-- A general acute care hospital with a basic emergency medical services special permit under Health and Safety Code 1277(c) (P02). -/
  | generalAcuteHospitalWithBasicEmergencyPermit
  /-- The county coroner's office or county morgue (P06). -/
  | coronerOfficeOrMorgue
  /-- Any other place (not listed in subdivision (a)). -/
  | other
  deriving DecidableEq, Repr

/-- Who would supervise the visitation (P03-P06). -/
inductive SupervisorKind where
  /-- A registered nurse trained in emergency trauma care or prehospital advanced life support (P03). -/
  | trainedRegisteredNurse
  /-- An emergency room physician (P04). -/
  | emergencyRoomPhysician
  /-- An emergency medical technician-paramedic or emergency medical technician II (P05). -/
  | paramedicOrEmtII
  /-- The county coroner or a deputy coroner (P06). -/
  | coronerOrDeputy
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a proposed supervised-visitation requirement for a defendant or ward (VEH 23517). -/
structure Case where
  /-- Personnel and facilities for the visitation are made available to the court (P01). -/
  personnelAndFacilitiesAvailable : Bool := false
  /-- The kind of place of the visitation (P02, P06). -/
  facility : FacilityKind := FacilityKind.other
  /-- For a hospital or trauma facility: it regularly receives victims of vehicle crashes (P02). Irrelevant for the coroner's office. -/
  facilityRegularlyReceivesCrashVictims : Bool := false
  /-- For a hospital or trauma facility: the visitation falls between 10 p.m. and 2 a.m. on a Friday or Saturday night (P02). -/
  withinFriSatNightWindow : Bool := false
  /-- The kind of person who would supervise (P03-P06). -/
  supervisor : SupervisorKind := SupervisorKind.other
  /-- The visitation is to observe appropriate victims of vehicle crashes involving drinking drivers, that is, victims judged by the supervisor to show the results of such crashes without being excessively gruesome or traumatic to the probationer (P02, P06, P07). -/
  observesAppropriateVictims : Bool := false
  /-- The county coroner has approved the use of the coroner's office or morgue (P06). Irrelevant for hospitals. -/
  coronerApproved : Bool := false
  /-- Before including the requirement, the court has considered the speed of the vehicle, the severity of any injuries from the violation, and whether the defendant or ward was in a speed competition as defined in Section 23109 (P11). -/
  courtConsideredFactors : Bool := false
  deriving DecidableEq, Repr

/- "(1) A trauma facility ..., a base hospital ..., or a general acute care hospital having a
   basic emergency medical services special permit ... that regularly receives victims of vehicle
   crashes, between the hours of 10 p.m. and 2 a.m. on a Friday or Saturday night".
   Reading: "regularly receives" and the time window apply to all three hospital kinds
   (plainest reading; see the open points above). -/
def hospitalFacility (c : Case) : Bool :=
  match c.facility with
  | FacilityKind.traumaFacility => true
  | FacilityKind.baseHospital => true
  | FacilityKind.generalAcuteHospitalWithBasicEmergencyPermit => true
  | FacilityKind.coronerOfficeOrMorgue => false
  | FacilityKind.other => false

/- "under the supervision of any of the following: (A) A registered nurse trained in providing
   emergency trauma care or prehospital advanced life support. (B) An emergency room physician.
   (C) An emergency medical technician-paramedic or an emergency medical technician II." -/
def hospitalSupervisor (c : Case) : Bool :=
  match c.supervisor with
  | SupervisorKind.trainedRegisteredNurse => true
  | SupervisorKind.emergencyRoomPhysician => true
  | SupervisorKind.paramedicOrEmtII => true
  | SupervisorKind.coronerOrDeputy => false
  | SupervisorKind.other => false

/-- True if the court may include a requirement of supervised visitation at this facility under this section (P01-P07, P11). Does NOT cover the counseling session (P09), termination of a visitation (P10), or counseling coordination (P08). -/
/- "(a) To the extent that personnel and facilities are made available to the court, the court
   may include a requirement for supervised visitation ... to all, or any, of the following:
   (1) [hospital ...] (2) If approved by the county coroner, the county coroner's office or the
   county morgue ... under the supervision of the coroner or a deputy coroner."
   "(f) Prior to the court including a requirement ... the court shall consider the speed of the
   vehicle, the severity of any injuries ..., and whether ... speed competition".
   "(b) 'appropriate victims' means victims whose condition is determined by the visitation
   supervisor to demonstrate the results of crashes ... without being excessively gruesome".
   Reading: consideration under (f) is a condition of the court's permission. -/
def courtMayRequireVisitation (c : Case) : Bool :=
  c.personnelAndFacilitiesAvailable && c.courtConsideredFactors && c.observesAppropriateVictims &&
  ((hospitalFacility c && c.facilityRegularlyReceivesCrashVictims && c.withinFriSatNightWindow
      && hospitalSupervisor c) ||
   (c.facility == FacilityKind.coronerOfficeOrMorgue && c.coronerApproved
      && c.supervisor == SupervisorKind.coronerOrDeputy))

def okHospital : Case :=
  { personnelAndFacilitiesAvailable := true
    facility := FacilityKind.traumaFacility
    facilityRegularlyReceivesCrashVictims := true
    withinFriSatNightWindow := true
    supervisor := SupervisorKind.emergencyRoomPhysician
    observesAppropriateVictims := true
    courtConsideredFactors := true }

def okCoroner : Case :=
  { personnelAndFacilitiesAvailable := true
    facility := FacilityKind.coronerOfficeOrMorgue
    supervisor := SupervisorKind.coronerOrDeputy
    observesAppropriateVictims := true
    coronerApproved := true
    courtConsideredFactors := true }

#guard courtMayRequireVisitation okHospital = true
#guard courtMayRequireVisitation okCoroner = true
#guard courtMayRequireVisitation { okHospital with personnelAndFacilitiesAvailable := false } = false
#guard courtMayRequireVisitation { okHospital with courtConsideredFactors := false } = false
#guard courtMayRequireVisitation { okHospital with withinFriSatNightWindow := false } = false
#guard courtMayRequireVisitation { okHospital with facilityRegularlyReceivesCrashVictims := false } = false
#guard courtMayRequireVisitation { okHospital with supervisor := SupervisorKind.coronerOrDeputy } = false
#guard courtMayRequireVisitation { okHospital with supervisor := SupervisorKind.paramedicOrEmtII } = true
#guard courtMayRequireVisitation { okHospital with facility := FacilityKind.other } = false
#guard courtMayRequireVisitation { okCoroner with coronerApproved := false } = false
#guard courtMayRequireVisitation { okCoroner with supervisor := SupervisorKind.emergencyRoomPhysician } = false
#guard courtMayRequireVisitation { okCoroner with observesAppropriateVictims := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- trauma facility, all conditions (P01 P02 P04 P07 P11): all of (a)(1) met
#guard (courtMayRequireVisitation {personnelAndFacilitiesAvailable := true, facility := FacilityKind.traumaFacility, facilityRegularlyReceivesCrashVictims := true, withinFriSatNightWindow := true, supervisor := SupervisorKind.emergencyRoomPhysician, observesAppropriateVictims := true, courtConsideredFactors := true} == true)

-- base hospital, trained nurse (P01 P02 P03): base hospital, nurse supervisor
#guard (courtMayRequireVisitation {personnelAndFacilitiesAvailable := true, facility := FacilityKind.baseHospital, facilityRegularlyReceivesCrashVictims := true, withinFriSatNightWindow := true, supervisor := SupervisorKind.trainedRegisteredNurse, observesAppropriateVictims := true, courtConsideredFactors := true} == true)

-- general acute hospital, paramedic (P01 P02 P05): general acute hospital that regularly receives crash victims
#guard (courtMayRequireVisitation {personnelAndFacilitiesAvailable := true, facility := FacilityKind.generalAcuteHospitalWithBasicEmergencyPermit, facilityRegularlyReceivesCrashVictims := true, withinFriSatNightWindow := true, supervisor := SupervisorKind.paramedicOrEmtII, observesAppropriateVictims := true, courtConsideredFactors := true} == true)

-- general acute hospital not regularly receiving crash victims (P02): general acute hospital must regularly receive crash victims
#guard (courtMayRequireVisitation {personnelAndFacilitiesAvailable := true, facility := FacilityKind.generalAcuteHospitalWithBasicEmergencyPermit, facilityRegularlyReceivesCrashVictims := false, withinFriSatNightWindow := true, supervisor := SupervisorKind.paramedicOrEmtII, observesAppropriateVictims := true, courtConsideredFactors := true} == false)

-- general acute hospital outside night window (P02): must be 10pm-2am Fri/Sat night
#guard (courtMayRequireVisitation {personnelAndFacilitiesAvailable := true, facility := FacilityKind.generalAcuteHospitalWithBasicEmergencyPermit, facilityRegularlyReceivesCrashVictims := true, withinFriSatNightWindow := false, supervisor := SupervisorKind.emergencyRoomPhysician, observesAppropriateVictims := true, courtConsideredFactors := true} == false)

-- trauma facility supervised by coroner (P02 P03 P04 P05): hospital supervisor must be nurse, ER physician or paramedic/EMT II
#guard (courtMayRequireVisitation {personnelAndFacilitiesAvailable := true, facility := FacilityKind.traumaFacility, facilityRegularlyReceivesCrashVictims := true, withinFriSatNightWindow := true, supervisor := SupervisorKind.coronerOrDeputy, observesAppropriateVictims := true, courtConsideredFactors := true} == false)

-- trauma facility supervised by other (P02): supervisor not listed
#guard (courtMayRequireVisitation {personnelAndFacilitiesAvailable := true, facility := FacilityKind.traumaFacility, facilityRegularlyReceivesCrashVictims := true, withinFriSatNightWindow := true, supervisor := SupervisorKind.other, observesAppropriateVictims := true, courtConsideredFactors := true} == false)

-- personnel not available (P01): only to the extent personnel and facilities available
#guard (courtMayRequireVisitation {personnelAndFacilitiesAvailable := false, facility := FacilityKind.traumaFacility, facilityRegularlyReceivesCrashVictims := true, withinFriSatNightWindow := true, supervisor := SupervisorKind.emergencyRoomPhysician, observesAppropriateVictims := true, courtConsideredFactors := true} == false)

-- factors not considered (P11): court shall consider factors first
#guard (courtMayRequireVisitation {personnelAndFacilitiesAvailable := true, facility := FacilityKind.traumaFacility, facilityRegularlyReceivesCrashVictims := true, withinFriSatNightWindow := true, supervisor := SupervisorKind.emergencyRoomPhysician, observesAppropriateVictims := true, courtConsideredFactors := false} == false)

-- not observing appropriate victims (P02 P07): purpose must be observing appropriate victims
#guard (courtMayRequireVisitation {personnelAndFacilitiesAvailable := true, facility := FacilityKind.traumaFacility, facilityRegularlyReceivesCrashVictims := true, withinFriSatNightWindow := true, supervisor := SupervisorKind.emergencyRoomPhysician, observesAppropriateVictims := false, courtConsideredFactors := true} == false)

-- coroner office, approved, coroner supervises (P01 P06 P11): (a)(2) met; no night window required
#guard (courtMayRequireVisitation {personnelAndFacilitiesAvailable := true, facility := FacilityKind.coronerOfficeOrMorgue, supervisor := SupervisorKind.coronerOrDeputy, observesAppropriateVictims := true, coronerApproved := true, courtConsideredFactors := true} == true)

-- coroner office, not approved (P06): requires coroner approval
#guard (courtMayRequireVisitation {personnelAndFacilitiesAvailable := true, facility := FacilityKind.coronerOfficeOrMorgue, supervisor := SupervisorKind.coronerOrDeputy, observesAppropriateVictims := true, coronerApproved := false, courtConsideredFactors := true} == false)

-- coroner office, ER physician supervises (P06): must be coroner or deputy
#guard (courtMayRequireVisitation {personnelAndFacilitiesAvailable := true, facility := FacilityKind.coronerOfficeOrMorgue, supervisor := SupervisorKind.emergencyRoomPhysician, observesAppropriateVictims := true, coronerApproved := true, courtConsideredFactors := true} == false)

-- coroner office, factors not considered (P06 P11): P11 applies to any (a) requirement
#guard (courtMayRequireVisitation {personnelAndFacilitiesAvailable := true, facility := FacilityKind.coronerOfficeOrMorgue, supervisor := SupervisorKind.coronerOrDeputy, observesAppropriateVictims := true, coronerApproved := true, courtConsideredFactors := false} == false)

-- coroner office, personnel unavailable (P01 P06): P01 availability
#guard (courtMayRequireVisitation {personnelAndFacilitiesAvailable := false, facility := FacilityKind.coronerOfficeOrMorgue, supervisor := SupervisorKind.coronerOrDeputy, observesAppropriateVictims := true, coronerApproved := true, courtConsideredFactors := true} == false)

-- other facility (P01 P02 P06): not a listed facility
#guard (courtMayRequireVisitation {personnelAndFacilitiesAvailable := true, facility := FacilityKind.other, facilityRegularlyReceivesCrashVictims := true, withinFriSatNightWindow := true, supervisor := SupervisorKind.emergencyRoomPhysician, observesAppropriateVictims := true, coronerApproved := true, courtConsideredFactors := true} == false)

-- all defaults (P01): nothing met
#guard (courtMayRequireVisitation {} == false)

end CaliforniaLaw.VEH.S23517
