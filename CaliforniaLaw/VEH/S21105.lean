/-!
# Vehicle Code § 21105

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** No rule or regulation adopted under Sections 21100 or 21101 shall be effective as to boundary line streets where portions thereof are within different jurisdictions unless all authorities having jurisdiction of such portions of the street concerned have approved the same.
-/

/-!
## Choices made where the text is open

- The header gives approvals per authority; an empty list counts as all approved. If a boundary street has no listed authorities, a person should confirm the facts are complete.
- The section says "ineffective unless approved"; I model only the negative case and leave effectiveness otherwise to other law (returns true).
- A boundary street with an empty approvals list (no authorities listed): the header treats it as all approved, but a street in different jurisdictions must have at least two authorities, so the words do not settle it; left out.
-/

/-!
## Points a checker marked as unclear or missing

- An empty approvals list on a boundary street in different jurisdictions is treated as 'all approved' (effective). Such a street necessarily has authorities, so the case is not realistic, but the code takes the vacuous-truth reading.
-/

namespace CaliforniaLaw.VEH.S21105

/-- Facts about one rule or regulation and one street. -/
structure Case where
  /-- The rule or regulation was adopted under Section 21100 or 21101 (P01). -/
  adoptedUnder21100or21101 : Bool := true
  /-- The street is a boundary line street with portions in different jurisdictions (P01). -/
  boundaryStreetInDifferentJurisdictions : Bool := false
  /-- One entry per authority having jurisdiction of a portion of the street: true if that authority approved the rule (P01). -/
  approvals : List Bool := []
  deriving DecidableEq, Repr

/-- Whether the rule is effective as to the street so far as this section is concerned: false only when the rule was adopted under 21100/21101, the street is such a boundary street, and not every authority approved (an empty list counts as all approved). Does NOT cover validity under any other law. -/
-- "No rule or regulation adopted under Sections 21100 or 21101 shall be effective as to boundary line streets where portions thereof are within different jurisdictions unless all authorities having jurisdiction of such portions of the street concerned have approved the same."
def ruleEffective (c : Case) : Bool :=
  !(c.adoptedUnder21100or21101 && c.boundaryStreetInDifferentJurisdictions &&
    !(c.approvals.all (fun b => b)))

#guard ruleEffective {} == true
#guard ruleEffective { boundaryStreetInDifferentJurisdictions := true } == true
#guard ruleEffective { boundaryStreetInDifferentJurisdictions := true, approvals := [true, true] } == true
#guard ruleEffective { boundaryStreetInDifferentJurisdictions := true, approvals := [true, false] } == false
#guard ruleEffective { boundaryStreetInDifferentJurisdictions := true, approvals := [false] } == false
#guard ruleEffective { boundaryStreetInDifferentJurisdictions := true, approvals := [true] } == true
#guard ruleEffective { adoptedUnder21100or21101 := false, boundaryStreetInDifferentJurisdictions := true, approvals := [false] } == true
#guard ruleEffective { approvals := [false] } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Ordinary street (P01): not a boundary street
#guard (ruleEffective {} == true)

-- Boundary street, both approve (P01): all authorities approved
#guard (ruleEffective {boundaryStreetInDifferentJurisdictions := true, approvals := [true, true]} == true)

-- Boundary street, one of two refuses (P01): not all approved
#guard (ruleEffective {boundaryStreetInDifferentJurisdictions := true, approvals := [true, false]} == false)

-- Boundary street, first refuses (P01): not all approved
#guard (ruleEffective {boundaryStreetInDifferentJurisdictions := true, approvals := [false, true]} == false)

-- Boundary street, none approve (P01): not all approved
#guard (ruleEffective {boundaryStreetInDifferentJurisdictions := true, approvals := [false, false]} == false)

-- Boundary street, three all approve (P01): all approved
#guard (ruleEffective {boundaryStreetInDifferentJurisdictions := true, approvals := [true, true, true]} == true)

-- Boundary street, three, last refuses (P01): one refused
#guard (ruleEffective {boundaryStreetInDifferentJurisdictions := true, approvals := [true, true, false]} == false)

-- Not adopted under 21100/21101, refusals (P01): section covers only rules under 21100/21101
#guard (ruleEffective {adoptedUnder21100or21101 := false, boundaryStreetInDifferentJurisdictions := true, approvals := [true, false]} == true)

-- Not adopted under, all refuse (P01): section does not apply
#guard (ruleEffective {adoptedUnder21100or21101 := false, boundaryStreetInDifferentJurisdictions := true, approvals := [false, false]} == true)

-- Not boundary street, refusal listed (P01): not a boundary street in different jurisdictions
#guard (ruleEffective {boundaryStreetInDifferentJurisdictions := false, approvals := [false, false]} == true)

-- Neither condition (P01): section does not apply
#guard (ruleEffective {adoptedUnder21100or21101 := false} == true)

-- Boundary street, four, one middle refuses (P01): not all approved
#guard (ruleEffective {boundaryStreetInDifferentJurisdictions := true, approvals := [true, false, true, true]} == false)

end CaliforniaLaw.VEH.S21105
