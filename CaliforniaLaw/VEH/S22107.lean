/-!
# Vehicle Code § 22107

Status: **passed**

## The law

Stats. 1959, Ch. 1996. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** No person shall turn a vehicle from a direct course or move right or left upon a roadway until such movement can be made with reasonable safety and then only after the giving of an appropriate signal in the manner provided in this chapter in the event any other vehicle may be affected by the movement.
-/

/-!
## Choices made where the text is open

- "Reasonable safety" and "appropriate signal in the manner provided in this chapter" are judgments, and the signal rules are in other sections. The header gives yes/no fields, and I used them as given.
- "In the event any other vehicle may be affected" could attach only to the signal duty or to the whole sentence. I read it as attaching only to the signal duty. The safety duty applies always.
- "Until such movement can be made with reasonable safety" says when the movement may start. I read it as: a movement made while not reasonably safe is a violation.
- The "and then only after" wording could also mean the signal must come before the movement. The header's appropriateSignalGiven field already means "before the movement", so I did not model the timing separately.
-/

/-!
## Points a checker marked as unclear or missing

- whether the signal was 'appropriate' and 'in the manner provided in this chapter' depends on other sections. The model takes it as one boolean.
-/

namespace CaliforniaLaw.VEH.S22107

/-- One turn or lateral movement. -/
structure Case where
  /-- True if the driver turns a vehicle from a direct course or moves right or left upon a roadway (P01). -/
  movesOrTurns : Bool := false
  /-- True if the movement can be made with reasonable safety (P01). -/
  reasonablySafe : Bool := true
  /-- True if any other vehicle may be affected by the movement (P01). -/
  otherVehicleMayBeAffected : Bool := false
  /-- True if an appropriate signal was given in the manner provided in the chapter before the movement (P01). -/
  appropriateSignalGiven : Bool := false
  deriving DecidableEq, Repr

/-- Whether the movement violates this section: made when not reasonably safe, or without a required signal when another vehicle may be affected (P01). Does not cover penalties. -/
/- P01: "No person shall turn a vehicle from a direct course or move right or left upon a roadway
   until such movement can be made with reasonable safety and then only after the giving of an
   appropriate signal in the manner provided in this chapter in the event any other vehicle may be
   affected by the movement."
   Two separate conditions: (1) reasonable safety is always needed; (2) a signal is needed only if
   another vehicle may be affected. Breaking either is a violation. -/
def violates (c : Case) : Bool :=
  c.movesOrTurns && (!c.reasonablySafe || (c.otherVehicleMayBeAffected && !c.appropriateSignalGiven))

#guard violates ({} : Case) = false
#guard violates ({ movesOrTurns := true } : Case) = false
#guard violates ({ movesOrTurns := true, reasonablySafe := false } : Case) = true
#guard violates ({ movesOrTurns := true, reasonablySafe := false, appropriateSignalGiven := true } : Case) = true
#guard violates ({ movesOrTurns := true, otherVehicleMayBeAffected := true } : Case) = true
#guard violates ({ movesOrTurns := true, otherVehicleMayBeAffected := true, appropriateSignalGiven := true } : Case) = false
#guard violates ({ movesOrTurns := true, otherVehicleMayBeAffected := false, appropriateSignalGiven := true } : Case) = false
#guard violates ({ reasonablySafe := false, otherVehicleMayBeAffected := true } : Case) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- safe move, nobody affected, no signal (P01): signal only needed if another vehicle may be affected
#guard (violates {movesOrTurns := true, reasonablySafe := true, otherVehicleMayBeAffected := false, appropriateSignalGiven := false} == false)

-- safe move, other affected, no signal (P01): signal required
#guard (violates {movesOrTurns := true, reasonablySafe := true, otherVehicleMayBeAffected := true, appropriateSignalGiven := false} == true)

-- safe move, other affected, signaled (P01): safe and signaled
#guard (violates {movesOrTurns := true, reasonablySafe := true, otherVehicleMayBeAffected := true, appropriateSignalGiven := true} == false)

-- unsafe move with signal (P01): only when reasonably safe
#guard (violates {movesOrTurns := true, reasonablySafe := false, otherVehicleMayBeAffected := true, appropriateSignalGiven := true} == true)

-- unsafe move nobody affected (P01): only when reasonably safe
#guard (violates {movesOrTurns := true, reasonablySafe := false, otherVehicleMayBeAffected := false} == true)

-- unsafe move, affected, no signal (P01): both failures
#guard (violates {movesOrTurns := true, reasonablySafe := false, otherVehicleMayBeAffected := true, appropriateSignalGiven := false} == true)

-- no movement (P01): no turn or movement
#guard (violates {movesOrTurns := false, reasonablySafe := false, otherVehicleMayBeAffected := true} == false)

-- defaults (P01): no movement
#guard (violates {} == false)

-- safe move nobody affected but signaled (P01): safe, signal harmless
#guard (violates {movesOrTurns := true, reasonablySafe := true, otherVehicleMayBeAffected := false, appropriateSignalGiven := true} == false)

-- no movement, affected, no signal (P01): no movement
#guard (violates {movesOrTurns := false, reasonablySafe := true, otherVehicleMayBeAffected := true, appropriateSignalGiven := false} == false)

-- unsafe move, not affected, signaled (P01): signal does not cure unsafe move
#guard (violates {movesOrTurns := true, reasonablySafe := false, otherVehicleMayBeAffected := false, appropriateSignalGiven := true} == true)

-- move with default safety only (P01): safe and nobody affected
#guard (violates {movesOrTurns := true} == false)

end CaliforniaLaw.VEH.S22107
