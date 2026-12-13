/-!
# Vehicle Code § 21212.5

Status: **passed**

## The law

Stats. 2025, Ch. 65, Sec. 1 (AB 965, 2025-26 session). In force from 2026-01-01.

**P01** (a) A person shall not sell a class 3 electric bicycle to a person under 16 years of age.

**P02** (b) A violation of this section is an infraction and shall be punishable by a fine not to exceed two hundred and fifty dollars ($250).
-/

namespace CaliforniaLaw.VEH.S21212_5

/-- A transaction involving an electric bicycle (P01). -/
structure Case where
  /-- The transaction is a sale (P01). -/
  isSale : Bool := false
  /-- The bicycle sold is a class 3 electric bicycle (P01). -/
  isClass3EBike : Bool := false
  /-- Age of the buyer in whole years (P01). -/
  buyerAgeYears : Nat := 18
  deriving DecidableEq, Repr

/-- True when the transaction violates this section (an infraction) (P01, P02). Does not cover other laws. -/
-- "A person shall not sell a class 3 electric bicycle to a person under 16 years of age."
-- Under 16 means age in whole years is below 16 (exactly 16 is allowed).
def isViolation (c : Case) : Bool :=
  c.isSale && c.isClass3EBike && decide (c.buyerAgeYears < 16)

/-- Maximum fine in cents for a violation (P02): 25000 if a violation, otherwise 0. -/
-- "A violation of this section is an infraction and shall be punishable by a fine not to exceed
-- two hundred and fifty dollars ($250)."
def maxFineCents (c : Case) : Nat :=
  if isViolation c then 25000 else 0

#guard isViolation { isSale := true, isClass3EBike := true, buyerAgeYears := 15 } == true
#guard isViolation { isSale := true, isClass3EBike := true, buyerAgeYears := 16 } == false
#guard isViolation { isSale := true, isClass3EBike := true, buyerAgeYears := 0 } == true
#guard isViolation { isSale := true, isClass3EBike := false, buyerAgeYears := 10 } == false
#guard isViolation { isSale := false, isClass3EBike := true, buyerAgeYears := 10 } == false
#guard maxFineCents { isSale := true, isClass3EBike := true, buyerAgeYears := 15 } == 25000
#guard maxFineCents { isSale := true, isClass3EBike := true, buyerAgeYears := 16 } == 0
#guard maxFineCents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sale to 15-year-old (P01): under 16
#guard (isViolation {isSale := true, isClass3EBike := true, buyerAgeYears := 15} == true)

-- sale to 16-year-old (P01): 16 is not under 16
#guard (isViolation {isSale := true, isClass3EBike := true, buyerAgeYears := 16} == false)

-- sale to 17-year-old (P01): not under 16
#guard (isViolation {isSale := true, isClass3EBike := true, buyerAgeYears := 17} == false)

-- sale to 0-year-old (P01): under 16
#guard (isViolation {isSale := true, isClass3EBike := true, buyerAgeYears := 0} == true)

-- adult default (P01): default age 18
#guard (isViolation {isSale := true, isClass3EBike := true} == false)

-- not a sale (P01): only sales prohibited
#guard (isViolation {isSale := false, isClass3EBike := true, buyerAgeYears := 10} == false)

-- not class 3 (P01): only class 3 e-bikes
#guard (isViolation {isSale := true, isClass3EBike := false, buyerAgeYears := 10} == false)

-- fine for violation, age 15 (P02): fine not to exceed $250
#guard (maxFineCents {isSale := true, isClass3EBike := true, buyerAgeYears := 15} == 25000)

-- fine for violation, age 14 (P02): $250 = 25000 cents
#guard (maxFineCents {isSale := true, isClass3EBike := true, buyerAgeYears := 14} == 25000)

-- no fine at 16 (P02): no violation
#guard (maxFineCents {isSale := true, isClass3EBike := true, buyerAgeYears := 16} == 0)

-- no fine not class 3 (P02): no violation
#guard (maxFineCents {isSale := true, isClass3EBike := false, buyerAgeYears := 12} == 0)

-- no fine not a sale (P02): no violation
#guard (maxFineCents {isSale := false, isClass3EBike := true, buyerAgeYears := 12} == 0)

end CaliforniaLaw.VEH.S21212_5
