/-!
# Business and Professions Code § 17537

Status: **passed**

## The law

Stats. 1986, Ch. 812, Sec. 1. In force from 1986-09-15.

**P01** (a) It is unlawful for any person to use the term “prize” or “gift” or other similar term in any manner that would be untrue or misleading, including, but not limited to, the manner made unlawful in subdivision (b) or (c).

**P02** (b) It is unlawful to notify any person by any means, as a part of an advertising plan or program, that he or she has won a prize and that as a condition of receiving such prize he or she must pay any money or purchase or rent any goods or services.

**P03** (c) It is unlawful to notify any person by any means that he or she will receive a gift and that as a condition of receiving the gift he or she must pay any money, or purchase or lease (including rent) any goods or services, if any one or more of the following conditions exist:

**P04** (1) The shipping charge, depending on the method of shipping used, exceeds (A) the average cost of postage or the average charge of a delivery service in the business of delivering goods of like size, weight, and kind for shippers other than the offeror of the gift for the geographic area in which the gift is being distributed, or (B) the exact amount for shipping paid to an independent fulfillment house or an independent supplier, either of which is in the business of shipping goods for shippers other than the offeror of the gift.

**P05** (2) The
handling charge (A) is not reasonable, or (B) exceeds the actual cost of handling, or (C) exceeds the greater of three dollars ($3) in any transaction or 80 percent of the actual cost of the gift item to the offeror or its agent, or (D) in the case of a general merchandise retailer, exceeds the actual amount for handling paid to an independent fulfillment house or supplier, either of which is in the business of handling goods for businesses other than the offeror of the gift.

**P06** (3) Any goods or services which must be purchased or leased by the offeree of the gift in order to obtain the gift could have been purchased through the same marketing channel in which the gift was offered for a lower price without the gift items at or proximate to the time the gift was offered.

**P07** (4) The majority of the gift offeror’s sales or leases within the preceding year, through the marketing channel in
which the gift is offered or through in-person sales at retail outlets, of the type of goods or services which must be purchased or leased in order to obtain the gift item was made in conjunction with the offer of a gift.

**P08** This paragraph does not apply to a gift offer made by a general merchandise retailer in conjunction with the sale or lease through mail order of goods or services (excluding catalog sales) if (A) the goods or services are of a type unlike any other type of goods or services sold or leased by the general merchandise retailer at any time during the period beginning six months before and continuing until six months after the gift offer, (B) the gift offer does not extend for a period of more than two months, and (C) the gift offer is not untrue or misleading in any manner.

**P09** (5) The gift offeror represents that the offeree has been specially selected in any manner unless (A) the
representation is true and (B) the offeree made a purchase from the gift offeror within the six-month period before the gift offer was made or has a credit card issued by, or a retail installment account with, the gift offeror.

**P10** (d) The following definitions apply to this section:

**P11** (1) “Marketing channel” means a method of retail distribution, including, but not limited to, catalog sales, mail order, telephone sales, and in-person sales at retail outlets.

**P12** (2) “General merchandise retailer” means any person or entity regardless of the form of organization that has continuously offered for sale or lease more than 100 different types of goods or services to the public in California throughout a period exceeding five years.

**P13** (e) Each violation of the
provisions of this section is a misdemeanor punishable by imprisonment in the county jail not exceeding six months, or by a fine not exceeding two thousand five hundred dollars ($2,500), or by both.
-/

/-!
## Choices made where the text is open

- P04 shipping: "depending on the method of shipping used" the charge must exceed (A) the average cost or (B) the exact amount paid to an independent house. I count exceeding either yardstick that is given. If both are given, should only the one for the method actually used apply?
- P05 handling: the sub-items (A) to (D) are joined by "or", so I made each one a separate trigger. Note that (B) (more than actual cost) makes (C) almost unnecessary, but I kept both as written.
- P05 (C): "exceeds the greater of $3 or 80 percent of the actual cost of the gift". I compared with cross-multiplication, so 80 percent is not rounded. Exactly equal to the limit is not a violation.
- P08 (C) says the gift offer "is not untrue or misleading in any manner". The only matching header fact is termUntrueOrMisleading (about the term "prize" or "gift"). I used it. A wider fact for the whole offer may be needed.
- P08 says "This paragraph", which I took as paragraph (4) only, the one immediately before it.
- P09 (5): "specially selected" is unlawful unless both (A) it is true and (B) a recent purchase or an account. I required both to avoid the violation.
- (c) has no advertising-plan condition, unlike (b). I followed that wording.
- P01 (a) is separate from (b) and (c); an untrue or misleading use of the term makes the offer unlawful whatever the kind.
- maxFineCents counts each violation at $2,500 with no cap on the count, and does not check that the offer is unlawful. Is that the intent?
- When both the average shipping cost (A) and an independent fulfillment amount (B) are known and differ, which one governs "depending on the method of shipping used".
- How to compute 80% of a gift cost that does not divide evenly into cents.
- Whether the P08 exception (C) "not untrue or misleading in any manner" is fully captured by termUntrueOrMisleading.
- Whether a prize notice is also subject to the (c) conditions, or a gift notice to (b).
-/

/-!
## Points a checker marked as unclear or missing

- P04 — 'depending on the method of shipping used' may mean only one yardstick applies. The code counts exceeding either known yardstick as a violation.
- P02 says 'purchase or rent' while conditionPayOrBuy also includes lease. Lease and rent are practically the same, so this doesn't matter.
- the P12 definition of general merchandise retailer (more than 100 types of goods, more than five years) and the P07 'majority' test are given as Bool facts and never computed.
-/

namespace CaliforniaLaw.BPC.S17537

/-- What the notice to the person says. -/
inductive OfferKind where
  /-- Notice that the person has won a prize (P02). -/
  | prize
  /-- Notice that the person will receive a gift (P03). -/
  | gift
  /-- Neither; only a use of the term "prize", "gift" or similar (P01). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one advertisement or offer (BPC 17537). -/
structure Case where
  /-- What kind of notice it is. -/
  kind : OfferKind := OfferKind.other
  /-- The term "prize", "gift" or a similar term is used in a way that is untrue or misleading (P01). -/
  termUntrueOrMisleading : Bool := false
  /-- The notice is part of an advertising plan or program (P02). -/
  partOfAdvertisingPlan : Bool := false
  /-- As a condition of receiving the prize or gift the person must pay money or purchase, rent or lease goods or services (P02, P03). -/
  conditionPayOrBuy : Bool := false
  /-- Shipping charge in cents (P04). -/
  shippingChargeCents : Nat := 0
  /-- Average cost of postage or of a delivery service for goods of like size, weight and kind for other shippers in the area, in cents, if known (P04 A). -/
  averageShippingCostCents : Option Nat := none
  /-- Exact amount paid to an independent fulfillment house or supplier for shipping, in cents, if any (P04 B). -/
  independentShippingPaidCents : Option Nat := none
  /-- Handling charge in cents (P05). -/
  handlingChargeCents : Nat := 0
  /-- The handling charge is reasonable (court question) (P05 A). -/
  handlingChargeReasonable : Bool := true
  /-- Actual cost of handling in cents (P05 B). -/
  actualHandlingCostCents : Nat := 0
  /-- Actual cost of the gift item to the offeror or its agent, in cents (P05 C). -/
  giftItemCostCents : Nat := 0
  /-- Amount paid to an independent fulfillment house or supplier for handling, in cents, if any (P05 D). -/
  independentHandlingPaidCents : Option Nat := none
  /-- The offeror is a general merchandise retailer (P12). -/
  offerorIsGeneralMerchandiseRetailer : Bool := false
  /-- The goods or services required for the gift could have been bought through the same marketing channel for a lower price without the gift, at or near the time of the offer (P06). -/
  cheaperWithoutGift : Bool := false
  /-- Most of the offeror's sales or leases in the preceding year of that type of goods or services through the same marketing channel or in-person retail were made with a gift offer (P07). -/
  majorityOfSalesWithGift : Bool := false
  /-- The offer is made by a general merchandise retailer with sale or lease through mail order, excluding catalog sales (P08). -/
  mailOrderNotCatalog : Bool := false
  /-- The goods or services are of a type unlike any other the retailer sold or leased from six months before to six months after the offer (P08 A). -/
  unlikeOtherGoods : Bool := false
  /-- The gift offer runs for no more than two months (P08 B). -/
  offerAtMostTwoMonths : Bool := false
  /-- The offeror represents that the offeree was specially selected (P09). -/
  claimsSpeciallySelected : Bool := false
  /-- That representation is true (P09 A). -/
  selectionClaimTrue : Bool := false
  /-- The offeree purchased from the offeror in the six months before the offer, or has a credit card or retail installment account with it (P09 B). -/
  recentCustomerOrAccount : Bool := false
  /-- Number of violations, each counted separately (P13). -/
  numberOfViolations : Nat := 1
  deriving DecidableEq, Repr

-- Helper: (c)(1) shipping.
-- "The shipping charge, depending on the method of shipping used, exceeds (A) the average cost of
-- postage or the average charge of a delivery service ... or (B) the exact amount for shipping paid
-- to an independent fulfillment house or an independent supplier"
-- Each yardstick is used only if the fact is given; exceeding either one counts.
def shippingExcessive (c : Case) : Bool :=
  (match c.averageShippingCostCents with
   | some a => decide (c.shippingChargeCents > a)
   | none => false)
  || (match c.independentShippingPaidCents with
      | some b => decide (c.shippingChargeCents > b)
      | none => false)

-- Helper: (c)(2) handling.
-- "The handling charge (A) is not reasonable, or (B) exceeds the actual cost of handling, or (C)
-- exceeds the greater of three dollars ($3) in any transaction or 80 percent of the actual cost of
-- the gift item to the offeror or its agent, or (D) in the case of a general merchandise retailer,
-- exceeds the actual amount for handling paid to an independent fulfillment house or supplier"
-- (C): exceeds the greater of 300 cents and 80% of cost = exceeds both; 80% compared by cross-multiplying.
def handlingExcessive (c : Case) : Bool :=
  !c.handlingChargeReasonable
  || decide (c.handlingChargeCents > c.actualHandlingCostCents)
  || (decide (c.handlingChargeCents > 300)
      && decide (c.handlingChargeCents * 100 > c.giftItemCostCents * 80))
  || (c.offerorIsGeneralMerchandiseRetailer
      && (match c.independentHandlingPaidCents with
          | some h => decide (c.handlingChargeCents > h)
          | none => false))

-- Helper: exception to (c)(4).
-- "This paragraph does not apply to a gift offer made by a general merchandise retailer in
-- conjunction with the sale or lease through mail order ... (excluding catalog sales) if (A) the goods
-- or services are of a type unlike any other ..., (B) the gift offer does not extend for a period of
-- more than two months, and (C) the gift offer is not untrue or misleading in any manner."
-- (C) is read through termUntrueOrMisleading, the only such fact in the header.
def majorityException (c : Case) : Bool :=
  c.offerorIsGeneralMerchandiseRetailer && c.mailOrderNotCatalog && c.unlikeOtherGoods
  && c.offerAtMostTwoMonths && !c.termUntrueOrMisleading

-- Helper: (c) "if any one or more of the following conditions exist" (1)-(5).
-- (3): lower price without the gift.  (4): majority of sales made with a gift offer (unless excepted).
-- (5): "specially selected" unless "(A) the representation is true and (B) the offeree made a purchase
-- ... within the six-month period ... or has a credit card ... or a retail installment account".
def giftConditionMet (c : Case) : Bool :=
  shippingExcessive c
  || handlingExcessive c
  || c.cheaperWithoutGift
  || (c.majorityOfSalesWithGift && !majorityException c)
  || (c.claimsSpeciallySelected && !(c.selectionClaimTrue && c.recentCustomerOrAccount))

/-- True if the offer is unlawful under subdivision (a), (b) or (c) (P01-P09). -/
-- (a): "It is unlawful for any person to use the term 'prize' or 'gift' or other similar term in any
-- manner that would be untrue or misleading"
-- (b): "to notify any person by any means, as a part of an advertising plan or program, that he or she
-- has won a prize and that as a condition of receiving such prize he or she must pay any money or
-- purchase or rent any goods or services."
-- (c): "to notify any person by any means that he or she will receive a gift and that as a condition of
-- receiving the gift he or she must pay any money, or purchase or lease ... any goods or services, if
-- any one or more of the following conditions exist"  (no advertising-plan requirement in (c))
def isUnlawful (c : Case) : Bool :=
  c.termUntrueOrMisleading
  || (c.kind == OfferKind.prize && c.partOfAdvertisingPlan && c.conditionPayOrBuy)
  || (c.kind == OfferKind.gift && c.conditionPayOrBuy && giftConditionMet c)

/-- Maximum total fine in cents for the violations counted (each up to $2,500; P13). Does not cover imprisonment (up to six months) or whether the offer is unlawful. -/
-- "Each violation of the provisions of this section is a misdemeanor punishable by imprisonment in
-- the county jail not exceeding six months, or by a fine not exceeding two thousand five hundred dollars ($2,500)"
def maxFineCents (c : Case) : Nat :=
  c.numberOfViolations * 250000

/-- Test base: a gift offer with a condition to buy and no other problem. -/
def giftBase : Case := { kind := OfferKind.gift, conditionPayOrBuy := true }

#guard isUnlawful {} == false
#guard isUnlawful { termUntrueOrMisleading := true } == true
#guard isUnlawful { kind := OfferKind.prize, partOfAdvertisingPlan := true, conditionPayOrBuy := true } == true
#guard isUnlawful { kind := OfferKind.prize, partOfAdvertisingPlan := false, conditionPayOrBuy := true } == false
#guard isUnlawful { kind := OfferKind.prize, partOfAdvertisingPlan := true, conditionPayOrBuy := false } == false
#guard isUnlawful giftBase == false
#guard isUnlawful { giftBase with conditionPayOrBuy := false, cheaperWithoutGift := true } == false
#guard isUnlawful { giftBase with cheaperWithoutGift := true } == true
#guard isUnlawful { giftBase with shippingChargeCents := 500, averageShippingCostCents := some 500 } == false
#guard isUnlawful { giftBase with shippingChargeCents := 501, averageShippingCostCents := some 500 } == true
#guard isUnlawful { giftBase with shippingChargeCents := 501, independentShippingPaidCents := some 500 } == true
#guard isUnlawful { giftBase with handlingChargeCents := 300, actualHandlingCostCents := 300 } == false
#guard isUnlawful { giftBase with handlingChargeCents := 301, actualHandlingCostCents := 301 } == true
#guard isUnlawful { giftBase with handlingChargeCents := 300, actualHandlingCostCents := 299 } == true
#guard isUnlawful { giftBase with handlingChargeCents := 800, actualHandlingCostCents := 800, giftItemCostCents := 1000 } == false
#guard isUnlawful { giftBase with handlingChargeCents := 801, actualHandlingCostCents := 801, giftItemCostCents := 1000 } == true
#guard isUnlawful { giftBase with handlingChargeReasonable := false } == true
#guard isUnlawful { giftBase with majorityOfSalesWithGift := true } == true
#guard isUnlawful { giftBase with majorityOfSalesWithGift := true, offerorIsGeneralMerchandiseRetailer := true, mailOrderNotCatalog := true, unlikeOtherGoods := true, offerAtMostTwoMonths := true } == false
#guard isUnlawful { giftBase with majorityOfSalesWithGift := true, offerorIsGeneralMerchandiseRetailer := true, mailOrderNotCatalog := true, unlikeOtherGoods := true, offerAtMostTwoMonths := false } == true
#guard isUnlawful { giftBase with claimsSpeciallySelected := true, selectionClaimTrue := true, recentCustomerOrAccount := true } == false
#guard isUnlawful { giftBase with claimsSpeciallySelected := true, selectionClaimTrue := true, recentCustomerOrAccount := false } == true
#guard isUnlawful { giftBase with claimsSpeciallySelected := true, selectionClaimTrue := false, recentCustomerOrAccount := true } == true
#guard maxFineCents {} == 250000
#guard maxFineCents { numberOfViolations := 0 } == 0
#guard maxFineCents { numberOfViolations := 3 } == 750000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- gift with purchase, no bad condition (P03): (c) needs one of conditions (1)-(5)
#guard (isUnlawful {kind := OfferKind.gift, conditionPayOrBuy := true} == false)

-- misleading use of term (P01): (a)
#guard (isUnlawful {termUntrueOrMisleading := true} == true)

-- prize with payment in advertising plan (P02): (b)
#guard (isUnlawful {kind := OfferKind.prize, partOfAdvertisingPlan := true, conditionPayOrBuy := true} == true)

-- prize with payment not in advertising plan (P02): (b) requires part of advertising plan
#guard (isUnlawful {kind := OfferKind.prize, conditionPayOrBuy := true} == false)

-- shipping equal to average (P03 P04): must exceed the average
#guard (isUnlawful {kind := OfferKind.gift, conditionPayOrBuy := true, shippingChargeCents := 500, averageShippingCostCents := some 500} == false)

-- shipping one cent over average (P03 P04): exceeds average
#guard (isUnlawful {kind := OfferKind.gift, conditionPayOrBuy := true, shippingChargeCents := 501, averageShippingCostCents := some 500} == true)

-- shipping over independent fulfillment amount (P04): exceeds exact amount paid
#guard (isUnlawful {kind := OfferKind.gift, conditionPayOrBuy := true, shippingChargeCents := 401, independentShippingPaidCents := some 400} == true)

-- handling exactly $3, cheap gift (P05): greater of $3 and 80c is $3; not exceeded
#guard (isUnlawful {kind := OfferKind.gift, conditionPayOrBuy := true, handlingChargeCents := 300, actualHandlingCostCents := 1000, giftItemCostCents := 100} == false)

-- handling $3.01, cheap gift (P05): exceeds $3
#guard (isUnlawful {kind := OfferKind.gift, conditionPayOrBuy := true, handlingChargeCents := 301, actualHandlingCostCents := 1000, giftItemCostCents := 100} == true)

-- handling at 80% of gift cost (P05): 80% of $10 = $8 > $3; not exceeded
#guard (isUnlawful {kind := OfferKind.gift, conditionPayOrBuy := true, handlingChargeCents := 800, actualHandlingCostCents := 1000, giftItemCostCents := 1000} == false)

-- handling one cent over 80% (P05): exceeds greater of $3 and $8
#guard (isUnlawful {kind := OfferKind.gift, conditionPayOrBuy := true, handlingChargeCents := 801, actualHandlingCostCents := 1000, giftItemCostCents := 1000} == true)

-- handling over actual cost (P05): (B) exceeds actual cost
#guard (isUnlawful {kind := OfferKind.gift, conditionPayOrBuy := true, handlingChargeCents := 500, actualHandlingCostCents := 499, giftItemCostCents := 10000} == true)

-- unreasonable handling (P05): (A)
#guard (isUnlawful {kind := OfferKind.gift, conditionPayOrBuy := true, handlingChargeCents := 100, handlingChargeReasonable := false, actualHandlingCostCents := 1000, giftItemCostCents := 10000} == true)

-- GMR handling over independent amount (P05 P12): (D)
#guard (isUnlawful {kind := OfferKind.gift, conditionPayOrBuy := true, offerorIsGeneralMerchandiseRetailer := true, handlingChargeCents := 250, actualHandlingCostCents := 1000, giftItemCostCents := 10000, independentHandlingPaidCents := some 200} == true)

-- non-GMR handling over independent amount (P05): (D) only for general merchandise retailers; (A)-(C) not met
#guard (isUnlawful {kind := OfferKind.gift, conditionPayOrBuy := true, handlingChargeCents := 250, actualHandlingCostCents := 1000, giftItemCostCents := 10000, independentHandlingPaidCents := some 200} == false)

-- cheaper without gift (P06): (3)
#guard (isUnlawful {kind := OfferKind.gift, conditionPayOrBuy := true, cheaperWithoutGift := true} == true)

-- cheaper without gift but no purchase condition (P03 P06): (c) requires a pay or purchase condition
#guard (isUnlawful {kind := OfferKind.gift, cheaperWithoutGift := true} == false)

-- majority of sales with gift (P07): (4)
#guard (isUnlawful {kind := OfferKind.gift, conditionPayOrBuy := true, majorityOfSalesWithGift := true} == true)

-- majority with full GMR mail-order exception (P07 P08): (4) does not apply
#guard (isUnlawful {kind := OfferKind.gift, conditionPayOrBuy := true, majorityOfSalesWithGift := true, offerorIsGeneralMerchandiseRetailer := true, mailOrderNotCatalog := true, unlikeOtherGoods := true, offerAtMostTwoMonths := true} == false)

-- GMR mail-order exception, offer longer than two months (P07 P08): condition (B) fails
#guard (isUnlawful {kind := OfferKind.gift, conditionPayOrBuy := true, majorityOfSalesWithGift := true, offerorIsGeneralMerchandiseRetailer := true, mailOrderNotCatalog := true, unlikeOtherGoods := true} == true)

-- specially selected, true and recent customer (P09): both (A) and (B) met
#guard (isUnlawful {kind := OfferKind.gift, conditionPayOrBuy := true, claimsSpeciallySelected := true, selectionClaimTrue := true, recentCustomerOrAccount := true} == false)

-- specially selected, true but not recent customer (P09): (B) not met
#guard (isUnlawful {kind := OfferKind.gift, conditionPayOrBuy := true, claimsSpeciallySelected := true, selectionClaimTrue := true} == true)

-- fine for one violation (P13): $2,500
#guard (maxFineCents {} == 250000)

-- fine for three violations (P13): each violation up to $2,500
#guard (maxFineCents {numberOfViolations := 3} == 750000)

end CaliforniaLaw.BPC.S17537
