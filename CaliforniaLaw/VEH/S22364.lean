/-!
# Vehicle Code § 22364

Status: **passed**

## The law

Stats. 1982, Ch. 681, Sec. 84. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** Whenever the Department of Transportation determines, upon the basis of an engineering and traffic survey, that the safe and orderly movement of traffic upon any state highway will be facilitated by the establishment of different speed limits for the various lanes of traffic, the department may place signs upon the state highway, or any portion thereof.

**P02** The signs shall designate the speed limits for each of the lanes of traffic.
-/

/-!
## Choices made where the text is open

- Must signsCompliant also require that the signs were placed under the authority (state highway and survey)? Plainest reading used: no, it only checks that each lane is designated.
- Whether signs that designate each lane are "compliant" when the Department had no authority to place them (not a state highway or no survey determination).
-/

/-!
## Points a checker marked as unclear or missing

- P01 — 'determination by the Department, based on an engineering and traffic survey, that lane-specific limits facilitate safe and orderly movement' is merged into one Boolean. Since all of those parts are required together, the merge does not change any answer.
- P02 is modeled separately as signsCompliant and is not a condition of the authority to sign. That is a fair reading of 'shall designate' as a requirement on the signs themselves.
-/

namespace CaliforniaLaw.VEH.S22364

/-- Facts about one proposed signing. -/
structure Case where
  /-- The roadway is a state highway (or portion of one) (P01). -/
  isStateHighway : Bool := false
  /-- The Department of Transportation has made a determination, based on an engineering and traffic survey, that different speed limits for various lanes will facilitate safe and orderly movement of traffic (P01). -/
  surveyDeterminationMade : Bool := false
  /-- The signs designate the speed limit for each lane of traffic (P02). -/
  signsDesignateEachLane : Bool := false
  deriving DecidableEq, Repr

/-- Whether the Department of Transportation may place signs establishing different lane speed limits: state highway and survey-based determination made. Not covered: whether it must, or signs on other roads. The signs-designate-each-lane field is not a condition of the authority. -/
-- "Whenever the Department of Transportation determines, upon the basis of an engineering and traffic survey, that the safe and orderly movement of traffic upon any state highway will be facilitated by the establishment of different speed limits for the various lanes of traffic, the department may place signs upon the state highway, or any portion thereof."
def maySignLaneLimits (c : Case) : Bool :=
  c.isStateHighway && c.surveyDeterminationMade

/-- Whether the signs as placed satisfy the requirement to designate speed limits for each lane (P02). -/
-- "The signs shall designate the speed limits for each of the lanes of traffic."
-- Reading: depends only on the signs, not on the authority conditions.
def signsCompliant (c : Case) : Bool :=
  c.signsDesignateEachLane

#guard maySignLaneLimits { isStateHighway := true, surveyDeterminationMade := true } = true
#guard maySignLaneLimits { isStateHighway := true } = false
#guard maySignLaneLimits { surveyDeterminationMade := true } = false
#guard maySignLaneLimits {} = false
#guard maySignLaneLimits { isStateHighway := true, surveyDeterminationMade := true, signsDesignateEachLane := true } = true
#guard signsCompliant { signsDesignateEachLane := true } = true
#guard signsCompliant {} = false
#guard signsCompliant { isStateHighway := true, surveyDeterminationMade := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- state highway with survey determination (P01): both conditions met
#guard (maySignLaneLimits {isStateHighway := true, surveyDeterminationMade := true} == true)

-- state highway, no determination (P01): needs survey-based determination
#guard (maySignLaneLimits {isStateHighway := true, surveyDeterminationMade := false} == false)

-- not state highway, determination (P01): only state highways
#guard (maySignLaneLimits {isStateHighway := false, surveyDeterminationMade := true} == false)

-- neither (P01): no condition met
#guard (maySignLaneLimits {isStateHighway := false, surveyDeterminationMade := false} == false)

-- authority regardless of sign content (false) (P01 P02): sign content is not a condition of authority
#guard (maySignLaneLimits {isStateHighway := true, surveyDeterminationMade := true, signsDesignateEachLane := false} == true)

-- authority with compliant signs (P01 P02): both conditions met
#guard (maySignLaneLimits {isStateHighway := true, surveyDeterminationMade := true, signsDesignateEachLane := true} == true)

-- compliant signs, no authority (P01): compliant signs don't create authority
#guard (maySignLaneLimits {isStateHighway := false, surveyDeterminationMade := false, signsDesignateEachLane := true} == false)

-- compliant signs, highway no survey (P01): survey determination required
#guard (maySignLaneLimits {isStateHighway := true, surveyDeterminationMade := false, signsDesignateEachLane := true} == false)

-- signs designate each lane (P02): signs designate limits for each lane
#guard (signsCompliant {isStateHighway := true, surveyDeterminationMade := true, signsDesignateEachLane := true} == true)

-- signs do not designate each lane (P02): must designate for each lane
#guard (signsCompliant {isStateHighway := true, surveyDeterminationMade := true, signsDesignateEachLane := false} == false)

-- default case, no designation (P02): signs do not designate each lane
#guard (signsCompliant {isStateHighway := true} == false)

-- designation on highway without survey (P02): no per-lane designation
#guard (signsCompliant {isStateHighway := true, surveyDeterminationMade := false, signsDesignateEachLane := false} == false)

end CaliforniaLaw.VEH.S22364
