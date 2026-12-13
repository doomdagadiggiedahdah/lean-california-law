/-!
# Vehicle Code § 22357.1

Status: **passed**

## The law

Stats. 1989, Ch. 508, Sec. 1 (AB 2416, 1989-90 session). In force from 1990-01-01.

**P01** Notwithstanding Section 22357, a local authority may, by ordinance or resolution, set a prima facie speed limit of 25 miles per hour on any street, other than a state highway, adjacent to any children’s playground in a public park but only during particular hours or days when children are expected to use the facilities.

**P02** The 25 mile per hour speed limit shall be effective when signs giving notice of the speed limit are posted.
-/

/-!
## Choices made where the text is open

- "Children are expected to use the facilities" is a judgment left to the local authority; it is taken as the given facts limitedToChildrenHours and withinDesignatedTimes.
- Whether signs must be posted before the limit is valid, or only to make it enforceable, is read as a condition of being in effect.
-/

/-!
## Points a checker marked as unclear or missing

- the number set by the local authority is not an input. A limit other than 25 mph is outside this section, and the code assumes the figure is 25.
- the code does not check that the adopting body is a local authority. The ordinanceAdopted flag carries that assumption.
-/

namespace CaliforniaLaw.VEH.S22357_1

/-- Facts about a street and a proposed 25 mph limit (VEH 22357.1). -/
structure Case where
  /-- True if the street is a state highway (P01). -/
  stateHighway : Bool := false
  /-- True if the street is adjacent to a children's playground in a public park (P01). -/
  adjacentToParkPlayground : Bool := false
  /-- True if a local authority adopted an ordinance or resolution setting a 25 mph prima facie limit (P01). -/
  ordinanceAdopted : Bool := false
  /-- True if the ordinance limits the limit to particular hours or days when children are expected to use the facilities (P01). -/
  limitedToChildrenHours : Bool := false
  /-- True if the moment in question falls within those hours or days (P01). -/
  withinDesignatedTimes : Bool := false
  /-- True if signs giving notice of the 25 mph limit are posted (P02). -/
  signsPosted : Bool := false
  deriving DecidableEq, Repr

/-- True if a valid 25 mph prima facie limit is in effect on the street at the moment in question. Does NOT cover other speed limits or penalties. -/
-- P01: "a local authority may, by ordinance or resolution, set a prima facie speed limit of 25 miles per
-- hour on any street, other than a state highway, adjacent to any children's playground in a public
-- park but only during particular hours or days when children are expected to use the facilities."
-- P02: "The 25 mile per hour speed limit shall be effective when signs giving notice of the speed
-- limit are posted."
def limit25InEffect (c : Case) : Bool :=
  !c.stateHighway && c.adjacentToParkPlayground && c.ordinanceAdopted
    && c.limitedToChildrenHours && c.withinDesignatedTimes && c.signsPosted

#guard limit25InEffect { adjacentToParkPlayground := true, ordinanceAdopted := true, limitedToChildrenHours := true, withinDesignatedTimes := true, signsPosted := true } = true
#guard limit25InEffect { stateHighway := true, adjacentToParkPlayground := true, ordinanceAdopted := true, limitedToChildrenHours := true, withinDesignatedTimes := true, signsPosted := true } = false
#guard limit25InEffect { adjacentToParkPlayground := false, ordinanceAdopted := true, limitedToChildrenHours := true, withinDesignatedTimes := true, signsPosted := true } = false
#guard limit25InEffect { adjacentToParkPlayground := true, ordinanceAdopted := false, limitedToChildrenHours := true, withinDesignatedTimes := true, signsPosted := true } = false
#guard limit25InEffect { adjacentToParkPlayground := true, ordinanceAdopted := true, limitedToChildrenHours := false, withinDesignatedTimes := true, signsPosted := true } = false
#guard limit25InEffect { adjacentToParkPlayground := true, ordinanceAdopted := true, limitedToChildrenHours := true, withinDesignatedTimes := false, signsPosted := true } = false
#guard limit25InEffect { adjacentToParkPlayground := true, ordinanceAdopted := true, limitedToChildrenHours := true, withinDesignatedTimes := true, signsPosted := false } = false
#guard limit25InEffect {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01 P02): valid ordinance, within hours, signs posted
#guard (limit25InEffect {stateHighway := false, adjacentToParkPlayground := true, ordinanceAdopted := true, limitedToChildrenHours := true, withinDesignatedTimes := true, signsPosted := true} == true)

-- state highway (P01): other than a state highway
#guard (limit25InEffect {stateHighway := true, adjacentToParkPlayground := true, ordinanceAdopted := true, limitedToChildrenHours := true, withinDesignatedTimes := true, signsPosted := true} == false)

-- not adjacent to park playground (P01): must be adjacent to a children's playground in a public park
#guard (limit25InEffect {stateHighway := false, adjacentToParkPlayground := false, ordinanceAdopted := true, limitedToChildrenHours := true, withinDesignatedTimes := true, signsPosted := true} == false)

-- no ordinance (P01): set by ordinance or resolution
#guard (limit25InEffect {stateHighway := false, adjacentToParkPlayground := true, ordinanceAdopted := false, limitedToChildrenHours := true, withinDesignatedTimes := true, signsPosted := true} == false)

-- ordinance not limited to children hours (P01): only during particular hours or days when children are expected
#guard (limit25InEffect {stateHighway := false, adjacentToParkPlayground := true, ordinanceAdopted := true, limitedToChildrenHours := false, withinDesignatedTimes := true, signsPosted := true} == false)

-- outside designated times (P01): limit applies only during those hours or days
#guard (limit25InEffect {stateHighway := false, adjacentToParkPlayground := true, ordinanceAdopted := true, limitedToChildrenHours := true, withinDesignatedTimes := false, signsPosted := true} == false)

-- signs not posted (P02): effective when signs are posted
#guard (limit25InEffect {stateHighway := false, adjacentToParkPlayground := true, ordinanceAdopted := true, limitedToChildrenHours := true, withinDesignatedTimes := true, signsPosted := false} == false)

-- default (P01): nothing adopted
#guard (limit25InEffect {} == false)

-- state highway and no signs (P01 P02): two failures
#guard (limit25InEffect {stateHighway := true, adjacentToParkPlayground := true, ordinanceAdopted := true, limitedToChildrenHours := true, withinDesignatedTimes := true, signsPosted := false} == false)

-- outside times and not limited (P01): not a valid time-limited ordinance
#guard (limit25InEffect {stateHighway := false, adjacentToParkPlayground := true, ordinanceAdopted := true, limitedToChildrenHours := false, withinDesignatedTimes := false, signsPosted := true} == false)

-- signs only, no ordinance (P01 P02): signs alone do not create the limit
#guard (limit25InEffect {stateHighway := false, adjacentToParkPlayground := true, ordinanceAdopted := false, limitedToChildrenHours := false, withinDesignatedTimes := true, signsPosted := true} == false)

-- state highway not adjacent (P01): neither street condition met
#guard (limit25InEffect {stateHighway := true, adjacentToParkPlayground := false, ordinanceAdopted := true, limitedToChildrenHours := true, withinDesignatedTimes := true, signsPosted := true} == false)

end CaliforniaLaw.VEH.S22357_1
