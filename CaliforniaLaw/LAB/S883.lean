/-!
# Labor Code § 883

Status: **passed**

## The law

Added November 6, 2018, by initiative Proposition 11, Sec. 1. Effective December 19, 2018.. In force from 2018-12-19.

**P01** Training.
(a) In addition to other minimum employment qualifications and certifications, every emergency ambulance employee shall annually receive employer-paid training in each of the following areas:

**P02** (1) Responding to active shooter and mass casualty incidents.

**P03** (2) Responding to natural disasters.

**P04** (3) Preventing violence against emergency ambulance employees and patients.

**P05** (b) The training required by subdivision (a) shall be provided free of charge to emergency ambulance employees.

**P06** Emergency ambulance
employees shall be compensated at their regular hourly rate of pay while participating in training required by subdivision (a).

**P07** (c) The training required to be provided pursuant to this section shall be generally comparable in content, scope, and quality to courses offered by the Federal Emergency Management Agency’s Emergency Management Institute or National Training and Education Division, or both.
-/

/-!
## Choices made where the text is open

- "Regular hourly rate of pay" is not defined in the section (for example whether it includes shift differentials); the header's single rate is used.
- "Annually" is not defined (calendar year, anniversary year, or for employees hired part way through a year); no such fact in the header, so every emergency ambulance employee gets all three areas.
- The rounding down of pay to whole cents follows the header; the section does not state a rounding rule.
- Whether training time is also "hours worked" for overtime is not stated; only the straight regular-rate pay is computed.
- No fact for the employer-paid or free-of-charge requirement exists in the header (P05 is stated as zero employee cost); nothing is computed for it.
-/

/-!
## Points a checker marked as unclear or missing

- requiredTrainingPayCents rounds rate*minutes/60 down to the cent (2001 cents/h for 1 minute gives 33, while the exact value is 33.35). P06 does not address rounding below one cent.
- the content/scope/quality comparability to FEMA EMI/NTED courses (P07) and the employee-cost-free requirement (P05) have no facts and are not modeled.
-/

namespace CaliforniaLaw.LAB.S883

/-- Facts about one employee and the annual training required by Labor Code 883. -/
structure Case where
  /-- The person is an emergency ambulance employee (P01). -/
  isEmergencyAmbulanceEmployee : Bool := false
  /-- The employee's regular hourly rate of pay, in cents per hour (P06). -/
  regularHourlyRateCents : Nat := 0
  /-- Minutes the employee spent in training required by subdivision (a) this year (P01-P06). -/
  requiredTrainingMinutes : Nat := 0
  deriving DecidableEq, Repr

/-- Number of distinct training areas (active shooter/mass casualty, natural disasters,
violence prevention) the employer must provide annually to this employee (P01-P04).
0 if not an emergency ambulance employee. Does NOT cover content or quality (P07). -/
/- "every emergency ambulance employee shall annually receive employer-paid training in each of the
following areas: (1) Responding to active shooter and mass casualty incidents. (2) Responding to
natural disasters. (3) Preventing violence against emergency ambulance employees and patients."
"each of" means all three areas. -/
def requiredTrainingAreas (c : Case) : Nat :=
  if c.isEmergencyAmbulanceEmployee then 3 else 0

/-- Pay in cents the employee must receive for the required training time, at the regular
hourly rate (P06): rate * minutes / 60, rounded down. 0 if not an emergency ambulance employee.
Does NOT include any fee the employee may pay: training must be free (P05), so employee cost is 0. -/
/- "Emergency ambulance employees shall be compensated at their regular hourly rate of pay while
participating in training required by subdivision (a)." -/
def requiredTrainingPayCents (c : Case) : Nat :=
  if c.isEmergencyAmbulanceEmployee
  then c.regularHourlyRateCents * c.requiredTrainingMinutes / 60
  else 0

#guard requiredTrainingAreas { isEmergencyAmbulanceEmployee := true } = 3
#guard requiredTrainingAreas {} = 0
#guard requiredTrainingPayCents { isEmergencyAmbulanceEmployee := true, regularHourlyRateCents := 2000, requiredTrainingMinutes := 60 } = 2000
#guard requiredTrainingPayCents { isEmergencyAmbulanceEmployee := true, regularHourlyRateCents := 2000, requiredTrainingMinutes := 30 } = 1000
#guard requiredTrainingPayCents { isEmergencyAmbulanceEmployee := true, regularHourlyRateCents := 2000, requiredTrainingMinutes := 0 } = 0
#guard requiredTrainingPayCents { isEmergencyAmbulanceEmployee := true, regularHourlyRateCents := 2000, requiredTrainingMinutes := 59 } = 1966
#guard requiredTrainingPayCents { isEmergencyAmbulanceEmployee := true, regularHourlyRateCents := 2001, requiredTrainingMinutes := 1 } = 33
#guard requiredTrainingPayCents { isEmergencyAmbulanceEmployee := true, regularHourlyRateCents := 0, requiredTrainingMinutes := 120 } = 0
#guard requiredTrainingPayCents { regularHourlyRateCents := 2000, requiredTrainingMinutes := 60 } = 0
#guard requiredTrainingPayCents { isEmergencyAmbulanceEmployee := true, regularHourlyRateCents := 2000, requiredTrainingMinutes := 61 } = 2033

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employee gets three areas (P01 P02 P03 P04): active shooter/mass casualty, natural disasters, violence prevention
#guard (requiredTrainingAreas ({isEmergencyAmbulanceEmployee := true} : Case) == 3)

-- non-employee gets none (P01): only emergency ambulance employees
#guard (requiredTrainingAreas ({isEmergencyAmbulanceEmployee := false} : Case) == 0)

-- areas independent of pay (P01): three areas regardless
#guard (requiredTrainingAreas ({isEmergencyAmbulanceEmployee := true, regularHourlyRateCents := 5000, requiredTrainingMinutes := 600} : Case) == 3)

-- 60 minutes at $30 (P06): 3000*60/60 = 3000
#guard (requiredTrainingPayCents ({isEmergencyAmbulanceEmployee := true, regularHourlyRateCents := 3000, requiredTrainingMinutes := 60} : Case) == 3000)

-- 59 minutes at $30 (P06): 177000/60 = 2950
#guard (requiredTrainingPayCents ({isEmergencyAmbulanceEmployee := true, regularHourlyRateCents := 3000, requiredTrainingMinutes := 59} : Case) == 2950)

-- 61 minutes at $30 (P06): 183000/60 = 3050
#guard (requiredTrainingPayCents ({isEmergencyAmbulanceEmployee := true, regularHourlyRateCents := 3000, requiredTrainingMinutes := 61} : Case) == 3050)

-- rounding down half cent (P06): 60030/60 = 1000.5 rounds down
#guard (requiredTrainingPayCents ({isEmergencyAmbulanceEmployee := true, regularHourlyRateCents := 2001, requiredTrainingMinutes := 30} : Case) == 1000)

-- one minute (P06): 2500/60 = 41.67 rounds down
#guard (requiredTrainingPayCents ({isEmergencyAmbulanceEmployee := true, regularHourlyRateCents := 2500, requiredTrainingMinutes := 1} : Case) == 41)

-- eight hours (P06): 1999*8 = 15992
#guard (requiredTrainingPayCents ({isEmergencyAmbulanceEmployee := true, regularHourlyRateCents := 1999, requiredTrainingMinutes := 480} : Case) == 15992)

-- zero minutes (P06): no training time
#guard (requiredTrainingPayCents ({isEmergencyAmbulanceEmployee := true, regularHourlyRateCents := 3000, requiredTrainingMinutes := 0} : Case) == 0)

-- non-employee pay (P06): only emergency ambulance employees
#guard (requiredTrainingPayCents ({isEmergencyAmbulanceEmployee := false, regularHourlyRateCents := 3000, requiredTrainingMinutes := 60} : Case) == 0)

-- two hours at $25.50 (P06): 2550*2 = 5100
#guard (requiredTrainingPayCents ({isEmergencyAmbulanceEmployee := true, regularHourlyRateCents := 2550, requiredTrainingMinutes := 120} : Case) == 5100)

end CaliforniaLaw.LAB.S883
