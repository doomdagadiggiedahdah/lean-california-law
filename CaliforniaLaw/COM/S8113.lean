/-!
# Commercial Code § 8113

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** A contract or modification of a contract for the sale or purchase of a security is enforceable whether or not there is a writing signed or record authenticated by a party against whom enforcement is sought, even if the contract or modification is not capable of performance within one year of its making.
-/

/-!
## Choices made where the text is open

- The function returns false when the contract is not for a security; that only means this section does not apply, not that the contract is unenforceable.
-/

namespace CaliforniaLaw.COM.S8113

/-- Facts about one contract (P01). -/
structure Case where
  /-- The contract or modification is for the sale or purchase of a security (P01). -/
  isSecurityContract : Bool := true
  /-- There is a writing signed or record authenticated by the party against whom enforcement is sought (P01). -/
  hasSignedWriting : Bool := false
  /-- The contract or modification can be performed within one year of its making (P01). -/
  performableWithinYear : Bool := true
  deriving DecidableEq, Repr

/-- True if the contract is enforceable without regard to any writing or one-year requirement (P01), which applies when it is a contract or modification for sale or purchase of a security. False when the section does not apply. Does NOT cover other defenses such as fraud or lack of consideration. -/
/- P01: "A contract or modification of a contract for the sale or purchase of a security is enforceable whether
   or not there is a writing signed or record authenticated by a party against whom enforcement is sought,
   even if the contract or modification is not capable of performance within one year of its making."
   Writing and one-year facts do not matter; only that it is a security contract. -/
def enforceableDespiteNoWriting (c : Case) : Bool := c.isSecurityContract

#guard enforceableDespiteNoWriting {} = true
#guard enforceableDespiteNoWriting { hasSignedWriting := true } = true
#guard enforceableDespiteNoWriting { hasSignedWriting := false } = true
#guard enforceableDespiteNoWriting { performableWithinYear := false } = true
#guard enforceableDespiteNoWriting { performableWithinYear := false, hasSignedWriting := true } = true
#guard enforceableDespiteNoWriting { isSecurityContract := false } = false
#guard enforceableDespiteNoWriting { isSecurityContract := false, hasSignedWriting := true } = false
#guard enforceableDespiteNoWriting { isSecurityContract := false, performableWithinYear := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- defaults (P01): security contract, no writing: enforceable
#guard (enforceableDespiteNoWriting {} == true)

-- security no writing performable (P01): whether or not there is a writing
#guard (enforceableDespiteNoWriting {isSecurityContract := true, hasSignedWriting := false, performableWithinYear := true} == true)

-- security no writing not within year (P01): even if not performable within one year
#guard (enforceableDespiteNoWriting {isSecurityContract := true, hasSignedWriting := false, performableWithinYear := false} == true)

-- security writing performable (P01): whether or not there is a writing
#guard (enforceableDespiteNoWriting {isSecurityContract := true, hasSignedWriting := true, performableWithinYear := true} == true)

-- security writing not within year (P01): both conditions irrelevant
#guard (enforceableDespiteNoWriting {isSecurityContract := true, hasSignedWriting := true, performableWithinYear := false} == true)

-- non-security no writing performable (P01): section does not apply
#guard (enforceableDespiteNoWriting {isSecurityContract := false, hasSignedWriting := false, performableWithinYear := true} == false)

-- non-security no writing not within year (P01): section does not apply
#guard (enforceableDespiteNoWriting {isSecurityContract := false, hasSignedWriting := false, performableWithinYear := false} == false)

-- non-security writing performable (P01): section does not apply
#guard (enforceableDespiteNoWriting {isSecurityContract := false, hasSignedWriting := true, performableWithinYear := true} == false)

-- non-security writing not within year (P01): section does not apply
#guard (enforceableDespiteNoWriting {isSecurityContract := false, hasSignedWriting := true, performableWithinYear := false} == false)

-- only non-security set (P01): section does not apply
#guard (enforceableDespiteNoWriting {isSecurityContract := false} == false)

-- only writing set (P01): security contract by default
#guard (enforceableDespiteNoWriting {hasSignedWriting := true} == true)

-- only not within year set (P01): one-year rule does not matter for securities
#guard (enforceableDespiteNoWriting {performableWithinYear := false} == true)

end CaliforniaLaw.COM.S8113
