/-!
# Vehicle Code § 21716

Status: **passed**

## The law

Stats. 2000, Ch. 155, Sec. 2 (AB 2221, 1999-00 session). In force from 2001-01-01.

**P01** Except as provided in Section 21115.1 and Chapter 6 (commencing with Section 1950) of Division 2.5 of the Streets and Highways Code, no person shall operate a golf cart on any highway except in a speed zone of 25 miles per hour or less.
-/

/-!
## Choices made where the text is open

- A highway with no speed zone at all is treated as not allowed, as the header states; the text does not say this directly.
- The two exceptions are each taken as a single yes/no decided elsewhere.
-/

/-!
## Points a checker marked as unclear or missing

- A highway location that is in no speed zone (speedZoneMph = none) is treated as prohibited. The words 'except in a speed zone of 25 mph or less' literally support this, because such a place is not in a qualifying zone.
- When Section 21115.1 and Streets & Highways Code Div 2.5 Ch 6 apply, and on what conditions, is not in this section. Each is only an input flag.
-/

namespace CaliforniaLaw.VEH.S21716

/-- One golf cart being operated. Speed in miles per hour. -/
structure Case where
  /-- The golf cart is operated on a highway (P01). -/
  onHighway : Bool := true
  /-- Posted speed of the speed zone, whole miles per hour; none if the place is not in a speed zone (P01). -/
  speedZoneMph : Option Nat := none
  /-- The operation is permitted under Section 21115.1 (one yes/no; decided by that section) (P01). -/
  permittedUnderSection21115_1 : Bool := false
  /-- The operation is permitted under Chapter 6 (commencing with Section 1950) of Division 2.5 of the Streets and Highways Code (one yes/no; decided by that chapter) (P01). -/
  permittedUnderStreetsHighwaysChapter6 : Bool := false
  deriving DecidableEq, Repr

/-- True if the operation is allowed under this section: not on a highway, or in a speed zone of 25 mph or less, or permitted under one of the two named exceptions. Not in any speed zone counts as not allowed. Does NOT cover whether the exceptions' own conditions are met. -/
-- P01: "Except as provided in Section 21115.1 and Chapter 6 ... no person shall operate a golf cart on any highway except in a speed zone of 25 miles per hour or less."
-- Not in any speed zone (none) on a highway is not allowed (per the header).
def operationAllowed (c : Case) : Bool :=
  !c.onHighway || c.permittedUnderSection21115_1 || c.permittedUnderStreetsHighwaysChapter6 ||
  (match c.speedZoneMph with
   | some n => decide (n ≤ 25)
   | none => false)

#guard operationAllowed { speedZoneMph := some 25 }
#guard !operationAllowed { speedZoneMph := some 26 }
#guard operationAllowed { speedZoneMph := some 24 }
#guard !operationAllowed { speedZoneMph := none }
#guard operationAllowed { onHighway := false, speedZoneMph := none }
#guard operationAllowed { speedZoneMph := some 45, permittedUnderSection21115_1 := true }
#guard operationAllowed { speedZoneMph := none, permittedUnderStreetsHighwaysChapter6 := true }
#guard !operationAllowed { speedZoneMph := some 35 }
#guard operationAllowed { onHighway := false, speedZoneMph := some 55 }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- highway zone 25 (P01): 25 or less
#guard (operationAllowed {speedZoneMph := some 25} == true)

-- highway zone 24 (P01): under 25
#guard (operationAllowed {speedZoneMph := some 24} == true)

-- highway zone 26 (P01): over 25
#guard (operationAllowed {speedZoneMph := some 26} == false)

-- highway zone 35 (P01): over 25
#guard (operationAllowed {speedZoneMph := some 35} == false)

-- highway no speed zone (P01): only allowed in a speed zone of 25 or less
#guard (operationAllowed {speedZoneMph := (none : Option Nat)} == false)

-- off highway zone 45 (P01): rule applies only on highways
#guard (operationAllowed {onHighway := false, speedZoneMph := some 45} == true)

-- off highway no zone (P01): rule applies only on highways
#guard (operationAllowed {onHighway := false} == true)

-- 21115.1 exception zone 45 (P01): except as provided in 21115.1
#guard (operationAllowed {speedZoneMph := some 45, permittedUnderSection21115_1 := true} == true)

-- S&H chapter 6 exception zone 26 (P01): except as provided in S&H chapter 6
#guard (operationAllowed {speedZoneMph := some 26, permittedUnderStreetsHighwaysChapter6 := true} == true)

-- S&H chapter 6 exception no zone (P01): exception applies
#guard (operationAllowed {permittedUnderStreetsHighwaysChapter6 := true} == true)

-- exception and zone 25 (P01): both grounds allow
#guard (operationAllowed {speedZoneMph := some 25, permittedUnderSection21115_1 := true} == true)

-- both exceptions zone 55 (P01): exceptions apply
#guard (operationAllowed {speedZoneMph := some 55, permittedUnderSection21115_1 := true, permittedUnderStreetsHighwaysChapter6 := true} == true)

end CaliforniaLaw.VEH.S21716
