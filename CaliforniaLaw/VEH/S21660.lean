/-!
# Vehicle Code § 21660

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Drivers of vehicles proceeding in opposite directions shall pass each other to the right, and, except when a roadway has been divided into traffic lanes, each driver shall give to the other at least one-half of the main traveled portion of the roadway whenever possible.
-/

/-!
## Choices made where the text is open

- Does "except when a roadway has been divided into traffic lanes" qualify only the half-roadway duty (my reading) or also the duty to pass on the right?
- "whenever possible" is taken as the header fact `givingHalfPossible`; whether it qualifies the half duty only (my reading) is unclear from the sentence structure.
-/

/-!
## Points a checker marked as unclear or missing

- The lane-division exception is attached only to the half-roadway duty, not to passing on the right. The comma structure supports this.
-/

namespace CaliforniaLaw.VEH.S21660

/-- Facts about two drivers meeting. -/
structure Case where
  /-- The vehicles are proceeding in opposite directions (P01). -/
  oppositeDirections : Bool := false
  /-- The roadway has been divided into traffic lanes (P01). -/
  roadwayDividedIntoLanes : Bool := false
  /-- It is possible to give the other driver at least one-half of the main traveled portion of the roadway (P01). -/
  givingHalfPossible : Bool := false
  deriving DecidableEq, Repr

/-- True if each driver must pass the other on the right (P01). Does NOT cover the half-roadway duty. -/
-- P01: "Drivers of vehicles proceeding in opposite directions shall pass each other to the right, and,
-- except when a roadway has been divided into traffic lanes, each driver shall give to the other at least
-- one-half of the main traveled portion of the roadway whenever possible."
-- Reading: the "except" clause attaches only to the half-roadway duty, not to passing on the right.
def mustPassOnRight (c : Case) : Bool :=
  c.oppositeDirections

/-- True if each driver must give the other at least one-half of the main traveled portion of the roadway (P01). -/
def mustGiveHalfRoadway (c : Case) : Bool :=
  c.oppositeDirections && !c.roadwayDividedIntoLanes && c.givingHalfPossible

#guard mustPassOnRight { oppositeDirections := true } = true
#guard mustPassOnRight {} = false
#guard mustPassOnRight { oppositeDirections := true, roadwayDividedIntoLanes := true } = true
#guard mustGiveHalfRoadway { oppositeDirections := true, givingHalfPossible := true } = true
#guard mustGiveHalfRoadway { oppositeDirections := true, givingHalfPossible := false } = false
#guard mustGiveHalfRoadway { oppositeDirections := true, roadwayDividedIntoLanes := true, givingHalfPossible := true } = false
#guard mustGiveHalfRoadway { oppositeDirections := false, givingHalfPossible := true } = false
#guard mustGiveHalfRoadway {} = false
#guard mustPassOnRight { roadwayDividedIntoLanes := true, givingHalfPossible := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- opposite, undivided, possible: pass right (P01): opposite directions pass to the right
#guard (mustPassOnRight {oppositeDirections := true, givingHalfPossible := true} == true)

-- opposite, divided: pass right (P01): lane exception only applies to half-roadway duty
#guard (mustPassOnRight {oppositeDirections := true, roadwayDividedIntoLanes := true} == true)

-- opposite, half impossible: pass right (P01): whenever possible only qualifies the half duty
#guard (mustPassOnRight {oppositeDirections := true, givingHalfPossible := false} == true)

-- same direction: no pass-right duty (P01): rule is for opposite directions
#guard (mustPassOnRight {oppositeDirections := false} == false)

-- same direction, divided: no pass-right duty (P01): rule is for opposite directions
#guard (mustPassOnRight {oppositeDirections := false, roadwayDividedIntoLanes := true, givingHalfPossible := true} == false)

-- opposite, undivided, possible: half (P01): give one-half whenever possible
#guard (mustGiveHalfRoadway {oppositeDirections := true, givingHalfPossible := true} == true)

-- opposite, undivided, impossible (P01): only whenever possible
#guard (mustGiveHalfRoadway {oppositeDirections := true, givingHalfPossible := false} == false)

-- opposite, divided, possible (P01): except when divided into traffic lanes
#guard (mustGiveHalfRoadway {oppositeDirections := true, roadwayDividedIntoLanes := true, givingHalfPossible := true} == false)

-- opposite, divided, impossible (P01): both exceptions
#guard (mustGiveHalfRoadway {oppositeDirections := true, roadwayDividedIntoLanes := true, givingHalfPossible := false} == false)

-- same direction, undivided, possible (P01): rule is for opposite directions
#guard (mustGiveHalfRoadway {oppositeDirections := false, givingHalfPossible := true} == false)

-- same direction, all false (P01): rule is for opposite directions
#guard (mustGiveHalfRoadway {} == false)

-- opposite both duties together (P01): both duties apply on undivided road when possible
#guard (mustPassOnRight {oppositeDirections := true, givingHalfPossible := true} && mustGiveHalfRoadway {oppositeDirections := true, givingHalfPossible := true})

end CaliforniaLaw.VEH.S21660
