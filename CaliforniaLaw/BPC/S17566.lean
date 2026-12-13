/-!
# Business and Professions Code § 17566

Status: **passed**

## The law

Stats. 1953, Ch. 975. In force from between 1953-01-01 and 1955-01-01 (exact day not in files).

**P01** It shall be unlawful for any owner or operator of any establishment within the scope of this article to post or maintain outdoor or outside advertising signs in connection with any such establishment relating to rates which shall have thereon any untrue, misleading, false, or fraudulent representations.
-/

/-!
## Choices made where the text is open

- "Untrue, misleading, false, or fraudulent" are treated as alternatives, covered by one yes/no field. Whether intent or knowledge is required (especially for "fraudulent") is not stated; none is required here.
- The phrase "relating to rates" is read as describing the sign (the sign relates to rates), not the establishment.
- Whether the false representation must itself concern rates, or may be any representation on a rate-related sign, is unclear; read as any representation on the sign.
-/

/-!
## Points a checker marked as unclear or missing

- 'in connection with any such establishment' is merged into isOutdoorAdSign rather than being its own fact. This doesn't change any answer if the user sets the field the way its doc comment describes.
-/

namespace CaliforniaLaw.BPC.S17566

/-- Facts about an outdoor sign at an establishment. -/
structure Case where
  /-- The person is an owner or operator of the establishment (P01). -/
  isOwnerOrOperator : Bool := false
  /-- The establishment is within the scope of this article (P01). -/
  establishmentInScope : Bool := false
  /-- The sign is an outdoor or outside advertising sign in connection with the establishment (P01). -/
  isOutdoorAdSign : Bool := false
  /-- The sign relates to rates (P01). -/
  relatesToRates : Bool := false
  /-- The person posted or maintained the sign (P01). -/
  postedOrMaintained : Bool := false
  /-- The sign carries a representation that is untrue, misleading, false, or fraudulent (P01). -/
  hasFalseOrMisleadingRepresentation : Bool := false
  deriving DecidableEq, Repr

/-- True if the person's posting or maintaining of the sign is unlawful under this section (P01).
Does NOT cover penalties or other laws. -/
-- P01: "It shall be unlawful for any owner or operator of any establishment within the scope of this
-- article to post or maintain outdoor or outside advertising signs in connection with any such
-- establishment relating to rates which shall have thereon any untrue, misleading, false, or
-- fraudulent representations."
-- All six conditions must hold; the four adjectives are alternatives, covered by one field.
def isUnlawful (c : Case) : Bool :=
  c.isOwnerOrOperator && c.establishmentInScope && c.isOutdoorAdSign && c.relatesToRates
  && c.postedOrMaintained && c.hasFalseOrMisleadingRepresentation

#guard isUnlawful {} = false
#guard isUnlawful { isOwnerOrOperator := true, establishmentInScope := true, isOutdoorAdSign := true,relatesToRates := true, postedOrMaintained := true, hasFalseOrMisleadingRepresentation := true } = true
#guard isUnlawful { establishmentInScope := true, isOutdoorAdSign := true,relatesToRates := true, postedOrMaintained := true, hasFalseOrMisleadingRepresentation := true } = false
#guard isUnlawful { isOwnerOrOperator := true, isOutdoorAdSign := true,relatesToRates := true, postedOrMaintained := true, hasFalseOrMisleadingRepresentation := true } = false
#guard isUnlawful { isOwnerOrOperator := true, establishmentInScope := true,relatesToRates := true, postedOrMaintained := true, hasFalseOrMisleadingRepresentation := true } = false
#guard isUnlawful { isOwnerOrOperator := true, establishmentInScope := true, isOutdoorAdSign := true,postedOrMaintained := true, hasFalseOrMisleadingRepresentation := true } = false
#guard isUnlawful { isOwnerOrOperator := true, establishmentInScope := true, isOutdoorAdSign := true,relatesToRates := true, hasFalseOrMisleadingRepresentation := true } = false
#guard isUnlawful { isOwnerOrOperator := true, establishmentInScope := true, isOutdoorAdSign := true,relatesToRates := true, postedOrMaintained := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements (P01): every element met
#guard (isUnlawful { isOwnerOrOperator := true, establishmentInScope := true, isOutdoorAdSign := true, relatesToRates := true, postedOrMaintained := true, hasFalseOrMisleadingRepresentation := true } == true)

-- not owner or operator (P01): applies to owner or operator
#guard (isUnlawful { isOwnerOrOperator := false, establishmentInScope := true, isOutdoorAdSign := true, relatesToRates := true, postedOrMaintained := true, hasFalseOrMisleadingRepresentation := true } == false)

-- establishment out of scope (P01): establishment within the article
#guard (isUnlawful { isOwnerOrOperator := true, establishmentInScope := false, isOutdoorAdSign := true, relatesToRates := true, postedOrMaintained := true, hasFalseOrMisleadingRepresentation := true } == false)

-- indoor sign (P01): outdoor or outside signs only
#guard (isUnlawful { isOwnerOrOperator := true, establishmentInScope := true, isOutdoorAdSign := false, relatesToRates := true, postedOrMaintained := true, hasFalseOrMisleadingRepresentation := true } == false)

-- not about rates (P01): signs relating to rates
#guard (isUnlawful { isOwnerOrOperator := true, establishmentInScope := true, isOutdoorAdSign := true, relatesToRates := false, postedOrMaintained := true, hasFalseOrMisleadingRepresentation := true } == false)

-- not posted or maintained (P01): must post or maintain
#guard (isUnlawful { isOwnerOrOperator := true, establishmentInScope := true, isOutdoorAdSign := true, relatesToRates := true, postedOrMaintained := false, hasFalseOrMisleadingRepresentation := true } == false)

-- truthful sign (P01): no untrue representation
#guard (isUnlawful { isOwnerOrOperator := true, establishmentInScope := true, isOutdoorAdSign := true, relatesToRates := true, postedOrMaintained := true, hasFalseOrMisleadingRepresentation := false } == false)

-- nothing (P01): no elements
#guard (isUnlawful {} == false)

-- false sign but not owner and indoor (P01): two elements missing
#guard (isUnlawful { isOwnerOrOperator := false, establishmentInScope := true, isOutdoorAdSign := false, relatesToRates := true, postedOrMaintained := true, hasFalseOrMisleadingRepresentation := true } == false)

-- only false representation (P01): other elements missing
#guard (isUnlawful { hasFalseOrMisleadingRepresentation := true } == false)

-- truthful, not about rates (P01): neither rates nor false
#guard (isUnlawful { isOwnerOrOperator := true, establishmentInScope := true, isOutdoorAdSign := true, relatesToRates := false, postedOrMaintained := true, hasFalseOrMisleadingRepresentation := false } == false)

-- all but scope and posting (P01): elements missing
#guard (isUnlawful { isOwnerOrOperator := true, establishmentInScope := false, isOutdoorAdSign := true, relatesToRates := true, postedOrMaintained := false, hasFalseOrMisleadingRepresentation := true } == false)

end CaliforniaLaw.BPC.S17566
