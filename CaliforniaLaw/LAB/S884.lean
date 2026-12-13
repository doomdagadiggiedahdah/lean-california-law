/-!
# Labor Code § 884

Status: **passed**

## The law

Added November 6, 2018, by initiative Proposition 11, Sec. 1. Effective December 19, 2018.. In force from 2018-12-19.

**P01** Mental Health.
(a) Every emergency ambulance employee shall receive employer-paid mental health and wellness education within 30 days of being hired and shall receive employer-paid mental health and wellness education each calendar year thereafter.

**P02** Mental health and wellness education shall inform emergency ambulance employees of available mental health treatments and support services and provide general information regarding common mental health illnesses.

**P03** (b) Every emergency ambulance employee shall be entitled to employer-paid mental health services through an employee assistance program (EAP).

**P04** The EAP coverage shall provide up to 10 mental health treatments per issue, per calendar year.

**P05** (c) Every emergency ambulance employee that qualifies for or is eligible to receive employer-provided health insurance shall have access to health insurance plans that offer long-term mental health treatment services.

**P06** (d) For purposes of this section, “issue” means episodes of mental health conditions such as stress, depression, grief, loss, relationship struggles, substance abuse, parenting challenges, and other mental health conditions as described within the EAP.
-/

/-!
## Choices made where the text is open

- Does "10 treatments per issue" count each distinct issue separately (modelled as 10 times the number of distinct issues), and who decides what is one issue under the EAP description (P06)?
- Is "within 30 days of being hired" met on day 30 itself? Modelled as yes (due only after day 30).
- The yearly education (each calendar year thereafter) is not modelled because the header has no field for it.
-/

/-!
## Points a checker marked as unclear or missing

- the yearly education 'each calendar year thereafter' (P01) and its content (P02) are not modelled.
- what counts as a distinct 'issue' depends on how conditions are 'described within the EAP' (P06); the count is a raw input.
-/

namespace CaliforniaLaw.LAB.S884

/-- Facts about one employee (Labor Code 884). -/
structure Case where
  /-- The person is an emergency ambulance employee (P01). -/
  isEmergencyAmbulanceEmployee : Bool := false
  /-- Days since the employee was hired (P01). -/
  daysSinceHired : Nat := 0
  /-- Number of distinct mental health issues (episodes of conditions as in P06) the employee has
  sought EAP treatment for in the calendar year (P04, P06). -/
  distinctIssuesInYear : Nat := 0
  /-- The employee qualifies for or is eligible to receive employer-provided health insurance (P05). -/
  eligibleForEmployerHealthInsurance : Bool := false
  deriving DecidableEq, Repr

/-- Maximum number of employer-paid EAP mental health treatments the employee is entitled to in the
calendar year: 10 per issue, per calendar year (P03-P04). 0 if not an emergency ambulance employee. -/
-- P03: "Every emergency ambulance employee shall be entitled to employer-paid mental health services through an employee assistance program (EAP)."
-- P04: "The EAP coverage shall provide up to 10 mental health treatments per issue, per calendar year."
def eapTreatmentsEntitled (c : Case) : Nat :=
  if c.isEmergencyAmbulanceEmployee then 10 * c.distinctIssuesInYear else 0

/-- Whether the employee must already have received initial employer-paid mental health and wellness
education (1 = yes, 0 = no): the employee is covered and more than 30 days have passed since hire (P01).
Does NOT cover the later yearly education. -/
-- P01: "Every emergency ambulance employee shall receive employer-paid mental health and wellness education within 30 days of being hired"
-- Reading: day 30 is still "within 30 days"; due only once more than 30 days have passed.
def initialEducationDue (c : Case) : Nat :=
  if c.isEmergencyAmbulanceEmployee = true ∧ 30 < c.daysSinceHired then 1 else 0

/-- Whether the employee must have access to health insurance plans offering long-term mental health
treatment services (1 = yes, 0 = no) (P05). -/
-- P05: "Every emergency ambulance employee that qualifies for or is eligible to receive employer-provided health insurance shall have access to health insurance plans that offer long-term mental health treatment services."
def longTermMentalHealthPlanAccessRequired (c : Case) : Nat :=
  if c.isEmergencyAmbulanceEmployee = true ∧ c.eligibleForEmployerHealthInsurance = true then 1 else 0

#guard eapTreatmentsEntitled { isEmergencyAmbulanceEmployee := true, distinctIssuesInYear := 1 } == 10
#guard eapTreatmentsEntitled { isEmergencyAmbulanceEmployee := true, distinctIssuesInYear := 3 } == 30
#guard eapTreatmentsEntitled { isEmergencyAmbulanceEmployee := true, distinctIssuesInYear := 0 } == 0
#guard eapTreatmentsEntitled { isEmergencyAmbulanceEmployee := false, distinctIssuesInYear := 3 } == 0
#guard initialEducationDue { isEmergencyAmbulanceEmployee := true, daysSinceHired := 30 } == 0
#guard initialEducationDue { isEmergencyAmbulanceEmployee := true, daysSinceHired := 31 } == 1
#guard initialEducationDue { isEmergencyAmbulanceEmployee := true, daysSinceHired := 29 } == 0
#guard initialEducationDue { isEmergencyAmbulanceEmployee := false, daysSinceHired := 100 } == 0
#guard longTermMentalHealthPlanAccessRequired { isEmergencyAmbulanceEmployee := true, eligibleForEmployerHealthInsurance := true } == 1
#guard longTermMentalHealthPlanAccessRequired { isEmergencyAmbulanceEmployee := true, eligibleForEmployerHealthInsurance := false } == 0
#guard longTermMentalHealthPlanAccessRequired { isEmergencyAmbulanceEmployee := false, eligibleForEmployerHealthInsurance := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one issue (P03 P04): up to 10 per issue
#guard (eapTreatmentsEntitled ({isEmergencyAmbulanceEmployee := true, distinctIssuesInYear := 1} : Case) == 10)

-- two issues (P04 P06): 10 per issue
#guard (eapTreatmentsEntitled ({isEmergencyAmbulanceEmployee := true, distinctIssuesInYear := 2} : Case) == 20)

-- three issues (P04 P06): 10 per issue
#guard (eapTreatmentsEntitled ({isEmergencyAmbulanceEmployee := true, distinctIssuesInYear := 3} : Case) == 30)

-- zero issues (P04): no issues, no per-issue treatments
#guard (eapTreatmentsEntitled ({isEmergencyAmbulanceEmployee := true, distinctIssuesInYear := 0} : Case) == 0)

-- not employee (P03): only emergency ambulance employees
#guard (eapTreatmentsEntitled ({isEmergencyAmbulanceEmployee := false, distinctIssuesInYear := 2} : Case) == 0)

-- day 30 (P01): within 30 days not yet passed
#guard (initialEducationDue ({isEmergencyAmbulanceEmployee := true, daysSinceHired := 30} : Case) == 0)

-- day 31 (P01): more than 30 days since hire
#guard (initialEducationDue ({isEmergencyAmbulanceEmployee := true, daysSinceHired := 31} : Case) == 1)

-- day 29 (P01): still within 30 days
#guard (initialEducationDue ({isEmergencyAmbulanceEmployee := true, daysSinceHired := 29} : Case) == 0)

-- day 0 (P01): just hired
#guard (initialEducationDue ({isEmergencyAmbulanceEmployee := true, daysSinceHired := 0} : Case) == 0)

-- day 400 (P01): well past 30 days
#guard (initialEducationDue ({isEmergencyAmbulanceEmployee := true, daysSinceHired := 400} : Case) == 1)

-- not employee day 31 (P01): only emergency ambulance employees
#guard (initialEducationDue ({isEmergencyAmbulanceEmployee := false, daysSinceHired := 31} : Case) == 0)

-- eligible employee (P05): eligible employee must have access
#guard (longTermMentalHealthPlanAccessRequired ({isEmergencyAmbulanceEmployee := true, eligibleForEmployerHealthInsurance := true} : Case) == 1)

-- ineligible employee (P05): only those eligible for employer insurance
#guard (longTermMentalHealthPlanAccessRequired ({isEmergencyAmbulanceEmployee := true, eligibleForEmployerHealthInsurance := false} : Case) == 0)

-- eligible non-employee (P05): only emergency ambulance employees
#guard (longTermMentalHealthPlanAccessRequired ({isEmergencyAmbulanceEmployee := false, eligibleForEmployerHealthInsurance := true} : Case) == 0)

end CaliforniaLaw.LAB.S884
