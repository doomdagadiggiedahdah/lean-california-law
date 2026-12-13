/-!
# Labor Code § 1014

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** Any trade union, labor association, or labor organization, organized and existing in this State, which has adopted and registered a label or trademark in accordance with the law of this State, has the exclusive right to the ownership, use, and control of such label or trademark.
-/

/-!
## Choices made where the text is open

- What counts as registration "in accordance with the law of this State" is decided by other law; taken here as a given fact.
- Is the right exclusive against everyone, including other unions? Modelled only as a yes/no right.
-/

namespace CaliforniaLaw.LAB.S1014

/-- Facts about a union label or trademark (LAB 1014). -/
structure Case where
  /-- The claimant is a trade union, labor association or labor organization (P01). -/
  isLaborOrganization : Bool := false
  /-- It is organized and existing in this State (P01). -/
  organizedAndExistingInState : Bool := false
  /-- It has adopted a label or trademark (P01). -/
  adoptedLabel : Bool := false
  /-- It registered the label or trademark in accordance with the law of this State (P01). -/
  registeredPerStateLaw : Bool := false
  deriving DecidableEq, Repr

-- "Any trade union, labor association, or labor organization, organized and existing in this State,
-- which has adopted and registered a label or trademark in accordance with the law of this State,
-- has the exclusive right to the ownership, use, and control of such label or trademark."
-- All four conditions are required.
/-- Whether the organization has the exclusive right to ownership, use and control of the label or trademark (P01). Does NOT cover remedies or infringement. -/
def hasExclusiveRight (c : Case) : Bool :=
  c.isLaborOrganization && c.organizedAndExistingInState && c.adoptedLabel && c.registeredPerStateLaw

#guard hasExclusiveRight { isLaborOrganization := true, organizedAndExistingInState := true, adoptedLabel := true, registeredPerStateLaw := true } = true
#guard hasExclusiveRight { isLaborOrganization := false, organizedAndExistingInState := true, adoptedLabel := true, registeredPerStateLaw := true } = false
#guard hasExclusiveRight { isLaborOrganization := true, organizedAndExistingInState := false, adoptedLabel := true, registeredPerStateLaw := true } = false
#guard hasExclusiveRight { isLaborOrganization := true, organizedAndExistingInState := true, adoptedLabel := false, registeredPerStateLaw := true } = false
#guard hasExclusiveRight { isLaborOrganization := true, organizedAndExistingInState := true, adoptedLabel := true, registeredPerStateLaw := false } = false
#guard hasExclusiveRight {} = false
#guard hasExclusiveRight { isLaborOrganization := true } = false
#guard hasExclusiveRight { adoptedLabel := true, registeredPerStateLaw := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): all elements
#guard (hasExclusiveRight { isLaborOrganization := true, organizedAndExistingInState := true, adoptedLabel := true, registeredPerStateLaw := true } == true)

-- not labor organization (P01): must be union or labor org
#guard (hasExclusiveRight { isLaborOrganization := false, organizedAndExistingInState := true, adoptedLabel := true, registeredPerStateLaw := true } == false)

-- not in this State (P01): organized and existing in this State
#guard (hasExclusiveRight { isLaborOrganization := true, organizedAndExistingInState := false, adoptedLabel := true, registeredPerStateLaw := true } == false)

-- not adopted (P01): adopted and registered
#guard (hasExclusiveRight { isLaborOrganization := true, organizedAndExistingInState := true, adoptedLabel := false, registeredPerStateLaw := true } == false)

-- not registered (P01): adopted and registered
#guard (hasExclusiveRight { isLaborOrganization := true, organizedAndExistingInState := true, adoptedLabel := true, registeredPerStateLaw := false } == false)

-- nothing (P01): no element
#guard (hasExclusiveRight ({} : Case) == false)

-- adopted but neither registered nor in state (P01): missing elements
#guard (hasExclusiveRight { isLaborOrganization := true, adoptedLabel := true } == false)

-- labor org in state, no label (P01): no label adopted or registered
#guard (hasExclusiveRight { isLaborOrganization := true, organizedAndExistingInState := true } == false)

-- registered label, non-union (P01): must be labor org
#guard (hasExclusiveRight { organizedAndExistingInState := true, adoptedLabel := true, registeredPerStateLaw := true } == false)

-- union, label adopted and registered, out of state (P01): must exist in this State
#guard (hasExclusiveRight { isLaborOrganization := true, adoptedLabel := true, registeredPerStateLaw := true } == false)

-- only registered (P01): missing elements
#guard (hasExclusiveRight { registeredPerStateLaw := true } == false)

-- only labor org (P01): missing elements
#guard (hasExclusiveRight { isLaborOrganization := true } == false)

end CaliforniaLaw.LAB.S1014
