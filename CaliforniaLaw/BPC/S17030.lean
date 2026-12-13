/-!
# Business and Professions Code § 17030

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** “Loss leader” means any article or product sold at less than cost:

**P02** (a) Where the purpose is to induce, promote or encourage the purchase of other merchandise; or

**P03** (b) Where the effect is a tendency or capacity to mislead or deceive purchasers or prospective purchasers; or

**P04** (c) Where the effect is to divert trade from or otherwise injure competitors.
-/

/-!
## Choices made where the text is open

- "Cost" is not defined in this section (for example whether it includes overhead or delivery); the header's single cost figure is used.
- "Purpose" in (a) and "tendency or capacity" or "effect" in (b) and (c) are facts for a court to find; taken from the header booleans.
- Each of (a), (b), (c) alone suffices ("or"); sale at exactly cost is not "less than cost".
-/

namespace CaliforniaLaw.BPC.S17030

/-- Facts about the sale of one article (Business and Professions Code 17030). -/
structure Case where
  /-- Price at which the article was sold, in cents (P01). -/
  salePriceCents : Nat := 0
  /-- Cost of the article, in cents (P01). -/
  costCents : Nat := 0
  /-- The purpose is to induce, promote or encourage purchase of other merchandise (P02). -/
  purposeInduceOtherPurchases : Bool := false
  /-- The effect is a tendency or capacity to mislead or deceive purchasers or prospective purchasers (P03). -/
  effectMislead : Bool := false
  /-- The effect is to divert trade from or otherwise injure competitors (P04). -/
  effectInjureCompetitors : Bool := false
  deriving DecidableEq, Repr

/-- Whether the article is a "loss leader" (1 = yes, 0 = no): sold below cost and at least one of
the three conditions (a), (b), (c) holds. Does NOT cover whether the sale is otherwise unlawful. -/
/- "'Loss leader' means any article or product sold at less than cost: (a) Where the purpose is to
induce, promote or encourage the purchase of other merchandise; or (b) Where the effect is a tendency
or capacity to mislead or deceive purchasers or prospective purchasers; or (c) Where the effect is to
divert trade from or otherwise injure competitors."
Below cost AND at least one of (a), (b), (c). Sale at exactly cost is not "less than cost". -/
def isLossLeader (c : Case) : Nat :=
  if decide (c.salePriceCents < c.costCents)
     && (c.purposeInduceOtherPurchases || c.effectMislead || c.effectInjureCompetitors)
  then 1 else 0

#guard isLossLeader { salePriceCents := 99, costCents := 100, purposeInduceOtherPurchases := true } = 1
#guard isLossLeader { salePriceCents := 100, costCents := 100, purposeInduceOtherPurchases := true } = 0
#guard isLossLeader { salePriceCents := 101, costCents := 100, purposeInduceOtherPurchases := true } = 0
#guard isLossLeader { salePriceCents := 99, costCents := 100 } = 0
#guard isLossLeader { salePriceCents := 99, costCents := 100, effectMislead := true } = 1
#guard isLossLeader { salePriceCents := 99, costCents := 100, effectInjureCompetitors := true } = 1
#guard isLossLeader { salePriceCents := 0, costCents := 1, effectInjureCompetitors := true } = 1
#guard isLossLeader { salePriceCents := 0, costCents := 0, effectInjureCompetitors := true } = 0
#guard isLossLeader { salePriceCents := 50, costCents := 100, purposeInduceOtherPurchases := true, effectMislead := true, effectInjureCompetitors := true } = 1
#guard isLossLeader {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one cent below cost, inducement (P01 P02): below cost with purpose (a)
#guard (isLossLeader ({salePriceCents := 99, costCents := 100, purposeInduceOtherPurchases := true} : Case) == 1)

-- at cost, inducement (P01 P02): not less than cost
#guard (isLossLeader ({salePriceCents := 100, costCents := 100, purposeInduceOtherPurchases := true} : Case) == 0)

-- above cost, inducement (P01 P02): above cost
#guard (isLossLeader ({salePriceCents := 101, costCents := 100, purposeInduceOtherPurchases := true} : Case) == 0)

-- below cost, no condition (P01): needs (a), (b) or (c)
#guard (isLossLeader ({salePriceCents := 50, costCents := 100} : Case) == 0)

-- below cost, mislead (P01 P03): condition (b)
#guard (isLossLeader ({salePriceCents := 50, costCents := 100, effectMislead := true} : Case) == 1)

-- below cost, injure competitors (P01 P04): condition (c)
#guard (isLossLeader ({salePriceCents := 50, costCents := 100, effectInjureCompetitors := true} : Case) == 1)

-- below cost, all conditions (P01 P02 P03 P04): conditions are alternatives
#guard (isLossLeader ({salePriceCents := 50, costCents := 100, purposeInduceOtherPurchases := true, effectMislead := true, effectInjureCompetitors := true} : Case) == 1)

-- at cost, all conditions (P01): not sold below cost
#guard (isLossLeader ({salePriceCents := 100, costCents := 100, purposeInduceOtherPurchases := true, effectMislead := true, effectInjureCompetitors := true} : Case) == 0)

-- free item, mislead (P01 P03): 0 < 1
#guard (isLossLeader ({salePriceCents := 0, costCents := 1, effectMislead := true} : Case) == 1)

-- zero cost zero price (P01): not less than cost
#guard (isLossLeader ({salePriceCents := 0, costCents := 0, effectInjureCompetitors := true} : Case) == 0)

-- above cost, mislead (P01 P03): above cost
#guard (isLossLeader ({salePriceCents := 101, costCents := 100, effectMislead := true} : Case) == 0)

-- one under, injure (P01 P04): below cost with (c)
#guard (isLossLeader ({salePriceCents := 99, costCents := 100, effectInjureCompetitors := true} : Case) == 1)

-- defaults (P01): price equals cost, no condition
#guard (isLossLeader ({} : Case) == 0)

end CaliforniaLaw.BPC.S17030
