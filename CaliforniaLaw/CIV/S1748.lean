/-!
# Civil Code § 1748

Status: **passed**

## The law

Stats. 1974, Ch. 1520. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** Any provision in a contract between a card issuer and a retailer which has the effect of prohibiting the retailer from offering price discounts or from charging a different and lower price to customers who pay for goods or services by cash instead of by credit card is contrary to public policy and void.
-/

namespace CaliforniaLaw.CIV.S1748

/-- Facts about a contract provision between a card issuer and a retailer. -/
structure Case where
  /-- P01: the contract is between a card issuer and a retailer. -/
  contractBetweenIssuerAndRetailer : Bool := true
  /-- P01: the provision has the effect of prohibiting the retailer from offering price discounts to customers who pay cash instead of by credit card. -/
  prohibitsCashDiscounts : Bool := false
  /-- P01: the provision has the effect of prohibiting the retailer from charging a different and lower price to customers who pay cash instead of by credit card. -/
  prohibitsLowerCashPrice : Bool := false
  deriving DecidableEq, Repr

/- "Any provision in a contract between a card issuer and a retailer which has the effect of
   prohibiting the retailer from offering price discounts or from charging a different and lower
   price to customers who pay ... by cash instead of by credit card is contrary to public policy and void."
   Reading: "or" joins the two prohibited effects; either one suffices. -/
/-- Whether the provision is contrary to public policy and void (P01). -/
def provisionVoid (c : Case) : Bool :=
  c.contractBetweenIssuerAndRetailer && (c.prohibitsCashDiscounts || c.prohibitsLowerCashPrice)

#guard provisionVoid ({} : Case) == false
#guard provisionVoid ({ prohibitsCashDiscounts := true } : Case) == true
#guard provisionVoid ({ prohibitsLowerCashPrice := true } : Case) == true
#guard provisionVoid ({ prohibitsCashDiscounts := true, prohibitsLowerCashPrice := true } : Case) == true
#guard provisionVoid ({ contractBetweenIssuerAndRetailer := false, prohibitsCashDiscounts := true } : Case) == false
#guard provisionVoid ({ contractBetweenIssuerAndRetailer := false } : Case) == false
#guard provisionVoid ({ contractBetweenIssuerAndRetailer := false, prohibitsLowerCashPrice := true } : Case) == false
#guard provisionVoid ({ prohibitsCashDiscounts := false, prohibitsLowerCashPrice := false } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no prohibition (P01): provision prohibits neither discounts nor lower cash price
#guard (provisionVoid {} == false)

-- prohibits cash discounts (P01): prohibiting price discounts for cash is void
#guard (provisionVoid {prohibitsCashDiscounts := true} == true)

-- prohibits lower cash price (P01): prohibiting a different and lower cash price is void
#guard (provisionVoid {prohibitsLowerCashPrice := true} == true)

-- prohibits both (P01): either prohibition suffices
#guard (provisionVoid {prohibitsCashDiscounts := true, prohibitsLowerCashPrice := true} == true)

-- not issuer-retailer contract, discounts (P01): section covers only contracts between a card issuer and a retailer
#guard (provisionVoid {contractBetweenIssuerAndRetailer := false, prohibitsCashDiscounts := true} == false)

-- not issuer-retailer contract, lower price (P01): section covers only contracts between a card issuer and a retailer
#guard (provisionVoid {contractBetweenIssuerAndRetailer := false, prohibitsLowerCashPrice := true} == false)

-- not issuer-retailer contract, both (P01): section covers only contracts between a card issuer and a retailer
#guard (provisionVoid {contractBetweenIssuerAndRetailer := false, prohibitsCashDiscounts := true, prohibitsLowerCashPrice := true} == false)

-- not issuer-retailer contract, neither (P01): nothing prohibited and wrong contract
#guard (provisionVoid {contractBetweenIssuerAndRetailer := false} == false)

-- explicit issuer-retailer, discounts (P01): prohibiting discounts in issuer-retailer contract is void
#guard (decide (provisionVoid {contractBetweenIssuerAndRetailer := true, prohibitsCashDiscounts := true, prohibitsLowerCashPrice := false} = true))

-- explicit issuer-retailer, lower price (P01): prohibiting lower cash price in issuer-retailer contract is void
#guard (decide (provisionVoid {contractBetweenIssuerAndRetailer := true, prohibitsCashDiscounts := false, prohibitsLowerCashPrice := true} = true))

-- explicit issuer-retailer, neither (P01): provision without such effect is not voided by this section
#guard (decide (provisionVoid {contractBetweenIssuerAndRetailer := true, prohibitsCashDiscounts := false, prohibitsLowerCashPrice := false} = false))

-- explicit issuer-retailer, both (P01): both prohibitions, void
#guard (decide (provisionVoid {contractBetweenIssuerAndRetailer := true, prohibitsCashDiscounts := true, prohibitsLowerCashPrice := true} = true))

end CaliforniaLaw.CIV.S1748
