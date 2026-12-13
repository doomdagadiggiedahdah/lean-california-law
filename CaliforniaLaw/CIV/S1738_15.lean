/-!
# Civil Code § 1738.15

Status: **passed**

## The law

Stats. 1990, Ch. 964, Sec. 1 (AB 3456, 1989-90 session). In force from 1991-01-01.

**P01** A manufacturer, jobber, or distributor who willfully fails to enter into a written contract as required by this chapter or willfully fails to pay commissions as provided in the written contract shall be liable to the sales representative in a civil action for treble the damages proved at trial.
-/

/-!
## Choices made where the text is open

- "Treble the damages" could mean 3 times the damages in total, or the damages plus 2 more times (also 3 times in total, but the header says the actual damages are not covered). I used 3 times the proved damages as the total.
- Whether "willfully" is met is taken as given by the two header facts; the section does not define it.
- The header has no fact for whether a written contract was "required by this chapter". I assumed `willfullyFailedWrittenContract` already means that.
-/

namespace CaliforniaLaw.CIV.S1738_15

/-- A sales representative's claim against a manufacturer, jobber, or distributor. -/
structure Case where
  /-- The defendant is a manufacturer, jobber, or distributor (P01). -/
  defendantIsManufacturerJobberOrDistributor : Bool := true
  /-- The defendant willfully failed to enter into a written contract required by this chapter (P01). -/
  willfullyFailedWrittenContract : Bool := false
  /-- The defendant willfully failed to pay commissions as provided in the written contract (P01). -/
  willfullyFailedPayCommissions : Bool := false
  /-- Damages proved at trial by the sales representative, in cents (P01). -/
  provedDamagesCents : Nat := 0
  deriving DecidableEq, Repr

/-- Amount in cents the defendant is liable for to the sales representative in the civil action: treble the damages proved at trial if a willful failure applies, else 0 under this section. Does NOT cover other remedies, fees, or the actual damages themselves. -/
/- "A manufacturer, jobber, or distributor who willfully fails to enter into a written contract as
   required by this chapter or willfully fails to pay commissions as provided in the written
   contract shall be liable to the sales representative in a civil action for treble the damages
   proved at trial."
   Either willful failure suffices ("or"). Treble = 3 times the proved damages in total. -/
def liabilityCents (c : Case) : Nat :=
  if c.defendantIsManufacturerJobberOrDistributor &&
      (c.willfullyFailedWrittenContract || c.willfullyFailedPayCommissions)
  then 3 * c.provedDamagesCents
  else 0

#guard liabilityCents { willfullyFailedWrittenContract := true, provedDamagesCents := 1000 } = 3000
#guard liabilityCents { willfullyFailedPayCommissions := true, provedDamagesCents := 1000 } = 3000
#guard liabilityCents { willfullyFailedWrittenContract := true, willfullyFailedPayCommissions := true, provedDamagesCents := 1000 } = 3000
#guard liabilityCents { provedDamagesCents := 1000 } = 0
#guard liabilityCents { defendantIsManufacturerJobberOrDistributor := false, willfullyFailedPayCommissions := true, provedDamagesCents := 1000 } = 0
#guard liabilityCents { willfullyFailedPayCommissions := true, provedDamagesCents := 0 } = 0
#guard liabilityCents { willfullyFailedPayCommissions := true, provedDamagesCents := 1 } = 3
#guard liabilityCents {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- willful no contract, 1000 (P01): treble damages
#guard (liabilityCents {willfullyFailedWrittenContract := true, provedDamagesCents := 1000} == 3000)

-- willful no commissions, 1000 (P01): treble damages
#guard (liabilityCents {willfullyFailedPayCommissions := true, provedDamagesCents := 1000} == 3000)

-- both failures, 1000 (P01): treble once, not sextuple
#guard (liabilityCents {willfullyFailedWrittenContract := true, willfullyFailedPayCommissions := true, provedDamagesCents := 1000} == 3000)

-- no willful failure (P01): no willful failure, section gives nothing
#guard (liabilityCents {provedDamagesCents := 1000} == 0)

-- not manufacturer/jobber/distributor (P01): only those defendants are liable
#guard (liabilityCents {defendantIsManufacturerJobberOrDistributor := false, willfullyFailedPayCommissions := true, provedDamagesCents := 1000} == 0)

-- not MJD, both failures (P01): only those defendants are liable
#guard (liabilityCents {defendantIsManufacturerJobberOrDistributor := false, willfullyFailedWrittenContract := true, willfullyFailedPayCommissions := true, provedDamagesCents := 5000} == 0)

-- zero damages proved (P01): treble of 0
#guard (liabilityCents {willfullyFailedPayCommissions := true, provedDamagesCents := 0} == 0)

-- 1 cent damages (P01): 3 x 1
#guard (liabilityCents {willfullyFailedPayCommissions := true, provedDamagesCents := 1} == 3)

-- 33334 damages (P01): 3 x 33334 = 100002
#guard (liabilityCents {willfullyFailedWrittenContract := true, provedDamagesCents := 33334} == 100002)

-- large damages (P01): 3 x 2500000
#guard (liabilityCents {willfullyFailedPayCommissions := true, provedDamagesCents := 2500000} == 7500000)

-- defaults (P01): no failure, no damages
#guard (liabilityCents {} == 0)

-- no failure, big damages (P01): no willful failure
#guard (liabilityCents {willfullyFailedWrittenContract := false, willfullyFailedPayCommissions := false, provedDamagesCents := 2500000} == 0)

-- commissions 777 (P01): 3 x 777 = 2331
#guard (liabilityCents {willfullyFailedPayCommissions := true, provedDamagesCents := 777} == 2331)

end CaliforniaLaw.CIV.S1738_15
