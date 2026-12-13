/-!
# Vehicle Code § 22651.6

Status: **passed**

## The law

Stats. 1996, Ch. 884, Sec. 1 (AB 2288, 1995-96 session). In force from 1997-01-01.

**P01** A peace officer or employee specified in Section 22651 may remove a vehicle located within the territorial limits in which the officer or employee may act when the vehicle was used by a person who was engaged in a motor vehicle speed contest, as described in subdivision (a) of Section 23109, and the person was arrested and taken into custody for that offense by a peace officer.
-/

/-!
## Choices made where the text is open

- "arrested and taken into custody" is read as two required facts (both must be true), as the header models them.
-/

/-!
## Points a checker marked as unclear or missing

- The model does not check that the arrest was 'for that offense' (the speed contest) as opposed to some other offense. The field descriptions say 'for the offense', so this depends on the user's input.
-/

namespace CaliforniaLaw.VEH.S22651_6

/-- Facts about one vehicle removal (P01). -/
structure Case where
  /-- P01: the remover is a peace officer or an employee specified in Section 22651. -/
  isAuthorizedOfficerOrEmployee : Bool := false
  /-- P01: the vehicle is within the territorial limits in which the officer or employee may act. -/
  vehicleWithinTerritorialLimits : Bool := false
  /-- P01: the vehicle was used by a person engaged in a motor vehicle speed contest as described in Section 23109(a). -/
  usedInSpeedContest : Bool := false
  /-- P01: that person was arrested for the offense. -/
  personArrested : Bool := false
  /-- P01: that person was taken into custody for the offense by a peace officer. -/
  personTakenIntoCustodyByPeaceOfficer : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the vehicle may be removed under this section, else 0. Does NOT cover removal under other sections, or storage and release. -/
-- "A peace officer or employee specified in Section 22651 may remove a vehicle located within the
-- territorial limits in which the officer or employee may act when the vehicle was used by a person
-- who was engaged in a motor vehicle speed contest ... and the person was arrested and taken into
-- custody for that offense by a peace officer."
-- All conditions are conjunctive.
def mayRemoveVehicle (c : Case) : Nat :=
  if c.isAuthorizedOfficerOrEmployee && c.vehicleWithinTerritorialLimits && c.usedInSpeedContest
      && c.personArrested && c.personTakenIntoCustodyByPeaceOfficer then 1 else 0

#guard mayRemoveVehicle { isAuthorizedOfficerOrEmployee := true, vehicleWithinTerritorialLimits := true, usedInSpeedContest := true, personArrested := true, personTakenIntoCustodyByPeaceOfficer := true } == 1
#guard mayRemoveVehicle {} == 0
#guard mayRemoveVehicle { isAuthorizedOfficerOrEmployee := false, vehicleWithinTerritorialLimits := true, usedInSpeedContest := true, personArrested := true, personTakenIntoCustodyByPeaceOfficer := true } == 0
#guard mayRemoveVehicle { isAuthorizedOfficerOrEmployee := true, vehicleWithinTerritorialLimits := false, usedInSpeedContest := true, personArrested := true, personTakenIntoCustodyByPeaceOfficer := true } == 0
#guard mayRemoveVehicle { isAuthorizedOfficerOrEmployee := true, vehicleWithinTerritorialLimits := true, usedInSpeedContest := false, personArrested := true, personTakenIntoCustodyByPeaceOfficer := true } == 0
#guard mayRemoveVehicle { isAuthorizedOfficerOrEmployee := true, vehicleWithinTerritorialLimits := true, usedInSpeedContest := true, personArrested := false, personTakenIntoCustodyByPeaceOfficer := true } == 0
#guard mayRemoveVehicle { isAuthorizedOfficerOrEmployee := true, vehicleWithinTerritorialLimits := true, usedInSpeedContest := true, personArrested := true, personTakenIntoCustodyByPeaceOfficer := false } == 0
#guard mayRemoveVehicle { isAuthorizedOfficerOrEmployee := true, vehicleWithinTerritorialLimits := true, usedInSpeedContest := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): every element of P01
#guard (mayRemoveVehicle {isAuthorizedOfficerOrEmployee := true, vehicleWithinTerritorialLimits := true, usedInSpeedContest := true, personArrested := true, personTakenIntoCustodyByPeaceOfficer := true} == 1)

-- not authorized remover (P01): must be peace officer or 22651 employee
#guard (mayRemoveVehicle {isAuthorizedOfficerOrEmployee := false, vehicleWithinTerritorialLimits := true, usedInSpeedContest := true, personArrested := true, personTakenIntoCustodyByPeaceOfficer := true} == 0)

-- outside territorial limits (P01): vehicle must be within limits
#guard (mayRemoveVehicle {isAuthorizedOfficerOrEmployee := true, vehicleWithinTerritorialLimits := false, usedInSpeedContest := true, personArrested := true, personTakenIntoCustodyByPeaceOfficer := true} == 0)

-- no speed contest (P01): must be used in speed contest
#guard (mayRemoveVehicle {isAuthorizedOfficerOrEmployee := true, vehicleWithinTerritorialLimits := true, usedInSpeedContest := false, personArrested := true, personTakenIntoCustodyByPeaceOfficer := true} == 0)

-- not arrested (P01): arrested and taken into custody
#guard (mayRemoveVehicle {isAuthorizedOfficerOrEmployee := true, vehicleWithinTerritorialLimits := true, usedInSpeedContest := true, personArrested := false, personTakenIntoCustodyByPeaceOfficer := true} == 0)

-- not taken into custody (P01): arrested and taken into custody
#guard (mayRemoveVehicle {isAuthorizedOfficerOrEmployee := true, vehicleWithinTerritorialLimits := true, usedInSpeedContest := true, personArrested := true, personTakenIntoCustodyByPeaceOfficer := false} == 0)

-- neither arrested nor in custody (P01): both needed
#guard (mayRemoveVehicle {isAuthorizedOfficerOrEmployee := true, vehicleWithinTerritorialLimits := true, usedInSpeedContest := true, personArrested := false, personTakenIntoCustodyByPeaceOfficer := false} == 0)

-- all defaults (P01): nothing met
#guard (mayRemoveVehicle ({} : Case) == 0)

-- only speed contest (P01): other elements missing
#guard (mayRemoveVehicle {usedInSpeedContest := true} == 0)

-- authorized and within limits only (P01): no contest, no arrest
#guard (mayRemoveVehicle {isAuthorizedOfficerOrEmployee := true, vehicleWithinTerritorialLimits := true} == 0)

-- unauthorized and outside limits (P01): two elements missing
#guard (mayRemoveVehicle {isAuthorizedOfficerOrEmployee := false, vehicleWithinTerritorialLimits := false, usedInSpeedContest := true, personArrested := true, personTakenIntoCustodyByPeaceOfficer := true} == 0)

-- arrest without contest (P01): no contest and no custody
#guard (mayRemoveVehicle {isAuthorizedOfficerOrEmployee := true, vehicleWithinTerritorialLimits := true, usedInSpeedContest := false, personArrested := true, personTakenIntoCustodyByPeaceOfficer := false} == 0)

end CaliforniaLaw.VEH.S22651_6
