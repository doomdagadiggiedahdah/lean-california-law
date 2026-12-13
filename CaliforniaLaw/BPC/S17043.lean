/-!
# Business and Professions Code § 17043

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** It is unlawful for any person engaged in business within this State to sell any article or product at less than the cost thereof to such vendor, or to give away any article or product, for the purpose of injuring competitors or destroying competition.
-/

/-!
## Choices made where the text is open

- The words "for the purpose of injuring competitors or destroying competition" could attach only to the giveaway (the nearest clause) or to both the below-cost sale and the giveaway. I applied the purpose to both, as the header note suggests.
- The text says "the cost thereof to such vendor" and does not say how cost is worked out. The rule uses the given cost figure.
- A sale at exactly cost is treated as not "less than" cost, so it is lawful.
-/

/-!
## Points a checker marked as unclear or missing

- the code applies the purpose clause to both a below-cost sale and a giveaway. The sentence structure supports this.
-/

namespace CaliforniaLaw.BPC.S17043

/-- What the vendor did. Source: P01. -/
inductive Act where
  /-- Sold an article or product. -/
  | sale
  /-- Gave away an article or product. -/
  | giveaway
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one act of a vendor. -/
structure Case where
  /-- The person is engaged in business within California. Source: P01. -/
  engagedInBusinessInState : Bool := false
  /-- What the vendor did. Source: P01. -/
  act : Act := Act.other
  /-- Sale price in cents (for a sale). Source: P01. -/
  salePriceCents : Nat := 0
  /-- Cost of the article to the vendor, in cents. Source: P01. -/
  costToVendorCents : Nat := 0
  /-- The act was done for the purpose of injuring competitors or destroying competition. Source: P01. -/
  purposeToInjureCompetitorsOrDestroyCompetition : Bool := false
  deriving DecidableEq, Repr

/-- True if the act is unlawful under this section (sale below cost, or giveaway, with the prohibited purpose, by a person in business in California). Does NOT cover penalties or remedies. -/
-- "It is unlawful for any person engaged in business within this State to sell any article or product at less than the cost thereof to such vendor, or to give away any article or product, for the purpose of injuring competitors or destroying competition."
-- The purpose requirement is read as applying to both the below-cost sale and the giveaway.
-- A price exactly equal to cost is not "less than" cost.
def isUnlawful (c : Case) : Bool :=
  c.engagedInBusinessInState && c.purposeToInjureCompetitorsOrDestroyCompetition
    && (match c.act with
        | Act.sale => decide (c.salePriceCents < c.costToVendorCents)
        | Act.giveaway => true
        | Act.other => false)

#guard isUnlawful { engagedInBusinessInState := true, act := Act.sale, salePriceCents := 99, costToVendorCents := 100, purposeToInjureCompetitorsOrDestroyCompetition := true }
#guard !isUnlawful { engagedInBusinessInState := true, act := Act.sale, salePriceCents := 100, costToVendorCents := 100, purposeToInjureCompetitorsOrDestroyCompetition := true }
#guard !isUnlawful { engagedInBusinessInState := true, act := Act.sale, salePriceCents := 101, costToVendorCents := 100, purposeToInjureCompetitorsOrDestroyCompetition := true }
#guard !isUnlawful { engagedInBusinessInState := true, act := Act.sale, salePriceCents := 50, costToVendorCents := 100, purposeToInjureCompetitorsOrDestroyCompetition := false }
#guard !isUnlawful { engagedInBusinessInState := false, act := Act.sale, salePriceCents := 50, costToVendorCents := 100, purposeToInjureCompetitorsOrDestroyCompetition := true }
#guard isUnlawful { engagedInBusinessInState := true, act := Act.giveaway, purposeToInjureCompetitorsOrDestroyCompetition := true }
#guard !isUnlawful { engagedInBusinessInState := true, act := Act.giveaway, purposeToInjureCompetitorsOrDestroyCompetition := false }
#guard !isUnlawful { engagedInBusinessInState := false, act := Act.giveaway, purposeToInjureCompetitorsOrDestroyCompetition := true }
#guard !isUnlawful { engagedInBusinessInState := true, act := Act.other, salePriceCents := 0, costToVendorCents := 100, purposeToInjureCompetitorsOrDestroyCompetition := true }
#guard isUnlawful { engagedInBusinessInState := true, act := Act.sale, salePriceCents := 0, costToVendorCents := 1, purposeToInjureCompetitorsOrDestroyCompetition := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sale one cent below cost with purpose (P01): less than cost
#guard (isUnlawful {engagedInBusinessInState := true, act := Act.sale, salePriceCents := 99, costToVendorCents := 100, purposeToInjureCompetitorsOrDestroyCompetition := true} == true)

-- sale at cost (P01): not less than cost
#guard (isUnlawful {engagedInBusinessInState := true, act := Act.sale, salePriceCents := 100, costToVendorCents := 100, purposeToInjureCompetitorsOrDestroyCompetition := true} == false)

-- sale above cost (P01): above cost
#guard (isUnlawful {engagedInBusinessInState := true, act := Act.sale, salePriceCents := 101, costToVendorCents := 100, purposeToInjureCompetitorsOrDestroyCompetition := true} == false)

-- sale below cost without purpose (P01): purpose required
#guard (isUnlawful {engagedInBusinessInState := true, act := Act.sale, salePriceCents := 50, costToVendorCents := 100, purposeToInjureCompetitorsOrDestroyCompetition := false} == false)

-- sale below cost, not in state business (P01): must be engaged in business in the State
#guard (isUnlawful {engagedInBusinessInState := false, act := Act.sale, salePriceCents := 50, costToVendorCents := 100, purposeToInjureCompetitorsOrDestroyCompetition := true} == false)

-- giveaway with purpose (P01): give away for prohibited purpose
#guard (isUnlawful {engagedInBusinessInState := true, act := Act.giveaway, purposeToInjureCompetitorsOrDestroyCompetition := true} == true)

-- giveaway without purpose (P01): purpose required
#guard (isUnlawful {engagedInBusinessInState := true, act := Act.giveaway, purposeToInjureCompetitorsOrDestroyCompetition := false} == false)

-- giveaway not in state (P01): must be in business in State
#guard (isUnlawful {engagedInBusinessInState := false, act := Act.giveaway, purposeToInjureCompetitorsOrDestroyCompetition := true} == false)

-- giveaway, price fields ignored (P01): giveaway needs no below-cost test
#guard (isUnlawful {engagedInBusinessInState := true, act := Act.giveaway, salePriceCents := 500, costToVendorCents := 100, purposeToInjureCompetitorsOrDestroyCompetition := true} == true)

-- other act below cost (P01): neither a sale nor a giveaway
#guard (isUnlawful {engagedInBusinessInState := true, act := Act.other, salePriceCents := 50, costToVendorCents := 100, purposeToInjureCompetitorsOrDestroyCompetition := true} == false)

-- sale at zero, cost one cent (P01): 0 < 1
#guard (isUnlawful {engagedInBusinessInState := true, act := Act.sale, salePriceCents := 0, costToVendorCents := 1, purposeToInjureCompetitorsOrDestroyCompetition := true} == true)

-- sale at zero, cost zero (P01): not less than cost
#guard (isUnlawful {engagedInBusinessInState := true, act := Act.sale, salePriceCents := 0, costToVendorCents := 0, purposeToInjureCompetitorsOrDestroyCompetition := true} == false)

-- default (P01): nothing
#guard (isUnlawful {} == false)

end CaliforniaLaw.BPC.S17043
