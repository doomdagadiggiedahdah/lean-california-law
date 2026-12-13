/-!
# Vehicle Code § 21215

Status: **passed**

## The law

Stats. 2015, Ch. 496, Sec. 2 (SB 530, 2015-16 session). In force from 2016-01-01.

**P01** (a) A pedicab defined in subdivision (c) of Section 467.5 shall operate subject to all of the following requirements:

**P02** (1) The pedicab shall have a seating capacity for not more than 15 passengers.

**P03** (2) The pedicab shall be authorized by local ordinance or resolution to operate within the applicable local jurisdiction.

**P04** (3) The operator of the pedicab shall be at least 21 years of age, with a valid California driver’s license.

**P05** (4) The pedicab shall be equipped with seatbelts for all passengers, seat backs, brakes, reflectors, headlights, and grab rails.

**P06** The pedicab shall be inspected annually for compliance with the requirements of this paragraph by an entity designated by the local jurisdiction that authorized the pedicab to operate.

**P07** The entity may charge a reasonable fee to cover the costs of the inspection.

**P08** A pedicab that does not meet these requirements shall meet these requirements by January 1, 2017, in order to continue operation.

**P09** (5) The operator of the pedicab shall at all times be able to establish financial responsibility in a minimum amount of one million dollars ($1,000,000) general liability insurance coverage and an additional five hundred thousand dollars ($500,000) general umbrella insurance that
covers the pedicab.

**P10** The local jurisdiction that authorized the pedicab to operate may require additional proof of financial responsibility.

**P11** (6) A pedicab shall not operate on any highway under the jurisdiction of the local authority unless authorized by resolution or ordinance.

**P12** A pedicab shall not operate on any freeway and shall not operate on any highway with a posted speed limit in excess of 30 miles per hour, except to cross the highway at an intersection.

**P13** (7) The operator of the pedicab shall annually report to the Department of the California Highway Patrol, commencing on January 1, 2016, any accidents caused or experienced by the pedicabs.

**P14** (8) The pedicab shall not load or unload passengers on roadways or in the middle of highways.

**P15** (9) Pedicabs shall be operated as close as practicable to the right-hand curb or edge of the roadway, except when necessary to overtake another vehicle, to avoid a stationary object, or when preparing to make a left turn.

**P16** (b) This article only applies to pedicabs defined by subdivision (c) of Section 467.5, and does not apply to pedicabs defined in subdivision (a) or (b) of Section 467.5.
-/

/-!
## Choices made where the text is open

- P08 "these requirements" may mean only paragraph (4) (equipment and inspection) or all of subdivision (a). I used equipment and inspection only, enforced from 2017-01-01 (onOrAfter2017). Other requirements apply at all times.
- P08 does not say whether it covers pedicabs that began operating after 2016. The header has no fact for pre-existing versus new pedicabs, so onOrAfter2017 is the only date gate. Header may be missing a "pre-existing pedicab" fact.
- P09 "an additional $500,000 general umbrella" could mean $1.5M combined in any mix. I read it as two separate minimums: $1M general liability and $500k umbrella.
- P09 "at all times" cannot be checked from a single-year Case; I check the stated amounts only.
- P13 reporting "commencing on January 1, 2016": the Case is one year, so I did not model the start date. Whether a year with no accidents needs a report is unclear. I require reportedAccidentsToCHP to be true in every year.
- P05 "inspected annually" is read as inspectedAnnually being true in the year.
- Violations are counted as ten categories (equipment and inspection separately; P11 and P12 as one road category). The header describes this as "each at most once".
- Whether the "except to cross the highway at an intersection" exception also covers freeways or only highways over 30 mph.
- Whether equipment and inspection requirements count as violations before January 1, 2017 for a pre-existing pedicab (onOrAfter2017 false).
- Whether general liability coverage above $1,000,000 can make up for umbrella coverage below $500,000.
- Whether failing to report counts as a violation in a year with no accidents.
-/

/-!
## Points a checker marked as unclear or missing

- P08 grace until 2017-01-01 is applied to every pedicab's equipment and to annual inspection (P06). The words 'A pedicab that does not meet these requirements' allow that reading.
- P13 a year with no report counts as a violation even if there were no accidents; 'annually report ... any accidents' allows that reading.
- P09 read as two separate minimums ($1,000,000 liability and $500,000 umbrella) rather than one combined total; this matches the words 'an additional'.
- P10 extra local proof requirements and P07 fees are not modelled.
-/

namespace CaliforniaLaw.VEH.S21215

/-- Kind of road a pedicab is on (P11, P12). -/
inductive RoadKind where
  /-- A freeway. -/
  | freeway
  /-- A non-freeway highway with posted speed limit above 30 mph. -/
  | fastHighway
  /-- A non-freeway highway with posted speed limit of 30 mph or less. -/
  | slowHighway
  deriving DecidableEq, Repr

/-- Facts about one pedicab and its operation in one calendar year. Only pedicabs defined in Section 467.5(c) are covered (P16). -/
structure Case where
  /-- True if the pedicab is one defined in Section 467.5(c). If false, the article does not apply (P16). -/
  isSubdivisionC : Bool := true
  /-- Seating capacity: number of passengers (P02). -/
  seatingCapacity : Nat := 0
  /-- True if local ordinance or resolution authorizes the pedicab to operate in the local jurisdiction (P03). -/
  authorizedLocally : Bool := false
  /-- Age of the operator in years (P04). -/
  operatorAge : Nat := 0
  /-- True if the operator has a valid California driver's license (P04). -/
  operatorHasLicense : Bool := false
  /-- True if equipped with seatbelts for all passengers (P05). -/
  hasSeatbelts : Bool := false
  /-- True if equipped with seat backs (P05). -/
  hasSeatBacks : Bool := false
  /-- True if equipped with brakes (P05). -/
  hasBrakes : Bool := false
  /-- True if equipped with reflectors (P05). -/
  hasReflectors : Bool := false
  /-- True if equipped with headlights (P05). -/
  hasHeadlights : Bool := false
  /-- True if equipped with grab rails (P05). -/
  hasGrabRails : Bool := false
  /-- True if inspected within the year by the entity designated by the authorizing local jurisdiction (P06). -/
  inspectedAnnually : Bool := false
  /-- General liability insurance coverage the operator can establish, in cents (P09). -/
  generalLiabilityCents : Nat := 0
  /-- General umbrella insurance coverage in addition, in cents (P09). -/
  umbrellaCents : Nat := 0
  /-- True if the operator reported accidents for the year to the California Highway Patrol (P13). -/
  reportedAccidentsToCHP : Bool := false
  /-- True if the pedicab operated on a highway under local authority's jurisdiction (P11). -/
  operatedOnLocalHighway : Bool := false
  /-- True if a resolution or ordinance authorizes operating on that highway (P11). -/
  highwayAuthorized : Bool := false
  /-- Kind of road on which the pedicab was operated (P12). -/
  roadKind : RoadKind := RoadKind.slowHighway
  /-- True if the pedicab was on the freeway or fast highway only to cross at an intersection (P12). -/
  onlyCrossingAtIntersection : Bool := false
  /-- True if the pedicab loaded or unloaded passengers on a roadway or in the middle of a highway (P14). -/
  loadedOnRoadway : Bool := false
  /-- True if the pedicab was not kept as close as practicable to the right-hand curb or edge (P15). -/
  notNearRightEdge : Bool := false
  /-- True if the pedicab was away from the right edge only to overtake a vehicle, avoid a stationary object, or prepare a left turn (P15). -/
  rightEdgeExceptionApplies : Bool := false
  /-- True if the date in question is on or after January 1, 2017, when pre-existing non-compliant pedicabs must comply (P08). -/
  onOrAfter2017 : Bool := true
  deriving DecidableEq, Repr

/-- Helper: 1 if true, else 0. -/
def b2n (b : Bool) : Nat := if b then 1 else 0

-- P02: "The pedicab shall have a seating capacity for not more than 15 passengers."
def capacityViolation (c : Case) : Bool := decide (c.seatingCapacity > 15)

-- P03: "shall be authorized by local ordinance or resolution to operate within the applicable local jurisdiction."
def authViolation (c : Case) : Bool := !c.authorizedLocally

-- P04: "at least 21 years of age, with a valid California driver's license."
def operatorViolation (c : Case) : Bool := decide (c.operatorAge < 21) || !c.operatorHasLicense

-- P05/P08: "equipped with seatbelts for all passengers, seat backs, brakes, reflectors, headlights, and grab rails."
-- "A pedicab that does not meet these requirements shall meet these requirements by January 1, 2017"
-- Reading: equipment and inspection are only enforced from 2017 (see the open points above).
def equipmentViolation (c : Case) : Bool :=
  c.onOrAfter2017 &&
    !(c.hasSeatbelts && c.hasSeatBacks && c.hasBrakes && c.hasReflectors && c.hasHeadlights && c.hasGrabRails)

-- P06: "inspected annually for compliance ... by an entity designated by the local jurisdiction"
def inspectionViolation (c : Case) : Bool := c.onOrAfter2017 && !c.inspectedAnnually

-- P09: "$1,000,000 general liability ... and an additional $500,000 general umbrella"
-- Read as two separate minimums, each checked on its own.
def insuranceViolation (c : Case) : Bool :=
  decide (c.generalLiabilityCents < 100000000) || decide (c.umbrellaCents < 50000000)

-- P11: "shall not operate on any highway under the jurisdiction of the local authority unless authorized"
-- P12: "shall not operate on any freeway and shall not operate on any highway with a posted speed limit
-- in excess of 30 miles per hour, except to cross the highway at an intersection."
-- The "except" attaches to the P12 prohibitions only.
def roadViolation (c : Case) : Bool :=
  (c.operatedOnLocalHighway && !c.highwayAuthorized) ||
  ((c.roadKind == RoadKind.freeway || c.roadKind == RoadKind.fastHighway) && !c.onlyCrossingAtIntersection)

-- P13: "shall annually report to the Department of the California Highway Patrol ... any accidents"
def reportViolation (c : Case) : Bool := !c.reportedAccidentsToCHP

-- P14: "shall not load or unload passengers on roadways or in the middle of highways."
def loadingViolation (c : Case) : Bool := c.loadedOnRoadway

-- P15: "as close as practicable to the right-hand curb ... except when necessary to overtake another vehicle,
-- to avoid a stationary object, or when preparing to make a left turn."
def curbViolation (c : Case) : Bool := c.notNearRightEdge && !c.rightEdgeExceptionApplies

/-- Number of the requirements in subdivision (a)(1)-(9) that the pedicab violates (counting: capacity, local authorization, operator age/license, equipment, inspection, insurance, road/highway rules, accident report, loading, curb position; each at most once). Returns 0 if the article does not apply (P16). Does not cover local additional proof of financial responsibility (P10) or fees. -/
-- P16: "This article only applies to pedicabs defined by subdivision (c) of Section 467.5"
def violationCount (c : Case) : Nat :=
  if c.isSubdivisionC then
    b2n (capacityViolation c) + b2n (authViolation c) + b2n (operatorViolation c) +
    b2n (equipmentViolation c) + b2n (inspectionViolation c) + b2n (insuranceViolation c) +
    b2n (roadViolation c) + b2n (reportViolation c) + b2n (loadingViolation c) + b2n (curbViolation c)
  else 0

/-- 1 if the pedicab complies with every requirement of subdivision (a), else 0; 1 if the article does not apply (P16). -/
-- Compliant exactly when no violations.
def isCompliant (c : Case) : Nat := if violationCount c == 0 then 1 else 0

def okCase : Case :=
  { seatingCapacity := 4, authorizedLocally := true, operatorAge := 30, operatorHasLicense := true,
    hasSeatbelts := true, hasSeatBacks := true, hasBrakes := true, hasReflectors := true,
    hasHeadlights := true, hasGrabRails := true, inspectedAnnually := true,
    generalLiabilityCents := 100000000, umbrellaCents := 50000000, reportedAccidentsToCHP := true }

#guard violationCount okCase == 0
#guard isCompliant okCase == 1
#guard violationCount { okCase with seatingCapacity := 15 } == 0
#guard violationCount { okCase with seatingCapacity := 16 } == 1
#guard violationCount { okCase with operatorAge := 21 } == 0
#guard violationCount { okCase with operatorAge := 20 } == 1
#guard violationCount { okCase with generalLiabilityCents := 99999999 } == 1
#guard violationCount { okCase with umbrellaCents := 49999999 } == 1
#guard violationCount { okCase with roadKind := RoadKind.freeway } == 1
#guard violationCount { okCase with roadKind := RoadKind.freeway, onlyCrossingAtIntersection := true } == 0
#guard violationCount { okCase with hasBrakes := false, onOrAfter2017 := false } == 0
#guard violationCount { okCase with hasBrakes := false } == 1
#guard violationCount { okCase with operatedOnLocalHighway := true } == 1
#guard violationCount { okCase with notNearRightEdge := true, rightEdgeExceptionApplies := true } == 0
#guard isCompliant { okCase with isSubdivisionC := false, seatingCapacity := 99 } == 1
#guard violationCount { okCase with isSubdivisionC := false, seatingCapacity := 99 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fully compliant (P02 P03 P04 P05 P06 P09 P13): every requirement met at its limit
#guard (violationCount {seatingCapacity := 15, authorizedLocally := true, operatorAge := 21, operatorHasLicense := true, hasSeatbelts := true, hasSeatBacks := true, hasBrakes := true, hasReflectors := true, hasHeadlights := true, hasGrabRails := true, inspectedAnnually := true, generalLiabilityCents := 100000000, umbrellaCents := 50000000, reportedAccidentsToCHP := true} == 0)

-- fully compliant isCompliant (P01): no violations
#guard (isCompliant {seatingCapacity := 15, authorizedLocally := true, operatorAge := 21, operatorHasLicense := true, hasSeatbelts := true, hasSeatBacks := true, hasBrakes := true, hasReflectors := true, hasHeadlights := true, hasGrabRails := true, inspectedAnnually := true, generalLiabilityCents := 100000000, umbrellaCents := 50000000, reportedAccidentsToCHP := true} == 1)

-- 16 seats (P02): more than 15 passengers
#guard (violationCount {seatingCapacity := 16, authorizedLocally := true, operatorAge := 21, operatorHasLicense := true, hasSeatbelts := true, hasSeatBacks := true, hasBrakes := true, hasReflectors := true, hasHeadlights := true, hasGrabRails := true, inspectedAnnually := true, generalLiabilityCents := 100000000, umbrellaCents := 50000000, reportedAccidentsToCHP := true} == 1)

-- operator 20 (P04): under 21
#guard (violationCount {seatingCapacity := 15, authorizedLocally := true, operatorAge := 20, operatorHasLicense := true, hasSeatbelts := true, hasSeatBacks := true, hasBrakes := true, hasReflectors := true, hasHeadlights := true, hasGrabRails := true, inspectedAnnually := true, generalLiabilityCents := 100000000, umbrellaCents := 50000000, reportedAccidentsToCHP := true} == 1)

-- operator 20 without license counts once (P04): operator requirement counted at most once
#guard (violationCount {seatingCapacity := 15, authorizedLocally := true, operatorAge := 20, operatorHasLicense := false, hasSeatbelts := true, hasSeatBacks := true, hasBrakes := true, hasReflectors := true, hasHeadlights := true, hasGrabRails := true, inspectedAnnually := true, generalLiabilityCents := 100000000, umbrellaCents := 50000000, reportedAccidentsToCHP := true} == 1)

-- not locally authorized (P03): must be authorized by local ordinance
#guard (isCompliant {seatingCapacity := 15, authorizedLocally := false, operatorAge := 21, operatorHasLicense := true, hasSeatbelts := true, hasSeatBacks := true, hasBrakes := true, hasReflectors := true, hasHeadlights := true, hasGrabRails := true, inspectedAnnually := true, generalLiabilityCents := 100000000, umbrellaCents := 50000000, reportedAccidentsToCHP := true} == 0)

-- missing headlights and brakes counts once (P05): equipment counted at most once
#guard (violationCount {seatingCapacity := 15, authorizedLocally := true, operatorAge := 21, operatorHasLicense := true, hasSeatbelts := true, hasSeatBacks := true, hasBrakes := false, hasReflectors := true, hasHeadlights := false, hasGrabRails := true, inspectedAnnually := true, generalLiabilityCents := 100000000, umbrellaCents := 50000000, reportedAccidentsToCHP := true} == 1)

-- not inspected (P06): annual inspection required
#guard (violationCount {seatingCapacity := 15, authorizedLocally := true, operatorAge := 21, operatorHasLicense := true, hasSeatbelts := true, hasSeatBacks := true, hasBrakes := true, hasReflectors := true, hasHeadlights := true, hasGrabRails := true, inspectedAnnually := false, generalLiabilityCents := 100000000, umbrellaCents := 50000000, reportedAccidentsToCHP := true} == 1)

-- liability one cent short (P09): minimum $1,000,000 general liability
#guard (violationCount {seatingCapacity := 15, authorizedLocally := true, operatorAge := 21, operatorHasLicense := true, hasSeatbelts := true, hasSeatBacks := true, hasBrakes := true, hasReflectors := true, hasHeadlights := true, hasGrabRails := true, inspectedAnnually := true, generalLiabilityCents := 99999999, umbrellaCents := 50000000, reportedAccidentsToCHP := true} == 1)

-- umbrella one cent short (P09): additional $500,000 umbrella
#guard (isCompliant {seatingCapacity := 15, authorizedLocally := true, operatorAge := 21, operatorHasLicense := true, hasSeatbelts := true, hasSeatBacks := true, hasBrakes := true, hasReflectors := true, hasHeadlights := true, hasGrabRails := true, inspectedAnnually := true, generalLiabilityCents := 100000000, umbrellaCents := 49999999, reportedAccidentsToCHP := true} == 0)

-- no accident report (P13): annual report to CHP
#guard (violationCount {seatingCapacity := 15, authorizedLocally := true, operatorAge := 21, operatorHasLicense := true, hasSeatbelts := true, hasSeatBacks := true, hasBrakes := true, hasReflectors := true, hasHeadlights := true, hasGrabRails := true, inspectedAnnually := true, generalLiabilityCents := 100000000, umbrellaCents := 50000000, reportedAccidentsToCHP := false} == 1)

-- fast highway not crossing (P12): speed limit over 30 mph
#guard (violationCount {seatingCapacity := 15, authorizedLocally := true, operatorAge := 21, operatorHasLicense := true, hasSeatbelts := true, hasSeatBacks := true, hasBrakes := true, hasReflectors := true, hasHeadlights := true, hasGrabRails := true, inspectedAnnually := true, generalLiabilityCents := 100000000, umbrellaCents := 50000000, reportedAccidentsToCHP := true, roadKind := RoadKind.fastHighway, onlyCrossingAtIntersection := false} == 1)

-- fast highway crossing at intersection (P12): except to cross at an intersection
#guard (violationCount {seatingCapacity := 15, authorizedLocally := true, operatorAge := 21, operatorHasLicense := true, hasSeatbelts := true, hasSeatBacks := true, hasBrakes := true, hasReflectors := true, hasHeadlights := true, hasGrabRails := true, inspectedAnnually := true, generalLiabilityCents := 100000000, umbrellaCents := 50000000, reportedAccidentsToCHP := true, roadKind := RoadKind.fastHighway, onlyCrossingAtIntersection := true} == 0)

-- freeway not crossing (P12): no freeway operation
#guard (violationCount {seatingCapacity := 15, authorizedLocally := true, operatorAge := 21, operatorHasLicense := true, hasSeatbelts := true, hasSeatBacks := true, hasBrakes := true, hasReflectors := true, hasHeadlights := true, hasGrabRails := true, inspectedAnnually := true, generalLiabilityCents := 100000000, umbrellaCents := 50000000, reportedAccidentsToCHP := true, roadKind := RoadKind.freeway, onlyCrossingAtIntersection := false} == 1)

-- local highway unauthorized (P11): local highway needs authorization
#guard (violationCount {seatingCapacity := 15, authorizedLocally := true, operatorAge := 21, operatorHasLicense := true, hasSeatbelts := true, hasSeatBacks := true, hasBrakes := true, hasReflectors := true, hasHeadlights := true, hasGrabRails := true, inspectedAnnually := true, generalLiabilityCents := 100000000, umbrellaCents := 50000000, reportedAccidentsToCHP := true, operatedOnLocalHighway := true, highwayAuthorized := false} == 1)

-- local highway authorized (P11): authorized by resolution or ordinance
#guard (violationCount {seatingCapacity := 15, authorizedLocally := true, operatorAge := 21, operatorHasLicense := true, hasSeatbelts := true, hasSeatBacks := true, hasBrakes := true, hasReflectors := true, hasHeadlights := true, hasGrabRails := true, inspectedAnnually := true, generalLiabilityCents := 100000000, umbrellaCents := 50000000, reportedAccidentsToCHP := true, operatedOnLocalHighway := true, highwayAuthorized := true} == 0)

-- loading on roadway (P14): no loading on roadways
#guard (violationCount {seatingCapacity := 15, authorizedLocally := true, operatorAge := 21, operatorHasLicense := true, hasSeatbelts := true, hasSeatBacks := true, hasBrakes := true, hasReflectors := true, hasHeadlights := true, hasGrabRails := true, inspectedAnnually := true, generalLiabilityCents := 100000000, umbrellaCents := 50000000, reportedAccidentsToCHP := true, loadedOnRoadway := true} == 1)

-- away from right edge, no exception (P15): must keep right
#guard (violationCount {seatingCapacity := 15, authorizedLocally := true, operatorAge := 21, operatorHasLicense := true, hasSeatbelts := true, hasSeatBacks := true, hasBrakes := true, hasReflectors := true, hasHeadlights := true, hasGrabRails := true, inspectedAnnually := true, generalLiabilityCents := 100000000, umbrellaCents := 50000000, reportedAccidentsToCHP := true, notNearRightEdge := true, rightEdgeExceptionApplies := false} == 1)

-- away from right edge, exception (P15): overtaking, stationary object, or left turn
#guard (violationCount {seatingCapacity := 15, authorizedLocally := true, operatorAge := 21, operatorHasLicense := true, hasSeatbelts := true, hasSeatBacks := true, hasBrakes := true, hasReflectors := true, hasHeadlights := true, hasGrabRails := true, inspectedAnnually := true, generalLiabilityCents := 100000000, umbrellaCents := 50000000, reportedAccidentsToCHP := true, notNearRightEdge := true, rightEdgeExceptionApplies := true} == 0)

-- three violations (P02 P04 P14): capacity, operator age, loading
#guard (violationCount {seatingCapacity := 16, authorizedLocally := true, operatorAge := 20, operatorHasLicense := true, hasSeatbelts := true, hasSeatBacks := true, hasBrakes := true, hasReflectors := true, hasHeadlights := true, hasGrabRails := true, inspectedAnnually := true, generalLiabilityCents := 100000000, umbrellaCents := 50000000, reportedAccidentsToCHP := true, loadedOnRoadway := true} == 3)

-- all defaults (P03 P04 P05 P06 P09 P13): authorization, operator, equipment, inspection, insurance, report fail; capacity 0, slow highway, loading, curb fine
#guard (violationCount {} == 6)

-- not subdivision (c) count (P16): article does not apply
#guard (violationCount {isSubdivisionC := false, seatingCapacity := 20} == 0)

-- not subdivision (c) compliant (P16): article does not apply
#guard (isCompliant {isSubdivisionC := false, seatingCapacity := 20} == 1)

end CaliforniaLaw.VEH.S21215
