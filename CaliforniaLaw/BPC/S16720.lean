/-!
# Business and Professions Code § 16720

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** A trust is a combination of capital, skill or acts by two or more persons for any of the following purposes:

**P02** (a) To create or carry out restrictions in trade or commerce.

**P03** (b) To limit or reduce the production, or increase the price of merchandise or of any commodity.

**P04** (c) To prevent competition in manufacturing, making, transportation, sale or purchase of merchandise, produce or any commodity.

**P05** (d) To fix at any standard or
figure, whereby its price to the public or consumer shall be in any manner controlled or established, any article or commodity of merchandise, produce or commerce intended for sale, barter, use or consumption in this State.

**P06** (e) To make or enter into or execute or carry out any contracts, obligations or agreements of any kind or description, by which they do all or any or any combination of any of the following:

**P07** (1) Bind themselves not to sell, dispose of or transport any article or any commodity or any article of trade, use, merchandise, commerce or consumption below a common standard figure, or fixed value.

**P08** (2) Agree in any manner to keep the price of such article, commodity or transportation at a fixed or graduated figure.

**P09** (3) Establish or settle the
price of any article, commodity or transportation between them or themselves and others, so as directly or indirectly to preclude a free and unrestricted competition among themselves, or any purchasers or consumers in the sale or transportation of any such article or commodity.

**P10** (4) Agree to pool, combine or directly or indirectly unite any interests that they may have connected with the sale or transportation of any such article or commodity, that its price might in any manner be affected.
-/

/-!
## Choices made where the text is open

- Item (e) is read as one more alternative purpose: making or carrying out any one of the contract types in (e)(1)-(4) is enough. The lead-in "all or any or any combination" is read as "any one or more". A person should confirm.
- "Two or more persons" is taken as the count of persons, with no test of whether they are separate legal entities.
-/

/-!
## Points a checker marked as unclear or missing

- The (e) contract types are modeled as flags for the agreement content, without a separate 'made or carried out a contract' fact. Each flag's doc includes the agreement, so this is a fair encoding.
-/

namespace CaliforniaLaw.BPC.S16720

/-- Facts about one combination of persons (BPC 16720). -/
structure Case where
  /-- Number of persons in the combination (P01 requires two or more). -/
  numberOfPersons : Nat := 0
  /-- The combination is of capital, skill or acts (P01). -/
  combinesCapitalSkillOrActs : Bool := false
  /-- Purpose: to create or carry out restrictions in trade or commerce (P02). -/
  purposeRestrictTrade : Bool := false
  /-- Purpose: to limit or reduce production, or increase the price, of merchandise or
  any commodity (P03). -/
  purposeLimitProductionOrRaisePrice : Bool := false
  /-- Purpose: to prevent competition in manufacturing, making, transportation, sale or
  purchase of merchandise, produce or any commodity (P04). -/
  purposePreventCompetition : Bool := false
  /-- Purpose: to fix a price or figure by which the price to the public or consumer of an
  article intended for sale, barter, use or consumption in California is controlled or
  established (P05). -/
  purposeFixPriceToPublic : Bool := false
  /-- They make or carry out a contract or agreement binding themselves not to sell,
  dispose of or transport an article below a common standard figure or fixed value (P07). -/
  agreeNotSellBelowFixedFigure : Bool := false
  /-- They agree to keep the price of an article, commodity or transportation at a fixed
  or graduated figure (P08). -/
  agreeKeepPriceFixed : Bool := false
  /-- They establish or settle a price among themselves and others so as directly or
  indirectly to preclude free and unrestricted competition (P09). -/
  agreeSettlePricePrecludeCompetition : Bool := false
  /-- They agree to pool, combine or unite interests connected with sale or
  transportation of such an article so that its price might be affected (P10). -/
  agreePoolInterestsAffectPrice : Bool := false
  deriving DecidableEq, Repr

/-- True if the combination is a "trust" as defined: two or more persons combining
capital, skill or acts for at least one listed purpose (including the contract types in
(e)). It does NOT say whether a trust is unlawful or what penalty applies. -/
-- "A trust is a combination of capital, skill or acts by two or more persons for any of
-- the following purposes: (a) ... (b) ... (c) ... (d) ... (e) To make or enter into or
-- execute or carry out any contracts ... by which they do all or any or any combination
-- of any of the following: (1) ... (2) ... (3) ... (4) ..."
-- Reading: the number test and the combination test both must hold, and at least one of
-- the purposes (a)-(d) or at least one of the contract types (e)(1)-(4).
def isTrust (c : Case) : Bool :=
  decide (2 ≤ c.numberOfPersons) && c.combinesCapitalSkillOrActs &&
    (c.purposeRestrictTrade || c.purposeLimitProductionOrRaisePrice
      || c.purposePreventCompetition || c.purposeFixPriceToPublic
      || c.agreeNotSellBelowFixedFigure || c.agreeKeepPriceFixed
      || c.agreeSettlePricePrecludeCompetition || c.agreePoolInterestsAffectPrice)

#guard isTrust { numberOfPersons := 2, combinesCapitalSkillOrActs := true, purposeRestrictTrade := true } = true
#guard isTrust { numberOfPersons := 1, combinesCapitalSkillOrActs := true, purposeRestrictTrade := true } = false
#guard isTrust { numberOfPersons := 3, combinesCapitalSkillOrActs := true, purposeRestrictTrade := true } = true
#guard isTrust { numberOfPersons := 0, combinesCapitalSkillOrActs := true, purposeRestrictTrade := true } = false
#guard isTrust { numberOfPersons := 2, combinesCapitalSkillOrActs := true } = false
#guard isTrust { numberOfPersons := 2, purposeRestrictTrade := true } = false
#guard isTrust { numberOfPersons := 2, combinesCapitalSkillOrActs := true, purposeLimitProductionOrRaisePrice := true } = true
#guard isTrust { numberOfPersons := 2, combinesCapitalSkillOrActs := true, purposePreventCompetition := true } = true
#guard isTrust { numberOfPersons := 2, combinesCapitalSkillOrActs := true, purposeFixPriceToPublic := true } = true
#guard isTrust { numberOfPersons := 2, combinesCapitalSkillOrActs := true, agreeNotSellBelowFixedFigure := true } = true
#guard isTrust { numberOfPersons := 2, combinesCapitalSkillOrActs := true, agreeKeepPriceFixed := true } = true
#guard isTrust { numberOfPersons := 2, combinesCapitalSkillOrActs := true, agreeSettlePricePrecludeCompetition := true } = true
#guard isTrust { numberOfPersons := 2, combinesCapitalSkillOrActs := true, agreePoolInterestsAffectPrice := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- two persons restrict trade (P01 P02): two or more persons, purpose (a)
#guard (isTrust { numberOfPersons := 2, combinesCapitalSkillOrActs := true, purposeRestrictTrade := true } == true)

-- one person restrict trade (P01 P02): needs two or more persons
#guard (isTrust { numberOfPersons := 1, combinesCapitalSkillOrActs := true, purposeRestrictTrade := true } == false)

-- zero persons (P01): needs two or more persons
#guard (isTrust { numberOfPersons := 0, combinesCapitalSkillOrActs := true, purposeRestrictTrade := true } == false)

-- three persons limit production (P01 P03): purpose (b), more than two persons
#guard (isTrust { numberOfPersons := 3, combinesCapitalSkillOrActs := true, purposeLimitProductionOrRaisePrice := true } == true)

-- prevent competition (P01 P04): purpose (c)
#guard (isTrust { numberOfPersons := 2, combinesCapitalSkillOrActs := true, purposePreventCompetition := true } == true)

-- fix price to public (P01 P05): purpose (d)
#guard (isTrust { numberOfPersons := 2, combinesCapitalSkillOrActs := true, purposeFixPriceToPublic := true } == true)

-- agree not to sell below fixed figure (P01 P06 P07): (e)(1)
#guard (isTrust { numberOfPersons := 2, combinesCapitalSkillOrActs := true, agreeNotSellBelowFixedFigure := true } == true)

-- agree to keep price fixed (P01 P06 P08): (e)(2)
#guard (isTrust { numberOfPersons := 2, combinesCapitalSkillOrActs := true, agreeKeepPriceFixed := true } == true)

-- settle price precluding competition (P01 P06 P09): (e)(3)
#guard (isTrust { numberOfPersons := 2, combinesCapitalSkillOrActs := true, agreeSettlePricePrecludeCompetition := true } == true)

-- pool interests to affect price (P01 P06 P10): (e)(4)
#guard (isTrust { numberOfPersons := 2, combinesCapitalSkillOrActs := true, agreePoolInterestsAffectPrice := true } == true)

-- combination with no listed purpose (P01): must be for one of the listed purposes
#guard (isTrust { numberOfPersons := 2, combinesCapitalSkillOrActs := true } == false)

-- no combination of capital, skill or acts (P01 P02): a trust is a combination of capital, skill or acts
#guard (isTrust { numberOfPersons := 2, combinesCapitalSkillOrActs := false, purposeRestrictTrade := true } == false)

-- one person with every purpose (P01): one person never enough
#guard (isTrust { numberOfPersons := 1, combinesCapitalSkillOrActs := true, purposeRestrictTrade := true, purposeLimitProductionOrRaisePrice := true, purposePreventCompetition := true, purposeFixPriceToPublic := true, agreeNotSellBelowFixedFigure := true, agreeKeepPriceFixed := true, agreeSettlePricePrecludeCompetition := true, agreePoolInterestsAffectPrice := true } == false)

-- five persons, several purposes (P01 P03 P08): any one purpose suffices
#guard (isTrust { numberOfPersons := 5, combinesCapitalSkillOrActs := true, purposeLimitProductionOrRaisePrice := true, agreeKeepPriceFixed := true } == true)

end CaliforniaLaw.BPC.S16720
