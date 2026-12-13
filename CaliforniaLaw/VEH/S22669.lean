/-!
# Vehicle Code § 22669

Status: **passed**

## The law

Stats. 1987, Ch. 1133, Sec. 4. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** (a) Any peace officer, as that term is defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, or any other employee of the state, county, or city designated by an agency or department of the state or the board of supervisors or city council to perform this function, in the territorial limits in which the officer or employee is authorized to act, who has reasonable grounds to believe that the vehicle has been abandoned, as determined pursuant to Section 22523, may remove the vehicle from a highway or from public or private property.

**P02** (b) Any person performing a franchise or contract awarded pursuant to subdivision (a) of Section 22710, may remove a vehicle from a highway or place to which it has been removed pursuant to subdivision (c) of Section 22654 or from public or private property, after a determination by a peace officer, as that term is defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, or other designated employee of the state, county, or city in which the vehicle is located that the vehicle is abandoned, as determined pursuant to Section 22523.

**P03** (c) A state, county, or city employee, other than a peace officer or employee of a sheriff’s department or a city police department, designated to remove vehicles pursuant to this section may do so only after he or she has mailed or personally delivered a written report identifying the vehicle and its location to the office of the Department of the California Highway
Patrol located nearest to the vehicle.

**P04** (d) Motor vehicles which are parked, resting, or otherwise immobilized on any highway or public right-of-way and which lack an engine, transmission, wheels, tires, doors, windshield, or any other part or equipment necessary to operate safely on the highways of this state, are hereby declared a hazard to public health, safety, and welfare and may be removed immediately upon discovery by a peace officer or other designated employee of the state, county, or city.
-/

/-!
## Choices made where the text is open

- P04: (d) is read as not requiring territorial limits or abandonment grounds, only officer/designated status, immobilization and a missing part. Confirm.
- P04: "highway or public right-of-way" is taken from the single header flag, not from the Place field.
- P03: the CHP report requirement is applied to removals under both (a) and (d) by an other public employee ("pursuant to this section").
- P03: a sheriff or police employee is treated as needing designation like other employees; the report is not required of them.
- P02: the contractor is not required to be within territorial limits, and the determination is accepted from the header flag without checking who made it.
- P01/P02: "abandoned, as determined pursuant to Section 22523" is taken as one yes/no from the header.
- P01: the header has no fact for "designated" being valid for the specific agency or place; I assume the one flag covers it.
- Whether a designated non-police state/county/city employee removing a hazardous stripped vehicle under (d) "immediately upon discovery" must still first send the (c) report to the CHP.
- Whether (d) removal requires the officer or employee to be within their territorial limits (stated in (a) only).
- Whether an officer under (a) may remove from a "place to which it has been removed under 22654(c)" (listed only in (b); such a place may itself be public or private property).
-/

/-!
## Points a checker marked as unclear or missing

- The P03 CHP-report precondition is applied to removals under (d) by other designated public employees. The words 'designated to remove vehicles pursuant to this section may do so only after' support that, but (d)'s 'removed immediately upon discovery' could be read as an exception.
- (d) removal is not limited to the remover's territorial limits. Only (a) states that limit.
- abandonmentDeterminationMade is one Bool. The facts cannot show that the (b) determination was made by someone other than a peace officer or a designated employee of the place where the vehicle is located.
-/

namespace CaliforniaLaw.VEH.S22669

/-- Who is removing the vehicle (P01-P04). -/
inductive Remover where
  /-- A peace officer as defined in Penal Code Chapter 4.5 of Title 3 of Part 2 (P01). -/
  | peaceOfficer
  /-- A non-peace-officer employee of a sheriff's department or city police department (P03). -/
  | sheriffOrPoliceDeptEmployee
  /-- Any other state, county or city employee (P01, P03). -/
  | otherPublicEmployee
  /-- A person performing a franchise or contract awarded under Section 22710(a) (P02). -/
  | towContractor
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Where the vehicle is now (P01, P02). -/
inductive Place where
  /-- On a highway. -/
  | highway
  /-- On public property other than a highway. -/
  | publicProperty
  /-- On private property. -/
  | privateProperty
  /-- At a place to which it was removed under Section 22654(c). -/
  | placeRemovedUnder22654c
  /-- Anywhere else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about removing a vehicle (P01-P04). -/
structure Case where
  /-- Who is removing the vehicle. -/
  remover : Remover := Remover.other
  /-- For an employee: designated by an agency or department of the state, or the board of supervisors or city council, to perform this function (P01). -/
  employeeDesignated : Bool := false
  /-- The remover is within the territorial limits where the officer or employee is authorized to act (P01). -/
  withinTerritorialLimits : Bool := false
  /-- Where the vehicle is (P01, P02). -/
  place : Place := Place.other
  /-- The officer or employee has reasonable grounds to believe the vehicle is abandoned, as determined under Section 22523; one yes/no (P01). -/
  reasonableGroundsAbandoned : Bool := false
  /-- A peace officer or designated state, county or city employee of the place where the vehicle is located has determined it is abandoned under Section 22523 (P02). -/
  abandonmentDeterminationMade : Bool := false
  /-- The employee has mailed or personally delivered a written report identifying the vehicle and its location to the nearest California Highway Patrol office (P03). -/
  reportSentToNearestCHP : Bool := false
  /-- The vehicle is parked, resting or otherwise immobilized on a highway or public right-of-way (P04). -/
  immobilizedOnHighwayOrPublicRightOfWay : Bool := false
  /-- The vehicle lacks an engine, transmission, wheels, tires, doors, windshield, or other part or equipment necessary to operate safely on the highways (P04). -/
  lacksPartNecessaryToOperateSafely : Bool := false
  deriving DecidableEq, Repr

-- A peace officer, or a designated employee (sheriff/police dept or other public employee).
def officerOrDesignated (c : Case) : Bool :=
  match c.remover with
  | Remover.peaceOfficer => true
  | Remover.sheriffOrPoliceDeptEmployee => c.employeeDesignated
  | Remover.otherPublicEmployee => c.employeeDesignated
  | _ => false

-- (a) "from a highway or from public or private property"
def placeForA (c : Case) : Bool :=
  c.place == Place.highway || c.place == Place.publicProperty || c.place == Place.privateProperty

-- (a) officer/designated employee, within limits, reasonable grounds, proper place.
def viaA (c : Case) : Bool :=
  officerOrDesignated c && c.withinTerritorialLimits && c.reasonableGroundsAbandoned && placeForA c

-- (b) contractor: "from a highway or place to which it has been removed pursuant to
-- subdivision (c) of Section 22654 or from public or private property, after a
-- determination ... that the vehicle is abandoned"
def viaB (c : Case) : Bool :=
  c.remover == Remover.towContractor && c.abandonmentDeterminationMade &&
    (placeForA c || c.place == Place.placeRemovedUnder22654c)

-- (d) "may be removed immediately upon discovery by a peace officer or other designated
-- employee" -- no abandonment grounds or territorial fact required by the text.
def viaD (c : Case) : Bool :=
  officerOrDesignated c && c.immobilizedOnHighwayOrPublicRightOfWay && c.lacksPartNecessaryToOperateSafely

-- (c) "A state, county, or city employee, other than a peace officer or employee of a
-- sheriff's department or a city police department ... may do so only after he or she has
-- mailed or personally delivered a written report ... to the ... California Highway Patrol"
def reportOk (c : Case) : Bool :=
  c.remover != Remover.otherPublicEmployee || c.reportSentToNearestCHP

/-- Whether this remover may remove the vehicle now under this section: 1 = may, 0 = may not. Does NOT cover towing/storage notice, liens or costs. -/
def mayRemoveVehicle (c : Case) : Nat :=
  if ((viaA c || viaD c) && reportOk c) || viaB c then 1 else 0

#guard mayRemoveVehicle ({} : Case) = 0
#guard mayRemoveVehicle { remover := Remover.peaceOfficer, withinTerritorialLimits := true, place := Place.highway, reasonableGroundsAbandoned := true } = 1
#guard mayRemoveVehicle { remover := Remover.peaceOfficer, withinTerritorialLimits := true, place := Place.highway } = 0
#guard mayRemoveVehicle { remover := Remover.peaceOfficer, place := Place.highway, reasonableGroundsAbandoned := true } = 0
#guard mayRemoveVehicle { remover := Remover.peaceOfficer, withinTerritorialLimits := true, place := Place.other, reasonableGroundsAbandoned := true } = 0
#guard mayRemoveVehicle { remover := Remover.sheriffOrPoliceDeptEmployee, withinTerritorialLimits := true, place := Place.privateProperty, reasonableGroundsAbandoned := true } = 0
#guard mayRemoveVehicle { remover := Remover.sheriffOrPoliceDeptEmployee, employeeDesignated := true, withinTerritorialLimits := true, place := Place.privateProperty, reasonableGroundsAbandoned := true } = 1
#guard mayRemoveVehicle { remover := Remover.otherPublicEmployee, employeeDesignated := true, withinTerritorialLimits := true, place := Place.publicProperty, reasonableGroundsAbandoned := true } = 0
#guard mayRemoveVehicle { remover := Remover.otherPublicEmployee, employeeDesignated := true, withinTerritorialLimits := true, place := Place.publicProperty, reasonableGroundsAbandoned := true, reportSentToNearestCHP := true } = 1
#guard mayRemoveVehicle { remover := Remover.towContractor, place := Place.placeRemovedUnder22654c, abandonmentDeterminationMade := true } = 1
#guard mayRemoveVehicle { remover := Remover.towContractor, place := Place.highway } = 0
#guard mayRemoveVehicle { remover := Remover.towContractor, place := Place.other, abandonmentDeterminationMade := true } = 0
#guard mayRemoveVehicle { remover := Remover.peaceOfficer, immobilizedOnHighwayOrPublicRightOfWay := true, lacksPartNecessaryToOperateSafely := true } = 1
#guard mayRemoveVehicle { remover := Remover.peaceOfficer, immobilizedOnHighwayOrPublicRightOfWay := true } = 0
#guard mayRemoveVehicle { remover := Remover.otherPublicEmployee, employeeDesignated := true, immobilizedOnHighwayOrPublicRightOfWay := true, lacksPartNecessaryToOperateSafely := true } = 0
#guard mayRemoveVehicle { remover := Remover.other, immobilizedOnHighwayOrPublicRightOfWay := true, lacksPartNecessaryToOperateSafely := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- officer, highway, grounds (P01): (a)
#guard (mayRemoveVehicle {remover := Remover.peaceOfficer, withinTerritorialLimits := true, place := Place.highway, reasonableGroundsAbandoned := true} == 1)

-- officer, private property (P01): (a) covers private property
#guard (mayRemoveVehicle {remover := Remover.peaceOfficer, withinTerritorialLimits := true, place := Place.privateProperty, reasonableGroundsAbandoned := true} == 1)

-- officer, public property (P01): (a) covers public property
#guard (mayRemoveVehicle {remover := Remover.peaceOfficer, withinTerritorialLimits := true, place := Place.publicProperty, reasonableGroundsAbandoned := true} == 1)

-- officer outside territory (P01): must be within territorial limits
#guard (mayRemoveVehicle {remover := Remover.peaceOfficer, place := Place.highway, reasonableGroundsAbandoned := true} == 0)

-- officer no grounds (P01): needs reasonable grounds
#guard (mayRemoveVehicle {remover := Remover.peaceOfficer, withinTerritorialLimits := true, place := Place.highway} == 0)

-- officer, other place (P01): not highway or public/private property
#guard (mayRemoveVehicle {remover := Remover.peaceOfficer, withinTerritorialLimits := true, place := Place.other, reasonableGroundsAbandoned := true} == 0)

-- designated other employee with report (P01 P03): (a) plus (c) report
#guard (mayRemoveVehicle {remover := Remover.otherPublicEmployee, employeeDesignated := true, withinTerritorialLimits := true, place := Place.publicProperty, reasonableGroundsAbandoned := true, reportSentToNearestCHP := true} == 1)

-- designated other employee no report (P01 P03): (c) requires report first
#guard (mayRemoveVehicle {remover := Remover.otherPublicEmployee, employeeDesignated := true, withinTerritorialLimits := true, place := Place.publicProperty, reasonableGroundsAbandoned := true} == 0)

-- undesignated employee (P01): must be designated
#guard (mayRemoveVehicle {remover := Remover.otherPublicEmployee, withinTerritorialLimits := true, place := Place.highway, reasonableGroundsAbandoned := true, reportSentToNearestCHP := true} == 0)

-- sheriff dept employee designated, no report (P01 P03): (c) report not required for sheriff/police employees
#guard (mayRemoveVehicle {remover := Remover.sheriffOrPoliceDeptEmployee, employeeDesignated := true, withinTerritorialLimits := true, place := Place.highway, reasonableGroundsAbandoned := true} == 1)

-- sheriff dept employee not designated (P01): non-officer employee must be designated
#guard (mayRemoveVehicle {remover := Remover.sheriffOrPoliceDeptEmployee, withinTerritorialLimits := true, place := Place.highway, reasonableGroundsAbandoned := true} == 0)

-- tow contractor highway after determination (P02): (b)
#guard (mayRemoveVehicle {remover := Remover.towContractor, place := Place.highway, abandonmentDeterminationMade := true} == 1)

-- tow contractor 22654(c) place (P02): (b) covers place removed under 22654(c)
#guard (mayRemoveVehicle {remover := Remover.towContractor, place := Place.placeRemovedUnder22654c, abandonmentDeterminationMade := true} == 1)

-- tow contractor private no determination (P02): needs determination by officer or employee
#guard (mayRemoveVehicle {remover := Remover.towContractor, place := Place.privateProperty, reasonableGroundsAbandoned := true} == 0)

-- tow contractor other place (P02): place not listed
#guard (mayRemoveVehicle {remover := Remover.towContractor, place := Place.other, abandonmentDeterminationMade := true} == 0)

-- random person (P01 P02): not an authorized remover
#guard (mayRemoveVehicle {remover := Remover.other, employeeDesignated := true, withinTerritorialLimits := true, place := Place.highway, reasonableGroundsAbandoned := true, abandonmentDeterminationMade := true, reportSentToNearestCHP := true} == 0)

-- officer, stripped vehicle on highway (P04): (d) immediate removal without abandonment grounds
#guard (mayRemoveVehicle {remover := Remover.peaceOfficer, withinTerritorialLimits := true, place := Place.highway, immobilizedOnHighwayOrPublicRightOfWay := true, lacksPartNecessaryToOperateSafely := true} == 1)

-- officer, immobilized but complete (P04): (d) needs missing part; no abandonment grounds
#guard (mayRemoveVehicle {remover := Remover.peaceOfficer, withinTerritorialLimits := true, place := Place.highway, immobilizedOnHighwayOrPublicRightOfWay := true} == 0)

-- sheriff employee designated, stripped vehicle (P04): (d) designated employee
#guard (mayRemoveVehicle {remover := Remover.sheriffOrPoliceDeptEmployee, employeeDesignated := true, withinTerritorialLimits := true, place := Place.highway, immobilizedOnHighwayOrPublicRightOfWay := true, lacksPartNecessaryToOperateSafely := true} == 1)

-- tow contractor, stripped vehicle, no determination (P02 P04): (d) only for officers/designated employees
#guard (mayRemoveVehicle {remover := Remover.towContractor, place := Place.highway, immobilizedOnHighwayOrPublicRightOfWay := true, lacksPartNecessaryToOperateSafely := true} == 0)

end CaliforniaLaw.VEH.S22669
