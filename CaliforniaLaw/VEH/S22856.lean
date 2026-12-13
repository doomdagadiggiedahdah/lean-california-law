/-!
# Vehicle Code § 22856

Status: **passed**

## The law

Stats. 1989, Ch. 457, Sec. 3 (AB 1536, 1989-90 session). In force from 1990-01-01.

**P01** Notwithstanding any other provision of law, no cause of action for despoliation of evidence shall arise against any towing company that sells any vehicle at, or disposes of any vehicle after, a lien sale, unless the company knew, or should have known, that the vehicle will be needed as evidence in a legal action.
-/

/-!
## Choices made where the text is open

- "Notwithstanding any other provision of law" is treated as simply making this bar override other law; nothing else is modelled.
- Is "should have known" an objective standard a court decides? The header gives it as a plain fact, so it is taken as given.
- The time at which knowledge is judged ("knew, or should have known, that the vehicle will be needed"): at the lien sale, at disposal, or earlier.
-/

/-!
## Points a checker marked as unclear or missing

- 'sells at, or disposes of after, a lien sale' is folded into one field, soldOrDisposedAtLienSale. Its name says 'at' a lien sale, but the doc comment covers both branches. This is fine as long as callers set it true for a disposal after a lien sale.
- the claim is assumed to be for despoliation of evidence (structure doc). There is no field for other kinds of claim, which the section does not touch. The function's scope makes this acceptable.
- the section does not say when the knowledge must exist (presumably at the sale or disposal). The code takes knowledge as a plain Bool, which is a fair simplification.
- disposal without any prior lien sale is outside the section. The code can express it only by setting soldOrDisposedAtLienSale false, which gives 'not barred'. That correctly means the section does not apply.
-/

namespace CaliforniaLaw.VEH.S22856

/-- Facts about one despoliation of evidence claim over a vehicle (VEH 22856). -/
structure Case where
  /-- The defendant is a towing company (P01). -/
  isTowingCompany : Bool := false
  /-- The company sold the vehicle at a lien sale or disposed of it after a lien sale (P01). -/
  soldOrDisposedAtLienSale : Bool := false
  /-- The company knew the vehicle would be needed as evidence in a legal action (P01). -/
  knewNeededAsEvidence : Bool := false
  /-- The company should have known the vehicle would be needed as evidence in a legal action (P01). -/
  shouldHaveKnownNeededAsEvidence : Bool := false
  deriving DecidableEq, Repr

/-- True if this section bars any cause of action for despoliation of evidence against the company. False means only that this section does not bar it; whether the claim otherwise succeeds is not covered (P01). -/
-- "no cause of action for despoliation of evidence shall arise against any towing company that
-- sells any vehicle at, or disposes of any vehicle after, a lien sale, unless the company knew,
-- or should have known, that the vehicle will be needed as evidence in a legal action."
-- The "unless" attaches to the whole bar; "knew, or should have known" is either one.
def despoliationClaimBarred (c : Case) : Bool :=
  c.isTowingCompany && c.soldOrDisposedAtLienSale &&
    !(c.knewNeededAsEvidence || c.shouldHaveKnownNeededAsEvidence)

#guard despoliationClaimBarred { isTowingCompany := true, soldOrDisposedAtLienSale := true } = true
#guard despoliationClaimBarred { isTowingCompany := true, soldOrDisposedAtLienSale := true, knewNeededAsEvidence := true } = false
#guard despoliationClaimBarred { isTowingCompany := true, soldOrDisposedAtLienSale := true, shouldHaveKnownNeededAsEvidence := true } = false
#guard despoliationClaimBarred { isTowingCompany := true, soldOrDisposedAtLienSale := true, knewNeededAsEvidence := true, shouldHaveKnownNeededAsEvidence := true } = false
#guard despoliationClaimBarred { isTowingCompany := false, soldOrDisposedAtLienSale := true } = false
#guard despoliationClaimBarred { isTowingCompany := true, soldOrDisposedAtLienSale := false } = false
#guard despoliationClaimBarred {} = false
#guard despoliationClaimBarred { isTowingCompany := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- towing company lien sale, no knowledge (P01): no cause of action arises
#guard (despoliationClaimBarred {isTowingCompany := true, soldOrDisposedAtLienSale := true} == true)

-- knew vehicle needed as evidence (P01): unless company knew
#guard (despoliationClaimBarred {isTowingCompany := true, soldOrDisposedAtLienSale := true, knewNeededAsEvidence := true} == false)

-- should have known (P01): unless company should have known
#guard (despoliationClaimBarred {isTowingCompany := true, soldOrDisposedAtLienSale := true, shouldHaveKnownNeededAsEvidence := true} == false)

-- knew and should have known (P01): exception met
#guard (despoliationClaimBarred {isTowingCompany := true, soldOrDisposedAtLienSale := true, knewNeededAsEvidence := true, shouldHaveKnownNeededAsEvidence := true} == false)

-- towing company, no lien sale (P01): bar requires lien sale sale or disposal
#guard (despoliationClaimBarred {isTowingCompany := true} == false)

-- not a towing company, lien sale (P01): bar only for towing companies
#guard (despoliationClaimBarred {soldOrDisposedAtLienSale := true} == false)

-- nothing (P01): no towing company or lien sale
#guard (despoliationClaimBarred {} == false)

-- towing company, no lien sale, knew (P01): no lien sale
#guard (despoliationClaimBarred {isTowingCompany := true, knewNeededAsEvidence := true} == false)

-- non-towing, lien sale, should have known (P01): not towing company
#guard (despoliationClaimBarred {soldOrDisposedAtLienSale := true, shouldHaveKnownNeededAsEvidence := true} == false)

-- towing company, no lien sale, should have known (P01): no lien sale
#guard (despoliationClaimBarred {isTowingCompany := true, shouldHaveKnownNeededAsEvidence := true} == false)

-- non-towing, lien sale, knew and should have known (P01): not towing company
#guard (despoliationClaimBarred {soldOrDisposedAtLienSale := true, knewNeededAsEvidence := true, shouldHaveKnownNeededAsEvidence := true} == false)

-- knowledge only (P01): no towing company or lien sale
#guard (despoliationClaimBarred {knewNeededAsEvidence := true} == false)

end CaliforniaLaw.VEH.S22856
