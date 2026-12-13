/-!
# Commercial Code § 2502

Status: **passed**

## The law

Stats. 2000, Ch. 1003, Sec. 5 (SB 2002, 1999-00 session). In force from 2001-07-01.

**P01** (1) Subject to subdivisions (2) and (3), and even though the goods have not been shipped, a buyer who has paid a part or all of the price of goods in which he or she has a special property under the provisions of the immediately preceding section may on making and keeping good a tender of any unpaid portion of their price recover them from the seller if either:

**P02** (a) In the case of
goods bought for personal, family, or household purposes, the seller repudiates or fails to deliver as required by the contract.

**P03** (b) In all cases, the seller becomes insolvent within 10 days after receipt of the first installment on their price.

**P04** (2) The buyer’s right to recover the goods under paragraph (a) of subdivision (1) vests upon acquisition of a special property, even if the seller had not then repudiated or failed to deliver.

**P05** (3) If the identification creating his or her special property has been made by the buyer, he or she acquires the right to recover the goods only if they conform to the contract for sale.
-/

/-!
## Choices made where the text is open

- P01 says "Subject to subdivisions (2) and (3)". Subdivision (3) is modelled as a bar when the buyer made the identification and goods do not conform. Subdivision (2) is only about timing and is not modelled.
- "Within 10 days" is read as 10 days or fewer (day 10 counts, day 11 does not).
- P03 ground (b) applies "in all cases", so it is not limited to personal/family/household goods. In ground (a), "personal, family, or household purposes" is read as qualifying both repudiation and failure to deliver.
- "Special property under the preceding section" is taken as given by hasSpecialProperty; that section is not in the text.
- The ground (b) insolvency clock is taken as measured from the seller's receipt of the first installment, as the header's daysToInsolvency states.
- Buyer who paid the full price and so has no unpaid portion to tender, with tenderedUnpaid = false.
-/

/-!
## Points a checker marked as unclear or missing

- there is no fact for 'the whole price is paid'. When nothing is unpaid, the tender requirement has nothing to apply to. But tenderedUnpaid defaults to false, and the code then refuses recovery. Whether a fully paid buyer must set tenderedUnpaid := true depends on how that field is read.
- daysToInsolvency is a Nat counted from receipt of the first installment. Insolvency before that receipt cannot be expressed.
- P04, the vesting time for ground (a), has no time facts. So a question like whether the right existed before repudiation cannot be asked. This does not change the result of buyerMayRecover.
-/

namespace CaliforniaLaw.COM.S2502

/-- Facts about a buyer seeking to recover goods from a seller. -/
structure Case where
  /-- Buyer has paid part or all of the price (P01). -/
  paidPartOrAll : Bool := false
  /-- Buyer has a special property in the goods under the preceding section (P01, P04). -/
  hasSpecialProperty : Bool := false
  /-- Buyer made and kept good a tender of any unpaid portion of the price (P01). -/
  tenderedUnpaid : Bool := false
  /-- Goods were bought for personal, family, or household purposes (P02). -/
  personalFamilyHousehold : Bool := false
  /-- Seller repudiates or fails to deliver as the contract requires (P02). -/
  sellerRepudiatesOrFails : Bool := false
  /-- Seller became insolvent (P03). -/
  sellerInsolvent : Bool := false
  /-- Days from seller's receipt of the first installment of the price to insolvency; only
  meaningful if sellerInsolvent (P03). -/
  daysToInsolvency : Nat := 0
  /-- The identification creating the special property was made by the buyer (P05). -/
  identifiedByBuyer : Bool := false
  /-- The goods conform to the contract for sale (P05). -/
  goodsConform : Bool := true
  deriving DecidableEq, Repr

/-- Helper: ground (a), personal/family/household goods and seller repudiates or fails to deliver. -/
def groundA (c : Case) : Bool :=
  c.personalFamilyHousehold && c.sellerRepudiatesOrFails

/-- Helper: ground (b), "In all cases, the seller becomes insolvent within 10 days after receipt of
the first installment" (10 days exactly is within). -/
def groundB (c : Case) : Bool :=
  c.sellerInsolvent && decide (c.daysToInsolvency ≤ 10)

/-- True if the buyer may recover the goods from the seller (P01-P05), even if not shipped.
Does NOT cover other remedies. -/
-- "a buyer who has paid a part or all of the price of goods in which he or she has a special
-- property ... may on making and keeping good a tender of any unpaid portion of their price
-- recover them from the seller if either: (a) ... (b) ..."
-- P05: "If the identification ... has been made by the buyer, he or she acquires the right to
-- recover the goods only if they conform to the contract for sale."
-- P04 concerns timing of vesting only; no timing fact in the header, so no effect here.
def buyerMayRecover (c : Case) : Bool :=
  c.paidPartOrAll && c.hasSpecialProperty && c.tenderedUnpaid &&
  (groundA c || groundB c) &&
  (!c.identifiedByBuyer || c.goodsConform)

#guard buyerMayRecover { paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := true,
                                          personalFamilyHousehold := true, sellerRepudiatesOrFails := true } == true
#guard buyerMayRecover { paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := true,
                                          personalFamilyHousehold := false, sellerRepudiatesOrFails := true } == false
#guard buyerMayRecover { paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := true,
                                          sellerInsolvent := true, daysToInsolvency := 10 } == true
#guard buyerMayRecover { paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := true,
                                          sellerInsolvent := true, daysToInsolvency := 11 } == false
#guard buyerMayRecover { paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := true,
                                          sellerInsolvent := true, daysToInsolvency := 9 } == true
#guard buyerMayRecover { paidPartOrAll := false, hasSpecialProperty := true, tenderedUnpaid := true,
                                          sellerInsolvent := true, daysToInsolvency := 1 } == false
#guard buyerMayRecover { paidPartOrAll := true, hasSpecialProperty := false, tenderedUnpaid := true,
                                          sellerInsolvent := true, daysToInsolvency := 1 } == false
#guard buyerMayRecover { paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := false,
                                          sellerInsolvent := true, daysToInsolvency := 1 } == false
#guard buyerMayRecover { paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := true,
                                          sellerInsolvent := true, daysToInsolvency := 1, identifiedByBuyer := true, goodsConform := false } == false
#guard buyerMayRecover { paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := true,
                                          sellerInsolvent := true, daysToInsolvency := 1, identifiedByBuyer := true, goodsConform := true } == true
#guard buyerMayRecover { paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := true,
                                          sellerInsolvent := true, daysToInsolvency := 1, identifiedByBuyer := false, goodsConform := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- consumer goods, seller fails (P01 P02): personal goods, seller fails to deliver
#guard (buyerMayRecover {paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := true, personalFamilyHousehold := true, sellerRepudiatesOrFails := true} == true)

-- business goods, seller fails (P02): (a) only for personal/family/household
#guard (buyerMayRecover {paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := true, personalFamilyHousehold := false, sellerRepudiatesOrFails := true} == false)

-- consumer goods, no failure (P02): no repudiation or failure, no insolvency
#guard (buyerMayRecover {paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := true, personalFamilyHousehold := true} == false)

-- insolvent at 10 days (P03): within 10 days
#guard (buyerMayRecover {paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := true, sellerInsolvent := true, daysToInsolvency := 10} == true)

-- insolvent at 11 days (P03): beyond 10 days
#guard (buyerMayRecover {paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := true, sellerInsolvent := true, daysToInsolvency := 11} == false)

-- insolvent at 9 days (P03): within 10 days
#guard (buyerMayRecover {paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := true, sellerInsolvent := true, daysToInsolvency := 9} == true)

-- not insolvent, days 5 (P03): no insolvency
#guard (buyerMayRecover {paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := true, sellerInsolvent := false, daysToInsolvency := 5} == false)

-- nothing paid (P01): must have paid part or all
#guard (buyerMayRecover {paidPartOrAll := false, hasSpecialProperty := true, tenderedUnpaid := true, personalFamilyHousehold := true, sellerRepudiatesOrFails := true} == false)

-- no special property (P01): special property required
#guard (buyerMayRecover {paidPartOrAll := true, hasSpecialProperty := false, tenderedUnpaid := true, personalFamilyHousehold := true, sellerRepudiatesOrFails := true} == false)

-- no tender (P01): must tender unpaid portion
#guard (buyerMayRecover {paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := false, personalFamilyHousehold := true, sellerRepudiatesOrFails := true} == false)

-- buyer identified, nonconforming (P05): buyer identification requires conformity
#guard (buyerMayRecover {paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := true, personalFamilyHousehold := true, sellerRepudiatesOrFails := true, identifiedByBuyer := true, goodsConform := false} == false)

-- buyer identified, conforming (P05): conforming goods
#guard (buyerMayRecover {paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := true, personalFamilyHousehold := true, sellerRepudiatesOrFails := true, identifiedByBuyer := true, goodsConform := true} == true)

-- seller identified, nonconforming (P01 P05): conformity only required when buyer identified
#guard (buyerMayRecover {paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := true, personalFamilyHousehold := true, sellerRepudiatesOrFails := true, identifiedByBuyer := false, goodsConform := false} == true)

-- insolvent 11 days but consumer failure (P02 P03): (a) suffices
#guard (buyerMayRecover {paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := true, personalFamilyHousehold := true, sellerRepudiatesOrFails := true, sellerInsolvent := true, daysToInsolvency := 11} == true)

-- buyer identified nonconforming, insolvency (P03 P05): P05 applies to all cases
#guard (buyerMayRecover {paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := true, sellerInsolvent := true, daysToInsolvency := 5, identifiedByBuyer := true, goodsConform := false} == false)

-- insolvent 5 days, business goods (P03): (b) applies in all cases
#guard (buyerMayRecover {paidPartOrAll := true, hasSpecialProperty := true, tenderedUnpaid := true, personalFamilyHousehold := false, sellerInsolvent := true, daysToInsolvency := 5} == true)

end CaliforniaLaw.COM.S2502
