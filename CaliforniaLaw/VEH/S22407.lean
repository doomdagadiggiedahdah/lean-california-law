/-!
# Vehicle Code § 22407

Status: **passed**

## The law

Stats. 1973, Ch. 82, Sec. 1. In force from between 1973-01-01 and 1975-01-01 (exact day not in files).

**P01** Whenever the Department of Transportation or local authority determines upon the basis of engineering studies and a traffic survey that the speed of 55 miles per hour is more than is reasonable or safe for vehicles mentioned in subdivision (a) of Section 22406, which have a manufacturer’s gross vehicle weight rating of 10,000 pounds or more, in descending a grade upon any portion of a highway, the department or local authority, with respect to highways under their respective jurisdiction, may determine and declare a speed limit of 50, 45, 40, 35, 30, 25, or 20 miles per hour, whichever is found most appropriate to facilitate the orderly movement of traffic
and is reasonable and safe, which declared speed limit shall be effective for such vehicles when appropriate signs giving notice thereof are erected upon the highway.
-/

/-!
## Choices made where the text is open

- "whichever is found most appropriate" is a judgment by the authority; modelled as the single yes/no field limitFoundMostAppropriate.
- Whether the authority must be the one whose jurisdiction covers the highway is read as: Caltrans or local authority, and the highway is under its own jurisdiction.
- Vehicles in "subdivision (a) of Section 22406" are taken as a given fact; the text of 22406 is not in this section.
-/

/-!
## Points a checker marked as unclear or missing

- The weight threshold is '10,000 pounds or more', and the code uses >= 10000. This matches.
- The code requires limitFoundMostAppropriate before the authority may declare a limit. 'Whichever is found most appropriate' is a selection criterion among the listed values, so requiring it is a fair reading.
-/

namespace CaliforniaLaw.VEH.S22407

/-- Which body acts (P01). -/
inductive Authority where
  /-- The Department of Transportation. -/
  | caltrans
  /-- A local authority. -/
  | local
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one proposed downgrade speed limit for heavy vehicles. -/
structure Case where
  /-- Who is declaring the limit (P01). -/
  authority : Authority := Authority.other
  /-- The highway is under the jurisdiction of that authority (P01). -/
  highwayUnderItsJurisdiction : Bool := false
  /-- The authority determined, based on engineering studies AND a traffic survey, that 55 mph is more
  than reasonable or safe (P01). -/
  determinedOnStudiesAndSurvey : Bool := false
  /-- The vehicles are those mentioned in Section 22406(a) (P01). -/
  vehiclesInSection22406a : Bool := false
  /-- Their manufacturer's gross vehicle weight rating, in pounds (P01). -/
  grossVehicleWeightRatingLbs : Nat := 0
  /-- The portion of highway is in descending a grade (P01). -/
  descendingGrade : Bool := false
  /-- The speed limit proposed, in miles per hour (P01). -/
  proposedLimitMph : Nat := 0
  /-- Appropriate signs giving notice of the limit have been erected on the highway (P01). -/
  signsErected : Bool := false
  /-- The proposed limit is the one found most appropriate to facilitate orderly movement of traffic and
  to be reasonable and safe (a judgment of the authority; one yes/no field) (P01). -/
  limitFoundMostAppropriate : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the authority may determine and declare the proposed limit (all conditions of P01 met, weight
10,000 lb or more, limit one of 50, 45, 40, 35, 30, 25, 20 mph); else 0. Does not say whether the limit
is yet effective. -/
-- "Whenever the Department of Transportation or local authority determines upon the basis of engineering studies and a traffic survey that the speed of 55 miles per hour is more than is reasonable or safe for vehicles mentioned in subdivision (a) of Section 22406, which have a manufacturer's gross vehicle weight rating of 10,000 pounds or more, in descending a grade ..., the department or local authority, with respect to highways under their respective jurisdiction, may determine and declare a speed limit of 50, 45, 40, 35, 30, 25, or 20 miles per hour, whichever is found most appropriate ..."
def mayDeclareLimit (c : Case) : Nat :=
  if (c.authority != Authority.other) && c.highwayUnderItsJurisdiction &&
     c.determinedOnStudiesAndSurvey && c.vehiclesInSection22406a &&
     decide (c.grossVehicleWeightRatingLbs ≥ 10000) && c.descendingGrade &&
     (c.proposedLimitMph == 50 || c.proposedLimitMph == 45 || c.proposedLimitMph == 40 ||
      c.proposedLimitMph == 35 || c.proposedLimitMph == 30 || c.proposedLimitMph == 25 ||
      c.proposedLimitMph == 20) &&
     c.limitFoundMostAppropriate then 1 else 0

/-- 1 if a validly declared limit (as in `mayDeclareLimit`) is effective for such vehicles, which also
requires that signs have been erected; else 0. -/
-- "which declared speed limit shall be effective for such vehicles when appropriate signs giving notice thereof are erected upon the highway."
def limitEffective (c : Case) : Nat :=
  if mayDeclareLimit c == 1 && c.signsErected then 1 else 0

def testOk : Case :=
  { authority := Authority.caltrans, highwayUnderItsJurisdiction := true,
    determinedOnStudiesAndSurvey := true, vehiclesInSection22406a := true,
    grossVehicleWeightRatingLbs := 10000, descendingGrade := true,
    proposedLimitMph := 50, limitFoundMostAppropriate := true }

#guard mayDeclareLimit testOk == 1
#guard mayDeclareLimit { testOk with grossVehicleWeightRatingLbs := 9999 } == 0
#guard mayDeclareLimit { testOk with grossVehicleWeightRatingLbs := 10001 } == 1
#guard mayDeclareLimit { testOk with proposedLimitMph := 55 } == 0
#guard mayDeclareLimit { testOk with proposedLimitMph := 20 } == 1
#guard mayDeclareLimit { testOk with proposedLimitMph := 15 } == 0
#guard mayDeclareLimit { testOk with proposedLimitMph := 47 } == 0
#guard mayDeclareLimit { testOk with authority := Authority.other } == 0
#guard mayDeclareLimit { testOk with descendingGrade := false } == 0
#guard limitEffective testOk == 0
#guard limitEffective { testOk with signsErected := true } == 1
#guard limitEffective { testOk with signsErected := true, proposedLimitMph := 60 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- caltrans, all met, 10,000 lb, 45 mph (P01): 10,000 pounds or more includes exactly 10,000
#guard (mayDeclareLimit {authority := Authority.caltrans, highwayUnderItsJurisdiction := true, determinedOnStudiesAndSurvey := true, vehiclesInSection22406a := true, grossVehicleWeightRatingLbs := 10000, descendingGrade := true, proposedLimitMph := 45, limitFoundMostAppropriate := true} == 1)

-- weight 9,999 (P01): under 10,000 pounds
#guard (mayDeclareLimit {authority := Authority.caltrans, highwayUnderItsJurisdiction := true, determinedOnStudiesAndSurvey := true, vehiclesInSection22406a := true, grossVehicleWeightRatingLbs := 9999, descendingGrade := true, proposedLimitMph := 45, limitFoundMostAppropriate := true} == 0)

-- weight 10,001, local authority (P01): local authority may also declare; over 10,000
#guard (mayDeclareLimit {authority := Authority.local, highwayUnderItsJurisdiction := true, determinedOnStudiesAndSurvey := true, vehiclesInSection22406a := true, grossVehicleWeightRatingLbs := 10001, descendingGrade := true, proposedLimitMph := 45, limitFoundMostAppropriate := true} == 1)

-- other authority (P01): only the department or a local authority
#guard (mayDeclareLimit {authority := Authority.other, highwayUnderItsJurisdiction := true, determinedOnStudiesAndSurvey := true, vehiclesInSection22406a := true, grossVehicleWeightRatingLbs := 20000, descendingGrade := true, proposedLimitMph := 45, limitFoundMostAppropriate := true} == 0)

-- not its jurisdiction (P01): only highways under their respective jurisdiction
#guard (mayDeclareLimit {authority := Authority.caltrans, highwayUnderItsJurisdiction := false, determinedOnStudiesAndSurvey := true, vehiclesInSection22406a := true, grossVehicleWeightRatingLbs := 20000, descendingGrade := true, proposedLimitMph := 45, limitFoundMostAppropriate := true} == 0)

-- no studies/survey determination (P01): determination on engineering studies and traffic survey required
#guard (mayDeclareLimit {authority := Authority.caltrans, highwayUnderItsJurisdiction := true, determinedOnStudiesAndSurvey := false, vehiclesInSection22406a := true, grossVehicleWeightRatingLbs := 20000, descendingGrade := true, proposedLimitMph := 45, limitFoundMostAppropriate := true} == 0)

-- not 22406(a) vehicles (P01): only vehicles mentioned in 22406(a)
#guard (mayDeclareLimit {authority := Authority.caltrans, highwayUnderItsJurisdiction := true, determinedOnStudiesAndSurvey := true, vehiclesInSection22406a := false, grossVehicleWeightRatingLbs := 20000, descendingGrade := true, proposedLimitMph := 45, limitFoundMostAppropriate := true} == 0)

-- not descending a grade (P01): only in descending a grade
#guard (mayDeclareLimit {authority := Authority.caltrans, highwayUnderItsJurisdiction := true, determinedOnStudiesAndSurvey := true, vehiclesInSection22406a := true, grossVehicleWeightRatingLbs := 20000, descendingGrade := false, proposedLimitMph := 45, limitFoundMostAppropriate := true} == 0)

-- not most appropriate (P01): must be the limit found most appropriate
#guard (mayDeclareLimit {authority := Authority.caltrans, highwayUnderItsJurisdiction := true, determinedOnStudiesAndSurvey := true, vehiclesInSection22406a := true, grossVehicleWeightRatingLbs := 20000, descendingGrade := true, proposedLimitMph := 45, limitFoundMostAppropriate := false} == 0)

-- limit 50 (P01): 50 is listed
#guard (mayDeclareLimit {authority := Authority.caltrans, highwayUnderItsJurisdiction := true, determinedOnStudiesAndSurvey := true, vehiclesInSection22406a := true, grossVehicleWeightRatingLbs := 20000, descendingGrade := true, proposedLimitMph := 50, limitFoundMostAppropriate := true} == 1)

-- limit 20 (P01): 20 is listed
#guard (mayDeclareLimit {authority := Authority.caltrans, highwayUnderItsJurisdiction := true, determinedOnStudiesAndSurvey := true, vehiclesInSection22406a := true, grossVehicleWeightRatingLbs := 20000, descendingGrade := true, proposedLimitMph := 20, limitFoundMostAppropriate := true} == 1)

-- limit 55 (P01): 55 not in list
#guard (mayDeclareLimit {authority := Authority.caltrans, highwayUnderItsJurisdiction := true, determinedOnStudiesAndSurvey := true, vehiclesInSection22406a := true, grossVehicleWeightRatingLbs := 20000, descendingGrade := true, proposedLimitMph := 55, limitFoundMostAppropriate := true} == 0)

-- limit 15 (P01): 15 not in list
#guard (mayDeclareLimit {authority := Authority.caltrans, highwayUnderItsJurisdiction := true, determinedOnStudiesAndSurvey := true, vehiclesInSection22406a := true, grossVehicleWeightRatingLbs := 20000, descendingGrade := true, proposedLimitMph := 15, limitFoundMostAppropriate := true} == 0)

-- limit 42 (P01): only multiples of 5 listed
#guard (mayDeclareLimit {authority := Authority.caltrans, highwayUnderItsJurisdiction := true, determinedOnStudiesAndSurvey := true, vehiclesInSection22406a := true, grossVehicleWeightRatingLbs := 20000, descendingGrade := true, proposedLimitMph := 42, limitFoundMostAppropriate := true} == 0)

-- may declare without signs (P01): signs affect effectiveness, not declaration
#guard (mayDeclareLimit {authority := Authority.caltrans, highwayUnderItsJurisdiction := true, determinedOnStudiesAndSurvey := true, vehiclesInSection22406a := true, grossVehicleWeightRatingLbs := 20000, descendingGrade := true, proposedLimitMph := 35, limitFoundMostAppropriate := true, signsErected := false} == 1)

-- not effective without signs (P01): effective when signs are erected
#guard (limitEffective {authority := Authority.caltrans, highwayUnderItsJurisdiction := true, determinedOnStudiesAndSurvey := true, vehiclesInSection22406a := true, grossVehicleWeightRatingLbs := 20000, descendingGrade := true, proposedLimitMph := 35, limitFoundMostAppropriate := true, signsErected := false} == 0)

-- effective with signs (P01): valid limit plus signs
#guard (limitEffective {authority := Authority.local, highwayUnderItsJurisdiction := true, determinedOnStudiesAndSurvey := true, vehiclesInSection22406a := true, grossVehicleWeightRatingLbs := 10000, descendingGrade := true, proposedLimitMph := 35, limitFoundMostAppropriate := true, signsErected := true} == 1)

-- signs but weight 9,999 (P01): not a valid limit for these vehicles
#guard (limitEffective {authority := Authority.caltrans, highwayUnderItsJurisdiction := true, determinedOnStudiesAndSurvey := true, vehiclesInSection22406a := true, grossVehicleWeightRatingLbs := 9999, descendingGrade := true, proposedLimitMph := 35, limitFoundMostAppropriate := true, signsErected := true} == 0)

-- signs but limit 55 (P01): 55 not a declarable limit
#guard (limitEffective {authority := Authority.caltrans, highwayUnderItsJurisdiction := true, determinedOnStudiesAndSurvey := true, vehiclesInSection22406a := true, grossVehicleWeightRatingLbs := 20000, descendingGrade := true, proposedLimitMph := 55, limitFoundMostAppropriate := true, signsErected := true} == 0)

end CaliforniaLaw.VEH.S22407
