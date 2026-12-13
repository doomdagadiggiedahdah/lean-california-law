/-!
# Vehicle Code § 21455.7

Status: **passed**

## The law

Stats. 2025, Ch. 782, Sec. 5 (SB 720, 2025-26 session). In force from 2026-01-01.

**P01** (a) At an intersection at which there is an automated traffic enforcement system in operation pursuant to Section 21455.5 or 21455.9, the minimum yellow light change interval shall be established in accordance with the California Manual on Uniform Traffic Control Devices.

**P02** (b) For purposes of subdivision (a), the minimum yellow light change intervals relating to designated approach speeds provided in the California Manual on Uniform Traffic Control Devices are mandatory minimum yellow light intervals.

**P03** (c) A yellow light change interval may exceed the minimum interval established pursuant to subdivision
(a).
-/

/-!
## Choices made where the text is open

- The manual's minimum for each approach speed is given as an input field. The section does not give the values. A person must supply them from the California Manual on Uniform Traffic Control Devices.
- P01 says the interval is "established in accordance with" the manual. P02 says its minimums are mandatory. I read "in accordance" as meaning at least the manual's minimum.
- The result is true for intersections without automated enforcement, as the header says. This section says nothing about them.
-/

/-!
## Points a checker marked as unclear or missing

- intersections without automated enforcement under 21455.5/21455.9 are reported as complying (true), which really means 'not governed by this section'. That is a fair convention.
- the MUTCD minimum is supplied as input. The model does not check that it is the correct value for the designated approach speed.
-/

namespace CaliforniaLaw.VEH.S21455_7

/-- One intersection and its yellow light timing. -/
structure Case where
  /-- True if an automated traffic enforcement system is in operation at the intersection under Vehicle Code 21455.5 or 21455.9 (P01). -/
  hasAutomatedEnforcement : Bool := false
  /-- The mandatory minimum yellow change interval, in tenths of a second, that the California Manual on Uniform Traffic Control Devices gives for this intersection's designated approach speed (P01, P02). -/
  manualMinimumYellowTenths : Nat := 0
  /-- The yellow light change interval actually set, in tenths of a second (P01, P03). -/
  actualYellowTenths : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the actual yellow interval satisfies this section (true if it is at least the manual's mandatory minimum; a longer interval is allowed, P03). Intersections without automated enforcement are not covered by this section; the answer is true for them. -/
/- P01: "At an intersection at which there is an automated traffic enforcement system in operation
   ..., the minimum yellow light change interval shall be established in accordance with the
   California Manual on Uniform Traffic Control Devices."
   P02: "... the minimum yellow light change intervals relating to designated approach speeds
   provided in the ... Manual ... are mandatory minimum yellow light intervals."
   P03: "A yellow light change interval may exceed the minimum interval established pursuant to
   subdivision (a)." -/
def yellowIntervalComplies (c : Case) : Bool :=
  !c.hasAutomatedEnforcement || decide (c.manualMinimumYellowTenths ≤ c.actualYellowTenths)

#guard yellowIntervalComplies ({ hasAutomatedEnforcement := true, manualMinimumYellowTenths := 40, actualYellowTenths := 40 } : Case) = true
#guard yellowIntervalComplies ({ hasAutomatedEnforcement := true, manualMinimumYellowTenths := 40, actualYellowTenths := 39 } : Case) = false
#guard yellowIntervalComplies ({ hasAutomatedEnforcement := true, manualMinimumYellowTenths := 40, actualYellowTenths := 41 } : Case) = true
#guard yellowIntervalComplies ({ hasAutomatedEnforcement := true, manualMinimumYellowTenths := 40, actualYellowTenths := 0 } : Case) = false
#guard yellowIntervalComplies ({ hasAutomatedEnforcement := false, manualMinimumYellowTenths := 40, actualYellowTenths := 10 } : Case) = true
#guard yellowIntervalComplies ({ hasAutomatedEnforcement := true, manualMinimumYellowTenths := 0, actualYellowTenths := 0 } : Case) = true
#guard yellowIntervalComplies ({ hasAutomatedEnforcement := true, manualMinimumYellowTenths := 55, actualYellowTenths := 100 } : Case) = true
#guard yellowIntervalComplies ({} : Case) = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly at minimum (P01 P02): meets mandatory minimum
#guard (yellowIntervalComplies {hasAutomatedEnforcement := true, manualMinimumYellowTenths := 30, actualYellowTenths := 30} == true)

-- one tenth under minimum (P01 P02): below mandatory minimum
#guard (yellowIntervalComplies {hasAutomatedEnforcement := true, manualMinimumYellowTenths := 30, actualYellowTenths := 29} == false)

-- one tenth over minimum (P03): may exceed minimum
#guard (yellowIntervalComplies {hasAutomatedEnforcement := true, manualMinimumYellowTenths := 30, actualYellowTenths := 31} == true)

-- no enforcement, short yellow (P01): section only covers enforcement intersections
#guard (yellowIntervalComplies {hasAutomatedEnforcement := false, manualMinimumYellowTenths := 30, actualYellowTenths := 29} == true)

-- no enforcement, zero yellow (P01): not covered
#guard (yellowIntervalComplies {hasAutomatedEnforcement := false, manualMinimumYellowTenths := 30, actualYellowTenths := 0} == true)

-- far over minimum (P03): may exceed minimum
#guard (yellowIntervalComplies {hasAutomatedEnforcement := true, manualMinimumYellowTenths := 40, actualYellowTenths := 60} == true)

-- 40 min, 39 actual (P02): under mandatory minimum
#guard (yellowIntervalComplies {hasAutomatedEnforcement := true, manualMinimumYellowTenths := 40, actualYellowTenths := 39} == false)

-- zero actual with enforcement (P02): under mandatory minimum
#guard (yellowIntervalComplies {hasAutomatedEnforcement := true, manualMinimumYellowTenths := 40, actualYellowTenths := 0} == false)

-- 50 at 50 (P01 P02): equal to minimum
#guard (yellowIntervalComplies {hasAutomatedEnforcement := true, manualMinimumYellowTenths := 50, actualYellowTenths := 50} == true)

-- 36 min, 35 actual (P02): one under
#guard (yellowIntervalComplies {hasAutomatedEnforcement := true, manualMinimumYellowTenths := 36, actualYellowTenths := 35} == false)

-- 36 min, 37 actual (P03): one over
#guard (yellowIntervalComplies {hasAutomatedEnforcement := true, manualMinimumYellowTenths := 36, actualYellowTenths := 37} == true)

-- no enforcement long yellow (P01): not covered
#guard (yellowIntervalComplies {hasAutomatedEnforcement := false, manualMinimumYellowTenths := 36, actualYellowTenths := 50} == true)

end CaliforniaLaw.VEH.S21455_7
