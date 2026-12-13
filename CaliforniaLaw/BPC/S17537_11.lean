/-!
# Business and Professions Code § 17537.11

Status: **passed**

## The law

Stats. 2000, Ch. 135, Sec. 10 (AB 2539, 1999-00 session). In force from 2001-01-01.

**P01** (a) It is unlawful for any person to offer a coupon that is in any manner untrue or misleading.

**P02** (b) It is unlawful for any person to offer a coupon described as “free” or as a “gift,” “prize,” or other similar term if (1) the recipient of the coupon is required to pay money or buy any goods or services to obtain or use the coupon, and (2) the person offering the coupon or anyone honoring the coupon made the majority of his or her sales in the preceding year in connection with
one or more “free,” “gift,” “prize,” or similarly described coupons.

**P03** (c) For purposes of this section:

**P04** (1) “Coupon” includes any coupon, certificate, document, discount, or similar matter that purports to entitle the user of the coupon to obtain goods or services for free or for a special or reduced price.

**P05** (2) “Sale” includes lease or rent.
-/

/-!
## Choices made where the text is open

- Subdivision (b) reading: "(1) ... and (2)" are both required, and in (2) either the offeror or an honorer having a majority of sales from free-type coupons is enough. Please confirm.
- Whether a coupon "described as free" includes a coupon that only implies it is free is for a court; the model takes the describedAsFreeOrGift fact as given.
- "Majority of his or her sales ... in connection with" free-type coupons: how the majority is measured (count or value) is not stated; the model takes it as a given fact.
- Whether subdivision (a) applies only to items that meet the definition of "coupon" in (c)(1) is read as yes (isCoupon required for both (a) and (b)).
-/

/-!
## Points a checker marked as unclear or missing

- 'majority of sales' (strictly more than half, sales including leases/rents per P05) is precomputed into Booleans, so ties and zero-sales years cannot be checked within the model.
-/

namespace CaliforniaLaw.BPC.S17537_11

/-- Facts about one coupon offer by one person. -/
structure Case where
  /-- The item is a "coupon": a coupon, certificate, document, discount, or similar matter purporting to entitle the user to goods or services free or at a special or reduced price (P04). -/
  isCoupon : Bool := true
  /-- The offered coupon is in any manner untrue or misleading (P01). -/
  untrueOrMisleading : Bool := false
  /-- The coupon is described as "free", "gift", "prize", or a similar term (P02). -/
  describedAsFreeOrGift : Bool := false
  /-- The recipient must pay money or buy goods or services to obtain or use the coupon (P02(1)). -/
  recipientMustPayOrBuy : Bool := false
  /-- The offering person made the majority of their sales in the preceding year in connection with free/gift/prize or similarly described coupons; "sale" includes lease or rent (P02(2), P05). -/
  offerorMajorityOfSalesFromFreeCoupons : Bool := false
  /-- Anyone honoring the coupon made the majority of their sales in the preceding year in connection with such coupons (P02(2), P05). -/
  honorerMajorityOfSalesFromFreeCoupons : Bool := false
  deriving DecidableEq, Repr

/- (a) "It is unlawful for any person to offer a coupon that is in any manner untrue or misleading."
   (c)(1) "Coupon" includes any coupon, certificate, document, discount, or similar matter ... (the isCoupon field). -/
def violatesA (c : Case) : Bool := c.isCoupon && c.untrueOrMisleading

/- (b) "It is unlawful for any person to offer a coupon described as 'free' or as a 'gift,' 'prize,' or other
   similar term if (1) the recipient of the coupon is required to pay money or buy any goods or services to
   obtain or use the coupon, and (2) the person offering the coupon or anyone honoring the coupon made the
   majority of his or her sales in the preceding year in connection with one or more 'free,' 'gift,' 'prize,'
   or similarly described coupons."
   (c)(2) "'Sale' includes lease or rent." (already folded into the majority-of-sales facts.)
   Reading: (1) and (2) must both hold; within (2) either the offeror or the honorer suffices. -/
def violatesB (c : Case) : Bool :=
  c.isCoupon && c.describedAsFreeOrGift && c.recipientMustPayOrBuy &&
    (c.offerorMajorityOfSalesFromFreeCoupons || c.honorerMajorityOfSalesFromFreeCoupons)

/-- 1 if offering the coupon is unlawful under subdivision (a) or (b), else 0. Does not cover penalties. -/
/- "It is unlawful ... (a) ... (b) ..." : unlawful if either subdivision is breached. -/
def offerUnlawful (c : Case) : Nat :=
  if violatesA c || violatesB c then 1 else 0

#guard offerUnlawful {} == 0
#guard offerUnlawful { untrueOrMisleading := true } == 1
#guard offerUnlawful { isCoupon := false, untrueOrMisleading := true } == 0
#guard offerUnlawful { describedAsFreeOrGift := true, recipientMustPayOrBuy := true, offerorMajorityOfSalesFromFreeCoupons := true } == 1
#guard offerUnlawful { describedAsFreeOrGift := true, recipientMustPayOrBuy := true, honorerMajorityOfSalesFromFreeCoupons := true } == 1
#guard offerUnlawful { describedAsFreeOrGift := true, recipientMustPayOrBuy := true } == 0
#guard offerUnlawful { describedAsFreeOrGift := true, offerorMajorityOfSalesFromFreeCoupons := true } == 0
#guard offerUnlawful { recipientMustPayOrBuy := true, offerorMajorityOfSalesFromFreeCoupons := true } == 0
#guard offerUnlawful { isCoupon := false, describedAsFreeOrGift := true, recipientMustPayOrBuy := true, offerorMajorityOfSalesFromFreeCoupons := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain truthful coupon (P01 P02): not misleading and not a free/gift coupon with conditions
#guard (offerUnlawful {} == 0)

-- misleading coupon (P01): untrue or misleading coupon is unlawful
#guard (offerUnlawful {untrueOrMisleading := true} == 1)

-- free, must pay, offeror majority (P02): all of (b) met through the offeror
#guard (offerUnlawful {describedAsFreeOrGift := true, recipientMustPayOrBuy := true, offerorMajorityOfSalesFromFreeCoupons := true} == 1)

-- free, must pay, honorer majority (P02): anyone honoring the coupon satisfies (2)
#guard (offerUnlawful {describedAsFreeOrGift := true, recipientMustPayOrBuy := true, honorerMajorityOfSalesFromFreeCoupons := true} == 1)

-- free, must pay, both majority (P02): (b) met
#guard (offerUnlawful {describedAsFreeOrGift := true, recipientMustPayOrBuy := true, offerorMajorityOfSalesFromFreeCoupons := true, honorerMajorityOfSalesFromFreeCoupons := true} == 1)

-- free, must pay, no majority (P02): condition (2) missing
#guard (offerUnlawful {describedAsFreeOrGift := true, recipientMustPayOrBuy := true} == 0)

-- free, majority, no payment (P02): condition (1) missing
#guard (offerUnlawful {describedAsFreeOrGift := true, offerorMajorityOfSalesFromFreeCoupons := true, honorerMajorityOfSalesFromFreeCoupons := true} == 0)

-- not called free, pay and majority (P02): (b) requires description as free/gift/prize
#guard (offerUnlawful {recipientMustPayOrBuy := true, offerorMajorityOfSalesFromFreeCoupons := true} == 0)

-- free described only (P02): neither (1) nor (2)
#guard (offerUnlawful {describedAsFreeOrGift := true} == 0)

-- misleading and free conditions (P01 P02): unlawful under both; result is still 1
#guard (offerUnlawful {untrueOrMisleading := true, describedAsFreeOrGift := true, recipientMustPayOrBuy := true, offerorMajorityOfSalesFromFreeCoupons := true} == 1)

-- misleading free coupon without (b) conditions (P01 P02): (a) alone suffices
#guard (offerUnlawful {untrueOrMisleading := true, describedAsFreeOrGift := true} == 1)

-- not a coupon, all conditions (P01 P02 P04): both subdivisions apply only to offering a coupon
#guard (offerUnlawful {isCoupon := false, untrueOrMisleading := true, describedAsFreeOrGift := true, recipientMustPayOrBuy := true, offerorMajorityOfSalesFromFreeCoupons := true} == 0)

end CaliforniaLaw.BPC.S17537_11
