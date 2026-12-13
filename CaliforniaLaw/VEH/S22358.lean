/-!
# Vehicle Code § 22358

Status: **passed**

## The law

Stats. 2021, Ch. 690, Sec. 5 (AB 43, 2021-22 session). In force from 2022-01-01.

**P01** (a) Whenever a local authority determines upon the basis of an engineering and traffic survey that the limit of 65 miles per hour is more than is reasonable or safe upon any portion of any street other than a state highway where the limit of 65 miles per hour is applicable, the local authority may by ordinance determine and declare a prima facie speed limit of 60, 55, 50, 45, 40, 35, 30, 25, 20, or 15 miles per hour, whichever is found most appropriate to facilitate the orderly movement of traffic and is reasonable and safe, which declared prima facie limit shall be effective when appropriate signs giving notice thereof are erected upon the street.

**P02** (b) This
section shall become operative on the date specified in subdivision (c) of Section 22366.
-/

/-!
## Choices made where the text is open

- "any street other than a state highway where the limit of 65 miles per hour is applicable": I read it as "not a state highway, and the 65 mph limit applies". Could "where ..." instead qualify only state highways? Confirm.
- The "may" is discretionary; the function only says a valid declaration becomes effective, not that the authority must declare one.
- Section 22366(c)'s date is not in the file; the header supplies it as the `sectionOperative` flag.
- Whether a survey-based finding is required at the time of the ordinance and whether the "survey" must be valid is left to the header fact `surveyFoundTooHigh`.
-/

/-!
## Points a checker marked as unclear or missing

- 'whichever is found most appropriate ... and is reasonable and safe' is a factual finding the inputs cannot express. Any listed value is accepted.
- the operative date in Section 22366(c) is not in the files. It is modeled as the sectionOperative flag.
-/

namespace CaliforniaLaw.VEH.S22358

/-- Facts about a local authority's declared lower speed limit (VEH 22358). -/
structure Case where
  /-- True if the street is a state highway (P01). -/
  stateHighway : Bool := false
  /-- True if the 65 mph limit is applicable to the portion of street (P01). -/
  limit65Applies : Bool := true
  /-- True if the local authority determined on an engineering and traffic survey that 65 mph is more than reasonable or safe there (P01). -/
  surveyFoundTooHigh : Bool := false
  /-- True if the authority acted by ordinance (P01). -/
  byOrdinance : Bool := false
  /-- The limit in mph declared by the ordinance (P01). -/
  declaredLimit : Nat := 0
  /-- True if appropriate signs giving notice of the limit are erected on the street (P01). -/
  signsErected : Bool := false
  /-- True if the section is operative, i.e. the date in Section 22366(c) has arrived (P02). -/
  sectionOperative : Bool := true
  deriving DecidableEq, Repr

/-- Whether n is one of the listed limits. -/
def allowedLimit (n : Nat) : Bool :=
  [60, 55, 50, 45, 40, 35, 30, 25, 20, 15].contains n

/-- The prima facie speed limit in mph made effective by this section, or `none` if the declaration is not authorized or not yet effective. Allowed values: 60, 55, 50, 45, 40, 35, 30, 25, 20, 15. -/
-- P01: "Whenever a local authority determines upon the basis of an engineering and traffic survey that
-- the limit of 65 miles per hour is more than is reasonable or safe upon any portion of any street other
-- than a state highway where the limit of 65 miles per hour is applicable, the local authority may by
-- ordinance determine and declare a prima facie speed limit of 60, 55, ... or 15 miles per hour ...
-- which declared prima facie limit shall be effective when appropriate signs giving notice thereof are
-- erected upon the street."
-- P02: "This section shall become operative on the date specified in subdivision (c) of Section 22366."
-- Reading: "other than a state highway where the limit of 65 is applicable" = not a state highway and 65 applies.
def effectiveLimit (c : Case) : Option Nat :=
  if c.sectionOperative && !c.stateHighway && c.limit65Applies && c.surveyFoundTooHigh
      && c.byOrdinance && c.signsErected && allowedLimit c.declaredLimit then
    some c.declaredLimit
  else
    none

#guard effectiveLimit { surveyFoundTooHigh := true, byOrdinance := true, signsErected := true, declaredLimit := 35 } = some 35
#guard effectiveLimit { surveyFoundTooHigh := true, byOrdinance := true, signsErected := true, declaredLimit := 60 } = some 60
#guard effectiveLimit { surveyFoundTooHigh := true, byOrdinance := true, signsErected := true, declaredLimit := 15 } = some 15
#guard effectiveLimit { surveyFoundTooHigh := true, byOrdinance := true, signsErected := true, declaredLimit := 65 } = none
#guard effectiveLimit { surveyFoundTooHigh := true, byOrdinance := true, signsErected := true, declaredLimit := 14 } = none
#guard effectiveLimit { surveyFoundTooHigh := true, byOrdinance := true, signsErected := true, declaredLimit := 36 } = none
#guard effectiveLimit { surveyFoundTooHigh := true, byOrdinance := true, signsErected := false, declaredLimit := 35 } = none
#guard effectiveLimit { surveyFoundTooHigh := false, byOrdinance := true, signsErected := true, declaredLimit := 35 } = none
#guard effectiveLimit { surveyFoundTooHigh := true, byOrdinance := false, signsErected := true, declaredLimit := 35 } = none
#guard effectiveLimit { stateHighway := true, surveyFoundTooHigh := true, byOrdinance := true, signsErected := true, declaredLimit := 35 } = none
#guard effectiveLimit { sectionOperative := false, surveyFoundTooHigh := true, byOrdinance := true, signsErected := true, declaredLimit := 35 } = none
#guard effectiveLimit { limit65Applies := false, surveyFoundTooHigh := true, byOrdinance := true, signsErected := true, declaredLimit := 35 } = none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions, 45 (P01): authorized and signed
#guard (effectiveLimit {surveyFoundTooHigh := true, byOrdinance := true, declaredLimit := 45, signsErected := true} == some 45)

-- all conditions, 60 (P01): highest listed value
#guard (effectiveLimit {surveyFoundTooHigh := true, byOrdinance := true, declaredLimit := 60, signsErected := true} == some 60)

-- all conditions, 15 (P01): lowest listed value
#guard (effectiveLimit {surveyFoundTooHigh := true, byOrdinance := true, declaredLimit := 15, signsErected := true} == some 15)

-- declared 65 (P01): not a listed value
#guard (effectiveLimit {surveyFoundTooHigh := true, byOrdinance := true, declaredLimit := 65, signsErected := true} == (none : Option Nat))

-- declared 10 (P01): below listed values
#guard (effectiveLimit {surveyFoundTooHigh := true, byOrdinance := true, declaredLimit := 10, signsErected := true} == (none : Option Nat))

-- declared 42 (P01): not a listed value
#guard (effectiveLimit {surveyFoundTooHigh := true, byOrdinance := true, declaredLimit := 42, signsErected := true} == (none : Option Nat))

-- declared 61 (P01): not a listed value
#guard (effectiveLimit {surveyFoundTooHigh := true, byOrdinance := true, declaredLimit := 61, signsErected := true} == (none : Option Nat))

-- no signs (P01): effective only when signs erected
#guard (effectiveLimit {surveyFoundTooHigh := true, byOrdinance := true, declaredLimit := 45} == (none : Option Nat))

-- state highway (P01): other than a state highway
#guard (effectiveLimit {stateHighway := true, surveyFoundTooHigh := true, byOrdinance := true, declaredLimit := 45, signsErected := true} == (none : Option Nat))

-- 65 limit not applicable (P01): only where 65 limit applies
#guard (effectiveLimit {limit65Applies := false, surveyFoundTooHigh := true, byOrdinance := true, declaredLimit := 45, signsErected := true} == (none : Option Nat))

-- no survey finding (P01): needs engineering and traffic survey determination
#guard (effectiveLimit {byOrdinance := true, declaredLimit := 45, signsErected := true} == (none : Option Nat))

-- not by ordinance (P01): must be by ordinance
#guard (effectiveLimit {surveyFoundTooHigh := true, declaredLimit := 45, signsErected := true} == (none : Option Nat))

-- not operative (P02): section not yet operative
#guard (effectiveLimit {surveyFoundTooHigh := true, byOrdinance := true, declaredLimit := 45, signsErected := true, sectionOperative := false} == (none : Option Nat))

-- all conditions, 25 (P01): listed value
#guard (effectiveLimit {surveyFoundTooHigh := true, byOrdinance := true, declaredLimit := 25, signsErected := true} == some 25)

-- declared 0 (P01): 0 is not listed
#guard (effectiveLimit {surveyFoundTooHigh := true, byOrdinance := true, signsErected := true} == (none : Option Nat))

-- defaults (P01): nothing done
#guard (effectiveLimit {} == (none : Option Nat))

end CaliforniaLaw.VEH.S22358
