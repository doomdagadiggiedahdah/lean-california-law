/-!
# Vehicle Code § 21966

Status: **passed**

## The law

Stats. 2022, Ch. 957, Sec. 14 (AB 2147, 2021-22 session). In force from 2023-01-01.

**P01** (a) A pedestrian shall not proceed along a bicycle path or lane where there is an adjacent adequate pedestrian facility.

**P02** (b) (1) A peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, shall not stop a pedestrian for a violation of subdivision (a) unless a reasonably careful person would realize there is an immediate danger of a collision with a moving vehicle or other device moving exclusively by human power.

**P03** (2) This subdivision does not relieve a pedestrian from the duty of using due care for their safety.

**P04** (3) This subdivision does not relieve a bicyclist from the duty of exercising due care for the safety of any pedestrian within the roadway.
-/

/-!
## Choices made where the text is open

- Who decides whether a pedestrian facility is "adequate"? The header takes it as one yes/no fact.
- Does the limit on stops in P02 also bar a stop for other reasons? I modelled only stops for the subdivision (a) violation, as the header says.
- Whether officerMayStop is true when there is no subdivision (a) violation (e.g. no adjacent facility) but danger is apparent: the section only restricts stops for a violation; "stop for the violation" when none exists is not addressed.
- Whether officerMayStop applies to a person who is not a peace officer: (b)(1) only restricts peace officers and says nothing about anyone else.
-/

/-!
## Points a checker marked as unclear or missing

- officerMayStop returns false for someone who is not a peace officer. The section places no limit on non-peace-officers, so 'false' here should be read as 'outside this section', not as a prohibition.
- 'adjacent' and 'adequate' are merged into one Bool, and the danger test (moving vehicle or moving human-powered device, judged by a reasonably careful person) is one Bool. P03/P04 duties of care are not modelled; they do not change these outputs.
-/

namespace CaliforniaLaw.VEH.S21966

/-- Facts about a pedestrian and an officer. -/
structure Case where
  /-- The pedestrian is proceeding along a bicycle path or lane (P01). -/
  onBikePathOrLane : Bool := false
  /-- There is an adjacent adequate pedestrian facility (P01). -/
  adjacentAdequatePedestrianFacility : Bool := false
  /-- The person wanting to stop is a peace officer under Penal Code Chapter 4.5 (from Section 830) (P02). -/
  isPeaceOfficer : Bool := false
  /-- A reasonably careful person would realize there is an immediate danger of a collision with a moving vehicle or other device moving exclusively by human power (P02). A judgment question, one yes/no. -/
  immediateCollisionDangerApparent : Bool := false
  deriving DecidableEq, Repr

/-- True if the pedestrian violates subdivision (a). Does NOT cover due care duties (P03, P04) or penalties. -/
/- P01: "A pedestrian shall not proceed along a bicycle path or lane where there is an adjacent
   adequate pedestrian facility." -/
def pedestrianViolates (c : Case) : Bool :=
  c.onBikePathOrLane && c.adjacentAdequatePedestrianFacility

/-- True if a peace officer is permitted to stop the pedestrian for the subdivision (a) violation (P02). Does NOT cover stops for other reasons. -/
/- P02: "A peace officer ... shall not stop a pedestrian for a violation of subdivision (a) unless a
   reasonably careful person would realize there is an immediate danger of a collision ..."
   Read as: stop for the (a) violation is allowed only if officer, violation and apparent danger. -/
def officerMayStop (c : Case) : Bool :=
  c.isPeaceOfficer && pedestrianViolates c && c.immediateCollisionDangerApparent

#guard pedestrianViolates ({ onBikePathOrLane := true, adjacentAdequatePedestrianFacility := true } : Case) = true
#guard pedestrianViolates ({ onBikePathOrLane := true } : Case) = false
#guard pedestrianViolates ({ adjacentAdequatePedestrianFacility := true } : Case) = false
#guard pedestrianViolates ({} : Case) = false
#guard officerMayStop ({ onBikePathOrLane := true, adjacentAdequatePedestrianFacility := true, isPeaceOfficer := true, immediateCollisionDangerApparent := true } : Case) = true
#guard officerMayStop ({ onBikePathOrLane := true, adjacentAdequatePedestrianFacility := true, isPeaceOfficer := true } : Case) = false
#guard officerMayStop ({ onBikePathOrLane := true, adjacentAdequatePedestrianFacility := true, immediateCollisionDangerApparent := true } : Case) = false
#guard officerMayStop ({ onBikePathOrLane := true, isPeaceOfficer := true, immediateCollisionDangerApparent := true } : Case) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- on bike lane with adjacent facility (P01): both elements of (a) met
#guard (pedestrianViolates {onBikePathOrLane := true, adjacentAdequatePedestrianFacility := true} == true)

-- on bike lane, no adjacent facility (P01): (a) only applies where there is an adjacent adequate pedestrian facility
#guard (pedestrianViolates {onBikePathOrLane := true, adjacentAdequatePedestrianFacility := false} == false)

-- not on bike lane, facility exists (P01): not proceeding along a bicycle path or lane
#guard (pedestrianViolates {onBikePathOrLane := false, adjacentAdequatePedestrianFacility := true} == false)

-- neither element (P01): no element of (a) met
#guard (pedestrianViolates {} == false)

-- violation regardless of danger (P01 P02): (b) limits stops, not the violation itself
#guard (pedestrianViolates {onBikePathOrLane := true, adjacentAdequatePedestrianFacility := true, immediateCollisionDangerApparent := false, isPeaceOfficer := true} == true)

-- violation with danger apparent (P01): danger does not change whether (a) is violated
#guard (pedestrianViolates {onBikePathOrLane := true, adjacentAdequatePedestrianFacility := true, immediateCollisionDangerApparent := true} == true)

-- danger but no facility is no violation (P01): facility element missing
#guard (pedestrianViolates {onBikePathOrLane := true, adjacentAdequatePedestrianFacility := false, immediateCollisionDangerApparent := true, isPeaceOfficer := true} == false)

-- officer, violation, immediate danger (P01 P02): the unless-condition of (b)(1) is met
#guard (officerMayStop {onBikePathOrLane := true, adjacentAdequatePedestrianFacility := true, isPeaceOfficer := true, immediateCollisionDangerApparent := true} == true)

-- officer, violation, no danger (P01 P02): peace officer shall not stop unless immediate danger apparent
#guard (officerMayStop {onBikePathOrLane := true, adjacentAdequatePedestrianFacility := true, isPeaceOfficer := true, immediateCollisionDangerApparent := false} == false)

-- officer, violation, default danger flag (P02): no apparent immediate danger
#guard (officerMayStop {onBikePathOrLane := true, adjacentAdequatePedestrianFacility := true, isPeaceOfficer := true} == false)

-- both functions, danger case (P01 P02): violation and stop permitted
#guard (pedestrianViolates {onBikePathOrLane := true, adjacentAdequatePedestrianFacility := true, isPeaceOfficer := true, immediateCollisionDangerApparent := true} && officerMayStop {onBikePathOrLane := true, adjacentAdequatePedestrianFacility := true, isPeaceOfficer := true, immediateCollisionDangerApparent := true})

-- violation but stop barred (P01 P02): violation exists but (b)(1) bars the stop without danger
#guard (pedestrianViolates {onBikePathOrLane := true, adjacentAdequatePedestrianFacility := true, isPeaceOfficer := true} && !officerMayStop {onBikePathOrLane := true, adjacentAdequatePedestrianFacility := true, isPeaceOfficer := true})

end CaliforniaLaw.VEH.S21966
