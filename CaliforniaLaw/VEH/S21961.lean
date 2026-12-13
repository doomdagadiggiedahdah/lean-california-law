/-!
# Vehicle Code § 21961

Status: **passed**

## The law

Stats. 2022, Ch. 957, Sec. 13 (AB 2147, 2021-22 session). In force from 2023-01-01.

**P01** (a) This chapter does not prevent local authorities from adopting ordinances prohibiting pedestrians from crossing roadways at other than crosswalks.

**P02** (b) (1) A peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, shall not stop a pedestrian for a violation of an ordinance adopted by a local authority pursuant to this section, unless a reasonably careful
person would realize there is an immediate danger of a collision with a moving vehicle or other device moving exclusively by human power.

**P03** (2) This subdivision does not relieve a pedestrian from the duty of using due care for their safety.

**P04** (3) This subdivision does not relieve a driver of a vehicle from the duty of exercising due care for the safety of any pedestrian within the roadway.
-/

/-!
## Choices made where the text is open

- Is a person who is not a peace officer (as defined) simply outside this section, so that this section never "allows" their stop? Plainest reading used: the function returns 0 for them.
- P03 and P04 (due care duties) are not modelled because the header only asks about stops.
- A person who is not a peace officer (isPeaceOfficer false): the section only restricts peace officers, so it is unclear whether such a stop is "allowed by this section" (not barred) or outside it (0).
- A peace officer with immediate danger but no ordinance exists, or no violation of the ordinance: the 'unless' lifts the bar, but there is no ordinance violation to stop for; 1 or 0 is not settled by the words.
-/

/-!
## Points a checker marked as unclear or missing

- immediate danger from a moving vehicle OR from a human-powered device is folded into one Bool. A user has to set it true for either kind of danger.
- for a stopper who is not a peace officer, the code returns 0 ('not allowed by this section'). The section restricts only peace officers and grants no stop power to anyone. Returning 0 means 'this section gives no permission'; it does not mean the section forbids the stop.
- P03/P04 (due-care duties of pedestrians and drivers are preserved) are not modeled. They do not affect the stop result.
-/

namespace CaliforniaLaw.VEH.S21961

/-- A possible stop of a pedestrian for violating a local jaywalking ordinance (VEH 21961). -/
structure Case where
  /-- A local authority has adopted an ordinance prohibiting pedestrians from crossing roadways at
  other than crosswalks (P01). -/
  ordinanceExists : Bool := false
  /-- The pedestrian is alleged to have violated that ordinance (P02). -/
  pedestrianViolatedOrdinance : Bool := false
  /-- The person who would make the stop is a peace officer as defined in Penal Code Chapter 4.5
  (Section 830 et seq.) (P02). -/
  isPeaceOfficer : Bool := false
  /-- A reasonably careful person would realize there is an immediate danger of a collision with a
  moving vehicle or other device moving exclusively by human power (P02). A single yes/no judgment. -/
  immediateDangerOfCollision : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the peace officer is allowed by this section to stop the pedestrian for violating the
ordinance, 0 if not allowed. Does NOT cover whether the ordinance is valid, the pedestrian's or
driver's duty of due care (P03, P04), or any other reason to stop. -/
/- P01: "This chapter does not prevent local authorities from adopting ordinances prohibiting
   pedestrians from crossing roadways at other than crosswalks."
   P02: "A peace officer ... shall not stop a pedestrian for a violation of an ordinance adopted by a
   local authority pursuant to this section, unless a reasonably careful person would realize there
   is an immediate danger of a collision with a moving vehicle or other device moving exclusively by
   human power."
   Reading: a stop is allowed (1) only when an ordinance exists, the pedestrian is alleged to have
   violated it, the stopper is a peace officer, and immediate danger exists. Otherwise 0. -/
def officerMayStopPedestrian (c : Case) : Nat :=
  if c.ordinanceExists && c.pedestrianViolatedOrdinance && c.isPeaceOfficer
      && c.immediateDangerOfCollision then 1 else 0

#guard officerMayStopPedestrian { ordinanceExists := true, pedestrianViolatedOrdinance := true, isPeaceOfficer := true, immediateDangerOfCollision := true } == 1
#guard officerMayStopPedestrian { ordinanceExists := true, pedestrianViolatedOrdinance := true, isPeaceOfficer := true, immediateDangerOfCollision := false } == 0
#guard officerMayStopPedestrian { ordinanceExists := false, pedestrianViolatedOrdinance := true, isPeaceOfficer := true, immediateDangerOfCollision := true } == 0
#guard officerMayStopPedestrian { ordinanceExists := true, pedestrianViolatedOrdinance := false, isPeaceOfficer := true, immediateDangerOfCollision := true } == 0
#guard officerMayStopPedestrian { ordinanceExists := true, pedestrianViolatedOrdinance := true, isPeaceOfficer := false, immediateDangerOfCollision := true } == 0
#guard officerMayStopPedestrian {} == 0
#guard officerMayStopPedestrian { isPeaceOfficer := true, immediateDangerOfCollision := true } == 0
#guard officerMayStopPedestrian { ordinanceExists := true, pedestrianViolatedOrdinance := true, isPeaceOfficer := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- officer, ordinance, violation, immediate danger (P01 P02): the 'unless' condition is met, so the bar on stopping is lifted
#guard (officerMayStopPedestrian {ordinanceExists := true, pedestrianViolatedOrdinance := true, isPeaceOfficer := true, immediateDangerOfCollision := true} == 1)

-- officer, ordinance, violation, immediate danger (decide form) (P01 P02): same as above, checked with decide
#guard (decide (officerMayStopPedestrian {ordinanceExists := true, pedestrianViolatedOrdinance := true, isPeaceOfficer := true, immediateDangerOfCollision := true} = 1))

-- officer, ordinance, violation, no danger (P01 P02): peace officer shall not stop for the ordinance violation unless a reasonably careful person would see immediate danger
#guard (officerMayStopPedestrian {ordinanceExists := true, pedestrianViolatedOrdinance := true, isPeaceOfficer := true, immediateDangerOfCollision := false} == 0)

-- officer, ordinance, violation, no danger (defaulted danger) (P02): danger defaults to false; stop barred
#guard (officerMayStopPedestrian {ordinanceExists := true, pedestrianViolatedOrdinance := true, isPeaceOfficer := true} == 0)

-- officer, ordinance, violation, no danger (not 1) (P02): stop barred, so the answer cannot be 1
#guard (officerMayStopPedestrian {ordinanceExists := true, pedestrianViolatedOrdinance := true, isPeaceOfficer := true, immediateDangerOfCollision := false} != 1)

-- officer, ordinance, no violation, no danger (P02): no danger, so no stop for an ordinance violation is allowed, and there is no violation anyway
#guard (officerMayStopPedestrian {ordinanceExists := true, pedestrianViolatedOrdinance := false, isPeaceOfficer := true, immediateDangerOfCollision := false} == 0)

-- officer, no ordinance, no violation, no danger (P01 P02): no danger: stop for ordinance violation barred; nothing to stop for either
#guard (officerMayStopPedestrian {ordinanceExists := false, pedestrianViolatedOrdinance := false, isPeaceOfficer := true, immediateDangerOfCollision := false} == 0)

-- officer, no ordinance, violation flag set, no danger (P01 P02): without immediate danger the peace officer may not stop for an ordinance violation
#guard (officerMayStopPedestrian {ordinanceExists := false, pedestrianViolatedOrdinance := true, isPeaceOfficer := true, immediateDangerOfCollision := false} == 0)

-- danger flips the result for the officer (P02): the danger condition is the only thing separating allowed from barred
#guard (officerMayStopPedestrian {ordinanceExists := true, pedestrianViolatedOrdinance := true, isPeaceOfficer := true, immediateDangerOfCollision := true} != officerMayStopPedestrian {ordinanceExists := true, pedestrianViolatedOrdinance := true, isPeaceOfficer := true, immediateDangerOfCollision := false})

-- officer with danger is allowed (positive) (P02): exception to the prohibition applies
#guard (decide (officerMayStopPedestrian {ordinanceExists := true, pedestrianViolatedOrdinance := true, isPeaceOfficer := true, immediateDangerOfCollision := true} > 0))

-- officer, ordinance, no violation flag, no danger (decide form) (P02): no danger, stop not allowed
#guard (decide (officerMayStopPedestrian {ordinanceExists := true, isPeaceOfficer := true} = 0))

-- officer, nothing but ordinance and no danger, not 1 (P02): no danger, stop not allowed
#guard (officerMayStopPedestrian {ordinanceExists := false, isPeaceOfficer := true, immediateDangerOfCollision := false} != 1)

end CaliforniaLaw.VEH.S21961
