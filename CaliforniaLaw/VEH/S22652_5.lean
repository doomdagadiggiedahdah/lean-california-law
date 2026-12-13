/-!
# Vehicle Code § 22652.5

Status: **passed**

## The law

Stats. 1983, Ch. 232, Sec. 1. In force from 1983-07-14.

**P01** The owner or person in lawful possession of an offstreet parking facility, or any local authority owning or operating an offstreet parking facility, who causes a vehicle to be removed from the parking facility pursuant to Section 22511.8, or any state, city, or county employee, is not civilly liable for the removal if the police or sheriff’s department in whose jurisdiction the offstreet parking facility or the stall or space is located or the Department of the California Highway Patrol has been notified prior to the removal.
-/

/-!
## Choices made where the text is open

- P01: does "pursuant to Section 22511.8" also limit the "any state, city, or county employee" clause? I read the employee clause as separate (only prior notice needed), consistent with the header note that the 22511.8 fact is relevant for owner/possessor and local authority. If the employee must also act under 22511.8, the publicEmployee case must also require removedPursuant22511_8.
- P01: whether the notice reached the right department (police or sheriff of the right jurisdiction, or CHP) is taken as the single notifiedBeforeRemoval fact.
- P01: the immunity is for "civil liability for the removal" only; other claims are not covered.
- A state, city, or county employee who removes a vehicle not pursuant to Section 22511.8 but with prior notice: unclear whether "pursuant to Section 22511.8" (and "the removal") also qualifies the employee.
-/

/-!
## Points a checker marked as unclear or missing

- P01 may mean that 'who causes a vehicle to be removed ... pursuant to Section 22511.8' also limits 'any state, city, or county employee'. Under that reading, a public employee needs a removal under 22511.8 as well. The code chose the grammatical reading, in which the employee is a separately listed item. That is fair.
- notifiedBeforeRemoval combines two things: whether notice went to the right agency (the police or sheriff with jurisdiction over where the facility or stall is, or the CHP) and when it was given. Notice to a police department without jurisdiction does not count. Users have to apply that themselves when they set the Bool.
-/

namespace CaliforniaLaw.VEH.S22652_5

/-- Who removed or caused removal (P01). -/
inductive Actor where
  /-- Owner or person in lawful possession of an offstreet parking facility. -/
  | ownerOrPossessor
  /-- Local authority owning or operating an offstreet parking facility. -/
  | localAuthority
  /-- A state, city, or county employee. -/
  | publicEmployee
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- A vehicle removal. -/
structure Case where
  /-- Who caused the removal (P01). -/
  actor : Actor := Actor.other
  /-- The vehicle was removed from the offstreet facility pursuant to Section 22511.8 (P01); relevant for owner/possessor and local authority. -/
  removedPursuant22511_8 : Bool := false
  /-- The police or sheriff's department of the jurisdiction where the facility or stall is located, or the California Highway Patrol, was notified before the removal (P01). -/
  notifiedBeforeRemoval : Bool := false
  deriving DecidableEq, Repr

/-- True if the person is not civilly liable for the removal under this section. False means this section gives no immunity (not that liability exists). -/
-- "The owner or person in lawful possession of an offstreet parking facility, or any local
-- authority owning or operating an offstreet parking facility, who causes a vehicle to be
-- removed from the parking facility pursuant to Section 22511.8, or any state, city, or county
-- employee, is not civilly liable for the removal if the police or sheriff's department ... or
-- the Department of the California Highway Patrol has been notified prior to the removal."
-- Reading: the "pursuant to Section 22511.8" qualifier attaches to the owner/possessor and the
-- local authority; a public employee needs only the prior notice (see questions).
def notCivillyLiable (c : Case) : Bool :=
  match c.actor with
  | Actor.ownerOrPossessor => c.removedPursuant22511_8 && c.notifiedBeforeRemoval
  | Actor.localAuthority => c.removedPursuant22511_8 && c.notifiedBeforeRemoval
  | Actor.publicEmployee => c.notifiedBeforeRemoval
  | Actor.other => false

#guard notCivillyLiable { actor := Actor.ownerOrPossessor, removedPursuant22511_8 := true, notifiedBeforeRemoval := true } == true
#guard notCivillyLiable { actor := Actor.ownerOrPossessor, removedPursuant22511_8 := true, notifiedBeforeRemoval := false } == false
#guard notCivillyLiable { actor := Actor.ownerOrPossessor, removedPursuant22511_8 := false, notifiedBeforeRemoval := true } == false
#guard notCivillyLiable { actor := Actor.localAuthority, removedPursuant22511_8 := true, notifiedBeforeRemoval := true } == true
#guard notCivillyLiable { actor := Actor.localAuthority, removedPursuant22511_8 := false, notifiedBeforeRemoval := true } == false
#guard notCivillyLiable { actor := Actor.localAuthority, removedPursuant22511_8 := true, notifiedBeforeRemoval := false } == false
#guard notCivillyLiable { actor := Actor.publicEmployee, notifiedBeforeRemoval := true } == true
#guard notCivillyLiable { actor := Actor.publicEmployee, removedPursuant22511_8 := true, notifiedBeforeRemoval := false } == false
#guard notCivillyLiable { actor := Actor.other, removedPursuant22511_8 := true, notifiedBeforeRemoval := true } == false
#guard notCivillyLiable {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- owner, pursuant, notified (P01): all conditions met
#guard (notCivillyLiable {actor := Actor.ownerOrPossessor, removedPursuant22511_8 := true, notifiedBeforeRemoval := true} == true)

-- owner, not notified (P01): police not notified before removal
#guard (notCivillyLiable {actor := Actor.ownerOrPossessor, removedPursuant22511_8 := true, notifiedBeforeRemoval := false} == false)

-- owner, not pursuant to 22511.8 (P01): must be under 22511.8
#guard (notCivillyLiable {actor := Actor.ownerOrPossessor, removedPursuant22511_8 := false, notifiedBeforeRemoval := true} == false)

-- local authority, pursuant, notified (P01): local authority covered
#guard (notCivillyLiable {actor := Actor.localAuthority, removedPursuant22511_8 := true, notifiedBeforeRemoval := true} == true)

-- local authority, not notified (P01): no prior notice
#guard (notCivillyLiable {actor := Actor.localAuthority, removedPursuant22511_8 := true, notifiedBeforeRemoval := false} == false)

-- local authority, not pursuant (P01): must be under 22511.8
#guard (notCivillyLiable {actor := Actor.localAuthority, removedPursuant22511_8 := false, notifiedBeforeRemoval := true} == false)

-- public employee, pursuant, notified (P01): state/city/county employee covered
#guard (notCivillyLiable {actor := Actor.publicEmployee, removedPursuant22511_8 := true, notifiedBeforeRemoval := true} == true)

-- public employee, not notified (P01): notice condition applies
#guard (notCivillyLiable {actor := Actor.publicEmployee, removedPursuant22511_8 := true, notifiedBeforeRemoval := false} == false)

-- other, pursuant, notified (P01): not a listed actor
#guard (notCivillyLiable {actor := Actor.other, removedPursuant22511_8 := true, notifiedBeforeRemoval := true} == false)

-- other, nothing (P01): not a listed actor
#guard (notCivillyLiable {} == false)

-- owner, neither (P01): no notice, not pursuant
#guard (notCivillyLiable {actor := Actor.ownerOrPossessor} == false)

-- employee nothing (P01): no notice
#guard (notCivillyLiable {actor := Actor.publicEmployee} == false)

end CaliforniaLaw.VEH.S22652_5
