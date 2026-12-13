/-!
# Vehicle Code § 22362

Status: **passed**

## The law

Stats. 1970, Ch. 515. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** It is prima facie a violation of the basic speed law for any person to operate a vehicle in excess of the posted speed limit upon any portion of a highway where officers or employees of the agency having jurisdiction of the same, or any contractor of the agency or his employees, are at work on the roadway or within the right-of-way so close thereto as to be endangered by passing traffic.

**P02** This section applies only when appropriate signs, indicating the limits of the restricted zone, and the speed limit applicable therein, are placed by such agency within 400 feet of each end of such zone.

**P03** The signs shall display the figures indicating the applicable limit, which shall not be less than 25 miles per hour, and shall indicate the purpose of the speed restriction.

**P04** Nothing in this section shall be deemed to relieve any operator of a vehicle from complying with the basic speed law.
-/

/-!
## Choices made where the text is open

- Speed is compared to the posted limit (postedLimitMph) not the sign limit. If they differ which governs? Assumed: posted limit.
- Must the signs be within 400 feet at both ends, and does the header measure that correctly? Assumed: each distance must be 400 or less.
- The header has no field for whether the signs were placed within 400 feet of each end separately from the distance fields; assumed the distance fields are enough.
- Posted limit on the highway differs from the limit shown on the work-zone signs: which figure "in excess of the posted speed limit" refers to is not settled.
-/

/-!
## Points a checker marked as unclear or missing

- postedLimitMph and signLimitMph are separate fields. P02 implies the zone signs post the applicable limit, so they should normally be the same. The code compares speed against postedLimitMph, which is a fair reading.
- 'within 400 feet' is treated as <= 400, inclusive.
- In P01, 'so close thereto as to be endangered by passing traffic' grammatically qualifies only workers 'within the right-of-way'. Workers 'on the roadway' qualify without it. The facts merge both locations into workersAtWork, and the code always requires workersEndangered. So a case with workers on the roadway who are not found endangered gives 0, where the words would allow a prima facie violation. There is no field for whether the workers are on the roadway or only in the right-of-way.
-/

namespace CaliforniaLaw.VEH.S22362

/-- Facts about a driver passing a roadway work zone (VEH 22362). -/
structure Case where
  /-- The vehicle's speed in miles per hour (P01). -/
  speedMph : Nat := 0
  /-- The posted speed limit in miles per hour on that portion of highway (P01). -/
  postedLimitMph : Nat := 0
  /-- Agency officers, employees, or contractors (or their employees) are at work on the roadway or in the right-of-way (P01). -/
  workersAtWork : Bool := false
  /-- The workers are so close that passing traffic endangers them (P01). -/
  workersEndangered : Bool := false
  /-- Signs marking the zone limits and the zone speed limit were placed by the agency (P02). -/
  signsPlacedByAgency : Bool := false
  /-- Distance in feet from the sign at the start end of the zone to that end (P02). -/
  startSignDistanceFeet : Nat := 0
  /-- Distance in feet from the sign at the finish end of the zone to that end (P02). -/
  endSignDistanceFeet : Nat := 0
  /-- Signs display the numeric limit (P03). -/
  signsShowLimitFigures : Bool := false
  /-- The limit shown on the signs, in miles per hour (P03). -/
  signLimitMph : Nat := 0
  /-- Signs state the purpose of the speed restriction (P03). -/
  signsShowPurpose : Bool := false
  deriving DecidableEq, Repr

/-- 1 if driving is prima facie a violation of the basic speed law under this section, else 0 (P01-P03).
Does NOT cover whether the driver separately violated the basic speed law itself (P04). -/
/- P01: "prima facie a violation of the basic speed law ... to operate a vehicle in excess of the posted speed limit ... where officers or employees ... are at work ... so close thereto as to be endangered by passing traffic."
   P02: "applies only when appropriate signs ... are placed by such agency within 400 feet of each end of such zone."
   P03: "The signs shall display the figures ... not be less than 25 miles per hour, and shall indicate the purpose".
   Plainest reading: "posted speed limit" in P01 is postedLimitMph; the 25 mph floor applies to the sign limit. -/
def prima_facie_violation (c : Case) : Nat :=
  if c.speedMph > c.postedLimitMph && c.workersAtWork && c.workersEndangered &&
     c.signsPlacedByAgency && c.startSignDistanceFeet ≤ 400 && c.endSignDistanceFeet ≤ 400 &&
     c.signsShowLimitFigures && c.signLimitMph ≥ 25 && c.signsShowPurpose
  then 1 else 0

def baseCase : Case :=
  { speedMph := 40, postedLimitMph := 35, workersAtWork := true, workersEndangered := true,
    signsPlacedByAgency := true, startSignDistanceFeet := 400, endSignDistanceFeet := 400,
    signsShowLimitFigures := true, signLimitMph := 35, signsShowPurpose := true }

#guard prima_facie_violation baseCase = 1
#guard prima_facie_violation { baseCase with speedMph := 35 } = 0
#guard prima_facie_violation { baseCase with speedMph := 36 } = 1
#guard prima_facie_violation { baseCase with speedMph := 34 } = 0
#guard prima_facie_violation { baseCase with startSignDistanceFeet := 401 } = 0
#guard prima_facie_violation { baseCase with endSignDistanceFeet := 401 } = 0
#guard prima_facie_violation { baseCase with signLimitMph := 24 } = 0
#guard prima_facie_violation { baseCase with signLimitMph := 25 } = 1
#guard prima_facie_violation { baseCase with signsShowPurpose := false } = 0
#guard prima_facie_violation { baseCase with workersEndangered := false } = 0
#guard prima_facie_violation { baseCase with signsPlacedByAgency := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions, signs at 400 ft (P01 P02 P03): in excess of limit, workers endangered, signs within 400 feet
#guard (prima_facie_violation {speedMph := 40, postedLimitMph := 35, workersAtWork := true, workersEndangered := true, signsPlacedByAgency := true, startSignDistanceFeet := 400, endSignDistanceFeet := 400, signsShowLimitFigures := true, signLimitMph := 35, signsShowPurpose := true} == 1)

-- speed equals limit (P01): not in excess of posted limit
#guard (prima_facie_violation {speedMph := 35, postedLimitMph := 35, workersAtWork := true, workersEndangered := true, signsPlacedByAgency := true, startSignDistanceFeet := 400, endSignDistanceFeet := 400, signsShowLimitFigures := true, signLimitMph := 35, signsShowPurpose := true} == 0)

-- speed one over limit (P01): 36 exceeds 35
#guard (prima_facie_violation {speedMph := 36, postedLimitMph := 35, workersAtWork := true, workersEndangered := true, signsPlacedByAgency := true, startSignDistanceFeet := 400, endSignDistanceFeet := 400, signsShowLimitFigures := true, signLimitMph := 35, signsShowPurpose := true} == 1)

-- start sign 401 ft (P02): signs must be within 400 feet of each end
#guard (prima_facie_violation {speedMph := 40, postedLimitMph := 35, workersAtWork := true, workersEndangered := true, signsPlacedByAgency := true, startSignDistanceFeet := 401, endSignDistanceFeet := 400, signsShowLimitFigures := true, signLimitMph := 35, signsShowPurpose := true} == 0)

-- end sign 401 ft (P02): signs must be within 400 feet of each end
#guard (prima_facie_violation {speedMph := 40, postedLimitMph := 35, workersAtWork := true, workersEndangered := true, signsPlacedByAgency := true, startSignDistanceFeet := 400, endSignDistanceFeet := 401, signsShowLimitFigures := true, signLimitMph := 35, signsShowPurpose := true} == 0)

-- signs 399 and 100 ft (P02): both within 400 feet
#guard (prima_facie_violation {speedMph := 40, postedLimitMph := 35, workersAtWork := true, workersEndangered := true, signsPlacedByAgency := true, startSignDistanceFeet := 399, endSignDistanceFeet := 100, signsShowLimitFigures := true, signLimitMph := 35, signsShowPurpose := true} == 1)

-- both signs 401 ft (P02): neither sign within 400 feet
#guard (prima_facie_violation {speedMph := 60, postedLimitMph := 35, workersAtWork := true, workersEndangered := true, signsPlacedByAgency := true, startSignDistanceFeet := 401, endSignDistanceFeet := 401, signsShowLimitFigures := true, signLimitMph := 35, signsShowPurpose := true} == 0)

-- no workers at work (P01): P01 requires workers at work
#guard (prima_facie_violation {speedMph := 40, postedLimitMph := 35, workersAtWork := false, workersEndangered := false, signsPlacedByAgency := true, startSignDistanceFeet := 400, endSignDistanceFeet := 400, signsShowLimitFigures := true, signLimitMph := 35, signsShowPurpose := true} == 0)

-- workers not endangered (P01): P01 requires workers so close as to be endangered
#guard (prima_facie_violation {speedMph := 40, postedLimitMph := 35, workersAtWork := true, workersEndangered := false, signsPlacedByAgency := true, startSignDistanceFeet := 400, endSignDistanceFeet := 400, signsShowLimitFigures := true, signLimitMph := 35, signsShowPurpose := true} == 0)

-- signs not placed by agency (P02): section applies only when signs placed by the agency
#guard (prima_facie_violation {speedMph := 40, postedLimitMph := 35, workersAtWork := true, workersEndangered := true, signsPlacedByAgency := false, startSignDistanceFeet := 400, endSignDistanceFeet := 400, signsShowLimitFigures := true, signLimitMph := 35, signsShowPurpose := true} == 0)

-- sign limit exactly 25 (P01 P03): limit not less than 25 is allowed
#guard (prima_facie_violation {speedMph := 26, postedLimitMph := 25, workersAtWork := true, workersEndangered := true, signsPlacedByAgency := true, startSignDistanceFeet := 200, endSignDistanceFeet := 200, signsShowLimitFigures := true, signLimitMph := 25, signsShowPurpose := true} == 1)

-- sign limit 24 (P02 P03): applicable limit shall not be less than 25; signs not appropriate
#guard (prima_facie_violation {speedMph := 30, postedLimitMph := 24, workersAtWork := true, workersEndangered := true, signsPlacedByAgency := true, startSignDistanceFeet := 200, endSignDistanceFeet := 200, signsShowLimitFigures := true, signLimitMph := 24, signsShowPurpose := true} == 0)

-- sign limit 26, speed 26 (P01 P03): speed not in excess
#guard (prima_facie_violation {speedMph := 26, postedLimitMph := 26, workersAtWork := true, workersEndangered := true, signsPlacedByAgency := true, startSignDistanceFeet := 200, endSignDistanceFeet := 200, signsShowLimitFigures := true, signLimitMph := 26, signsShowPurpose := true} == 0)

-- signs lack purpose (P03): signs shall indicate the purpose
#guard (prima_facie_violation {speedMph := 40, postedLimitMph := 35, workersAtWork := true, workersEndangered := true, signsPlacedByAgency := true, startSignDistanceFeet := 400, endSignDistanceFeet := 400, signsShowLimitFigures := true, signLimitMph := 35, signsShowPurpose := false} == 0)

-- signs lack figures (P03): signs shall display the figures
#guard (prima_facie_violation {speedMph := 40, postedLimitMph := 35, workersAtWork := true, workersEndangered := true, signsPlacedByAgency := true, startSignDistanceFeet := 400, endSignDistanceFeet := 400, signsShowLimitFigures := false, signLimitMph := 35, signsShowPurpose := true} == 0)

end CaliforniaLaw.VEH.S22362
