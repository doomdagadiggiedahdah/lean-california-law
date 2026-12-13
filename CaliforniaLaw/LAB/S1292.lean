/-!
# Labor Code § 1292

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** No minor under the age of sixteen years shall be employed or permitted to work in any capacity in:

**P02** (a) Adjusting any belt to any machinery.

**P03** (b) Sewing or lacing machine belts in any workshop or factory.

**P04** (c) Oiling, wiping, or cleaning machinery, or assisting therein.
-/

/-!
## Choices made where the text is open

- The header has one fact for sewing or lacing belts and does not say whether it was in a workshop or factory (P03). I assume the fact already means that.
- Does "assisting therein" in (c) reach someone who only helps with oiling, wiping or cleaning? The header folds it into one fact, so I treat it as covered.
- Age is whole years, so a minor aged 15 years and 364 days counts as 15 and is covered.
-/

namespace CaliforniaLaw.LAB.S1292

/-- Facts about one minor's work (LAB 1292). -/
structure Case where
  /-- Age of the minor in whole years (P01). -/
  ageYears : Nat := 0
  /-- The work is adjusting any belt to any machinery (P02). -/
  adjustingBelt : Bool := false
  /-- The work is sewing or lacing machine belts in a workshop or factory (P03). -/
  sewingLacingBelts : Bool := false
  /-- The work is oiling, wiping, or cleaning machinery, or assisting therein (P04). -/
  oilingWipingCleaning : Bool := false
  deriving DecidableEq, Repr

/-- True if employing or permitting this minor to do this work is prohibited: under 16 years old and the work is any of the listed tasks, in any capacity (P01-P04).
Does NOT cover other child labor rules. -/
-- Law (P01-P04): "No minor under the age of sixteen years shall be employed or permitted to work in any capacity in:
-- (a) Adjusting any belt to any machinery. (b) Sewing or lacing machine belts in any workshop or factory.
-- (c) Oiling, wiping, or cleaning machinery, or assisting therein."
-- The list items are alternatives; age 16 exactly is not "under sixteen".
def workProhibited (c : Case) : Bool :=
  decide (c.ageYears < 16) && (c.adjustingBelt || c.sewingLacingBelts || c.oilingWipingCleaning)

#guard workProhibited { ageYears := 15, adjustingBelt := true } = true
#guard workProhibited { ageYears := 16, adjustingBelt := true } = false
#guard workProhibited { ageYears := 17, adjustingBelt := true } = false
#guard workProhibited { ageYears := 0, sewingLacingBelts := true } = true
#guard workProhibited { ageYears := 15, oilingWipingCleaning := true } = true
#guard workProhibited { ageYears := 16, oilingWipingCleaning := true } = false
#guard workProhibited { ageYears := 15 } = false
#guard workProhibited { ageYears := 14, sewingLacingBelts := true, oilingWipingCleaning := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 15, adjusting belt (P01 P02): under sixteen, listed task
#guard (workProhibited {ageYears := 15, adjustingBelt := true} == true)

-- 16, adjusting belt (P01 P02): not under sixteen
#guard (workProhibited {ageYears := 16, adjustingBelt := true} == false)

-- 17, adjusting belt (P01 P02): over sixteen
#guard (workProhibited {ageYears := 17, adjustingBelt := true} == false)

-- 14, sewing belts (P01 P03): listed task
#guard (workProhibited {ageYears := 14, sewingLacingBelts := true} == true)

-- 15, oiling machinery (P01 P04): listed task
#guard (workProhibited {ageYears := 15, oilingWipingCleaning := true} == true)

-- 15, no listed task (P01): no listed work
#guard (workProhibited {ageYears := 15} == false)

-- 16, all tasks (P01-P04): age 16 not covered
#guard (workProhibited {ageYears := 16, adjustingBelt := true, sewingLacingBelts := true, oilingWipingCleaning := true} == false)

-- 15, all tasks (P01-P04): under sixteen
#guard (workProhibited {ageYears := 15, adjustingBelt := true, sewingLacingBelts := true, oilingWipingCleaning := true} == true)

-- 16, sewing (P01 P03): not under sixteen
#guard (workProhibited {ageYears := 16, sewingLacingBelts := true} == false)

-- 16, oiling (P01 P04): not under sixteen
#guard (workProhibited {ageYears := 16, oilingWipingCleaning := true} == false)

-- 12, oiling (P01 P04): under sixteen
#guard (workProhibited {ageYears := 12, oilingWipingCleaning := true} == true)

-- 10, no task (P01): no listed work
#guard (workProhibited {ageYears := 10} == false)

end CaliforniaLaw.LAB.S1292
