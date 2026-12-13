/-!
# Commercial Code § 2403

Status: **passed**

## The law

Stats. 1967, Ch. 799. In force from between 1967-01-01 and 1969-01-01 (exact day not in files).

**P01** (1) A purchaser of goods acquires all title which his transferor had or had power to transfer except that a purchaser of a limited interest acquires rights only to the extent of the interest purchased.

**P02** A person with voidable title has power to transfer a good title to a good faith purchaser for value.

**P03** When goods have been delivered under a transaction of purchase the purchaser has such power even though

**P04** (a) The transferor was deceived as to the identity of the purchaser, or

**P05** (b) The delivery was in exchange for a check which is later dishonored, or

**P06** (c) It was agreed that the transaction was to be a “cash sale,” or

**P07** (d) The delivery was procured through fraud punishable as larcenous under the criminal law.

**P08** (2) Any entrusting of possession of goods to a merchant who deals in goods of that kind gives him power to transfer all rights
of the entruster to a buyer in ordinary course of business.

**P09** (3) “Entrusting” includes any delivery and any acquiescence in retention of possession for the purpose of sale, obtaining offers to purchase, locating a buyer, or the like; regardless of any condition expressed between the parties to the delivery or acquiescence and regardless of whether the procurement of the entrusting or the possessor’s disposition of the goods have been such as to be larcenous under the criminal law.

**P10** (4) The rights of other purchasers of goods and of lien creditors are governed by the divisions on secured transactions (Division 9), bulk transfers (Division 6) and documents of title (Division 7).
-/

/-!
## Choices made where the text is open

- The header describes the voidable-title route as also needing "goods delivered under a purchase transaction". The text of P02 alone says a person with voidable title can transfer good title to a good faith purchaser for value, without a delivery condition; P03 only adds that the four listed situations do not defeat that power. I followed the header. Is a delivery fact really missing from the law's own wording, or should it be dropped?
- Header: no fact says a limited interest was purchased (P01 exception); I did not model it.
- "Buyer in ordinary course of business" is one yes/no; good faith and value are assumed inside it for route (c).
- Voidable title, good faith purchaser for value, goods not delivered under a transaction of purchase: P02 gives the power with no delivery condition; P03 only lists cases where delivery is made.
- A buyer in ordinary course who did not act in good faith or did not give value: the section does not define "buyer in ordinary course".
-/

/-!
## Points a checker marked as unclear or missing

- P01 says a purchaser acquires all title the transferor had. A buyer who is not in good faith (or gave no value) from a voidable-title holder still gets the voidable title. The code returns false there, which fits only if the output means 'acquires good/full title'.
- P03-P07 are read as widening P02 ('even though'), not as a precondition, so deliveredUnderPurchase is not required for the voidable-title path. This is a fair reading of the text.
- P01 limited-interest exception: no field for a purchaser of a limited interest, so the code cannot say that such a buyer gets rights only to the extent of the interest purchased.
- P08 gives the merchant power to transfer only 'all rights of the entruster'. The entruster's own title is not modeled, so buyerAcquiresTitle = true under entrusting does not show whether those rights amount to good title (for example, when a thief entrusts).
- P10 (rights of other purchasers and of lien creditors) is outside the model, correctly so.
-/

namespace CaliforniaLaw.COM.S2403

/-- What title the transferor (seller) had in the goods (P01-P02). -/
inductive TransferorTitle where
  /-- Good, full title. -/
  | good
  /-- Voidable title (for example, goods obtained by deceit about identity, a later-dishonored check, a "cash sale" not honored, or larcenous fraud; P04-P07). -/
  | voidable
  /-- No title and no power to transfer (for example, a thief) apart from entrusting. -/
  | none
  deriving DecidableEq, Repr

/-- A purchase of goods. -/
structure Case where
  /-- The title the transferor had (P01-P02). -/
  transferorTitle : TransferorTitle := TransferorTitle.none
  /-- The buyer purchased in good faith (P02). -/
  buyerGoodFaith : Bool := false
  /-- The buyer gave value (P02). -/
  buyerGaveValue : Bool := false
  /-- The goods were delivered to the transferor under a transaction of purchase (P03). -/
  deliveredUnderPurchase : Bool := false
  /-- The owner entrusted possession of the goods to the transferor: any delivery or acquiescence in retention of possession for sale, obtaining offers, locating a buyer or the like, regardless of conditions or whether larcenous (P08-P09). -/
  entrustedToTransferor : Bool := false
  /-- The transferor is a merchant who deals in goods of that kind (P08). -/
  transferorIsMerchantInKind : Bool := false
  /-- The buyer is a buyer in ordinary course of business (P08). -/
  buyerInOrdinaryCourse : Bool := false
  deriving DecidableEq, Repr

/-- True if the buyer acquires the full title/rights the transferor had or had power to transfer: (a) transferor had good title; (b) transferor had voidable title, goods delivered under a purchase transaction, and buyer is a good faith purchaser for value; or (c) goods entrusted to a merchant dealing in goods of that kind and buyer is a buyer in ordinary course (P01-P09). If only a limited interest was purchased, the answer concerns the interest purchased. Does NOT cover rights of other purchasers or lien creditors (Divisions 9, 6, 7; P10). -/
-- "A purchaser of goods acquires all title which his transferor had or had power to transfer"
-- (good title case).
-- "A person with voidable title has power to transfer a good title to a good faith purchaser for
-- value." P03-P07 only say the power exists "even though" the transferor was deceived, paid by a
-- bad check, agreed to a cash sale, or was defrauded; they do not narrow P02. So
-- deliveredUnderPurchase is NOT required here (plainest reading; see the open points above).
-- "Any entrusting of possession of goods to a merchant who deals in goods of that kind gives him
-- power to transfer all rights of the entruster to a buyer in ordinary course of business."
def buyerAcquiresTitle (c : Case) : Bool :=
  (c.transferorTitle == TransferorTitle.good)
  || (c.transferorTitle == TransferorTitle.voidable && c.buyerGoodFaith && c.buyerGaveValue)
  || (c.entrustedToTransferor && c.transferorIsMerchantInKind && c.buyerInOrdinaryCourse)

#guard buyerAcquiresTitle { transferorTitle := TransferorTitle.good } == true
#guard buyerAcquiresTitle { transferorTitle := TransferorTitle.none } == false
#guard buyerAcquiresTitle { transferorTitle := TransferorTitle.voidable, buyerGoodFaith := true, buyerGaveValue := true } == true
#guard buyerAcquiresTitle { transferorTitle := TransferorTitle.voidable, buyerGoodFaith := true, buyerGaveValue := false } == false
#guard buyerAcquiresTitle { transferorTitle := TransferorTitle.voidable, buyerGoodFaith := false, buyerGaveValue := true } == false
#guard buyerAcquiresTitle { entrustedToTransferor := true, transferorIsMerchantInKind := true, buyerInOrdinaryCourse := true } == true
#guard buyerAcquiresTitle { entrustedToTransferor := true, transferorIsMerchantInKind := false, buyerInOrdinaryCourse := true } == false
#guard buyerAcquiresTitle { entrustedToTransferor := true, transferorIsMerchantInKind := true, buyerInOrdinaryCourse := false } == false
#guard buyerAcquiresTitle { entrustedToTransferor := false, transferorIsMerchantInKind := true, buyerInOrdinaryCourse := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- good title (P01): purchaser acquires all title transferor had
#guard (buyerAcquiresTitle {transferorTitle := TransferorTitle.good, buyerGoodFaith := true, buyerGaveValue := true} == true)

-- good title, bad faith buyer (P01): P01 has no good faith condition
#guard (buyerAcquiresTitle {transferorTitle := TransferorTitle.good} == true)

-- voidable, delivered, good faith for value (P02 P03): power to transfer good title
#guard (buyerAcquiresTitle {transferorTitle := TransferorTitle.voidable, buyerGoodFaith := true, buyerGaveValue := true, deliveredUnderPurchase := true} == true)

-- voidable, bad faith (P02): needs good faith purchaser
#guard (buyerAcquiresTitle {transferorTitle := TransferorTitle.voidable, buyerGoodFaith := false, buyerGaveValue := true, deliveredUnderPurchase := true} == false)

-- voidable, no value (P02): needs purchaser for value
#guard (buyerAcquiresTitle {transferorTitle := TransferorTitle.voidable, buyerGoodFaith := true, buyerGaveValue := false, deliveredUnderPurchase := true} == false)

-- thief, good faith buyer (P01): no title, no power, no entrusting
#guard (buyerAcquiresTitle {transferorTitle := TransferorTitle.none, buyerGoodFaith := true, buyerGaveValue := true, deliveredUnderPurchase := true} == false)

-- nothing (P01): no title and no power
#guard (buyerAcquiresTitle {} == false)

-- entrusted to merchant, ordinary course (P08 P09): entrusting gives merchant power to transfer
#guard (buyerAcquiresTitle {transferorTitle := TransferorTitle.none, entrustedToTransferor := true, transferorIsMerchantInKind := true, buyerInOrdinaryCourse := true} == true)

-- entrusted, not merchant in kind (P08): merchant dealing in goods of that kind required
#guard (buyerAcquiresTitle {transferorTitle := TransferorTitle.none, entrustedToTransferor := true, transferorIsMerchantInKind := false, buyerInOrdinaryCourse := true} == false)

-- entrusted, not ordinary course (P08): buyer in ordinary course required
#guard (buyerAcquiresTitle {transferorTitle := TransferorTitle.none, entrustedToTransferor := true, transferorIsMerchantInKind := true, buyerInOrdinaryCourse := false} == false)

-- merchant but not entrusted (P08): entrusting required
#guard (buyerAcquiresTitle {transferorTitle := TransferorTitle.none, entrustedToTransferor := false, transferorIsMerchantInKind := true, buyerInOrdinaryCourse := true} == false)

-- voidable, not delivered, but entrusted to merchant (P08): entrusting rule applies
#guard (buyerAcquiresTitle {transferorTitle := TransferorTitle.voidable, deliveredUnderPurchase := false, entrustedToTransferor := true, transferorIsMerchantInKind := true, buyerInOrdinaryCourse := true} == true)

-- audit 1 case 0 (whole section): P02 gives the power with no condition attached. P03's 'even though' list only says this power survives certain defects when goods were delivered under a purchase. It does not make delivery a requirement. So a good faith purchaser for value from a holder of voidable title gets good title.
#guard (buyerAcquiresTitle { transferorTitle := TransferorTitle.voidable, buyerGoodFaith := true, buyerGaveValue := true, deliveredUnderPurchase := false } == true)

end CaliforniaLaw.COM.S2403
