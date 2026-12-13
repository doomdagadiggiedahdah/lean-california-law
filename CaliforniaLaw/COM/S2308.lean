/-!
# Commercial Code § 2308

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** Unless otherwise agreed
(a) The place for delivery of goods is the seller’s place of business or if he has none his residence; but

**P02** (b) In a contract for sale of identified goods which to the knowledge of the parties at the time of contracting are in some other place, that place is the place for their delivery; and

**P03** (c) Documents of title may be delivered through customary banking channels.
-/

/-!
## Choices made where the text is open

- If the parties agreed on a place, I return agreedPlace and it overrides both (a) and (b). The text says only "unless otherwise agreed", so the agreement could be about something narrower.
- In (b), "some other place" is read as a place other than the seller's own, as the header says. It is not clear whether "other" means other than the seller's place of business or other than where (a) would put delivery.
-/

/-!
## Points a checker marked as unclear or missing

- P03 (documents of title may go through customary banking channels) is not modeled.
-/

namespace CaliforniaLaw.COM.S2308

/-- Where the seller is, for delivery purposes (P01). -/
inductive DeliveryPlace where
  /-- The seller's place of business (P01(a)). -/
  | sellerBusiness
  /-- The seller's residence (P01(a)), used only when the seller has no place of business. -/
  | sellerResidence
  /-- The place where identified goods are known by both parties to be (P02). -/
  | goodsLocation
  /-- A place fixed by the parties' agreement (P01 "unless otherwise agreed"). -/
  | agreedPlace
  deriving DecidableEq, Repr

/-- Facts about a contract for the sale of goods. -/
structure Case where
  /-- The parties agreed on a different place of delivery (P01 "unless otherwise agreed"). -/
  agreedOtherPlace : Bool := false
  /-- The seller has a place of business (P01(a)). -/
  sellerHasPlaceOfBusiness : Bool := true
  /-- The goods are identified goods at the time of contracting (P02). -/
  goodsIdentified : Bool := false
  /-- At the time of contracting both parties knew the identified goods were in a place other than the seller's (P02). -/
  partiesKnewGoodsElsewhere : Bool := false
  deriving DecidableEq, Repr

/-- The place for delivery of the goods. Does NOT cover timing, documents of title (P03), or the cost of delivery. -/
-- "Unless otherwise agreed (a) The place for delivery of goods is the seller's place of business or if he has
-- none his residence; but (b) In a contract for sale of identified goods which to the knowledge of the parties
-- at the time of contracting are in some other place, that place is the place for their delivery"
-- Order: agreement first, then (b), then (a).
def deliveryPlace (c : Case) : DeliveryPlace :=
  if c.agreedOtherPlace then DeliveryPlace.agreedPlace
  else if c.goodsIdentified && c.partiesKnewGoodsElsewhere then DeliveryPlace.goodsLocation
  else if c.sellerHasPlaceOfBusiness then DeliveryPlace.sellerBusiness
  else DeliveryPlace.sellerResidence

#guard deliveryPlace ({} : Case) == DeliveryPlace.sellerBusiness
#guard deliveryPlace ({ sellerHasPlaceOfBusiness := false } : Case) == DeliveryPlace.sellerResidence
#guard deliveryPlace ({ agreedOtherPlace := true } : Case) == DeliveryPlace.agreedPlace
#guard deliveryPlace ({ goodsIdentified := true, partiesKnewGoodsElsewhere := true } : Case) == DeliveryPlace.goodsLocation
#guard deliveryPlace ({ goodsIdentified := true } : Case) == DeliveryPlace.sellerBusiness
#guard deliveryPlace ({ partiesKnewGoodsElsewhere := true } : Case) == DeliveryPlace.sellerBusiness
#guard deliveryPlace ({ agreedOtherPlace := true, goodsIdentified := true, partiesKnewGoodsElsewhere := true } : Case) == DeliveryPlace.agreedPlace
#guard deliveryPlace ({ sellerHasPlaceOfBusiness := false, goodsIdentified := true, partiesKnewGoodsElsewhere := true } : Case) == DeliveryPlace.goodsLocation

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default (P01): seller's place of business
#guard (deliveryPlace ({} : Case) == DeliveryPlace.sellerBusiness)

-- no place of business (P01): if he has none his residence
#guard (deliveryPlace {sellerHasPlaceOfBusiness := false} == DeliveryPlace.sellerResidence)

-- agreed other place (P01): unless otherwise agreed
#guard (deliveryPlace {agreedOtherPlace := true} == DeliveryPlace.agreedPlace)

-- agreed, no place of business (P01): agreement controls
#guard (deliveryPlace {agreedOtherPlace := true, sellerHasPlaceOfBusiness := false} == DeliveryPlace.agreedPlace)

-- agreed beats known goods location (P01 P02): unless otherwise agreed governs (b) too
#guard (deliveryPlace {agreedOtherPlace := true, goodsIdentified := true, partiesKnewGoodsElsewhere := true} == DeliveryPlace.agreedPlace)

-- identified goods known elsewhere (P02): that place is the place for delivery
#guard (deliveryPlace {goodsIdentified := true, partiesKnewGoodsElsewhere := true} == DeliveryPlace.goodsLocation)

-- identified goods known elsewhere, no business (P02): (b) overrides residence
#guard (deliveryPlace {goodsIdentified := true, partiesKnewGoodsElsewhere := true, sellerHasPlaceOfBusiness := false} == DeliveryPlace.goodsLocation)

-- identified but not known elsewhere (P01 P02): (b) needs knowledge of the parties
#guard (deliveryPlace {goodsIdentified := true} == DeliveryPlace.sellerBusiness)

-- identified, not known, no business (P01 P02): falls back to residence
#guard (deliveryPlace {goodsIdentified := true, sellerHasPlaceOfBusiness := false} == DeliveryPlace.sellerResidence)

-- known elsewhere but not identified (P01 P02): (b) applies only to identified goods
#guard (deliveryPlace {partiesKnewGoodsElsewhere := true} == DeliveryPlace.sellerBusiness)

-- known elsewhere, not identified, no business (P01 P02): (b) not met; residence
#guard (deliveryPlace {partiesKnewGoodsElsewhere := true, sellerHasPlaceOfBusiness := false} == DeliveryPlace.sellerResidence)

-- everything true (P01 P02): agreement controls
#guard (deliveryPlace {agreedOtherPlace := true, sellerHasPlaceOfBusiness := false, goodsIdentified := true, partiesKnewGoodsElsewhere := true} == DeliveryPlace.agreedPlace)

end CaliforniaLaw.COM.S2308
