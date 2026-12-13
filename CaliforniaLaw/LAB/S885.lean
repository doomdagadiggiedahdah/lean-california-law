/-!
# Labor Code § 885

Status: **passed**

## The law

Added November 6, 2018, by initiative Proposition 11, Sec. 1. Effective December 19, 2018.. In force from 2018-12-19.

**P01** Meal and Rest Periods.
(a) All emergency ambulance employees are hereby entitled to meal and rest periods as prescribed elsewhere by the Industrial Welfare Commission.

**P02** (b) Emergency ambulance employees shall be compensated at their regular hourly rate of pay during meal and rest periods.
-/

/-!
## Choices made where the text is open

- Rounding of pay to whole cents (rounded down per the header) is not stated in the law.
- "Regular hourly rate of pay" is taken as an input; the section does not define it (e.g. whether it includes overtime or bonuses).
-/

/-!
## Points a checker marked as unclear or missing

- rounding down to the whole cent can underpay by under one cent (e.g. 1 cent/hour for 59 minutes -> 0); the section does not address sub-cent amounts.
- P02 compensates the periods actually taken ('during meal and rest periods'); the fields record minutes the employee was 'entitled to' under IWC rules. The length of periods (P01) is set outside this section.
-/

namespace CaliforniaLaw.LAB.S885

/-- One emergency ambulance employee's meal and rest periods. -/
structure Case where
  /-- True if the person is an emergency ambulance employee (P01, P02). -/
  isEmergencyAmbulanceEmployee : Bool := true
  /-- Regular hourly rate of pay, in cents per hour (P02). -/
  regularHourlyRateCents : Nat := 0
  /-- Total minutes of meal periods the employee was entitled to under the Industrial Welfare Commission rules (P01). -/
  mealMinutes : Nat := 0
  /-- Total minutes of rest periods the employee was entitled to under the Industrial Welfare Commission rules (P01). -/
  restMinutes : Nat := 0
  deriving DecidableEq, Repr

/-- Pay, in cents, owed for the meal and rest periods at the regular hourly rate: rate times (meal + rest minutes) divided by 60, rounded down. Zero if not an emergency ambulance employee. Does NOT say how long the periods must be (set by the Industrial Welfare Commission). -/
-- P01: "All emergency ambulance employees are hereby entitled to meal and rest periods as prescribed elsewhere by the Industrial Welfare Commission."
-- P02: "Emergency ambulance employees shall be compensated at their regular hourly rate of pay during meal and rest periods."
-- Rounding down is as stated in the header.
def payForPeriodsCents (c : Case) : Nat :=
  if c.isEmergencyAmbulanceEmployee then
    c.regularHourlyRateCents * (c.mealMinutes + c.restMinutes) / 60
  else 0

#guard payForPeriodsCents { regularHourlyRateCents := 3000, mealMinutes := 60 } == 3000
#guard payForPeriodsCents { regularHourlyRateCents := 3000, mealMinutes := 59 } == 2950
#guard payForPeriodsCents { regularHourlyRateCents := 3000, mealMinutes := 30, restMinutes := 20 } == 2500
#guard payForPeriodsCents { regularHourlyRateCents := 3000 } == 0
#guard payForPeriodsCents { regularHourlyRateCents := 1, mealMinutes := 59 } == 0
#guard payForPeriodsCents { regularHourlyRateCents := 1, mealMinutes := 60 } == 1
#guard payForPeriodsCents { regularHourlyRateCents := 1650, restMinutes := 7 } == 192
#guard payForPeriodsCents { isEmergencyAmbulanceEmployee := false, regularHourlyRateCents := 3000, mealMinutes := 60 } == 0
#guard payForPeriodsCents { regularHourlyRateCents := 0, mealMinutes := 60 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- $20/h, 30 meal + 20 rest (P02): 2000*50/60 = 1666.67, rounded down
#guard (payForPeriodsCents { regularHourlyRateCents := 2000, mealMinutes := 30, restMinutes := 20 } == 1666)

-- $30/h, one hour total (P02): full hour at regular rate
#guard (payForPeriodsCents { regularHourlyRateCents := 3000, mealMinutes := 30, restMinutes := 30 } == 3000)

-- $18/h, meal only 30 (P02): 1800*30/60 = 900
#guard (payForPeriodsCents { regularHourlyRateCents := 1800, mealMinutes := 30 } == 900)

-- $25/h, rest only 10 (P02): 25000/60 = 416.67, rounded down
#guard (payForPeriodsCents { regularHourlyRateCents := 2500, restMinutes := 10 } == 416)

-- zero rate (P02): 0 * 50 / 60 = 0
#guard (payForPeriodsCents { mealMinutes := 30, restMinutes := 20 } == 0)

-- no period minutes (P02): nothing to pay
#guard (payForPeriodsCents { regularHourlyRateCents := 2500 } == 0)

-- 1 cent/h, 59 minutes (P02): 59/60 rounds down to 0
#guard (payForPeriodsCents { regularHourlyRateCents := 1, mealMinutes := 59 } == 0)

-- 1 cent/h, 60 minutes (P02): exactly one hour
#guard (payForPeriodsCents { regularHourlyRateCents := 1, mealMinutes := 30, restMinutes := 30 } == 1)

-- 1 cent/h, 61 minutes (P02): 61/60 rounds down to 1
#guard (payForPeriodsCents { regularHourlyRateCents := 1, mealMinutes := 61 } == 1)

-- not ambulance employee (P01 P02): section covers only emergency ambulance employees
#guard (payForPeriodsCents { isEmergencyAmbulanceEmployee := false, regularHourlyRateCents := 2000, mealMinutes := 30, restMinutes := 20 } == 0)

-- $45.50/h, 120 minutes (P02): 4550*120/60 = 9100
#guard (payForPeriodsCents { regularHourlyRateCents := 4550, mealMinutes := 60, restMinutes := 60 } == 9100)

-- $17.33/h, 45 minutes (P02): 1733*45 = 77985; /60 = 1299.75, down to 1299
#guard (payForPeriodsCents { regularHourlyRateCents := 1733, mealMinutes := 30, restMinutes := 15 } == 1299)

end CaliforniaLaw.LAB.S885
