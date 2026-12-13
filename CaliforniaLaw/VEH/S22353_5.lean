/-!
# Vehicle Code § 22353.5

Status: **passed**

## The law

Stats. 2014, Ch. 282, Sec. 1 (AB 1669, 2013-14 session). In force from 2015-01-01.

**P01** When conducting an engineering and traffic survey of the public streets within the boundaries of the common interest development known as Orange Park Acres, in addition to the factors set forth in Section 627, the County of Orange may also consider equestrian safety.
-/

/-!
## Choices made where the text is open

- Outside the stated conditions this section grants no permission; the function returns false there, which does not mean equestrian safety is forbidden under other law.
-/

namespace CaliforniaLaw.VEH.S22353_5

/-- A traffic survey situation. -/
structure Case where
  /-- The survey is an engineering and traffic survey (P01). -/
  isEngineeringAndTrafficSurvey : Bool := false
  /-- The survey is conducted by the County of Orange (P01). -/
  conductedByCountyOfOrange : Bool := false
  /-- The streets surveyed are public streets within the boundaries of the common interest development known as Orange Park Acres (P01). -/
  streetsWithinOrangeParkAcres : Bool := false
  deriving DecidableEq, Repr

/-- Whether the survey may, in addition to the Section 627 factors, also consider equestrian safety (P01). Does NOT say whether it must, or what the Section 627 factors are. -/
-- P01: "When conducting an engineering and traffic survey of the public streets within the
-- boundaries of the common interest development known as Orange Park Acres, in addition to the
-- factors set forth in Section 627, the County of Orange may also consider equestrian safety."
def mayConsiderEquestrianSafety (c : Case) : Bool :=
  c.isEngineeringAndTrafficSurvey && c.conductedByCountyOfOrange && c.streetsWithinOrangeParkAcres

#guard mayConsiderEquestrianSafety { isEngineeringAndTrafficSurvey := true, conductedByCountyOfOrange := true, streetsWithinOrangeParkAcres := true } == true
#guard mayConsiderEquestrianSafety { conductedByCountyOfOrange := true, streetsWithinOrangeParkAcres := true } == false
#guard mayConsiderEquestrianSafety { isEngineeringAndTrafficSurvey := true, streetsWithinOrangeParkAcres := true } == false
#guard mayConsiderEquestrianSafety { isEngineeringAndTrafficSurvey := true, conductedByCountyOfOrange := true } == false
#guard mayConsiderEquestrianSafety {} == false
#guard mayConsiderEquestrianSafety { isEngineeringAndTrafficSurvey := true } == false
#guard mayConsiderEquestrianSafety { streetsWithinOrangeParkAcres := true } == false
#guard mayConsiderEquestrianSafety { conductedByCountyOfOrange := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions (P01): county may also consider equestrian safety
#guard (mayConsiderEquestrianSafety {isEngineeringAndTrafficSurvey := true, conductedByCountyOfOrange := true, streetsWithinOrangeParkAcres := true} == true)

-- not engineering survey (P01): only when conducting engineering and traffic survey
#guard (mayConsiderEquestrianSafety {isEngineeringAndTrafficSurvey := false, conductedByCountyOfOrange := true, streetsWithinOrangeParkAcres := true} == false)

-- not County of Orange (P01): grant is to County of Orange
#guard (mayConsiderEquestrianSafety {isEngineeringAndTrafficSurvey := true, conductedByCountyOfOrange := false, streetsWithinOrangeParkAcres := true} == false)

-- outside Orange Park Acres (P01): only streets within Orange Park Acres
#guard (mayConsiderEquestrianSafety {isEngineeringAndTrafficSurvey := true, conductedByCountyOfOrange := true, streetsWithinOrangeParkAcres := false} == false)

-- nothing (P01): no condition met
#guard (mayConsiderEquestrianSafety {} == false)

-- only Orange Park Acres (P01): other conditions missing
#guard (mayConsiderEquestrianSafety {streetsWithinOrangeParkAcres := true} == false)

-- only county (P01): other conditions missing
#guard (mayConsiderEquestrianSafety {conductedByCountyOfOrange := true} == false)

-- only survey (P01): other conditions missing
#guard (mayConsiderEquestrianSafety {isEngineeringAndTrafficSurvey := true} == false)

-- survey and county, wrong streets (P01): streets not within Orange Park Acres
#guard (mayConsiderEquestrianSafety {isEngineeringAndTrafficSurvey := true, conductedByCountyOfOrange := true} == false)

-- survey in OPA by another body (P01): not the County of Orange
#guard (mayConsiderEquestrianSafety {isEngineeringAndTrafficSurvey := true, streetsWithinOrangeParkAcres := true} == false)

-- county in OPA without survey (P01): not an engineering and traffic survey
#guard (mayConsiderEquestrianSafety {conductedByCountyOfOrange := true, streetsWithinOrangeParkAcres := true} == false)

-- all conditions via decide (P01): same as full case
#guard (decide (mayConsiderEquestrianSafety {isEngineeringAndTrafficSurvey := true, conductedByCountyOfOrange := true, streetsWithinOrangeParkAcres := true} = true))

end CaliforniaLaw.VEH.S22353_5
