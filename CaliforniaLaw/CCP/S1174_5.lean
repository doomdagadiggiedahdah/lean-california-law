/-!
# Code of Civil Procedure § 1174.5

Status: **passed**

## The law

Stats. 1982, Ch. 488, Sec. 1. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** A judgment in unlawful detainer declaring the forfeiture of the lease or agreement under which real property is held shall not relieve the lessee from liability pursuant to Section 1951.2 of the Civil Code.
-/

/-!
## Choices made where the text is open

- No forfeiture judgment, lessee otherwise liable under 1951.2: the section only speaks to the effect of a judgment; whether the function should report "remains liable" (true) or treat the question as not arising (false) is not settled.
- Judgment declaring forfeiture, person is not the lessee but the liability flag is true: the section only protects liability of "the lessee"; result for a non-lessee is not addressed.
-/

/-!
## Points a checker marked as unclear or missing

- remainsLiableUnder1951_2 returns false when there is no forfeiture judgment, even if the lessee is liable under 1951.2. In that case nothing relieves the lessee, but this section only covers the forfeiture-judgment case. Reading the function as 'liability preserved by this section' makes false acceptable.
-/

namespace CaliforniaLaw.CCP.S1174_5

/-- Facts about a lessee after an unlawful detainer judgment. -/
structure Case where
  /-- There is a judgment in unlawful detainer declaring the forfeiture of the lease or agreement under which real property is held. P01 -/
  judgmentDeclaresForfeiture : Bool := false
  /-- The person is the lessee under that lease or agreement. P01 -/
  isLessee : Bool := false
  /-- The lessee would be liable under Civil Code Section 1951.2 apart from the judgment (yes/no; decided by that section, not this one). P01 -/
  liableUnderCivil1951_2 : Bool := false
  deriving DecidableEq, Repr

/-- True if the lessee is still liable under Civil Code Section 1951.2 despite the forfeiture judgment, i.e. the judgment does not relieve them. Does NOT cover the amount of liability or other ways the liability may end. -/
-- "A judgment in unlawful detainer declaring the forfeiture of the lease or agreement under
-- which real property is held shall not relieve the lessee from liability pursuant to
-- Section 1951.2 of the Civil Code."
def remainsLiableUnder1951_2 (c : Case) : Bool :=
  c.judgmentDeclaresForfeiture && c.isLessee && c.liableUnderCivil1951_2

#guard remainsLiableUnder1951_2 { judgmentDeclaresForfeiture := true, isLessee := true, liableUnderCivil1951_2 := true }
#guard !remainsLiableUnder1951_2 { judgmentDeclaresForfeiture := false, isLessee := true, liableUnderCivil1951_2 := true }
#guard !remainsLiableUnder1951_2 { judgmentDeclaresForfeiture := true, isLessee := false, liableUnderCivil1951_2 := true }
#guard !remainsLiableUnder1951_2 { judgmentDeclaresForfeiture := true, isLessee := true, liableUnderCivil1951_2 := false }
#guard !remainsLiableUnder1951_2 {}
#guard !remainsLiableUnder1951_2 { isLessee := true }
#guard !remainsLiableUnder1951_2 { liableUnderCivil1951_2 := true }
#guard !remainsLiableUnder1951_2 { judgmentDeclaresForfeiture := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- forfeiture judgment, lessee liable under 1951.2 (P01): judgment does not relieve lessee
#guard (remainsLiableUnder1951_2 {judgmentDeclaresForfeiture := true, isLessee := true, liableUnderCivil1951_2 := true} == true)

-- forfeiture judgment, lessee not liable under 1951.2 (P01): section creates no liability itself
#guard (remainsLiableUnder1951_2 {judgmentDeclaresForfeiture := true, isLessee := true, liableUnderCivil1951_2 := false} == false)

-- no judgment, lessee not liable (P01): no liability to preserve
#guard (remainsLiableUnder1951_2 {judgmentDeclaresForfeiture := false, isLessee := true, liableUnderCivil1951_2 := false} == false)

-- judgment, not lessee, not liable (P01): no liability
#guard (remainsLiableUnder1951_2 {judgmentDeclaresForfeiture := true, isLessee := false, liableUnderCivil1951_2 := false} == false)

-- all defaults (P01): no liability
#guard (remainsLiableUnder1951_2 {} == false)

-- judgment only (P01): not liable under 1951.2
#guard (remainsLiableUnder1951_2 {judgmentDeclaresForfeiture := true} == false)

-- lessee only (P01): not liable under 1951.2
#guard (remainsLiableUnder1951_2 {isLessee := true} == false)

-- judgment and lessee, liability flag default (P01): not liable under 1951.2
#guard (remainsLiableUnder1951_2 {judgmentDeclaresForfeiture := true, isLessee := true} == false)

-- lessee liable despite judgment, decide form (P01): forfeiture does not relieve
#guard (decide (remainsLiableUnder1951_2 {judgmentDeclaresForfeiture := true, isLessee := true, liableUnderCivil1951_2 := true} = true))

-- no judgment, not lessee, not liable (P01): nothing
#guard (remainsLiableUnder1951_2 {judgmentDeclaresForfeiture := false, isLessee := false, liableUnderCivil1951_2 := false} == false)

-- lessee not liable despite judgment, decide form (P01): no underlying liability
#guard (decide (remainsLiableUnder1951_2 {judgmentDeclaresForfeiture := true, isLessee := true, liableUnderCivil1951_2 := false} = false))

-- judgment and liable flag, lessee true (repeat check) (P01): judgment shall not relieve lessee
#guard (remainsLiableUnder1951_2 {liableUnderCivil1951_2 := true, isLessee := true, judgmentDeclaresForfeiture := true} == true)

end CaliforniaLaw.CCP.S1174_5
