/-!
# Commercial Code § 7506

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** The transferee of a negotiable tangible document of title has a specifically enforceable right to have its transferor supply any necessary indorsement, but the transfer becomes a negotiation only as of the time the indorsement is supplied.
-/

/-!
## Choices made where the text is open

- P01: if no indorsement is needed, the transfer is presumably a negotiation from the time of transfer, but the header has no transfer time. I return none. A transfer-time fact may be missing from the header.
- P01: the right is modelled as existing whenever the document is negotiable and tangible and an indorsement is needed, even after it has been supplied. Please confirm.
- P01: "any necessary indorsement" does not say who decides what is necessary; taken as given by the header fact.
- Whether the transferee still "has" the enforceable right once the indorsement has already been supplied.
- When no indorsement is needed: whether the transfer is a negotiation and at what time (no time is given in the facts).
-/

/-!
## Points a checker marked as unclear or missing

- when no indorsement is needed, negotiationTime returns none. The section does not address that case, so this is a gap in scope, not a wrong answer.
-/

namespace CaliforniaLaw.COM.S7506

/-- Facts about a transfer of a negotiable tangible document of title (P01). -/
structure Case where
  /-- The document is a negotiable tangible document of title (P01). -/
  isNegotiableTangibleDocument : Bool := true
  /-- The transfer to the transferee is a transfer of the document that lacks a necessary indorsement (P01). -/
  indorsementNeeded : Bool := true
  /-- Minute (on any fixed clock) at which the transferor supplied the necessary indorsement; none if it has not been supplied (P01). -/
  indorsementSuppliedAt : Option Nat := none
  deriving DecidableEq, Repr

/-- Whether the transferee has a specifically enforceable right to have the transferor supply the necessary indorsement (P01). Does not cover remedies or damages. -/
/- P01: "The transferee of a negotiable tangible document of title has a specifically enforceable right to have its
   transferor supply any necessary indorsement..." -/
def hasEnforceableRight (c : Case) : Bool :=
  c.isNegotiableTangibleDocument && c.indorsementNeeded

/-- The minute at which the transfer becomes a negotiation (the minute the indorsement is supplied); none if it is not (yet) a negotiation. Does not cover rights of purchasers. -/
/- P01: "...but the transfer becomes a negotiation only as of the time the indorsement is supplied."
   Where no indorsement is needed the header gives no transfer time, so the result is none. -/
def negotiationTime (c : Case) : Option Nat :=
  if c.isNegotiableTangibleDocument && c.indorsementNeeded then c.indorsementSuppliedAt else none

#guard hasEnforceableRight {} == true
#guard hasEnforceableRight { isNegotiableTangibleDocument := false } == false
#guard hasEnforceableRight { indorsementNeeded := false } == false
#guard negotiationTime {} == none
#guard negotiationTime { indorsementSuppliedAt := some 30 } == some 30
#guard negotiationTime { indorsementSuppliedAt := some 0 } == some 0
#guard negotiationTime { isNegotiableTangibleDocument := false, indorsementSuppliedAt := some 30 } == none
#guard negotiationTime { indorsementNeeded := false, indorsementSuppliedAt := some 30 } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- missing indorsement (P01): right to have transferor supply it
#guard (hasEnforceableRight {} == true)

-- not negotiable tangible (P01): only negotiable tangible documents
#guard (hasEnforceableRight {isNegotiableTangibleDocument := false} == false)

-- not negotiable tangible, no indorsement needed (P01): outside section
#guard (hasEnforceableRight {isNegotiableTangibleDocument := false, indorsementNeeded := false} == false)

-- no necessary indorsement lacking (P01): nothing necessary to supply
#guard (hasEnforceableRight {indorsementNeeded := false} == false)

-- not yet supplied (P01): negotiation only when indorsement supplied
#guard (negotiationTime {} == (none : Option Nat))

-- supplied at minute 30 (P01): negotiation as of that time
#guard (negotiationTime {indorsementSuppliedAt := some 30} == some 30)

-- supplied at minute 0 (P01): negotiation as of that time
#guard (negotiationTime {indorsementSuppliedAt := some 0} == some 0)

-- supplied at minute 1440 (P01): not earlier
#guard (negotiationTime {indorsementSuppliedAt := some 1440} == some 1440)

-- supplied at 1441 not 1440 (P01): not backdated
#guard ((negotiationTime {indorsementSuppliedAt := some 1441} == some 1440) == false)

-- supplied at large minute (P01): time of supply
#guard (negotiationTime {indorsementSuppliedAt := some 100000} == some 100000)

-- not negotiable, never supplied (P01): no negotiation
#guard (negotiationTime {isNegotiableTangibleDocument := false} == (none : Option Nat))

-- not negotiable, supplied (P01): a non-negotiable document is not negotiated
#guard (negotiationTime {isNegotiableTangibleDocument := false, indorsementSuppliedAt := some 30} == (none : Option Nat))

end CaliforniaLaw.COM.S7506
