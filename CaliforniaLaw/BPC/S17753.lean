/-!
# Business and Professions Code § 17753

Status: **passed**

## The law

Stats. 1997, Ch. 310, Sec. 2 (SB 170, 1997-98 session). In force from 1998-01-01.

**P01** “Trading stamp” does not include any coupon, ticket, certificate, card, or other similar device prepared by a merchant using that device and distributed by the merchant to his or her customers, if the device is redeemable only by that merchant for, or in connection with, the purchase of specific articles of merchandise carried in his or her stock.
-/

/-!
## Choices made where the text is open

- "prepared by a merchant using that device": read as the preparer is the same merchant who uses it. The header treats it as one fact.
- "for, or in connection with, the purchase of specific articles": read as needing specific articles; a device good for any merchandise is not excluded.
- "carried in his or her stock": read as the same merchant who prepared and redeems the device.
-/

/-!
## Points a checker marked as unclear or missing

- No fact records whether the item is a coupon, ticket, certificate, card or other similar device. The model assumes it is one.
-/

namespace CaliforniaLaw.BPC.S17753

/-- Facts about a device (coupon, ticket, certificate, card or similar). -/
structure Case where
  /-- The device was prepared by a merchant who uses it (P01). -/
  preparedByMerchantUsing : Bool := false
  /-- The merchant distributes it to his or her customers (P01). -/
  distributedToCustomers : Bool := false
  /-- It is redeemable only by that same merchant (P01). -/
  redeemableOnlyByThatMerchant : Bool := false
  /-- It is redeemable for, or in connection with, purchase of specific articles of merchandise (P01). -/
  forSpecificArticles : Bool := false
  /-- Those articles are carried in that merchant's stock (P01). -/
  articlesInMerchantStock : Bool := false
  deriving DecidableEq, Repr

/-- True if the device is carved out of the definition of "trading stamp" by this section.
False only means this section does not exclude it; it does not say it is a trading stamp. -/
-- "'Trading stamp' does not include any coupon, ticket, certificate, card, or other similar device prepared
-- by a merchant using that device and distributed by the merchant to his or her customers, if the device is
-- redeemable only by that merchant for, or in connection with, the purchase of specific articles of
-- merchandise carried in his or her stock." All elements must hold.
def excludedFromTradingStamp (c : Case) : Bool :=
  c.preparedByMerchantUsing && c.distributedToCustomers && c.redeemableOnlyByThatMerchant &&
  c.forSpecificArticles && c.articlesInMerchantStock

#guard excludedFromTradingStamp { preparedByMerchantUsing := true, distributedToCustomers := true, redeemableOnlyByThatMerchant := true, forSpecificArticles := true, articlesInMerchantStock := true } = true
#guard excludedFromTradingStamp { distributedToCustomers := true, redeemableOnlyByThatMerchant := true, forSpecificArticles := true, articlesInMerchantStock := true } = false
#guard excludedFromTradingStamp { preparedByMerchantUsing := true, redeemableOnlyByThatMerchant := true, forSpecificArticles := true, articlesInMerchantStock := true } = false
#guard excludedFromTradingStamp { preparedByMerchantUsing := true, distributedToCustomers := true, forSpecificArticles := true, articlesInMerchantStock := true } = false
#guard excludedFromTradingStamp { preparedByMerchantUsing := true, distributedToCustomers := true, redeemableOnlyByThatMerchant := true, articlesInMerchantStock := true } = false
#guard excludedFromTradingStamp { preparedByMerchantUsing := true, distributedToCustomers := true, redeemableOnlyByThatMerchant := true, forSpecificArticles := true } = false
#guard excludedFromTradingStamp {} = false
#guard excludedFromTradingStamp { preparedByMerchantUsing := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): all elements of exclusion present
#guard (excludedFromTradingStamp {preparedByMerchantUsing := true, distributedToCustomers := true, redeemableOnlyByThatMerchant := true, forSpecificArticles := true, articlesInMerchantStock := true} == true)

-- not prepared by merchant (P01): must be prepared by merchant using it
#guard (excludedFromTradingStamp {preparedByMerchantUsing := false, distributedToCustomers := true, redeemableOnlyByThatMerchant := true, forSpecificArticles := true, articlesInMerchantStock := true} == false)

-- not distributed to customers (P01): must be distributed by merchant to customers
#guard (excludedFromTradingStamp {preparedByMerchantUsing := true, distributedToCustomers := false, redeemableOnlyByThatMerchant := true, forSpecificArticles := true, articlesInMerchantStock := true} == false)

-- redeemable by others (P01): must be redeemable only by that merchant
#guard (excludedFromTradingStamp {preparedByMerchantUsing := true, distributedToCustomers := true, redeemableOnlyByThatMerchant := false, forSpecificArticles := true, articlesInMerchantStock := true} == false)

-- not for specific articles (P01): must be for specific articles
#guard (excludedFromTradingStamp {preparedByMerchantUsing := true, distributedToCustomers := true, redeemableOnlyByThatMerchant := true, forSpecificArticles := false, articlesInMerchantStock := true} == false)

-- articles not in stock (P01): articles must be carried in merchant's stock
#guard (excludedFromTradingStamp {preparedByMerchantUsing := true, distributedToCustomers := true, redeemableOnlyByThatMerchant := true, forSpecificArticles := true, articlesInMerchantStock := false} == false)

-- nothing true (P01): no element present
#guard (excludedFromTradingStamp {} == false)

-- only redemption conditions (P01): not prepared or distributed by merchant
#guard (excludedFromTradingStamp {redeemableOnlyByThatMerchant := true, forSpecificArticles := true, articlesInMerchantStock := true} == false)

-- only preparation and distribution (P01): redemption conditions missing
#guard (excludedFromTradingStamp {preparedByMerchantUsing := true, distributedToCustomers := true} == false)

-- redeemable elsewhere and not in stock (P01): two elements missing
#guard (excludedFromTradingStamp {preparedByMerchantUsing := true, distributedToCustomers := true, redeemableOnlyByThatMerchant := false, forSpecificArticles := true, articlesInMerchantStock := false} == false)

-- third-party prepared, redeemable elsewhere (P01): typical trading stamp not excluded
#guard (excludedFromTradingStamp {preparedByMerchantUsing := false, distributedToCustomers := true, redeemableOnlyByThatMerchant := false, forSpecificArticles := true, articlesInMerchantStock := true} == false)

-- all but specific and stock (P01): specific articles in stock required
#guard (excludedFromTradingStamp {preparedByMerchantUsing := true, distributedToCustomers := true, redeemableOnlyByThatMerchant := true} == false)

end CaliforniaLaw.BPC.S17753
