/-!
# Labor Code § 887

Status: **passed**

## The law

Added November 6, 2018, by initiative Proposition 11, Sec. 1. Effective December 19, 2018.. In force from 2018-12-19.

**P01** Communication to Protect Public Health and Safety.

**P02** Notwithstanding any provision of law to the contrary:

**P03** (a) In order to maximize protection of public health and safety, emergency ambulance employees shall remain reachable by a portable communications device throughout the entirety of each work shift.

**P04** (b) If an emergency ambulance employee is contacted during a meal or rest period, that particular meal or rest period shall not be counted towards the meal and rest periods the employee is entitled to during his or her work shift.

**P05** (c) If an emergency ambulance employee is not contacted during a meal
or rest period, that particular meal or rest period shall be counted towards the meal and rest periods the employee is entitled to during his or her work shift.
-/

/-!
## Choices made where the text is open

- If the person is not an emergency ambulance employee, I return 0 counted periods; the section is silent on that case.
- The "notwithstanding any provision of law to the contrary" opening is not modelled, so I don't know which other laws it overrides.
-/

/-!
## Points a checker marked as unclear or missing

- for a non-employee, countedPeriods returns 0 rather than 'no rule'. The section is silent there, so this is a modelling convention.
-/

namespace CaliforniaLaw.LAB.S887

/-- One meal or rest period during a shift (P04, P05). -/
structure Period where
  /-- The employee was contacted during this period (received a message or directive over a portable device requiring a response; a bare duty to remain reachable is not contact). "Contacted" is defined in another section; one yes/no field. (P04, P05) -/
  contacted : Bool := false
  deriving DecidableEq, Repr

/-- Facts about one employee's work shift (P03-P05). -/
structure Case where
  /-- The person is an emergency ambulance employee (defined in another section; one yes/no field). (P03) -/
  isEmergencyAmbulanceEmployee : Bool := false
  /-- The meal and rest periods actually taken in the shift, one entry each. (P04, P05) -/
  periods : List Period := []
  deriving DecidableEq, Repr

/-- Number of the shift's meal and rest periods that count towards the employee's entitlement. Zero if the person is not an emergency ambulance employee (this section then gives no rule). Does not say how many periods the employee is entitled to. -/
-- (b) "If an emergency ambulance employee is contacted during a meal or rest period, that particular meal or rest period shall not be counted towards the meal and rest periods the employee is entitled to"
-- (c) "If an emergency ambulance employee is not contacted during a meal or rest period, that particular meal or rest period shall be counted"
def countedPeriods (c : Case) : Nat :=
  if c.isEmergencyAmbulanceEmployee then
    (c.periods.filter (fun p => !p.contacted)).length
  else 0

/-- Whether the employee must remain reachable by portable communications device throughout the whole shift (1 = yes, 0 = no). Does not cover pay or penalties. -/
-- (a) "emergency ambulance employees shall remain reachable by a portable communications device throughout the entirety of each work shift."
def mustRemainReachable (c : Case) : Nat :=
  if c.isEmergencyAmbulanceEmployee then 1 else 0

#guard mustRemainReachable { isEmergencyAmbulanceEmployee := true } == 1
#guard mustRemainReachable { isEmergencyAmbulanceEmployee := false } == 0
#guard countedPeriods { isEmergencyAmbulanceEmployee := true } == 0
#guard countedPeriods { isEmergencyAmbulanceEmployee := true, periods := [{}] } == 1
#guard countedPeriods { isEmergencyAmbulanceEmployee := true, periods := [{ contacted := true }] } == 0
#guard countedPeriods { isEmergencyAmbulanceEmployee := true, periods := [{ contacted := true }, {}, {}] } == 2
#guard countedPeriods { isEmergencyAmbulanceEmployee := true, periods := [{ contacted := true }, { contacted := true }] } == 0
#guard countedPeriods { isEmergencyAmbulanceEmployee := false, periods := [{}, {}] } == 0
#guard countedPeriods { isEmergencyAmbulanceEmployee := true, periods := [{}, {}, {}] } == 3

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not an emergency ambulance employee: no counted periods (P03 P05): section only governs emergency ambulance employees; header says zero otherwise
#guard (countedPeriods {isEmergencyAmbulanceEmployee := false, periods := [{contacted := false}]} == 0)

-- non-employee with contacted periods (P04): no rule for non-employees
#guard (countedPeriods {isEmergencyAmbulanceEmployee := false, periods := [{contacted := true}, {contacted := false}]} == 0)

-- employee with no periods (P04 P05): nothing to count
#guard (countedPeriods {isEmergencyAmbulanceEmployee := true, periods := []} == 0)

-- one uncontacted period counts (P05): not contacted, so it is counted
#guard (countedPeriods {isEmergencyAmbulanceEmployee := true, periods := [{contacted := false}]} == 1)

-- one contacted period does not count (P04): contacted, so not counted
#guard (countedPeriods {isEmergencyAmbulanceEmployee := true, periods := [{contacted := true}]} == 0)

-- mixed three periods (P04 P05): two uncontacted counted, one contacted not
#guard (countedPeriods {isEmergencyAmbulanceEmployee := true, periods := [{contacted := false}, {contacted := true}, {contacted := false}]} == 2)

-- all contacted (P04): none count
#guard (countedPeriods {isEmergencyAmbulanceEmployee := true, periods := [{contacted := true}, {contacted := true}]} == 0)

-- three uncontacted (P05): each counted
#guard (countedPeriods {isEmergencyAmbulanceEmployee := true, periods := [{contacted := false}, {contacted := false}, {contacted := false}]} == 3)

-- contacted then uncontacted (P04 P05): only the second counts
#guard (countedPeriods {isEmergencyAmbulanceEmployee := true, periods := [{contacted := true}, {contacted := false}]} == 1)

-- employee must remain reachable (P03): shall remain reachable throughout each shift
#guard (mustRemainReachable {isEmergencyAmbulanceEmployee := true} == 1)

-- non-employee not required to remain reachable (P03): duty is on emergency ambulance employees only
#guard (mustRemainReachable {isEmergencyAmbulanceEmployee := false} == 0)

-- reachable duty regardless of contacts (P03 P04): duty covers entire shift whatever happens in periods
#guard (mustRemainReachable {isEmergencyAmbulanceEmployee := true, periods := [{contacted := true}, {contacted := false}]} == 1)

-- non-employee with periods still not required (P03): not an emergency ambulance employee
#guard (mustRemainReachable {isEmergencyAmbulanceEmployee := false, periods := [{contacted := true}]} == 0)

end CaliforniaLaw.LAB.S887
