/-!
# Code of Civil Procedure § 426.60

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** (a) This article applies only to civil actions and does not apply to special proceedings.

**P02** (b) This article does not apply to actions in the small claims court.

**P03** (c) This article does not apply where the only relief sought is a declaration of the rights and duties of the respective parties in an action for declaratory relief under Chapter 8 (commencing with Section 1060) of Title 14 of this part.
-/

/-!
## Choices made where the text is open

- The header has both isCivilAction and isSpecialProceeding. I require civil action true and special proceeding false. Confirm the caller never sets inconsistent values.
- A matter marked both a civil action and a special proceeding: the categories are presented as exclusive and the section does not resolve the contradiction.
-/

/-!
## Points a checker marked as unclear or missing

- the separate isCivilAction and isSpecialProceeding fields allow inconsistent combinations. Requiring both conditions is still a faithful reading of (a).
-/

namespace CaliforniaLaw.CCP.S426_60

/-- Facts about a proceeding, for deciding whether the article applies (CCP 426.60). -/
structure Case where
  /-- The matter is a civil action (as opposed to a special proceeding) (P01). -/
  isCivilAction : Bool := true
  /-- The matter is a special proceeding (P01). -/
  isSpecialProceeding : Bool := false
  /-- The action is in the small claims court (P02). -/
  isSmallClaims : Bool := false
  /-- The only relief sought is a declaration of rights and duties in a declaratory relief action under CCP Chapter 8 (commencing 1060) of Title 14 (P03). -/
  onlyDeclaratoryRelief : Bool := false
  deriving DecidableEq, Repr

/-- Whether the article applies to this proceeding under subdivisions (a)-(c). Does NOT cover other exceptions elsewhere (such as eminent domain, Section 426.70). -/
/- (a) "This article applies only to civil actions and does not apply to special proceedings."
(b) "This article does not apply to actions in the small claims court."
(c) "This article does not apply where the only relief sought is a declaration of the rights and duties
..." All three limits must be passed. -/
def articleApplies (c : Case) : Bool :=
  c.isCivilAction && !c.isSpecialProceeding && !c.isSmallClaims && !c.onlyDeclaratoryRelief

#guard articleApplies {} = true
#guard articleApplies { isCivilAction := false } = false
#guard articleApplies { isSpecialProceeding := true } = false
#guard articleApplies { isCivilAction := false, isSpecialProceeding := true } = false
#guard articleApplies { isSmallClaims := true } = false
#guard articleApplies { onlyDeclaratoryRelief := true } = false
#guard articleApplies { isSmallClaims := true, onlyDeclaratoryRelief := true } = false
#guard articleApplies { isCivilAction := true, isSpecialProceeding := false, isSmallClaims := false, onlyDeclaratoryRelief := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary civil action (P01): civil action, no exclusion
#guard (articleApplies {} == true)

-- ordinary civil action explicit (P01 P02 P03): no exclusion
#guard (articleApplies {isCivilAction := true, isSpecialProceeding := false, isSmallClaims := false, onlyDeclaratoryRelief := false} == true)

-- special proceeding (P01): does not apply to special proceedings
#guard (articleApplies {isCivilAction := false, isSpecialProceeding := true} == false)

-- neither civil action nor special proceeding (P01): applies only to civil actions
#guard (articleApplies {isCivilAction := false, isSpecialProceeding := false} == false)

-- small claims (P02): (b)
#guard (articleApplies {isSmallClaims := true} == false)

-- only declaratory relief (P03): (c)
#guard (articleApplies {onlyDeclaratoryRelief := true} == false)

-- small claims and declaratory (P02 P03): both exclusions
#guard (articleApplies {isSmallClaims := true, onlyDeclaratoryRelief := true} == false)

-- special proceeding in small claims (P01 P02): excluded
#guard (articleApplies {isCivilAction := false, isSpecialProceeding := true, isSmallClaims := true} == false)

-- all exclusions (P01 P02 P03): excluded
#guard (articleApplies {isCivilAction := false, isSpecialProceeding := true, isSmallClaims := true, onlyDeclaratoryRelief := true} == false)

-- special proceeding seeking only declaration (P01 P03): excluded
#guard (articleApplies {isCivilAction := false, isSpecialProceeding := true, onlyDeclaratoryRelief := true} == false)

-- civil action, small claims explicit (P02): (b)
#guard (articleApplies {isCivilAction := true, isSpecialProceeding := false, isSmallClaims := true, onlyDeclaratoryRelief := false} == false)

-- civil action, declaratory explicit (P03): (c)
#guard (articleApplies {isCivilAction := true, isSpecialProceeding := false, isSmallClaims := false, onlyDeclaratoryRelief := true} == false)

end CaliforniaLaw.CCP.S426_60
