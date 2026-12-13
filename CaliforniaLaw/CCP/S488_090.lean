/-!
# Code of Civil Procedure § 488.090

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 50. In force from 1983-07-01.

**P01** Except as otherwise provided by statute, where the method of levy upon property requires that property be taken into custody or where the levying officer is otherwise directed to take property into custody, the levying officer may do so by any of the following methods:

**P02** (a) Removing the property to a place of safekeeping.

**P03** (b) Installing a keeper.
(c) Otherwise obtaining possession or control of the property.
-/

/-!
## Points a checker marked as unclear or missing

- Method (c) 'otherwise obtaining possession or control' is very broad; the code treats unlistedMethod as one that is not possession or control, which is consistent.
-/

namespace CaliforniaLaw.CCP.S488_090

/-- Method of taking property into custody (P02, P03). -/
inductive Method where
  /-- Removing the property to a place of safekeeping (P02). -/
  | removeToSafekeeping
  /-- Installing a keeper (P03). -/
  | installKeeper
  /-- Otherwise obtaining possession or control of the property (P03). -/
  | otherPossessionOrControl
  /-- Any method not listed in this section. -/
  | unlistedMethod
  deriving DecidableEq, Repr

/-- Facts about a levying officer taking property into custody. -/
structure Case where
  /-- The method of levy requires the property be taken into custody, or the levying officer is otherwise directed to take it into custody (P01). -/
  custodyRequiredOrDirected : Bool := true
  /-- Another statute provides otherwise for this levy (P01). -/
  statuteProvidesOtherwise : Bool := false
  /-- The method the officer proposes to use. -/
  method : Method := Method.removeToSafekeeping
  deriving DecidableEq, Repr

/-- 1 if this section permits the levying officer to use the method to take the property into custody, else 0. Does NOT cover what another statute may permit when it provides otherwise. -/
-- "Except as otherwise provided by statute, where the method of levy upon property requires
-- that property be taken into custody or where the levying officer is otherwise directed to
-- take property into custody, the levying officer may do so by any of the following methods:
-- (a) Removing the property to a place of safekeeping. (b) Installing a keeper.
-- (c) Otherwise obtaining possession or control of the property."
def methodPermitted (c : Case) : Nat :=
  if c.custodyRequiredOrDirected && !c.statuteProvidesOtherwise &&
      (match c.method with
        | Method.removeToSafekeeping => true
        | Method.installKeeper => true
        | Method.otherPossessionOrControl => true
        | Method.unlistedMethod => false)
  then 1 else 0

#guard methodPermitted ({} : Case) = 1
#guard methodPermitted ({ method := Method.installKeeper } : Case) = 1
#guard methodPermitted ({ method := Method.otherPossessionOrControl } : Case) = 1
#guard methodPermitted ({ method := Method.unlistedMethod } : Case) = 0
#guard methodPermitted ({ statuteProvidesOtherwise := true } : Case) = 0
#guard methodPermitted ({ custodyRequiredOrDirected := false } : Case) = 0
#guard methodPermitted ({ custodyRequiredOrDirected := false, method := Method.installKeeper } : Case) = 0
#guard methodPermitted ({ statuteProvidesOtherwise := true, method := Method.installKeeper } : Case) = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- remove to safekeeping (P01 P02): listed method (a)
#guard (methodPermitted {} == 1)

-- install keeper (P01 P03): listed method (b)
#guard (methodPermitted {method := .installKeeper} == 1)

-- otherwise obtain possession or control (P01 P03): listed method (c)
#guard (methodPermitted {method := .otherPossessionOrControl} == 1)

-- unlisted method (P01): not one of the listed methods
#guard (methodPermitted {method := .unlistedMethod} == 0)

-- statute provides otherwise, safekeeping (P01): except as otherwise provided by statute
#guard (methodPermitted {statuteProvidesOtherwise := true} == 0)

-- statute provides otherwise, keeper (P01): except as otherwise provided by statute
#guard (methodPermitted {statuteProvidesOtherwise := true, method := .installKeeper} == 0)

-- statute provides otherwise, other control (P01): except as otherwise provided by statute
#guard (methodPermitted {statuteProvidesOtherwise := true, method := .otherPossessionOrControl} == 0)

-- custody not required, safekeeping (P01): section applies only where custody is required or directed
#guard (methodPermitted {custodyRequiredOrDirected := false} == 0)

-- custody not required, keeper (P01): section does not apply
#guard (methodPermitted {custodyRequiredOrDirected := false, method := .installKeeper} == 0)

-- custody not required, unlisted (P01): section does not apply
#guard (methodPermitted {custodyRequiredOrDirected := false, method := .unlistedMethod} == 0)

-- statute otherwise and unlisted (P01): both fail
#guard (methodPermitted {statuteProvidesOtherwise := true, method := .unlistedMethod} == 0)

-- explicit all conditions met, keeper (P01 P03): listed method, custody required
#guard (methodPermitted {custodyRequiredOrDirected := true, statuteProvidesOtherwise := false, method := .installKeeper} == 1)

end CaliforniaLaw.CCP.S488_090
