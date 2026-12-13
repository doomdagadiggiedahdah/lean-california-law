/-!
# Vehicle Code § 21654

Status: **passed**

## The law

Stats. 1974, Ch. 545. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** (a) Notwithstanding the prima facie speed limits, any vehicle proceeding upon a highway at a speed less than the normal speed of traffic moving in the same direction at such time shall be driven in the right-hand lane for traffic or as close as practicable to the right-hand edge or curb, except when overtaking and passing another vehicle proceeding in the same direction or when preparing for a left turn at an intersection or into a private road or driveway.

**P02** (b) If a vehicle is being driven at a speed less than the normal speed of traffic moving in the same direction at such time, and is not being driven in the right-hand lane for traffic or as close as practicable to the right-hand edge or curb, it shall constitute prima facie evidence that the driver is operating the vehicle in violation of subdivision (a) of this section.

**P03** (c) The Department of Transportation, with respect to state highways, and local authorities, with respect to highways under their jurisdiction, may place and maintain upon highways official signs directing slow-moving traffic to use the right-hand traffic lane except when overtaking and passing another vehicle or preparing for a left turn.
-/

/-!
## Choices made where the text is open

- Is the "or" in "right-hand lane for traffic or as close as practicable to the right-hand edge" a free choice? I read it so: meeting either satisfies the duty.
- Subdivision (b) does not list the overtaking and left-turn exceptions. I left them out of primaFacieEvidence, so a passing driver can still show prima facie evidence. Should (b) inherit the exceptions from (a)?
- "Less than the normal speed" is strict: equal speed is not slower. Please confirm.
- "Normal speed of traffic" is taken as a given number in the header; the section does not say how it is found.
- The "except ... preparing for a left turn" wording is read as the exception for the whole duty, not only for the lane choice.
-/

/-!
## Points a checker marked as unclear or missing

- P02 prima facie evidence is computed without the overtaking/left-turn exceptions, since (b) doesn't list them. A fair reading; the exceptions work as rebuttal under (a).
- speeds are whole mph (Nat), so a vehicle slower than normal traffic by less than 1 mph (e.g. 54.5 vs 55) can't be expressed.
-/

namespace CaliforniaLaw.VEH.S21654

/-- A vehicle on a highway (VEH 21654). -/
structure Case where
  /-- P01: speed of the vehicle, in miles per hour. -/
  speedMph : Nat := 0
  /-- P01: normal speed of traffic moving in the same direction at that time, in miles per hour. -/
  normalTrafficSpeedMph : Nat := 0
  /-- P01: the vehicle is in the right-hand lane for traffic. -/
  inRightHandLane : Bool := false
  /-- P01: the vehicle is as close as practicable to the right-hand edge or curb. -/
  asCloseAsPracticableToRightEdge : Bool := false
  /-- P01: the driver is overtaking and passing another vehicle going the same direction. -/
  overtakingAndPassing : Bool := false
  /-- P01: the driver is preparing for a left turn at an intersection or into a private road or driveway. -/
  preparingLeftTurn : Bool := false
  deriving DecidableEq, Repr

/-- True if the driver violates subdivision (a) (P01). Does not cover penalties or signs under (c). -/
/- "any vehicle proceeding upon a highway at a speed less than the normal speed of traffic moving in the same direction at such time shall be driven in the right-hand lane for traffic or as close as practicable to the right-hand edge or curb, except when overtaking and passing another vehicle proceeding in the same direction or when preparing for a left turn ..."
   Either the right-hand lane or being as close as practicable satisfies the duty; either exception removes it. -/
def violatesSubdivA (c : Case) : Bool :=
  decide (c.speedMph < c.normalTrafficSpeedMph)
    && !(c.inRightHandLane || c.asCloseAsPracticableToRightEdge)
    && !c.overtakingAndPassing && !c.preparingLeftTurn

/-- True if the facts constitute prima facie evidence of a violation under subdivision (b) (P02): slower than normal traffic and not in the right-hand lane or as close as practicable to the right edge. -/
/- "If a vehicle is being driven at a speed less than the normal speed of traffic moving in the same direction at such time, and is not being driven in the right-hand lane for traffic or as close as practicable to the right-hand edge or curb, it shall constitute prima facie evidence that the driver is operating the vehicle in violation of subdivision (a)."
   The overtaking and left-turn exceptions are not listed in (b), so they are not applied here. -/
def primaFacieEvidence (c : Case) : Bool :=
  decide (c.speedMph < c.normalTrafficSpeedMph)
    && !(c.inRightHandLane || c.asCloseAsPracticableToRightEdge)

#guard violatesSubdivA { speedMph := 54, normalTrafficSpeedMph := 55 }
#guard !violatesSubdivA { speedMph := 55, normalTrafficSpeedMph := 55 }
#guard !violatesSubdivA { speedMph := 56, normalTrafficSpeedMph := 55 }
#guard !violatesSubdivA { speedMph := 54, normalTrafficSpeedMph := 55, inRightHandLane := true }
#guard !violatesSubdivA { speedMph := 54, normalTrafficSpeedMph := 55, asCloseAsPracticableToRightEdge := true }
#guard !violatesSubdivA { speedMph := 54, normalTrafficSpeedMph := 55, overtakingAndPassing := true }
#guard !violatesSubdivA { speedMph := 54, normalTrafficSpeedMph := 55, preparingLeftTurn := true }
#guard primaFacieEvidence { speedMph := 54, normalTrafficSpeedMph := 55 }
#guard !primaFacieEvidence { speedMph := 55, normalTrafficSpeedMph := 55 }
#guard !primaFacieEvidence { speedMph := 54, normalTrafficSpeedMph := 55, inRightHandLane := true }
#guard !primaFacieEvidence { speedMph := 54, normalTrafficSpeedMph := 55, asCloseAsPracticableToRightEdge := true }
#guard primaFacieEvidence { speedMph := 54, normalTrafficSpeedMph := 55, overtakingAndPassing := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- slow in left lane (P01): slower and not right
#guard (violatesSubdivA {speedMph := 49, normalTrafficSpeedMph := 50} == true)

-- equal speed (P01): not less than normal
#guard (violatesSubdivA {speedMph := 50, normalTrafficSpeedMph := 50} == false)

-- faster (P01): not less than normal
#guard (violatesSubdivA {speedMph := 51, normalTrafficSpeedMph := 50} == false)

-- slow in right lane (P01): in right lane
#guard (violatesSubdivA {speedMph := 40, normalTrafficSpeedMph := 50, inRightHandLane := true} == false)

-- slow close to curb (P01): close to right edge
#guard (violatesSubdivA {speedMph := 40, normalTrafficSpeedMph := 50, asCloseAsPracticableToRightEdge := true} == false)

-- slow overtaking (P01): passing exception
#guard (violatesSubdivA {speedMph := 40, normalTrafficSpeedMph := 50, overtakingAndPassing := true} == false)

-- slow left turn (P01): left turn exception
#guard (violatesSubdivA {speedMph := 40, normalTrafficSpeedMph := 50, preparingLeftTurn := true} == false)

-- prima facie slow left lane (P02): slower and not right
#guard (primaFacieEvidence {speedMph := 49, normalTrafficSpeedMph := 50} == true)

-- prima facie equal speed (P02): not slower
#guard (primaFacieEvidence {speedMph := 50, normalTrafficSpeedMph := 50} == false)

-- prima facie faster (P02): not slower
#guard (primaFacieEvidence {speedMph := 51, normalTrafficSpeedMph := 50} == false)

-- prima facie right lane (P02): in right lane
#guard (primaFacieEvidence {speedMph := 40, normalTrafficSpeedMph := 50, inRightHandLane := true} == false)

-- prima facie close to curb (P02): close to edge
#guard (primaFacieEvidence {speedMph := 40, normalTrafficSpeedMph := 50, asCloseAsPracticableToRightEdge := true} == false)

-- prima facie while overtaking (P02): (b) has no passing exception
#guard (primaFacieEvidence {speedMph := 40, normalTrafficSpeedMph := 50, overtakingAndPassing := true} == true)

-- prima facie while left turn (P02): (b) has no left-turn exception
#guard (primaFacieEvidence {speedMph := 40, normalTrafficSpeedMph := 50, preparingLeftTurn := true} == true)

-- stopped zero speed traffic (P01): not less than normal
#guard (violatesSubdivA {speedMph := 0, normalTrafficSpeedMph := 0} == false)

end CaliforniaLaw.VEH.S21654
