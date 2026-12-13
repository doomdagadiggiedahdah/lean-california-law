/-!
# Vehicle Code § 21373

Status: **passed**

## The law

Stats. 1969, Ch. 1061. In force from between 1969-01-01 and 1971-01-01 (exact day not in files).

**P01** The governing board of any school district may request the appropriate city, county, city and county or state agency to install traffic control devices in accordance with the warrants established pursuant to Section 21372.

**P02** Within 90 days thereafter, the city, county, city and county or state agency involved shall undertake an engineering and traffic survey to determine whether the requested crossing protection meets the warrants established pursuant to Section 21372.

**P03** The city, county, city and county, or state agency involved may require the requesting school district to pay an amount not to exceed 50 percent of the cost of the survey.

**P04** If it is determined that such requested
protection is warranted, it shall be installed by the city, county, city and county or state agency involved.
-/

/-!
## Choices made where the text is open

- "Within 90 days thereafter" is read as 90 days after the request; the text does not say whether it runs from the request being made or received.
- Whether the agency may charge the district (P03) at all is discretionary ("may require"); the model gives only the upper limit, with 50 percent rounded down as in the header.
- "Appropriate" agency is taken as an input fact (`toAppropriateAgency`).
-/

/-!
## Points a checker marked as unclear or missing

- A request that is not by the governing board, or not to the appropriate agency, triggers nothing. The code returns 0 days and a 0 cap for such a request. That is a convention for 'not applicable'.
-/

namespace CaliforniaLaw.VEH.S21373

/-- Facts about one school district request for traffic control devices. -/
structure Case where
  /-- The governing board of a school district made the request (P01). -/
  requestedByGoverningBoard : Bool := false
  /-- The request was made to the appropriate city, county, city and county or state agency (P01). -/
  toAppropriateAgency : Bool := false
  /-- Cost of the engineering and traffic survey, in cents (P03). -/
  surveyCostCents : Nat := 0
  /-- The survey determined the requested crossing protection meets the warrants established under Section 21372 (P02, P04). -/
  surveyFindsWarranted : Bool := false
  deriving DecidableEq, Repr

/- P01: "The governing board of any school district may request the appropriate city, county, city and county or state agency to install traffic control devices ..." -/
def isValidRequest (c : Case) : Bool :=
  c.requestedByGoverningBoard && c.toAppropriateAgency

/-- Number of days after the request within which the agency must undertake the engineering and traffic survey (P02). Returns 0 if the request is not a valid request under P01. Does NOT cover when the survey must finish. -/
/- P02: "Within 90 days thereafter, the city, county, city and county or state agency involved shall undertake an engineering and traffic survey ..." -/
def surveyDeadlineDays (c : Case) : Nat :=
  if isValidRequest c then 90 else 0

/-- Maximum amount in cents the agency may require the school district to pay toward the survey (P03): at most 50 percent of the survey cost, rounded down. Returns 0 if the request is not valid under P01. -/
/- P03: "...may require the requesting school district to pay an amount not to exceed 50 percent of the cost of the survey." Rounded down, as the header says. -/
def maxDistrictSurveyPaymentCents (c : Case) : Nat :=
  if isValidRequest c then c.surveyCostCents * 50 / 100 else 0

/-- Must the agency install the requested protection (P04)? True only for a valid request whose survey finds it warranted. Does NOT cover installation timing. -/
/- P04: "If it is determined that such requested protection is warranted, it shall be installed by the city, county, city and county or state agency involved." -/
def mustInstall (c : Case) : Bool :=
  isValidRequest c && c.surveyFindsWarranted

def validCase : Case :=
  { requestedByGoverningBoard := true, toAppropriateAgency := true }

#guard surveyDeadlineDays validCase == 90
#guard surveyDeadlineDays {} == 0
#guard surveyDeadlineDays { requestedByGoverningBoard := true } == 0
#guard surveyDeadlineDays { toAppropriateAgency := true } == 0
#guard maxDistrictSurveyPaymentCents { validCase with surveyCostCents := 1000 } == 500
#guard maxDistrictSurveyPaymentCents { validCase with surveyCostCents := 1001 } == 500
#guard maxDistrictSurveyPaymentCents { validCase with surveyCostCents := 1 } == 0
#guard maxDistrictSurveyPaymentCents { validCase with surveyCostCents := 0 } == 0
#guard maxDistrictSurveyPaymentCents { validCase with surveyCostCents := 1002 } == 501
#guard maxDistrictSurveyPaymentCents { surveyCostCents := 1000 } == 0
#guard mustInstall { validCase with surveyFindsWarranted := true } == true
#guard mustInstall validCase == false
#guard mustInstall { surveyFindsWarranted := true } == false
#guard mustInstall { requestedByGoverningBoard := true, surveyFindsWarranted := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- valid request deadline (P01 P02): within 90 days
#guard (surveyDeadlineDays {requestedByGoverningBoard := true, toAppropriateAgency := true} == 90)

-- not by governing board (P01 P02): not a valid request
#guard (surveyDeadlineDays {requestedByGoverningBoard := false, toAppropriateAgency := true} == 0)

-- not to appropriate agency (P01 P02): not a valid request
#guard (surveyDeadlineDays {requestedByGoverningBoard := true, toAppropriateAgency := false} == 0)

-- cost 1000 cents (P03): 50 percent of 1000
#guard (maxDistrictSurveyPaymentCents {requestedByGoverningBoard := true, toAppropriateAgency := true, surveyCostCents := 1000} == 500)

-- cost 1001 cents (P03): 500.5 rounded down; 501 would exceed 50 percent
#guard (maxDistrictSurveyPaymentCents {requestedByGoverningBoard := true, toAppropriateAgency := true, surveyCostCents := 1001} == 500)

-- cost 999 cents (P03): 499.5 rounded down
#guard (maxDistrictSurveyPaymentCents {requestedByGoverningBoard := true, toAppropriateAgency := true, surveyCostCents := 999} == 499)

-- cost 1 cent (P03): 0.5 rounded down
#guard (maxDistrictSurveyPaymentCents {requestedByGoverningBoard := true, toAppropriateAgency := true, surveyCostCents := 1} == 0)

-- cost 2 cents (P03): half of 2
#guard (maxDistrictSurveyPaymentCents {requestedByGoverningBoard := true, toAppropriateAgency := true, surveyCostCents := 2} == 1)

-- cost 0 (P03): no cost
#guard (maxDistrictSurveyPaymentCents {requestedByGoverningBoard := true, toAppropriateAgency := true, surveyCostCents := 0} == 0)

-- cost 12345 cents (P03): 6172.5 rounded down
#guard (maxDistrictSurveyPaymentCents {requestedByGoverningBoard := true, toAppropriateAgency := true, surveyCostCents := 12345} == 6172)

-- invalid request payment (P01 P03): not a valid request
#guard (maxDistrictSurveyPaymentCents {requestedByGoverningBoard := false, toAppropriateAgency := true, surveyCostCents := 1000} == 0)

-- install when warranted (P04): shall be installed if warranted
#guard (mustInstall {requestedByGoverningBoard := true, toAppropriateAgency := true, surveyFindsWarranted := true} == true)

-- not warranted (P04): not warranted
#guard (mustInstall {requestedByGoverningBoard := true, toAppropriateAgency := true, surveyFindsWarranted := false} == false)

-- warranted but not board request (P01 P04): not a valid request
#guard (mustInstall {requestedByGoverningBoard := false, toAppropriateAgency := true, surveyFindsWarranted := true} == false)

-- warranted but wrong agency (P01 P04): not a valid request
#guard (mustInstall {requestedByGoverningBoard := true, toAppropriateAgency := false, surveyFindsWarranted := true} == false)

end CaliforniaLaw.VEH.S21373
