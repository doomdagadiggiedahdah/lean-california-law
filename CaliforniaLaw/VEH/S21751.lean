/-!
# Vehicle Code § 21751

Status: **passed**

## The law

Stats. 1973, Ch. 50. In force from between 1973-01-01 and 1975-01-01 (exact day not in files).

**P01** On a two-lane highway, no vehicle shall be driven to the left side of the center of the roadway in overtaking and passing another vehicle proceeding in the same direction unless the left side is clearly visible and free of oncoming traffic for a sufficient distance ahead to permit such overtaking and passing to be completely made without interfering with the safe operation of any vehicle approaching from the opposite direction.
-/

/-!
## Choices made where the text is open

- "Sufficient distance" is read as free distance at least equal to the distance needed (exactly equal is allowed). A court decides what is sufficient in a real case.
- With needed distance 0 and no visibility problem, the rule allows passing; the caller must supply a realistic needed distance.
-/

/-!
## Points a checker marked as unclear or missing

- P01: 'sufficient distance' is modeled as an oncoming-free distance at least equal to the needed distance. Visibility over that distance is folded into a Bool flag. That is a fair reading.
- P01: if the case is not a two-lane highway or not an overtaking pass, the code returns true. That means only that this section does not prohibit the move; it does not mean passing is lawful in general.
-/

namespace CaliforniaLaw.VEH.S21751

/-- Facts about one passing maneuver. -/
structure Case where
  /-- The road is a two-lane highway (P01). -/
  twoLaneHighway : Bool := true
  /-- The driver is overtaking and passing another vehicle proceeding in the same direction (P01). -/
  overtakingSameDirection : Bool := true
  /-- The left side of the roadway is clearly visible for the needed distance (P01). -/
  leftSideClearlyVisible : Bool := false
  /-- Distance in feet ahead that is clear of oncoming traffic (P01). -/
  oncomingFreeDistanceFeet : Nat := 0
  /-- Distance in feet needed to complete the pass without interfering with the safe operation of any vehicle approaching from the opposite direction (P01). -/
  distanceNeededToCompletePassFeet : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the driver may drive to the left of the center of the roadway to pass (P01): true if not a two-lane highway or not an overtaking pass (this section then does not prohibit), otherwise only if the left side is clearly visible and free of oncoming traffic for at least the distance needed. Does NOT cover other passing rules. -/
/- P01: "On a two-lane highway, no vehicle shall be driven to the left side of the center of the roadway in overtaking and passing another vehicle proceeding in the same direction unless the left side is clearly visible and free of oncoming traffic for a sufficient distance ahead to permit such overtaking and passing to be completely made without interfering with the safe operation of any vehicle approaching from the opposite direction."
   "Sufficient distance" is read as free distance >= distance needed. -/
def mayPassOnLeft (c : Case) : Bool :=
  if c.twoLaneHighway && c.overtakingSameDirection then
    c.leftSideClearlyVisible && decide (c.distanceNeededToCompletePassFeet ≤ c.oncomingFreeDistanceFeet)
  else
    true

#guard mayPassOnLeft { leftSideClearlyVisible := true, oncomingFreeDistanceFeet := 500, distanceNeededToCompletePassFeet := 500 } = true
#guard mayPassOnLeft { leftSideClearlyVisible := true, oncomingFreeDistanceFeet := 499, distanceNeededToCompletePassFeet := 500 } = false
#guard mayPassOnLeft { leftSideClearlyVisible := true, oncomingFreeDistanceFeet := 501, distanceNeededToCompletePassFeet := 500 } = true
#guard mayPassOnLeft { leftSideClearlyVisible := false, oncomingFreeDistanceFeet := 900, distanceNeededToCompletePassFeet := 500 } = false
#guard mayPassOnLeft { twoLaneHighway := false } = true
#guard mayPassOnLeft { overtakingSameDirection := false } = true
#guard mayPassOnLeft {} = false
#guard mayPassOnLeft { leftSideClearlyVisible := true, oncomingFreeDistanceFeet := 0, distanceNeededToCompletePassFeet := 1 } = false
#guard mayPassOnLeft { leftSideClearlyVisible := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not two-lane (P01): section applies only to two-lane highways
#guard (mayPassOnLeft {twoLaneHighway := false} == true)

-- not overtaking (P01): only overtaking and passing is restricted
#guard (mayPassOnLeft {overtakingSameDirection := false} == true)

-- exactly enough distance (P01): sufficient distance
#guard (mayPassOnLeft {leftSideClearlyVisible := true, oncomingFreeDistanceFeet := 1000, distanceNeededToCompletePassFeet := 1000} == true)

-- one foot short (P01): insufficient
#guard (mayPassOnLeft {leftSideClearlyVisible := true, oncomingFreeDistanceFeet := 999, distanceNeededToCompletePassFeet := 1000} == false)

-- one foot extra (P01): sufficient
#guard (mayPassOnLeft {leftSideClearlyVisible := true, oncomingFreeDistanceFeet := 1001, distanceNeededToCompletePassFeet := 1000} == true)

-- not clearly visible (P01): must be clearly visible
#guard (mayPassOnLeft {leftSideClearlyVisible := false, oncomingFreeDistanceFeet := 2000, distanceNeededToCompletePassFeet := 1000} == false)

-- not two-lane, poor conditions (P01): section does not apply
#guard (mayPassOnLeft {twoLaneHighway := false, leftSideClearlyVisible := false, oncomingFreeDistanceFeet := 0, distanceNeededToCompletePassFeet := 1000} == true)

-- not overtaking, poor conditions (P01): section does not apply
#guard (mayPassOnLeft {overtakingSameDirection := false, leftSideClearlyVisible := false, oncomingFreeDistanceFeet := 0, distanceNeededToCompletePassFeet := 1000} == true)

-- defaults (P01): not visible, no clear distance
#guard (mayPassOnLeft {distanceNeededToCompletePassFeet := 500} == false)

-- visible, far short (P01): insufficient
#guard (mayPassOnLeft {leftSideClearlyVisible := true, oncomingFreeDistanceFeet := 500, distanceNeededToCompletePassFeet := 1500} == false)

-- not visible and short (P01): both fail
#guard (mayPassOnLeft {leftSideClearlyVisible := false, oncomingFreeDistanceFeet := 999, distanceNeededToCompletePassFeet := 1000} == false)

-- visible, ample (P01): sufficient
#guard (mayPassOnLeft {leftSideClearlyVisible := true, oncomingFreeDistanceFeet := 5280, distanceNeededToCompletePassFeet := 5000} == true)

end CaliforniaLaw.VEH.S21751
