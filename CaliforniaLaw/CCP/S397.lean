/-!
# Code of Civil Procedure § 397

Status: **passed**

## The law

Stats. 1992, Ch. 163, Sec. 19 (AB 2641, 1991-92 session). In force from 1994-01-01.

**P01** The court may, on motion, change the place of trial in the following cases:

**P02** (a) When the court designated in the complaint is not the proper court.

**P03** (b) When there is reason to believe that an impartial trial cannot be had therein.

**P04** (c) When the convenience of witnesses and the ends of justice would be promoted by the change.

**P05** (d) When from any cause there is no judge of the court qualified to act.

**P06** (e) When a proceeding for dissolution of marriage has been filed in the county in which the petitioner has been a resident for three months next preceding the commencement of the proceeding, and the respondent at the time of the commencement of the proceeding is a resident of another county in this state, to the county of the respondent’s residence when the ends of justice would be promoted by the change.

**P07** If a motion to change the place of trial is made pursuant to this paragraph, the court may, prior to the determination of such motion, consider and determine motions for allowance of temporary spousal support, support of children, temporary restraining orders, attorneys’ fees, and costs, and make all necessary and proper orders in connection therewith.
-/

/-!
## Choices made where the text is open

- P06: "resident for three months" is read as at least 3 whole months immediately before the proceeding began.
- P07: "pursuant to this paragraph" is read as the motion under ground (e); the header flag motionMadeUnderGroundE is taken as given, without checking the merits of (e).
- Ground (a): who decides whether the court is the "proper court" is left to a court; the header gives it as one yes/no.
- Grounds (b) and (c) (reason to believe; convenience and ends of justice) are court judgments taken as given.
- Ground (e) facts all met but motionMadeUnderGroundE false: whether courtMayChangeVenue needs the motion to be made under (e).
- motionMadeUnderGroundE true while motionMade false (inconsistent facts).
-/

/-!
## Points a checker marked as unclear or missing

- ground (e) allows a change only 'to the county of the respondent's residence'; the facts have no destination county, so a motion to move to some other county is still reported as allowed.
- residence is in whole months; partial months near the 3-month line can't be expressed.
-/

namespace CaliforniaLaw.CCP.S397

/-- Facts about a motion to change the place of trial (CCP 397). -/
structure Case where
  /-- P01: a motion to change place of trial has been made. -/
  motionMade : Bool := false
  /-- P06: the motion was made under ground (e) (dissolution of marriage). -/
  motionMadeUnderGroundE : Bool := false
  /-- P07: the court has already determined the motion. -/
  motionAlreadyDetermined : Bool := false
  /-- P02(a): the court designated in the complaint is not the proper court. -/
  courtNotProper : Bool := false
  /-- P03(b): there is reason to believe an impartial trial cannot be had in the court. -/
  impartialTrialImpossible : Bool := false
  /-- P04(c): convenience of witnesses and the ends of justice would be promoted by the change. One yes/no a court decides. -/
  witnessConvenienceAndJustice : Bool := false
  /-- P05(d): from any cause, there is no judge of the court qualified to act. -/
  noQualifiedJudge : Bool := false
  /-- P06(e): a dissolution of marriage proceeding has been filed. -/
  dissolutionFiled : Bool := false
  /-- P06(e): whole months the petitioner has resided in the county where filed, immediately before the proceeding commenced. -/
  petitionerResidenceMonths : Nat := 0
  /-- P06(e): at commencement, the respondent resided in another county in California. -/
  respondentResidesInOtherCaCounty : Bool := false
  /-- P06(e): the ends of justice would be promoted by changing to the respondent's county of residence. One yes/no a court decides. -/
  endsOfJusticePromotedByChangeToRespondentCounty : Bool := false
  deriving DecidableEq, Repr

/-- True if a motion has been made and at least one of grounds (a) through (e) is met, so the court may change the place of trial. Does not cover whether the court will in fact grant it. -/
-- P01: "The court may, on motion, change the place of trial in the following cases:"
-- P02 (a): "When the court designated in the complaint is not the proper court."
-- P03 (b): "When there is reason to believe that an impartial trial cannot be had therein."
-- P04 (c): "When the convenience of witnesses and the ends of justice would be promoted by the change."
-- P05 (d): "When from any cause there is no judge of the court qualified to act."
-- P06 (e): "When a proceeding for dissolution of marriage has been filed in the county in which the
-- petitioner has been a resident for three months next preceding the commencement of the proceeding,
-- and the respondent ... is a resident of another county in this state, to the county of the
-- respondent's residence when the ends of justice would be promoted by the change."
def courtMayChangeVenue (c : Case) : Bool :=
  c.motionMade &&
    (c.courtNotProper
      || c.impartialTrialImpossible
      || c.witnessConvenienceAndJustice
      || c.noQualifiedJudge
      || (c.dissolutionFiled && decide (c.petitionerResidenceMonths ≥ 3)
          && c.respondentResidesInOtherCaCounty
          && c.endsOfJusticePromotedByChangeToRespondentCounty))

/-- True if the court may, before determining the motion, consider and determine motions for temporary spousal support, child support, temporary restraining orders, attorneys' fees and costs (P07). Depends only on the motion having been made under ground (e) and not yet determined, not on whether (e)'s merits are met. -/
-- P07: "If a motion to change the place of trial is made pursuant to this paragraph, the court may,
-- prior to the determination of such motion, consider and determine motions for allowance of
-- temporary spousal support, support of children, temporary restraining orders, attorneys' fees,
-- and costs, and make all necessary and proper orders in connection therewith."
def mayDecideInterimMotionsFirst (c : Case) : Bool :=
  c.motionMade && c.motionMadeUnderGroundE && !c.motionAlreadyDetermined

#guard courtMayChangeVenue {} == false
#guard courtMayChangeVenue { courtNotProper := true } == false
#guard courtMayChangeVenue { motionMade := true } == false
#guard courtMayChangeVenue { motionMade := true, courtNotProper := true } == true
#guard courtMayChangeVenue { motionMade := true, impartialTrialImpossible := true } == true
#guard courtMayChangeVenue { motionMade := true, witnessConvenienceAndJustice := true } == true
#guard courtMayChangeVenue { motionMade := true, noQualifiedJudge := true } == true
-- ground (e): 3 months ok, 2 not
#guard courtMayChangeVenue { motionMade := true, dissolutionFiled := true, petitionerResidenceMonths := 3, respondentResidesInOtherCaCounty := true, endsOfJusticePromotedByChangeToRespondentCounty := true } == true
#guard courtMayChangeVenue { motionMade := true, dissolutionFiled := true, petitionerResidenceMonths := 2, respondentResidesInOtherCaCounty := true, endsOfJusticePromotedByChangeToRespondentCounty := true } == false
#guard courtMayChangeVenue { motionMade := true, dissolutionFiled := true, petitionerResidenceMonths := 6, respondentResidesInOtherCaCounty := false, endsOfJusticePromotedByChangeToRespondentCounty := true } == false
#guard courtMayChangeVenue { motionMade := true, dissolutionFiled := true, petitionerResidenceMonths := 6, respondentResidesInOtherCaCounty := true } == false
#guard mayDecideInterimMotionsFirst { motionMade := true, motionMadeUnderGroundE := true } == true
#guard mayDecideInterimMotionsFirst { motionMade := true, motionMadeUnderGroundE := true, motionAlreadyDetermined := true } == false
#guard mayDecideInterimMotionsFirst { motionMade := true } == false
#guard mayDecideInterimMotionsFirst { motionMadeUnderGroundE := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing (P01): no motion, no ground
#guard (courtMayChangeVenue {} == false)

-- (a) not proper court (P01 P02): ground (a)
#guard (courtMayChangeVenue {motionMade := true, courtNotProper := true} == true)

-- (a) without motion (P01 P02): on motion
#guard (courtMayChangeVenue {courtNotProper := true} == false)

-- motion but no ground (P01): no ground
#guard (courtMayChangeVenue {motionMade := true} == false)

-- (b) impartial trial (P03): ground (b)
#guard (courtMayChangeVenue {motionMade := true, impartialTrialImpossible := true} == true)

-- (c) witness convenience (P04): ground (c)
#guard (courtMayChangeVenue {motionMade := true, witnessConvenienceAndJustice := true} == true)

-- (d) no qualified judge (P05): ground (d)
#guard (courtMayChangeVenue {motionMade := true, noQualifiedJudge := true} == true)

-- (e) exactly 3 months (P06): resident three months
#guard (courtMayChangeVenue {motionMade := true, motionMadeUnderGroundE := true, dissolutionFiled := true, petitionerResidenceMonths := 3, respondentResidesInOtherCaCounty := true, endsOfJusticePromotedByChangeToRespondentCounty := true} == true)

-- (e) 4 months (P06): over three months
#guard (courtMayChangeVenue {motionMade := true, motionMadeUnderGroundE := true, dissolutionFiled := true, petitionerResidenceMonths := 4, respondentResidesInOtherCaCounty := true, endsOfJusticePromotedByChangeToRespondentCounty := true} == true)

-- (e) 2 months (P06): under three months
#guard (courtMayChangeVenue {motionMade := true, motionMadeUnderGroundE := true, dissolutionFiled := true, petitionerResidenceMonths := 2, respondentResidesInOtherCaCounty := true, endsOfJusticePromotedByChangeToRespondentCounty := true} == false)

-- (e) respondent same county (P06): respondent must reside in another county
#guard (courtMayChangeVenue {motionMade := true, motionMadeUnderGroundE := true, dissolutionFiled := true, petitionerResidenceMonths := 6, respondentResidesInOtherCaCounty := false, endsOfJusticePromotedByChangeToRespondentCounty := true} == false)

-- (e) ends of justice not served (P06): requires ends of justice
#guard (courtMayChangeVenue {motionMade := true, motionMadeUnderGroundE := true, dissolutionFiled := true, petitionerResidenceMonths := 6, respondentResidesInOtherCaCounty := true, endsOfJusticePromotedByChangeToRespondentCounty := false} == false)

-- (e) no dissolution (P06): dissolution proceeding required
#guard (courtMayChangeVenue {motionMade := true, motionMadeUnderGroundE := true, dissolutionFiled := false, petitionerResidenceMonths := 6, respondentResidesInOtherCaCounty := true, endsOfJusticePromotedByChangeToRespondentCounty := true} == false)

-- (e) fails but (c) met (P04 P06): any ground suffices
#guard (courtMayChangeVenue {motionMade := true, motionMadeUnderGroundE := true, dissolutionFiled := true, petitionerResidenceMonths := 2, respondentResidesInOtherCaCounty := true, endsOfJusticePromotedByChangeToRespondentCounty := true, witnessConvenienceAndJustice := true} == true)

-- interim motions first (P07): motion under (e) not yet determined
#guard (mayDecideInterimMotionsFirst {motionMade := true, motionMadeUnderGroundE := true} == true)

-- interim after determination (P07): prior to the determination only
#guard (mayDecideInterimMotionsFirst {motionMade := true, motionMadeUnderGroundE := true, motionAlreadyDetermined := true} == false)

-- interim, motion not under (e) (P07): only motions under this paragraph
#guard (mayDecideInterimMotionsFirst {motionMade := true, courtNotProper := true} == false)

-- interim even if (e) merits fail (P06 P07): depends on motion being made, not merits
#guard (mayDecideInterimMotionsFirst {motionMade := true, motionMadeUnderGroundE := true, dissolutionFiled := true, petitionerResidenceMonths := 2} == true)

-- interim, no motion (P07): no motion
#guard (mayDecideInterimMotionsFirst {} == false)

end CaliforniaLaw.CCP.S397
