/-!
# Vehicle Code § 21711

Status: **passed**

## The law

Stats. 1959, Ch. 44. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** No person shall operate a train of vehicles when any vehicle being towed whips or swerves from side to side or fails to follow substantially in the path of the towing vehicle.
-/

/-!
## Choices made where the text is open

- "Substantially" in "follow substantially in the path" and what counts as "whips or swerves" are left to the court; they come in as yes/no facts.
- The header gives only a range for the in-force date (1959-1961); the exact date is not known.
-/

/-!
## Points a checker marked as unclear or missing

- 'whips or swerves from side to side' is merged into one Bool. That is acceptable, because either one triggers the rule.
- 'substantially' is folded into the Bool towedFailsToFollowPath. Whether a deviation is minor is left to the person entering the facts.
-/

namespace CaliforniaLaw.VEH.S21711

/-- A person operating a vehicle. -/
structure Case where
  /-- The person is operating a train of vehicles (a towing vehicle with towed vehicle(s)) (P01). -/
  operatingTrain : Bool := true
  /-- A towed vehicle whips or swerves from side to side (P01). -/
  towedWhips : Bool := false
  /-- A towed vehicle fails to follow substantially in the path of the towing vehicle (P01). -/
  towedFailsToFollowPath : Bool := false
  deriving DecidableEq, Repr

/-- Whether the operator violates the section: operating a train while a towed vehicle whips/swerves or fails to follow substantially in the towing vehicle's path. Does NOT cover penalties. -/
/- "No person shall operate a train of vehicles when any vehicle being towed whips or swerves from
   side to side or fails to follow substantially in the path of the towing vehicle."
   The "or" joins the two towed-vehicle behaviours; both sit under "when any vehicle being towed". -/
def violatesSection (c : Case) : Bool :=
  c.operatingTrain && (c.towedWhips || c.towedFailsToFollowPath)

#guard violatesSection ({ towedWhips := true } : Case)
#guard violatesSection ({ towedFailsToFollowPath := true } : Case)
#guard violatesSection ({ towedWhips := true, towedFailsToFollowPath := true } : Case)
#guard !violatesSection ({} : Case)
#guard !violatesSection ({ operatingTrain := false, towedWhips := true } : Case)
#guard !violatesSection ({ operatingTrain := false, towedFailsToFollowPath := true } : Case)
#guard !violatesSection ({ operatingTrain := false } : Case)
#guard violatesSection ({ operatingTrain := true, towedWhips := false, towedFailsToFollowPath := true } : Case)

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- train, towed vehicle tracks fine (P01): no whipping or failure to follow
#guard (violatesSection {} == false)

-- train, towed vehicle whips (P01): whips or swerves
#guard (violatesSection {towedWhips := true} == true)

-- train, fails to follow path (P01): fails to follow substantially in path
#guard (violatesSection {towedFailsToFollowPath := true} == true)

-- train, both (P01): either suffices
#guard (violatesSection {towedWhips := true, towedFailsToFollowPath := true} == true)

-- no train, whips (P01): must be operating a train of vehicles
#guard (violatesSection {operatingTrain := false, towedWhips := true} == false)

-- no train, fails path (P01): must be operating a train of vehicles
#guard (violatesSection {operatingTrain := false, towedFailsToFollowPath := true} == false)

-- no train, nothing (P01): nothing
#guard (violatesSection {operatingTrain := false} == false)

-- no train, both (P01): must be operating a train
#guard (violatesSection {operatingTrain := false, towedWhips := true, towedFailsToFollowPath := true} == false)

-- explicit train, whips only (P01): whipping alone suffices
#guard (violatesSection {operatingTrain := true, towedWhips := true, towedFailsToFollowPath := false} == true)

-- explicit train, path only (P01): failure to follow alone suffices
#guard (violatesSection {operatingTrain := true, towedWhips := false, towedFailsToFollowPath := true} == true)

-- explicit train, neither (P01): towed vehicle behaving
#guard (violatesSection {operatingTrain := true, towedWhips := false, towedFailsToFollowPath := false} == false)

-- whips vs. no train differ (P01): train requirement matters
#guard (violatesSection {towedWhips := true} != violatesSection {operatingTrain := false, towedWhips := true})

end CaliforniaLaw.VEH.S21711
