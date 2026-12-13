/-!
# Vehicle Code § 22413

Status: **passed**

## The law

Stats. 1959, Ch. 318. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Whenever a local authority determines upon the basis of an engineering and traffic survey that the prima facie limit of 25 miles per hour is more than is reasonable and safe on any portion of a street having a grade in excess of 10 percent, the local authority may by ordinance determine and declare a maximum limit of 20 or 15 miles per hour, whichever is found most appropriate and is reasonable and safe.

**P02** The declared maximum speed shall be effective when appropriate signs giving notice thereof are erected upon the street.
-/

/-!
## Choices made where the text is open

- "whichever is found most appropriate and is reasonable and safe": read as a single yes/no fact (declaredLimitIsMostAppropriate); who decides it and whether a court reviews it is left open.
- Effective date of the section is not in the files (between 1959-01-01 and 1961-01-01); no date rule is modelled.
- Grade "in excess of 10 percent" is read as strictly more than 100 tenths of a percent.
- Whether a declared 20 or 15 limit that was not the one found "most appropriate" (declaredLimitIsMostAppropriate false) is still in effect: the header summary omits this condition though P01 mentions it.
-/

/-!
## Points a checker marked as unclear or missing

- grade is in whole tenths of a percent, so a grade such as 10.05 percent (in excess of 10) cannot be expressed; 100 tenths gives 'not in excess'.
-/

namespace CaliforniaLaw.VEH.S22413

/-- One street portion and a local authority's action (VEH 22413). Speeds in miles per hour; grade in tenths of a percent. -/
structure Case where
  /-- The local authority made an engineering and traffic survey (P01). -/
  surveyDone : Bool := false
  /-- On the basis of the survey the local authority determined the prima facie 25 mph limit is more than reasonable and safe on this portion (P01). -/
  findsPrimaFacie25TooHigh : Bool := false
  /-- Grade of the street portion in tenths of a percent (more than 100 means grade in excess of 10 percent) (P01). -/
  gradeTenthsPercent : Nat := 0
  /-- The local authority adopted an ordinance declaring a maximum limit (P01). -/
  ordinanceAdopted : Bool := false
  /-- The limit declared in the ordinance, in mph (P01). -/
  declaredLimitMph : Nat := 25
  /-- The declared limit (20 or 15) is the one the authority found most appropriate and reasonable and safe (P01). -/
  declaredLimitIsMostAppropriate : Bool := false
  /-- Appropriate signs giving notice of the declared maximum were erected on the street (P02). -/
  signsErected : Bool := false
  deriving DecidableEq, Repr

/-- Whether the declared 20 or 15 mph maximum is validly declared and in effect on this portion (survey, grade over 10 percent, ordinance with 20 or 15 mph, signs) (P01, P02). -/
/- P01: "Whenever a local authority determines upon the basis of an engineering and traffic survey that the prima facie limit of 25 miles per hour is more than is reasonable and safe on any portion of a street having a grade in excess of 10 percent, the local authority may by ordinance determine and declare a maximum limit of 20 or 15 miles per hour, whichever is found most appropriate and is reasonable and safe."
   P02: "The declared maximum speed shall be effective when appropriate signs giving notice thereof are erected upon the street." -/
def declaredLimitInEffect (c : Case) : Bool :=
  c.surveyDone && c.findsPrimaFacie25TooHigh && decide (c.gradeTenthsPercent > 100)
    && c.ordinanceAdopted && (c.declaredLimitMph == 20 || c.declaredLimitMph == 15)
    && c.declaredLimitIsMostAppropriate && c.signsErected

/-- Speed limit in mph on this portion: the declared limit if in effect, otherwise the prima facie limit of 25 mph named in the section. Does NOT cover other speed laws (P01, P02). -/
/- P01: "the prima facie limit of 25 miles per hour"; P02: effective when signs erected. -/
def applicableLimitMph (c : Case) : Nat :=
  if declaredLimitInEffect c then c.declaredLimitMph else 25

#guard declaredLimitInEffect { surveyDone := true, findsPrimaFacie25TooHigh := true, gradeTenthsPercent := 101, ordinanceAdopted := true, declaredLimitMph := 20, declaredLimitIsMostAppropriate := true, signsErected := true } = true
#guard declaredLimitInEffect { surveyDone := true, findsPrimaFacie25TooHigh := true, gradeTenthsPercent := 100, ordinanceAdopted := true, declaredLimitMph := 20, declaredLimitIsMostAppropriate := true, signsErected := true } = false
#guard declaredLimitInEffect { surveyDone := true, findsPrimaFacie25TooHigh := true, gradeTenthsPercent := 150, ordinanceAdopted := true, declaredLimitMph := 15, declaredLimitIsMostAppropriate := true, signsErected := true } = true
#guard declaredLimitInEffect { surveyDone := true, findsPrimaFacie25TooHigh := true, gradeTenthsPercent := 150, ordinanceAdopted := true, declaredLimitMph := 18, declaredLimitIsMostAppropriate := true, signsErected := true } = false
#guard declaredLimitInEffect { surveyDone := true, findsPrimaFacie25TooHigh := true, gradeTenthsPercent := 150, ordinanceAdopted := true, declaredLimitMph := 20, declaredLimitIsMostAppropriate := true, signsErected := false } = false
#guard declaredLimitInEffect { surveyDone := false, findsPrimaFacie25TooHigh := true, gradeTenthsPercent := 150, ordinanceAdopted := true, declaredLimitMph := 20, declaredLimitIsMostAppropriate := true, signsErected := true } = false
#guard applicableLimitMph { surveyDone := true, findsPrimaFacie25TooHigh := true, gradeTenthsPercent := 150, ordinanceAdopted := true, declaredLimitMph := 15, declaredLimitIsMostAppropriate := true, signsErected := true } = 15
#guard applicableLimitMph { surveyDone := true, findsPrimaFacie25TooHigh := true, gradeTenthsPercent := 150, ordinanceAdopted := true, declaredLimitMph := 15, declaredLimitIsMostAppropriate := true, signsErected := false } = 25
#guard applicableLimitMph {} = 25

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met, 20 mph, grade 10.1% (P01 P02): every condition met
#guard (declaredLimitInEffect {surveyDone := true, findsPrimaFacie25TooHigh := true, gradeTenthsPercent := 101, ordinanceAdopted := true, declaredLimitMph := 20, declaredLimitIsMostAppropriate := true, signsErected := true} == true)

-- all met, limit 20 (P01 P02): declared limit in effect
#guard (applicableLimitMph {surveyDone := true, findsPrimaFacie25TooHigh := true, gradeTenthsPercent := 101, ordinanceAdopted := true, declaredLimitMph := 20, declaredLimitIsMostAppropriate := true, signsErected := true} == 20)

-- all met, limit 15 (P01 P02): declared 15 in effect
#guard (applicableLimitMph {surveyDone := true, findsPrimaFacie25TooHigh := true, gradeTenthsPercent := 150, ordinanceAdopted := true, declaredLimitMph := 15, declaredLimitIsMostAppropriate := true, signsErected := true} == 15)

-- grade exactly 10% (P01): grade must be in excess of 10 percent
#guard (declaredLimitInEffect {surveyDone := true, findsPrimaFacie25TooHigh := true, gradeTenthsPercent := 100, ordinanceAdopted := true, declaredLimitMph := 20, declaredLimitIsMostAppropriate := true, signsErected := true} == false)

-- grade exactly 10%, limit 25 (P01): prima facie 25 stays
#guard (applicableLimitMph {surveyDone := true, findsPrimaFacie25TooHigh := true, gradeTenthsPercent := 100, ordinanceAdopted := true, declaredLimitMph := 20, declaredLimitIsMostAppropriate := true, signsErected := true} == 25)

-- grade 9.9% (P01): not in excess of 10 percent
#guard (declaredLimitInEffect {surveyDone := true, findsPrimaFacie25TooHigh := true, gradeTenthsPercent := 99, ordinanceAdopted := true, declaredLimitMph := 15, declaredLimitIsMostAppropriate := true, signsErected := true} == false)

-- no signs (P02): effective only when signs erected
#guard (declaredLimitInEffect {surveyDone := true, findsPrimaFacie25TooHigh := true, gradeTenthsPercent := 120, ordinanceAdopted := true, declaredLimitMph := 20, declaredLimitIsMostAppropriate := true, signsErected := false} == false)

-- no signs, limit 25 (P02): declared limit not effective
#guard (applicableLimitMph {surveyDone := true, findsPrimaFacie25TooHigh := true, gradeTenthsPercent := 120, ordinanceAdopted := true, declaredLimitMph := 15, declaredLimitIsMostAppropriate := true, signsErected := false} == 25)

-- no survey (P01): needs engineering and traffic survey
#guard (declaredLimitInEffect {surveyDone := false, findsPrimaFacie25TooHigh := true, gradeTenthsPercent := 120, ordinanceAdopted := true, declaredLimitMph := 20, declaredLimitIsMostAppropriate := true, signsErected := true} == false)

-- no finding 25 too high (P01): needs determination 25 is more than reasonable and safe
#guard (declaredLimitInEffect {surveyDone := true, findsPrimaFacie25TooHigh := false, gradeTenthsPercent := 120, ordinanceAdopted := true, declaredLimitMph := 20, declaredLimitIsMostAppropriate := true, signsErected := true} == false)

-- no ordinance (P01): must be by ordinance
#guard (declaredLimitInEffect {surveyDone := true, findsPrimaFacie25TooHigh := true, gradeTenthsPercent := 120, ordinanceAdopted := false, declaredLimitMph := 20, declaredLimitIsMostAppropriate := true, signsErected := true} == false)

-- declared 10 mph (P01): only 20 or 15 allowed
#guard (declaredLimitInEffect {surveyDone := true, findsPrimaFacie25TooHigh := true, gradeTenthsPercent := 120, ordinanceAdopted := true, declaredLimitMph := 10, declaredLimitIsMostAppropriate := true, signsErected := true} == false)

-- declared 10 mph, limit 25 (P01): invalid declaration
#guard (applicableLimitMph {surveyDone := true, findsPrimaFacie25TooHigh := true, gradeTenthsPercent := 120, ordinanceAdopted := true, declaredLimitMph := 10, declaredLimitIsMostAppropriate := true, signsErected := true} == 25)

-- declared 18 mph (P01): only 20 or 15
#guard (declaredLimitInEffect {surveyDone := true, findsPrimaFacie25TooHigh := true, gradeTenthsPercent := 120, ordinanceAdopted := true, declaredLimitMph := 18, declaredLimitIsMostAppropriate := true, signsErected := true} == false)

-- declared 15, in effect (P01 P02): all met
#guard (declaredLimitInEffect {surveyDone := true, findsPrimaFacie25TooHigh := true, gradeTenthsPercent := 101, ordinanceAdopted := true, declaredLimitMph := 15, declaredLimitIsMostAppropriate := true, signsErected := true} == true)

-- default case (P01): nothing done; prima facie 25
#guard (applicableLimitMph {} == 25)

-- default not in effect (P01): nothing done
#guard (declaredLimitInEffect {} == false)

end CaliforniaLaw.VEH.S22413
