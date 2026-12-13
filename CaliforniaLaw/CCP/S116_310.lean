/-!
# Code of Civil Procedure § 116.310

Status: **passed**

## The law

Stats. 2004, Ch. 182, Sec. 7 (AB 3081, 2003-04 session). In force from 2005-07-01.

**P01** (a) No formal pleading, other than the claim described in Section 116.320 or 116.360, is necessary to initiate a small claims action.

**P02** (b) The pretrial discovery procedures described in Section 2019.010 are not permitted in small claims actions.
-/

/-!
## Choices made where the text is open

- Outside a small claims action, I return 0 for "initiated without formal pleading" and 1 for "discovery permitted" (this section does not bar it there). Is that the intended meaning?
- P01 says only what is "not necessary"; I read it as meaning filing the claim is enough to start the action. Is a court filing fee or service also needed? The section does not say.
- The content of Section 2019.010 is not in the text, so I rely on the header flag for whether the discovery is of that kind.
- Results when the action is not a small claims action: the section only speaks of small claims actions, so neither function's value is forced there.
- Whether discovery is "permitted" when the discovery sought is not a Section 2019.010 procedure: the section says nothing about it.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says only that no formal pleading other than the claim is necessary; the code reads this as 'the action is properly initiated once the claim is filed'. A fair reading of the section.
-/

namespace CaliforniaLaw.CCP.S116_310

/-- A step in a small claims action (CCP 116.310). -/
structure Case where
  /-- The action is a small claims action (P01, P02). -/
  isSmallClaimsAction : Bool := true
  /-- The plaintiff has filed the claim described in Section 116.320 or 116.360 (P01). -/
  claimFiled : Bool := false
  /-- The discovery being sought is a pretrial discovery procedure described in Section 2019.010 (P02). -/
  discoverySoughtIs2019_010 : Bool := false
  deriving DecidableEq, Repr

/- "No formal pleading, other than the claim described in Section 116.320 or 116.360, is necessary to
initiate a small claims action." Reading: a small claims action is initiated once the claim is filed.
Outside a small claims action this section says nothing, so 0. -/
/-- 1 if the small claims action is properly initiated with no formal pleading beyond the claim
(i.e. the claim has been filed and no other formal pleading is needed), else 0. -/
def initiatedWithoutFormalPleading (c : Case) : Nat :=
  if c.isSmallClaimsAction && c.claimFiled then 1 else 0

/- "The pretrial discovery procedures described in Section 2019.010 are not permitted in small claims
actions." Only that discovery in small claims actions is barred; otherwise this section does not bar it. -/
/-- 1 if the Section 2019.010 discovery sought is permitted in the action, else 0. Does NOT cover other
kinds of discovery. -/
def discoveryPermitted (c : Case) : Nat :=
  if c.isSmallClaimsAction && c.discoverySoughtIs2019_010 then 0 else 1

-- Tests
#guard initiatedWithoutFormalPleading { claimFiled := true } == 1
#guard initiatedWithoutFormalPleading { claimFiled := false } == 0
#guard initiatedWithoutFormalPleading { isSmallClaimsAction := false, claimFiled := true } == 0
#guard initiatedWithoutFormalPleading {} == 0
#guard discoveryPermitted { discoverySoughtIs2019_010 := true } == 0
#guard discoveryPermitted { discoverySoughtIs2019_010 := false } == 1
#guard discoveryPermitted { isSmallClaimsAction := false, discoverySoughtIs2019_010 := true } == 1
#guard discoveryPermitted {} == 1
#guard discoveryPermitted { claimFiled := true, discoverySoughtIs2019_010 := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- claim filed, small claims (P01): only the claim is needed; it was filed
#guard (initiatedWithoutFormalPleading {claimFiled := true} == 1)

-- claim not filed (P01): the claim itself is still required
#guard (initiatedWithoutFormalPleading {claimFiled := false} == 0)

-- default case not initiated (P01): no claim filed
#guard (initiatedWithoutFormalPleading {} == 0)

-- claim filed and discovery sought (P01 P02): discovery request does not affect initiation
#guard (initiatedWithoutFormalPleading {claimFiled := true, discoverySoughtIs2019_010 := true} == 1)

-- claim not filed, discovery sought (P01 P02): no claim filed
#guard (initiatedWithoutFormalPleading {claimFiled := false, discoverySoughtIs2019_010 := true} == 0)

-- 2019.010 discovery in small claims (P02): not permitted in small claims actions
#guard (discoveryPermitted {discoverySoughtIs2019_010 := true} == 0)

-- 2019.010 discovery with claim filed (P01 P02): filing the claim does not open discovery
#guard (discoveryPermitted {claimFiled := true, discoverySoughtIs2019_010 := true} == 0)

-- 2019.010 discovery explicit small claims (P02): not permitted
#guard (discoveryPermitted {isSmallClaimsAction := true, claimFiled := false, discoverySoughtIs2019_010 := true} == 0)

-- both together, claim filed (P01 P02): initiated, but discovery barred
#guard (initiatedWithoutFormalPleading {claimFiled := true, discoverySoughtIs2019_010 := true} == 1 && discoveryPermitted {claimFiled := true, discoverySoughtIs2019_010 := true} == 0)

-- both together, no claim (P01 P02): no claim; discovery barred
#guard (initiatedWithoutFormalPleading {discoverySoughtIs2019_010 := true} == 0 && discoveryPermitted {discoverySoughtIs2019_010 := true} == 0)

-- claim filed explicit small claims (P01): claim is the only pleading needed
#guard (initiatedWithoutFormalPleading {isSmallClaimsAction := true, claimFiled := true} == 1)

-- claim filed differs from not filed (P01): the claim is what initiates the action
#guard (initiatedWithoutFormalPleading {claimFiled := true} != initiatedWithoutFormalPleading {claimFiled := false})

end CaliforniaLaw.CCP.S116_310
