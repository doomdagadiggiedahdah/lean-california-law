/-!
# Vehicle Code § 22360

Status: **passed**

## The law

Stats. 1995, Ch. 766, Sec. 33 (SB 726, 1995-96 session). In force from 1996-01-01.

**P01** (a) Whenever a local authority determines upon the basis of an engineering and traffic survey that the limit of 65 miles per hour is more than is reasonable or safe upon any portion of a highway other than a state highway for a distance of not exceeding 2,000 feet in length between districts, either business or residence, the local authority may determine and declare a reasonable and safe prima facie limit thereon lower than 65 miles per hour, but not less than 25 miles per hour, which declared prima facie speed limit shall be effective when appropriate signs giving notice thereof are erected upon the street or highway.

**P02** (b) This section shall become operative on the date specified in subdivision (c) of Section 22366.
-/

/-!
## Choices made where the text is open

- "not exceeding 2,000 feet" and "not less than 25" are read as inclusive (2000 ft and 25 mph allowed).
- Does the "between districts" condition apply to the whole portion of highway? I required it.
- Header gap: no field says whether the declared limit is "reasonable and safe"; I assumed the survey flag covers it.
- A highway portion of length 0 feet.
-/

/-!
## Points a checker marked as unclear or missing

- Speeds and lengths are whole numbers, so fractional mph or feet cannot be expressed. Every boundary (2000 ft inclusive, 25 mph inclusive, below 65 mph strictly) matches the text.
-/

namespace CaliforniaLaw.VEH.S22360

structure Case where
  /-- The local authority made its determination on the basis of an engineering and traffic survey (P01). -/
  hasEngineeringTrafficSurvey : Bool := false
  /-- The survey shows the 65 mph limit is more than reasonable or safe on the portion of highway (P01). -/
  limit65TooHigh : Bool := false
  /-- The highway portion is a state highway (P01). -/
  isStateHighway : Bool := false
  /-- Length of the highway portion, in feet (P01). -/
  lengthFeet : Nat := 0
  /-- The portion lies between districts, either business or residence (P01). -/
  isBetweenDistricts : Bool := false
  /-- The prima facie limit the local authority declares, in miles per hour (P01). -/
  declaredLimitMph : Nat := 65
  /-- Appropriate signs giving notice of the declared limit are erected on the street or highway (P01). -/
  signsErected : Bool := false
  /-- The date specified in subdivision (c) of Section 22366 has arrived, so this section is operative (P02). -/
  sectionOperative : Bool := false
  deriving DecidableEq, Repr

/-- True if the local authority may validly declare the stated lower prima facie limit under this section (P01, P02). Does not cover whether the limit is already effective (signs), nor other limits. -/
-- "(a) Whenever a local authority determines upon the basis of an engineering and traffic survey
-- that the limit of 65 miles per hour is more than is reasonable or safe upon any portion of a
-- highway other than a state highway for a distance of not exceeding 2,000 feet in length between
-- districts, either business or residence, the local authority may determine and declare a
-- reasonable and safe prima facie limit thereon lower than 65 miles per hour, but not less than
-- 25 miles per hour" and "(b) This section shall become operative on the date specified in (c)
-- of Section 22366."
def mayDeclareLimit (c : Case) : Bool :=
  c.sectionOperative && c.hasEngineeringTrafficSurvey && c.limit65TooHigh && !c.isStateHighway
    && c.lengthFeet ≤ 2000 && c.isBetweenDistricts
    && 25 ≤ c.declaredLimitMph && c.declaredLimitMph < 65

/-- True if the declared prima facie limit is in effect (valid declaration under this section, and signs erected) (P01). Does not cover enforcement or penalties. -/
-- "which declared prima facie speed limit shall be effective when appropriate signs giving notice
-- thereof are erected upon the street or highway."
def limitIsEffective (c : Case) : Bool :=
  mayDeclareLimit c && c.signsErected

#guard mayDeclareLimit ({ hasEngineeringTrafficSurvey := true, limit65TooHigh := true, lengthFeet := 2000, isBetweenDistricts := true, declaredLimitMph := 25, sectionOperative := true } : Case) == true
#guard mayDeclareLimit ({ hasEngineeringTrafficSurvey := true, limit65TooHigh := true, lengthFeet := 2001, isBetweenDistricts := true, declaredLimitMph := 25, sectionOperative := true } : Case) == false
#guard mayDeclareLimit ({ hasEngineeringTrafficSurvey := true, limit65TooHigh := true, lengthFeet := 2000, isBetweenDistricts := true, declaredLimitMph := 24, sectionOperative := true } : Case) == false
#guard mayDeclareLimit ({ hasEngineeringTrafficSurvey := true, limit65TooHigh := true, lengthFeet := 2000, isBetweenDistricts := true, declaredLimitMph := 64, sectionOperative := true } : Case) == true
#guard mayDeclareLimit ({ hasEngineeringTrafficSurvey := true, limit65TooHigh := true, lengthFeet := 2000, isBetweenDistricts := true, declaredLimitMph := 65, sectionOperative := true } : Case) == false
#guard mayDeclareLimit ({ hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isStateHighway := true, isBetweenDistricts := true, declaredLimitMph := 40, sectionOperative := true } : Case) == false
#guard mayDeclareLimit ({ hasEngineeringTrafficSurvey := false, limit65TooHigh := true, isBetweenDistricts := true, declaredLimitMph := 40, sectionOperative := true } : Case) == false
#guard mayDeclareLimit ({ hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isBetweenDistricts := true, declaredLimitMph := 40, sectionOperative := false } : Case) == false
#guard limitIsEffective ({ hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isBetweenDistricts := true, declaredLimitMph := 40, sectionOperative := true, signsErected := true } : Case) == true
#guard limitIsEffective ({ hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isBetweenDistricts := true, declaredLimitMph := 40, sectionOperative := true, signsErected := false } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- valid declaration 45 mph, 1500 ft (P01 P02): all conditions met
#guard (mayDeclareLimit {hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isStateHighway := false, lengthFeet := 1500, isBetweenDistricts := true, declaredLimitMph := 45, sectionOperative := true} == true)

-- length exactly 2000 ft (P01): not exceeding 2,000 feet
#guard (mayDeclareLimit {hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isStateHighway := false, lengthFeet := 2000, isBetweenDistricts := true, declaredLimitMph := 45, sectionOperative := true} == true)

-- length 1999 ft (P01): under 2,000 feet
#guard (mayDeclareLimit {hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isStateHighway := false, lengthFeet := 1999, isBetweenDistricts := true, declaredLimitMph := 45, sectionOperative := true} == true)

-- length 2001 ft (P01): exceeds 2,000 feet
#guard (mayDeclareLimit {hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isStateHighway := false, lengthFeet := 2001, isBetweenDistricts := true, declaredLimitMph := 45, sectionOperative := true} == false)

-- declared 25 mph (P01): not less than 25
#guard (mayDeclareLimit {hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isStateHighway := false, lengthFeet := 1500, isBetweenDistricts := true, declaredLimitMph := 25, sectionOperative := true} == true)

-- declared 24 mph (P01): less than 25
#guard (mayDeclareLimit {hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isStateHighway := false, lengthFeet := 1500, isBetweenDistricts := true, declaredLimitMph := 24, sectionOperative := true} == false)

-- declared 26 mph (P01): between 25 and 65
#guard (mayDeclareLimit {hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isStateHighway := false, lengthFeet := 1500, isBetweenDistricts := true, declaredLimitMph := 26, sectionOperative := true} == true)

-- declared 64 mph (P01): lower than 65
#guard (mayDeclareLimit {hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isStateHighway := false, lengthFeet := 1500, isBetweenDistricts := true, declaredLimitMph := 64, sectionOperative := true} == true)

-- declared 65 mph (P01): must be lower than 65
#guard (mayDeclareLimit {hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isStateHighway := false, lengthFeet := 1500, isBetweenDistricts := true, declaredLimitMph := 65, sectionOperative := true} == false)

-- state highway (P01): highway other than a state highway
#guard (mayDeclareLimit {hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isStateHighway := true, lengthFeet := 1500, isBetweenDistricts := true, declaredLimitMph := 45, sectionOperative := true} == false)

-- no survey (P01): requires engineering and traffic survey
#guard (mayDeclareLimit {hasEngineeringTrafficSurvey := false, limit65TooHigh := true, isStateHighway := false, lengthFeet := 1500, isBetweenDistricts := true, declaredLimitMph := 45, sectionOperative := true} == false)

-- 65 not too high (P01): must determine 65 is more than reasonable or safe
#guard (mayDeclareLimit {hasEngineeringTrafficSurvey := true, limit65TooHigh := false, isStateHighway := false, lengthFeet := 1500, isBetweenDistricts := true, declaredLimitMph := 45, sectionOperative := true} == false)

-- not between districts (P01): between districts required
#guard (mayDeclareLimit {hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isStateHighway := false, lengthFeet := 1500, isBetweenDistricts := false, declaredLimitMph := 45, sectionOperative := true} == false)

-- section not operative (P02): operative only on Sec. 22366(c) date
#guard (mayDeclareLimit {hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isStateHighway := false, lengthFeet := 1500, isBetweenDistricts := true, declaredLimitMph := 45, sectionOperative := false} == false)

-- may declare without signs (P01): signs affect effectiveness, not declaration
#guard (mayDeclareLimit {hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isStateHighway := false, lengthFeet := 1500, isBetweenDistricts := true, declaredLimitMph := 45, signsErected := false, sectionOperative := true} == true)

-- effective with signs (P01): valid declaration and signs erected
#guard (limitIsEffective {hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isStateHighway := false, lengthFeet := 1500, isBetweenDistricts := true, declaredLimitMph := 45, signsErected := true, sectionOperative := true} == true)

-- not effective without signs (P01): effective when signs are erected
#guard (limitIsEffective {hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isStateHighway := false, lengthFeet := 1500, isBetweenDistricts := true, declaredLimitMph := 45, signsErected := false, sectionOperative := true} == false)

-- signs but too long (P01): no valid declaration
#guard (limitIsEffective {hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isStateHighway := false, lengthFeet := 2001, isBetweenDistricts := true, declaredLimitMph := 45, signsErected := true, sectionOperative := true} == false)

-- signs but 24 mph (P01): below 25 not valid
#guard (limitIsEffective {hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isStateHighway := false, lengthFeet := 1500, isBetweenDistricts := true, declaredLimitMph := 24, signsErected := true, sectionOperative := true} == false)

-- signs but section not operative (P01 P02): section not yet operative
#guard (limitIsEffective {hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isStateHighway := false, lengthFeet := 2000, isBetweenDistricts := true, declaredLimitMph := 25, signsErected := true, sectionOperative := false} == false)

-- effective at both limits (P01): 2000 ft and 25 mph both allowed
#guard (limitIsEffective {hasEngineeringTrafficSurvey := true, limit65TooHigh := true, isStateHighway := false, lengthFeet := 2000, isBetweenDistricts := true, declaredLimitMph := 25, signsErected := true, sectionOperative := true} == true)

end CaliforniaLaw.VEH.S22360
