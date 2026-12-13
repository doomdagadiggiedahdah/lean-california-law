/-!
# Vehicle Code § 22353

Status: **passed**

## The law

Stats. 2002, Ch. 186, Sec. 1 (AB 2402, 2001-02 session). In force from 2003-01-01.

**P01** When conducting an engineering and traffic survey, the City of Norco, in addition to the factors set forth in Section 627, may also consider equestrian safety.
-/

namespace CaliforniaLaw.VEH.S22353

/-- Facts about a traffic survey. -/
structure Case where
  /-- The agency conducting the survey is the City of Norco (P01). -/
  isCityOfNorco : Bool := false
  /-- The agency is conducting an engineering and traffic survey (P01). -/
  conductingEngineeringTrafficSurvey : Bool := false
  deriving DecidableEq, Repr

/-- True if this section permits the agency to consider equestrian safety, in addition to the Section 627 factors.
Does NOT cover whether other cities may, or what the Section 627 factors are. -/
/- P01: "When conducting an engineering and traffic survey, the City of Norco, in addition to the
   factors set forth in Section 627, may also consider equestrian safety." -/
def mayConsiderEquestrianSafety (c : Case) : Bool :=
  c.isCityOfNorco && c.conductingEngineeringTrafficSurvey

#guard mayConsiderEquestrianSafety { isCityOfNorco := true, conductingEngineeringTrafficSurvey := true } == true
#guard mayConsiderEquestrianSafety { isCityOfNorco := true, conductingEngineeringTrafficSurvey := false } == false
#guard mayConsiderEquestrianSafety { isCityOfNorco := false, conductingEngineeringTrafficSurvey := true } == false
#guard mayConsiderEquestrianSafety {} == false
#guard mayConsiderEquestrianSafety { isCityOfNorco := true } == false
#guard mayConsiderEquestrianSafety { conductingEngineeringTrafficSurvey := true } == false
#guard (mayConsiderEquestrianSafety { isCityOfNorco := true, conductingEngineeringTrafficSurvey := true } && true) == true
#guard (!mayConsiderEquestrianSafety { isCityOfNorco := false }) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Norco conducting survey (P01): exactly the permission given
#guard (mayConsiderEquestrianSafety {isCityOfNorco := true, conductingEngineeringTrafficSurvey := true} == true)

-- Norco conducting survey (decide) (P01): same, decide form
#guard (decide (mayConsiderEquestrianSafety {isCityOfNorco := true, conductingEngineeringTrafficSurvey := true} = true))

-- Norco conducting survey (bare) (P01): same, fields reordered
#guard (mayConsiderEquestrianSafety {conductingEngineeringTrafficSurvey := true, isCityOfNorco := true})

-- Norco not conducting survey (P01): permission is 'when conducting an engineering and traffic survey'
#guard (mayConsiderEquestrianSafety {isCityOfNorco := true, conductingEngineeringTrafficSurvey := false} == false)

-- Norco not conducting survey (default) (P01): survey defaults to false
#guard (mayConsiderEquestrianSafety {isCityOfNorco := true} == false)

-- Norco not conducting survey (negated) (P01): same
#guard (!(mayConsiderEquestrianSafety {isCityOfNorco := true, conductingEngineeringTrafficSurvey := false}))

-- other agency conducting survey (P01): this section gives the permission only to the City of Norco
#guard (mayConsiderEquestrianSafety {isCityOfNorco := false, conductingEngineeringTrafficSurvey := true} == false)

-- other agency conducting survey (default) (P01): same
#guard (mayConsiderEquestrianSafety {conductingEngineeringTrafficSurvey := true} == false)

-- other agency conducting survey (decide) (P01): same
#guard (decide (mayConsiderEquestrianSafety {isCityOfNorco := false, conductingEngineeringTrafficSurvey := true} = false))

-- neither (P01): no condition met
#guard (mayConsiderEquestrianSafety {isCityOfNorco := false, conductingEngineeringTrafficSurvey := false} == false)

-- neither (defaults) (P01): no condition met
#guard (mayConsiderEquestrianSafety {} == false)

-- Norco survey differs from non-Norco survey (P01): being Norco is what matters
#guard (mayConsiderEquestrianSafety {isCityOfNorco := true, conductingEngineeringTrafficSurvey := true} != mayConsiderEquestrianSafety {isCityOfNorco := false, conductingEngineeringTrafficSurvey := true})

end CaliforniaLaw.VEH.S22353
