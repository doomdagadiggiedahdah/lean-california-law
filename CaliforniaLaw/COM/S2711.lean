/-!
# Commercial Code § 2711

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Where the seller fails to make delivery or repudiates or the buyer rightfully rejects or justifiably revokes acceptance then with respect to any goods involved, and with respect to the whole if the breach goes to the whole contract (Section 2612), the buyer may cancel and whether or not he has done so may in addition to recovering so much of the price as has been paid

**P02** (a) “Cover” and have damages under the next section as to all the goods affected whether or not they have been identified to the contract; or

**P03** (b) Recover damages for nondelivery as provided in this division (Section 2713).

**P04** (2) Where the seller fails to deliver or repudiates the buyer may also

**P05** (a) If the goods have been identified recover them as provided in the division (Section 2502); or

**P06** (b) In a proper case obtain specific performance or replevy the goods as
provided in this division (Section 2716).

**P07** (3) On rightful rejection or justifiable revocation of acceptance a buyer has a security interest in goods in his possession or control for any payments made on their price and any expenses reasonably incurred in their inspection, receipt, transportation, care and custody and may hold such goods and resell them in like manner as an aggrieved seller (Section 2706).
-/

/-!
## Choices made where the text is open

- Whether a case is a "proper case" for specific performance or replevin (P06) is for a court. I use the input flag as given.
- Whether the buyer must choose between cover (P02) and nondelivery damages (P03) is not modelled. The text says "or", and the rules only say whether either is open.
- "With respect to the whole if the breach goes to the whole contract" limits which goods the remedies cover, not whether they are available. So breachGoesToWholeContract is not used.
- P07 gives a security interest only on rejection or revocation, not on seller non-delivery. A buyer who both has the goods and has paid but did neither of those gets 0.
- Recovering "so much of the price as has been paid" (P01) is an amount and is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P02 and P03 are alternatives ('or'). The code merges them into one permission, so it does not enforce that the buyer must choose between them.
- The code does not model recovery of the price paid (P01), the scope 'as to the whole if the breach goes to the whole contract', or the right to hold and resell (P07). It returns only permissions and the amount of the security interest.
-/

namespace CaliforniaLaw.COM.S2711

/-- Facts about a buyer's remedies for a seller's breach (P01-P07). -/
structure Case where
  /-- The seller fails to make delivery (P01). -/
  sellerFailsToDeliver : Bool := false
  /-- The seller repudiates (P01). -/
  sellerRepudiates : Bool := false
  /-- The buyer rightfully rejected the goods (P01, P07). -/
  buyerRightfullyRejected : Bool := false
  /-- The buyer justifiably revoked acceptance (P01, P07). -/
  buyerJustifiablyRevoked : Bool := false
  /-- The breach goes to the whole contract (P01, Section 2612). -/
  breachGoesToWholeContract : Bool := false
  /-- The goods have been identified to the contract (P02, P05). -/
  goodsIdentified : Bool := false
  /-- It is a "proper case" for specific performance or replevin under Section 2716; a court-decided question (P06). -/
  properCaseForSpecificPerformance : Bool := false
  /-- The goods are in the buyer's possession or control (P07). -/
  buyerHasPossessionOrControl : Bool := false
  /-- Part of the price already paid by the buyer, in cents (P01, P07). -/
  pricePaidCents : Nat := 0
  /-- Reasonably incurred expenses of inspection, receipt, transportation, care and custody, in cents (P07). -/
  reasonableExpensesCents : Nat := 0
  deriving DecidableEq, Repr

-- The P01 trigger: seller fails to deliver or repudiates, or buyer rightfully rejects or
-- justifiably revokes acceptance.
def breachTrigger (c : Case) : Bool :=
  c.sellerFailsToDeliver || c.sellerRepudiates || c.buyerRightfullyRejected || c.buyerJustifiablyRevoked

/-- True if the buyer may cancel (P01): seller failed to deliver or repudiated, or buyer rightfully rejected or justifiably revoked acceptance.
Does NOT cover the amount of any damages. -/
-- "(1) Where the seller fails to make delivery or repudiates or the buyer rightfully rejects
-- or justifiably revokes acceptance then ... the buyer may cancel"
def mayCancel (c : Case) : Bool := breachTrigger c

/-- True if the buyer may cover and recover damages (P02) or recover damages for nondelivery (P03), i.e. the P01 trigger holds.
Does NOT cover the amount of damages. -/
-- "(a) 'Cover' and have damages ... or (b) Recover damages for nondelivery"
-- The scope ("the whole if the breach goes to the whole contract") affects amount only.
def mayCoverOrRecoverDamages (c : Case) : Bool := breachTrigger c

/-- True if the buyer may in addition recover identified goods (P05) or obtain specific performance or replevin (P06); requires seller's failure to deliver or repudiation.
Does NOT cover damages. -/
-- "(2) Where the seller fails to deliver or repudiates the buyer may also (a) If the goods
-- have been identified recover them ...; or (b) In a proper case obtain specific performance
-- or replevy the goods"
def mayRecoverGoodsOrSpecificPerformance (c : Case) : Bool :=
  (c.sellerFailsToDeliver || c.sellerRepudiates) &&
    (c.goodsIdentified || c.properCaseForSpecificPerformance)

/-- The amount, in cents, of the buyer's security interest in goods held (P07): payments made on the price plus reasonable expenses, or 0 if there is no such interest.
Does NOT cover damages or the amount recoverable on resale. -/
-- "(3) On rightful rejection or justifiable revocation of acceptance a buyer has a security
-- interest in goods in his possession or control for any payments made on their price and any
-- expenses reasonably incurred in their inspection, receipt, transportation, care and custody"
def securityInterestCents (c : Case) : Nat :=
  if (c.buyerRightfullyRejected || c.buyerJustifiablyRevoked) && c.buyerHasPossessionOrControl then
    c.pricePaidCents + c.reasonableExpensesCents
  else 0

#guard mayCancel {} == false
#guard mayCancel { sellerFailsToDeliver := true } == true
#guard mayCancel { sellerRepudiates := true } == true
#guard mayCancel { buyerRightfullyRejected := true } == true
#guard mayCancel { buyerJustifiablyRevoked := true } == true
#guard mayCoverOrRecoverDamages {} == false
#guard mayCoverOrRecoverDamages { buyerJustifiablyRevoked := true } == true
#guard mayRecoverGoodsOrSpecificPerformance { sellerFailsToDeliver := true, goodsIdentified := true } == true
#guard mayRecoverGoodsOrSpecificPerformance { sellerRepudiates := true, properCaseForSpecificPerformance := true } == true
#guard mayRecoverGoodsOrSpecificPerformance { sellerRepudiates := true } == false
#guard mayRecoverGoodsOrSpecificPerformance { buyerRightfullyRejected := true, goodsIdentified := true, properCaseForSpecificPerformance := true } == false
#guard securityInterestCents { buyerRightfullyRejected := true, buyerHasPossessionOrControl := true, pricePaidCents := 500, reasonableExpensesCents := 70 } == 570
#guard securityInterestCents { buyerJustifiablyRevoked := true, buyerHasPossessionOrControl := true, pricePaidCents := 500 } == 500
#guard securityInterestCents { buyerRightfullyRejected := true, pricePaidCents := 500 } == 0
#guard securityInterestCents { sellerFailsToDeliver := true, buyerHasPossessionOrControl := true, pricePaidCents := 500 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no trigger, no cancel (P01): none of the four triggers
#guard (mayCancel {} == false)

-- fails to deliver cancel (P01): seller fails to make delivery
#guard (mayCancel {sellerFailsToDeliver := true} == true)

-- repudiation cancel (P01): seller repudiates
#guard (mayCancel {sellerRepudiates := true} == true)

-- rightful rejection cancel (P01): buyer rightfully rejects
#guard (mayCancel {buyerRightfullyRejected := true} == true)

-- justified revocation cancel (P01): buyer justifiably revokes acceptance
#guard (mayCancel {buyerJustifiablyRevoked := true} == true)

-- cover after rejection (P01 P02 P03): P01 trigger holds
#guard (mayCoverOrRecoverDamages {buyerRightfullyRejected := true} == true)

-- cover after repudiation (P01 P02 P03): P01 trigger holds
#guard (mayCoverOrRecoverDamages {sellerRepudiates := true} == true)

-- no cover without trigger (P01): no P01 trigger
#guard (mayCoverOrRecoverDamages {goodsIdentified := true, pricePaidCents := 1000} == false)

-- recover identified goods on nondelivery (P04 P05): seller fails to deliver and goods identified
#guard (mayRecoverGoodsOrSpecificPerformance {sellerFailsToDeliver := true, goodsIdentified := true} == true)

-- nondelivery, unidentified, not proper case (P04 P05 P06): neither P05 nor P06 condition
#guard (mayRecoverGoodsOrSpecificPerformance {sellerFailsToDeliver := true} == false)

-- repudiation, proper case (P04 P06): specific performance in a proper case
#guard (mayRecoverGoodsOrSpecificPerformance {sellerRepudiates := true, properCaseForSpecificPerformance := true} == true)

-- rejection only, no (2) remedies (P04): (2) requires failure to deliver or repudiation
#guard (mayRecoverGoodsOrSpecificPerformance {buyerRightfullyRejected := true, goodsIdentified := true, properCaseForSpecificPerformance := true} == false)

-- security interest after rejection (P07): payments 100000 + expenses 5000
#guard (securityInterestCents {buyerRightfullyRejected := true, buyerHasPossessionOrControl := true, pricePaidCents := 100000, reasonableExpensesCents := 5000} == 105000)

-- security interest after revocation (P07): 40000 + 2500
#guard (securityInterestCents {buyerJustifiablyRevoked := true, buyerHasPossessionOrControl := true, pricePaidCents := 40000, reasonableExpensesCents := 2500} == 42500)

-- rejection but no possession (P07): interest only in goods in his possession or control
#guard (securityInterestCents {buyerRightfullyRejected := true, buyerHasPossessionOrControl := false, pricePaidCents := 100000, reasonableExpensesCents := 5000} == 0)

-- nondelivery with possession, no rejection (P07): interest arises only on rejection or revocation
#guard (securityInterestCents {sellerFailsToDeliver := true, buyerHasPossessionOrControl := true, pricePaidCents := 100000} == 0)

-- expenses only (P07): 0 paid + 800 expenses
#guard (securityInterestCents {buyerRightfullyRejected := true, buyerHasPossessionOrControl := true, reasonableExpensesCents := 800} == 800)

end CaliforniaLaw.COM.S2711
