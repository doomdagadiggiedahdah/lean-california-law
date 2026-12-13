/-!
# Vehicle Code § 22358.3

Status: **passed**

## The law

Stats. 1972, Ch. 1095. In force from between 1972-01-01 and 1974-01-01 (exact day not in files).

**P01** Whenever a local authority determines upon the basis of an engineering and traffic survey that the prima facie speed limit of 25 miles per hour in a business or residence district or in a public park on any street having a roadway not exceeding 25 feet in width, other than a state highway, is more than is reasonable or safe, the local authority may, by ordinance or resolution, determine and declare a prima facie speed limit of 20 or 15 miles per hour, whichever is found most appropriate and is reasonable and safe.

**P02** The declared prima facie limit shall be effective when appropriate signs giving notice thereof are erected upon the street.
-/

/-!
## Choices made where the text is open

- "Reasonable and safe" and "most appropriate" are judgments of the local authority. I take them as the header's single fact `declaredIsMostAppropriate`.
- "In a business or residence district or in a public park on any street having a roadway not exceeding 25 feet": the width limit could apply only to the park or to all areas. I applied it to all.
- The section does not say whether a local authority could ever pick a limit other than 20 or 15, or whether the survey must be current. I only accept 20 or 15.
- Whether "appropriate signs" were erected is taken as one fact; what counts as appropriate is for a person.
-/

namespace CaliforniaLaw.VEH.S22358_3

/-- Kind of area (P01). -/
inductive Area where
  /-- Business district. -/
  | business
  /-- Residence district. -/
  | residence
  /-- Public park. -/
  | publicPark
  /-- Any other area. -/
  | other
  deriving DecidableEq, Repr

/-- A street and a local authority's action. -/
structure Case where
  /-- The prima facie speed limit in miles per hour that applies without any declaration under this section (P01). -/
  baseLimitMph : Nat := 25
  /-- The kind of area the street is in (P01). -/
  area : Area := Area.residence
  /-- Width of the roadway in feet (P01). -/
  roadwayWidthFeet : Nat := 25
  /-- The street is a state highway (P01). -/
  isStateHighway : Bool := false
  /-- The local authority determined, on the basis of an engineering and traffic survey, that 25 mph is more than reasonable or safe (P01). -/
  surveyFoundLimitTooHigh : Bool := false
  /-- The local authority declared a limit by ordinance or resolution (P01). -/
  declared : Bool := false
  /-- The declared limit in miles per hour; only 20 or 15 are allowed (P01). -/
  declaredLimitMph : Nat := 0
  /-- The declared limit is the most appropriate and reasonable and safe of 20 or 15 (P01). -/
  declaredIsMostAppropriate : Bool := false
  /-- Appropriate signs giving notice of the limit have been erected on the street (P02). -/
  signsErected : Bool := false
  deriving DecidableEq, Repr

/- "Whenever a local authority determines upon the basis of an engineering and traffic
   survey that the prima facie speed limit of 25 miles per hour in a business or residence
   district or in a public park on any street having a roadway not exceeding 25 feet in
   width, other than a state highway, is more than is reasonable or safe, the local
   authority may, by ordinance or resolution, determine and declare a prima facie speed
   limit of 20 or 15 miles per hour, whichever is found most appropriate and is reasonable
   and safe." -/
def declarationValid (c : Case) : Bool :=
  decide (c.baseLimitMph = 25)
    && (match c.area with
        | Area.other => false
        | _ => true)
    && decide (c.roadwayWidthFeet ≤ 25)
    && !c.isStateHighway
    && c.surveyFoundLimitTooHigh
    && c.declared
    && (decide (c.declaredLimitMph = 20) || decide (c.declaredLimitMph = 15))
    && c.declaredIsMostAppropriate

/-- The prima facie speed limit in miles per hour in effect on the street: the declared limit if the declaration is valid (base limit 25, business/residence/park area, roadway 25 feet or less, not a state highway, survey finding, declared 20 or 15 and most appropriate) and signs are erected; otherwise baseLimitMph (P01, P02). -/
/- "The declared prima facie limit shall be effective when appropriate signs giving notice
   thereof are erected upon the street."
   Reading chosen: valid declaration AND signs erected; otherwise the base limit. -/
def effectiveLimitMph (c : Case) : Nat :=
  if declarationValid c && c.signsErected then c.declaredLimitMph else c.baseLimitMph

#guard effectiveLimitMph { declared := true, declaredLimitMph := 20, surveyFoundLimitTooHigh := true, declaredIsMostAppropriate := true, signsErected := true } == 20
#guard effectiveLimitMph { declared := true, declaredLimitMph := 15, surveyFoundLimitTooHigh := true, declaredIsMostAppropriate := true, signsErected := true } == 15
#guard effectiveLimitMph { declared := true, declaredLimitMph := 20, surveyFoundLimitTooHigh := true, declaredIsMostAppropriate := true, signsErected := false } == 25
#guard effectiveLimitMph { declared := true, declaredLimitMph := 20, surveyFoundLimitTooHigh := true, declaredIsMostAppropriate := true, signsErected := true, roadwayWidthFeet := 25 } == 20
#guard effectiveLimitMph { declared := true, declaredLimitMph := 20, surveyFoundLimitTooHigh := true, declaredIsMostAppropriate := true, signsErected := true, roadwayWidthFeet := 26 } == 25
#guard effectiveLimitMph { declared := true, declaredLimitMph := 20, surveyFoundLimitTooHigh := true, declaredIsMostAppropriate := true, signsErected := true, isStateHighway := true } == 25
#guard effectiveLimitMph { declared := true, declaredLimitMph := 20, surveyFoundLimitTooHigh := false, declaredIsMostAppropriate := true, signsErected := true } == 25
#guard effectiveLimitMph { declared := true, declaredLimitMph := 10, surveyFoundLimitTooHigh := true, declaredIsMostAppropriate := true, signsErected := true } == 25
#guard effectiveLimitMph { declared := true, declaredLimitMph := 20, surveyFoundLimitTooHigh := true, declaredIsMostAppropriate := true, signsErected := true, area := Area.other } == 25
#guard effectiveLimitMph { declared := true, declaredLimitMph := 20, surveyFoundLimitTooHigh := true, declaredIsMostAppropriate := true, signsErected := true, area := Area.publicPark } == 20
#guard effectiveLimitMph { declared := true, declaredLimitMph := 20, surveyFoundLimitTooHigh := true, declaredIsMostAppropriate := true, signsErected := true, baseLimitMph := 35 } == 35
#guard effectiveLimitMph { } == 25
#guard effectiveLimitMph { declared := false, declaredLimitMph := 20, surveyFoundLimitTooHigh := true, declaredIsMostAppropriate := true, signsErected := true } == 25

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- valid 20 mph declaration with signs (P01 P02): all conditions met
#guard (effectiveLimitMph {surveyFoundLimitTooHigh := true, declared := true, declaredLimitMph := 20, declaredIsMostAppropriate := true, signsErected := true} == 20)

-- valid 15 mph declaration with signs (P01 P02): 15 is allowed
#guard (effectiveLimitMph {surveyFoundLimitTooHigh := true, declared := true, declaredLimitMph := 15, declaredIsMostAppropriate := true, signsErected := true} == 15)

-- no signs (P02): effective only when signs erected
#guard (effectiveLimitMph {surveyFoundLimitTooHigh := true, declared := true, declaredLimitMph := 20, declaredIsMostAppropriate := true, signsErected := false} == 25)

-- roadway 26 feet (P01): roadway must not exceed 25 feet
#guard (effectiveLimitMph {roadwayWidthFeet := 26, surveyFoundLimitTooHigh := true, declared := true, declaredLimitMph := 20, declaredIsMostAppropriate := true, signsErected := true} == 25)

-- roadway 24 feet (P01): under 25 feet
#guard (effectiveLimitMph {roadwayWidthFeet := 24, surveyFoundLimitTooHigh := true, declared := true, declaredLimitMph := 20, declaredIsMostAppropriate := true, signsErected := true} == 20)

-- state highway (P01): state highways excluded
#guard (effectiveLimitMph {isStateHighway := true, surveyFoundLimitTooHigh := true, declared := true, declaredLimitMph := 20, declaredIsMostAppropriate := true, signsErected := true} == 25)

-- other area (P01): only business, residence, park
#guard (effectiveLimitMph {area := Area.other, surveyFoundLimitTooHigh := true, declared := true, declaredLimitMph := 20, declaredIsMostAppropriate := true, signsErected := true} == 25)

-- business district (P01): business district qualifies
#guard (effectiveLimitMph {area := Area.business, surveyFoundLimitTooHigh := true, declared := true, declaredLimitMph := 15, declaredIsMostAppropriate := true, signsErected := true} == 15)

-- public park (P01): public park qualifies
#guard (effectiveLimitMph {area := Area.publicPark, surveyFoundLimitTooHigh := true, declared := true, declaredLimitMph := 20, declaredIsMostAppropriate := true, signsErected := true} == 20)

-- declared 10 mph (P01): only 20 or 15 allowed
#guard (effectiveLimitMph {surveyFoundLimitTooHigh := true, declared := true, declaredLimitMph := 10, declaredIsMostAppropriate := true, signsErected := true} == 25)

-- no survey finding (P01): survey determination required
#guard (effectiveLimitMph {surveyFoundLimitTooHigh := false, declared := true, declaredLimitMph := 20, declaredIsMostAppropriate := true, signsErected := true} == 25)

-- not most appropriate (P01): must be the one found most appropriate
#guard (effectiveLimitMph {surveyFoundLimitTooHigh := true, declared := true, declaredLimitMph := 20, declaredIsMostAppropriate := false, signsErected := true} == 25)

-- not declared (P01): ordinance or resolution required
#guard (effectiveLimitMph {surveyFoundLimitTooHigh := true, declared := false, declaredLimitMph := 20, declaredIsMostAppropriate := true, signsErected := true} == 25)

-- base limit 30 (P01): only applies where prima facie limit is 25
#guard (effectiveLimitMph {baseLimitMph := 30, surveyFoundLimitTooHigh := true, declared := true, declaredLimitMph := 20, declaredIsMostAppropriate := true, signsErected := true} == 30)

-- defaults (P01): nothing declared
#guard (effectiveLimitMph {} == 25)

end CaliforniaLaw.VEH.S22358_3
