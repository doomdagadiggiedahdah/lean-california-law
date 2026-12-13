/-!
# Vehicle Code § 21356

Status: **passed**

## The law

Stats. 1978, Ch. 287. In force from between 1978-01-01 and 1980-01-01 (exact day not in files).

**P01** The Department of Transportation or local authorities, with respect to highways under their respective jurisdictions, may erect yield right-of-way signs at the entrances to intersections or highways.

**P02** Such yield right-of-way signs shall not be erected upon the approaches to more than one of the intersecting streets.

**P03** Yield right-of-way signs shall be located at or near the entrance to the intersection or highway where motorists are required to yield the right-of-way.
-/

/-!
## Choices made where the text is open

- Header gap: there is no fact for where a sign is located (P03), so placement is not modelled.
- P02 "more than one of the intersecting streets" is read as at most one street in total per intersection.
- An "intersection" with 0 or 1 intersecting streets (with jurisdiction, none signed): whether the answer is 0 or 1 is not settled by the words.
-/

/-!
## Points a checker marked as unclear or missing

- P02 counts intersecting streets, but the field approachesWithYieldSign is labelled 'approaches (streets)'. Under the code's reading, any existing sign means no additional street may receive signs. That agrees with P02, which caps signs at one street; adding signs on another approach of the street that already has them isn't modeled.
- When intersectingStreets = 0 (a highway entrance with no intersection modeled), the code returns 0, although P01 also permits signs at entrances to highways. The function is framed as counting intersecting streets, so this is a framing choice.
- The P03 location requirement (at or near the entrance where motorists must yield) is not modeled.
-/

namespace CaliforniaLaw.VEH.S21356

/-- Facts about erecting yield right-of-way signs at an intersection. -/
structure Case where
  /-- The erecting body is the Department of Transportation or a local authority, for a highway under its own jurisdiction (P01). -/
  hasJurisdiction : Bool := false
  /-- Number of intersecting streets at the intersection (P02). -/
  intersectingStreets : Nat := 0
  /-- Number of approaches (streets) that already have a yield right-of-way sign (P02). -/
  approachesWithYieldSign : Nat := 0
  deriving DecidableEq, Repr

/-- Number of additional intersecting streets whose approaches may still get yield right-of-way signs (P01, P02): at most one street in total may have them, and none if the body lacks jurisdiction. Does NOT cover sign placement or other traffic-sign rules. -/
-- "may erect yield right-of-way signs at the entrances to intersections or highways."
-- "Such yield right-of-way signs shall not be erected upon the approaches to more than one of the intersecting streets."
-- Reading chosen: one street in total; the answer is 1 only if there is a street and none has a sign yet.
def additionalApproachesAllowed (c : Case) : Nat :=
  if !c.hasJurisdiction then 0
  else if c.intersectingStreets = 0 then 0
  else 1 - min 1 c.approachesWithYieldSign

#guard additionalApproachesAllowed {} = 0
#guard additionalApproachesAllowed { hasJurisdiction := true, intersectingStreets := 2 } = 1
#guard additionalApproachesAllowed { hasJurisdiction := true, intersectingStreets := 2, approachesWithYieldSign := 1 } = 0
#guard additionalApproachesAllowed { hasJurisdiction := true, intersectingStreets := 2, approachesWithYieldSign := 2 } = 0
#guard additionalApproachesAllowed { hasJurisdiction := true, intersectingStreets := 1 } = 1
#guard additionalApproachesAllowed { hasJurisdiction := true, intersectingStreets := 0 } = 0
#guard additionalApproachesAllowed { hasJurisdiction := false, intersectingStreets := 2 } = 0
#guard additionalApproachesAllowed { hasJurisdiction := true, intersectingStreets := 4, approachesWithYieldSign := 0 } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 2 streets none signed (P01 P02): may sign approaches to one street
#guard (additionalApproachesAllowed {hasJurisdiction := true, intersectingStreets := 2, approachesWithYieldSign := 0} == 1)

-- 3 streets none signed (P02): not more than one street
#guard (additionalApproachesAllowed {hasJurisdiction := true, intersectingStreets := 3, approachesWithYieldSign := 0} == 1)

-- 4 streets none signed (P02): not more than one street
#guard (additionalApproachesAllowed {hasJurisdiction := true, intersectingStreets := 4, approachesWithYieldSign := 0} == 1)

-- 5 streets none signed (P02): not more than one street
#guard (additionalApproachesAllowed {hasJurisdiction := true, intersectingStreets := 5, approachesWithYieldSign := 0} == 1)

-- 2 streets one signed (P02): limit of one reached
#guard (additionalApproachesAllowed {hasJurisdiction := true, intersectingStreets := 2, approachesWithYieldSign := 1} == 0)

-- 3 streets one signed (P02): limit of one reached
#guard (additionalApproachesAllowed {hasJurisdiction := true, intersectingStreets := 3, approachesWithYieldSign := 1} == 0)

-- 2 streets two signed (P02): already over limit
#guard (additionalApproachesAllowed {hasJurisdiction := true, intersectingStreets := 2, approachesWithYieldSign := 2} == 0)

-- 4 streets three signed (P02): already over limit
#guard (additionalApproachesAllowed {hasJurisdiction := true, intersectingStreets := 4, approachesWithYieldSign := 3} == 0)

-- no jurisdiction none signed (P01): only for highways under their jurisdiction
#guard (additionalApproachesAllowed {hasJurisdiction := false, intersectingStreets := 2, approachesWithYieldSign := 0} == 0)

-- no jurisdiction 3 streets (P01): no jurisdiction
#guard (additionalApproachesAllowed {hasJurisdiction := false, intersectingStreets := 3, approachesWithYieldSign := 0} == 0)

-- no jurisdiction one signed (P01 P02): no jurisdiction and limit reached
#guard (additionalApproachesAllowed {hasJurisdiction := false, intersectingStreets := 4, approachesWithYieldSign := 1} == 0)

-- defaults (P01): no jurisdiction
#guard (additionalApproachesAllowed ({} : Case) == 0)

end CaliforniaLaw.VEH.S21356
