/-!
# Vehicle Code § 22353.2

Status: **passed**

## The law

Stats. 2018, Ch. 398, Sec. 1 (AB 2955, 2017-18 session). In force from 2019-01-01.

**P01** The City of Burbank may also consider equestrian safety when conducting an engineering and traffic survey of the public streets within the boundaries of the Rancho Master Plan Area in the City of Burbank, as described in the City of Burbank’s General Plan adopted on February 19, 2013, in addition to the factors set forth in Section 627.
-/

/-!
## Choices made where the text is open

- "May also consider": I read it as a permission only, so outside Burbank's Rancho Master Plan Area the section gives no permission (it does not forbid it). Please confirm.
- The header has no fact for whether the street is "public" separately from being in the Rancho Master Plan Area; the area field is taken to cover it.
-/

namespace CaliforniaLaw.VEH.S22353_2

/-- Facts about an engineering and traffic survey (VEH 22353.2, P01). -/
structure Case where
  /-- The city conducting the survey is the City of Burbank (P01). -/
  cityIsBurbank : Bool := false
  /-- The city is conducting an engineering and traffic survey of public streets (P01). -/
  conductingSurvey : Bool := false
  /-- The street surveyed is a public street within the boundaries of the Rancho Master Plan Area in Burbank, as described in the General Plan adopted 2013-02-19 (P01). -/
  streetInRanchoMasterPlanArea : Bool := false
  deriving DecidableEq, Repr

/-- True when the city is permitted, in addition to the Section 627 factors, to consider equestrian safety in this survey (P01). It does NOT say whether the Section 627 factors are met or what the survey should conclude. -/
/- "The City of Burbank may also consider equestrian safety when conducting an engineering and traffic survey of the public streets within the boundaries of the Rancho Master Plan Area in the City of Burbank ..., in addition to the factors set forth in Section 627." -/
def mayConsiderEquestrianSafety (c : Case) : Bool :=
  c.cityIsBurbank && c.conductingSurvey && c.streetInRanchoMasterPlanArea

#guard mayConsiderEquestrianSafety { cityIsBurbank := true, conductingSurvey := true, streetInRanchoMasterPlanArea := true }
#guard !mayConsiderEquestrianSafety {}
#guard !mayConsiderEquestrianSafety { conductingSurvey := true, streetInRanchoMasterPlanArea := true }
#guard !mayConsiderEquestrianSafety { cityIsBurbank := true, streetInRanchoMasterPlanArea := true }
#guard !mayConsiderEquestrianSafety { cityIsBurbank := true, conductingSurvey := true }
#guard !mayConsiderEquestrianSafety { cityIsBurbank := true }
#guard !mayConsiderEquestrianSafety { conductingSurvey := true }
#guard !mayConsiderEquestrianSafety { streetInRanchoMasterPlanArea := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met (P01): Burbank survey in Rancho area
#guard (mayConsiderEquestrianSafety {cityIsBurbank := true, conductingSurvey := true, streetInRanchoMasterPlanArea := true} == true)

-- nothing (P01): no condition met
#guard (mayConsiderEquestrianSafety {} == false)

-- not Burbank (P01): only City of Burbank
#guard (mayConsiderEquestrianSafety {conductingSurvey := true, streetInRanchoMasterPlanArea := true} == false)

-- no survey (P01): when conducting a survey
#guard (mayConsiderEquestrianSafety {cityIsBurbank := true, streetInRanchoMasterPlanArea := true} == false)

-- outside Rancho area (P01): only streets in Rancho Master Plan Area
#guard (mayConsiderEquestrianSafety {cityIsBurbank := true, conductingSurvey := true} == false)

-- Burbank only (P01): missing survey and area
#guard (mayConsiderEquestrianSafety {cityIsBurbank := true} == false)

-- survey only (P01): missing Burbank and area
#guard (mayConsiderEquestrianSafety {conductingSurvey := true} == false)

-- area only (P01): missing Burbank and survey
#guard (mayConsiderEquestrianSafety {streetInRanchoMasterPlanArea := true} == false)

-- all met (decide) (P01): same as all met
#guard (decide (mayConsiderEquestrianSafety {cityIsBurbank := true, conductingSurvey := true, streetInRanchoMasterPlanArea := true} = true))

-- not Burbank (negation) (P01): only City of Burbank
#guard (!(mayConsiderEquestrianSafety {cityIsBurbank := false, conductingSurvey := true, streetInRanchoMasterPlanArea := true}))

-- outside area (decide) (P01): outside Rancho area
#guard (decide (mayConsiderEquestrianSafety {cityIsBurbank := true, conductingSurvey := true, streetInRanchoMasterPlanArea := false} = false))

-- no survey (negation) (P01): not conducting survey
#guard (!(mayConsiderEquestrianSafety {cityIsBurbank := true, conductingSurvey := false, streetInRanchoMasterPlanArea := true}))

end CaliforniaLaw.VEH.S22353_2
