/-!
# Business and Professions Code § 17701.5

Status: **passed**

## The law

Stats. 1990, Ch. 863, Sec. 1 (AB 4124, 1989-90 session). In force from 1991-01-01.

**P01** It is unlawful for any person to advertise a price that requires the buyer to send in a coupon to the manufacturer for a cash rebate, unless the price actually paid to the person selling the item is clearly and conspicuously advertised along with the final price with the coupon.
-/

/-!
## Choices made where the text is open

- "Along with the final price with the coupon" can be read as the seller price shown beside the final price, or as the final price being the price with the coupon. I use the first; the result is the same in the model.
- "Clearly and conspicuously" is a judgment for a court; the header reduces it to one yes/no fact.
-/

/-!
## Points a checker marked as unclear or missing

- 'clearly and conspicuously' is reduced to a single judgment Bool; reasonable.
-/

namespace CaliforniaLaw.BPC.S17701_5

/-- Facts about one price advertisement. -/
structure Case where
  /-- The person advertises a price (P01). -/
  advertisesPrice : Bool := false
  /-- The advertised price requires the buyer to send a coupon to the manufacturer for a cash rebate (P01). -/
  priceRequiresManufacturerRebateCoupon : Bool := false
  /-- The advertisement states the price actually paid to the person selling the item (P01). -/
  statesPricePaidToSeller : Bool := false
  /-- That price paid to the seller is advertised clearly and conspicuously (P01). A judgment call reduced to one yes/no. -/
  sellerPriceClearAndConspicuous : Bool := false
  /-- That price is advertised along with the final price (after rebate) (P01). -/
  shownAlongWithFinalPrice : Bool := false
  deriving DecidableEq, Repr

/-- Whether the advertisement is unlawful under P01 (true = unlawful): it advertises a rebate-coupon price and does not clearly and conspicuously advertise the seller price along with the final price. Does not cover penalties. -/
/- "It is unlawful for any person to advertise a price that requires the buyer to send in a coupon to the manufacturer for a cash rebate, unless the price actually paid to the person selling the item is clearly and conspicuously advertised along with the final price with the coupon."
   The "unless" attaches to the prohibition: the safe harbour needs all three of: seller price stated, clear and conspicuous, and shown along with the final price. -/
def advertisementIsUnlawful (c : Case) : Bool :=
  c.advertisesPrice && c.priceRequiresManufacturerRebateCoupon
    && !(c.statesPricePaidToSeller && c.sellerPriceClearAndConspicuous && c.shownAlongWithFinalPrice)

#guard advertisementIsUnlawful { advertisesPrice := true, priceRequiresManufacturerRebateCoupon := true } = true
#guard advertisementIsUnlawful { advertisesPrice := true, priceRequiresManufacturerRebateCoupon := true, statesPricePaidToSeller := true, sellerPriceClearAndConspicuous := true, shownAlongWithFinalPrice := true } = false
#guard advertisementIsUnlawful { advertisesPrice := true, priceRequiresManufacturerRebateCoupon := true, statesPricePaidToSeller := true, sellerPriceClearAndConspicuous := true } = true
#guard advertisementIsUnlawful { advertisesPrice := true, priceRequiresManufacturerRebateCoupon := true, statesPricePaidToSeller := true, shownAlongWithFinalPrice := true } = true
#guard advertisementIsUnlawful { advertisesPrice := true, priceRequiresManufacturerRebateCoupon := true, sellerPriceClearAndConspicuous := true, shownAlongWithFinalPrice := true } = true
#guard advertisementIsUnlawful { advertisesPrice := true, priceRequiresManufacturerRebateCoupon := false } = false
#guard advertisementIsUnlawful { advertisesPrice := false, priceRequiresManufacturerRebateCoupon := true } = false
#guard advertisementIsUnlawful {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- full compliant disclosure (P01): seller price clearly and conspicuously advertised with final price
#guard (advertisementIsUnlawful {advertisesPrice := true, priceRequiresManufacturerRebateCoupon := true, statesPricePaidToSeller := true, sellerPriceClearAndConspicuous := true, shownAlongWithFinalPrice := true} == false)

-- rebate price, no seller price (P01): seller price not advertised
#guard (advertisementIsUnlawful {advertisesPrice := true, priceRequiresManufacturerRebateCoupon := true} == true)

-- seller price stated, not conspicuous (P01): must be clear and conspicuous
#guard (advertisementIsUnlawful {advertisesPrice := true, priceRequiresManufacturerRebateCoupon := true, statesPricePaidToSeller := true, sellerPriceClearAndConspicuous := false, shownAlongWithFinalPrice := true} == true)

-- seller price conspicuous, not with final price (P01): must be along with final price
#guard (advertisementIsUnlawful {advertisesPrice := true, priceRequiresManufacturerRebateCoupon := true, statesPricePaidToSeller := true, sellerPriceClearAndConspicuous := true, shownAlongWithFinalPrice := false} == true)

-- seller price stated only (P01): not conspicuous nor along with final price
#guard (advertisementIsUnlawful {advertisesPrice := true, priceRequiresManufacturerRebateCoupon := true, statesPricePaidToSeller := true} == true)

-- flags set but seller price not stated (P01): seller price not actually advertised
#guard (advertisementIsUnlawful {advertisesPrice := true, priceRequiresManufacturerRebateCoupon := true, statesPricePaidToSeller := false, sellerPriceClearAndConspicuous := true, shownAlongWithFinalPrice := true} == true)

-- only clear flag (P01): seller price not stated
#guard (advertisementIsUnlawful {advertisesPrice := true, priceRequiresManufacturerRebateCoupon := true, sellerPriceClearAndConspicuous := true} == true)

-- only along flag (P01): seller price not stated
#guard (advertisementIsUnlawful {advertisesPrice := true, priceRequiresManufacturerRebateCoupon := true, shownAlongWithFinalPrice := true} == true)

-- price without rebate coupon (P01): rule applies only to rebate-coupon prices
#guard (advertisementIsUnlawful {advertisesPrice := true} == false)

-- no rebate coupon, full disclosure (P01): no rebate coupon
#guard (advertisementIsUnlawful {advertisesPrice := true, statesPricePaidToSeller := true, sellerPriceClearAndConspicuous := true, shownAlongWithFinalPrice := true} == false)

-- no price advertised (P01): unlawful act is advertising a price
#guard (advertisementIsUnlawful {advertisesPrice := false, priceRequiresManufacturerRebateCoupon := true} == false)

-- nothing (P01): no advertisement
#guard (advertisementIsUnlawful {} == false)

end CaliforniaLaw.BPC.S17701_5
