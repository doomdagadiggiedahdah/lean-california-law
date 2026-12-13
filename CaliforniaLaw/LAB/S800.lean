/-!
# Labor Code § 800

Status: **passed**

## The law

Stats. 1959, Ch. 717. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Every person operating a sawmill, shakemill, shinglemill, logging camp, planing mill, veneer mill, plywood plant or any other type of plant or mill which processes or manufactures any lumber, lumber products or allied wood products, in this State shall allow his employees a period of not less than one-half hour for the midday meal, between the third and fifth hours of each day’s shift after the start thereof.
-/

/-!
## Choices made where the text is open

- The section has no minimum shift length, so any employee of a covered plant gets 30 minutes; the timing window (between the third and fifth hours after the start of the shift) is not modelled.
- It is unclear whether the whole meal period must fall between the third and fifth hours, or only start there.
- "Any other type of plant or mill which processes or manufactures any lumber, lumber products or allied wood products" is taken as the header's single boolean; where it ends is for a person to decide.
- The text says nothing about whether the meal period must be paid or whether the employee is relieved of duty.
-/

/-!
## Points a checker marked as unclear or missing

- The requirement that the meal fall between the 3rd and 5th hours of the shift is not modeled. The code gives only the minimum length, and its docstring says so. A meal at hour 1 or hour 6 cannot be flagged.
-/

namespace CaliforniaLaw.LAB.S800

/-- Facts about a workplace and an employee's shift. -/
structure Case where
  /-- The employer operates a sawmill, shakemill, shinglemill, logging camp, planing mill, veneer mill, plywood plant or any other plant or mill that processes or manufactures lumber, lumber products or allied wood products (P01). -/
  operatesCoveredWoodPlant : Bool := false
  /-- The operation is in California (P01). -/
  inCalifornia : Bool := true
  /-- The worker is an employee of the operator (P01). -/
  isEmployee : Bool := true
  deriving DecidableEq, Repr

/-- The minimum length in minutes of the midday meal period the employer must allow (30, or 0 if not covered). The meal period must fall between the third and fifth hours after the shift start; this function does NOT cover timing or pay. -/
/- P01: "Every person operating a sawmill, shakemill, shinglemill, logging camp, planing mill, veneer mill, plywood plant or any other type of plant or mill which processes or manufactures any lumber, lumber products or allied wood products, in this State shall allow his employees a period of not less than one-half hour for the midday meal" -/
def minMealMinutes (c : Case) : Nat :=
  if c.operatesCoveredWoodPlant && c.inCalifornia && c.isEmployee then 30 else 0

#guard minMealMinutes { operatesCoveredWoodPlant := true } == 30
#guard minMealMinutes {} == 0
#guard minMealMinutes { operatesCoveredWoodPlant := true, inCalifornia := false } == 0
#guard minMealMinutes { operatesCoveredWoodPlant := true, isEmployee := false } == 0
#guard minMealMinutes { operatesCoveredWoodPlant := false, inCalifornia := true, isEmployee := true } == 0
#guard minMealMinutes { operatesCoveredWoodPlant := true, inCalifornia := true, isEmployee := true } == 30
#guard minMealMinutes { operatesCoveredWoodPlant := true, inCalifornia := false, isEmployee := false } == 0
#guard minMealMinutes { operatesCoveredWoodPlant := false, inCalifornia := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- covered CA employee (P01): not less than one-half hour
#guard (minMealMinutes {operatesCoveredWoodPlant := true, inCalifornia := true, isEmployee := true} == 30)

-- covered with defaults (P01): defaults are CA and employee
#guard (minMealMinutes {operatesCoveredWoodPlant := true} == 30)

-- not over 30 (P01): minimum is exactly half hour, not 31
#guard (decide (minMealMinutes {operatesCoveredWoodPlant := true} = 30))

-- not under 30 (P01): not less than half hour
#guard (minMealMinutes {operatesCoveredWoodPlant := true} != 29)

-- not covered plant (P01): not a covered operation
#guard (minMealMinutes {operatesCoveredWoodPlant := false} == 0)

-- outside California (P01): in this State only
#guard (minMealMinutes {operatesCoveredWoodPlant := true, inCalifornia := false} == 0)

-- not an employee (P01): applies to his employees
#guard (minMealMinutes {operatesCoveredWoodPlant := true, isEmployee := false} == 0)

-- not covered and not CA (P01): neither
#guard (minMealMinutes {operatesCoveredWoodPlant := false, inCalifornia := false} == 0)

-- not covered and not employee (P01): neither
#guard (minMealMinutes {operatesCoveredWoodPlant := false, isEmployee := false} == 0)

-- CA but not employee (P01): neither condition met
#guard (minMealMinutes {operatesCoveredWoodPlant := true, inCalifornia := false, isEmployee := false} == 0)

-- nothing (P01): not covered
#guard (minMealMinutes {operatesCoveredWoodPlant := false, inCalifornia := false, isEmployee := false} == 0)

-- not covered but CA employee (P01): operation not listed
#guard (minMealMinutes {operatesCoveredWoodPlant := false, inCalifornia := true, isEmployee := true} == 0)

end CaliforniaLaw.LAB.S800
