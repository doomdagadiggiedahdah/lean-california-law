/-!
# Code of Civil Procedure § 375

Status: **passed**

## The law

Stats. 1992, Ch. 178, Sec. 17 (SB 1496, 1991-92 session). In force from 1993-01-01.

**P01** An action or proceeding does not abate by the disability of a party.

**P02** The court, on motion, shall allow the action or proceeding to be continued by or against the party’s representative.
-/

/-!
## Choices made where the text is open

- "Disability" is not defined in this section; it is taken as the given fact partyDisabled. The section does not say what happens when the party dies or when no representative exists, so continuation is required only when a representative exists.
- Motion made and representative exists but no party is disabled: P02 does not itself repeat the disability condition.
- Party disabled and motion made but no representative exists: P02 names "the party's representative" without saying what happens if there is none.
-/

/-!
## Points a checker marked as unclear or missing

- courtMustAllowContinuation also requires that a representative exists. The text presupposes 'the party's representative', so this is a fair precondition.
-/

namespace CaliforniaLaw.CCP.S375

/-- A pending action or proceeding in which a party has become disabled (P01, P02). -/
structure Case where
  /-- A party to the action or proceeding has a disability (P01). -/
  partyDisabled : Bool := false
  /-- A motion was made to continue the action by or against the party's representative (P02). -/
  motionMade : Bool := false
  /-- The party has a representative who can continue the action (P02). -/
  representativeExists : Bool := false
  deriving DecidableEq, Repr

/-- True if the action abates (ends) because of the party's disability (P01). Does not cover other causes of abatement. -/
-- "An action or proceeding does not abate by the disability of a party."
-- So disability never causes abatement: always false.
def abates (c : Case) : Bool :=
  false && c.partyDisabled

/-- True if the court must allow the action to be continued by or against the representative (P02). Does not cover how the representative is appointed. -/
-- "The court, on motion, shall allow the action or proceeding to be continued by or
-- against the party's representative."
def courtMustAllowContinuation (c : Case) : Bool :=
  c.partyDisabled && c.motionMade && c.representativeExists

#guard abates { partyDisabled := true } = false
#guard abates {} = false
#guard abates { partyDisabled := true, motionMade := true, representativeExists := true } = false
#guard courtMustAllowContinuation { partyDisabled := true, motionMade := true, representativeExists := true } = true
#guard courtMustAllowContinuation { motionMade := true, representativeExists := true } = false
#guard courtMustAllowContinuation { partyDisabled := true, representativeExists := true } = false
#guard courtMustAllowContinuation { partyDisabled := true, motionMade := true } = false
#guard courtMustAllowContinuation {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- disabled party, nothing else (P01): does not abate by disability
#guard (abates { partyDisabled := true } == false)

-- disabled, motion, representative (P01): does not abate by disability
#guard (abates { partyDisabled := true, motionMade := true, representativeExists := true } == false)

-- disabled, motion only (P01): does not abate by disability
#guard (abates { partyDisabled := true, motionMade := true } == false)

-- disabled, representative only (P01): does not abate by disability, even with no motion
#guard (abates { partyDisabled := true, representativeExists := true } == false)

-- not disabled (P01): no disability, so no abatement by disability
#guard (abates {} == false)

-- not disabled with motion (P01): no disability
#guard (abates { motionMade := true } == false)

-- not disabled with representative (P01): no disability
#guard (abates { representativeExists := true } == false)

-- not disabled, motion and representative (P01): no disability
#guard (abates { motionMade := true, representativeExists := true } == false)

-- continuation on motion (P01 P02): court, on motion, shall allow continuation by or against representative
#guard (courtMustAllowContinuation { partyDisabled := true, motionMade := true, representativeExists := true } == true)

-- no motion (P02): duty arises on motion
#guard (courtMustAllowContinuation { partyDisabled := true, motionMade := false, representativeExists := true } == false)

-- no motion, nothing else (P02): no motion, no disability
#guard (courtMustAllowContinuation {} == false)

-- no motion, disabled, no representative (P02): no motion
#guard (courtMustAllowContinuation { partyDisabled := true } == false)

end CaliforniaLaw.CCP.S375
