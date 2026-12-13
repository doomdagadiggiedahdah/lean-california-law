/-!
# Business and Professions Code § 17072

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** Where a particular trade or industry, of which a person complained against is a member, has an established cost survey for the locality and vicinity in which the offense is committed, that cost survey is competent evidence to be used in proving the costs of such person.
-/

/-!
## Choices made where the text is open

- When the conditions are not met the section says nothing about competence; I report 0 ("not competent under this section"). A survey could still be admissible under other law. Please confirm.
-/

/-!
## Points a checker marked as unclear or missing

- output 0 when conditions fail means 'not competent under this section'; the section is silent otherwise, and the code's doc says so.
- 'locality and vicinity' and the requirement that the survey be the survey of the person's own trade are folded into single Bool fields.
-/

namespace CaliforniaLaw.BPC.S17072

/-- One cost survey offered as evidence (BPC 17072). -/
structure Case where
  /-- P01: the person complained against is a member of the particular trade or industry. -/
  memberOfTradeOrIndustry : Bool := false
  /-- P01: the trade or industry has an established cost survey. -/
  establishedSurveyExists : Bool := false
  /-- P01: the survey is for the locality and vicinity where the offense was committed. -/
  surveyCoversLocalityOfOffense : Bool := false
  deriving DecidableEq, Repr

/-- Whether the cost survey is competent evidence to prove the person's costs (P01). 1 = yes, 0 = no. Does not say whether it is enough proof. -/
-- "Where a particular trade or industry, of which a person complained against is a
-- member, has an established cost survey for the locality and vicinity in which the
-- offense is committed, that cost survey is competent evidence to be used in proving
-- the costs of such person."
-- All three conditions are required. When they fail the section is silent; 0 is
-- reported (not competent under this section).
def surveyCompetentEvidence (c : Case) : Nat :=
  if c.memberOfTradeOrIndustry && c.establishedSurveyExists && c.surveyCoversLocalityOfOffense then 1 else 0

#guard surveyCompetentEvidence ({ memberOfTradeOrIndustry := true, establishedSurveyExists := true, surveyCoversLocalityOfOffense := true } : Case) == 1
#guard surveyCompetentEvidence ({ establishedSurveyExists := true, surveyCoversLocalityOfOffense := true } : Case) == 0
#guard surveyCompetentEvidence ({ memberOfTradeOrIndustry := true, surveyCoversLocalityOfOffense := true } : Case) == 0
#guard surveyCompetentEvidence ({ memberOfTradeOrIndustry := true, establishedSurveyExists := true } : Case) == 0
#guard surveyCompetentEvidence ({} : Case) == 0
#guard surveyCompetentEvidence ({ memberOfTradeOrIndustry := true } : Case) == 0
#guard surveyCompetentEvidence ({ establishedSurveyExists := true } : Case) == 0
#guard surveyCompetentEvidence ({ surveyCoversLocalityOfOffense := true } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all three (P01): all conditions met
#guard (surveyCompetentEvidence {memberOfTradeOrIndustry := true, establishedSurveyExists := true, surveyCoversLocalityOfOffense := true} == 1)

-- not a member (P01): must be member of the trade
#guard (surveyCompetentEvidence {memberOfTradeOrIndustry := false, establishedSurveyExists := true, surveyCoversLocalityOfOffense := true} == 0)

-- no established survey (P01): survey must be established
#guard (surveyCompetentEvidence {memberOfTradeOrIndustry := true, establishedSurveyExists := false, surveyCoversLocalityOfOffense := true} == 0)

-- wrong locality (P01): must cover locality of offense
#guard (surveyCompetentEvidence {memberOfTradeOrIndustry := true, establishedSurveyExists := true, surveyCoversLocalityOfOffense := false} == 0)

-- only member (P01): no survey
#guard (surveyCompetentEvidence {memberOfTradeOrIndustry := true} == 0)

-- only survey (P01): not member, wrong locality
#guard (surveyCompetentEvidence {establishedSurveyExists := true} == 0)

-- only locality (P01): missing others
#guard (surveyCompetentEvidence {surveyCoversLocalityOfOffense := true} == 0)

-- none (P01): nothing met
#guard (surveyCompetentEvidence {} == 0)

-- all three, not 0 (P01): competent evidence
#guard (surveyCompetentEvidence {memberOfTradeOrIndustry := true, establishedSurveyExists := true, surveyCoversLocalityOfOffense := true} != 0)

-- all three, not 2 (P01): result is 1
#guard (surveyCompetentEvidence {memberOfTradeOrIndustry := true, establishedSurveyExists := true, surveyCoversLocalityOfOffense := true} != 2)

-- member and locality, no survey (P01): no established survey
#guard (surveyCompetentEvidence {memberOfTradeOrIndustry := true, surveyCoversLocalityOfOffense := true} == 0)

-- survey and locality, not member (P01): not member
#guard (surveyCompetentEvidence {establishedSurveyExists := true, surveyCoversLocalityOfOffense := true} == 0)

end CaliforniaLaw.BPC.S17072
