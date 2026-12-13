/-!
# Labor Code § 1165.2

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** For the purpose of this part, the superior court shall have jurisdiction over a labor organization in this state if such organization maintains its principal office in this state, or if its duly authorized officers or agents are engaged in representing or acting for employee members.
-/

/-!
## Choices made where the text is open

- Must the officers or agents act for members inside California? The text does not say so; the header says the place is not limited, so I did not limit it.
-/

/-!
## Points a checker marked as unclear or missing

- 'a labor organization in this state' could add a requirement that the organization itself is in California, or could just describe the court's reach. The code does not add it, and an organization whose officers or agents act for members is treated as within reach. That is a fair reading.
-/

namespace CaliforniaLaw.LAB.S1165_2

/-- Facts about a labor organization (P01). -/
structure Case where
  /-- The labor organization maintains its principal office in California (P01). -/
  principalOfficeInState : Bool := false
  /-- The organization's duly authorized officers or agents are engaged in representing or acting for employee members (P01). The place where they act is not limited by the section's text. -/
  officersOrAgentsActingForMembers : Bool := false
  deriving DecidableEq, Repr

/-- True if the California superior court has jurisdiction over the labor organization under this section (P01). It does NOT cover other bases of jurisdiction or what the court may do. -/
/- "the superior court shall have jurisdiction over a labor organization in this state if such
   organization maintains its principal office in this state, or if its duly authorized officers or
   agents are engaged in representing or acting for employee members."
   Plainest reading: either condition alone is enough ("or"). -/
def superiorCourtHasJurisdiction (c : Case) : Bool :=
  c.principalOfficeInState || c.officersOrAgentsActingForMembers

#guard superiorCourtHasJurisdiction { principalOfficeInState := true } = true
#guard superiorCourtHasJurisdiction { officersOrAgentsActingForMembers := true } = true
#guard superiorCourtHasJurisdiction { principalOfficeInState := true, officersOrAgentsActingForMembers := true } = true
#guard superiorCourtHasJurisdiction {} = false
#guard superiorCourtHasJurisdiction { principalOfficeInState := false, officersOrAgentsActingForMembers := false } = false
#guard superiorCourtHasJurisdiction { principalOfficeInState := false, officersOrAgentsActingForMembers := true } = true
#guard superiorCourtHasJurisdiction { principalOfficeInState := true, officersOrAgentsActingForMembers := false } = true
#guard (superiorCourtHasJurisdiction {} == false) = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- principal office only (P01): first alternative
#guard (superiorCourtHasJurisdiction { principalOfficeInState := true, officersOrAgentsActingForMembers := false } == true)

-- agents acting only (P01): second alternative
#guard (superiorCourtHasJurisdiction { principalOfficeInState := false, officersOrAgentsActingForMembers := true } == true)

-- both (P01): either suffices
#guard (superiorCourtHasJurisdiction { principalOfficeInState := true, officersOrAgentsActingForMembers := true } == true)

-- neither (P01): no basis
#guard (superiorCourtHasJurisdiction { principalOfficeInState := false, officersOrAgentsActingForMembers := false } == false)

-- default facts (P01): both false by default
#guard (superiorCourtHasJurisdiction {} == false)

-- principal office only, field set alone (P01): first alternative
#guard (superiorCourtHasJurisdiction { principalOfficeInState := true } == true)

-- agents only, field set alone (P01): second alternative
#guard (superiorCourtHasJurisdiction { officersOrAgentsActingForMembers := true } == true)

-- neither, via decide (P01): no basis
#guard (decide (superiorCourtHasJurisdiction { principalOfficeInState := false, officersOrAgentsActingForMembers := false } = false))

-- both, via decide (P01): either suffices
#guard (decide (superiorCourtHasJurisdiction { principalOfficeInState := true, officersOrAgentsActingForMembers := true } = true))

-- office only, negated (P01): first alternative
#guard ((!(superiorCourtHasJurisdiction { principalOfficeInState := true, officersOrAgentsActingForMembers := false })) == false)

-- agents only, via decide (P01): second alternative
#guard (decide (superiorCourtHasJurisdiction { principalOfficeInState := false, officersOrAgentsActingForMembers := true } = true))

-- neither, negated (P01): no basis
#guard ((!(superiorCourtHasJurisdiction { principalOfficeInState := false, officersOrAgentsActingForMembers := false })) == true)

end CaliforniaLaw.LAB.S1165_2
