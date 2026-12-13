/-!
# Vehicle Code § 22358.7

Status: **passed**

## The law

Stats. 2025, Ch. 287, Sec. 3 (AB 1014, 2025-26 session). In force from 2026-01-01.

**P01** (a) If the Department of Transportation or a local authority, after completing an engineering and traffic survey, finds that the speed limit is still more than is reasonable or safe, the Department of Transportation may or the local authority may, by ordinance, determine and declare a prima facie speed limit that has been reduced an additional five miles per hour for either or both of the
following reasons:

**P02** (1) The portion of highway has been designated as a safety corridor.

**P03** The Department of Transportation or a local authority shall not deem more than one-fifth of their streets as safety corridors.

**P04** (2) The portion of highway is adjacent to any land or facility that generates high concentrations of bicyclists or pedestrians, especially those from vulnerable groups such as children, seniors, persons with disabilities, and the unhoused.

**P05** (b) (1) As used in this section, “safety corridor” shall be defined by the Department of Transportation in the next revision of the California Manual on Uniform Traffic Control Devices.

**P06** In making this determination, the Department of Transportation shall consider highways that have the highest number of serious injuries and fatalities based on collision data that may be derived from, but not limited to, the Statewide Integrated Traffic Records System.

**P07** (2) The
Department of Transportation shall, in the next revision of the California Manual on Uniform Traffic Control Devices, determine what constitutes land or facilities that generate high concentrations of bicyclists and pedestrians, as used in paragraph (2) of subdivision (a).

**P08** In making this determination, the Department of Transportation shall consider density, road use type, and bicycle and pedestrian infrastructure present on a section of highway.

**P09** (c) A peace officer shall issue only warning citations for violations of exceeding the speed limit by 10 miles per hour or less for the first 30 days that a lower speed limit is in effect as authorized by this section.
-/

/-!
## Choices made where the text is open

- Is "the first 30 days" inclusive of a citation when daysLowerLimitInEffect is exactly 30? I counted 30 as inside (warning only) and 31 as outside.
- Does the one-fifth limit in P03 bar only the safety-corridor reason, leaving the pedestrian/bicyclist reason available? I read it that way.
- Is "one-fifth" met exactly at 20 percent? I allowed exactly one fifth (5 * corridor streets <= total streets).
- If both reasons apply, is the reduction still only five mph? I read "either or both" as a single five mph reduction.
- Does the P09 warning rule apply only when the lower limit was validly adopted under this section? The header says the days count is for a limit adopted under this section, so I did not re-check validity inside warningOnly.
- Caltrans does not act "by ordinance"; I follow the header and require declaredByOrdinance for both kinds of authority.
- Exactly 30 days in effect: "the first 30 days" may or may not include a count of 30, depending on whether the count is days elapsed or the current day number.
- Safety corridors above one-fifth of streets: P03 forbids deeming them, but it does not say whether a reduction that relies on such a corridor is void.
- Caltrans with declaredByOrdinance false: the ordinance requirement is written for local authorities.
- Whether warningOnly requires the lower limit to have been validly adopted (the answers here use a valid adoption).
- A day count of 0.
-/

/-!
## Points a checker marked as unclear or missing

- 'first 30 days' modeled as daysLowerLimitInEffect <= 30. Whether day 30 or day 31 is the last warning day depends on whether the count starts at 0 or 1.
- the one-fifth cap is treated as making the safety-corridor reason unavailable when exceeded, rather than only as a separate duty on the authority. Fair reading.
- Caltrans need not act 'by ordinance' (only local authorities must). The code requires declaredByOrdinance for both, with the field doc telling users to set it true for Caltrans, so the answer is not forced wrong.
-/

namespace CaliforniaLaw.VEH.S22358_7

structure Case where
  /-- The authority acting is the Department of Transportation (true) or a local authority (false) (P01). -/
  isCaltrans : Bool := false
  /-- An engineering and traffic survey has been completed (P01). -/
  surveyCompleted : Bool := false
  /-- The authority found, after the survey, that the speed limit is still more than reasonable or safe (P01). -/
  foundStillUnsafe : Bool := false
  /-- For a local authority, the reduction was declared by ordinance (P01). Caltrans: set true if it made the declaration. -/
  declaredByOrdinance : Bool := false
  /-- The portion of highway is designated a safety corridor (P02). -/
  isSafetyCorridor : Bool := false
  /-- The portion of highway is adjacent to land or facility generating high concentrations of bicyclists or pedestrians, as determined under P07/P08 (P04). -/
  adjacentToHighPedBikeGenerator : Bool := false
  /-- Number of the authority's streets already deemed safety corridors, counting this one if designated (P03). -/
  safetyCorridorStreets : Nat := 0
  /-- Total number of the authority's streets (P03). -/
  totalStreets : Nat := 0
  /-- Days the lower speed limit adopted under this section has been in effect, at the time of a citation (P09). -/
  daysLowerLimitInEffect : Nat := 0
  /-- Miles per hour by which the driver exceeded the speed limit (P09). -/
  mphOverLimit : Nat := 0
  deriving DecidableEq, Repr

/- Helper: the safety corridor reason.
   P02: "The portion of highway has been designated as a safety corridor."
   P03: "shall not deem more than one-fifth of their streets as safety corridors."
   Reading: the reason is available only if corridor streets (counting this one) are at most one fifth of all streets, i.e. 5 * corridor <= total. -/
def corridorReasonOk (c : Case) : Bool :=
  c.isSafetyCorridor && decide (c.safetyCorridorStreets * 5 ≤ c.totalStreets)

/-- Additional miles per hour by which the prima facie speed limit may be reduced under this section for this highway portion (0 if not authorized). Does NOT cover the underlying base limit. -/
/- P01: "If the Department of Transportation or a local authority, after completing an engineering and traffic survey, finds that the speed limit is still more than is reasonable or safe, ... by ordinance, determine and declare a prima facie speed limit that has been reduced an additional five miles per hour for either or both of the following reasons"
   Reading: either reason, or both, gives the same single five mph reduction (not ten). -/
def additionalReductionMph (c : Case) : Nat :=
  if c.surveyCompleted && c.foundStillUnsafe && c.declaredByOrdinance &&
      (corridorReasonOk c || c.adjacentToHighPedBikeGenerator) then 5 else 0

/-- True if a peace officer may issue only warning citations (no fine citation) for this speeding violation under P09. Does NOT cover other speeding rules. -/
/- P09: "A peace officer shall issue only warning citations for violations of exceeding the speed limit by 10 miles per hour or less for the first 30 days that a lower speed limit is in effect as authorized by this section."
   Reading: both conditions must hold; 30 days and 10 mph are inclusive. -/
def warningOnly (c : Case) : Bool :=
  decide (c.daysLowerLimitInEffect ≤ 30) && decide (c.mphOverLimit ≤ 10)

#guard additionalReductionMph { surveyCompleted := true, foundStillUnsafe := true, declaredByOrdinance := true, adjacentToHighPedBikeGenerator := true } = 5
#guard additionalReductionMph { surveyCompleted := true, foundStillUnsafe := true, declaredByOrdinance := true, isSafetyCorridor := true, adjacentToHighPedBikeGenerator := true, safetyCorridorStreets := 1, totalStreets := 5 } = 5
#guard additionalReductionMph { surveyCompleted := true, foundStillUnsafe := true, declaredByOrdinance := true, isSafetyCorridor := true, safetyCorridorStreets := 1, totalStreets := 5 } = 5
#guard additionalReductionMph { surveyCompleted := true, foundStillUnsafe := true, declaredByOrdinance := true, isSafetyCorridor := true, safetyCorridorStreets := 2, totalStreets := 5 } = 0
#guard additionalReductionMph { surveyCompleted := true, foundStillUnsafe := true, declaredByOrdinance := true, isSafetyCorridor := true, adjacentToHighPedBikeGenerator := true, safetyCorridorStreets := 2, totalStreets := 5 } = 5
#guard additionalReductionMph { foundStillUnsafe := true, declaredByOrdinance := true, adjacentToHighPedBikeGenerator := true } = 0
#guard additionalReductionMph { surveyCompleted := true, declaredByOrdinance := true, adjacentToHighPedBikeGenerator := true } = 0
#guard additionalReductionMph { surveyCompleted := true, foundStillUnsafe := true, adjacentToHighPedBikeGenerator := true } = 0
#guard additionalReductionMph { surveyCompleted := true, foundStillUnsafe := true, declaredByOrdinance := true } = 0
#guard warningOnly { daysLowerLimitInEffect := 30, mphOverLimit := 10 } = true
#guard warningOnly { daysLowerLimitInEffect := 31, mphOverLimit := 10 } = false
#guard warningOnly { daysLowerLimitInEffect := 30, mphOverLimit := 11 } = false
#guard warningOnly { daysLowerLimitInEffect := 1, mphOverLimit := 0 } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- local authority, adjacent to ped/bike generator, all steps (P01 P04): survey, finding, ordinance, and reason (2) present: additional 5 mph
#guard (additionalReductionMph {surveyCompleted := true, foundStillUnsafe := true, declaredByOrdinance := true, adjacentToHighPedBikeGenerator := true} == 5)

-- Caltrans, adjacent, declared (P01 P04): Caltrans may declare the reduction
#guard (additionalReductionMph {isCaltrans := true, surveyCompleted := true, foundStillUnsafe := true, declaredByOrdinance := true, adjacentToHighPedBikeGenerator := true} == 5)

-- no survey (P01): reduction requires completing an engineering and traffic survey
#guard (additionalReductionMph {surveyCompleted := false, foundStillUnsafe := true, declaredByOrdinance := true, adjacentToHighPedBikeGenerator := true} == 0)

-- survey but not found unsafe (P01): requires finding limit still more than reasonable or safe
#guard (additionalReductionMph {surveyCompleted := true, foundStillUnsafe := false, declaredByOrdinance := true, adjacentToHighPedBikeGenerator := true} == 0)

-- local authority without ordinance (P01): local authority may reduce only by ordinance
#guard (additionalReductionMph {surveyCompleted := true, foundStillUnsafe := true, declaredByOrdinance := false, adjacentToHighPedBikeGenerator := true} == 0)

-- no qualifying reason (P01 P02 P04): neither safety corridor nor adjacent to ped/bike generator
#guard (additionalReductionMph {surveyCompleted := true, foundStillUnsafe := true, declaredByOrdinance := true} == 0)

-- both reasons gives still 5 (P01 P02 P04): for either or both reasons, an additional five mph (not ten)
#guard (additionalReductionMph {surveyCompleted := true, foundStillUnsafe := true, declaredByOrdinance := true, adjacentToHighPedBikeGenerator := true, isSafetyCorridor := true, safetyCorridorStreets := 1, totalStreets := 10} == 5)

-- safety corridor exactly one-fifth (P02 P03): 20 of 100 is not more than one-fifth
#guard (additionalReductionMph {surveyCompleted := true, foundStillUnsafe := true, declaredByOrdinance := true, isSafetyCorridor := true, safetyCorridorStreets := 20, totalStreets := 100} == 5)

-- safety corridor under one-fifth (P02 P03): 19 of 100 within the cap
#guard (additionalReductionMph {surveyCompleted := true, foundStillUnsafe := true, declaredByOrdinance := true, isSafetyCorridor := true, safetyCorridorStreets := 19, totalStreets := 100} == 5)

-- warning: day 1, 10 over (P09): 10 mph or less within first 30 days
#guard (warningOnly {surveyCompleted := true, foundStillUnsafe := true, declaredByOrdinance := true, adjacentToHighPedBikeGenerator := true, daysLowerLimitInEffect := 1, mphOverLimit := 10} == true)

-- warning: 29 days, 10 over (P09): still in first 30 days, exactly at 10 mph limit
#guard (warningOnly {surveyCompleted := true, foundStillUnsafe := true, declaredByOrdinance := true, adjacentToHighPedBikeGenerator := true, daysLowerLimitInEffect := 29, mphOverLimit := 10} == true)

-- 31 days, 5 over (P09): past the first 30 days
#guard (warningOnly {surveyCompleted := true, foundStillUnsafe := true, declaredByOrdinance := true, adjacentToHighPedBikeGenerator := true, daysLowerLimitInEffect := 31, mphOverLimit := 5} == false)

-- 15 days, 11 over (P09): more than 10 mph over
#guard (warningOnly {surveyCompleted := true, foundStillUnsafe := true, declaredByOrdinance := true, adjacentToHighPedBikeGenerator := true, daysLowerLimitInEffect := 15, mphOverLimit := 11} == false)

-- 15 days, 1 over (P09): within both limits
#guard (warningOnly {surveyCompleted := true, foundStillUnsafe := true, declaredByOrdinance := true, adjacentToHighPedBikeGenerator := true, daysLowerLimitInEffect := 15, mphOverLimit := 1} == true)

-- 45 days, 11 over (P09): both limits exceeded
#guard (warningOnly {surveyCompleted := true, foundStillUnsafe := true, declaredByOrdinance := true, adjacentToHighPedBikeGenerator := true, daysLowerLimitInEffect := 45, mphOverLimit := 11} == false)

end CaliforniaLaw.VEH.S22358_7
