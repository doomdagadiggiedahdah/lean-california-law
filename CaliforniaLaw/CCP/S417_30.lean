/-!
# Code of Civil Procedure § 417.30

Status: **passed**

## The law

Stats. 2005, Ch. 300, Sec. 3 (AB 496, 2005-06 session). In force from 2006-01-01.

**P01** After a summons has been served on a person, proof of service of the summons as provided in Section 417.10 or 417.20 shall be filed, unless the defendant has previously made a general appearance.
-/

/-!
## Points a checker marked as unclear or missing

- P01 does not say what 'previously' is measured against (before service, or before the filing would be due). The single Bool priorGeneralAppearance leaves that timing to the person entering the facts. That is a fair encoding.
- The model has no way to tell a general appearance from a special or limited one. Only a general appearance excuses filing, so a user has to set priorGeneralAppearance to false for a special appearance.
-/

namespace CaliforniaLaw.CCP.S417_30

/-- A defendant after summons. -/
structure Case where
  /-- A summons has been served on the person (P01). -/
  summonsServed : Bool := false
  /-- The defendant has previously made a general appearance (P01). -/
  priorGeneralAppearance : Bool := false
  deriving DecidableEq, Repr

/-- True if proof of service of the summons must be filed. Does not cover the deadline or form of proof. -/
-- "After a summons has been served on a person, proof of service of the summons as provided
-- in Section 417.10 or 417.20 shall be filed, unless the defendant has previously made a
-- general appearance."
-- The "unless" attaches to the whole duty to file.
def proofMustBeFiled (c : Case) : Bool :=
  c.summonsServed && !c.priorGeneralAppearance

#guard proofMustBeFiled { summonsServed := true } == true
#guard proofMustBeFiled { summonsServed := true, priorGeneralAppearance := true } == false
#guard proofMustBeFiled { summonsServed := false } == false
#guard proofMustBeFiled { summonsServed := false, priorGeneralAppearance := true } == false
#guard proofMustBeFiled {} == false
#guard proofMustBeFiled { priorGeneralAppearance := true } == false
#guard proofMustBeFiled { summonsServed := true, priorGeneralAppearance := false } == true
#guard (proofMustBeFiled { summonsServed := true }) != (proofMustBeFiled { summonsServed := true, priorGeneralAppearance := true })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- served, no appearance (P01): served and no prior general appearance
#guard (proofMustBeFiled {summonsServed := true, priorGeneralAppearance := false} == true)

-- served, general appearance (P01): exception for prior general appearance
#guard (proofMustBeFiled {summonsServed := true, priorGeneralAppearance := true} == false)

-- not served (P01): duty arises only after service
#guard (proofMustBeFiled {summonsServed := false, priorGeneralAppearance := false} == false)

-- not served, appeared (P01): no service and appearance
#guard (proofMustBeFiled {summonsServed := false, priorGeneralAppearance := true} == false)

-- defaults (P01): no summons served
#guard (proofMustBeFiled {} == false)

-- served only set (P01): served, appearance defaults to none
#guard (proofMustBeFiled {summonsServed := true} == true)

-- appearance only set (P01): not served
#guard (proofMustBeFiled {priorGeneralAppearance := true} == false)

-- appearance flips result (P01): prior general appearance removes the duty
#guard (proofMustBeFiled {summonsServed := true} != proofMustBeFiled {summonsServed := true, priorGeneralAppearance := true})

-- service flips result (P01): service triggers the duty
#guard (proofMustBeFiled {summonsServed := true} != proofMustBeFiled {summonsServed := false})

-- decide form served (P01): served, no appearance
#guard (decide (proofMustBeFiled {summonsServed := true, priorGeneralAppearance := false} = true))

-- decide form appeared (P01): prior appearance
#guard (decide (proofMustBeFiled {summonsServed := true, priorGeneralAppearance := true} = false))

-- only one of four combos requires filing (P01): only served without appearance
#guard (([proofMustBeFiled {summonsServed := true}, proofMustBeFiled {summonsServed := true, priorGeneralAppearance := true}, proofMustBeFiled {}, proofMustBeFiled {priorGeneralAppearance := true}].filter (fun b => b)).length == 1)

end CaliforniaLaw.CCP.S417_30
