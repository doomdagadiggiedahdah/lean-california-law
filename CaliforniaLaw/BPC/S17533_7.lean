/-!
# Business and Professions Code § 17533.7

Status: **passed**

## The law

Stats. 2015, Ch. 238, Sec. 1 (SB 633, 2015-16 session). In force from 2016-01-01.

**P01** (a) It is unlawful for any person, firm, corporation, or association to sell or offer for sale in this state any merchandise on which merchandise or on its container there appears the words “Made in U.S.A.,” “Made in America,” “U.S.A.,” or similar words if the merchandise or any article, unit, or part thereof, has been entirely or substantially made, manufactured, or produced outside of the United States.

**P02** (b) This section shall not apply to merchandise made, manufactured, or produced in the United States that has one or more articles, units, or parts from outside of the United States, if all of the articles, units, or parts of the merchandise obtained from outside the United States constitute not more than 5 percent of the final wholesale value of the manufactured product.

**P03** (c) (1) This section shall not apply to merchandise made, manufactured, or produced in the United States that has one or more articles, units, or parts from outside of the United States, if both of the following apply:

**P04** (A) The manufacturer of the merchandise shows that it can neither produce the article, unit, or part within the United States nor obtain the article, unit, or part of the merchandise from a domestic source.

**P05** (B) All of the articles, units, or parts of the merchandise obtained from outside the United States constitute not more than 10 percent of the final wholesale value of the manufactured product.

**P06** (2) The determination that the article, unit, or part of the merchandise cannot be made, manufactured, produced, or obtained within the United States from a domestic source shall not be based on the cost of the article, unit, or part.

**P07** (d) This section shall not apply to merchandise sold for resale to consumers outside of California.

**P08** (e) For purposes of this section, merchandise sold or offered for sale outside of California shall not be deemed mislabeled if the label conforms to the law of the forum state or country within which they are sold or offered for
sale.
-/

/-!
## Choices made where the text is open

- (a) says "entirely or substantially made ... outside" applies to the merchandise "or any article, unit, or part thereof". I read a foreign part as triggering (a) whenever hasForeignParts is true, with (b)/(c) as the exemptions. Is that right? A foreign part that is not "substantial" might not trigger (a) at all.
- (b) and (c) apply to merchandise "made ... in the United States". I deny the exemption if the merchandise itself was made substantially outside the US.
- (e) "the law of the forum state or country" could be read as covering sales inside California too, or as an exemption only when the item is sold outside California. I use the plainest reading: it applies only if soldOrOfferedOutsideCalifornia is true, and it overrides the rest. It applies even if the item is also offered in California.
- (c)(2) says unavailability cannot be "based on the cost". I read this to mean any reliance on cost defeats the (c) exemption. A showing that rests partly on cost is not covered by the header.
- Exactly 5% (500 basis points) and exactly 10% (1000 basis points) are exempt ("not more than"). The two percentages are computed over the "final wholesale value", which the header supplies as basis points.
- The 10% exemption needs the foreign parts together to be at most 10%. It is not clear whether (c) can be combined with (b) where the total is at most 5%. In that case (b) already exempts.
- (d) says "sold for resale to consumers outside of California". It is unclear whether this covers offers for sale. I apply the header flag as given.
- Merchandise sold in California and also outside California, with a label that conforms to the forum law (P08). It's unclear how "not deemed mislabeled" interacts with sales inside California.
- madeEntirelyOrSubstantiallyOutsideUS = true together with hasForeignParts and a low percentage. The (b) and (c) exceptions apply only to merchandise made in the US, so these facts contradict each other.
- hasForeignParts = true with foreignPartsBasisPoints = 0.
-/

/-!
## Points a checker marked as unclear or missing

- hasForeignParts is treated as satisfying P01's 'any article, unit, or part thereof has been entirely or substantially made ... outside of the United States'. That is a fair reading.
- P08 — when merchandise is offered both in California and elsewhere and the label conforms to the forum's law, the code still treats the California offer as unlawful. That fits P01's 'in this state' wording.
- the 'made in the United States' condition for exceptions (b) and (c) is modeled only as the negation of madeEntirelyOrSubstantiallyOutsideUS. There is no separate fact for where the merchandise was finally made.
-/

namespace CaliforniaLaw.BPC.S17533_7

/-- Facts about merchandise labeled "Made in U.S.A." or similar (P01-P08). -/
structure Case where
  /-- The merchandise is sold or offered for sale in this state (California) (P01). -/
  soldOrOfferedInCalifornia : Bool := false
  /-- The merchandise or its container bears "Made in U.S.A.", "Made in America", "U.S.A." or similar words (P01). -/
  bearsMadeInUSALabel : Bool := false
  /-- The merchandise itself was entirely or substantially made, manufactured or produced outside the United States (P01). -/
  madeEntirelyOrSubstantiallyOutsideUS : Bool := false
  /-- The merchandise was made in the US but one or more articles, units or parts of it come from outside the US (P01-P03). -/
  hasForeignParts : Bool := false
  /-- All foreign articles, units or parts together, as a share of the final wholesale value of the manufactured product, in basis points (hundredths of a percent; 500 = 5%) (P02, P05). -/
  foreignPartsBasisPoints : Nat := 0
  /-- The manufacturer shows it can neither produce the foreign part in the US nor obtain it from a domestic source (P04). -/
  manufacturerShowsUnavailableDomestically : Bool := false
  /-- That showing of unavailability rests on the cost of the part (P06). -/
  unavailabilityBasedOnCost : Bool := false
  /-- The merchandise is sold for resale to consumers outside California (P07). -/
  soldForResaleToConsumersOutsideCalifornia : Bool := false
  /-- The merchandise is sold or offered for sale outside California (P08). -/
  soldOrOfferedOutsideCalifornia : Bool := false
  /-- The label conforms to the law of the forum state or country where it is sold or offered (P08). -/
  labelConformsToForumLaw : Bool := false
  deriving DecidableEq, Repr

-- Helper: subdivision (b).
-- "This section shall not apply to merchandise made, manufactured, or produced in the United States
-- that has one or more articles, units, or parts from outside of the United States, if all of the
-- articles, units, or parts of the merchandise obtained from outside the United States constitute
-- not more than 5 percent of the final wholesale value of the manufactured product."
-- Only for merchandise made in the US (so not when the merchandise itself was made abroad).
def exemptFivePercent (c : Case) : Bool :=
  c.hasForeignParts && !c.madeEntirelyOrSubstantiallyOutsideUS
    && decide (c.foreignPartsBasisPoints ≤ 500)

-- Helper: subdivision (c).
-- "(1) ... if both of the following apply: (A) The manufacturer ... shows that it can neither produce
-- the article, unit, or part within the United States nor obtain [it] from a domestic source.
-- (B) All of the articles, units, or parts ... obtained from outside the United States constitute
-- not more than 10 percent of the final wholesale value ... (2) The determination that the
-- article, unit, or part ... cannot be made ... within the United States from a domestic source
-- shall not be based on the cost of the article, unit, or part."
def exemptTenPercent (c : Case) : Bool :=
  c.hasForeignParts && !c.madeEntirelyOrSubstantiallyOutsideUS
    && c.manufacturerShowsUnavailableDomestically && !c.unavailabilityBasedOnCost
    && decide (c.foreignPartsBasisPoints ≤ 1000)

/-- Whether selling or offering this merchandise violates the section (true = unlawful).
It does NOT cover penalties or remedies. -/
-- P01: "It is unlawful for any person ... to sell or offer for sale in this state any merchandise on
-- which merchandise or on its container there appears the words 'Made in U.S.A.,' 'Made in America,'
-- 'U.S.A.,' or similar words if the merchandise or any article, unit, or part thereof, has been
-- entirely or substantially made, manufactured, or produced outside of the United States."
-- (d): "This section shall not apply to merchandise sold for resale to consumers outside of California."
-- (e): "merchandise sold or offered for sale outside of California shall not be deemed mislabeled if
-- the label conforms to the law of the forum state or country within which they are sold or offered for sale."
-- Reading of (e): it only says a sale OUTSIDE California is not mislabeled if the label follows the
-- forum's law. The violation in (a) needs a sale or offer IN California, so a conforming sale
-- elsewhere never excuses an offer in California. (e) therefore adds no condition here:
-- a sale only outside California is already lawful because soldOrOfferedInCalifornia is false.
def isUnlawful (c : Case) : Bool :=
  c.soldOrOfferedInCalifornia
  && c.bearsMadeInUSALabel
  && (c.madeEntirelyOrSubstantiallyOutsideUS || c.hasForeignParts)
  && !exemptFivePercent c
  && !exemptTenPercent c
  && !c.soldForResaleToConsumersOutsideCalifornia

/-- Test base: labeled, sold in California, made in the US with foreign parts. -/
def usaBase : Case :=
  { soldOrOfferedInCalifornia := true, bearsMadeInUSALabel := true,
    hasForeignParts := true, foreignPartsBasisPoints := 501 }

#guard isUnlawful usaBase == true
#guard isUnlawful { usaBase with foreignPartsBasisPoints := 500 } == false
#guard isUnlawful { usaBase with foreignPartsBasisPoints := 499 } == false
#guard isUnlawful { usaBase with manufacturerShowsUnavailableDomestically := true } == false
#guard isUnlawful { usaBase with manufacturerShowsUnavailableDomestically := true, foreignPartsBasisPoints := 1000 } == false
#guard isUnlawful { usaBase with manufacturerShowsUnavailableDomestically := true, foreignPartsBasisPoints := 1001 } == true
#guard isUnlawful { usaBase with manufacturerShowsUnavailableDomestically := true, unavailabilityBasedOnCost := true } == true
#guard isUnlawful { usaBase with madeEntirelyOrSubstantiallyOutsideUS := true, foreignPartsBasisPoints := 0 } == true
#guard isUnlawful { usaBase with hasForeignParts := false, madeEntirelyOrSubstantiallyOutsideUS := true, foreignPartsBasisPoints := 0 } == true
#guard isUnlawful { usaBase with hasForeignParts := false, foreignPartsBasisPoints := 0 } == false
#guard isUnlawful { usaBase with bearsMadeInUSALabel := false } == false
#guard isUnlawful { usaBase with soldOrOfferedInCalifornia := false } == false
#guard isUnlawful { usaBase with soldForResaleToConsumersOutsideCalifornia := true } == false
#guard isUnlawful { usaBase with soldOrOfferedOutsideCalifornia := true, labelConformsToForumLaw := true } == true
#guard isUnlawful { usaBase with soldOrOfferedOutsideCalifornia := true, labelConformsToForumLaw := false } == true
#guard isUnlawful { usaBase with soldOrOfferedInCalifornia := false, soldOrOfferedOutsideCalifornia := true, labelConformsToForumLaw := true } == false
#guard isUnlawful { bearsMadeInUSALabel := true, soldOrOfferedInCalifornia := true, madeEntirelyOrSubstantiallyOutsideUS := true, soldOrOfferedOutsideCalifornia := true, labelConformsToForumLaw := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- foreign-made labeled USA in CA (P01): basic violation
#guard (isUnlawful {soldOrOfferedInCalifornia := true, bearsMadeInUSALabel := true, madeEntirelyOrSubstantiallyOutsideUS := true} == true)

-- not sold in CA (P01): only sale in this state
#guard (isUnlawful {soldOrOfferedInCalifornia := false, bearsMadeInUSALabel := true, madeEntirelyOrSubstantiallyOutsideUS := true} == false)

-- no label (P01): needs USA label
#guard (isUnlawful {soldOrOfferedInCalifornia := true, bearsMadeInUSALabel := false, madeEntirelyOrSubstantiallyOutsideUS := true} == false)

-- all domestic (P01): nothing made outside US
#guard (isUnlawful {soldOrOfferedInCalifornia := true, bearsMadeInUSALabel := true} == false)

-- foreign parts exactly 5% (P01 P02): not more than 5 percent
#guard (isUnlawful {soldOrOfferedInCalifornia := true, bearsMadeInUSALabel := true, hasForeignParts := true, foreignPartsBasisPoints := 500} == false)

-- foreign parts 4.99% (P02): under 5 percent
#guard (isUnlawful {soldOrOfferedInCalifornia := true, bearsMadeInUSALabel := true, hasForeignParts := true, foreignPartsBasisPoints := 499} == false)

-- foreign parts 5.01% no showing (P01 P02 P03): over 5% and (c) not shown
#guard (isUnlawful {soldOrOfferedInCalifornia := true, bearsMadeInUSALabel := true, hasForeignParts := true, foreignPartsBasisPoints := 501} == true)

-- foreign parts 8% no showing (P02 P04): (c)(1)(A) not met
#guard (isUnlawful {soldOrOfferedInCalifornia := true, bearsMadeInUSALabel := true, hasForeignParts := true, foreignPartsBasisPoints := 800} == true)

-- 10% with showing (P03 P04 P05): not more than 10% plus showing
#guard (isUnlawful {soldOrOfferedInCalifornia := true, bearsMadeInUSALabel := true, hasForeignParts := true, foreignPartsBasisPoints := 1000, manufacturerShowsUnavailableDomestically := true} == false)

-- 9.99% with showing (P03 P05): under 10% plus showing
#guard (isUnlawful {soldOrOfferedInCalifornia := true, bearsMadeInUSALabel := true, hasForeignParts := true, foreignPartsBasisPoints := 999, manufacturerShowsUnavailableDomestically := true} == false)

-- 10.01% with showing (P05): over 10%
#guard (isUnlawful {soldOrOfferedInCalifornia := true, bearsMadeInUSALabel := true, hasForeignParts := true, foreignPartsBasisPoints := 1001, manufacturerShowsUnavailableDomestically := true} == true)

-- 10% showing based on cost (P06): determination may not rest on cost
#guard (isUnlawful {soldOrOfferedInCalifornia := true, bearsMadeInUSALabel := true, hasForeignParts := true, foreignPartsBasisPoints := 1000, manufacturerShowsUnavailableDomestically := true, unavailabilityBasedOnCost := true} == true)

-- 4% showing based on cost (P02 P06): (b) applies regardless
#guard (isUnlawful {soldOrOfferedInCalifornia := true, bearsMadeInUSALabel := true, hasForeignParts := true, foreignPartsBasisPoints := 400, manufacturerShowsUnavailableDomestically := true, unavailabilityBasedOnCost := true} == false)

-- foreign parts no label (P01): needs label
#guard (isUnlawful {soldOrOfferedInCalifornia := true, bearsMadeInUSALabel := false, hasForeignParts := true, foreignPartsBasisPoints := 2000} == false)

-- resale outside CA (P07): (d)
#guard (isUnlawful {soldOrOfferedInCalifornia := true, bearsMadeInUSALabel := true, madeEntirelyOrSubstantiallyOutsideUS := true, soldForResaleToConsumersOutsideCalifornia := true} == false)

-- resale outside CA foreign parts 20% (P07): (d)
#guard (isUnlawful {soldOrOfferedInCalifornia := true, bearsMadeInUSALabel := true, hasForeignParts := true, foreignPartsBasisPoints := 2000, soldForResaleToConsumersOutsideCalifornia := true} == false)

-- foreign parts 20% in CA (P01): over 10%
#guard (isUnlawful {soldOrOfferedInCalifornia := true, bearsMadeInUSALabel := true, hasForeignParts := true, foreignPartsBasisPoints := 2000, manufacturerShowsUnavailableDomestically := true} == true)

-- audit 1 case 0 (whole section): The goods are offered in California with a U.S.A. label and were substantially made abroad, so subdivision (a) is violated. The (b)/(c) exemptions cover only merchandise made in the U.S. Subdivision (e) only shields sales 'outside of California' that follow forum law. Conforming sales elsewhere do not excuse the offer in California.
#guard (isUnlawful { soldOrOfferedInCalifornia := true, bearsMadeInUSALabel := true, madeEntirelyOrSubstantiallyOutsideUS := true, soldOrOfferedOutsideCalifornia := true, labelConformsToForumLaw := true } == true)

end CaliforniaLaw.BPC.S17533_7
