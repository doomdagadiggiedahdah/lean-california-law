/-!
# Vehicle Code § 23128

Status: **passed**

## The law

Stats. 1972, Ch. 973. In force from between 1972-01-01 and 1974-01-01 (exact day not in files).

**P01** It is unlawful for any person to operate a snowmobile in the following manner:

**P02** (a) On a highway except as provided in Section 38025.

**P03** (b) In a careless or negligent manner so as to endanger a person or property.

**P04** (c) For the purpose of pursuing deer or other game mammal with intent to harass such animals.

**P05** (d) For the purpose of violating Section 602 of the Penal Code.
-/

/-!
## Choices made where the text is open

- P01: the section is limited to snowmobiles; a non-snowmobile is never unlawful under this rule.
- P03: "endanger" is left to the fact finder; taken as the header boolean.
-/

/-!
## Points a checker marked as unclear or missing

- What Section 38025 allows, what counts as a 'game mammal', and what Penal Code 602 forbids all come from other laws. They are folded into single yes/no inputs.
-/

namespace CaliforniaLaw.VEH.S23128

/-- Facts about one person's operation of a vehicle (P01-P05). -/
structure Case where
  /-- The vehicle operated is a snowmobile (P01). -/
  isSnowmobile : Bool := true
  /-- The operation was on a highway (P02). -/
  onHighway : Bool := false
  /-- The highway operation is permitted by Section 38025 (P02). -/
  allowedBySection38025 : Bool := false
  /-- The operation was careless or negligent so as to endanger a person or property (P03). -/
  carelessEndangering : Bool := false
  /-- The operation was for the purpose of pursuing deer or other game mammal with intent to harass them (P04). -/
  pursuingGameToHarass : Bool := false
  /-- The operation was for the purpose of violating Penal Code Section 602 (P05). -/
  purposeOfViolatingPC602 : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the operation is unlawful under any of subdivisions (a)-(d), else 0. Does not cover penalties or other laws. -/
/- "It is unlawful for any person to operate a snowmobile in the following manner: (a) On a highway except as
   provided in Section 38025. (b) In a careless or negligent manner so as to endanger a person or property.
   (c) For the purpose of pursuing deer or other game mammal with intent to harass such animals.
   (d) For the purpose of violating Section 602 of the Penal Code."
   The Section 38025 exception attaches only to (a). -/
def isUnlawful (c : Case) : Nat :=
  if c.isSnowmobile
     && ((c.onHighway && !c.allowedBySection38025)
         || c.carelessEndangering
         || c.pursuingGameToHarass
         || c.purposeOfViolatingPC602)
  then 1 else 0

-- Tests
#guard isUnlawful {} == 0
#guard isUnlawful { onHighway := true } == 1
#guard isUnlawful { onHighway := true, allowedBySection38025 := true } == 0
#guard isUnlawful { onHighway := true, allowedBySection38025 := true, carelessEndangering := true } == 1
#guard isUnlawful { allowedBySection38025 := true } == 0
#guard isUnlawful { carelessEndangering := true } == 1
#guard isUnlawful { pursuingGameToHarass := true } == 1
#guard isUnlawful { purposeOfViolatingPC602 := true } == 1
#guard isUnlawful { isSnowmobile := false, onHighway := true } == 0
#guard isUnlawful { isSnowmobile := false, carelessEndangering := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing wrong (P01): no listed manner
#guard (isUnlawful {} == 0)

-- highway, not allowed (P02): on a highway without 38025
#guard (isUnlawful {onHighway := true} == 1)

-- highway, allowed by 38025 (P02): exception in (a)
#guard (isUnlawful {onHighway := true, allowedBySection38025 := true} == 0)

-- highway allowed but careless (P02 P03): 38025 excepts only (a); (b) still applies
#guard (isUnlawful {onHighway := true, allowedBySection38025 := true, carelessEndangering := true} == 1)

-- off highway, careless (P03): (b)
#guard (isUnlawful {carelessEndangering := true} == 1)

-- pursuing game (P04): (c)
#guard (isUnlawful {pursuingGameToHarass := true} == 1)

-- violating PC 602 (P05): (d)
#guard (isUnlawful {purposeOfViolatingPC602 := true} == 1)

-- highway allowed and pursuing game (P02 P04): (c) not excepted
#guard (isUnlawful {onHighway := true, allowedBySection38025 := true, pursuingGameToHarass := true} == 1)

-- highway allowed and PC 602 (P02 P05): (d) not excepted
#guard (isUnlawful {onHighway := true, allowedBySection38025 := true, purposeOfViolatingPC602 := true} == 1)

-- not snowmobile, careless (P01 P03): section covers only snowmobiles
#guard (isUnlawful {isSnowmobile := false, carelessEndangering := true} == 0)

-- not snowmobile, highway (P01 P02): section covers only snowmobiles
#guard (isUnlawful {isSnowmobile := false, onHighway := true} == 0)

-- allowed flag off highway (P02): no listed manner
#guard (isUnlawful {onHighway := false, allowedBySection38025 := true} == 0)

-- everything (P01 P02 P03 P04 P05): result is 1, not a count
#guard (isUnlawful {onHighway := true, carelessEndangering := true, pursuingGameToHarass := true, purposeOfViolatingPC602 := true} == 1)

end CaliforniaLaw.VEH.S23128
