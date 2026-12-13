/-!
# Code of Civil Procedure § 405.4

Status: **passed**

## The law

Stats. 1992, Ch. 883, Sec. 2 (AB 3620, 1991-92 session). In force from 1993-01-01.

**P01** “Real property claim” means the cause or causes of action in a pleading which would, if meritorious, affect (a) title to, or the right to possession of, specific real property or (b) the use of an easement identified in the pleading, other than an easement obtained pursuant to statute by any regulated public utility.
-/

/-!
## Choices made where the text is open

- "other than an easement obtained pursuant to statute by any regulated public utility" could attach to the easement only (my reading) or to the whole of (a) and (b). I applied it to the easement only.
- Whether a claim "affects" title or possession is a legal judgment taken from the header facts.
-/

/-!
## Points a checker marked as unclear or missing

- 'specific' real property and 'identified in the pleading' are not separate facts; they are folded into the meaning of affectsTitle/affectsPossession/affectsEasementUse. A claim about unspecified property or an unidentified easement can only be expressed by setting those flags false.
- utilityStatutoryEasement is one combined flag, so 'obtained by statute by a non-utility' or 'held by a regulated utility but not by statute' must be encoded as false. That is correct if the user encodes it carefully, but the two conditions cannot be stated separately.
-/

namespace CaliforniaLaw.CCP.S405_4

/-- Facts about a cause of action in a pleading (CCP 405.4). -/
structure Case where
  /-- The cause of action, if meritorious, would affect title to specific real property (P01 a). -/
  affectsTitle : Bool := false
  /-- It would affect the right to possession of specific real property (P01 a). -/
  affectsPossession : Bool := false
  /-- It would affect the use of an easement identified in the pleading (P01 b). -/
  affectsEasementUse : Bool := false
  /-- That easement was obtained pursuant to statute by a regulated public utility (P01 b). -/
  utilityStatutoryEasement : Bool := false
  deriving DecidableEq, Repr

/-- True if the cause of action is a "real property claim" (P01). -/
-- "would, if meritorious, affect (a) title to, or the right to possession of, specific real
-- property or (b) the use of an easement identified in the pleading, other than an easement
-- obtained pursuant to statute by any regulated public utility."
-- Plainest reading: the "other than" exclusion attaches only to the easement limb (b).
def isRealPropertyClaim (c : Case) : Bool :=
  c.affectsTitle || c.affectsPossession || (c.affectsEasementUse && !c.utilityStatutoryEasement)

#guard isRealPropertyClaim { affectsTitle := true } == true
#guard isRealPropertyClaim { affectsPossession := true } == true
#guard isRealPropertyClaim { affectsEasementUse := true } == true
#guard isRealPropertyClaim { affectsEasementUse := true, utilityStatutoryEasement := true } == false
#guard isRealPropertyClaim { affectsTitle := true, utilityStatutoryEasement := true } == true
#guard isRealPropertyClaim { affectsTitle := true, affectsEasementUse := true, utilityStatutoryEasement := true } == true
#guard isRealPropertyClaim { utilityStatutoryEasement := true } == false
#guard isRealPropertyClaim {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing affected (P01): affects neither title, possession, nor easement use
#guard (isRealPropertyClaim {} == false)

-- title only (P01): (a) title to specific real property
#guard (isRealPropertyClaim {affectsTitle := true} == true)

-- possession only (P01): (a) right to possession
#guard (isRealPropertyClaim {affectsPossession := true} == true)

-- title and possession (P01): (a) both branches
#guard (isRealPropertyClaim {affectsTitle := true, affectsPossession := true} == true)

-- private easement use (P01): (b) use of an identified easement, not a utility statutory one
#guard (isRealPropertyClaim {affectsEasementUse := true} == true)

-- utility statutory easement only (P01): (b) excludes easement obtained pursuant to statute by regulated public utility
#guard (isRealPropertyClaim {affectsEasementUse := true, utilityStatutoryEasement := true} == false)

-- utility flag without easement use (P01): nothing in (a) or (b) is affected
#guard (isRealPropertyClaim {utilityStatutoryEasement := true} == false)

-- title plus utility easement (P01): exception only limits (b); (a) title still qualifies
#guard (isRealPropertyClaim {affectsTitle := true, affectsEasementUse := true, utilityStatutoryEasement := true} == true)

-- possession plus utility easement (P01): exception only limits (b); (a) possession still qualifies
#guard (isRealPropertyClaim {affectsPossession := true, affectsEasementUse := true, utilityStatutoryEasement := true} == true)

-- title plus private easement (P01): both (a) and (b)
#guard (isRealPropertyClaim {affectsTitle := true, affectsEasementUse := true} == true)

-- possession with utility flag no easement (P01): (a) possession
#guard (isRealPropertyClaim {affectsPossession := true, utilityStatutoryEasement := true} == true)

-- title with utility flag no easement (P01): (a) title
#guard (isRealPropertyClaim {affectsTitle := true, utilityStatutoryEasement := true} == true)

-- all true (P01): (a) satisfied regardless of utility exception
#guard (isRealPropertyClaim {affectsTitle := true, affectsPossession := true, affectsEasementUse := true, utilityStatutoryEasement := true} == true)

-- possession and private easement (P01): (a) and (b)
#guard (isRealPropertyClaim {affectsPossession := true, affectsEasementUse := true} == true)

end CaliforniaLaw.CCP.S405_4
