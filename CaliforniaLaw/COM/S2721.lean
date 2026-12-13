/-!
# Commercial Code § 2721

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** Remedies for material misrepresentation or fraud include all remedies available under this division for nonfraudulent breach.

**P02** Neither rescission or a claim for rescission of the contract for sale nor rejection or return of the goods shall bar or be deemed inconsistent with a claim for damages or other remedy.
-/

/-!
## Choices made where the text is open

- P02: when no damages claim is made, "not barred" is still returned as true; a person may want it to be false or meaningless in that case.
- P01: "include" means the list is not exhaustive; when there is no fraud, I return false for nonfraudBreachRemediesAvailable only because the header ties it to fraud, not because the section says those remedies are unavailable.
- damagesClaimNotBarred when no damages or other remedy is claimed: the section says nothing about a claim that does not exist.
- nonfraudBreachRemediesAvailable when there is no material misrepresentation or fraud: P01 speaks only of fraud cases; a nonfraudulent breach would have those remedies under the division anyway.
-/

/-!
## Points a checker marked as unclear or missing

- P02 may apply only to fraud/material-misrepresentation remedies (the section's context) or to every case. The model applies it to every case regardless of materialMisrepOrFraud; the text supports that reading.
-/

namespace CaliforniaLaw.COM.S2721

/-- Facts about one sale-of-goods dispute in which a buyer or other party seeks remedies. -/
structure Case where
  /-- There was a material misrepresentation or fraud (P01). -/
  materialMisrepOrFraud : Bool := false
  /-- The claimant rescinded or claims rescission of the contract for sale (P02). -/
  rescissionOrClaim : Bool := false
  /-- The claimant rejected or returned the goods (P02). -/
  rejectedOrReturnedGoods : Bool := false
  /-- The claimant also claims damages or another remedy (P02). -/
  claimsDamagesOrOtherRemedy : Bool := false
  deriving DecidableEq, Repr

/-- Whether the claim for damages or other remedy is allowed to proceed, i.e. not barred and not deemed inconsistent by reason of rescission, claim for rescission, rejection or return of goods (P02). Does NOT cover amount or merit of the claim. -/
-- "Neither rescission or a claim for rescission of the contract for sale nor rejection or return
-- of the goods shall bar or be deemed inconsistent with a claim for damages or other remedy."
-- Nothing in this section bars the claim, so it is never barred by these facts.
def damagesClaimNotBarred (c : Case) : Bool :=
  let _ := c
  true

/-- Whether all remedies available under this division for nonfraudulent breach are available to the claimant, which they are when there is material misrepresentation or fraud (P01). Does NOT cover which remedies those are. -/
-- "Remedies for material misrepresentation or fraud include all remedies available under this
-- division for nonfraudulent breach."
def nonfraudBreachRemediesAvailable (c : Case) : Bool :=
  c.materialMisrepOrFraud

#guard damagesClaimNotBarred {} == true
#guard damagesClaimNotBarred { rescissionOrClaim := true, claimsDamagesOrOtherRemedy := true } == true
#guard damagesClaimNotBarred { rejectedOrReturnedGoods := true, claimsDamagesOrOtherRemedy := true } == true
#guard damagesClaimNotBarred { rescissionOrClaim := true, rejectedOrReturnedGoods := true, claimsDamagesOrOtherRemedy := true } == true
#guard damagesClaimNotBarred { rescissionOrClaim := true } == true
#guard nonfraudBreachRemediesAvailable {} == false
#guard nonfraudBreachRemediesAvailable { materialMisrepOrFraud := true } == true
#guard nonfraudBreachRemediesAvailable { materialMisrepOrFraud := true, rescissionOrClaim := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- rescission plus damages (P02): rescission does not bar a damages claim
#guard (damagesClaimNotBarred {rescissionOrClaim := true, claimsDamagesOrOtherRemedy := true} == true)

-- rejection plus damages (P02): rejection/return does not bar
#guard (damagesClaimNotBarred {rejectedOrReturnedGoods := true, claimsDamagesOrOtherRemedy := true} == true)

-- rescission and rejection plus damages (P02): neither bars
#guard (damagesClaimNotBarred {rescissionOrClaim := true, rejectedOrReturnedGoods := true, claimsDamagesOrOtherRemedy := true} == true)

-- damages alone (P02): nothing to bar it
#guard (damagesClaimNotBarred {claimsDamagesOrOtherRemedy := true} == true)

-- fraud, rescission, damages (P01 P02): rescission not inconsistent with damages
#guard (damagesClaimNotBarred {materialMisrepOrFraud := true, rescissionOrClaim := true, claimsDamagesOrOtherRemedy := true} == true)

-- fraud, returned goods, damages (P01 P02): return not inconsistent
#guard (damagesClaimNotBarred {materialMisrepOrFraud := true, rejectedOrReturnedGoods := true, claimsDamagesOrOtherRemedy := true} == true)

-- fraud, damages, nothing else (P01 P02): nothing bars
#guard (damagesClaimNotBarred {materialMisrepOrFraud := true, claimsDamagesOrOtherRemedy := true} == true)

-- fraud gives nonfraud remedies (P01): fraud remedies include all nonfraudulent-breach remedies
#guard (nonfraudBreachRemediesAvailable {materialMisrepOrFraud := true} == true)

-- fraud with rescission (P01 P02): rescission does not take them away
#guard (nonfraudBreachRemediesAvailable {materialMisrepOrFraud := true, rescissionOrClaim := true} == true)

-- fraud with rejection (P01 P02): rejection does not take them away
#guard (nonfraudBreachRemediesAvailable {materialMisrepOrFraud := true, rejectedOrReturnedGoods := true} == true)

-- fraud, everything (P01 P02): all remedies available
#guard (nonfraudBreachRemediesAvailable {materialMisrepOrFraud := true, rescissionOrClaim := true, rejectedOrReturnedGoods := true, claimsDamagesOrOtherRemedy := true} == true)

-- fraud, claims damages (P01): fraud present
#guard (nonfraudBreachRemediesAvailable {materialMisrepOrFraud := true, claimsDamagesOrOtherRemedy := true} == true)

end CaliforniaLaw.COM.S2721
