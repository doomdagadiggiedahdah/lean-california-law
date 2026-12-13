/-!
# Vehicle Code § 22651.5

Status: **passed**

## The law

Stats. 1997, Ch. 945, Sec. 20 (AB 1561, 1997-98 session). In force from 1998-01-01.

**P01** (a) Any peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, or any regularly employed and salaried employee who is engaged in directing traffic or enforcing parking laws or regulations, may, upon the complaint of any person, remove a vehicle parked within 500 feet of any occupied building of a school, community college, or university during normal hours of operation, or a vehicle parked within a residence or business district, from a highway or from public or private property, if an
alarm device or horn has been activated within the vehicle, whether continuously activated or intermittently and repeatedly activated, the peace officer or designated employee is unable to locate the owner of the vehicle within 20 minutes from the time of arrival at the vehicle’s location, and the alarm device or horn has not been completely silenced prior to removal.

**P02** (b) Upon removal of a vehicle from a highway or from public or private property pursuant to this section, the peace officer or designated employee ordering the removal shall immediately report the removal and the location to which the vehicle is removed to the Stolen Vehicle System of the Department of Justice.
-/

/-!
## Choices made where the text is open

- "unable to locate the owner ... within 20 minutes": is removal allowed at exactly 20 minutes, or only after more than 20? I allowed it at 20 or more.
- Does "during normal hours of operation" qualify only the school location, or also the residence/business district? I applied it to the school location only (via the header flag).
- Does the "complaint of any person" need to come from a particular kind of person? I only require that a complaint was made.
- The header has no fact for whether the vehicle is on a highway or on public or private property; I treated that as always satisfied.
-/

/-!
## Points a checker marked as unclear or missing

- The code reads 'unable to locate the owner within 20 minutes' as 20 or more minutes passing without locating the owner, so 20 minutes counts. This is a fair reading.
- The 500-foot distance, whether the building is occupied and normal hours of operation are combined into one Bool (nearSchoolDuringHours), so the 500-foot limit cannot be tested.
- The duty in (b) to report immediately to the DOJ Stolen Vehicle System (P02) is not modeled.
-/

namespace CaliforniaLaw.VEH.S22651_5

/-- Facts about a removal of a vehicle with an activated alarm. -/
structure Case where
  /-- The actor is a peace officer as defined in Penal Code ch. 4.5 (P01). -/
  isPeaceOfficer : Bool := false
  /-- The actor is a regularly employed and salaried employee engaged in directing traffic or enforcing parking laws or regulations (P01). -/
  isTrafficOrParkingEmployee : Bool := false
  /-- A person made a complaint (P01). -/
  complaintMade : Bool := false
  /-- The vehicle is parked within 500 feet of an occupied building of a school, community college, or university during its normal hours of operation (P01). -/
  nearSchoolDuringHours : Bool := false
  /-- The vehicle is parked within a residence or business district (P01). -/
  inResidenceOrBusinessDistrict : Bool := false
  /-- An alarm device or horn has been activated in the vehicle, continuously or intermittently and repeatedly (P01). -/
  alarmActivated : Bool := false
  /-- Minutes from the actor's arrival at the vehicle until removal during which the owner could not be located (P01). -/
  minutesOwnerNotLocated : Nat := 0
  /-- The alarm or horn has been completely silenced before removal (P01). -/
  alarmSilencedBeforeRemoval : Bool := false
  deriving DecidableEq, Repr

/-- Whether removal is authorized by subdivision (a): authorized actor, complaint, location condition (near school during hours, or in a residence or business district), alarm activated, owner not located within 20 minutes, alarm not silenced. Does not cover the reporting duty in (b). -/
/- "Any peace officer ... or any regularly employed and salaried employee who is engaged in
   directing traffic or enforcing parking laws or regulations, may, upon the complaint of any
   person, remove a vehicle parked within 500 feet of any occupied building of a school ... during
   normal hours of operation, or a vehicle parked within a residence or business district ... if an
   alarm device or horn has been activated within the vehicle ..., the peace officer or designated
   employee is unable to locate the owner of the vehicle within 20 minutes from the time of
   arrival ..., and the alarm device or horn has not been completely silenced prior to removal."
   "Unable to locate within 20 minutes" is read as 20 or more minutes passed without locating. -/
def mayRemove (c : Case) : Bool :=
  (c.isPeaceOfficer || c.isTrafficOrParkingEmployee)
  && c.complaintMade
  && (c.nearSchoolDuringHours || c.inResidenceOrBusinessDistrict)
  && c.alarmActivated
  && decide (c.minutesOwnerNotLocated ≥ 20)
  && !c.alarmSilencedBeforeRemoval

-- Tests
#guard mayRemove { isPeaceOfficer := true, complaintMade := true, nearSchoolDuringHours := true, alarmActivated := true, minutesOwnerNotLocated := 20 } == true
#guard mayRemove { isPeaceOfficer := true, complaintMade := true, nearSchoolDuringHours := true, alarmActivated := true, minutesOwnerNotLocated := 19 } == false
#guard mayRemove { isPeaceOfficer := true, complaintMade := true, nearSchoolDuringHours := true, alarmActivated := true, minutesOwnerNotLocated := 21 } == true
#guard mayRemove { isTrafficOrParkingEmployee := true, complaintMade := true, inResidenceOrBusinessDistrict := true, alarmActivated := true, minutesOwnerNotLocated := 30 } == true
#guard mayRemove { complaintMade := true, inResidenceOrBusinessDistrict := true, alarmActivated := true, minutesOwnerNotLocated := 30 } == false
#guard mayRemove { isPeaceOfficer := true, complaintMade := false, inResidenceOrBusinessDistrict := true, alarmActivated := true, minutesOwnerNotLocated := 30 } == false
#guard mayRemove { isPeaceOfficer := true, complaintMade := true, alarmActivated := true, minutesOwnerNotLocated := 30 } == false
#guard mayRemove { isPeaceOfficer := true, complaintMade := true, inResidenceOrBusinessDistrict := true, alarmActivated := false, minutesOwnerNotLocated := 30 } == false
#guard mayRemove { isPeaceOfficer := true, complaintMade := true, inResidenceOrBusinessDistrict := true, alarmActivated := true, minutesOwnerNotLocated := 30, alarmSilencedBeforeRemoval := true } == false
#guard mayRemove { isPeaceOfficer := true, complaintMade := true, nearSchoolDuringHours := true, inResidenceOrBusinessDistrict := true, alarmActivated := true, minutesOwnerNotLocated := 25 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- base 20 minutes (P01): unable to locate owner within 20 minutes
#guard (mayRemove {isPeaceOfficer := true, complaintMade := true, inResidenceOrBusinessDistrict := true, alarmActivated := true, minutesOwnerNotLocated := 20} == true)

-- 19 minutes (P01): 20 minutes not yet passed
#guard (mayRemove {isPeaceOfficer := true, complaintMade := true, inResidenceOrBusinessDistrict := true, alarmActivated := true, minutesOwnerNotLocated := 19} == false)

-- 21 minutes (P01): over 20 minutes
#guard (mayRemove {isPeaceOfficer := true, complaintMade := true, inResidenceOrBusinessDistrict := true, alarmActivated := true, minutesOwnerNotLocated := 21} == true)

-- 0 minutes (P01): no wait
#guard (mayRemove {isPeaceOfficer := true, complaintMade := true, inResidenceOrBusinessDistrict := true, alarmActivated := true, minutesOwnerNotLocated := 0} == false)

-- traffic employee near school (P01): designated employee, school location
#guard (mayRemove {isTrafficOrParkingEmployee := true, complaintMade := true, nearSchoolDuringHours := true, alarmActivated := true, minutesOwnerNotLocated := 30} == true)

-- no authorized actor (P01): actor not listed
#guard (mayRemove {complaintMade := true, inResidenceOrBusinessDistrict := true, alarmActivated := true, minutesOwnerNotLocated := 30} == false)

-- no complaint (P01): upon complaint of any person
#guard (mayRemove {isPeaceOfficer := true, complaintMade := false, inResidenceOrBusinessDistrict := true, alarmActivated := true, minutesOwnerNotLocated := 30} == false)

-- no qualifying location (P01): neither school nor district
#guard (mayRemove {isPeaceOfficer := true, complaintMade := true, alarmActivated := true, minutesOwnerNotLocated := 30} == false)

-- alarm not activated (P01): alarm must be activated
#guard (mayRemove {isPeaceOfficer := true, complaintMade := true, inResidenceOrBusinessDistrict := true, alarmActivated := false, minutesOwnerNotLocated := 30} == false)

-- alarm silenced (P01): not completely silenced required
#guard (mayRemove {isPeaceOfficer := true, complaintMade := true, inResidenceOrBusinessDistrict := true, alarmActivated := true, minutesOwnerNotLocated := 30, alarmSilencedBeforeRemoval := true} == false)

-- both locations, traffic employee, 20 min (P01): all conditions met
#guard (mayRemove {isTrafficOrParkingEmployee := true, complaintMade := true, nearSchoolDuringHours := true, inResidenceOrBusinessDistrict := true, alarmActivated := true, minutesOwnerNotLocated := 20} == true)

-- school 19 minutes (P01): under 20 minutes
#guard (mayRemove {isPeaceOfficer := true, complaintMade := true, nearSchoolDuringHours := true, alarmActivated := true, minutesOwnerNotLocated := 19} == false)

end CaliforniaLaw.VEH.S22651_5
