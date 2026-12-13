/-!
# Vehicle Code § 21955

Status: **passed**

## The law

Stats. 2022, Ch. 957, Sec. 11 (AB 2147, 2021-22 session). In force from 2023-01-01.

**P01** (a) Between adjacent intersections controlled by traffic control signal devices or by police officers, pedestrians shall not cross the roadway at any place except in a crosswalk.

**P02** (b) (1) A peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, shall not stop a pedestrian for a violation of subdivision (a) unless a reasonably careful person would realize there is an immediate danger of a collision with a moving vehicle or other device moving exclusively by human power.

**P03** (2) This subdivision does not relieve a
pedestrian from the duty of using due care for their safety.

**P04** (3) This subdivision does not relieve a driver of a vehicle from the duty of exercising due care for the safety of any pedestrian within the roadway.
-/

/-!
## Choices made where the text is open

- officerMayStop does not itself check that subdivision (a) was violated, as the header describes; combine with crossingViolates if needed. Please confirm.
- Header gap: "reasonably careful person" is a judgment given as a yes/no input; a court decides it.
- officerMayStop when the pedestrian did not violate subdivision (a) (in a crosswalk, or not between controlled intersections) but a peace officer and immediate danger are present: P02 only speaks of stops "for a violation of subdivision (a)", so whether the function should also require a violation is unclear.
-/

/-!
## Points a checker marked as unclear or missing

- officerMayStop does not check that a violation of (a) exists. P02 only restricts stops 'for a violation of subdivision (a)'. Without a violation the section neither restricts nor authorizes a stop, so returning true is not contrary to the words.
- For a non-peace-officer stopper the code returns false. P02 restricts only peace officers, so this section does not bar such a stop. But the predicate is framed as an officer's permission, and the section grants no permission to anyone, so false is a defensible reading.
- 'Adjacent intersections controlled by signals or by police officers' is a single Bool. The case of one controlled and one uncontrolled intersection cannot be stated separately.
-/

namespace CaliforniaLaw.VEH.S21955

structure Case where
  /-- True if the pedestrian crosses the roadway between adjacent intersections controlled by traffic control signal devices or by police officers (P01). -/
  betweenAdjacentControlledIntersections : Bool := false
  /-- True if the pedestrian crosses at a crosswalk (P01). -/
  inCrosswalk : Bool := false
  /-- True if a reasonably careful person would realize there is an immediate danger of a collision with a moving vehicle or other device moving exclusively by human power (P02). -/
  reasonablePersonSeesImmediateDanger : Bool := false
  /-- True if the person who would stop the pedestrian is a peace officer (P02). -/
  stopperIsPeaceOfficer : Bool := false
  deriving DecidableEq, Repr

/-- True if the pedestrian's crossing violates subdivision (a) (P01). Does not cover due care duties (P03, P04). -/
-- "Between adjacent intersections controlled by traffic control signal devices or by police
-- officers, pedestrians shall not cross the roadway at any place except in a crosswalk."
def crossingViolates (c : Case) : Bool :=
  c.betweenAdjacentControlledIntersections && !c.inCrosswalk

/-- True if a peace officer is allowed to stop the pedestrian for a violation of subdivision (a) (P02): the stopper is a peace officer and a reasonably careful person would see immediate danger of collision. -/
-- "A peace officer ... shall not stop a pedestrian for a violation of subdivision (a) unless a
-- reasonably careful person would realize there is an immediate danger of a collision"
-- Modelled as in the header doc; a violation of (a) is not itself checked here.
def officerMayStop (c : Case) : Bool :=
  c.stopperIsPeaceOfficer && c.reasonablePersonSeesImmediateDanger

#guard crossingViolates { betweenAdjacentControlledIntersections := true } = true
#guard crossingViolates { betweenAdjacentControlledIntersections := true, inCrosswalk := true } = false
#guard crossingViolates { inCrosswalk := false } = false
#guard crossingViolates {} = false
#guard officerMayStop { stopperIsPeaceOfficer := true, reasonablePersonSeesImmediateDanger := true } = true
#guard officerMayStop { stopperIsPeaceOfficer := true } = false
#guard officerMayStop { reasonablePersonSeesImmediateDanger := true } = false
#guard officerMayStop {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- between controlled intersections, outside crosswalk (P01): must cross only in a crosswalk
#guard (crossingViolates {betweenAdjacentControlledIntersections := true, inCrosswalk := false} == true)

-- between controlled intersections, in crosswalk (P01): crossing in a crosswalk is allowed
#guard (crossingViolates {betweenAdjacentControlledIntersections := true, inCrosswalk := true} == false)

-- not between controlled intersections, outside crosswalk (P01): rule only applies between controlled intersections
#guard (crossingViolates {betweenAdjacentControlledIntersections := false, inCrosswalk := false} == false)

-- not between controlled intersections, in crosswalk (P01): no violation
#guard (crossingViolates {betweenAdjacentControlledIntersections := false, inCrosswalk := true} == false)

-- violation with danger and peace officer (P01 P02): danger does not change whether (a) is violated
#guard (crossingViolates {betweenAdjacentControlledIntersections := true, reasonablePersonSeesImmediateDanger := true, stopperIsPeaceOfficer := true} == true)

-- violation without danger (P01 P02): still a violation of (a) even if no stop allowed
#guard (crossingViolates {betweenAdjacentControlledIntersections := true, stopperIsPeaceOfficer := true, reasonablePersonSeesImmediateDanger := false} == true)

-- no violation, danger present (P01): danger alone is not a violation
#guard (crossingViolates {betweenAdjacentControlledIntersections := false, reasonablePersonSeesImmediateDanger := true} == false)

-- officer may stop: violation, peace officer, danger (P02): immediate danger of collision
#guard (officerMayStop {betweenAdjacentControlledIntersections := true, inCrosswalk := false, stopperIsPeaceOfficer := true, reasonablePersonSeesImmediateDanger := true} == true)

-- officer may not stop: no danger (P02): no immediate danger
#guard (officerMayStop {betweenAdjacentControlledIntersections := true, inCrosswalk := false, stopperIsPeaceOfficer := true, reasonablePersonSeesImmediateDanger := false} == false)

-- not a peace officer, danger (P02): function asks about a peace officer stop
#guard (officerMayStop {betweenAdjacentControlledIntersections := true, inCrosswalk := false, stopperIsPeaceOfficer := false, reasonablePersonSeesImmediateDanger := true} == false)

-- not a peace officer, no danger (P02): neither condition
#guard (officerMayStop {betweenAdjacentControlledIntersections := true, inCrosswalk := false} == false)

-- all false crossing (P01): not between controlled intersections
#guard (crossingViolates {} == false)

end CaliforniaLaw.VEH.S21955
