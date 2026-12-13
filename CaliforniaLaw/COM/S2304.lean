/-!
# Commercial Code § 2304

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) The price can be made payable in money or otherwise.

**P02** If it is payable in whole or in part in goods each party is a seller of the goods which he is to transfer.

**P03** (2) Even though all or part of the price is payable in an interest in realty the transfer of the goods and the seller’s obligations with reference to them are subject to this division, but not the transfer of the interest in realty or the transferor’s obligations in connection therewith.
-/

/-!
## Choices made where the text is open

- "each party is a seller of the goods which he is to transfer": counted as 2 sellers whenever any part of the price is payable in goods. If a party gives goods and the other gives only realty, still 2 here; confirm.
- goodsTransferSubjectToDivision is true for every Case, because the section says the goods transfer is subject to the division even when realty is part of the price. It does not check that a contract for sale exists.
- Whether `goodsTransferSubjectToDivision` is true when no part of the price is payable in realty; P03 speaks only of prices payable in realty.
-/

/-!
## Points a checker marked as unclear or missing

- sellerCount assumes a two-party exchange (2 sellers when goods form part of the price). P02 says 'each party', so with more parties the count would differ, but the facts can't express more than two parties.
- P03's exclusion of the realty transfer and the transferor's realty obligations from the division has no function of its own; it appears only in a docstring.
-/

namespace CaliforniaLaw.COM.S2304

/-- Facts about one exchange where the price is not just money (Commercial Code 2304). -/
structure Case where
  /-- The price is payable in money in whole or in part (P01). -/
  payableInMoney : Bool := true
  /-- The price is payable in whole or in part in goods (P02). -/
  payableInGoods : Bool := false
  /-- The price is payable in whole or in part in an interest in realty (P03). -/
  payableInRealty : Bool := false
  deriving DecidableEq, Repr

/-- Number of parties who are sellers of goods: 2 if the price is payable at least in part in goods (each party is a seller of the goods he transfers), otherwise 1 (P01, P02). -/
-- P01: "The price can be made payable in money or otherwise."
-- P02: "If it is payable in whole or in part in goods each party is a seller of the goods which he is to transfer."
def sellerCount (c : Case) : Nat :=
  if c.payableInGoods then 2 else 1

/-- Whether the transfer of the goods and the seller's obligations about them are subject to this division. The transfer of the interest in realty is never subject to it (P03). -/
-- P03: "Even though all or part of the price is payable in an interest in realty the transfer of the goods and the seller's obligations with reference to them are subject to this division, but not the transfer of the interest in realty"
-- Reading: the goods transfer is subject to the division whatever the form of price.
def goodsTransferSubjectToDivision (c : Case) : Bool :=
  let _ := c
  true

#guard sellerCount {} == 1
#guard sellerCount { payableInGoods := true } == 2
#guard sellerCount { payableInGoods := true, payableInMoney := false } == 2
#guard sellerCount { payableInGoods := true, payableInRealty := true } == 2
#guard sellerCount { payableInRealty := true } == 1
#guard sellerCount { payableInMoney := false, payableInRealty := true } == 1
#guard goodsTransferSubjectToDivision {} == true
#guard goodsTransferSubjectToDivision { payableInRealty := true } == true
#guard goodsTransferSubjectToDivision { payableInRealty := true, payableInMoney := false } == true
#guard goodsTransferSubjectToDivision { payableInGoods := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- money only: one seller (P01): no goods in the price
#guard (sellerCount {payableInMoney := true} == 1)

-- goods only: two sellers (P02): each party is a seller of the goods he transfers
#guard (sellerCount {payableInMoney := false, payableInGoods := true} == 2)

-- money and goods: two sellers (P02): payable in part in goods
#guard (sellerCount {payableInMoney := true, payableInGoods := true} == 2)

-- realty only: one seller (P02 P03): realty is not goods
#guard (sellerCount {payableInMoney := false, payableInRealty := true} == 1)

-- money and realty: one seller (P02 P03): no goods in the price
#guard (sellerCount {payableInMoney := true, payableInRealty := true} == 1)

-- goods and realty: two sellers (P02): payable in part in goods
#guard (sellerCount {payableInMoney := false, payableInGoods := true, payableInRealty := true} == 2)

-- money, goods and realty: two sellers (P02): payable in part in goods
#guard (sellerCount {payableInMoney := true, payableInGoods := true, payableInRealty := true} == 2)

-- nothing flagged: one seller (P02): not payable in goods, so otherwise 1
#guard (sellerCount {payableInMoney := false} == 1)

-- realty only: goods transfer subject (P03): even though all the price is in realty
#guard (goodsTransferSubjectToDivision {payableInMoney := false, payableInRealty := true} == true)

-- money and realty: goods transfer subject (P03): even though part of the price is in realty
#guard (goodsTransferSubjectToDivision {payableInMoney := true, payableInRealty := true} == true)

-- goods and realty: goods transfer subject (P02 P03): even though part of the price is in realty
#guard (goodsTransferSubjectToDivision {payableInMoney := false, payableInGoods := true, payableInRealty := true} == true)

-- all three: goods transfer subject (P03): even though part of the price is in realty
#guard (goodsTransferSubjectToDivision {payableInMoney := true, payableInGoods := true, payableInRealty := true} == true)

end CaliforniaLaw.COM.S2304
