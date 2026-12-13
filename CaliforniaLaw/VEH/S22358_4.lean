/-!
# Vehicle Code § 22358.4

Status: **passed**

## The law

Stats. 2025, Ch. 555, Sec. 4 (AB 382, 2025-26 session). In force from 2026-01-01.

**P01** (a) (1) Whenever a local authority determines upon the basis of an engineering and traffic survey that the prima facie speed limit established by subdivision (b) of Section 22352 is more than is reasonable or safe, the local authority may, by ordinance or resolution, determine and declare a prima facie speed limit of 15 miles per hour if justified as the appropriate speed limit by that survey.

**P02** (2) An ordinance or resolution adopted under paragraph (1) shall not be effective until appropriate signs giving notice of the speed limit are erected upon the highway and, in the case of a state highway, until the ordinance is approved by the Department of Transportation
and the appropriate signs are erected upon the highway.

**P03** (b) (1) Notwithstanding subdivision (a) or any other provision of law, a local authority may, by ordinance or resolution, determine and declare prima facie speed limits as follows:

**P04** (A) A 15 miles per hour prima facie limit in a residence district, on a highway with a posted speed limit of 30 miles per hour or slower, in a school zone.

**P05** (B) A 25 miles per hour prima facie limit on a highway when approaching, at a distance of 500 to 1,000 feet from, a school zone.

**P06** (2) The prima facie limit established under subparagraph (A) of paragraph (1) applies only to highways that meet all of the following
conditions:

**P07** (A) A maximum of two traffic lanes.

**P08** (B) A maximum posted 30 miles per hour prima facie speed limit immediately prior to and after the school zone.

**P09** (3) The prima facie limits established under paragraph (1) apply to all lanes of an affected highway, in both directions of travel.

**P10** (4) When determining the need to lower the prima facie speed limit, the local authority shall take the provisions of Section 627 into consideration.

**P11** (5) (A) An ordinance or resolution adopted under paragraph (1) shall not be effective until appropriate signs giving notice of the speed limit are
erected upon the highway and, in the case of a state highway, until the ordinance is approved by the Department of Transportation and the appropriate signs are erected upon the highway.

**P12** (B) For purposes of subparagraph (A) of paragraph (1), school warning signs indicating a speed limit of 15 miles per hour may be placed at a distance up to 500 feet away from school grounds.

**P13** (C) For purposes of subparagraph (B) of paragraph (1), school warning signs indicating a speed limit of 25 miles per hour may be placed at any distance between 500 and 1,000 feet away from the school grounds.

**P14** (D) A local authority shall reimburse the Department of Transportation for all costs incurred by the department under this subdivision.

**P15** (c) For purposes of this section, “school zone” has the same meaning as defined in Section 22352.
-/

/-!
## Choices made where the text is open

- Is "500 to 1,000 feet" in (b)(1)(B) inclusive of both 500 and 1,000? I read it as inclusive (P13 says "between 500 and 1,000").
- (b)(2)(B) says "immediately prior to and after the school zone": I used the header's single higher-of-the-two value and require it to be at most 30.
- Does the (a) survey route to 15 mph stay available when a (b) location exists but its conditions fail (e.g. three lanes)? I assumed yes: it falls through to (a).
- The (b)(2) conditions are stated to apply only to subparagraph (A); I did not require them for the 25 mph limit.
- Does the 25 mph limit under (b)(1)(B) need a residence district or posted limit? The text does not say, so I required neither.
- Header: no fact exists for whether the Section 627 consideration (P10) was made, or for the Department-cost reimbursement (P14); I left both out.
- Approaching a school zone at 500 to 1,000 feet when a survey also justifies 15 mph under (a): both 25 (under (b)(1)(B)) and 15 (under (a)) could be declared; the section does not rank them.
- School zone meeting all (b)(1)(A) conditions with trafficLanes = 0: whether a highway with zero lanes counts is not addressed.
-/

/-!
## Points a checker marked as unclear or missing

- declarable_limit_mph returns one number. If a segment qualifies for the 25 mph approach limit under (b)(1)(B) and a survey also justifies 15 mph under (a), both limits could be declared, but the code reports 25. The return type cannot express two options.
- '500 to 1,000 feet' is read as inclusive at both ends. That is a fair reading.
- the Section 627 consideration (P10), signs within 500 ft (P12), signs at 500-1000 ft (P13) and the reimbursement duty (P14) are not modeled. Only P13 could matter for the 25 mph case, and only for where signs go.
-/

namespace CaliforniaLaw.VEH.S22358_4

/-- Where on the road the location is relative to a school zone (P04, P05). -/
inductive Location where
  /-- Inside a school zone (P04; "school zone" as in Section 22352, P15). -/
  | inSchoolZone
  /-- Approaching a school zone, at a distance given by `distanceFeet` (P05). -/
  | approachingSchoolZone
  /-- Anywhere else. -/
  | elsewhere
  deriving DecidableEq, Repr

/-- Facts about a highway and a local authority's ordinance or resolution (VEH 22358.4). -/
structure Case where
  /-- Where the highway segment is relative to a school zone. -/
  location : Location := Location.elsewhere
  /-- Distance in feet from the school zone, used when approaching (P05, P13). -/
  distanceFeet : Nat := 0
  /-- The segment is in a residence district (P04). -/
  residenceDistrict : Bool := false
  /-- Posted prima facie speed limit in mph on the highway (P04). -/
  postedLimitMph : Nat := 0
  /-- Posted limit in mph immediately before and after the school zone; the higher of the two (P08). -/
  postedLimitAroundZoneMph : Nat := 0
  /-- Maximum number of traffic lanes on the highway (P07). -/
  trafficLanes : Nat := 2
  /-- An engineering and traffic survey found the Section 22352(b) limit more than reasonable or safe and justifies 15 mph (P01). -/
  surveyJustifies15 : Bool := false
  /-- Appropriate signs giving notice of the speed limit are erected (P02, P11). -/
  signsErected : Bool := false
  /-- The highway is a state highway (P02, P11). -/
  stateHighway : Bool := false
  /-- The Department of Transportation approved the ordinance (P02, P11). -/
  dotApproved : Bool := false
  deriving DecidableEq, Repr

/-- The prima facie limit in mph that a local authority may declare for this highway: 15 under (b)(1)(A) (school zone, residence district, posted 30 or slower, at most two lanes, limit around zone at most 30), 25 under (b)(1)(B) (500 to 1000 feet from a school zone, all conditions of (b)(2) not required), otherwise 15 if a survey justifies it under (a), otherwise 0 meaning none. Does NOT cover whether it is in effect. -/
-- (b)(1)(A): "A 15 miles per hour prima facie limit in a residence district, on a highway with a
-- posted speed limit of 30 miles per hour or slower, in a school zone."
-- (b)(2): "applies only to highways that meet all of the following conditions: (A) A maximum of two
-- traffic lanes. (B) A maximum posted 30 miles per hour prima facie speed limit immediately prior
-- to and after the school zone."
-- (b)(1)(B): "A 25 miles per hour prima facie limit on a highway when approaching, at a distance
-- of 500 to 1,000 feet from, a school zone." (b)(2) conditions attach only to subparagraph (A).
-- Reading: "500 to 1,000 feet" is inclusive of both ends (see the open points above).
-- (a)(1): "may ... determine and declare a prima facie speed limit of 15 miles per hour if
-- justified as the appropriate speed limit by that survey." Used when (b) does not apply.
def declarable_limit_mph (c : Case) : Nat :=
  if c.location = Location.inSchoolZone ∧ c.residenceDistrict = true ∧ c.postedLimitMph ≤ 30
      ∧ c.trafficLanes ≤ 2 ∧ c.postedLimitAroundZoneMph ≤ 30 then 15
  else if c.location = Location.approachingSchoolZone ∧ 500 ≤ c.distanceFeet ∧ c.distanceFeet ≤ 1000 then 25
  else if c.surveyJustifies15 = true then 15
  else 0

/-- Whether the ordinance or resolution is effective: signs erected, and for a state highway also approved by the Department of Transportation (P02, P11). -/
-- "shall not be effective until appropriate signs giving notice of the speed limit are erected
-- upon the highway and, in the case of a state highway, until the ordinance is approved by the
-- Department of Transportation and the appropriate signs are erected upon the highway."
def ordinance_effective (c : Case) : Bool :=
  c.signsErected && (!c.stateHighway || c.dotApproved)

#guard declarable_limit_mph { location := .inSchoolZone, residenceDistrict := true, postedLimitMph := 30, postedLimitAroundZoneMph := 30, trafficLanes := 2 } == 15
#guard declarable_limit_mph { location := .inSchoolZone, residenceDistrict := true, postedLimitMph := 35, postedLimitAroundZoneMph := 30, trafficLanes := 2 } == 0
#guard declarable_limit_mph { location := .inSchoolZone, residenceDistrict := true, postedLimitMph := 30, postedLimitAroundZoneMph := 30, trafficLanes := 3 } == 0
#guard declarable_limit_mph { location := .inSchoolZone, residenceDistrict := true, postedLimitMph := 30, postedLimitAroundZoneMph := 35, trafficLanes := 2 } == 0
#guard declarable_limit_mph { location := .inSchoolZone, residenceDistrict := false, postedLimitMph := 25, postedLimitAroundZoneMph := 25 } == 0
#guard declarable_limit_mph { location := .approachingSchoolZone, distanceFeet := 500 } == 25
#guard declarable_limit_mph { location := .approachingSchoolZone, distanceFeet := 1000 } == 25
#guard declarable_limit_mph { location := .approachingSchoolZone, distanceFeet := 499 } == 0
#guard declarable_limit_mph { location := .approachingSchoolZone, distanceFeet := 1001 } == 0
#guard declarable_limit_mph { surveyJustifies15 := true } == 15
#guard declarable_limit_mph { location := .inSchoolZone, residenceDistrict := true, postedLimitMph := 35, surveyJustifies15 := true } == 15
#guard ordinance_effective { signsErected := true } == true
#guard ordinance_effective { signsErected := false } == false
#guard ordinance_effective { signsErected := true, stateHighway := true, dotApproved := false } == false
#guard ordinance_effective { signsErected := true, stateHighway := true, dotApproved := true } == true
#guard ordinance_effective { signsErected := false, stateHighway := true, dotApproved := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- school zone, all conditions at limits (P04 P06 P07 P08): 30 or slower, max two lanes, max 30 around zone
#guard (declarable_limit_mph {location := Location.inSchoolZone, residenceDistrict := true, postedLimitMph := 30, postedLimitAroundZoneMph := 30, trafficLanes := 2} == 15)

-- school zone, one lane, 20 posted (P04 P06): all conditions met
#guard (declarable_limit_mph {location := Location.inSchoolZone, residenceDistrict := true, postedLimitMph := 20, postedLimitAroundZoneMph := 25, trafficLanes := 1} == 15)

-- school zone, posted 31 (P04): posted over 30, no survey
#guard (declarable_limit_mph {location := Location.inSchoolZone, residenceDistrict := true, postedLimitMph := 31, postedLimitAroundZoneMph := 30, trafficLanes := 2} == 0)

-- school zone, three lanes (P07): maximum of two lanes
#guard (declarable_limit_mph {location := Location.inSchoolZone, residenceDistrict := true, postedLimitMph := 25, postedLimitAroundZoneMph := 25, trafficLanes := 3} == 0)

-- school zone, 31 around zone (P08): max 30 before and after
#guard (declarable_limit_mph {location := Location.inSchoolZone, residenceDistrict := true, postedLimitMph := 25, postedLimitAroundZoneMph := 31, trafficLanes := 2} == 0)

-- school zone, not residence district (P04): must be in a residence district
#guard (declarable_limit_mph {location := Location.inSchoolZone, residenceDistrict := false, postedLimitMph := 25, postedLimitAroundZoneMph := 25, trafficLanes := 2} == 0)

-- school zone fails (b) but survey justifies (P01 P04): (a) survey route
#guard (declarable_limit_mph {location := Location.inSchoolZone, residenceDistrict := true, postedLimitMph := 31, postedLimitAroundZoneMph := 30, trafficLanes := 2, surveyJustifies15 := true} == 15)

-- approaching at 500 ft (P05): 500 to 1,000 feet
#guard (declarable_limit_mph {location := Location.approachingSchoolZone, distanceFeet := 500} == 25)

-- approaching at 1000 ft (P05): 500 to 1,000 feet inclusive
#guard (declarable_limit_mph {location := Location.approachingSchoolZone, distanceFeet := 1000} == 25)

-- approaching at 499 ft (P05): under 500
#guard (declarable_limit_mph {location := Location.approachingSchoolZone, distanceFeet := 499} == 0)

-- approaching at 1001 ft (P05): over 1000
#guard (declarable_limit_mph {location := Location.approachingSchoolZone, distanceFeet := 1001} == 0)

-- approaching 750 ft, 4 lanes, 45 mph (P05 P06): (b)(2) conditions apply only to subparagraph (A)
#guard (declarable_limit_mph {location := Location.approachingSchoolZone, distanceFeet := 750, trafficLanes := 4, postedLimitMph := 45, postedLimitAroundZoneMph := 45} == 25)

-- approaching 499 ft with survey (P01 P05): (a) survey route
#guard (declarable_limit_mph {location := Location.approachingSchoolZone, distanceFeet := 499, surveyJustifies15 := true} == 15)

-- elsewhere with survey (P01): survey justifies 15
#guard (declarable_limit_mph {location := Location.elsewhere, surveyJustifies15 := true} == 15)

-- elsewhere without survey (P01): no basis
#guard (declarable_limit_mph {location := Location.elsewhere, residenceDistrict := true, postedLimitMph := 25} == 0)

-- signs, not state highway (P02 P11): signs erected
#guard (ordinance_effective {signsErected := true, stateHighway := false} == true)

-- no signs (P02 P11): not effective until signs erected
#guard (ordinance_effective {signsErected := false, stateHighway := false} == false)

-- state highway, signs, no approval (P02 P11): state highway needs DOT approval
#guard (ordinance_effective {signsErected := true, stateHighway := true, dotApproved := false} == false)

-- state highway, signs, approved (P02 P11): both conditions met
#guard (ordinance_effective {signsErected := true, stateHighway := true, dotApproved := true} == true)

-- state highway, approved, no signs (P02 P11): signs also required
#guard (ordinance_effective {signsErected := false, stateHighway := true, dotApproved := true} == false)

end CaliforniaLaw.VEH.S22358_4
