/-!
# Business and Professions Code § 17604

Status: **passed**

## The law

Stats. 2009, Ch. 350, Sec. 1 (SB 340, 2009-10 session). In force from 2010-12-01.

**P01** (a) Notwithstanding Section 17534, a violation of this article shall not be a crime.

**P02** However, all available civil remedies that apply to a violation of this article may be employed.

**P03** (b) If a business complies with the provisions of this article in good faith, it shall not be subject to civil
remedies.
-/

/-!
## Choices made where the text is open

- P03 "complies ... in good faith" while a violation occurred is read as: good faith compliance shields the business from civil remedies even if a violation occurred. Confirm.
- Who decides good faith (court or fact-finder) is left to the input fact compliedInGoodFaith.
-/

namespace CaliforniaLaw.BPC.S17604

/-- Facts for BPC 17604. -/
structure Case where
  /-- P01: a violation of this article occurred. -/
  violationOccurred : Bool := false
  /-- P03: the business complied with the provisions of this article in good faith (one yes/no field; decided outside this section). -/
  compliedInGoodFaith : Bool := false
  deriving DecidableEq, Repr

/-- P02/P03: 1 if civil remedies that otherwise apply to the violation may be employed against the business (a violation occurred and the business did not comply in good faith); 0 otherwise. The violation is never a crime under this section. Does NOT say which remedies or amounts. -/
/- "However, all available civil remedies that apply to a violation of this article may be employed."
   "(b) If a business complies with the provisions of this article in good faith, it shall not be subject to civil
   remedies." -/
def civilRemediesAvailable (c : Case) : Nat :=
  if c.violationOccurred && !c.compliedInGoodFaith then 1 else 0

#guard civilRemediesAvailable { violationOccurred := true } == 1
#guard civilRemediesAvailable { violationOccurred := true, compliedInGoodFaith := true } == 0
#guard civilRemediesAvailable {} == 0
#guard civilRemediesAvailable { compliedInGoodFaith := true } == 0
#guard civilRemediesAvailable { violationOccurred := true, compliedInGoodFaith := false } == 1
#guard civilRemediesAvailable { violationOccurred := false, compliedInGoodFaith := false } == 0
#guard civilRemediesAvailable { violationOccurred := true, compliedInGoodFaith := true } == 0
#guard civilRemediesAvailable { violationOccurred := false, compliedInGoodFaith := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violation, no good faith (P02 P03): civil remedies may be employed
#guard (civilRemediesAvailable {violationOccurred := true, compliedInGoodFaith := false} == 1)

-- violation, good-faith compliance (P03): good faith shields from civil remedies
#guard (civilRemediesAvailable {violationOccurred := true, compliedInGoodFaith := true} == 0)

-- no violation (P02): remedies apply to a violation
#guard (civilRemediesAvailable {violationOccurred := false, compliedInGoodFaith := false} == 0)

-- no violation, good faith (P02 P03): no violation and good faith
#guard (civilRemediesAvailable {violationOccurred := false, compliedInGoodFaith := true} == 0)

-- defaults (P02): no violation
#guard (civilRemediesAvailable {} == 0)

-- violation only set (P02): good faith defaults to false
#guard (civilRemediesAvailable {violationOccurred := true} == 1)

-- decide form (P02): remedies available
#guard (decide (civilRemediesAvailable {violationOccurred := true, compliedInGoodFaith := false} = 1))

-- good faith flips result (P03): 1 vs 0
#guard (civilRemediesAvailable {violationOccurred := true} - civilRemediesAvailable {violationOccurred := true, compliedInGoodFaith := true} == 1)

-- good faith not 1 (P03): not subject to civil remedies
#guard (civilRemediesAvailable {violationOccurred := true, compliedInGoodFaith := true} != 1)

-- sum of all four (P02 P03): only the bad-faith violation
#guard (civilRemediesAvailable {violationOccurred := true, compliedInGoodFaith := false} + civilRemediesAvailable {violationOccurred := true, compliedInGoodFaith := true} + civilRemediesAvailable {violationOccurred := false, compliedInGoodFaith := false} + civilRemediesAvailable {violationOccurred := false, compliedInGoodFaith := true} == 1)

-- violation flips result (P02): 1 + 0
#guard (civilRemediesAvailable {violationOccurred := true} + civilRemediesAvailable {violationOccurred := false} == 1)

-- good faith with violation is zero via decide (P03): not subject to civil remedies
#guard (decide (civilRemediesAvailable {violationOccurred := true, compliedInGoodFaith := true} = 0))

end CaliforniaLaw.BPC.S17604
