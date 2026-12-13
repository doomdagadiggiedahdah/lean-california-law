/-!
# Vehicle Code § 22357

Status: **passed**

## The law

Stats. 1995, Ch. 766, Sec. 29 (SB 726, 1995-96 session). In force from 1996-01-01.

**P01** (a) Whenever a local authority determines upon the basis of an engineering and traffic survey that a speed greater than 25 miles per hour would facilitate the orderly movement of vehicular traffic and would be reasonable and safe upon any street other than a state highway otherwise subject to a prima facie limit of 25 miles per hour, the local authority may by ordinance determine and declare a prima facie speed limit of 30, 35, 40, 45, 50, 55, or 60 miles per hour or a maximum speed limit of 65 miles per hour, whichever is found most appropriate to facilitate the orderly movement of traffic and is reasonable and safe.

**P02** The declared prima facie or maximum speed limit shall be effective when appropriate signs giving notice thereof are erected upon the street and shall not thereafter be revised except upon the basis of an engineering and traffic survey.

**P03** This section does not apply to any 25-mile-per-hour prima facie limit which is applicable when passing a school building or the grounds thereof or when passing a senior center or other facility primarily used by senior citizens.

**P04** (b) This section shall become operative on the date specified in subdivision (c) of Section 22366.
-/

/-!
## Choices made where the text is open

- "Whichever is found most appropriate" is taken as the given fact valueFoundMostAppropriate; a person or court must decide which listed value that is.
- P02 "shall not thereafter be revised except upon the basis of an engineering and traffic survey" is read as: a revision needs revisionBasedOnSurvey; a first declaration needs surveyDone and surveySupportsHigher.
- A prima facie limit is allowed only at 30, 35, 40, 45, 50, 55 or 60 and a maximum limit only at 65 (the "or" in P01 is read as attaching each kind to its own values).
- Whether the operative date in Section 22366(c) has arrived (P04) is taken from the header fact sectionOperative; it is not in this section.
- surveyDone false with surveySupportsHigher true (inconsistent facts).
-/

/-!
## Points a checker marked as unclear or missing

- the operative date depends on Section 22366(c), which is not in the file; it is taken as an input fact.
-/

namespace CaliforniaLaw.VEH.S22357

/-- Kind of speed limit a local authority declares (P01). -/
inductive LimitKind where
  /-- Prima facie limit. -/
  | primaFacie
  /-- Maximum limit. -/
  | maximum
  deriving DecidableEq, Repr

/-- Facts about a proposed or declared local speed limit (P01-P04). -/
structure Case where
  /-- Section is operative, i.e. the date in Section 22366(c) has arrived (P04). -/
  sectionOperative : Bool := true
  /-- The street is a state highway (P01). -/
  streetIsStateHighway : Bool := false
  /-- The street is otherwise subject to a prima facie limit of 25 mph (P01). -/
  subjectTo25PrimaFacie : Bool := true
  /-- The 25 mph limit is the one applying when passing a school building or grounds, or a senior
      center or other facility primarily used by senior citizens (P03). -/
  isSchoolOrSeniorZone25 : Bool := false
  /-- The local authority acts by ordinance (P01). -/
  byOrdinance : Bool := true
  /-- An engineering and traffic survey was done (P01, P02). -/
  surveyDone : Bool := false
  /-- The local authority determined on the basis of the survey that a speed greater than 25 mph would
      facilitate orderly movement of traffic and be reasonable and safe (P01). -/
  surveySupportsHigher : Bool := false
  /-- Kind of limit declared (P01). -/
  kind : LimitKind := LimitKind.primaFacie
  /-- Declared limit in miles per hour (P01). -/
  mph : Nat := 25
  /-- The declared value is the one found most appropriate to facilitate orderly movement of traffic and
      reasonable and safe (P01). -/
  valueFoundMostAppropriate : Bool := false
  /-- Appropriate signs giving notice of the limit have been erected on the street (P02). -/
  signsErected : Bool := false
  /-- This declaration revises an already declared limit (P02). -/
  isRevision : Bool := false
  /-- If a revision: it is based on an engineering and traffic survey (P02). -/
  revisionBasedOnSurvey : Bool := false
  deriving DecidableEq, Repr

-- "a prima facie speed limit of 30, 35, 40, 45, 50, 55, or 60 miles per hour or a maximum speed
-- limit of 65 miles per hour" -- each kind is tied to its own values.
def kindValueOk (c : Case) : Bool :=
  match c.kind with
  | LimitKind.primaFacie =>
    c.mph == 30 || c.mph == 35 || c.mph == 40 || c.mph == 45 ||
    c.mph == 50 || c.mph == 55 || c.mph == 60
  | LimitKind.maximum => c.mph == 65

/-- True if the local authority may validly declare this limit under this section: operative, not a
    state highway, street otherwise 25 prima facie and not a school/senior zone, by ordinance, survey
    supports higher, kind/value allowed (prima facie 30,35,40,45,50,55,60; maximum 65), value found most
    appropriate, and any revision survey-based. Does NOT cover whether signs make it effective. -/
-- (a) "Whenever a local authority determines upon the basis of an engineering and traffic survey that
-- a speed greater than 25 miles per hour would facilitate the orderly movement of vehicular traffic
-- and would be reasonable and safe upon any street other than a state highway otherwise subject to a
-- prima facie limit of 25 miles per hour, the local authority may by ordinance determine and declare
-- a prima facie speed limit of 30, ... or a maximum speed limit of 65 miles per hour, whichever is
-- found most appropriate ..."
-- "This section does not apply to any 25-mile-per-hour prima facie limit which is applicable when
-- passing a school building or the grounds thereof or when passing a senior center ..."
-- "(b) This section shall become operative on the date specified in subdivision (c) of Section 22366."
-- "shall not thereafter be revised except upon the basis of an engineering and traffic survey."
def mayDeclareLimit (c : Case) : Bool :=
  c.sectionOperative && !c.streetIsStateHighway && c.subjectTo25PrimaFacie &&
  !c.isSchoolOrSeniorZone25 && c.byOrdinance && c.surveyDone && c.surveySupportsHigher &&
  kindValueOk c && c.valueFoundMostAppropriate && (!c.isRevision || c.revisionBasedOnSurvey)

/-- True if the declared limit is in effect: validly declared (as above) and signs have been erected (P02). -/
-- "The declared prima facie or maximum speed limit shall be effective when appropriate signs giving
-- notice thereof are erected upon the street"
def limitEffective (c : Case) : Bool :=
  mayDeclareLimit c && c.signsErected

def validBase : Case :=
  { surveyDone := true, surveySupportsHigher := true, mph := 30, valueFoundMostAppropriate := true }

#guard mayDeclareLimit validBase
#guard !mayDeclareLimit { validBase with mph := 25 }
#guard mayDeclareLimit { validBase with mph := 60 }
#guard !mayDeclareLimit { validBase with mph := 61 }
#guard !mayDeclareLimit { validBase with mph := 65 }
#guard mayDeclareLimit { validBase with kind := LimitKind.maximum, mph := 65 }
#guard !mayDeclareLimit { validBase with kind := LimitKind.maximum, mph := 60 }
#guard !mayDeclareLimit { validBase with streetIsStateHighway := true }
#guard !mayDeclareLimit { validBase with isSchoolOrSeniorZone25 := true }
#guard !mayDeclareLimit { validBase with surveyDone := false }
#guard !mayDeclareLimit { validBase with isRevision := true }
#guard mayDeclareLimit { validBase with isRevision := true, revisionBasedOnSurvey := true }
#guard !limitEffective validBase
#guard limitEffective { validBase with signsErected := true }
#guard !limitEffective { validBase with signsErected := true, sectionOperative := false }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- base 30 prima facie (P01): 30 allowed
#guard (mayDeclareLimit {surveyDone := true, surveySupportsHigher := true, kind := LimitKind.primaFacie, mph := 30, valueFoundMostAppropriate := true} == true)

-- prima facie 25 (P01): 25 not in list
#guard (mayDeclareLimit {surveyDone := true, surveySupportsHigher := true, kind := LimitKind.primaFacie, mph := 25, valueFoundMostAppropriate := true} == false)

-- prima facie 60 (P01): 60 allowed
#guard (mayDeclareLimit {surveyDone := true, surveySupportsHigher := true, kind := LimitKind.primaFacie, mph := 60, valueFoundMostAppropriate := true} == true)

-- prima facie 65 (P01): 65 only as maximum
#guard (mayDeclareLimit {surveyDone := true, surveySupportsHigher := true, kind := LimitKind.primaFacie, mph := 65, valueFoundMostAppropriate := true} == false)

-- prima facie 32 (P01): not a listed value
#guard (mayDeclareLimit {surveyDone := true, surveySupportsHigher := true, kind := LimitKind.primaFacie, mph := 32, valueFoundMostAppropriate := true} == false)

-- maximum 65 (P01): maximum 65 allowed
#guard (mayDeclareLimit {surveyDone := true, surveySupportsHigher := true, kind := LimitKind.maximum, mph := 65, valueFoundMostAppropriate := true} == true)

-- maximum 60 (P01): maximum only 65
#guard (mayDeclareLimit {surveyDone := true, surveySupportsHigher := true, kind := LimitKind.maximum, mph := 60, valueFoundMostAppropriate := true} == false)

-- maximum 70 (P01): maximum only 65
#guard (mayDeclareLimit {surveyDone := true, surveySupportsHigher := true, kind := LimitKind.maximum, mph := 70, valueFoundMostAppropriate := true} == false)

-- state highway (P01): street other than state highway
#guard (mayDeclareLimit {streetIsStateHighway := true, surveyDone := true, surveySupportsHigher := true, kind := LimitKind.primaFacie, mph := 30, valueFoundMostAppropriate := true} == false)

-- school/senior zone (P03): section does not apply
#guard (mayDeclareLimit {isSchoolOrSeniorZone25 := true, surveyDone := true, surveySupportsHigher := true, kind := LimitKind.primaFacie, mph := 30, valueFoundMostAppropriate := true} == false)

-- not operative (P04): not yet operative
#guard (mayDeclareLimit {sectionOperative := false, surveyDone := true, surveySupportsHigher := true, kind := LimitKind.primaFacie, mph := 30, valueFoundMostAppropriate := true} == false)

-- not by ordinance (P01): must be by ordinance
#guard (mayDeclareLimit {byOrdinance := false, surveyDone := true, surveySupportsHigher := true, kind := LimitKind.primaFacie, mph := 30, valueFoundMostAppropriate := true} == false)

-- survey does not support (P01): requires determination on survey
#guard (mayDeclareLimit {surveyDone := true, surveySupportsHigher := false, kind := LimitKind.primaFacie, mph := 30, valueFoundMostAppropriate := true} == false)

-- not most appropriate (P01): whichever is found most appropriate
#guard (mayDeclareLimit {surveyDone := true, surveySupportsHigher := true, kind := LimitKind.primaFacie, mph := 30, valueFoundMostAppropriate := false} == false)

-- not otherwise 25 (P01): street must otherwise be 25 prima facie
#guard (mayDeclareLimit {subjectTo25PrimaFacie := false, surveyDone := true, surveySupportsHigher := true, kind := LimitKind.primaFacie, mph := 30, valueFoundMostAppropriate := true} == false)

-- revision with survey (P02): revision on survey basis
#guard (mayDeclareLimit {surveyDone := true, surveySupportsHigher := true, kind := LimitKind.primaFacie, mph := 40, valueFoundMostAppropriate := true, isRevision := true, revisionBasedOnSurvey := true} == true)

-- revision without survey (P02): revision only on survey basis
#guard (mayDeclareLimit {surveyDone := true, surveySupportsHigher := true, kind := LimitKind.primaFacie, mph := 40, valueFoundMostAppropriate := true, isRevision := true, revisionBasedOnSurvey := false} == false)

-- effective with signs (P02): effective when signs erected
#guard (limitEffective {surveyDone := true, surveySupportsHigher := true, kind := LimitKind.primaFacie, mph := 30, valueFoundMostAppropriate := true, signsErected := true} == true)

-- no signs (P02): not yet effective
#guard (limitEffective {surveyDone := true, surveySupportsHigher := true, kind := LimitKind.primaFacie, mph := 30, valueFoundMostAppropriate := true, signsErected := false} == false)

-- signs but invalid value (P01 P02): not validly declared
#guard (limitEffective {surveyDone := true, surveySupportsHigher := true, kind := LimitKind.primaFacie, mph := 65, valueFoundMostAppropriate := true, signsErected := true} == false)

-- maximum 65 with signs (P01 P02): valid and signed
#guard (limitEffective {surveyDone := true, surveySupportsHigher := true, kind := LimitKind.maximum, mph := 65, valueFoundMostAppropriate := true, signsErected := true} == true)

-- signs, state highway (P01 P02): not validly declared
#guard (limitEffective {streetIsStateHighway := true, surveyDone := true, surveySupportsHigher := true, kind := LimitKind.primaFacie, mph := 55, valueFoundMostAppropriate := true, signsErected := true} == false)

end CaliforniaLaw.VEH.S22357
