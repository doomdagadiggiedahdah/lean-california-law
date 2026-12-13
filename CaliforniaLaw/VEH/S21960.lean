/-!
# Vehicle Code § 21960

Status: **passed**

## The law

Stats. 2015, Ch. 777, Sec. 4 (AB 604, 2015-16 session). In force from 2016-01-01.

**P01** (a) The Department of Transportation and local authorities, by order, ordinance, or resolution, with respect to freeways, expressways, or designated portions thereof under their respective jurisdictions, to which vehicle access is completely or partially controlled, may prohibit or restrict the use of the freeways, expressways, or any portion thereof by pedestrians, bicycles or other nonmotorized traffic or by any person operating a motor-driven cycle, motorized bicycle, motorized scooter, or electrically motorized board.

**P02** A prohibition or restriction pertaining to bicycles, motor-driven cycles, motorized scooters, or electrically motorized boards shall be deemed to include motorized bicycles.

**P03** A person shall not operate a motorized bicycle wherever that prohibition or restriction is in force.

**P04** Notwithstanding any order, ordinance, or resolution to the contrary, the driver or passengers of a disabled vehicle
stopped on a freeway or expressway may walk to the nearest exit, in either direction, on that side of the freeway or expressway upon which the vehicle is disabled, from which telephone or motor vehicle repair services are available.

**P05** (b) The prohibitory regulation authorized by subdivision (a) shall be effective when appropriate signs giving notice thereof are erected upon any freeway or expressway and the approaches thereto.

**P06** If any portion of a county freeway or expressway is contained within the limits of a city within the county, the county may erect signs on that portion as required under this subdivision if the ordinance has been approved by the city pursuant to subdivision (b) of Section 1730 of the Streets and Highways Code.

**P07** (c) No ordinance or resolution of local authorities shall apply to any state highway until the proposed ordinance or resolution has been presented to,
and approved in writing by, the Department of Transportation.

**P08** (d) An ordinance or resolution adopted under this section on or after January 1, 2005, to prohibit pedestrian access to a county freeway or expressway shall not be effective unless it is supported by a finding by the local authority that the freeway or expressway does not have pedestrian facilities and pedestrian use would pose a safety risk to the pedestrian.
-/

/-!
## Choices made where the text is open

- P05 "shall be effective when appropriate signs ... are erected": read as signs being necessary (and sufficient together with the other conditions). Could also be read only as sufficient.
- P06 "as required under this subdivision": the text does not say what signs are required. I read it as: a county prohibition on a portion inside a city is effective only if the city approved under S&HC 1730(b).
- P08 "prohibit pedestrian access": I applied it only to a pedestrian user and only to local (non-Caltrans) adopters on a county facility. Does it also cover other nonmotorized traffic?
- P04 exception: I applied it to anyone fitting the header fact, whatever their user kind (it would mainly matter for pedestrians).
- P01 lists the users who may be restricted; a user of kind "other" is treated as never covered. Is that right?
- P02 deems motorized bicycles included in a ban on bicycles, motor-driven cycles, motorized scooters or boards. I did not let a motorized-bicycle ban cover a plain bicycle.
- P07 applies to local ordinances or resolutions on a state highway; Caltrans's own orders need no approval. Plain reading.
- A ban naming only `other` (ordinary motor vehicles): the section does not authorize it, but whether the function should treat it as "in force" is not addressed.
- County ban on a county facility where `isCountyFacility` is false or the adopter is a city: how P06 and P08 apply to non-county adopters.
- A pedestrian on a P08 county ban who is also walking from a disabled vehicle is covered by P04; other combinations of P04 with non-pedestrian users are not addressed.
-/

/-!
## Points a checker marked as unclear or missing

- P08 speaks of ordinances 'to prohibit pedestrian access'; the code applies the finding requirement to any pedestrian prohibition or restriction named. Defensible since namedKinds does not distinguish prohibition from restriction.
- P05 makes the 'prohibitory regulation' effective upon signs; the code also requires signs for mere restrictions. Fair reading.
- namedKinds cannot express a ban phrased as 'nonmotorized traffic' generally covering bicycles and pedestrians; otherNonmotorized is a separate kind.
- P04's conditions (nearest exit, same side, services available) are folded into one Boolean disabledVehicleWalkToExit.
-/

namespace CaliforniaLaw.VEH.S21960

/-- Who or what is using the freeway (VEH 21960). -/
inductive UserKind where
  /-- A pedestrian. -/
  | pedestrian
  /-- A bicycle. -/
  | bicycle
  /-- Other nonmotorized traffic. -/
  | otherNonmotorized
  /-- A motor-driven cycle. -/
  | motorDrivenCycle
  /-- A motorized bicycle. -/
  | motorizedBicycle
  /-- A motorized scooter. -/
  | motorizedScooter
  /-- An electrically motorized board. -/
  | electricallyMotorizedBoard
  /-- Anything else (e.g. ordinary motor vehicle). -/
  | other
  deriving DecidableEq, Repr

/-- Who adopted the prohibition. -/
inductive Adopter where
  /-- The Department of Transportation. -/
  | caltrans
  /-- A county. -/
  | county
  /-- A city or other local authority. -/
  | otherLocalAuthority
  deriving DecidableEq, Repr

/-- Facts about one prohibition and one user of a freeway or expressway (VEH 21960). -/
structure Case where
  /-- The kind of user (P01, P02). -/
  user : UserKind := UserKind.other
  /-- The facility is a freeway or expressway to which vehicle access is completely or partially controlled (P01). -/
  accessControlled : Bool := true
  /-- Who adopted the order, ordinance or resolution (P01). -/
  adopter : Adopter := Adopter.caltrans
  /-- The facility is under the adopter's own jurisdiction (P01). -/
  facilityUnderAdopterJurisdiction : Bool := true
  /-- Kinds of user LITERALLY named in the adopted order, ordinance or resolution as prohibited or restricted; empty if none was adopted. Do not apply any deeming rule here: a bicycle ban lists only `bicycle` (P01, P02). -/
  namedKinds : List UserKind := []
  /-- Appropriate signs giving notice were erected on the freeway or expressway and approaches (P05). -/
  signsErected : Bool := false
  /-- A county freeway or expressway portion on which the signs were put lies inside a city's limits (P06). -/
  portionInsideCity : Bool := false
  /-- The city approved the ordinance under Streets and Highways Code 1730(b) (P06). Only matters when portionInsideCity is true. -/
  cityApprovedUnder1730b : Bool := false
  /-- The facility is a state highway (P07). -/
  isStateHighway : Bool := false
  /-- A local ordinance or resolution was presented to and approved in writing by Caltrans (P07). -/
  caltransApprovedInWriting : Bool := false
  /-- The ordinance or resolution was adopted on or after January 1, 2005 (P08). -/
  adoptedOnOrAfter2005 : Bool := true
  /-- The facility is a county freeway or expressway (P08). -/
  isCountyFacility : Bool := false
  /-- The local authority made a finding that the facility has no pedestrian facilities and pedestrian use would pose a safety risk to the pedestrian (P08). -/
  safetyFindingMade : Bool := false
  /-- The person is the driver or passenger of a disabled vehicle stopped on the freeway or expressway, walking to the nearest exit with phone or repair services, in either direction on the side where the vehicle is disabled (P04). -/
  disabledVehicleWalkToExit : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the order literally names this kind. -/
def isNamed (c : Case) (k : UserKind) : Bool := c.namedKinds.contains k

/-- Helper: the adopter is a local authority (not Caltrans). -/
def adopterIsLocal (c : Case) : Bool :=
  match c.adopter with
  | Adopter.caltrans => false
  | _ => true

/- Helper for P01/P02: the user is covered by what was named.
   "A prohibition or restriction pertaining to bicycles, motor-driven cycles, motorized scooters, or electrically motorized boards shall be deemed to include motorized bicycles."
   A user of kind `other` (ordinary vehicle) cannot be restricted under this section (P01 lists the users). -/
def userCovered (c : Case) : Bool :=
  match c.user with
  | UserKind.other => false
  | UserKind.motorizedBicycle =>
      isNamed c UserKind.motorizedBicycle || isNamed c UserKind.bicycle ||
      isNamed c UserKind.motorDrivenCycle || isNamed c UserKind.motorizedScooter ||
      isNamed c UserKind.electricallyMotorizedBoard
  | k => isNamed c k

/-- True iff a prohibition or restriction is in force against this user: adopted by an authority with jurisdiction, covering the user (a named bicycle, motor-driven cycle, scooter or electric board ban is deemed to include motorized bicycles, P02), signs erected (county signs inside a city only with city approval, P06), Caltrans written approval if local and a state highway (P07), the P08 finding for a pedestrian ban on a county facility adopted from 2005, and the disabled vehicle walking exception (P04) not applying. Does not cover penalties. -/
/- P01 "The Department of Transportation and local authorities, by order, ordinance, or resolution, with respect to freeways, expressways ... under their respective jurisdictions, to which vehicle access is completely or partially controlled, may prohibit or restrict ..."
   P03 "A person shall not operate a motorized bicycle wherever that prohibition or restriction is in force."
   P04 "Notwithstanding any order, ordinance, or resolution to the contrary, the driver or passengers of a disabled vehicle stopped on a freeway or expressway may walk to the nearest exit ..."
   P05 "The prohibitory regulation ... shall be effective when appropriate signs giving notice thereof are erected" (read as necessary).
   P06 "... the county may erect signs on that portion ... if the ordinance has been approved by the city" (read as: county signs inside a city count only with city approval).
   P07 "No ordinance or resolution of local authorities shall apply to any state highway until ... approved in writing, by the Department of Transportation."
   P08 "... on or after January 1, 2005, to prohibit pedestrian access to a county freeway or expressway shall not be effective unless it is supported by a finding ..." -/
def prohibitionInForce (c : Case) : Bool :=
  c.accessControlled &&
  c.facilityUnderAdopterJurisdiction &&
  userCovered c &&
  c.signsErected &&
  (!(c.adopter == Adopter.county && c.portionInsideCity) || c.cityApprovedUnder1730b) &&
  (!(adopterIsLocal c && c.isStateHighway) || c.caltransApprovedInWriting) &&
  (!(adopterIsLocal c && c.user == UserKind.pedestrian && c.isCountyFacility && c.adoptedOnOrAfter2005)
    || c.safetyFindingMade) &&
  !c.disabledVehicleWalkToExit

#guard prohibitionInForce { user := .bicycle, namedKinds := [.bicycle], signsErected := true }
#guard !prohibitionInForce { user := .bicycle, namedKinds := [.bicycle], signsErected := false }
#guard !prohibitionInForce { user := .bicycle, namedKinds := [], signsErected := true }
#guard prohibitionInForce { user := .motorizedBicycle, namedKinds := [.bicycle], signsErected := true }
#guard prohibitionInForce { user := .motorizedBicycle, namedKinds := [.electricallyMotorizedBoard], signsErected := true }
#guard !prohibitionInForce { user := .motorizedBicycle, namedKinds := [.pedestrian], signsErected := true }
#guard !prohibitionInForce { user := .bicycle, namedKinds := [.motorizedBicycle], signsErected := true }
#guard !prohibitionInForce { user := .pedestrian, namedKinds := [.pedestrian], signsErected := true, adopter := .county, isCountyFacility := true }
#guard prohibitionInForce { user := .pedestrian, namedKinds := [.pedestrian], signsErected := true, adopter := .county, isCountyFacility := true, safetyFindingMade := true }
#guard prohibitionInForce { user := .pedestrian, namedKinds := [.pedestrian], signsErected := true, adopter := .county, isCountyFacility := true, adoptedOnOrAfter2005 := false }
#guard !prohibitionInForce { user := .bicycle, namedKinds := [.bicycle], signsErected := true, adopter := .county, portionInsideCity := true }
#guard prohibitionInForce { user := .bicycle, namedKinds := [.bicycle], signsErected := true, adopter := .county, portionInsideCity := true, cityApprovedUnder1730b := true }
#guard !prohibitionInForce { user := .bicycle, namedKinds := [.bicycle], signsErected := true, adopter := .otherLocalAuthority, isStateHighway := true }
#guard prohibitionInForce { user := .bicycle, namedKinds := [.bicycle], signsErected := true, adopter := .otherLocalAuthority, isStateHighway := true, caltransApprovedInWriting := true }
#guard !prohibitionInForce { user := .pedestrian, namedKinds := [.pedestrian], signsErected := true, disabledVehicleWalkToExit := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Caltrans bicycle ban with signs (P01 P05): authorized ban, signs erected
#guard (prohibitionInForce {user := .bicycle, namedKinds := [.bicycle], signsErected := true} == true)

-- bicycle ban, no signs (P05): effective only when signs erected
#guard (prohibitionInForce {user := .bicycle, namedKinds := [.bicycle], signsErected := false} == false)

-- no ban adopted (P01): nothing adopted
#guard (prohibitionInForce {user := .bicycle, namedKinds := [], signsErected := true} == false)

-- bicycle ban covers motorized bicycle (P02 P03): deemed to include motorized bicycles
#guard (prohibitionInForce {user := .motorizedBicycle, namedKinds := [.bicycle], signsErected := true} == true)

-- motor-driven cycle ban covers motorized bicycle (P02): deemed to include
#guard (prohibitionInForce {user := .motorizedBicycle, namedKinds := [.motorDrivenCycle], signsErected := true} == true)

-- scooter ban covers motorized bicycle (P02): deemed to include
#guard (prohibitionInForce {user := .motorizedBicycle, namedKinds := [.motorizedScooter], signsErected := true} == true)

-- board ban covers motorized bicycle (P02): deemed to include
#guard (prohibitionInForce {user := .motorizedBicycle, namedKinds := [.electricallyMotorizedBoard], signsErected := true} == true)

-- pedestrian ban does not cover motorized bicycle (P02): pedestrian ban not in deeming list
#guard (prohibitionInForce {user := .motorizedBicycle, namedKinds := [.pedestrian], signsErected := true} == false)

-- motorized bicycle ban does not cover bicycle (P02): deeming runs one way
#guard (prohibitionInForce {user := .bicycle, namedKinds := [.motorizedBicycle], signsErected := true} == false)

-- bicycle ban does not cover pedestrian (P01): user not covered
#guard (prohibitionInForce {user := .pedestrian, namedKinds := [.bicycle], signsErected := true} == false)

-- facility not access controlled (P01): only access-controlled freeways/expressways
#guard (prohibitionInForce {user := .bicycle, accessControlled := false, namedKinds := [.bicycle], signsErected := true} == false)

-- not under adopter's jurisdiction (P01): respective jurisdictions
#guard (prohibitionInForce {user := .bicycle, facilityUnderAdopterJurisdiction := false, namedKinds := [.bicycle], signsErected := true} == false)

-- county signs inside city, no approval (P06): county may erect signs in city only with approval
#guard (prohibitionInForce {user := .bicycle, adopter := .county, isCountyFacility := true, namedKinds := [.bicycle], signsErected := true, portionInsideCity := true, cityApprovedUnder1730b := false} == false)

-- county signs inside city, approved (P06): approved by city
#guard (prohibitionInForce {user := .bicycle, adopter := .county, isCountyFacility := true, namedKinds := [.bicycle], signsErected := true, portionInsideCity := true, cityApprovedUnder1730b := true} == true)

-- local ban on state highway, no Caltrans approval (P07): needs Caltrans written approval
#guard (prohibitionInForce {user := .bicycle, adopter := .otherLocalAuthority, isStateHighway := true, caltransApprovedInWriting := false, namedKinds := [.bicycle], signsErected := true} == false)

-- local ban on state highway, approved (P07): approved in writing
#guard (prohibitionInForce {user := .bicycle, adopter := .otherLocalAuthority, isStateHighway := true, caltransApprovedInWriting := true, namedKinds := [.bicycle], signsErected := true} == true)

-- county pedestrian ban after 2005, no finding (P08): finding required
#guard (prohibitionInForce {user := .pedestrian, adopter := .county, isCountyFacility := true, adoptedOnOrAfter2005 := true, safetyFindingMade := false, namedKinds := [.pedestrian], signsErected := true} == false)

-- county pedestrian ban after 2005, finding (P08): finding made
#guard (prohibitionInForce {user := .pedestrian, adopter := .county, isCountyFacility := true, adoptedOnOrAfter2005 := true, safetyFindingMade := true, namedKinds := [.pedestrian], signsErected := true} == true)

-- county pedestrian ban before 2005, no finding (P08): P08 only for ordinances on or after 2005
#guard (prohibitionInForce {user := .pedestrian, adopter := .county, isCountyFacility := true, adoptedOnOrAfter2005 := false, safetyFindingMade := false, namedKinds := [.pedestrian], signsErected := true} == true)

-- county bicycle ban after 2005, no finding (P08): finding only for pedestrian bans
#guard (prohibitionInForce {user := .bicycle, adopter := .county, isCountyFacility := true, adoptedOnOrAfter2005 := true, safetyFindingMade := false, namedKinds := [.bicycle], signsErected := true} == true)

-- Caltrans pedestrian ban, no finding (P01 P08): P08 applies to local county ordinances
#guard (prohibitionInForce {user := .pedestrian, adopter := .caltrans, namedKinds := [.pedestrian], signsErected := true} == true)

-- disabled vehicle occupant walking to exit (P04): may walk notwithstanding any order
#guard (prohibitionInForce {user := .pedestrian, adopter := .caltrans, namedKinds := [.pedestrian], signsErected := true, disabledVehicleWalkToExit := true} == false)

end CaliforniaLaw.VEH.S21960
