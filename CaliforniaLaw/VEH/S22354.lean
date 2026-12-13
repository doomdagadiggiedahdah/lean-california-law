/-!
# Vehicle Code § 22354

Status: **passed**

## The law

Stats. 2021, Ch. 690, Sec. 4 (AB 43, 2021-22 session). In force from 2022-01-01.

**P01** (a) Whenever the Department of Transportation determines upon the basis of an engineering and traffic survey that the limit of 65 miles per hour is more than is reasonable or safe upon any portion of a state highway where the limit of 65 miles is applicable, the department may determine and declare a prima facie speed limit of 60, 55, 50, 45, 40, 35, 30, 25, 20, or 15 miles per hour, whichever is found most appropriate to facilitate the orderly movement of traffic and is reasonable and safe, which declared prima facie speed limit shall be effective when appropriate signs giving notice thereof are erected upon the highway.

**P02** (b) This section shall
become operative on the date specified in subdivision (c) of Section 22366.
-/

/-!
## Choices made where the text is open

- P01 says the department declares whichever limit "is found most appropriate to facilitate the orderly movement of traffic and is reasonable and safe". That is left to the department and possibly a court. I do not check it, as the header says.
- The date in Section 22366(c) is outside this section. It is taken from the header's sectionOperative field.
- P01 says the department "may" declare a limit. I treated a declared limit as effective only when the survey finding, a permitted value and the signs are all present. The section does not say what a declaration without a survey does. I made it ineffective.
- The signs must be "appropriate". The header gives a yes/no field.
-/

/-!
## Points a checker marked as unclear or missing

- the operative date in 22366(c) is reduced to a boolean, sectionOperative.
- the model does not check whether the declared value was the one 'found most appropriate to facilitate the orderly movement of traffic and ... reasonable and safe'. Its docs say so.
-/

namespace CaliforniaLaw.VEH.S22354

/-- Facts about one portion of a state highway. Source: VEH 22354. -/
structure Case where
  /-- The portion is on a state highway. P01 -/
  isStateHighway : Bool := true
  /-- The 65 mph limit currently applies to the portion. P01 -/
  limit65Applies : Bool := true
  /-- Caltrans did an engineering and traffic survey and determined on that basis that 65 mph is more than reasonable or safe. P01 -/
  surveyFoundSixtyFiveTooHigh : Bool := false
  /-- Caltrans declared a prima facie limit; the value in mph it declared (0 if none declared). P01 -/
  declaredLimitMph : Nat := 0
  /-- Appropriate signs giving notice of the declared limit have been erected on the highway. P01 -/
  signsErected : Bool := false
  /-- The section is operative, i.e. the date in Section 22366(c) has arrived. P02 -/
  sectionOperative : Bool := true
  deriving DecidableEq, Repr

/-- Helper: the declared value is one of 60, 55, 50, 45, 40, 35, 30, 25, 20, 15. -/
def isAllowedLimit (n : Nat) : Bool :=
  [60, 55, 50, 45, 40, 35, 30, 25, 20, 15].contains n

/-- The prima facie speed limit in mph that is effective under this section for the portion; 0 if none is effective (not declared, declared value not one of 60,55,50,45,40,35,30,25,20,15, survey condition unmet, signs not erected, or section not operative). Does NOT say whether the declared limit was "most appropriate". -/
/- P01: "Whenever the Department of Transportation determines upon the basis of an engineering and
   traffic survey that the limit of 65 miles per hour is more than is reasonable or safe upon any
   portion of a state highway where the limit of 65 miles is applicable, the department may
   determine and declare a prima facie speed limit of 60, 55, 50, 45, 40, 35, 30, 25, 20, or 15
   miles per hour ... which declared prima facie speed limit shall be effective when appropriate
   signs giving notice thereof are erected upon the highway."
   P02: "This section shall become operative on the date specified in subdivision (c) of Section
   22366." -/
def effectiveLimitMph (c : Case) : Nat :=
  if c.isStateHighway && c.limit65Applies && c.surveyFoundSixtyFiveTooHigh
      && c.signsErected && c.sectionOperative && isAllowedLimit c.declaredLimitMph
  then c.declaredLimitMph else 0

#guard effectiveLimitMph ({ surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 55, signsErected := true } : Case) = 55
#guard effectiveLimitMph ({ surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 60, signsErected := true } : Case) = 60
#guard effectiveLimitMph ({ surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 15, signsErected := true } : Case) = 15
#guard effectiveLimitMph ({ surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 65, signsErected := true } : Case) = 0
#guard effectiveLimitMph ({ surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 10, signsErected := true } : Case) = 0
#guard effectiveLimitMph ({ surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 56, signsErected := true } : Case) = 0
#guard effectiveLimitMph ({ surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 0, signsErected := true } : Case) = 0
#guard effectiveLimitMph ({ surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 55 } : Case) = 0
#guard effectiveLimitMph ({ declaredLimitMph := 55, signsErected := true } : Case) = 0
#guard effectiveLimitMph ({ surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 55, signsErected := true, sectionOperative := false } : Case) = 0
#guard effectiveLimitMph ({ surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 55, signsErected := true, isStateHighway := false } : Case) = 0
#guard effectiveLimitMph ({ surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 55, signsErected := true, limit65Applies := false } : Case) = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 55 declared, all met (P01): 55 in list, signs erected
#guard (effectiveLimitMph {surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 55, signsErected := true} == 55)

-- 60 declared top of list (P01): 60 is allowed
#guard (effectiveLimitMph {surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 60, signsErected := true} == 60)

-- 15 declared bottom of list (P01): 15 is allowed
#guard (effectiveLimitMph {surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 15, signsErected := true} == 15)

-- 20 declared (P01): 20 is allowed
#guard (effectiveLimitMph {surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 20, signsErected := true} == 20)

-- 25 declared (P01): 25 is allowed
#guard (effectiveLimitMph {surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 25, signsErected := true} == 25)

-- 65 declared (P01): 65 is not in the list
#guard (effectiveLimitMph {surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 65, signsErected := true} == 0)

-- 70 declared (P01): not in the list
#guard (effectiveLimitMph {surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 70, signsErected := true} == 0)

-- 10 declared (P01): below 15, not in list
#guard (effectiveLimitMph {surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 10, signsErected := true} == 0)

-- 52 declared (P01): not a listed value
#guard (effectiveLimitMph {surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 52, signsErected := true} == 0)

-- signs not erected (P01): effective only when signs erected
#guard (effectiveLimitMph {surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 55, signsErected := false} == 0)

-- no survey finding (P01): requires survey determination
#guard (effectiveLimitMph {surveyFoundSixtyFiveTooHigh := false, declaredLimitMph := 55, signsErected := true} == 0)

-- section not operative (P02): operative only on date in 22366(c)
#guard (effectiveLimitMph {surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 55, signsErected := true, sectionOperative := false} == 0)

-- not a state highway (P01): only state highways
#guard (effectiveLimitMph {isStateHighway := false, surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 55, signsErected := true} == 0)

-- 65 limit not applicable (P01): only where 65 limit applies
#guard (effectiveLimitMph {limit65Applies := false, surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 55, signsErected := true} == 0)

-- nothing declared (P01): no declaration
#guard (effectiveLimitMph {surveyFoundSixtyFiveTooHigh := true, declaredLimitMph := 0, signsErected := true} == 0)

end CaliforniaLaw.VEH.S22354
