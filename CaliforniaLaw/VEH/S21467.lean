/-!
# Vehicle Code § 21467

Status: **passed**

## The law

Stats. 1974, Ch. 545. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** Every prohibited sign, signal, device, or light is a public nuisance, and the Department of Transportation, members of the California Highway Patrol, and local authorities are hereby authorized and empowered without notice to remove the same, or cause the same to be removed, or the Director of Transportation, the commissioner, or local authorities may bring an action as provided by law to abate such nuisance.
-/

/-!
## Choices made where the text is open

- The section lists the Director of Transportation and the commissioner only for abatement actions and Caltrans and CHP members only for removal. I read each list as exclusive to its power; a person should confirm that the commissioner (head of the CHP) may not also remove devices.
- "Local authorities" are read as having both powers.
- Whether a sign, signal, device or light is "prohibited" is decided elsewhere and taken as the fact isProhibited.
- "Public nuisance" status has no field in the header; it is not modelled as a separate output.
- Director of Transportation or commissioner removing without notice: they head the Department / CHP, so whether they are covered by "the Department of Transportation" or "members of the California Highway Patrol" is not clear.
- Department of Transportation bringing an abatement action: only its Director is named.
-/

/-!
## Points a checker marked as unclear or missing

- whether a sign, signal, device or light is 'prohibited' is decided by other sections.
-/

namespace CaliforniaLaw.VEH.S21467

/-- Who is acting (P01). -/
inductive Actor where
  /-- Department of Transportation (P01). -/
  | caltrans
  /-- A member of the California Highway Patrol (P01). -/
  | chp
  /-- Local authorities (P01). -/
  | localAuthority
  /-- The Director of Transportation or the commissioner (P01). -/
  | directorOrCommissioner
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a sign, signal, device or light. -/
structure Case where
  /-- The sign, signal, device or light is prohibited under the Vehicle Code (decided elsewhere) (P01). -/
  isProhibited : Bool := false
  /-- Who wants to remove it or sue (P01). -/
  actor : Actor := Actor.other
  deriving DecidableEq, Repr

/-- True when the actor may remove the device, or have it removed, without notice (P01): the device is prohibited and the actor is the Department of Transportation, a CHP member, or local authorities. -/
-- "Every prohibited sign, signal, device, or light is a public nuisance, and the Department of
-- Transportation, members of the California Highway Patrol, and local authorities are hereby
-- authorized and empowered without notice to remove the same, or cause the same to be removed"
def mayRemoveWithoutNotice (c : Case) : Bool :=
  c.isProhibited &&
  (c.actor == Actor.caltrans || c.actor == Actor.chp || c.actor == Actor.localAuthority)

/-- True when the actor may bring an action to abate the nuisance (P01): the device is prohibited and the actor is the Director of Transportation, the commissioner, or local authorities. -/
-- "or the Director of Transportation, the commissioner, or local authorities may bring an action as
-- provided by law to abate such nuisance."
def mayBringAbatementAction (c : Case) : Bool :=
  c.isProhibited &&
  (c.actor == Actor.directorOrCommissioner || c.actor == Actor.localAuthority)

#guard mayRemoveWithoutNotice { isProhibited := true, actor := Actor.caltrans }
#guard mayRemoveWithoutNotice { isProhibited := true, actor := Actor.chp }
#guard mayRemoveWithoutNotice { isProhibited := true, actor := Actor.localAuthority }
#guard !mayRemoveWithoutNotice { isProhibited := true, actor := Actor.directorOrCommissioner }
#guard !mayRemoveWithoutNotice { isProhibited := true, actor := Actor.other }
#guard !mayRemoveWithoutNotice { isProhibited := false, actor := Actor.chp }
#guard mayBringAbatementAction { isProhibited := true, actor := Actor.directorOrCommissioner }
#guard mayBringAbatementAction { isProhibited := true, actor := Actor.localAuthority }
#guard !mayBringAbatementAction { isProhibited := true, actor := Actor.chp }
#guard !mayBringAbatementAction { isProhibited := true, actor := Actor.caltrans }
#guard !mayBringAbatementAction { isProhibited := false, actor := Actor.localAuthority }
#guard !mayBringAbatementAction { isProhibited := true, actor := Actor.other }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Caltrans removes (P01): Department of Transportation authorized
#guard (mayRemoveWithoutNotice {isProhibited := true, actor := Actor.caltrans} == true)

-- CHP removes (P01): CHP members authorized
#guard (mayRemoveWithoutNotice {isProhibited := true, actor := Actor.chp} == true)

-- local removes (P01): local authorities authorized
#guard (mayRemoveWithoutNotice {isProhibited := true, actor := Actor.localAuthority} == true)

-- other removes (P01): not listed
#guard (mayRemoveWithoutNotice {isProhibited := true, actor := Actor.other} == false)

-- Caltrans, not prohibited (P01): only prohibited devices
#guard (mayRemoveWithoutNotice {isProhibited := false, actor := Actor.caltrans} == false)

-- CHP, not prohibited (P01): only prohibited devices
#guard (mayRemoveWithoutNotice {isProhibited := false, actor := Actor.chp} == false)

-- Director sues (P01): Director or commissioner may bring action
#guard (mayBringAbatementAction {isProhibited := true, actor := Actor.directorOrCommissioner} == true)

-- local sues (P01): local authorities may bring action
#guard (mayBringAbatementAction {isProhibited := true, actor := Actor.localAuthority} == true)

-- CHP member sues (P01): members not listed for action
#guard (mayBringAbatementAction {isProhibited := true, actor := Actor.chp} == false)

-- other sues (P01): not listed
#guard (mayBringAbatementAction {isProhibited := true, actor := Actor.other} == false)

-- Director, not prohibited (P01): no nuisance
#guard (mayBringAbatementAction {isProhibited := false, actor := Actor.directorOrCommissioner} == false)

-- local sues, not prohibited (P01): no nuisance
#guard (mayBringAbatementAction {isProhibited := false, actor := Actor.localAuthority} == false)

end CaliforniaLaw.VEH.S21467
