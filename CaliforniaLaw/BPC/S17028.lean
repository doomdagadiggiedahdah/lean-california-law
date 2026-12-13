/-!
# Business and Professions Code § 17028

Status: **passed**

## The law

Stats. 2009, Ch. 500, Sec. 3 (AB 1059, 2009-10 session). In force from 2010-01-01.

**P01** “Ordinary channels of trade” means those ordinary, regular and daily transactions in the mercantile trade whereby title to an article or product, in no way damaged or deteriorated, is transferred from one person to another.
“Ordinary channels of trade” does not include bankruptcy sales of stocks, closeout goods, dents, sales of goods bought from a business or merchant retiring from
business, fire sales and sales of damaged or deteriorated goods, which damage or deterioration results from any cause whatsoever.

**P02** This listing is not all inclusive but as example only.
-/

/-!
## Choices made where the text is open

- P02 says the list is examples only. What other sales count as excluded is for a court. I take the header fact otherSimilarExclusion as given and treat it as an exclusion.
- "Damaged or deteriorated" is read as excluding the sale from "ordinary channels", whatever the cause.
- "Dents" is read as a sale of dented goods, which is excluded whether or not damagedOrDeteriorated is also set.
- "Bankruptcy sales of stocks" is read as the single fact bankruptcySale.
-/

/-!
## Points a checker marked as unclear or missing

- the code returns Nat 1/0 rather than Bool; harmless.
-/

namespace CaliforniaLaw.BPC.S17028

/-- Facts about one sale of an article or product (P01). -/
structure Case where
  /-- True if it is an ordinary, regular, daily mercantile transaction transferring title (P01). -/
  isOrdinaryMercantileTransfer : Bool := true
  /-- True if the article is damaged or deteriorated from any cause (P01). -/
  damagedOrDeteriorated : Bool := false
  /-- True if the sale is a bankruptcy sale of stock (P01). -/
  bankruptcySale : Bool := false
  /-- True if the goods are closeout goods (P01). -/
  closeoutGoods : Bool := false
  /-- True if the goods were bought from a business or merchant retiring from business (P01). -/
  retiringBusinessGoods : Bool := false
  /-- True if the sale is a fire sale (P01). -/
  fireSale : Bool := false
  /-- True if the sale is of dents (P01). -/
  dentsSale : Bool := false
  /-- True if some other kind of sale that a court treats as like the listed exclusions (the list is only examples, P02). -/
  otherSimilarExclusion : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the sale is within "ordinary channels of trade", else 0. -/
-- P01: "'Ordinary channels of trade' means those ordinary, regular and daily transactions in the mercantile
-- trade whereby title to an article or product, in no way damaged or deteriorated, is transferred ...
-- does not include bankruptcy sales of stocks, closeout goods, dents, sales of goods bought from a business
-- or merchant retiring from business, fire sales and sales of damaged or deteriorated goods"
-- P02: "This listing is not all inclusive but as example only." -> otherSimilarExclusion also excludes.
def inOrdinaryChannels (c : Case) : Nat :=
  if c.isOrdinaryMercantileTransfer && !c.damagedOrDeteriorated && !c.bankruptcySale && !c.closeoutGoods
      && !c.retiringBusinessGoods && !c.fireSale && !c.dentsSale && !c.otherSimilarExclusion
  then 1 else 0

#guard inOrdinaryChannels {} == 1
#guard inOrdinaryChannels { isOrdinaryMercantileTransfer := false } == 0
#guard inOrdinaryChannels { damagedOrDeteriorated := true } == 0
#guard inOrdinaryChannels { bankruptcySale := true } == 0
#guard inOrdinaryChannels { closeoutGoods := true } == 0
#guard inOrdinaryChannels { retiringBusinessGoods := true } == 0
#guard inOrdinaryChannels { fireSale := true } == 0
#guard inOrdinaryChannels { dentsSale := true } == 0
#guard inOrdinaryChannels { otherSimilarExclusion := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary undamaged sale (P01): ordinary daily transfer of undamaged goods
#guard (inOrdinaryChannels {} == 1)

-- ordinary sale decide (P01): ordinary undamaged
#guard (decide (inOrdinaryChannels {isOrdinaryMercantileTransfer := true} = 1))

-- not ordinary transaction (P01): must be ordinary regular daily transaction
#guard (inOrdinaryChannels {isOrdinaryMercantileTransfer := false} == 0)

-- damaged goods (P01): title to an article in no way damaged; damage from any cause excluded
#guard (inOrdinaryChannels {damagedOrDeteriorated := true} == 0)

-- bankruptcy sale (P01): excluded
#guard (inOrdinaryChannels {bankruptcySale := true} == 0)

-- closeout goods (P01): excluded
#guard (inOrdinaryChannels {closeoutGoods := true} == 0)

-- dents (P01): excluded
#guard (inOrdinaryChannels {dentsSale := true} == 0)

-- retiring merchant goods (P01): excluded
#guard (inOrdinaryChannels {retiringBusinessGoods := true} == 0)

-- fire sale (P01): excluded
#guard (inOrdinaryChannels {fireSale := true} == 0)

-- other similar exclusion (P02): list is example only
#guard (inOrdinaryChannels {otherSimilarExclusion := true} == 0)

-- fire sale of damaged goods (P01): two exclusions
#guard (inOrdinaryChannels {fireSale := true, damagedOrDeteriorated := true} == 0)

-- closeout dents (P01): excluded
#guard (inOrdinaryChannels {closeoutGoods := true, dentsSale := true} == 0)

-- not ordinary and damaged (P01): fails both
#guard (inOrdinaryChannels {isOrdinaryMercantileTransfer := false, damagedOrDeteriorated := true} == 0)

end CaliforniaLaw.BPC.S17028
