/-!
# Vehicle Code § 21369

Status: **passed**

## The law

Stats. 1959, Ch. 1317. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** All speed restriction signs in place on January 1, 1960, are hereby ratified and confirmed and shall establish the applicable prima facie speed limit unless and until changed pursuant to engineering and traffic surveys provided for by this code.
-/

/-!
## Choices made where the text is open

- If a survey changed the limit at a place that had no sign on January 1, 1960, the header says the survey limit applies; the section itself only speaks of signs in place on that date. A person should confirm.
- "signs ... in place on January 1, 1960" - the rule does not check where on a road a sign applies or whether it was lawful; that is a fact supplied by the caller.
- The date this section came into force is not exact (1959-1961); nothing in the rule depends on it.
- Where no sign was in place on January 1, 1960 but a limit was set by survey: whether this section gives the survey limit or sets nothing.
-/

/-!
## Points a checker marked as unclear or missing

- After a survey change, the section only says the 1960 sign stops establishing the limit. The code returns the survey limit as the result 'under this section'. That is a fair modelling choice, not a contradiction of the words.
- No fact says whether the 1960 sign is still a speed restriction sign that is in place (e.g., later removed without a survey); the code assumes it continues.
-/

namespace CaliforniaLaw.VEH.S21369

/-- Facts about a speed restriction sign (VEH 21369). -/
structure Case where
  /-- A speed restriction sign was in place on January 1, 1960 at the location (P01). -/
  signInPlaceJan1_1960 : Bool := false
  /-- Speed in miles per hour shown on that sign (P01). -/
  signSpeedMph : Nat := 0
  /-- The limit has since been changed pursuant to engineering and traffic surveys provided for by the Vehicle Code (P01). -/
  changedBySurvey : Bool := false
  /-- The prima facie speed limit in mph set by that survey change, if changed (P01). Ignored if not changed. -/
  surveyLimitMph : Nat := 0
  deriving DecidableEq, Repr

/-- The applicable prima facie speed limit in miles per hour at the location under this section: the survey limit if changed, else the 1960 sign's speed, else none (`none`) because this section sets nothing (P01). Does NOT cover the basic speed law or other limits. -/
-- "All speed restriction signs in place on January 1, 1960, are hereby ratified and confirmed and
-- shall establish the applicable prima facie speed limit unless and until changed pursuant to
-- engineering and traffic surveys provided for by this code."
-- A survey change applies only to a location that had such a sign; with no 1960 sign this
-- section sets nothing, so the result is none.
def primaFacieLimitMph (c : Case) : Option Nat :=
  if c.signInPlaceJan1_1960 then
    if c.changedBySurvey then some c.surveyLimitMph else some c.signSpeedMph
  else none

#guard primaFacieLimitMph { signInPlaceJan1_1960 := true, signSpeedMph := 35 } = some 35
#guard primaFacieLimitMph { signInPlaceJan1_1960 := true, signSpeedMph := 35, changedBySurvey := true, surveyLimitMph := 45 } = some 45
#guard primaFacieLimitMph { signInPlaceJan1_1960 := false, signSpeedMph := 35 } = none
#guard primaFacieLimitMph { signInPlaceJan1_1960 := false, changedBySurvey := true, surveyLimitMph := 45 } = none
#guard primaFacieLimitMph { signInPlaceJan1_1960 := true, signSpeedMph := 0 } = some 0
#guard primaFacieLimitMph { signInPlaceJan1_1960 := true, signSpeedMph := 25, surveyLimitMph := 55 } = some 25
#guard primaFacieLimitMph {} = none
#guard primaFacieLimitMph { signInPlaceJan1_1960 := true, signSpeedMph := 65, changedBySurvey := true, surveyLimitMph := 25 } = some 25

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 1960 sign 25 mph (P01): ratified sign sets limit
#guard (primaFacieLimitMph {signInPlaceJan1_1960 := true, signSpeedMph := 25} == some 25)

-- 1960 sign 65 mph (P01): ratified sign sets limit
#guard (primaFacieLimitMph {signInPlaceJan1_1960 := true, signSpeedMph := 65} == some 65)

-- 1960 sign 15 mph (P01): ratified sign sets limit
#guard (primaFacieLimitMph {signInPlaceJan1_1960 := true, signSpeedMph := 15} == some 15)

-- sign changed by survey to 35 (P01): sign limit lasts only until changed by survey
#guard (primaFacieLimitMph {signInPlaceJan1_1960 := true, signSpeedMph := 25, changedBySurvey := true, surveyLimitMph := 35} == some 35)

-- sign changed by survey to lower (P01): survey change replaces sign
#guard (primaFacieLimitMph {signInPlaceJan1_1960 := true, signSpeedMph := 45, changedBySurvey := true, surveyLimitMph := 30} == some 30)

-- not changed, survey field ignored (P01): unless and until changed
#guard (primaFacieLimitMph {signInPlaceJan1_1960 := true, signSpeedMph := 25, changedBySurvey := false, surveyLimitMph := 40} == some 25)

-- no 1960 sign (P01): section ratifies only signs in place on Jan 1 1960
#guard (primaFacieLimitMph {} == (none : Option Nat))

-- no 1960 sign, speed field set (P01): sign was not in place on Jan 1 1960
#guard (primaFacieLimitMph {signInPlaceJan1_1960 := false, signSpeedMph := 25} == (none : Option Nat))

-- survey sets same speed (P01): survey limit 25
#guard (primaFacieLimitMph {signInPlaceJan1_1960 := true, signSpeedMph := 25, changedBySurvey := true, surveyLimitMph := 25} == some 25)

-- 1960 sign 55 mph (P01): ratified sign
#guard (primaFacieLimitMph {signInPlaceJan1_1960 := true, signSpeedMph := 55, changedBySurvey := false} == some 55)

-- changed to 65 from 55 (P01): survey change
#guard (primaFacieLimitMph {signInPlaceJan1_1960 := true, signSpeedMph := 55, changedBySurvey := true, surveyLimitMph := 65} == some 65)

-- 1960 sign 35 decide (P01): ratified sign
#guard (decide (primaFacieLimitMph {signInPlaceJan1_1960 := true, signSpeedMph := 35} = some 35))

-- audit 1 case 0 (whole section): This section only works on signs that were in place on January 1, 1960. With no such sign, the section sets no limit, and there is nothing for a survey to 'change' under it. Any 45 mph limit would come from other provisions, so the result under this section is none. The other side would say the survey limit applies whenever there was a change, but the words 'unless and until changed' only make sense where a ratified 1960 sign exists.
#guard (primaFacieLimitMph { signInPlaceJan1_1960 := false, changedBySurvey := true, surveyLimitMph := 45 } == none)

end CaliforniaLaw.VEH.S21369
