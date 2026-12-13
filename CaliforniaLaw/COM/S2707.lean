/-!
# Commercial Code § 2707

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) A “person in the position of a seller” includes as against a principal an agent who has paid or become responsible for the price of goods on behalf of his principal or anyone who otherwise holds a security interest or other right in goods similar to that of a seller.

**P02** (2) A person in the position of a seller may as provided in this division withhold or stop delivery (Section 2705) and resell (Section 2706) and recover incidental damages (Section 2710).
-/

/-!
## Choices made where the text is open

- Does "as against a principal" also limit the "anyone who otherwise holds a security interest" limb? I read it as limiting only the agent limb.
- The definition says "includes", so it is not strictly exhaustive; cases returning false assume the listed categories are the only ones the function models.
-/

/-!
## Points a checker marked as unclear or missing

- whether 'as against a principal' also qualifies the security-interest limb; the code reads it as attaching to the agent limb only, a fair reading of the sentence structure.
- 'includes' is non-exhaustive (an actual seller is presumably also in that position); the Case has no field for an actual seller, so inPositionOfSeller cannot express that. This section only defines the included categories, so no counterexample within the given facts.
-/

namespace CaliforniaLaw.COM.S2707

/-- Facts about a person claiming to be in the position of a seller (COM 2707). -/
structure Case where
  /-- The person is an agent who has paid or become responsible for the price of goods on behalf of a principal (P01). -/
  isAgentWhoPaidOrResponsible : Bool := false
  /-- The question is asked as against that principal (P01). -/
  claimAgainstPrincipal : Bool := false
  /-- The person otherwise holds a security interest or other right in goods similar to that of a seller (P01). -/
  holdsSecurityInterestOrSimilarRight : Bool := false
  deriving DecidableEq, Repr

/-- True if the person is a "person in the position of a seller", and so may withhold or stop delivery, resell, and recover incidental damages as provided in the division. Does NOT cover the conditions of those remedies. -/
-- "A 'person in the position of a seller' includes as against a principal an agent who has paid
-- or become responsible for the price of goods on behalf of his principal or anyone who otherwise
-- holds a security interest or other right in goods similar to that of a seller."
-- Reading: "as against a principal" attaches to the agent limb only; the security-interest limb
-- stands alone.
def inPositionOfSeller (c : Case) : Bool :=
  (c.isAgentWhoPaidOrResponsible && c.claimAgainstPrincipal)
    || c.holdsSecurityInterestOrSimilarRight

#guard inPositionOfSeller { isAgentWhoPaidOrResponsible := true, claimAgainstPrincipal := true } == true
#guard inPositionOfSeller { isAgentWhoPaidOrResponsible := true } == false
#guard inPositionOfSeller { claimAgainstPrincipal := true } == false
#guard inPositionOfSeller { holdsSecurityInterestOrSimilarRight := true } == true
#guard inPositionOfSeller { holdsSecurityInterestOrSimilarRight := true, claimAgainstPrincipal := true } == true
#guard inPositionOfSeller { holdsSecurityInterestOrSimilarRight := true, isAgentWhoPaidOrResponsible := true } == true
#guard inPositionOfSeller {} == false
#guard inPositionOfSeller { isAgentWhoPaidOrResponsible := true, claimAgainstPrincipal := true, holdsSecurityInterestOrSimilarRight := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- agent who paid, against principal (P01): includes as against a principal an agent who paid
#guard (inPositionOfSeller {isAgentWhoPaidOrResponsible := true, claimAgainstPrincipal := true} == true)

-- security interest holder (P01): anyone holding a security interest similar to a seller
#guard (inPositionOfSeller {holdsSecurityInterestOrSimilarRight := true} == true)

-- nothing (P01): no listed category
#guard (inPositionOfSeller {} == false)

-- agent who paid, not against principal (P01): agent category is only as against a principal
#guard (inPositionOfSeller {isAgentWhoPaidOrResponsible := true, claimAgainstPrincipal := false} == false)

-- against principal but not an agent who paid (P01): agent must have paid or become responsible
#guard (inPositionOfSeller {isAgentWhoPaidOrResponsible := false, claimAgainstPrincipal := true} == false)

-- agent not against principal but holds security interest (P01): security interest branch
#guard (inPositionOfSeller {isAgentWhoPaidOrResponsible := true, claimAgainstPrincipal := false, holdsSecurityInterestOrSimilarRight := true} == true)

-- against principal and security interest (P01): security interest branch
#guard (inPositionOfSeller {claimAgainstPrincipal := true, holdsSecurityInterestOrSimilarRight := true} == true)

-- all three (P01): both branches
#guard (inPositionOfSeller {isAgentWhoPaidOrResponsible := true, claimAgainstPrincipal := true, holdsSecurityInterestOrSimilarRight := true} == true)

-- agent against principal also without security interest stated explicitly (P01 P02): agent branch alone suffices
#guard (inPositionOfSeller {isAgentWhoPaidOrResponsible := true, claimAgainstPrincipal := true, holdsSecurityInterestOrSimilarRight := false} == true)

-- all explicitly false (P01): no category
#guard (inPositionOfSeller {isAgentWhoPaidOrResponsible := false, claimAgainstPrincipal := false, holdsSecurityInterestOrSimilarRight := false} == false)

-- adding security interest to non-qualifying agent changes result (P01): the second branch alone qualifies
#guard ((inPositionOfSeller {isAgentWhoPaidOrResponsible := true} == false) && (inPositionOfSeller {isAgentWhoPaidOrResponsible := true, holdsSecurityInterestOrSimilarRight := true} == true))

-- against-principal alone vs with paying agent (P01): both agent facts needed
#guard ((inPositionOfSeller {claimAgainstPrincipal := true} == false) && (inPositionOfSeller {claimAgainstPrincipal := true, isAgentWhoPaidOrResponsible := true} == true))

end CaliforniaLaw.COM.S2707
