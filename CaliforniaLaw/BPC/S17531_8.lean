/-!
# Business and Professions Code § 17531.8

Status: **passed**

## The law

Stats. 1965, Ch. 725. In force from between 1965-01-01 and 1967-01-01 (exact day not in files).

**P01** No person other than a purchaser at retail for his own use and consumption shall remove, deface, cover, obliterate, mutilate, alter, or cause to be removed, defaced, covered, obliterated, mutilated, or altered any label required to be placed on a picture tube by this code.
-/

/-!
## Points a checker marked as unclear or missing

- labelRequiredByCode stands in for 'required to be placed on a picture tube by this code'. The picture-tube element is folded into that one flag.
-/

namespace CaliforniaLaw.BPC.S17531_8

/-- Facts about an act on a picture tube label (P01). -/
structure Case where
  /-- The person is a purchaser at retail acting for their own use and consumption (P01). -/
  isRetailPurchaserForOwnUse : Bool := false
  /-- The label is one required to be placed on a picture tube by this code (P01). -/
  labelRequiredByCode : Bool := true
  /-- The person removed, defaced, covered, obliterated, mutilated, or altered the label (P01). -/
  didAlterLabel : Bool := false
  /-- The person caused another to remove, deface, cover, obliterate, mutilate, or alter the label (P01). -/
  causedAlteration : Bool := false
  deriving DecidableEq, Repr

/-- True if the act is prohibited by the section (P01). Does NOT cover penalties. -/
-- "No person other than a purchaser at retail for his own use and consumption shall
-- remove, deface, cover, obliterate, mutilate, alter, or cause to be removed, defaced,
-- covered, obliterated, mutilated, or altered any label required to be placed on a
-- picture tube by this code."
-- The exception attaches to the person, so it removes both direct and caused acts.
def isProhibited (c : Case) : Bool :=
  !c.isRetailPurchaserForOwnUse && c.labelRequiredByCode && (c.didAlterLabel || c.causedAlteration)

#guard isProhibited { didAlterLabel := true } == true
#guard isProhibited { causedAlteration := true } == true
#guard isProhibited { didAlterLabel := true, causedAlteration := true } == true
#guard isProhibited {} == false
#guard isProhibited { isRetailPurchaserForOwnUse := true, didAlterLabel := true } == false
#guard isProhibited { isRetailPurchaserForOwnUse := true, causedAlteration := true } == false
#guard isProhibited { labelRequiredByCode := false, didAlterLabel := true } == false
#guard isProhibited { labelRequiredByCode := false, causedAlteration := true } == false
#guard isProhibited { isRetailPurchaserForOwnUse := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- non-purchaser alters label (P01): no person other than retail purchaser shall alter
#guard (isProhibited {didAlterLabel := true} == true)

-- non-purchaser causes alteration (P01): or cause to be altered
#guard (isProhibited {causedAlteration := true} == true)

-- non-purchaser does both (P01): prohibited acts
#guard (isProhibited {didAlterLabel := true, causedAlteration := true} == true)

-- retail purchaser alters (P01): purchaser excepted
#guard (isProhibited {isRetailPurchaserForOwnUse := true, didAlterLabel := true} == false)

-- retail purchaser causes alteration (P01): purchaser excepted
#guard (isProhibited {isRetailPurchaserForOwnUse := true, causedAlteration := true} == false)

-- retail purchaser both (P01): purchaser excepted
#guard (isProhibited {isRetailPurchaserForOwnUse := true, didAlterLabel := true, causedAlteration := true} == false)

-- label not required, altered (P01): only required labels
#guard (isProhibited {labelRequiredByCode := false, didAlterLabel := true} == false)

-- label not required, caused (P01): only required labels
#guard (isProhibited {labelRequiredByCode := false, causedAlteration := true} == false)

-- no act (P01): no prohibited act
#guard (isProhibited {} == false)

-- retail purchaser no act (P01): no act
#guard (isProhibited {isRetailPurchaserForOwnUse := true} == false)

-- label not required, retail purchaser, altered (P01): excepted and not covered
#guard (isProhibited {labelRequiredByCode := false, isRetailPurchaserForOwnUse := true, didAlterLabel := true} == false)

-- label not required, no act (P01): nothing
#guard (isProhibited {labelRequiredByCode := false} == false)

end CaliforniaLaw.BPC.S17531_8
