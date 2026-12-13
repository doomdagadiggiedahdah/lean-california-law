/-!
# Vehicle Code § 21461.5

Status: **passed**

## The law

Stats. 2022, Ch. 957, Sec. 5 (AB 2147, 2021-22 session). In force from 2023-01-01.

**P01** (a) It shall be unlawful for any pedestrian to fail to obey any sign or signal erected or maintained to indicate or carry out the provisions of this code or any local traffic ordinance or resolution adopted pursuant to a local traffic ordinance, or to fail to obey any device erected or maintained pursuant to Section 21352.

**P02** (b) (1) A peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, shall not stop a pedestrian for a violation of subdivision (a) unless a
reasonably careful person would realize there is an immediate danger of a collision with a moving vehicle or other device moving exclusively by human power.

**P03** (2) This subdivision does not relieve a pedestrian from the duty of using due care for their safety.

**P04** (3) This subdivision does not relieve a driver of a vehicle from the duty of exercising due care for the safety of any pedestrian within the roadway.
-/

/-!
## Choices made where the text is open

- The section only restricts peace officers; it does not itself grant a power to stop. I return false for a non-peace-officer in officerMayStop. Is that the intended meaning of "may stop"?
- "Immediate danger" is a court question; the header gives one yes/no and I used it directly.
- Whether officerMayStop is true when there is immediate danger but no subdivision (a) violation (the section limits stops "for a violation" and grants no power otherwise).
- Whether officerMayStop should be true or false when the stopping person is not a peace officer (P02 restricts only peace officers).
-/

/-!
## Points a checker marked as unclear or missing

- officerMayStop returns false when the stopper is not a peace officer. P02 only limits peace officers, and this section grants no one stop authority, so false is a fair reading of 'may stop under this section'.
-/

namespace CaliforniaLaw.VEH.S21461_5

/-- A pedestrian incident under VEH 21461.5. -/
structure Case where
  /-- A sign or signal was erected or maintained to carry out the Vehicle Code, a local traffic ordinance or resolution under it, or a device under Section 21352 (P01). -/
  signOrSignalValid : Bool := true
  /-- The pedestrian failed to obey that sign, signal or device (P01). -/
  pedestrianFailedToObey : Bool := false
  /-- The person doing the stopping is a peace officer as defined in Penal Code Ch. 4.5 (Sec. 830 ff.) (P02). -/
  isPeaceOfficer : Bool := true
  /-- A reasonably careful person would realize there is an immediate danger of collision with a moving vehicle or device moving exclusively by human power. A question for a court; one yes/no (P02). -/
  immediateDangerOfCollision : Bool := false
  deriving DecidableEq, Repr

/-- True if the pedestrian's conduct is unlawful under subdivision (a) (P01). Does not cover penalties. -/
/- "It shall be unlawful for any pedestrian to fail to obey any sign or signal erected or maintained to indicate
   or carry out the provisions of this code or any local traffic ordinance ... or ... any device erected or maintained pursuant to Section 21352." -/
def isUnlawful (c : Case) : Bool :=
  c.signOrSignalValid && c.pedestrianFailedToObey

/-- True if the officer may stop the pedestrian for a subdivision (a) violation (P02). Does not cover the duties of due care in P03 and P04. -/
/- "A peace officer ... shall not stop a pedestrian for a violation of subdivision (a) unless a reasonably careful
   person would realize there is an immediate danger of a collision".
   READING: may stop only if there is a violation, the stopper is a peace officer, and there is immediate danger. -/
def officerMayStop (c : Case) : Bool :=
  isUnlawful c && c.isPeaceOfficer && c.immediateDangerOfCollision

-- Tests
#guard isUnlawful { pedestrianFailedToObey := true } == true
#guard isUnlawful { pedestrianFailedToObey := false } == false
#guard isUnlawful { pedestrianFailedToObey := true, signOrSignalValid := false } == false
#guard officerMayStop { pedestrianFailedToObey := true, immediateDangerOfCollision := true } == true
#guard officerMayStop { pedestrianFailedToObey := true, immediateDangerOfCollision := false } == false
#guard officerMayStop { pedestrianFailedToObey := false, immediateDangerOfCollision := true } == false
#guard officerMayStop { pedestrianFailedToObey := true, immediateDangerOfCollision := true, isPeaceOfficer := false } == false
#guard officerMayStop { pedestrianFailedToObey := true, immediateDangerOfCollision := true, signOrSignalValid := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- failed to obey valid sign (P01): unlawful to fail to obey such a sign
#guard (isUnlawful {pedestrianFailedToObey := true} == true)

-- obeyed valid sign (P01): no failure to obey
#guard (isUnlawful {pedestrianFailedToObey := false} == false)

-- disobeyed sign not erected under code (P01): only signs erected to carry out the code or ordinance count
#guard (isUnlawful {signOrSignalValid := false, pedestrianFailedToObey := true} == false)

-- invalid sign, obeyed (P01): no element met
#guard (isUnlawful {signOrSignalValid := false, pedestrianFailedToObey := false} == false)

-- unlawful even with danger (P01 P02): danger only affects stopping, not unlawfulness
#guard (isUnlawful {pedestrianFailedToObey := true, immediateDangerOfCollision := true} == true)

-- unlawful regardless of who observes (P01): subdivision (a) does not depend on an officer
#guard (isUnlawful {pedestrianFailedToObey := true, isPeaceOfficer := false} == true)

-- obeyed, danger present (P01): no failure to obey
#guard (isUnlawful {pedestrianFailedToObey := false, immediateDangerOfCollision := true} == false)

-- officer stop with immediate danger (P02): violation and a reasonably careful person would realize immediate danger
#guard (officerMayStop {pedestrianFailedToObey := true, immediateDangerOfCollision := true} == true)

-- officer stop without danger (P02): shall not stop unless immediate danger
#guard (officerMayStop {pedestrianFailedToObey := true, immediateDangerOfCollision := false} == false)

-- no violation, no danger (P02): no danger, so no stop
#guard (officerMayStop {pedestrianFailedToObey := false, immediateDangerOfCollision := false} == false)

-- invalid sign disobeyed, no danger (P01 P02): no danger, so no stop
#guard (officerMayStop {signOrSignalValid := false, pedestrianFailedToObey := true, immediateDangerOfCollision := false} == false)

-- invalid sign obeyed, no danger (P02): no violation and no danger
#guard (officerMayStop {signOrSignalValid := false, pedestrianFailedToObey := false} == false)

end CaliforniaLaw.VEH.S21461_5
