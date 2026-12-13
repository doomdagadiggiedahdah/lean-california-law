/-!
# Business and Professions Code § 17026.1

Status: **passed**

## The law

Stats. 1992, Ch. 542, Sec. 1 (AB 275, 1991-92 session). In force from 1994-01-01.

**P01** (a) (1) Notwithstanding the provisions of Section 17026, commissions or rebates regularly earned by the retailers of cellular telephones may be used to reduce cost, provided, that in no event shall the reduction exceed the greater of the following:

**P02** (A) Ten percent of cost, as defined in Section 17026.

**P03** (B) Twenty dollars ($20).

**P04** (2) Consistent with the provisions of subdivision (d) of Section 17050, providers of cellular services shall be permitted to sell cellular telephones below cost, provided that sales below cost are a good faith endeavor to meet the legal market prices of competitors in the same locality or trade area.

**P05** (b) In each retail location, all retailers of cellular telephones shall post a large conspicuous sign, in lettering no smaller than 36-point type, that states the following: “Activation of any cellular telephone is not required and the advertised price of any cellular telephone is not contingent upon activation, acceptance, or denial of cellular service by any cellular provider.”
The sign shall be prominently displayed and visible to consumers and located in that area in each retail location where cellular telephones are displayed and purchased.

**P06** (c) No retailer of cellular telephones shall refuse to sell a cellular telephone to any customer solely on the basis of the customer’s refusal to activate the telephone with the provider of cellular service for whom the retailer is an agent.

**P07** Nothing herein shall preclude a retailer from limiting the number of cellular telephones that he or she is otherwise required under this subdivision to sell to any single customer.

**P08** The intent of this subdivision is to reaffirm the Legislature’s support for the Public Utilities Commission’s policy that makes illegal the act, or practice, of “bundling,” as defined and described in relevant decisions and orders of the commission.

**P09** (d) The Public Utilities Commission may adopt rules and regulations to fully implement and enforce the provisions of this section.

**P10** (e) Nothing in this section shall be interpreted to reduce, alter, or otherwise modify the authority of the California Public Utilities Commission to regulate, in any manner, or prohibit, the payment of commissions or rebates to distributors or vendors of cellular telephones.

**P11** The provisions of this section shall be effective only to the extent that they do not conflict with any applicable regulations, rules, or orders promulgated or issued by the Public Utilities Commission.

**P12** (f) This section shall become operative on January 1, 1994.
-/

/-!
## Choices made where the text is open

- P01 "10 percent of cost": rounded down to whole cents per the header; whether a court would round otherwise is not stated.
- P11: when a PUC rule conflicts, the section is "effective only to the extent" it does not conflict. Read plainly as the whole conflicting requirement not applying: the sign is treated as compliant, the refusal as permitted, and below-cost sale as not permitted under this section. Someone should confirm the sign case (alternatively non-compliance could be treated as not assessable).
- P07 "this subdivision" appears inside subdivision (c); read as limiting quantity per customer is always permitted (refusalIsQuantityLimit).
- P04 says "consistent with subdivision (d) of Section 17050"; that section is not provided, so no further conditions were added.
- P01 "Notwithstanding Section 17026" and what "cost" includes come from Section 17026, not in the file; costCents is taken as given.
- "Large conspicuous" and "prominently displayed" in P05 are subjective; modelled by signProminentlyLocated.
- "Bundling" (P08) is defined in PUC decisions not provided; not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P02 10% of cost is rounded down to whole cents; immaterial.
- P11 PUC conflict treated as making the sign requirement and refusal prohibition inoperative (compliant/permitted); fair reading. maxCostReductionCents ignores P11 by design.
- P12 operative date 1994-01-01 is not modelled; no date field.
- P01 reduction is also bounded by the commissions/rebates actually 'regularly earned'; no field for that amount.
-/

namespace CaliforniaLaw.BPC.S17026_1

/-- Facts about a cellular telephone sale or retail location (Bus. & Prof. Code 17026.1). -/
structure Case where
  /-- Cost of the phone in cents, as defined in Section 17026 (P01, P02). -/
  costCents : Nat := 0
  /-- The seller is a provider of cellular services (P04). -/
  isCellularServiceProvider : Bool := false
  /-- The sale below cost is a good faith endeavor to meet the legal market prices of competitors in the same locality or trade area (P04). -/
  belowCostSaleMeetsCompetitorPrices : Bool := false
  /-- The retailer is an agent of the cellular service provider in question (P06). -/
  retailerIsAgentOfProvider : Bool := false
  /-- The retailer refuses to sell solely because the customer refuses to activate with that provider (P06). -/
  refusalSolelyForNonActivation : Bool := false
  /-- The refusal is only a limit on the number of phones sold to a single customer that the retailer would otherwise have to sell (P07). -/
  refusalIsQuantityLimit : Bool := false
  /-- A sign is posted in the retail location (P05). -/
  signPosted : Bool := false
  /-- Lettering size of the sign in points (P05). -/
  signPointSize : Nat := 0
  /-- The sign states the exact required text (P05). -/
  signHasRequiredText : Bool := false
  /-- The sign is prominently displayed, visible, and located where phones are displayed and purchased (P05). -/
  signProminentlyLocated : Bool := false
  /-- Applying this section would conflict with an applicable Public Utilities Commission regulation, rule, or order (P11). -/
  conflictsWithPUC : Bool := false
  deriving DecidableEq, Repr

/-- Largest reduction of cost, in cents, that regularly earned retailer commissions or rebates may make: the greater of 10 percent of cost (rounded down) and 2000 cents (P01-P03). Ignores PUC conflict. -/
-- P01: "in no event shall the reduction exceed the greater of the following:"
-- P02: "Ten percent of cost, as defined in Section 17026."  P03: "Twenty dollars ($20)."
def maxCostReductionCents (c : Case) : Nat :=
  max (c.costCents / 10) 2000

/-- True if a cellular service provider may sell a phone below cost under this section (P04, P11). -/
-- P04: "providers of cellular services shall be permitted to sell cellular telephones below cost,
-- provided that sales below cost are a good faith endeavor to meet the legal market prices of competitors"
-- P11: "effective only to the extent that they do not conflict with any applicable regulations..."
def belowCostSalePermitted (c : Case) : Bool :=
  c.isCellularServiceProvider && c.belowCostSaleMeetsCompetitorPrices && !c.conflictsWithPUC

/-- True if the retailer's refusal to sell is permitted, i.e. not prohibited by subdivision (c) (P06, P07, P11). -/
-- P06: "No retailer of cellular telephones shall refuse to sell a cellular telephone to any customer
-- solely on the basis of the customer's refusal to activate the telephone with the provider of
-- cellular service for whom the retailer is an agent."
-- P07: "Nothing herein shall preclude a retailer from limiting the number of cellular telephones..."
-- P11: if the section conflicts with PUC rules it is not effective, so nothing is prohibited.
def refusalToSellPermitted (c : Case) : Bool :=
  !(c.retailerIsAgentOfProvider && c.refusalSolelyForNonActivation
    && !c.refusalIsQuantityLimit && !c.conflictsWithPUC)

/-- True if the retailer's sign meets the requirements of subdivision (b) (P05, P11). -/
-- P05: "post a large conspicuous sign, in lettering no smaller than 36-point type, that states the
-- following: ..." "The sign shall be prominently displayed and visible to consumers and located in
-- that area in each retail location where cellular telephones are displayed and purchased."
-- P11 conflict: plainest reading is that the requirement is not effective, so compliant (see questions).
def signCompliant (c : Case) : Bool :=
  c.conflictsWithPUC ||
  (c.signPosted && c.signPointSize >= 36 && c.signHasRequiredText && c.signProminentlyLocated)

#guard maxCostReductionCents ({ costCents := 20000 } : Case) == 2000
#guard maxCostReductionCents ({ costCents := 20010 } : Case) == 2001
#guard maxCostReductionCents ({ costCents := 19999 } : Case) == 2000
#guard maxCostReductionCents ({ costCents := 50000 } : Case) == 5000
#guard maxCostReductionCents ({} : Case) == 2000
#guard belowCostSalePermitted ({ isCellularServiceProvider := true, belowCostSaleMeetsCompetitorPrices := true } : Case) == true
#guard belowCostSalePermitted ({ isCellularServiceProvider := true } : Case) == false
#guard belowCostSalePermitted ({ belowCostSaleMeetsCompetitorPrices := true } : Case) == false
#guard belowCostSalePermitted ({ isCellularServiceProvider := true, belowCostSaleMeetsCompetitorPrices := true, conflictsWithPUC := true } : Case) == false
#guard refusalToSellPermitted ({ retailerIsAgentOfProvider := true, refusalSolelyForNonActivation := true } : Case) == false
#guard refusalToSellPermitted ({ retailerIsAgentOfProvider := true, refusalSolelyForNonActivation := true, refusalIsQuantityLimit := true } : Case) == true
#guard refusalToSellPermitted ({ refusalSolelyForNonActivation := true } : Case) == true
#guard refusalToSellPermitted ({ retailerIsAgentOfProvider := true, refusalSolelyForNonActivation := true, conflictsWithPUC := true } : Case) == true
#guard signCompliant ({ signPosted := true, signPointSize := 36, signHasRequiredText := true, signProminentlyLocated := true } : Case) == true
#guard signCompliant ({ signPosted := true, signPointSize := 35, signHasRequiredText := true, signProminentlyLocated := true } : Case) == false
#guard signCompliant ({ signPosted := true, signPointSize := 37, signHasRequiredText := true, signProminentlyLocated := false } : Case) == false
#guard signCompliant ({} : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- max: cost 0 (P01 P02 P03): greater of 0 and $20
#guard (maxCostReductionCents {costCents := 0} == 2000)

-- max: cost $200 exactly (P01 P02 P03): 10% = $20 = $20
#guard (maxCostReductionCents {costCents := 20000} == 2000)

-- max: cost $200.10 (P01 P02): 10% = 2001 cents > 2000
#guard (maxCostReductionCents {costCents := 20010} == 2001)

-- max: cost $200.09 (P01 P02 P03): 10% = 2000.9 rounded down to 2000
#guard (maxCostReductionCents {costCents := 20009} == 2000)

-- max: cost $199.90 (P01 P03): 10% = 1999 < 2000
#guard (maxCostReductionCents {costCents := 19990} == 2000)

-- max: cost $300 (P01 P02): 10% = $30
#guard (maxCostReductionCents {costCents := 30000} == 3000)

-- max: cost $255.55 (P01 P02): 10% = 2555.5 rounded down
#guard (maxCostReductionCents {costCents := 25555} == 2555)

-- max: cost $1000 (P01 P02): 10% = $100
#guard (maxCostReductionCents {costCents := 100000} == 10000)

-- below cost: provider meeting competitors (P04): good faith meeting competition
#guard (belowCostSalePermitted {isCellularServiceProvider := true, belowCostSaleMeetsCompetitorPrices := true} == true)

-- below cost: provider not meeting competitors (P04): must be good faith meeting competitors
#guard (belowCostSalePermitted {isCellularServiceProvider := true, belowCostSaleMeetsCompetitorPrices := false} == false)

-- below cost: not a provider (P04): only providers of cellular services
#guard (belowCostSalePermitted {isCellularServiceProvider := false, belowCostSaleMeetsCompetitorPrices := true} == false)

-- below cost: PUC conflict (P04 P11): section not effective where it conflicts with PUC
#guard (belowCostSalePermitted {isCellularServiceProvider := true, belowCostSaleMeetsCompetitorPrices := true, conflictsWithPUC := true} == false)

-- refusal: agent refuses solely for non-activation (P06): prohibited by subdivision (c)
#guard (refusalToSellPermitted {retailerIsAgentOfProvider := true, refusalSolelyForNonActivation := true} == false)

-- refusal: quantity limit (P06 P07): limiting number per customer not precluded
#guard (refusalToSellPermitted {retailerIsAgentOfProvider := true, refusalSolelyForNonActivation := true, refusalIsQuantityLimit := true} == true)

-- refusal: PUC conflict (P06 P11): section not effective where it conflicts
#guard (refusalToSellPermitted {retailerIsAgentOfProvider := true, refusalSolelyForNonActivation := true, conflictsWithPUC := true} == true)

-- refusal: not agent (P06): only activation with provider for whom retailer is agent
#guard (refusalToSellPermitted {retailerIsAgentOfProvider := false, refusalSolelyForNonActivation := true} == true)

-- refusal: not solely for non-activation (P06): prohibition only for refusal solely on that basis
#guard (refusalToSellPermitted {retailerIsAgentOfProvider := true, refusalSolelyForNonActivation := false} == true)

-- sign: compliant at 36 point (P05): no smaller than 36-point
#guard (signCompliant {signPosted := true, signPointSize := 36, signHasRequiredText := true, signProminentlyLocated := true} == true)

-- sign: 35 point (P05): smaller than 36-point
#guard (signCompliant {signPosted := true, signPointSize := 35, signHasRequiredText := true, signProminentlyLocated := true} == false)

-- sign: 37 point (P05): larger than 36-point
#guard (signCompliant {signPosted := true, signPointSize := 37, signHasRequiredText := true, signProminentlyLocated := true} == true)

-- sign: wrong text (P05): must state required text
#guard (signCompliant {signPosted := true, signPointSize := 36, signHasRequiredText := false, signProminentlyLocated := true} == false)

-- sign: not prominently located (P05): must be prominently displayed where phones are sold
#guard (signCompliant {signPosted := true, signPointSize := 36, signHasRequiredText := true, signProminentlyLocated := false} == false)

-- sign: not posted (P05): must post a sign
#guard (signCompliant {signPosted := false, signPointSize := 36, signHasRequiredText := true, signProminentlyLocated := true} == false)

-- sign: PUC conflict, no sign (P05 P11): section not effective where it conflicts
#guard (signCompliant {conflictsWithPUC := true} == true)

end CaliforniaLaw.BPC.S17026_1
