/-!
# Vehicle Code § 22358.9

Status: **passed**

## The law

Stats. 2025, Ch. 287, Sec. 5 (AB 1014, 2025-26 session). In force from 2026-01-01.

**P01** (a) (1) Notwithstanding any other law, the Department of Transportation may or a local authority may, by ordinance, determine and declare a 25- or 20-mile-per-hour prima facie speed limit on a highway that is not a freeway and that is contiguous to a business activity district when posted with a sign that indicates a speed limit of 25 or 20 miles per hour.

**P02** (2) The prima facie limits established under paragraph (1) apply only to highways that meet all of the following conditions:

**P03** (A) A maximum of four traffic lanes.

**P04** (B) A maximum posted
30-mile-per-hour prima facie speed limit immediately prior to and after the business activity district, if establishing a 25-mile-per-hour speed limit.

**P05** (C) A maximum posted 25-mile-per-hour prima facie speed limit immediately prior to and after the business activity district, if establishing a 20-mile-per-hour speed limit.

**P06** (b) As used in this section, a “business activity district” is that portion of a highway and the property contiguous thereto that includes central or neighborhood downtowns, urban villages, or zoning designations that prioritize commercial land uses at the downtown or neighborhood scale and meets at least three of the following requirements in paragraphs (1) to (4), inclusive:

**P07** (1) No
less than 50 percent of the contiguous property fronting the highway consists of retail or dining commercial uses, including outdoor dining, that open directly onto sidewalks adjacent to the highway.

**P08** (2) Parking, including parallel, diagonal, or perpendicular spaces located alongside the highway.

**P09** (3) Traffic control signals or stop signs regulating traffic flow on the highway, located at intervals of no more than 600 feet.

**P10** (4) Marked crosswalks not controlled by a traffic control device.

**P11** (c) The Department of Transportation or a local authority shall not declare a prima facie speed limit under this section on a portion of a highway where the Department of Transportation
or the local authority has already lowered the speed limit as permitted under Section 22358.7, has retained the currently adopted speed limit under Section 22358.8, or has restored the immediately prior adopted speed limit under Section 22358.8.

**P12** (d) A peace officer shall issue only warning citations for violations of exceeding the speed limit by 10 miles per hour or less for the first 30 days that a lower speed limit is in effect as authorized by this section.
-/

/-!
## Choices made where the text is open

- P01: "the Department of Transportation may or a local authority may, by ordinance, determine and declare". I read "by ordinance" as binding only the local authority, so Caltrans may act without one. Does Caltrans also need an ordinance?
- P06: "includes central or neighborhood downtowns, urban villages, or zoning designations ... and meets at least three of the following": I required the downtown/zoning description (downtownOrCommercialZoning) AND at least three of the four criteria. Is the description really required, or only illustrative?
- P01/P06: The header has both contiguousToBusinessDistrict and the criteria. I required both: contiguous AND the district meets the P06 test.
- P07: "No less than 50 percent" is read as 50 or more (exactly 50 counts).
- P09: "intervals of no more than 600 feet" is taken from the single header fact signalsWithin600Feet.
- P02: A conditions "(A) maximum of four traffic lanes" is read as at most 4 lanes.
- P04/P05: "immediately prior to and after" is read as both sides must be at or under the maximum (30 for a 25 mph limit; 25 for a 20 mph limit). The header does not say what happens if one side has no posted limit.
- P11: The bar applies when the authority has already acted under Section 22358.7 or 22358.8 on this portion; I use the single header fact alreadyActedUnder22358x.
- Header: no fact says the section's effective date (2026-01-01) has passed or that an ordinance was in fact adopted by a local authority; not modelled.
- Whether "by ordinance" in P01 also governs the Department of Transportation, so whether `Actor.caltrans` alone qualifies is left out.
-/

/-!
## Points a checker marked as unclear or missing

- In P01, 'the Department of Transportation may or a local authority may, by ordinance' can be read with 'by ordinance' binding only the local authority. The code takes that reading, which is fair.
- The P12 30-day warning-citation rule is not modeled at all.
- P11 bars the declaration only where the same authority (Caltrans or the local authority) already acted under 22358.7/22358.8. The single Bool alreadyActedUnder22358x cannot tell which authority acted.
- contiguousToBusinessDistrict and isBusinessActivityDistrict are separate inputs. The contiguity flag cannot be checked against the district test, though both are required, so results agree with the text.
-/

namespace CaliforniaLaw.VEH.S22358_9

/-- Who acts (P01). -/
inductive Actor where
  /-- The Department of Transportation (P01). -/
  | caltrans
  /-- A local authority acting by ordinance (P01). -/
  | localAuthorityByOrdinance
  /-- A local authority acting without an ordinance (P01). -/
  | localAuthorityNoOrdinance
  deriving DecidableEq, Repr

/-- Facts about a proposed 25 or 20 mph prima facie speed limit on a highway segment (P01-P12). -/
structure Case where
  /-- Who is declaring the limit (P01). -/
  actor : Actor := Actor.localAuthorityByOrdinance
  /-- The proposed limit in mph; only 25 or 20 are allowed (P01). -/
  proposedLimitMph : Nat := 25
  /-- The highway is a freeway (P01). -/
  isFreeway : Bool := false
  /-- The highway is contiguous to a business activity district (P01). -/
  contiguousToBusinessDistrict : Bool := true
  /-- The limit will be posted with a sign showing the limit (P01). -/
  signPosted : Bool := true
  /-- Maximum number of traffic lanes on the highway (P03). -/
  trafficLanes : Nat := 2
  /-- Posted prima facie limit in mph immediately before the district (P04-P05). -/
  postedLimitBeforeMph : Nat := 30
  /-- Posted prima facie limit in mph immediately after the district (P04-P05). -/
  postedLimitAfterMph : Nat := 30
  /-- Portion of contiguous property fronting the highway used for retail or dining that opens onto sidewalks, in whole percent (P07). -/
  retailDiningFrontagePercent : Nat := 0
  /-- Parking spaces alongside the highway exist (P08). -/
  hasParking : Bool := false
  /-- Traffic signals or stop signs regulate the highway at intervals of no more than 600 feet (P09). -/
  signalsWithin600Feet : Bool := false
  /-- Marked crosswalks not controlled by a traffic control device exist (P10). -/
  hasUncontrolledCrosswalks : Bool := false
  /-- The area is central or neighborhood downtown, urban village, or zoned to prioritize commercial uses at that scale (P06). -/
  downtownOrCommercialZoning : Bool := true
  /-- The authority already lowered the limit on this portion under Section 22358.7, retained the current limit under 22358.8, or restored the prior limit under 22358.8 (P11). -/
  alreadyActedUnder22358x : Bool := false
  deriving DecidableEq, Repr

-- Helper: 1 if the condition holds, else 0.
def b2n (b : Bool) : Nat := if b then 1 else 0

/-- Number of the four P07-P10 criteria that are met. -/
def criteriaMet (c : Case) : Nat :=
  b2n (decide (50 ≤ c.retailDiningFrontagePercent)) + b2n c.hasParking +
  b2n c.signalsWithin600Feet + b2n c.hasUncontrolledCrosswalks

/-- P06: the district test: downtown/zoning description and at least three of the four criteria. -/
def isBusinessActivityDistrict (c : Case) : Bool :=
  c.downtownOrCommercialZoning && decide (3 ≤ criteriaMet c)

/-- P04/P05: the maximum posted limit on each side of the district. -/
def adjacentLimitsOk (c : Case) : Bool :=
  if c.proposedLimitMph = 25 then
    decide (c.postedLimitBeforeMph ≤ 30) && decide (c.postedLimitAfterMph ≤ 30)
  else if c.proposedLimitMph = 20 then
    decide (c.postedLimitBeforeMph ≤ 25) && decide (c.postedLimitAfterMph ≤ 25)
  else false

/-- Whether the limit may be declared under this section: 1 yes, 0 no. Does not cover the 30-day warning period in (d). -/
/- P01: "the Department of Transportation may or a local authority may, by ordinance, determine and
   declare a 25- or 20-mile-per-hour prima facie speed limit on a highway that is not a freeway and that
   is contiguous to a business activity district when posted with a sign that indicates a speed limit of
   25 or 20 miles per hour."
   P02-P05: "apply only to highways that meet all of the following conditions: (A) A maximum of four
   traffic lanes. (B) A maximum posted 30-mile-per-hour prima facie speed limit immediately prior to and
   after the business activity district, if establishing a 25-mile-per-hour speed limit. (C) A maximum
   posted 25-mile-per-hour ... if establishing a 20-mile-per-hour speed limit."
   P06-P10: "meets at least three of the following requirements" (50 percent retail or dining frontage;
   parking; signals or stop signs at intervals of no more than 600 feet; uncontrolled marked crosswalks).
   P11: "shall not declare a prima facie speed limit under this section on a portion of a highway where
   [the authority] has already lowered the speed limit as permitted under Section 22358.7, has retained
   ... or has restored ... under Section 22358.8."
   Reading: "by ordinance" binds only the local authority (see the open points above). -/
def limitMayBeDeclared (c : Case) : Nat :=
  let actorOk : Bool :=
    match c.actor with
    | Actor.caltrans => true
    | Actor.localAuthorityByOrdinance => true
    | Actor.localAuthorityNoOrdinance => false
  b2n (actorOk && (decide (c.proposedLimitMph = 25) || decide (c.proposedLimitMph = 20)) &&
    !c.isFreeway && c.contiguousToBusinessDistrict && c.signPosted &&
    decide (c.trafficLanes ≤ 4) && adjacentLimitsOk c && isBusinessActivityDistrict c &&
    !c.alreadyActedUnder22358x)

-- The default Case has no district criteria met, so build a qualifying one.
def goodCase : Case :=
  { retailDiningFrontagePercent := 50, hasParking := true, signalsWithin600Feet := true }

#guard limitMayBeDeclared {} == 0
#guard limitMayBeDeclared goodCase == 1
-- exactly 50 percent counts; 49 does not (only two criteria left)
#guard limitMayBeDeclared { goodCase with retailDiningFrontagePercent := 49 } == 0
-- three of four met by other criteria
#guard limitMayBeDeclared { goodCase with retailDiningFrontagePercent := 0, hasUncontrolledCrosswalks := true } == 1
-- lanes boundary
#guard limitMayBeDeclared { goodCase with trafficLanes := 4 } == 1
#guard limitMayBeDeclared { goodCase with trafficLanes := 5 } == 0
-- 25 mph: adjacent limits at most 30
#guard limitMayBeDeclared { goodCase with postedLimitBeforeMph := 31 } == 0
#guard limitMayBeDeclared { goodCase with postedLimitAfterMph := 31 } == 0
-- 20 mph: adjacent limits at most 25
#guard limitMayBeDeclared { goodCase with proposedLimitMph := 20, postedLimitBeforeMph := 25, postedLimitAfterMph := 25 } == 1
#guard limitMayBeDeclared { goodCase with proposedLimitMph := 20, postedLimitBeforeMph := 26, postedLimitAfterMph := 25 } == 0
#guard limitMayBeDeclared { goodCase with proposedLimitMph := 30 } == 0
-- other conditions
#guard limitMayBeDeclared { goodCase with isFreeway := true } == 0
#guard limitMayBeDeclared { goodCase with alreadyActedUnder22358x := true } == 0
#guard limitMayBeDeclared { goodCase with signPosted := false } == 0
#guard limitMayBeDeclared { goodCase with actor := Actor.localAuthorityNoOrdinance } == 0
#guard limitMayBeDeclared { goodCase with actor := Actor.caltrans } == 1
#guard limitMayBeDeclared { goodCase with downtownOrCommercialZoning := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- three district features, defaults otherwise (P01 P02 P03 P04 P06 P08 P09 P10): local authority by ordinance, 25 mph, 2 lanes, 30 mph either side, 3 of 4 district requirements
#guard (limitMayBeDeclared { hasParking := true, signalsWithin600Feet := true, hasUncontrolledCrosswalks := true } == 1)

-- only two district features (P06 P08 P09): needs at least three of the four requirements
#guard (limitMayBeDeclared { hasParking := true, signalsWithin600Feet := true } == 0)

-- all four district features (P06 P07 P08 P09 P10): four of four is at least three
#guard (limitMayBeDeclared { retailDiningFrontagePercent := 80, hasParking := true, signalsWithin600Feet := true, hasUncontrolledCrosswalks := true } == 1)

-- retail exactly 50 percent counts (P06 P07): no less than 50 percent; 50 meets it, making three
#guard (limitMayBeDeclared { retailDiningFrontagePercent := 50, hasParking := true, signalsWithin600Feet := true } == 1)

-- retail 49 percent does not count (P06 P07): under 50 percent, only two requirements met
#guard (limitMayBeDeclared { retailDiningFrontagePercent := 49, hasParking := true, signalsWithin600Feet := true } == 0)

-- retail 51 percent with crosswalks (P06 P07 P10): three requirements met
#guard (limitMayBeDeclared { retailDiningFrontagePercent := 51, hasParking := true, hasUncontrolledCrosswalks := true } == 1)

-- retail 50 percent plus only one more (P06 P07 P08): two requirements only
#guard (limitMayBeDeclared { retailDiningFrontagePercent := 50, hasParking := true } == 0)

-- four lanes (P02 P03): maximum of four lanes
#guard (limitMayBeDeclared { trafficLanes := 4, hasParking := true, signalsWithin600Feet := true, hasUncontrolledCrosswalks := true } == 1)

-- five lanes (P02 P03): over four lanes
#guard (limitMayBeDeclared { trafficLanes := 5, hasParking := true, signalsWithin600Feet := true, hasUncontrolledCrosswalks := true } == 0)

-- 25 mph, 31 before (P02 P04): adjacent limit must be at most 30 for a 25 limit
#guard (limitMayBeDeclared { postedLimitBeforeMph := 31, hasParking := true, signalsWithin600Feet := true, hasUncontrolledCrosswalks := true } == 0)

-- 25 mph, 31 after (P02 P04): applies both before and after
#guard (limitMayBeDeclared { postedLimitAfterMph := 31, hasParking := true, signalsWithin600Feet := true, hasUncontrolledCrosswalks := true } == 0)

-- 25 mph, 25 either side (P02 P04): under 30 maximum
#guard (limitMayBeDeclared { postedLimitBeforeMph := 25, postedLimitAfterMph := 25, hasParking := true, signalsWithin600Feet := true, hasUncontrolledCrosswalks := true } == 1)

-- 20 mph, 25 either side (P01 P02 P05): at the 25 maximum for a 20 limit
#guard (limitMayBeDeclared { proposedLimitMph := 20, postedLimitBeforeMph := 25, postedLimitAfterMph := 25, hasParking := true, signalsWithin600Feet := true, hasUncontrolledCrosswalks := true } == 1)

-- 20 mph, 26 before (P02 P05): over 25 before the district
#guard (limitMayBeDeclared { proposedLimitMph := 20, postedLimitBeforeMph := 26, postedLimitAfterMph := 25, hasParking := true, signalsWithin600Feet := true, hasUncontrolledCrosswalks := true } == 0)

-- 20 mph, 26 after (P02 P05): over 25 after the district
#guard (limitMayBeDeclared { proposedLimitMph := 20, postedLimitBeforeMph := 25, postedLimitAfterMph := 26, hasParking := true, signalsWithin600Feet := true, hasUncontrolledCrosswalks := true } == 0)

-- 20 mph with 30 either side (P02 P05): 30 is fine for 25 but not for 20
#guard (limitMayBeDeclared { proposedLimitMph := 20, hasParking := true, signalsWithin600Feet := true, hasUncontrolledCrosswalks := true } == 0)

-- proposed 30 mph (P01): only 25 or 20
#guard (limitMayBeDeclared { proposedLimitMph := 30, hasParking := true, signalsWithin600Feet := true, hasUncontrolledCrosswalks := true } == 0)

-- proposed 15 mph (P01): only 25 or 20
#guard (limitMayBeDeclared { proposedLimitMph := 15, postedLimitBeforeMph := 20, postedLimitAfterMph := 20, hasParking := true, signalsWithin600Feet := true, hasUncontrolledCrosswalks := true } == 0)

-- freeway (P01): highway that is not a freeway
#guard (limitMayBeDeclared { isFreeway := true, hasParking := true, signalsWithin600Feet := true, hasUncontrolledCrosswalks := true } == 0)

-- not contiguous to district (P01): must be contiguous to a business activity district
#guard (limitMayBeDeclared { contiguousToBusinessDistrict := false, hasParking := true, signalsWithin600Feet := true, hasUncontrolledCrosswalks := true } == 0)

-- no sign (P01): when posted with a sign
#guard (limitMayBeDeclared { signPosted := false, hasParking := true, signalsWithin600Feet := true, hasUncontrolledCrosswalks := true } == 0)

-- not downtown or commercial zoning (P06): district must include downtowns, urban villages or commercial zoning
#guard (limitMayBeDeclared { downtownOrCommercialZoning := false, hasParking := true, signalsWithin600Feet := true, hasUncontrolledCrosswalks := true } == 0)

-- already acted under 22358.7/22358.8 (P11): shall not declare
#guard (limitMayBeDeclared { alreadyActedUnder22358x := true, hasParking := true, signalsWithin600Feet := true, hasUncontrolledCrosswalks := true } == 0)

-- local authority without ordinance (P01): a local authority may, by ordinance
#guard (limitMayBeDeclared { actor := Actor.localAuthorityNoOrdinance, hasParking := true, signalsWithin600Feet := true, hasUncontrolledCrosswalks := true } == 0)

end CaliforniaLaw.VEH.S22358_9
