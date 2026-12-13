/-!
# Labor Code § 1308.5

Status: **passed**

## The law

Stats. 2011, Ch. 557, Sec. 1 (AB 1401, 2011-12 session). In force from 2012-01-01.

**P01** (a) This section, with the exception of paragraph (4) of this subdivision, shall apply to all minors under the age of 16 years.

**P02** The written consent of the Labor Commissioner in the form of a permit to employ a minor in the entertainment industry is required for any minor, not otherwise exempted by this chapter, for any of the following:

**P03** (1) The employment of any minor, in the presentation of any drama, legitimate play, or in any radio broadcasting or television studio.

**P04** (2) The employment of any minor 12 years of age or over in any other performance, concert, or entertainment.

**P05** (3) The appearance of any minor over the age of eight years in any performance, concert, or entertainment during the public school vacation.

**P06** (4) Allowing any minor between the ages of 8 and 18 years, who is by any law of this state permitted to be employed as an actor, actress, or performer in a theater, motion picture studio, radio broadcasting studio, or television studio, before 10 p.m., in the presentation of a performance, play, or drama continuing from an earlier hour until after 10 p.m., to continue his or her part in such presentation between the hours of 10 p.m. and midnight.

**P07** (5) The appearance of any minor in any entertainment which is noncommercial in nature.

**P08** (6) The employment of any minor artist in the making of phonograph recordings.

**P09** (7) The employment of any minor as an advertising or photographic model.

**P10** (8) The employment or appearance of any minor pursuant to a contract approved by the superior court under Chapter 3 (commencing with Section 6750) of Part 3 of Division 11 of the Family Code.

**P11** (b) Any person, or the agent, manager, superintendent, or officer thereof, employing either directly or indirectly through third persons, or any parent or guardian of a minor who employs, or permits any minor to be employed in violation of any of the provisions of this section is guilty of a misdemeanor.

**P12** Failure to produce the written consent from the Labor Commissioner is prima facie evidence of the illegal employment of any minor whose written consent is not produced.
-/

/-!
## Choices made where the text is open

- "Over the age of eight years" (paragraph (3)): does it mean age 9 or more in whole years, or any age past the eighth birthday? I used whole-year age > 8.
- "Between the ages of 8 and 18 years" (paragraph (4)): inclusive or exclusive of the ends? I used inclusive.
- Paragraph (4) is excepted from the under-16 limit in subdivision (a); I applied only its own 8-18 band to it.
- Does the "not otherwise exempted by this chapter" limit apply to paragraph (4) too? I applied it to all paragraphs.
- Is the prima facie rule in P12 limited to cases where a permit was actually required (as I modelled), or does failure to produce a permit give prima facie evidence for any employed minor?
- Paragraph (4) reads as an allowance to continue past 10 p.m., yet is listed among things needing a permit; I treated it as requiring a permit.
- Paragraphs (1), (5)-(8) say "any minor" with no age; I applied the under-16 limit from subdivision (a).
- Age exactly 8 for paragraph (3): "over the age of eight years" with ages in whole years may or may not include a child who is 8.
- Ages exactly 8 and 18 for paragraph (4): "between the ages of 8 and 18" may be inclusive or exclusive (and an 18-year-old may not be a "minor").
- Prima facie evidence (P12) when no permit was required, or when the minor is not actually employed or appearing: P12 does not expressly condition on either.
-/

/-!
## Points a checker marked as unclear or missing

- P05 'over the age of eight years' — the code requires whole-year age > 8. A child who is 8 years and some months could count as 'over the age of eight', but the age is only held in whole years, and reading it as 9 or older is fair.
- P06 'between the ages of 8 and 18' — the code includes both 8 and 18. Including 18 is doubtful for a 'minor', but it is a fair reading of 'between'.
- P01 'with the exception of paragraph (4)' — the code reads this as lifting the under-16 limit for paragraph (4), which then uses its own 8–18 band. This is the natural reading.
- P12 prima facie evidence — the code limits this to cases where a permit was required and the minor is employed or appearing. That is reasonable.
- P11 misdemeanor liability (who employs or permits) is not modeled.
-/

namespace CaliforniaLaw.LAB.S1308_5

/-- Kind of employment or appearance of a minor (P03-P10). A case may have several. -/
inductive Activity where
  /-- Employment in the presentation of any drama or legitimate play, or in any radio broadcasting or television studio (P03, paragraph (1)). -/
  | dramaPlayOrBroadcastStudio
  /-- Employment in any other performance, concert, or entertainment (P04, paragraph (2)). -/
  | otherPerformance
  /-- Appearance in any performance, concert, or entertainment during the public school vacation (P05, paragraph (3)). -/
  | appearanceDuringSchoolVacation
  /-- Allowing a minor to continue a part, in a performance that began before 10 p.m. and runs past it, between 10 p.m. and midnight (P06, paragraph (4)). -/
  | continuePast10pmToMidnight
  /-- Appearance in any entertainment that is noncommercial in nature (P07, paragraph (5)). -/
  | noncommercialEntertainment
  /-- Employment as an artist in making phonograph recordings (P08, paragraph (6)). -/
  | phonographRecording
  /-- Employment as an advertising or photographic model (P09, paragraph (7)). -/
  | advertisingOrPhotoModel
  /-- Employment or appearance under a contract approved by the superior court under Family Code Chapter 3 of Part 3 of Division 11 (P10, paragraph (8)). -/
  | courtApprovedContract
  deriving DecidableEq, Repr

/-- Facts about a minor's employment or appearance in the entertainment industry (LAB 1308.5). -/
structure Case where
  /-- The minor's age in whole years (P01, P04, P05, P06). -/
  ageYears : Nat := 0
  /-- The kinds of employment or appearance involved (P03-P10). -/
  activities : List Activity := []
  /-- The minor is, by another law of this state, permitted to be employed as an actor, actress, or performer in a theater, motion picture, radio, or television studio (P06). -/
  permittedByLawAsPerformer : Bool := false
  /-- The minor is otherwise exempted by this chapter (P02). -/
  exemptedByChapter : Bool := false
  /-- The minor is in fact employed or permitted to appear (P11). -/
  isEmployedOrAppearing : Bool := false
  /-- The written consent of the Labor Commissioner (a permit) is produced (P12). -/
  permitProduced : Bool := false
  deriving DecidableEq, Repr

/- One activity needs a permit for this minor.
   "(a) This section, with the exception of paragraph (4) of this subdivision, shall apply to all
   minors under the age of 16 years." So paragraphs (1)-(3), (5)-(8) need age < 16; paragraph (4)
   has its own age band.
   (2) "any minor 12 years of age or over"; (3) "any minor over the age of eight years" (read as
   whole-year age > 8); (4) "between the ages of 8 and 18 years" (read inclusive) and permitted by
   other law to work as a performer. -/
def activityNeedsPermit (c : Case) (a : Activity) : Bool :=
  match a with
  | Activity.dramaPlayOrBroadcastStudio => decide (c.ageYears < 16)
  | Activity.otherPerformance => decide (c.ageYears < 16) && decide (12 ≤ c.ageYears)
  | Activity.appearanceDuringSchoolVacation => decide (c.ageYears < 16) && decide (8 < c.ageYears)
  | Activity.continuePast10pmToMidnight =>
      decide (8 ≤ c.ageYears) && decide (c.ageYears ≤ 18) && c.permittedByLawAsPerformer
  | Activity.noncommercialEntertainment => decide (c.ageYears < 16)
  | Activity.phonographRecording => decide (c.ageYears < 16)
  | Activity.advertisingOrPhotoModel => decide (c.ageYears < 16)
  | Activity.courtApprovedContract => decide (c.ageYears < 16)

/-- True if a written permit from the Labor Commissioner is required for this minor and activity (P01-P10). Does NOT cover whether a permit was obtained or a misdemeanor was committed. -/
/- "The written consent of the Labor Commissioner in the form of a permit to employ a minor in
   the entertainment industry is required for any minor, not otherwise exempted by this chapter,
   for any of the following: (1) ... (8)". -/
def permitRequired (c : Case) : Bool :=
  !c.exemptedByChapter && c.activities.any (activityNeedsPermit c)

/-- True if failure to produce the permit is prima facie evidence of illegal employment of the minor (P12). Does NOT say whether a misdemeanor has been proven. -/
/- "Failure to produce the written consent from the Labor Commissioner is prima facie evidence of
   the illegal employment of any minor whose written consent is not produced."
   Reading: only where a permit was required and the minor is in fact employed. -/
def primaFacieIllegalEmployment (c : Case) : Bool :=
  c.isEmployedOrAppearing && !c.permitProduced && permitRequired c

def kid : Case := { ageYears := 10, activities := [Activity.dramaPlayOrBroadcastStudio] }

#guard permitRequired kid = true
#guard permitRequired { kid with ageYears := 15 } = true
#guard permitRequired { kid with ageYears := 16 } = false
#guard permitRequired { kid with exemptedByChapter := true } = false
#guard permitRequired { kid with activities := [] } = false
#guard permitRequired { kid with ageYears := 11, activities := [Activity.otherPerformance] } = false
#guard permitRequired { kid with ageYears := 12, activities := [Activity.otherPerformance] } = true
#guard permitRequired { kid with ageYears := 8, activities := [Activity.appearanceDuringSchoolVacation] } = false
#guard permitRequired { kid with ageYears := 9, activities := [Activity.appearanceDuringSchoolVacation] } = true
#guard permitRequired { kid with ageYears := 17, activities := [Activity.continuePast10pmToMidnight], permittedByLawAsPerformer := true } = true
#guard permitRequired { kid with ageYears := 17, activities := [Activity.continuePast10pmToMidnight] } = false
#guard permitRequired { kid with ageYears := 7, activities := [Activity.continuePast10pmToMidnight], permittedByLawAsPerformer := true } = false
#guard primaFacieIllegalEmployment { kid with isEmployedOrAppearing := true } = true
#guard primaFacieIllegalEmployment { kid with isEmployedOrAppearing := true, permitProduced := true } = false
#guard primaFacieIllegalEmployment kid = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- age 15 drama (P01 P02 P03): under 16, paragraph (1)
#guard (permitRequired {ageYears := 15, activities := [Activity.dramaPlayOrBroadcastStudio]} == true)

-- age 16 drama (P01 P03): section applies only under 16 except (4)
#guard (permitRequired {ageYears := 16, activities := [Activity.dramaPlayOrBroadcastStudio]} == false)

-- age 3 drama (P03): any minor under 16
#guard (permitRequired {ageYears := 3, activities := [Activity.dramaPlayOrBroadcastStudio]} == true)

-- age 12 other performance (P04): 12 or over
#guard (permitRequired {ageYears := 12, activities := [Activity.otherPerformance]} == true)

-- age 11 other performance (P04): under 12
#guard (permitRequired {ageYears := 11, activities := [Activity.otherPerformance]} == false)

-- age 13 other performance (P04): 12 or over, under 16
#guard (permitRequired {ageYears := 13, activities := [Activity.otherPerformance]} == true)

-- age 16 other performance (P01 P04): 16 not covered
#guard (permitRequired {ageYears := 16, activities := [Activity.otherPerformance]} == false)

-- age 9 school vacation (P05): over eight
#guard (permitRequired {ageYears := 9, activities := [Activity.appearanceDuringSchoolVacation]} == true)

-- age 7 school vacation (P05): not over eight
#guard (permitRequired {ageYears := 7, activities := [Activity.appearanceDuringSchoolVacation]} == false)

-- age 16 school vacation (P01 P05): 16 not covered
#guard (permitRequired {ageYears := 16, activities := [Activity.appearanceDuringSchoolVacation]} == false)

-- age 16 late performance, permitted performer (P01 P06): paragraph (4) reaches 8-18 despite P01
#guard (permitRequired {ageYears := 16, activities := [Activity.continuePast10pmToMidnight], permittedByLawAsPerformer := true} == true)

-- age 17 late performance, permitted performer (P01 P06): between 8 and 18
#guard (permitRequired {ageYears := 17, activities := [Activity.continuePast10pmToMidnight], permittedByLawAsPerformer := true} == true)

-- age 10 late performance, permitted performer (P06): between 8 and 18
#guard (permitRequired {ageYears := 10, activities := [Activity.continuePast10pmToMidnight], permittedByLawAsPerformer := true} == true)

-- age 16 late performance, not permitted performer (P06): (4) covers only minors permitted by law as performers; others under P01 limited to under 16
#guard (permitRequired {ageYears := 16, activities := [Activity.continuePast10pmToMidnight], permittedByLawAsPerformer := false} == false)

-- age 5 noncommercial (P07): paragraph (5)
#guard (permitRequired {ageYears := 5, activities := [Activity.noncommercialEntertainment]} == true)

-- age 14 phonograph (P08): paragraph (6)
#guard (permitRequired {ageYears := 14, activities := [Activity.phonographRecording]} == true)

-- age 1 model (P09): paragraph (7)
#guard (permitRequired {ageYears := 1, activities := [Activity.advertisingOrPhotoModel]} == true)

-- age 10 court-approved contract (P10): paragraph (8)
#guard (permitRequired {ageYears := 10, activities := [Activity.courtApprovedContract]} == true)

-- age 16 model (P01 P09): 16 not covered
#guard (permitRequired {ageYears := 16, activities := [Activity.advertisingOrPhotoModel]} == false)

-- exempted minor (P02): not otherwise exempted
#guard (permitRequired {ageYears := 10, activities := [Activity.dramaPlayOrBroadcastStudio], exemptedByChapter := true} == false)

-- age 11 mixed activities (P04 P08): phonograph recording requires permit at any age under 16
#guard (permitRequired {ageYears := 11, activities := [Activity.otherPerformance, Activity.phonographRecording]} == true)

-- no activities (P02): no listed activity
#guard (permitRequired {ageYears := 10, activities := []} == false)

-- prima facie: required, employed, not produced (P12): failure to produce consent
#guard (primaFacieIllegalEmployment {ageYears := 10, activities := [Activity.dramaPlayOrBroadcastStudio], isEmployedOrAppearing := true, permitProduced := false} == true)

-- prima facie: permit produced (P12): consent produced
#guard (primaFacieIllegalEmployment {ageYears := 10, activities := [Activity.dramaPlayOrBroadcastStudio], isEmployedOrAppearing := true, permitProduced := true} == false)

end CaliforniaLaw.LAB.S1308_5
