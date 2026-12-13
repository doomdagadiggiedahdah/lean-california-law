/-!
# Vehicle Code § 22353.4

Status: **passed**

## The law

Stats. 2018, Ch. 398, Sec. 3 (AB 2955, 2017-18 session). In force from 2019-01-01.

**P01** The City of Los Angeles may also consider equestrian safety when conducting an engineering and traffic survey of the public streets within the boundaries of the Sylmar Community Plan Area and the Sunland-Tujunga-Lake View Terrace-Shadow Hills-East La Tuna Canyon Community Plan Area in the City of Los Angeles, as described in the Sylmar Community Plan adopted on June 10, 2015, and the Sunland-Tujunga-Lake View Terrace-Shadow Hills-East La Tuna Canyon Community Plan Update adopted on November 18, 1997, respectively, in addition to the factors set forth in Section 627.
-/

/-!
## Choices made where the text is open

- "Sylmar ... and the Sunland-Tujunga ..." areas: I read this as a street in either area. Please confirm it is not meant to require both.
-/

/-!
## Points a checker marked as unclear or missing

- 'and' joining the two plan areas is read as 'either area'. This is the natural reading, since a single street lies in one area.
-/

namespace CaliforniaLaw.VEH.S22353_4

structure Case where
  /-- True if the authority conducting the engineering and traffic survey is the City of Los Angeles (P01). -/
  cityIsLosAngeles : Bool := false
  /-- True if the street surveyed is a public street within the Sylmar Community Plan Area (P01). -/
  streetInSylmarPlanArea : Bool := false
  /-- True if the street surveyed is a public street within the Sunland-Tujunga-Lake View Terrace-Shadow Hills-East La Tuna Canyon Community Plan Area (P01). -/
  streetInSunlandTujungaPlanArea : Bool := false
  /-- True if the survey is an engineering and traffic survey of the kind covered by Section 627 (P01). -/
  isEngineeringAndTrafficSurvey : Bool := false
  deriving DecidableEq, Repr

/-- True if this section permits the city to consider equestrian safety in the survey, in addition to Section 627 factors (P01). It does not say whether the city must, nor what the survey result is. -/
-- "The City of Los Angeles may also consider equestrian safety when conducting an engineering
-- and traffic survey of the public streets within the boundaries of the Sylmar Community Plan
-- Area and the Sunland-Tujunga-... Community Plan Area"
-- "and" joins two areas; a street is in one area or the other, so I read it as "either".
def mayConsiderEquestrianSafety (c : Case) : Bool :=
  c.cityIsLosAngeles && c.isEngineeringAndTrafficSurvey &&
    (c.streetInSylmarPlanArea || c.streetInSunlandTujungaPlanArea)

#guard mayConsiderEquestrianSafety { cityIsLosAngeles := true, isEngineeringAndTrafficSurvey := true, streetInSylmarPlanArea := true } = true
#guard mayConsiderEquestrianSafety { cityIsLosAngeles := true, isEngineeringAndTrafficSurvey := true, streetInSunlandTujungaPlanArea := true } = true
#guard mayConsiderEquestrianSafety { cityIsLosAngeles := true, isEngineeringAndTrafficSurvey := true, streetInSylmarPlanArea := true, streetInSunlandTujungaPlanArea := true } = true
#guard mayConsiderEquestrianSafety { cityIsLosAngeles := true, isEngineeringAndTrafficSurvey := true } = false
#guard mayConsiderEquestrianSafety { cityIsLosAngeles := false, isEngineeringAndTrafficSurvey := true, streetInSylmarPlanArea := true } = false
#guard mayConsiderEquestrianSafety { cityIsLosAngeles := true, isEngineeringAndTrafficSurvey := false, streetInSylmarPlanArea := true } = false
#guard mayConsiderEquestrianSafety {} = false
#guard mayConsiderEquestrianSafety { cityIsLosAngeles := true, streetInSunlandTujungaPlanArea := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- LA, Sylmar, survey (P01): all conditions
#guard (mayConsiderEquestrianSafety {cityIsLosAngeles := true, streetInSylmarPlanArea := true, isEngineeringAndTrafficSurvey := true} == true)

-- LA, Sunland-Tujunga, survey (P01): either plan area
#guard (mayConsiderEquestrianSafety {cityIsLosAngeles := true, streetInSunlandTujungaPlanArea := true, isEngineeringAndTrafficSurvey := true} == true)

-- LA, both areas flagged, survey (P01): in a listed area
#guard (mayConsiderEquestrianSafety {cityIsLosAngeles := true, streetInSylmarPlanArea := true, streetInSunlandTujungaPlanArea := true, isEngineeringAndTrafficSurvey := true} == true)

-- LA, neither area, survey (P01): street must be in a listed area
#guard (mayConsiderEquestrianSafety {cityIsLosAngeles := true, isEngineeringAndTrafficSurvey := true} == false)

-- other city, Sylmar, survey (P01): only Los Angeles
#guard (mayConsiderEquestrianSafety {cityIsLosAngeles := false, streetInSylmarPlanArea := true, isEngineeringAndTrafficSurvey := true} == false)

-- other city, Sunland, survey (P01): only Los Angeles
#guard (mayConsiderEquestrianSafety {cityIsLosAngeles := false, streetInSunlandTujungaPlanArea := true, isEngineeringAndTrafficSurvey := true} == false)

-- LA, Sylmar, not an engineering and traffic survey (P01): only when conducting such a survey
#guard (mayConsiderEquestrianSafety {cityIsLosAngeles := true, streetInSylmarPlanArea := true, isEngineeringAndTrafficSurvey := false} == false)

-- LA, Sunland, not survey (P01): only when conducting such a survey
#guard (mayConsiderEquestrianSafety {cityIsLosAngeles := true, streetInSunlandTujungaPlanArea := true} == false)

-- all false (P01): no condition
#guard (mayConsiderEquestrianSafety {} == false)

-- other city, both areas, not survey (P01): not LA, not survey
#guard (mayConsiderEquestrianSafety {streetInSylmarPlanArea := true, streetInSunlandTujungaPlanArea := true} == false)

-- LA, both areas, not survey (P01): not survey
#guard (mayConsiderEquestrianSafety {cityIsLosAngeles := true, streetInSylmarPlanArea := true, streetInSunlandTujungaPlanArea := true} == false)

-- other city, neither area, survey (P01): not LA, not in area
#guard (mayConsiderEquestrianSafety {isEngineeringAndTrafficSurvey := true} == false)

end CaliforniaLaw.VEH.S22353_4
