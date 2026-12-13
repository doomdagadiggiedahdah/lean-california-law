/-!
# Code of Civil Procedure § 482.120

Status: **passed**

## The law

Stats. 1976, Ch. 437. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** If the court determines at the hearing on issuance of a writ of attachment under this title that the value of the defendant’s interest in the property described in the plaintiff’s application clearly exceeds the amount necessary to satisfy the amount to be secured by the attachment, the court may direct the order of levy on the property described in the writ or restrict the amount of the property to be levied upon.
-/

/-!
## Choices made where the text is open

- What counts as the value "clearly" exceeding the amount needed is left to the court. I use the header's yes/no finding.
-/

namespace CaliforniaLaw.CCP.S482_120

/-- Facts about a hearing on issuance of a writ of attachment. -/
structure Case where
  /-- P01: the court is at the hearing on issuance of a writ of attachment under this title. -/
  atIssuanceHearing : Bool := false
  /-- P01: the court determines that the value of the defendant's interest in the property described in the application CLEARLY exceeds the amount necessary to satisfy the amount to be secured (a court finding, one yes/no). -/
  courtFindsValueClearlyExceeds : Bool := false
  deriving DecidableEq, Repr

/-- True when the court may direct the order of levy on the property in the writ or restrict the amount of property levied upon (P01). Does NOT say whether the court actually does so. -/
-- "If the court determines at the hearing on issuance of a writ of attachment ... that the value of
-- the defendant's interest in the property ... clearly exceeds the amount necessary to satisfy the
-- amount to be secured ..., the court may direct the order of levy ... or restrict the amount of
-- the property to be levied upon."
def courtMayControlLevy (c : Case) : Bool :=
  c.atIssuanceHearing && c.courtFindsValueClearlyExceeds

#guard courtMayControlLevy { atIssuanceHearing := true, courtFindsValueClearlyExceeds := true } = true
#guard courtMayControlLevy { atIssuanceHearing := true, courtFindsValueClearlyExceeds := false } = false
#guard courtMayControlLevy { atIssuanceHearing := false, courtFindsValueClearlyExceeds := true } = false
#guard courtMayControlLevy { } = false
#guard courtMayControlLevy { atIssuanceHearing := false, courtFindsValueClearlyExceeds := false } = false
#guard courtMayControlLevy { courtFindsValueClearlyExceeds := true } = false
#guard courtMayControlLevy { atIssuanceHearing := true } = false
#guard (courtMayControlLevy { atIssuanceHearing := true, courtFindsValueClearlyExceeds := true } && !courtMayControlLevy { }) = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Hearing and finding (P01): both conditions met
#guard (courtMayControlLevy {atIssuanceHearing := true, courtFindsValueClearlyExceeds := true} == true)

-- Hearing, no finding (P01): value must clearly exceed
#guard (courtMayControlLevy {atIssuanceHearing := true, courtFindsValueClearlyExceeds := false} == false)

-- Finding, not at issuance hearing (P01): power arises at hearing on issuance
#guard (courtMayControlLevy {atIssuanceHearing := false, courtFindsValueClearlyExceeds := true} == false)

-- Neither (P01): no condition met
#guard (courtMayControlLevy {atIssuanceHearing := false, courtFindsValueClearlyExceeds := false} == false)

-- Defaults (P01): defaults are both false
#guard (courtMayControlLevy {} == false)

-- Hearing only, finding left default (P01): no clearly-exceeds finding
#guard (courtMayControlLevy {atIssuanceHearing := true} == false)

-- Finding only, hearing left default (P01): not at issuance hearing
#guard (courtMayControlLevy {courtFindsValueClearlyExceeds := true} == false)

-- Both true, negated check (P01): court may direct order of levy or restrict amount
#guard (!(courtMayControlLevy {atIssuanceHearing := true, courtFindsValueClearlyExceeds := true}) == false)

-- Both true via decide (P01): both conditions met, field order swapped
#guard (decide (courtMayControlLevy {courtFindsValueClearlyExceeds := true, atIssuanceHearing := true} = true))

-- Hearing, no finding via decide (P01): value not shown to clearly exceed
#guard (decide (courtMayControlLevy {atIssuanceHearing := true, courtFindsValueClearlyExceeds := false} = false))

-- Finding without hearing via decide (P01): outside the issuance hearing
#guard (decide (courtMayControlLevy {courtFindsValueClearlyExceeds := true, atIssuanceHearing := false} = false))

-- Neither via decide (P01): no condition met
#guard (decide (courtMayControlLevy {atIssuanceHearing := false} = false))

end CaliforniaLaw.CCP.S482_120
