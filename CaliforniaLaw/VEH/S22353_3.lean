/-!
# Vehicle Code § 22353.3

Status: **passed**

## The law

Stats. 2018, Ch. 398, Sec. 2 (AB 2955, 2017-18 session). In force from 2019-01-01.

**P01** The City of Glendale may also consider equestrian safety when conducting an engineering and traffic survey of the public streets within the boundaries of the Horse Overlay Zone, commonly known as the Riverside Rancho Area, in the City of Glendale, as described in Chapter 30.21 of the Glendale Municipal Code, in addition to the factors set forth in Section 627.
-/

namespace CaliforniaLaw.VEH.S22353_3

structure Case where
  /-- True if the authority conducting the engineering and traffic survey is the City of Glendale (P01). -/
  cityIsGlendale : Bool := false
  /-- True if the street surveyed is a public street within the Horse Overlay Zone (Riverside Rancho Area) as described in Chapter 30.21 of the Glendale Municipal Code (P01). -/
  streetInHorseOverlayZone : Bool := false
  /-- True if the survey is an engineering and traffic survey of the kind covered by Section 627 (P01). -/
  isEngineeringAndTrafficSurvey : Bool := false
  deriving DecidableEq, Repr

/-- True if this section permits the city to consider equestrian safety in the survey, in addition to Section 627 factors (P01). It does not say whether the city must, nor what the survey result is. -/
-- "The City of Glendale may also consider equestrian safety when conducting an engineering and
-- traffic survey of the public streets within the boundaries of the Horse Overlay Zone ... in
-- addition to the factors set forth in Section 627."
-- All three conditions must hold.
def mayConsiderEquestrianSafety (c : Case) : Bool :=
  c.cityIsGlendale && c.streetInHorseOverlayZone && c.isEngineeringAndTrafficSurvey

#guard mayConsiderEquestrianSafety { cityIsGlendale := true, streetInHorseOverlayZone := true, isEngineeringAndTrafficSurvey := true } = true
#guard mayConsiderEquestrianSafety { streetInHorseOverlayZone := true, isEngineeringAndTrafficSurvey := true } = false
#guard mayConsiderEquestrianSafety { cityIsGlendale := true, isEngineeringAndTrafficSurvey := true } = false
#guard mayConsiderEquestrianSafety { cityIsGlendale := true, streetInHorseOverlayZone := true } = false
#guard mayConsiderEquestrianSafety { } = false
#guard mayConsiderEquestrianSafety { cityIsGlendale := true } = false
#guard mayConsiderEquestrianSafety { streetInHorseOverlayZone := true } = false
#guard mayConsiderEquestrianSafety { isEngineeringAndTrafficSurvey := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all three (P01): Glendale, zone, survey
#guard (mayConsiderEquestrianSafety {cityIsGlendale := true, streetInHorseOverlayZone := true, isEngineeringAndTrafficSurvey := true} == true)

-- nothing (P01): no condition met
#guard (mayConsiderEquestrianSafety {} == false)

-- not Glendale (P01): only the City of Glendale
#guard (mayConsiderEquestrianSafety {cityIsGlendale := false, streetInHorseOverlayZone := true, isEngineeringAndTrafficSurvey := true} == false)

-- outside zone (P01): only streets within the Horse Overlay Zone
#guard (mayConsiderEquestrianSafety {cityIsGlendale := true, streetInHorseOverlayZone := false, isEngineeringAndTrafficSurvey := true} == false)

-- not a survey (P01): only when conducting an engineering and traffic survey
#guard (mayConsiderEquestrianSafety {cityIsGlendale := true, streetInHorseOverlayZone := true, isEngineeringAndTrafficSurvey := false} == false)

-- Glendale only (P01): two conditions missing
#guard (mayConsiderEquestrianSafety {cityIsGlendale := true} == false)

-- zone only (P01): two conditions missing
#guard (mayConsiderEquestrianSafety {streetInHorseOverlayZone := true} == false)

-- survey only (P01): two conditions missing
#guard (mayConsiderEquestrianSafety {isEngineeringAndTrafficSurvey := true} == false)

-- zone and survey, other city (P01): not Glendale
#guard (mayConsiderEquestrianSafety {streetInHorseOverlayZone := true, isEngineeringAndTrafficSurvey := true} == false)

-- Glendale and zone, no survey (P01): no survey
#guard (mayConsiderEquestrianSafety {cityIsGlendale := true, streetInHorseOverlayZone := true} == false)

-- Glendale and survey, no zone (P01): outside zone
#guard (mayConsiderEquestrianSafety {cityIsGlendale := true, isEngineeringAndTrafficSurvey := true} == false)

-- all three explicit again via decide (P01): permitted
#guard (decide (mayConsiderEquestrianSafety {cityIsGlendale := true, streetInHorseOverlayZone := true, isEngineeringAndTrafficSurvey := true} = true))

end CaliforniaLaw.VEH.S22353_3
