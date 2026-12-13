/-!
# Civil Code § 3359

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** Damages must, in all cases, be reasonable, and where an obligation of any kind appears to create a right to unconscionable and grossly oppressive damages, contrary to substantial justice, no more than reasonable damages can be recovered.
-/

/-!
## Choices made where the text is open

- "Damages must, in all cases, be reasonable": I apply the reasonable-damages cap in every case, not only when the damages are unconscionable. If only the unconscionable case should be capped, the rule would change.
- What is "reasonable" and what is "unconscionable and grossly oppressive" is for a court; the header supplies both as inputs.
- What maxRecoverableCents should return when obligationCreatesDamagesRight is false (no right to damages at all vs. still min of claimed and reasonable).
- Case where unconscionableAndGrosslyOppressive is true but claimed does not exceed reasonable (contradictory facts).
-/

/-!
## Points a checker marked as unclear or missing

- the code caps recovery at reasonable damages in every case (not only when unconscionable/grossly oppressive). This follows the first clause 'Damages must, in all cases, be reasonable', a fair reading; the unconscionability flag then has no separate effect.
-/

namespace CaliforniaLaw.CIV.S3359

/-- Facts about a damages claim. -/
structure Case where
  /-- P01: an obligation of any kind creates a right to damages. -/
  obligationCreatesDamagesRight : Bool := true
  /-- Damages the obligation would otherwise give, in cents. -/
  claimedDamagesCents : Nat := 0
  /-- P01: the damages would be unconscionable and grossly oppressive, contrary to substantial justice (a court's determination; one yes/no field). -/
  unconscionableAndGrosslyOppressive : Bool := false
  /-- P01: the amount, in cents, that a court finds to be reasonable damages (a court's determination). -/
  reasonableDamagesCents : Nat := 0
  deriving DecidableEq, Repr

/- "Damages must, in all cases, be reasonable, and where an obligation of any kind appears to create
   a right to unconscionable and grossly oppressive damages, contrary to substantial justice, no more
   than reasonable damages can be recovered."
   Reading: both clauses cap recovery at reasonable damages; the cap never raises the claimed amount. -/
/-- Maximum damages recoverable, in cents (P01): never more than reasonable damages. Does NOT cover whether liability exists. -/
def maxRecoverableCents (c : Case) : Nat :=
  Nat.min c.claimedDamagesCents c.reasonableDamagesCents

#guard maxRecoverableCents ({} : Case) == 0
#guard maxRecoverableCents ({ claimedDamagesCents := 100, reasonableDamagesCents := 100 } : Case) == 100
#guard maxRecoverableCents ({ claimedDamagesCents := 101, reasonableDamagesCents := 100 } : Case) == 100
#guard maxRecoverableCents ({ claimedDamagesCents := 99, reasonableDamagesCents := 100 } : Case) == 99
#guard maxRecoverableCents ({ claimedDamagesCents := 1000000, reasonableDamagesCents := 100, unconscionableAndGrosslyOppressive := true } : Case) == 100
#guard maxRecoverableCents ({ claimedDamagesCents := 50, reasonableDamagesCents := 100, unconscionableAndGrosslyOppressive := true } : Case) == 50
#guard maxRecoverableCents ({ claimedDamagesCents := 500, reasonableDamagesCents := 100, obligationCreatesDamagesRight := false } : Case) == 100
#guard maxRecoverableCents ({ claimedDamagesCents := 500, reasonableDamagesCents := 0 } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- claimed equals reasonable (P01): reasonable amount recoverable
#guard (maxRecoverableCents {claimedDamagesCents := 100000, reasonableDamagesCents := 100000} == 100000)

-- unconscionable, one cent over (P01): no more than reasonable damages
#guard (maxRecoverableCents {claimedDamagesCents := 100001, reasonableDamagesCents := 100000, unconscionableAndGrosslyOppressive := true} == 100000)

-- unconscionable, far over (P01): capped at reasonable
#guard (maxRecoverableCents {claimedDamagesCents := 500000, reasonableDamagesCents := 100000, unconscionableAndGrosslyOppressive := true} == 100000)

-- claimed one cent under reasonable (P01): section only limits, obligation gives 99999
#guard (maxRecoverableCents {claimedDamagesCents := 99999, reasonableDamagesCents := 100000} == 99999)

-- not flagged, over reasonable (P01): damages must in all cases be reasonable
#guard (maxRecoverableCents {claimedDamagesCents := 100001, reasonableDamagesCents := 100000} == 100000)

-- zero claimed (P01): nothing
#guard (maxRecoverableCents {claimedDamagesCents := 0, reasonableDamagesCents := 0} == 0)

-- unconscionable, reasonable zero (P01): no more than reasonable
#guard (maxRecoverableCents {claimedDamagesCents := 1000000, reasonableDamagesCents := 0, unconscionableAndGrosslyOppressive := true} == 0)

-- under reasonable not flagged (P01): within reasonable
#guard (maxRecoverableCents {claimedDamagesCents := 250000, reasonableDamagesCents := 300000} == 250000)

-- unconscionable 300000 vs 250000 (P01): capped
#guard (maxRecoverableCents {claimedDamagesCents := 300000, reasonableDamagesCents := 250000, unconscionableAndGrosslyOppressive := true} == 250000)

-- one cent claimed, zero reasonable (P01): must be reasonable
#guard (maxRecoverableCents {claimedDamagesCents := 1, reasonableDamagesCents := 0} == 0)

-- one cent each (P01): reasonable
#guard (maxRecoverableCents {claimedDamagesCents := 1, reasonableDamagesCents := 1} == 1)

-- 750 vs 800 (P01): below reasonable
#guard (maxRecoverableCents {claimedDamagesCents := 750, reasonableDamagesCents := 800} == 750)

end CaliforniaLaw.CIV.S3359
