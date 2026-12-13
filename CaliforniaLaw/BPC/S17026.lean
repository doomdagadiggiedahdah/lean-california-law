/-!
# Business and Professions Code § 17026

Status: **passed**

## The law

Stats. 1977, Ch. 787. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** “Cost” as applied to production includes the cost of raw materials, labor and all overhead expenses of the producer.
“Cost” as applied to distribution means the invoice or replacement cost, whichever is lower, of the article or product to the distributor and vendor, plus the cost of doing business by the distributor and vendor and in the absence of proof of cost of doing business a markup of 6 percent on such invoice or replacement cost shall be prima facie proof of such cost of doing business.
“Cost” as applied to warranty service agreements includes the cost of parts, transporting the
parts, labor, and all overhead expenses of the service agency.

**P02** Discounts granted for cash payments shall not be used to reduce costs.
-/

/-!
## Choices made where the text is open

- The 6 percent markup is rounded down (taken from the header); the text gives no rounding rule.
- Proven cost of doing business of zero is treated as "proof exists" (no markup). A person may want to decide whether proof of zero counts.
- The 6 percent is only prima facie proof, so it can be rebutted; the rule uses it as the default value only.
- Whether "includes" for production and warranty cost allows other items beyond those listed (e.g. raw materials in a warranty cost); only the listed items are tested.
-/

/-!
## Points a checker marked as unclear or missing

- the 6% markup is rounded down to whole cents; the text gives no rounding rule.
- the 6% is treated as conclusive when no proof is offered, though the text says it is only 'prima facie proof'; rebuttal is a matter of proof the facts can't express.
- 'includes' in production and warranty definitions may cover other cost elements that cannot be entered.
-/

namespace CaliforniaLaw.BPC.S17026

/-- What the cost is being computed for (P01). -/
inductive Activity where
  /-- Production of an article. -/
  | production
  /-- Distribution of an article or product. -/
  | distribution
  /-- Warranty service agreements. -/
  | warrantyService
  deriving DecidableEq, Repr

/-- Cost inputs. All money in cents. -/
structure Case where
  /-- Which kind of cost is asked for (P01). -/
  activity : Activity := Activity.production
  /-- Production: cost of raw materials (P01). -/
  rawMaterialsCents : Nat := 0
  /-- Production and warranty service: cost of labor (P01). -/
  laborCents : Nat := 0
  /-- Production (producer's) or warranty service (service agency's): all overhead expenses (P01). -/
  overheadCents : Nat := 0
  /-- Distribution: invoice cost of the article to the distributor and vendor (P01). -/
  invoiceCostCents : Nat := 0
  /-- Distribution: replacement cost of the article to the distributor and vendor (P01). -/
  replacementCostCents : Nat := 0
  /-- Distribution: proven cost of doing business by the distributor and vendor, if there is proof of it; none if there is no proof (P01). -/
  provenCostOfDoingBusinessCents : Option Nat := none
  /-- Distribution: discounts granted for cash payments, in cents. Never reduce cost (P02). -/
  cashDiscountCents : Nat := 0
  /-- Warranty service: cost of parts (P01). -/
  partsCents : Nat := 0
  /-- Warranty service: cost of transporting the parts (P01). -/
  partsTransportCents : Nat := 0
  deriving DecidableEq, Repr

/-- The "cost" in cents (P01, P02). Production: raw materials + labor + overhead. Distribution: the lower of invoice and replacement cost, plus proven cost of doing business, or if none is proven plus 6 percent of that lower amount (rounded down); cash discounts are ignored. Warranty service: parts + parts transport + labor + overhead. Does NOT cover whether a sale below cost is unlawful. -/
/- P01: "'Cost' as applied to production includes the cost of raw materials, labor and all overhead expenses of the producer. 'Cost' as applied to distribution means the invoice or replacement cost, whichever is lower, of the article or product to the distributor and vendor, plus the cost of doing business by the distributor and vendor and in the absence of proof of cost of doing business a markup of 6 percent on such invoice or replacement cost shall be prima facie proof of such cost of doing business. 'Cost' as applied to warranty service agreements includes the cost of parts, transporting the parts, labor, and all overhead expenses of the service agency."
   P02: "Discounts granted for cash payments shall not be used to reduce costs." (cashDiscountCents is never used.)
   Reading: the 6 percent markup is on the lower of invoice and replacement cost, rounded down. -/
def costCents (c : Case) : Nat :=
  match c.activity with
  | Activity.production => c.rawMaterialsCents + c.laborCents + c.overheadCents
  | Activity.distribution =>
    let lower := if c.invoiceCostCents ≤ c.replacementCostCents then c.invoiceCostCents else c.replacementCostCents
    match c.provenCostOfDoingBusinessCents with
    | some x => lower + x
    | none => lower + lower * 6 / 100
  | Activity.warrantyService => c.partsCents + c.partsTransportCents + c.laborCents + c.overheadCents

#guard costCents { rawMaterialsCents := 100, laborCents := 50, overheadCents := 25 } == 175
#guard costCents { rawMaterialsCents := 100, laborCents := 50, overheadCents := 25, cashDiscountCents := 10 } == 175
#guard costCents { activity := Activity.distribution, invoiceCostCents := 1000, replacementCostCents := 900 } == 954
#guard costCents { activity := Activity.distribution, invoiceCostCents := 900, replacementCostCents := 1000 } == 954
#guard costCents { activity := Activity.distribution, invoiceCostCents := 1000, replacementCostCents := 1000 } == 1060
#guard costCents { activity := Activity.distribution, invoiceCostCents := 1000, replacementCostCents := 1000, provenCostOfDoingBusinessCents := some 20 } == 1020
#guard costCents { activity := Activity.distribution, invoiceCostCents := 1000, replacementCostCents := 1000, provenCostOfDoingBusinessCents := some 0 } == 1000
#guard costCents { activity := Activity.distribution, invoiceCostCents := 10, replacementCostCents := 10 } == 10
#guard costCents { activity := Activity.distribution, invoiceCostCents := 100, replacementCostCents := 100, cashDiscountCents := 50 } == 106
#guard costCents { activity := Activity.warrantyService, partsCents := 10, partsTransportCents := 2, laborCents := 5, overheadCents := 3 } == 20

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- production sum (P01): 100 + 200 + 300
#guard (costCents ({activity := Activity.production, rawMaterialsCents := 100, laborCents := 200, overheadCents := 300} : Case) == 600)

-- production cash discount ignored (P01 P02): discounts do not reduce cost
#guard (costCents ({activity := Activity.production, rawMaterialsCents := 100, laborCents := 200, overheadCents := 300, cashDiscountCents := 50} : Case) == 600)

-- distribution replacement lower, no proof (P01): 900 + 6% of 900 = 54
#guard (costCents ({activity := Activity.distribution, invoiceCostCents := 1000, replacementCostCents := 900} : Case) == 954)

-- distribution invoice lower, no proof (P01): 900 + 54
#guard (costCents ({activity := Activity.distribution, invoiceCostCents := 900, replacementCostCents := 1000} : Case) == 954)

-- distribution equal, no proof (P01): 500 + 30
#guard (costCents ({activity := Activity.distribution, invoiceCostCents := 500, replacementCostCents := 500} : Case) == 530)

-- distribution rounding down (P01): 6% of 1010 = 60.6, rounded down 60
#guard (costCents ({activity := Activity.distribution, invoiceCostCents := 1010, replacementCostCents := 1010} : Case) == 1070)

-- distribution proven cost of business (P01): 900 + 200
#guard (costCents ({activity := Activity.distribution, invoiceCostCents := 1000, replacementCostCents := 900, provenCostOfDoingBusinessCents := some 200} : Case) == 1100)

-- distribution proven cost zero (P01): proof displaces the 6% markup
#guard (costCents ({activity := Activity.distribution, invoiceCostCents := 1000, replacementCostCents := 900, provenCostOfDoingBusinessCents := some 0} : Case) == 900)

-- distribution cash discount ignored (P01 P02): 1000 + 60, discount not subtracted
#guard (costCents ({activity := Activity.distribution, invoiceCostCents := 1000, replacementCostCents := 1000, cashDiscountCents := 100} : Case) == 1060)

-- distribution zero invoice (P01): lower is 0, 6% of 0 is 0
#guard (costCents ({activity := Activity.distribution, invoiceCostCents := 0, replacementCostCents := 500} : Case) == 0)

-- warranty sum (P01): 100 + 20 + 300 + 50
#guard (costCents ({activity := Activity.warrantyService, partsCents := 100, partsTransportCents := 20, laborCents := 300, overheadCents := 50} : Case) == 470)

-- warranty with cash discount (P01 P02): discount ignored
#guard (costCents ({activity := Activity.warrantyService, partsCents := 100, partsTransportCents := 20, laborCents := 300, overheadCents := 50, cashDiscountCents := 70} : Case) == 470)

-- distribution proven cost with discount (P01 P02): 2000 + 150
#guard (costCents ({activity := Activity.distribution, invoiceCostCents := 2000, replacementCostCents := 2500, provenCostOfDoingBusinessCents := some 150, cashDiscountCents := 40} : Case) == 2150)

end CaliforniaLaw.BPC.S17026
