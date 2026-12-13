/-!
# Vehicle Code § 21106

Status: **passed**

## The law

Stats. 1959, Ch. 417. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** (a) Local authorities, by ordinance or resolution, may establish crosswalks between intersections.

**P02** (b) Local authorities may install signs at or adjacent to an intersection directing that pedestrians shall not cross in a crosswalk indicated at the intersection.

**P03** It is unlawful for any pedestrian to cross at the crosswalk prohibited by a sign.
-/

/-!
## Choices made where the text is open

- P01 only grants a power ("may establish"); I treat a crosswalk between intersections as valid only if established by ordinance or resolution. Other ways of establishing one are not addressed by this section.
- P03 refers to "the crosswalk prohibited by a sign"; I assume it is the one the sign indicates at the intersection.
- Header may be missing a fact: whether the sign was validly installed by local authorities (the field assumes so).
-/

/-!
## Points a checker marked as unclear or missing

- P03 says 'prohibited by a sign' without saying it was installed under P02 by local authorities; the field describes a P02 sign. Both readings give the same answer for the facts the code has.
-/

namespace CaliforniaLaw.VEH.S21106

/-- Facts about one crosswalk and one pedestrian. -/
structure Case where
  /-- Local authorities established the crosswalk by ordinance or resolution (P01). -/
  establishedByOrdinanceOrResolution : Bool := false
  /-- The crosswalk is between intersections (P01). -/
  betweenIntersections : Bool := false
  /-- A sign installed by local authorities at or adjacent to the intersection directs that pedestrians shall not cross in the crosswalk indicated there (P02). -/
  noCrossSignInstalled : Bool := false
  /-- The pedestrian crossed in that crosswalk (P02). -/
  pedestrianCrossedInCrosswalk : Bool := false
  deriving DecidableEq, Repr

/-- Whether the pedestrian's crossing is unlawful under this section: true when a no-cross sign was installed and the pedestrian crossed in that crosswalk. -/
-- P02: "Local authorities may install signs at or adjacent to an intersection directing that pedestrians shall not cross in a crosswalk indicated at the intersection."
-- P03: "It is unlawful for any pedestrian to cross at the crosswalk prohibited by a sign."
def crossingUnlawful (c : Case) : Bool :=
  c.noCrossSignInstalled && c.pedestrianCrossedInCrosswalk

/-- Whether a crosswalk between intersections is validly established under P01: true when established by local authorities by ordinance or resolution and between intersections. -/
-- P01: "Local authorities, by ordinance or resolution, may establish crosswalks between intersections."
def crosswalkAuthorized (c : Case) : Bool :=
  c.establishedByOrdinanceOrResolution && c.betweenIntersections

#guard crossingUnlawful {} == false
#guard crossingUnlawful { noCrossSignInstalled := true, pedestrianCrossedInCrosswalk := true } == true
#guard crossingUnlawful { noCrossSignInstalled := true } == false
#guard crossingUnlawful { pedestrianCrossedInCrosswalk := true } == false
#guard crosswalkAuthorized {} == false
#guard crosswalkAuthorized { establishedByOrdinanceOrResolution := true, betweenIntersections := true } == true
#guard crosswalkAuthorized { establishedByOrdinanceOrResolution := true } == false
#guard crosswalkAuthorized { betweenIntersections := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Sign and crossed (P02 P03): crossing at crosswalk prohibited by sign
#guard (crossingUnlawful {noCrossSignInstalled := true, pedestrianCrossedInCrosswalk := true} == true)

-- Sign, did not cross (P03): no crossing
#guard (crossingUnlawful {noCrossSignInstalled := true, pedestrianCrossedInCrosswalk := false} == false)

-- Crossed, no sign (P03): crosswalk not prohibited by sign
#guard (crossingUnlawful {noCrossSignInstalled := false, pedestrianCrossedInCrosswalk := true} == false)

-- Neither (P03): nothing happened
#guard (crossingUnlawful {} == false)

-- Sign and crossed, crosswalk fields also set (P01 P02 P03): sign prohibits crossing
#guard (crossingUnlawful {establishedByOrdinanceOrResolution := true, betweenIntersections := true, noCrossSignInstalled := true, pedestrianCrossedInCrosswalk := true} == true)

-- Crossed, crosswalk established, no sign (P01 P03): no prohibiting sign
#guard (crossingUnlawful {establishedByOrdinanceOrResolution := true, betweenIntersections := true, pedestrianCrossedInCrosswalk := true} == false)

-- Crosswalk established, between intersections (P01): local authority by ordinance/resolution
#guard (crosswalkAuthorized {establishedByOrdinanceOrResolution := true, betweenIntersections := true} == true)

-- Between intersections, not by ordinance (P01): must be by ordinance or resolution
#guard (crosswalkAuthorized {establishedByOrdinanceOrResolution := false, betweenIntersections := true} == false)

-- By ordinance, not between intersections (P01): P01 concerns crosswalks between intersections
#guard (crosswalkAuthorized {establishedByOrdinanceOrResolution := true, betweenIntersections := false} == false)

-- Crosswalk defaults (P01): neither condition
#guard (crosswalkAuthorized {} == false)

-- Authorized, with sign and crossing (P01): sign fields irrelevant to P01
#guard (crosswalkAuthorized {establishedByOrdinanceOrResolution := true, betweenIntersections := true, noCrossSignInstalled := true, pedestrianCrossedInCrosswalk := true} == true)

-- Not authorized, sign fields set (P01): not established
#guard (crosswalkAuthorized {noCrossSignInstalled := true, pedestrianCrossedInCrosswalk := true} == false)

end CaliforniaLaw.VEH.S21106
