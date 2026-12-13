/-!
# Code of Civil Procedure § 329.5

Status: **passed**

## The law

Stats. 1959, Ch. 1007. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** The validity of an assessment or supplemental assessment against real property for public improvements, the proceedings for which are prescribed by the legislative body of any chartered city, shall not be contested in any action or proceeding unless the action or proceeding is commenced within 30 days after the assessment is levied, or such longer period as the legislative body may provide.

**P02** Any appeal from a final judgment in such an action or proceeding shall be perfected within 30 days after the entry of judgment.
-/

/-!
## Choices made where the text is open

- If the legislative body provides a period shorter than 30 days, I ignored it and kept 30 (the text only allows a "longer" period). Confirm.
- P02 "such an action or proceeding" is taken to mean a contest of an assessment covered by P01, so the 30-day appeal period applies only when the case is a chartered-city improvement assessment. The legislative body's longer period does not extend the appeal period.
- Whether the 30 days run from the day of levy (day 0) or the next day is not decided here; the functions return only the number of days.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'such longer period': the code ignores a shorter period set by the legislative body and uses max(30, d). This matches the word 'longer'.
- The four parts of applicability (assessment or supplemental assessment, real property, public improvements, proceedings prescribed by a chartered city's legislative body) are merged into one Bool. That is fine, but no function checks whether a particular filing was timely.
-/

namespace CaliforniaLaw.CCP.S329_5

/-- One challenge to a street or similar improvement assessment (CCP 329.5). -/
structure Case where
  /-- True if this is an assessment or supplemental assessment against real property for public improvements, with proceedings prescribed by the legislative body of a chartered city (P01). -/
  isCharteredCityImprovementAssessment : Bool := true
  /-- A longer period, in days after the assessment is levied, that the legislative body provides, if any (P01). -/
  longerPeriodDays : Option Nat := none
  deriving DecidableEq, Repr

/-- Number of days after the assessment is levied within which an action or proceeding contesting its validity must be commenced (P01): 30 or the longer period if provided. None if the section does not apply. Does NOT cover whether a particular filing was timely. -/
-- "shall not be contested in any action or proceeding unless the action or proceeding is commenced
-- within 30 days after the assessment is levied, or such longer period as the legislative body may
-- provide."
-- A "longer" period shorter than 30 is not longer, so the larger of the two is used.
def contestDeadlineDays (c : Case) : Option Nat :=
  if c.isCharteredCityImprovementAssessment then
    (match c.longerPeriodDays with
      | none => some 30
      | some d => some (Nat.max 30 d))
  else none

/-- Number of days after entry of judgment within which an appeal from a final judgment in such an action must be perfected (P02). None if the section does not apply. -/
-- "Any appeal from a final judgment in such an action or proceeding shall be perfected within 30 days
-- after the entry of judgment."
def appealDeadlineDays (c : Case) : Option Nat :=
  if c.isCharteredCityImprovementAssessment then some 30 else none

-- Tests
#guard contestDeadlineDays {} == some 30
#guard contestDeadlineDays { longerPeriodDays := some 60 } == some 60
#guard contestDeadlineDays { longerPeriodDays := some 31 } == some 31
#guard contestDeadlineDays { longerPeriodDays := some 30 } == some 30
#guard contestDeadlineDays { longerPeriodDays := some 29 } == some 30
#guard contestDeadlineDays { isCharteredCityImprovementAssessment := false } == none
#guard contestDeadlineDays { isCharteredCityImprovementAssessment := false, longerPeriodDays := some 90 } == none
#guard appealDeadlineDays {} == some 30
#guard appealDeadlineDays { longerPeriodDays := some 90 } == some 30
#guard appealDeadlineDays { isCharteredCityImprovementAssessment := false } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no longer period: 30 days (P01): within 30 days after levy
#guard (contestDeadlineDays {} == some 30)

-- longer period 45 days (P01): such longer period as legislative body provides
#guard (contestDeadlineDays {longerPeriodDays := some 45} == some 45)

-- longer period 31 days (P01): one over 30 is longer
#guard (contestDeadlineDays {longerPeriodDays := some 31} == some 31)

-- period of exactly 30 days (P01): same as statutory 30
#guard (contestDeadlineDays {longerPeriodDays := some 30} == some 30)

-- shorter period 29 days ignored (P01): only a longer period can replace 30
#guard (contestDeadlineDays {longerPeriodDays := some 29} == some 30)

-- shorter period 10 days ignored (P01): only a longer period can replace 30
#guard (contestDeadlineDays {longerPeriodDays := some 10} == some 30)

-- not a chartered city assessment (P01): section does not apply
#guard (contestDeadlineDays {isCharteredCityImprovementAssessment := false} == (none : Option Nat))

-- not chartered city, longer period given (P01): section does not apply
#guard (contestDeadlineDays {isCharteredCityImprovementAssessment := false, longerPeriodDays := some 60} == (none : Option Nat))

-- appeal 30 days (P02): appeal perfected within 30 days after entry of judgment
#guard (appealDeadlineDays {} == some 30)

-- appeal 30 days even with longer contest period (P01 P02): longer period applies only to commencing the contest
#guard (appealDeadlineDays {longerPeriodDays := some 60} == some 30)

-- appeal not applicable (P02): not such an action
#guard (appealDeadlineDays {isCharteredCityImprovementAssessment := false} == (none : Option Nat))

-- longer period 365 days (P01): longer period provided
#guard (contestDeadlineDays {longerPeriodDays := some 365} == some 365)

end CaliforniaLaw.CCP.S329_5
