/-!
# Commercial Code § 7308

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) A carrier’s lien on goods may be enforced by public or private sale of the goods, in bulk or in packages, at any time or place and on any terms that are commercially reasonable, after notifying all persons known to claim an interest in the goods.

**P02** The notification must include a statement of the amount due, the nature of the proposed sale, and the time and place of any public sale.

**P03** The fact that a better price could have been obtained by a sale at a different time or in a method different from that selected by the carrier is not of itself sufficient to establish that the sale was not made in a commercially reasonable manner.

**P04** The carrier sells goods in a commercially reasonable manner if the carrier sells the goods in the usual manner in any recognized market therefor, sells at the price current in that market at the time of
the sale, or otherwise sells in conformity with commercially reasonable practices among dealers in the type of goods sold.

**P05** A sale of more goods than apparently necessary to be offered to ensure satisfaction of the obligation is not commercially reasonable, except in cases covered by the preceding sentence.

**P06** (b) Before any sale pursuant to this section, any person claiming a right in the goods may pay the amount necessary to satisfy the lien and the reasonable expenses incurred in complying with this section.

**P07** In that event, the goods may not be sold but must be retained by the carrier, subject to the terms of the bill of lading and this division.

**P08** (c) A carrier may buy at any public sale pursuant to this section.

**P09** (d) A purchaser in good faith of goods sold to enforce a carrier’s lien takes the goods free of any rights of persons against which the lien was valid, despite the carrier’s noncompliance with this section.

**P10** (e) A carrier may satisfy its lien from the proceeds of any sale pursuant to this section but shall hold the balance, if any, for delivery on demand to any person to which the carrier would have been bound to deliver the goods.

**P11** (f) The rights provided by this section are in addition to all other rights allowed by law to a creditor against a debtor.

**P12** (g) A carrier’s lien may be enforced pursuant to either subdivision (a) or the procedure set forth in subdivision (b) of Section 7210.

**P13** (h) A carrier is liable for damages caused by failure to comply with the requirements for sale under this section and, in case of willful violation, is liable for conversion.
-/

/-!
## Choices made where the text is open

- Whether a sale is "otherwise commercially reasonable" is left to the court. I take it as a given Bool field.
- "Before any sale, any person claiming a right may pay ... the goods may not be sold": I treat a pre-sale payment by a claimant as making the sale non-compliant. Does it matter if the carrier did not know of the payment?
- P05 "except in cases covered by the preceding sentence": I read it as any one of the three safe-harbor facts overriding the overselling bar.
- The three safe-harbor facts are joined by "or". I treat any one as enough.
- The notice duty is "all persons known to claim an interest". Whether a person is "known" is taken as given in the field.
- balanceToHoldCents ignores whether the lien amount was proper, and the header has no field for a person entitled to the balance.
- Whether a safe-harbor sale (P04) also needs the time, place and other terms to be commercially reasonable under P01; not tested beyond the header's reading.
-/

namespace CaliforniaLaw.COM.S7308

/-- Facts about one carrier's lien sale. -/
structure Case where
  /-- The carrier notified all persons known to claim an interest in the goods (P01). -/
  notifiedAllKnownClaimants : Bool := false
  /-- The notification stated the amount due, the nature of the proposed sale, and the time and place of any public sale (P02). -/
  notificationHadRequiredContent : Bool := false
  /-- Carrier sold in the usual manner in a recognized market (P04). -/
  soldInUsualMannerInRecognizedMarket : Bool := false
  /-- Carrier sold at the price current in that market at the time of sale (P04). -/
  soldAtCurrentMarketPrice : Bool := false
  /-- Carrier sold in conformity with commercially reasonable practices among dealers in that type of goods (P04). -/
  soldPerDealerPractices : Bool := false
  /-- Carrier sold more goods than apparently necessary to satisfy the obligation (P05). -/
  soldMoreGoodsThanNecessary : Bool := false
  /-- Otherwise, the sale time, place and terms were commercially reasonable (left to the court; P01, P03). -/
  otherwiseCommerciallyReasonable : Bool := false
  /-- Before the sale a person claiming a right in the goods paid the amount needed to satisfy the lien and reasonable expenses of compliance (P06). -/
  claimantPaidLienAndExpenses : Bool := false
  /-- Proceeds of the sale in cents (P10). -/
  saleProceedsCents : Nat := 0
  /-- Amount of the lien satisfied from the proceeds, in cents (P10). -/
  lienSatisfiedCents : Nat := 0
  deriving DecidableEq, Repr

/- "The carrier sells goods in a commercially reasonable manner if the carrier sells the goods in
   the usual manner in any recognized market therefor, sells at the price current in that market
   at the time of the sale, or otherwise sells in conformity with commercially reasonable
   practices among dealers in the type of goods sold. A sale of more goods than apparently
   necessary ... is not commercially reasonable, except in cases covered by the preceding
   sentence."
   Any one of the three safe-harbor facts is enough and overrides overselling. Otherwise: no
   overselling and the court-left "otherwise commercially reasonable" fact. A better price
   elsewhere does not by itself defeat reasonableness (P03), so price is not an input. -/
def commerciallyReasonable (c : Case) : Bool :=
  c.soldInUsualMannerInRecognizedMarket || c.soldAtCurrentMarketPrice || c.soldPerDealerPractices ||
    (!c.soldMoreGoodsThanNecessary && c.otherwiseCommerciallyReasonable)

/-- Whether the carrier may enforce the lien by this sale and the sale complies with the section: true if all known claimants were notified with the required content, no claimant has paid the lien and expenses before sale (P06-P07), and the sale is commercially reasonable (any of the three safe-harbor facts in P04, which overrides P05; otherwise no overselling and otherwiseCommerciallyReasonable). Does NOT cover the good-faith purchaser's title (P09) or damages (P13). -/
/- "(a) A carrier's lien ... may be enforced by public or private sale ... after notifying all
   persons known to claim an interest in the goods. The notification must include a statement of
   the amount due, the nature of the proposed sale, and the time and place of any public sale."
   "(b) Before any sale ..., any person claiming a right in the goods may pay the amount
   necessary to satisfy the lien ... In that event, the goods may not be sold" -/
def saleComplies (c : Case) : Bool :=
  c.notifiedAllKnownClaimants && c.notificationHadRequiredContent &&
    !c.claimantPaidLienAndExpenses && commerciallyReasonable c

/-- Cents of proceeds the carrier must hold for delivery on demand to persons to whom it would have had to deliver the goods: proceeds minus the lien satisfied, not below 0 (P10). -/
/- "(e) A carrier may satisfy its lien from the proceeds of any sale pursuant to this section but
   shall hold the balance, if any, for delivery on demand ..." -/
def balanceToHoldCents (c : Case) : Nat := c.saleProceedsCents - c.lienSatisfiedCents

def okSale : Case :=
  { notifiedAllKnownClaimants := true, notificationHadRequiredContent := true,
    soldInUsualMannerInRecognizedMarket := true }

#guard saleComplies okSale
#guard !saleComplies { okSale with notifiedAllKnownClaimants := false }
#guard !saleComplies { okSale with notificationHadRequiredContent := false }
#guard !saleComplies { okSale with claimantPaidLienAndExpenses := true }
#guard saleComplies { okSale with soldInUsualMannerInRecognizedMarket := false, soldAtCurrentMarketPrice := true }
#guard saleComplies { okSale with soldInUsualMannerInRecognizedMarket := false, soldPerDealerPractices := true }
#guard saleComplies { okSale with soldMoreGoodsThanNecessary := true }
#guard !saleComplies { okSale with soldInUsualMannerInRecognizedMarket := false }
#guard saleComplies { okSale with soldInUsualMannerInRecognizedMarket := false, otherwiseCommerciallyReasonable := true }
#guard !saleComplies { okSale with soldInUsualMannerInRecognizedMarket := false, otherwiseCommerciallyReasonable := true, soldMoreGoodsThanNecessary := true }
#guard balanceToHoldCents { saleProceedsCents := 1000, lienSatisfiedCents := 400 } == 600
#guard balanceToHoldCents { saleProceedsCents := 1000, lienSatisfiedCents := 1000 } == 0
#guard balanceToHoldCents { saleProceedsCents := 1000, lienSatisfiedCents := 1001 } == 0
#guard balanceToHoldCents { saleProceedsCents := 1000, lienSatisfiedCents := 999 } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- usual market sale (P01 P02 P04): notified, safe harbor
#guard (saleComplies {notifiedAllKnownClaimants := true, notificationHadRequiredContent := true, soldInUsualMannerInRecognizedMarket := true} == true)

-- current price sale (P04): safe harbor
#guard (saleComplies {notifiedAllKnownClaimants := true, notificationHadRequiredContent := true, soldAtCurrentMarketPrice := true} == true)

-- dealer practice sale (P04): safe harbor
#guard (saleComplies {notifiedAllKnownClaimants := true, notificationHadRequiredContent := true, soldPerDealerPractices := true} == true)

-- safe harbor overrides oversale (P04 P05): except in cases covered by preceding sentence
#guard (saleComplies {notifiedAllKnownClaimants := true, notificationHadRequiredContent := true, soldInUsualMannerInRecognizedMarket := true, soldMoreGoodsThanNecessary := true} == true)

-- otherwise reasonable, no oversale (P01): commercially reasonable terms
#guard (saleComplies {notifiedAllKnownClaimants := true, notificationHadRequiredContent := true, otherwiseCommerciallyReasonable := true} == true)

-- otherwise reasonable but oversold (P05): oversale not commercially reasonable
#guard (saleComplies {notifiedAllKnownClaimants := true, notificationHadRequiredContent := true, otherwiseCommerciallyReasonable := true, soldMoreGoodsThanNecessary := true} == false)

-- not reasonable (P01): no commercial reasonableness
#guard (saleComplies {notifiedAllKnownClaimants := true, notificationHadRequiredContent := true} == false)

-- not all notified (P01): must notify all known claimants
#guard (saleComplies {notificationHadRequiredContent := true, soldInUsualMannerInRecognizedMarket := true} == false)

-- notice lacking content (P02): notice must include required statements
#guard (saleComplies {notifiedAllKnownClaimants := true, soldInUsualMannerInRecognizedMarket := true} == false)

-- claimant paid before sale (P06 P07): goods may not be sold
#guard (saleComplies {notifiedAllKnownClaimants := true, notificationHadRequiredContent := true, soldInUsualMannerInRecognizedMarket := true, claimantPaidLienAndExpenses := true} == false)

-- balance surplus (P10): 100000 - 60000
#guard (balanceToHoldCents {saleProceedsCents := 100000, lienSatisfiedCents := 60000} == 40000)

-- balance exact (P10): no balance
#guard (balanceToHoldCents {saleProceedsCents := 50000, lienSatisfiedCents := 50000} == 0)

-- balance one over (P10): one cent left
#guard (balanceToHoldCents {saleProceedsCents := 50001, lienSatisfiedCents := 50000} == 1)

-- balance short (P10): no balance, not below 0
#guard (balanceToHoldCents {saleProceedsCents := 49999, lienSatisfiedCents := 50000} == 0)

-- balance no lien (P10): all proceeds held
#guard (balanceToHoldCents {saleProceedsCents := 12345} == 12345)

end CaliforniaLaw.COM.S7308
