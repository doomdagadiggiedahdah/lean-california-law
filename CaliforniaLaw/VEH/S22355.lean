/-!
# Vehicle Code § 22355

Status: **passed**

## The law

Stats. 1973, Ch. 78. In force from between 1973-01-01 and 1975-01-01 (exact day not in files).

**P01** Whenever the Department of Transportation determines upon the basis of an engineering and traffic survey that the safe and orderly movement of traffic upon any state highway which is a freeway will be facilitated by the establishment of variable speed limits, the department may erect, regulate, and control signs upon the state highway which is a freeway, or any portion thereof, which signs shall be so designed as to permit display of different speed limits at various times of the day or night.

**P02** Such signs need not conform to the standards and specifications established by regulations of the Department of Transportation pursuant to Section 21400, but shall be of sufficient size and clarity to give adequate notice of the applicable speed limit.

**P03** The speed limit upon the freeway at a particular time and place shall be that which is then and there displayed upon such sign.
-/

/-!
## Choices made where the text is open

- P02 says the signs "shall be of sufficient size and clarity". Does a sign that fails this still set the speed limit? I read it as a duty on the department that does not change the limit, so signAdequateNotice is ignored. A court may read it differently.
- The section says the department "may" erect signs. I treat an erected sign, plus the survey determination, as enough.
- The header has no fact for whether the sign is displaying a limit at that moment other than displayedLimitMph. I assume none means nothing is displayed.
- Whether a sign that is NOT of sufficient size and clarity (P02) still sets the speed limit under P03 (signAdequateNotice = false with everything else valid). P02 states a requirement but not the consequence of failing it.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'shall be of sufficient size and clarity' treated as a duty on the department rather than a condition on the displayed limit being the speed limit (signAdequateNotice ignored). Fair reading of P03, which ties the limit only to what 'such sign' displays.
-/

namespace CaliforniaLaw.VEH.S22355

/-- Facts about a freeway location and time under VEH 22355. -/
structure Case where
  /-- P01: the road is a state highway that is a freeway. -/
  isStateFreeway : Bool := false
  /-- P01: the Department of Transportation determined, based on an engineering and traffic survey, that variable speed limits would facilitate safe and orderly traffic. -/
  surveyDeterminationMade : Bool := false
  /-- P01: the department erected a variable-speed-limit sign on this freeway (or portion) covering this place. It counts as a sign under this section only if surveyDeterminationMade is also true. -/
  variableSignErected : Bool := false
  /-- P02: the sign is of sufficient size and clarity to give adequate notice of the applicable speed limit. -/
  signAdequateNotice : Bool := false
  /-- P03: speed limit in miles per hour displayed on that sign at the particular time and place; none if nothing is displayed. -/
  displayedLimitMph : Option Nat := none
  deriving DecidableEq, Repr

/-- The speed limit in mph at this time and place under P03 (the displayed limit), or none when this section sets no limit (no valid variable sign or nothing displayed). Does NOT cover other speed limits. -/
/- P01: "Whenever the Department of Transportation determines upon the basis of an engineering and traffic survey ... the department may erect, regulate, and control signs upon the state highway which is a freeway"
   P03: "The speed limit upon the freeway at a particular time and place shall be that which is then and there displayed upon such sign."
   P02 ("shall be of sufficient size and clarity") is read as a duty on the department, not a condition on the limit (plainest reading; see the open points above). -/
def speedLimitMph (c : Case) : Option Nat :=
  if c.isStateFreeway && c.surveyDeterminationMade && c.variableSignErected then
    c.displayedLimitMph
  else
    none

#guard speedLimitMph { isStateFreeway := true, surveyDeterminationMade := true, variableSignErected := true, displayedLimitMph := some 55 } = some 55
#guard speedLimitMph { isStateFreeway := true, surveyDeterminationMade := true, variableSignErected := true, displayedLimitMph := some 0 } = some 0
#guard speedLimitMph { isStateFreeway := true, surveyDeterminationMade := true, variableSignErected := true, displayedLimitMph := none } = none
#guard speedLimitMph { isStateFreeway := false, surveyDeterminationMade := true, variableSignErected := true, displayedLimitMph := some 55 } = none
#guard speedLimitMph { isStateFreeway := true, surveyDeterminationMade := false, variableSignErected := true, displayedLimitMph := some 55 } = none
#guard speedLimitMph { isStateFreeway := true, surveyDeterminationMade := true, variableSignErected := false, displayedLimitMph := some 55 } = none
#guard speedLimitMph { isStateFreeway := true, surveyDeterminationMade := true, variableSignErected := true, signAdequateNotice := false, displayedLimitMph := some 65 } = some 65
#guard speedLimitMph { isStateFreeway := true, surveyDeterminationMade := true, variableSignErected := true, signAdequateNotice := true, displayedLimitMph := some 45 } = some 45
#guard speedLimitMph {} = none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- valid sign shows 65 (P01 P02 P03): limit is what the sign then and there displays
#guard (speedLimitMph {isStateFreeway := true, surveyDeterminationMade := true, variableSignErected := true, signAdequateNotice := true, displayedLimitMph := some 65} == (some 65 : Option Nat))

-- valid sign shows 40 at another time (P01 P03): different limits at different times; displayed one governs
#guard (speedLimitMph {isStateFreeway := true, surveyDeterminationMade := true, variableSignErected := true, signAdequateNotice := true, displayedLimitMph := some 40} == (some 40 : Option Nat))

-- valid sign shows 55 (P03): displayed limit
#guard (speedLimitMph {isStateFreeway := true, surveyDeterminationMade := true, variableSignErected := true, signAdequateNotice := true, displayedLimitMph := some 55} == (some 55 : Option Nat))

-- valid sign shows 70 (P03): displayed limit
#guard (speedLimitMph {isStateFreeway := true, surveyDeterminationMade := true, variableSignErected := true, signAdequateNotice := true, displayedLimitMph := some 70} == (some 70 : Option Nat))

-- valid sign displays nothing (P03): nothing displayed, section sets no limit
#guard (speedLimitMph {isStateFreeway := true, surveyDeterminationMade := true, variableSignErected := true, signAdequateNotice := true, displayedLimitMph := none} == (none : Option Nat))

-- no survey determination (P01): sign counts only if based on engineering and traffic survey determination
#guard (speedLimitMph {isStateFreeway := true, surveyDeterminationMade := false, variableSignErected := true, signAdequateNotice := true, displayedLimitMph := some 65} == (none : Option Nat))

-- no sign erected (P01 P03): no such sign
#guard (speedLimitMph {isStateFreeway := true, surveyDeterminationMade := true, variableSignErected := false, signAdequateNotice := true, displayedLimitMph := some 65} == (none : Option Nat))

-- not a state freeway (P01): only state highways that are freeways
#guard (speedLimitMph {isStateFreeway := false, surveyDeterminationMade := true, variableSignErected := true, signAdequateNotice := true, displayedLimitMph := some 65} == (none : Option Nat))

-- nothing at all (P01): no freeway, survey or sign
#guard (speedLimitMph {} == (none : Option Nat))

-- survey but no sign, nothing displayed (P01 P03): no sign
#guard (speedLimitMph {isStateFreeway := true, surveyDeterminationMade := true, displayedLimitMph := none} == (none : Option Nat))

-- not freeway and no survey (P01): two conditions missing
#guard (speedLimitMph {isStateFreeway := false, surveyDeterminationMade := false, variableSignErected := true, signAdequateNotice := true, displayedLimitMph := some 50} == (none : Option Nat))

-- valid sign shows 25 (P03): displayed limit, low value
#guard (speedLimitMph {isStateFreeway := true, surveyDeterminationMade := true, variableSignErected := true, signAdequateNotice := true, displayedLimitMph := some 25} == (some 25 : Option Nat))

end CaliforniaLaw.VEH.S22355
