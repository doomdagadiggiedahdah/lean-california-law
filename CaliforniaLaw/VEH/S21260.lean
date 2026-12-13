/-!
# Vehicle Code § 21260

Status: **passed**

## The law

Stats. 2018, Ch. 564, Sec. 6 (SB 1151, 2017-18 session). In force from 2019-01-01.

**P01** (a) Except as provided in paragraph (1) of subdivision (b), or in an area where a neighborhood electric vehicle transportation plan has been adopted pursuant to Chapter 8 (commencing with Section 1965) of Division 2.5 of the Streets and Highways Code, the operator of a low-speed vehicle shall not operate the vehicle on any roadway with a speed limit in excess of 35 miles per hour.

**P02** (b) (1) The operator of a low-speed vehicle may cross a roadway with a speed limit in excess of 35 miles per hour if the crossing begins and ends on a roadway with a speed limit of 35 miles per hour or less and occurs at an intersection of approximately 90 degrees.

**P03** (2) Notwithstanding paragraph (1), the
operator of a low-speed vehicle shall not traverse an uncontrolled intersection with any state highway unless that intersection has been approved and authorized by the agency having primary traffic enforcement responsibilities for that crossing by a low-speed vehicle.
-/

/-!
## Choices made where the text is open

- P03 begins "Notwithstanding paragraph (1)" and is not limited to roads over 35 mph. I apply it to every movement, including in areas with an NEV plan and on roads at or below 35 mph. Please confirm.
- A crossing of a roadway at or below 35 mph is treated as permitted without needing the P02 conditions, since P01 only bars operating on roadways over 35 mph.
- "Approximately 90 degrees" and "uncontrolled intersection" are yes/no fields; where to draw those lines is for a court.
- An uncontrolled state-highway intersection crossing that is not approved, in an area with a NEV transportation plan: the plan exception is written into (a) only, but whether P03 still applies there is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- P03 bar applied even inside a NEV-plan area; P01's NEV-plan exception covers only subdivision (a), and P03 is 'notwithstanding paragraph (1)', so the code's reading is fair.
- P03 is applied whether or not the movement is flagged as a crossing and regardless of speed limit; consistent with 'traverse an uncontrolled intersection with any state highway'.
-/

namespace CaliforniaLaw.VEH.S21260

/-- One low-speed vehicle movement (VEH 21260). -/
structure Case where
  /-- P01: speed limit in miles per hour of the roadway being operated on, or (if crossing) the roadway being crossed. -/
  speedLimitMph : Nat := 25
  /-- P01: the area has a neighborhood electric vehicle transportation plan adopted under Streets and Highways Code Chapter 8 (commencing 1965) of Division 2.5. -/
  inAreaWithNevPlan : Bool := false
  /-- P02: the movement is a crossing of the roadway rather than travel along it. -/
  isCrossing : Bool := false
  /-- P02: the crossing begins and ends on roadways with speed limit of 35 mph or less. -/
  crossingStartsAndEndsOnRoadsAtOrBelow35 : Bool := false
  /-- P02: the crossing occurs at an intersection of approximately 90 degrees. -/
  intersectionApproximately90Degrees : Bool := false
  /-- P03: the crossing is of an uncontrolled intersection with a state highway. -/
  uncontrolledIntersectionWithStateHighway : Bool := false
  /-- P03: the agency with primary traffic enforcement responsibility has approved and authorized that intersection for low-speed vehicle crossing. -/
  intersectionApprovedByAgency : Bool := false
  deriving DecidableEq, Repr

/-- Whether the operator may lawfully make this movement under this section (P01-P03). 1 = permitted, 0 = prohibited. Does not cover other laws on low-speed vehicles. -/
-- P01: "Except as provided in paragraph (1) of subdivision (b), or in an area where a
-- neighborhood electric vehicle transportation plan has been adopted ..., the operator
-- of a low-speed vehicle shall not operate the vehicle on any roadway with a speed limit
-- in excess of 35 miles per hour."
-- P02: "may cross a roadway with a speed limit in excess of 35 miles per hour if the
-- crossing begins and ends on a roadway with a speed limit of 35 miles per hour or less
-- and occurs at an intersection of approximately 90 degrees."
-- P03: "Notwithstanding paragraph (1), the operator ... shall not traverse an
-- uncontrolled intersection with any state highway unless that intersection has been
-- approved and authorized ..."
-- Reading: the P03 bar applies everywhere, including NEV-plan areas (see questions).
def movementPermitted (c : Case) : Nat :=
  if c.uncontrolledIntersectionWithStateHighway && !c.intersectionApprovedByAgency then 0
  else if c.inAreaWithNevPlan then 1
  else if c.speedLimitMph ≤ 35 then 1
  else if c.isCrossing && c.crossingStartsAndEndsOnRoadsAtOrBelow35
      && c.intersectionApproximately90Degrees then 1
  else 0

#guard movementPermitted ({ speedLimitMph := 35 } : Case) == 1
#guard movementPermitted ({ speedLimitMph := 36 } : Case) == 0
#guard movementPermitted ({ speedLimitMph := 34 } : Case) == 1
#guard movementPermitted ({ speedLimitMph := 45, inAreaWithNevPlan := true } : Case) == 1
#guard movementPermitted ({ speedLimitMph := 45, isCrossing := true, crossingStartsAndEndsOnRoadsAtOrBelow35 := true, intersectionApproximately90Degrees := true } : Case) == 1
#guard movementPermitted ({ speedLimitMph := 45, isCrossing := true, crossingStartsAndEndsOnRoadsAtOrBelow35 := true } : Case) == 0
#guard movementPermitted ({ speedLimitMph := 45, isCrossing := true, intersectionApproximately90Degrees := true } : Case) == 0
#guard movementPermitted ({ speedLimitMph := 45, crossingStartsAndEndsOnRoadsAtOrBelow35 := true, intersectionApproximately90Degrees := true } : Case) == 0
#guard movementPermitted ({ isCrossing := true, uncontrolledIntersectionWithStateHighway := true } : Case) == 0
#guard movementPermitted ({ isCrossing := true, uncontrolledIntersectionWithStateHighway := true, intersectionApprovedByAgency := true } : Case) == 1
#guard movementPermitted ({ speedLimitMph := 45, inAreaWithNevPlan := true, uncontrolledIntersectionWithStateHighway := true } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- drive on 35 mph road (P01): 35 is not in excess of 35
#guard (movementPermitted {speedLimitMph := 35} == 1)

-- drive on 36 mph road (P01): in excess of 35
#guard (movementPermitted {speedLimitMph := 36} == 0)

-- drive on 34 mph road (P01): under limit
#guard (movementPermitted {speedLimitMph := 34} == 1)

-- default 25 (P01): 25 mph road
#guard (movementPermitted {} == 1)

-- drive on 45 road, no plan (P01): over 35
#guard (movementPermitted {speedLimitMph := 45} == 0)

-- drive on 45 road, NEV plan (P01): NEV plan area exception
#guard (movementPermitted {speedLimitMph := 45, inAreaWithNevPlan := true} == 1)

-- proper crossing of 45 road (P02): crossing exception
#guard (movementPermitted {speedLimitMph := 45, isCrossing := true, crossingStartsAndEndsOnRoadsAtOrBelow35 := true, intersectionApproximately90Degrees := true} == 1)

-- proper crossing of 36 road (P02): crossing exception
#guard (movementPermitted {speedLimitMph := 36, isCrossing := true, crossingStartsAndEndsOnRoadsAtOrBelow35 := true, intersectionApproximately90Degrees := true} == 1)

-- crossing not at 90 degrees (P02): needs approx 90 degree intersection
#guard (movementPermitted {speedLimitMph := 45, isCrossing := true, crossingStartsAndEndsOnRoadsAtOrBelow35 := true, intersectionApproximately90Degrees := false} == 0)

-- crossing not from 35 roads (P02): must begin and end on 35-or-less roads
#guard (movementPermitted {speedLimitMph := 45, isCrossing := true, crossingStartsAndEndsOnRoadsAtOrBelow35 := false, intersectionApproximately90Degrees := true} == 0)

-- crossing, uncontrolled state highway, not approved (P02 P03): notwithstanding (1), needs approval
#guard (movementPermitted {speedLimitMph := 45, isCrossing := true, crossingStartsAndEndsOnRoadsAtOrBelow35 := true, intersectionApproximately90Degrees := true, uncontrolledIntersectionWithStateHighway := true, intersectionApprovedByAgency := false} == 0)

-- crossing, uncontrolled state highway, approved (P02 P03): approved by agency
#guard (movementPermitted {speedLimitMph := 45, isCrossing := true, crossingStartsAndEndsOnRoadsAtOrBelow35 := true, intersectionApproximately90Degrees := true, uncontrolledIntersectionWithStateHighway := true, intersectionApprovedByAgency := true} == 1)

-- crossing 30 mph state highway uncontrolled, not approved (P03): shall not traverse unless approved
#guard (movementPermitted {speedLimitMph := 30, isCrossing := true, crossingStartsAndEndsOnRoadsAtOrBelow35 := true, intersectionApproximately90Degrees := true, uncontrolledIntersectionWithStateHighway := true} == 0)

-- crossing 30 mph road, odd angle (P01): road not over 35, (a) doesn't bar it
#guard (movementPermitted {speedLimitMph := 30, isCrossing := true} == 1)

-- crossing 35 mph road, odd angle (P01): 35 is not over 35
#guard (movementPermitted {speedLimitMph := 35, isCrossing := true} == 1)

-- crossing 36 road, no conditions (P01 P02): over 35, exception not met
#guard (movementPermitted {speedLimitMph := 36, isCrossing := true} == 0)

-- crossing 45 in NEV plan area, odd angle (P01): NEV plan area exception to (a)
#guard (movementPermitted {speedLimitMph := 45, isCrossing := true, inAreaWithNevPlan := true} == 1)

end CaliforniaLaw.VEH.S21260
