/-!
# Vehicle Code § 22651.05

Status: **passed**

## The law

Stats. 2013, Ch. 605, Sec. 51 (SB 752, 2013-14 session). In force from 2014-01-01.

**P01** (a) A trained volunteer of a state or local law enforcement agency, who is engaged in directing traffic or enforcing parking laws and regulations, of a city, county, or jurisdiction of a state agency in which a vehicle is located, may remove or authorize the removal of a vehicle located within the territorial limits in which an officer or employee of that agency may act, under any of the following circumstances:

**P02** (1) When a vehicle is parked or left standing upon a highway for 72 or more consecutive hours in violation of a local ordinance authorizing the removal.

**P03** (2) When a vehicle is illegally parked or left standing on a highway in violation of a local
ordinance forbidding standing or parking and the use of a highway, or a portion thereof, is necessary for the cleaning, repair, or construction of the highway, or for the installation of underground utilities, and signs giving notice that the vehicle may be removed are erected or placed at least 24 hours prior to the removal by local authorities pursuant to the ordinance.

**P04** (3) Wherever the use of the highway, or a portion thereof, is authorized by local authorities for a purpose other than the normal flow of traffic or for the movement of equipment, articles, or structures of unusual size, and the parking of a vehicle would prohibit or interfere with that use or movement, and signs giving notice that the vehicle may be removed are erected or placed at least 24 hours prior to the removal by local authorities pursuant to the ordinance.

**P05** (4) Whenever a vehicle is parked or left
standing where local authorities, by resolution or ordinance, have prohibited parking and have authorized the removal of vehicles.

**P06** A vehicle may not be removed unless signs are posted giving notice of the removal.

**P07** (5) Whenever a vehicle is parked for more than 24 hours on a portion of highway that is located within the boundaries of a common interest development, as defined in Section 4100 or 6534 of the Civil Code, and signs, as required by Section 22658.2, have been posted on that portion of highway providing notice to drivers that vehicles parked thereon for more than 24 hours will be removed at the owner’s expense, pursuant to a resolution or ordinance adopted by the local authority.

**P08** (b) The provisions of this chapter that apply to a vehicle removed pursuant to Section 22651 apply to a vehicle removed pursuant to subdivision (a).

**P09** (c) For purposes of subdivision (a), a “trained volunteer” is a person who, of his or her own free will, provides services, without any financial gain, to a local or state law enforcement agency, and who is duly trained and certified to remove a vehicle by a local or state law enforcement agency.
-/

/-!
## Choices made where the text is open

- P06 "A vehicle may not be removed unless signs are posted giving notice of the removal" sits under (a)(4). I read it as limiting (a)(4) only. Does it apply to all five grounds? If so, signsPosted would be needed for (1) and the others too.
- (a)(1) "72 or more" is read as hours >= 72; (a)(5) "more than 24 hours" as hours > 24; "at least 24 hours prior" in (2) and (3) as >= 24.
- (a)(1) does not require signs; (a)(5) requires the Section 22658.2 signs (the header's commonInterestSignsPosted), which I treat as covering the "resolution or ordinance" condition too.
- In (a)(2) and (a)(3), "by local authorities pursuant to the ordinance" is not separately modelled.
- The header has no field saying the vehicle is on a highway or that the local ordinance is of the agency's own jurisdiction. I assume both.
- Whether the P06 sign requirement ("A vehicle may not be removed unless signs are posted") applies only to ground (a)(4) or to every ground.
-/

/-!
## Points a checker marked as unclear or missing

- P06 ('A vehicle may not be removed unless signs are posted giving notice of the removal') sits inside paragraph (4). The code applies it only to ground (4). That is a fair structural reading; paragraphs (2), (3) and (5) carry their own sign requirements.
- hoursParked is in whole hours. A vehicle parked 24.5 hours in a common interest development has been parked 'more than 24 hours' (P07), but it can only be entered as 24, which the code rejects. Sign lead times (P03, P04) have the same granularity problem near the 24-hour mark.
- there is no field for whether the vehicle is 'upon a highway' (P02, P03) or whether the parking violates a local ordinance 'authorizing the removal' in (1), beyond ordinanceAuthorizesRemoval. Being on a highway is assumed.
- P01's condition that the volunteer is directing traffic or enforcing parking 'of a city, county, or jurisdiction of a state agency in which a vehicle is located' is approximated by the two flags directingTrafficOrEnforcingParking and withinAgencyTerritory.
-/

namespace CaliforniaLaw.VEH.S22651_05

/-- Which kind of removal circumstance is claimed (P02-P05, P07). -/
inductive Ground where
  /-- (a)(1) P02: parked or left standing on a highway 72+ consecutive hours, in violation of a local ordinance authorizing removal. -/
  | longParked
  /-- (a)(2) P03: illegally parked in violation of an ordinance forbidding standing/parking, while the highway is needed for cleaning, repair, construction or underground utilities. -/
  | highwayWork
  /-- (a)(3) P04: highway use authorized by local authorities for a purpose other than normal traffic flow or for moving oversize items, and the vehicle would interfere. -/
  | specialUse
  /-- (a)(4) P05: parked where local authorities by resolution or ordinance prohibited parking and authorized removal. -/
  | prohibitedParking
  /-- (a)(5) P07: parked more than 24 hours on a highway portion inside a common interest development. -/
  | commonInterest
  deriving DecidableEq, Repr

/-- Facts about one proposed removal of a vehicle by a volunteer. -/
structure Case where
  /-- Which circumstance of subdivision (a) is relied on. -/
  ground : Ground := Ground.prohibitedParking
  /-- Person acts of own free will in providing services (P09). -/
  volunteerFreeWill : Bool := false
  /-- Person provides services without any financial gain (P09). -/
  noFinancialGain : Bool := false
  /-- Person provides services to a local or state law enforcement agency (P01, P09). -/
  servesAgency : Bool := false
  /-- Person is duly trained and certified by a local or state law enforcement agency to remove vehicles (P09). -/
  trainedAndCertified : Bool := false
  /-- Volunteer is engaged in directing traffic or enforcing parking laws and regulations (P01). -/
  directingTrafficOrEnforcingParking : Bool := false
  /-- Vehicle is within the territorial limits where an officer or employee of that agency may act (P01). -/
  withinAgencyTerritory : Bool := false
  /-- Whole hours the vehicle has been parked/left standing, consecutive (P02, P07). -/
  hoursParked : Nat := 0
  /-- A local ordinance authorizes removal for the violation (P02). -/
  ordinanceAuthorizesRemoval : Bool := false
  /-- Parking is forbidden by a local ordinance and the vehicle is illegally parked (P03). -/
  parkingForbiddenByOrdinance : Bool := false
  /-- Highway is needed for cleaning, repair, construction or utility installation (P03). -/
  highwayNeededForWork : Bool := false
  /-- Local authorities authorized a non-traffic or oversize-movement use of the highway and the vehicle would prohibit or interfere with it (P04). -/
  vehicleInterferesWithAuthorizedUse : Bool := false
  /-- Whole hours before removal that signs giving notice of removal were erected or placed; 0 if none (P03, P04, P06). -/
  hoursSignsPostedBeforeRemoval : Nat := 0
  /-- Local authorities by resolution or ordinance prohibited parking at the spot and authorized removal (P05). -/
  resolutionProhibitsAndAuthorizesRemoval : Bool := false
  /-- The highway portion is inside a common interest development as defined in Civil Code 4100 or 6534 (P07). -/
  inCommonInterestDevelopment : Bool := false
  /-- Signs required by Section 22658.2 were posted on that portion warning that vehicles parked over 24 hours will be removed at owner's expense, under a local resolution or ordinance (P07). -/
  commonInterestSignsPosted : Bool := false
  /-- Signs giving notice of the removal are posted (P06). -/
  signsPosted : Bool := false
  deriving DecidableEq, Repr

/-- Helper: "a 'trained volunteer' is a person who, of his or her own free will, provides services,
without any financial gain, to a local or state law enforcement agency, and who is duly trained and
certified to remove a vehicle by a local or state law enforcement agency." All four elements needed. -/
def isTrainedVolunteer (c : Case) : Bool :=
  c.volunteerFreeWill && c.noFinancialGain && c.servesAgency && c.trainedAndCertified

/-- Helper: the circumstance of (a)(1) to (a)(5) that is relied on is met.
(1) "72 or more consecutive hours in violation of a local ordinance authorizing the removal"
(2) forbidden parking, highway needed for work, "signs ... at least 24 hours prior to the removal"
(3) authorized other use, interference, signs at least 24 hours before
(4) "prohibited parking and have authorized the removal"; "A vehicle may not be removed unless signs
    are posted giving notice of the removal." (read as applying to (4) only; see the open points above)
(5) "more than 24 hours" in a common interest development with required signs posted. -/
def groundHolds (c : Case) : Bool :=
  match c.ground with
  | Ground.longParked => decide (c.hoursParked ≥ 72) && c.ordinanceAuthorizesRemoval
  | Ground.highwayWork =>
      c.parkingForbiddenByOrdinance && c.highwayNeededForWork && decide (c.hoursSignsPostedBeforeRemoval ≥ 24)
  | Ground.specialUse =>
      c.vehicleInterferesWithAuthorizedUse && decide (c.hoursSignsPostedBeforeRemoval ≥ 24)
  | Ground.prohibitedParking => c.resolutionProhibitsAndAuthorizesRemoval && c.signsPosted
  | Ground.commonInterest =>
      c.inCommonInterestDevelopment && decide (c.hoursParked > 24) && c.commonInterestSignsPosted

/-- True if the volunteer may remove or authorize removal of the vehicle under subdivision (a). Does NOT cover the effects of Section 22651 provisions (P08), fees, or storage. -/
-- "A trained volunteer ..., who is engaged in directing traffic or enforcing parking laws and
-- regulations, ... may remove or authorize the removal of a vehicle located within the territorial
-- limits in which an officer or employee of that agency may act, under any of the following circumstances"
def volunteerMayRemove (c : Case) : Bool :=
  isTrainedVolunteer c && c.directingTrafficOrEnforcingParking && c.withinAgencyTerritory && groundHolds c

/-- Test helper: a qualified volunteer in the right place; the ground is set per test. -/
def vol : Case :=
  { volunteerFreeWill := true, noFinancialGain := true, servesAgency := true, trainedAndCertified := true,
    directingTrafficOrEnforcingParking := true, withinAgencyTerritory := true }

#guard volunteerMayRemove { vol with ground := .longParked, hoursParked := 72, ordinanceAuthorizesRemoval := true } == true
#guard volunteerMayRemove { vol with ground := .longParked, hoursParked := 71, ordinanceAuthorizesRemoval := true } == false
#guard volunteerMayRemove { vol with ground := .longParked, hoursParked := 80, ordinanceAuthorizesRemoval := false } == false
#guard volunteerMayRemove { vol with ground := .highwayWork, parkingForbiddenByOrdinance := true, highwayNeededForWork := true, hoursSignsPostedBeforeRemoval := 24 } == true
#guard volunteerMayRemove { vol with ground := .highwayWork, parkingForbiddenByOrdinance := true, highwayNeededForWork := true, hoursSignsPostedBeforeRemoval := 23 } == false
#guard volunteerMayRemove { vol with ground := .specialUse, vehicleInterferesWithAuthorizedUse := true, hoursSignsPostedBeforeRemoval := 24 } == true
#guard volunteerMayRemove { vol with ground := .specialUse, vehicleInterferesWithAuthorizedUse := true, hoursSignsPostedBeforeRemoval := 0 } == false
#guard volunteerMayRemove { vol with ground := .prohibitedParking, resolutionProhibitsAndAuthorizesRemoval := true, signsPosted := true } == true
#guard volunteerMayRemove { vol with ground := .prohibitedParking, resolutionProhibitsAndAuthorizesRemoval := true, signsPosted := false } == false
#guard volunteerMayRemove { vol with ground := .commonInterest, inCommonInterestDevelopment := true, hoursParked := 25, commonInterestSignsPosted := true } == true
#guard volunteerMayRemove { vol with ground := .commonInterest, inCommonInterestDevelopment := true, hoursParked := 24, commonInterestSignsPosted := true } == false
#guard volunteerMayRemove { vol with ground := .commonInterest, inCommonInterestDevelopment := true, hoursParked := 25, commonInterestSignsPosted := false } == false
#guard volunteerMayRemove { vol with ground := .prohibitedParking, resolutionProhibitsAndAuthorizesRemoval := true, signsPosted := true, noFinancialGain := false } == false
#guard volunteerMayRemove { vol with ground := .prohibitedParking, resolutionProhibitsAndAuthorizesRemoval := true, signsPosted := true, withinAgencyTerritory := false } == false
#guard volunteerMayRemove { vol with ground := .prohibitedParking, resolutionProhibitsAndAuthorizesRemoval := true, signsPosted := true, trainedAndCertified := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- long parked 72 hours (P01 P02 P09): 72 or more hours
#guard (volunteerMayRemove {ground := Ground.longParked, volunteerFreeWill := true, noFinancialGain := true, servesAgency := true, trainedAndCertified := true, directingTrafficOrEnforcingParking := true, withinAgencyTerritory := true, signsPosted := true, hoursParked := 72, ordinanceAuthorizesRemoval := true} == true)

-- long parked 71 hours (P02): under 72 hours
#guard (volunteerMayRemove {ground := Ground.longParked, volunteerFreeWill := true, noFinancialGain := true, servesAgency := true, trainedAndCertified := true, directingTrafficOrEnforcingParking := true, withinAgencyTerritory := true, signsPosted := true, hoursParked := 71, ordinanceAuthorizesRemoval := true} == false)

-- long parked 73 hours (P02): over 72 hours
#guard (volunteerMayRemove {ground := Ground.longParked, volunteerFreeWill := true, noFinancialGain := true, servesAgency := true, trainedAndCertified := true, directingTrafficOrEnforcingParking := true, withinAgencyTerritory := true, signsPosted := true, hoursParked := 73, ordinanceAuthorizesRemoval := true} == true)

-- long parked no ordinance (P02): must violate ordinance authorizing removal
#guard (volunteerMayRemove {ground := Ground.longParked, volunteerFreeWill := true, noFinancialGain := true, servesAgency := true, trainedAndCertified := true, directingTrafficOrEnforcingParking := true, withinAgencyTerritory := true, signsPosted := true, hoursParked := 100, ordinanceAuthorizesRemoval := false} == false)

-- highway work signs 24h (P03): signs at least 24 hours prior
#guard (volunteerMayRemove {ground := Ground.highwayWork, volunteerFreeWill := true, noFinancialGain := true, servesAgency := true, trainedAndCertified := true, directingTrafficOrEnforcingParking := true, withinAgencyTerritory := true, signsPosted := true, parkingForbiddenByOrdinance := true, highwayNeededForWork := true, hoursSignsPostedBeforeRemoval := 24} == true)

-- highway work signs 23h (P03): less than 24 hours
#guard (volunteerMayRemove {ground := Ground.highwayWork, volunteerFreeWill := true, noFinancialGain := true, servesAgency := true, trainedAndCertified := true, directingTrafficOrEnforcingParking := true, withinAgencyTerritory := true, signsPosted := true, parkingForbiddenByOrdinance := true, highwayNeededForWork := true, hoursSignsPostedBeforeRemoval := 23} == false)

-- highway work not needed (P03): highway must be needed for work
#guard (volunteerMayRemove {ground := Ground.highwayWork, volunteerFreeWill := true, noFinancialGain := true, servesAgency := true, trainedAndCertified := true, directingTrafficOrEnforcingParking := true, withinAgencyTerritory := true, signsPosted := true, parkingForbiddenByOrdinance := true, highwayNeededForWork := false, hoursSignsPostedBeforeRemoval := 48} == false)

-- highway work parking not forbidden (P03): must be illegally parked
#guard (volunteerMayRemove {ground := Ground.highwayWork, volunteerFreeWill := true, noFinancialGain := true, servesAgency := true, trainedAndCertified := true, directingTrafficOrEnforcingParking := true, withinAgencyTerritory := true, signsPosted := true, parkingForbiddenByOrdinance := false, highwayNeededForWork := true, hoursSignsPostedBeforeRemoval := 48} == false)

-- special use signs 25h (P04): interferes and signs over 24h
#guard (volunteerMayRemove {ground := Ground.specialUse, volunteerFreeWill := true, noFinancialGain := true, servesAgency := true, trainedAndCertified := true, directingTrafficOrEnforcingParking := true, withinAgencyTerritory := true, signsPosted := true, vehicleInterferesWithAuthorizedUse := true, hoursSignsPostedBeforeRemoval := 25} == true)

-- special use signs 23h (P04): signs under 24 hours
#guard (volunteerMayRemove {ground := Ground.specialUse, volunteerFreeWill := true, noFinancialGain := true, servesAgency := true, trainedAndCertified := true, directingTrafficOrEnforcingParking := true, withinAgencyTerritory := true, signsPosted := true, vehicleInterferesWithAuthorizedUse := true, hoursSignsPostedBeforeRemoval := 23} == false)

-- special use no interference (P04): must interfere
#guard (volunteerMayRemove {ground := Ground.specialUse, volunteerFreeWill := true, noFinancialGain := true, servesAgency := true, trainedAndCertified := true, directingTrafficOrEnforcingParking := true, withinAgencyTerritory := true, signsPosted := true, vehicleInterferesWithAuthorizedUse := false, hoursSignsPostedBeforeRemoval := 48} == false)

-- prohibited parking with signs (P05 P06): prohibited and signs posted
#guard (volunteerMayRemove {ground := Ground.prohibitedParking, volunteerFreeWill := true, noFinancialGain := true, servesAgency := true, trainedAndCertified := true, directingTrafficOrEnforcingParking := true, withinAgencyTerritory := true, resolutionProhibitsAndAuthorizesRemoval := true, signsPosted := true} == true)

-- prohibited parking no signs (P05 P06): no removal without signs
#guard (volunteerMayRemove {ground := Ground.prohibitedParking, volunteerFreeWill := true, noFinancialGain := true, servesAgency := true, trainedAndCertified := true, directingTrafficOrEnforcingParking := true, withinAgencyTerritory := true, resolutionProhibitsAndAuthorizesRemoval := true, signsPosted := false} == false)

-- common interest 25h (P07): more than 24 hours
#guard (volunteerMayRemove {ground := Ground.commonInterest, volunteerFreeWill := true, noFinancialGain := true, servesAgency := true, trainedAndCertified := true, directingTrafficOrEnforcingParking := true, withinAgencyTerritory := true, signsPosted := true, hoursParked := 25, inCommonInterestDevelopment := true, commonInterestSignsPosted := true} == true)

-- common interest 24h (P07): not more than 24 hours
#guard (volunteerMayRemove {ground := Ground.commonInterest, volunteerFreeWill := true, noFinancialGain := true, servesAgency := true, trainedAndCertified := true, directingTrafficOrEnforcingParking := true, withinAgencyTerritory := true, signsPosted := true, hoursParked := 24, inCommonInterestDevelopment := true, commonInterestSignsPosted := true} == false)

-- common interest no signs (P07): 22658.2 signs required
#guard (volunteerMayRemove {ground := Ground.commonInterest, volunteerFreeWill := true, noFinancialGain := true, servesAgency := true, trainedAndCertified := true, directingTrafficOrEnforcingParking := true, withinAgencyTerritory := true, signsPosted := true, hoursParked := 30, inCommonInterestDevelopment := true, commonInterestSignsPosted := false} == false)

-- common interest outside CID (P07): must be within CID
#guard (volunteerMayRemove {ground := Ground.commonInterest, volunteerFreeWill := true, noFinancialGain := true, servesAgency := true, trainedAndCertified := true, directingTrafficOrEnforcingParking := true, withinAgencyTerritory := true, signsPosted := true, hoursParked := 30, inCommonInterestDevelopment := false, commonInterestSignsPosted := true} == false)

-- paid helper (P09): not a volunteer without financial gain
#guard (volunteerMayRemove {ground := Ground.longParked, volunteerFreeWill := true, noFinancialGain := false, servesAgency := true, trainedAndCertified := true, directingTrafficOrEnforcingParking := true, withinAgencyTerritory := true, signsPosted := true, hoursParked := 72, ordinanceAuthorizesRemoval := true} == false)

-- not certified (P09): must be trained and certified
#guard (volunteerMayRemove {ground := Ground.longParked, volunteerFreeWill := true, noFinancialGain := true, servesAgency := true, trainedAndCertified := false, directingTrafficOrEnforcingParking := true, withinAgencyTerritory := true, signsPosted := true, hoursParked := 72, ordinanceAuthorizesRemoval := true} == false)

-- not free will (P09): own free will required
#guard (volunteerMayRemove {ground := Ground.longParked, volunteerFreeWill := false, noFinancialGain := true, servesAgency := true, trainedAndCertified := true, directingTrafficOrEnforcingParking := true, withinAgencyTerritory := true, signsPosted := true, hoursParked := 72, ordinanceAuthorizesRemoval := true} == false)

-- not engaged in traffic duty (P01): must be directing traffic or enforcing parking
#guard (volunteerMayRemove {ground := Ground.longParked, volunteerFreeWill := true, noFinancialGain := true, servesAgency := true, trainedAndCertified := true, directingTrafficOrEnforcingParking := false, withinAgencyTerritory := true, signsPosted := true, hoursParked := 72, ordinanceAuthorizesRemoval := true} == false)

-- outside territory (P01): must be within agency territory
#guard (volunteerMayRemove {ground := Ground.longParked, volunteerFreeWill := true, noFinancialGain := true, servesAgency := true, trainedAndCertified := true, directingTrafficOrEnforcingParking := true, withinAgencyTerritory := false, hoursParked := 72, ordinanceAuthorizesRemoval := true} == false)

-- not serving agency (P01 P09): must serve law enforcement agency
#guard (volunteerMayRemove {ground := Ground.longParked, volunteerFreeWill := true, noFinancialGain := true, servesAgency := false, trainedAndCertified := true, directingTrafficOrEnforcingParking := true, withinAgencyTerritory := true, signsPosted := true, hoursParked := 72, ordinanceAuthorizesRemoval := true} == false)

end CaliforniaLaw.VEH.S22651_05
