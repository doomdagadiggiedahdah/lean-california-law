/-!
# Commercial Code § 2402

Status: **passed**

## The law

Stats. 1988, Ch. 1368, Sec. 9. In force from 1990-01-01.

**P01** (1) Except as provided in subdivisions (2) and (3), rights of unsecured creditors of the seller with respect to goods which have been identified to a contract for sale are subject to the buyer’s rights to recover the goods under this division (Sections 2502 and 2716).

**P02** (2) A creditor of the seller may treat a sale or an identification of goods to a contract for sale as void if as against him or her a retention of possession by the seller is fraudulent or void under any rule of law of the state where the goods are situated, except that retention of possession in good faith and current course of trade by a merchant-seller for a commercially reasonable time after a sale or identification is not fraudulent or void.

**P03** (3) Nothing in this division shall be deemed to impair the rights of creditors of the seller:

**P04** (a) Under the provisions of the division on secured transactions (Division 9);
or

**P05** (b) Where identification to the contract or delivery is made not in current course of trade but in satisfaction of or as security for a pre-existing claim for money, security or the like and is made under circumstances which under any rule of law of the state where the goods are situated would apart from this division constitute the transaction a fraudulent transfer or voidable preference.
-/

/-!
## Choices made where the text is open

- Subdivision (2) is applied to any creditor of the seller, not only unsecured ones, and does not require goodsIdentified. The text says "a creditor", so I used that reading.
- Subdivision (3)(a) and (3)(b) are treated as two separate alternatives joined by "or". Either one stops the buyer's rights from prevailing.
- In (3)(b), the preexisting-claim fact and the fraudulent-transfer-or-voidable-preference fact must both be true. Whether a transfer is a fraudulent transfer or voidable preference is a question of other law and is a given fact here.
- The merchant good-faith exception in (2) needs all four facts: merchant, good faith, current course of trade, and a commercially reasonable time. Whether a time is "commercially reasonable" is for a court.
- Part (3)(a) protects Division 9 rights of a creditor, but subdivision (1) covers only unsecured creditors. I made Division 9 rights defeat the buyer's priority whenever they are present, even if the creditor is marked unsecured.
- Whether the creditor's rights are "subject to" the buyer's rights when the buyer has no right to recover under Sections 2502 or 2716 (vacuously subject, or not).
- Whether subdivision (2) lets a secured creditor (creditorUnsecured false) or a creditor of goods not identified treat the sale as void; (2) says "a creditor of the seller" without limiting it.
-/

/-!
## Points a checker marked as unclear or missing

- the code lets creditorRightsUnderDivision9 defeat buyer priority even when the creditor is flagged unsecured. That is a fair reading of P03/P04 ('nothing ... impair the rights of creditors ... under Division 9').
-/

namespace CaliforniaLaw.COM.S2402

/-- Facts about goods identified to a contract for sale and a creditor of the seller (P01-P05). -/
structure Case where
  /-- The goods have been identified to a contract for sale. (P01) -/
  goodsIdentified : Bool := false
  /-- The buyer has a right to recover the goods under Sections 2502 or 2716. (P01) -/
  buyerHasRecoveryRight : Bool := false
  /-- The creditor is an unsecured creditor of the seller. (P01) -/
  creditorUnsecured : Bool := false
  /-- The seller retained possession of the goods after the sale or identification. (P02) -/
  sellerRetainedPossession : Bool := false
  /-- As against the creditor, the retention is fraudulent or void under any rule of law of the state where the goods are situated. (P02) -/
  retentionFraudulentOrVoidUnderStateLaw : Bool := false
  /-- The seller is a merchant. (P02) -/
  sellerIsMerchant : Bool := false
  /-- Possession was retained in good faith. (P02) -/
  retentionInGoodFaith : Bool := false
  /-- Possession was retained in the current course of trade. (P02) -/
  retentionInCurrentCourseOfTrade : Bool := false
  /-- Possession was retained only for a commercially reasonable time after the sale or identification. (P02) -/
  retentionForCommerciallyReasonableTime : Bool := false
  /-- The creditor's rights arise under the secured transactions division (Division 9). (P04) -/
  creditorRightsUnderDivision9 : Bool := false
  /-- Identification or delivery was made not in current course of trade but in satisfaction of or as security for a pre-existing claim for money, security or the like. (P05) -/
  identificationForPreexistingClaim : Bool := false
  /-- Under a rule of law of the state where the goods are situated, apart from this division, that transaction would be a fraudulent transfer or voidable preference. (P05) -/
  wouldBeFraudulentTransferOrVoidablePreference : Bool := false
  deriving DecidableEq, Repr

/-- True if the creditor of the seller may treat the sale or identification as void under subdivision (2) (retention of possession fraudulent or void, and not saved by the merchant good-faith exception). Does not decide the subdivision (3) preservation of creditor rights. -/
-- (2) "A creditor of the seller may treat a sale or an identification of goods to a contract for sale as void if as against him or her a retention of possession by the seller is fraudulent or void under any rule of law of the state where the goods are situated, except that retention of possession in good faith and current course of trade by a merchant-seller for a commercially reasonable time after a sale or identification is not fraudulent or void."
-- The exception needs ALL of: merchant, good faith, current course of trade, commercially reasonable time.
def creditorMayTreatSaleAsVoid (c : Case) : Bool :=
  c.sellerRetainedPossession && c.retentionFraudulentOrVoidUnderStateLaw
    && !(c.sellerIsMerchant && c.retentionInGoodFaith
         && c.retentionInCurrentCourseOfTrade && c.retentionForCommerciallyReasonableTime)

/-- True if the unsecured creditor's rights in the identified goods are subject to the buyer's right to recover them under subdivision (1), i.e. none of the exceptions in (2) or (3) applies. -/
-- (1) "Except as provided in subdivisions (2) and (3), rights of unsecured creditors of the seller with respect to goods which have been identified to a contract for sale are subject to the buyer's rights to recover the goods"
-- (3) "Nothing in this division shall be deemed to impair the rights of creditors of the seller: (a) Under the provisions of the division on secured transactions (Division 9); or (b) Where identification to the contract or delivery is made not in current course of trade but in satisfaction of or as security for a pre-existing claim ... and is made under circumstances which ... would apart from this division constitute the transaction a fraudulent transfer or voidable preference."
-- (a) and (b) are read as independent alternatives; either one defeats the buyer's priority.
def buyerRightsPrevailOverUnsecuredCreditor (c : Case) : Bool :=
  c.goodsIdentified && c.buyerHasRecoveryRight && c.creditorUnsecured
    && !creditorMayTreatSaleAsVoid c
    && !c.creditorRightsUnderDivision9
    && !(c.identificationForPreexistingClaim && c.wouldBeFraudulentTransferOrVoidablePreference)

#guard buyerRightsPrevailOverUnsecuredCreditor { goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true }
#guard !buyerRightsPrevailOverUnsecuredCreditor { goodsIdentified := true, buyerHasRecoveryRight := true }
#guard !buyerRightsPrevailOverUnsecuredCreditor { goodsIdentified := true, creditorUnsecured := true }
#guard !buyerRightsPrevailOverUnsecuredCreditor { buyerHasRecoveryRight := true, creditorUnsecured := true }
#guard !buyerRightsPrevailOverUnsecuredCreditor { goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true, creditorRightsUnderDivision9 := true }
#guard !buyerRightsPrevailOverUnsecuredCreditor { goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true, identificationForPreexistingClaim := true, wouldBeFraudulentTransferOrVoidablePreference := true }
#guard buyerRightsPrevailOverUnsecuredCreditor { goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true, identificationForPreexistingClaim := true }
#guard creditorMayTreatSaleAsVoid { sellerRetainedPossession := true, retentionFraudulentOrVoidUnderStateLaw := true }
#guard !creditorMayTreatSaleAsVoid { retentionFraudulentOrVoidUnderStateLaw := true }
#guard !creditorMayTreatSaleAsVoid { sellerRetainedPossession := true }
#guard !creditorMayTreatSaleAsVoid { sellerRetainedPossession := true, retentionFraudulentOrVoidUnderStateLaw := true, sellerIsMerchant := true, retentionInGoodFaith := true, retentionInCurrentCourseOfTrade := true, retentionForCommerciallyReasonableTime := true }
#guard creditorMayTreatSaleAsVoid { sellerRetainedPossession := true, retentionFraudulentOrVoidUnderStateLaw := true, sellerIsMerchant := true, retentionInGoodFaith := true, retentionInCurrentCourseOfTrade := true }
#guard !buyerRightsPrevailOverUnsecuredCreditor { goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true, sellerRetainedPossession := true, retentionFraudulentOrVoidUnderStateLaw := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain identified goods, no exception (P01): general rule of (1)
#guard (buyerRightsPrevailOverUnsecuredCreditor {goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true} == true && creditorMayTreatSaleAsVoid {goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true} == false)

-- fraudulent retention, non-merchant (P02): retention fraudulent under state law
#guard (creditorMayTreatSaleAsVoid {goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true, sellerRetainedPossession := true, retentionFraudulentOrVoidUnderStateLaw := true} == true)

-- fraudulent retention defeats buyer priority (P01 P02): exception (2) applies
#guard (buyerRightsPrevailOverUnsecuredCreditor {goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true, sellerRetainedPossession := true, retentionFraudulentOrVoidUnderStateLaw := true} == false)

-- merchant safe harbor fully met (P02): merchant good-faith retention is not fraudulent
#guard (creditorMayTreatSaleAsVoid {goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true, sellerRetainedPossession := true, retentionFraudulentOrVoidUnderStateLaw := true, sellerIsMerchant := true, retentionInGoodFaith := true, retentionInCurrentCourseOfTrade := true, retentionForCommerciallyReasonableTime := true} == false)

-- merchant safe harbor: buyer prevails (P01 P02): no exception applies
#guard (buyerRightsPrevailOverUnsecuredCreditor {goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true, sellerRetainedPossession := true, retentionFraudulentOrVoidUnderStateLaw := true, sellerIsMerchant := true, retentionInGoodFaith := true, retentionInCurrentCourseOfTrade := true, retentionForCommerciallyReasonableTime := true} == true)

-- merchant but bad faith (P02): safe harbor needs good faith
#guard (creditorMayTreatSaleAsVoid {goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true, sellerRetainedPossession := true, retentionFraudulentOrVoidUnderStateLaw := true, sellerIsMerchant := true, retentionInGoodFaith := false, retentionInCurrentCourseOfTrade := true, retentionForCommerciallyReasonableTime := true} == true)

-- merchant beyond reasonable time (P02): safe harbor needs commercially reasonable time
#guard (creditorMayTreatSaleAsVoid {goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true, sellerRetainedPossession := true, retentionFraudulentOrVoidUnderStateLaw := true, sellerIsMerchant := true, retentionInGoodFaith := true, retentionInCurrentCourseOfTrade := true, retentionForCommerciallyReasonableTime := false} == true)

-- non-merchant with good faith, course of trade, reasonable time (P02): safe harbor only for merchant-seller
#guard (creditorMayTreatSaleAsVoid {goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true, sellerRetainedPossession := true, retentionFraudulentOrVoidUnderStateLaw := true, sellerIsMerchant := false, retentionInGoodFaith := true, retentionInCurrentCourseOfTrade := true, retentionForCommerciallyReasonableTime := true} == true)

-- merchant not in current course of trade (P02): safe harbor needs current course of trade
#guard (creditorMayTreatSaleAsVoid {goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true, sellerRetainedPossession := true, retentionFraudulentOrVoidUnderStateLaw := true, sellerIsMerchant := true, retentionInGoodFaith := true, retentionInCurrentCourseOfTrade := false, retentionForCommerciallyReasonableTime := true} == true)

-- retention not fraudulent under state law (P02): (2) needs retention fraudulent or void
#guard (creditorMayTreatSaleAsVoid {goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true, sellerRetainedPossession := true, retentionFraudulentOrVoidUnderStateLaw := false} == false)

-- no retention at all (P02): (2) is triggered by a retention of possession by the seller
#guard (creditorMayTreatSaleAsVoid {goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true, sellerRetainedPossession := false, retentionFraudulentOrVoidUnderStateLaw := true} == false)

-- Division 9 rights preserved (P01 P04): (3)(a) exception
#guard (buyerRightsPrevailOverUnsecuredCreditor {goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true, creditorRightsUnderDivision9 := true} == false)

-- pre-existing claim and fraudulent transfer (P01 P05): (3)(b) exception, both parts met
#guard (buyerRightsPrevailOverUnsecuredCreditor {goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true, identificationForPreexistingClaim := true, wouldBeFraudulentTransferOrVoidablePreference := true} == false)

-- pre-existing claim alone (P01 P05): (3)(b) also needs fraudulent transfer or voidable preference
#guard (buyerRightsPrevailOverUnsecuredCreditor {goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true, identificationForPreexistingClaim := true} == true)

-- fraudulent-transfer flag without pre-existing claim (P01 P05): (3)(b) needs the identification for a pre-existing claim
#guard (buyerRightsPrevailOverUnsecuredCreditor {goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true, wouldBeFraudulentTransferOrVoidablePreference := true} == true)

-- goods not identified (P01): (1) only concerns goods identified to the contract
#guard (buyerRightsPrevailOverUnsecuredCreditor {goodsIdentified := false, buyerHasRecoveryRight := true, creditorUnsecured := true} == false)

-- creditor not unsecured (P01): (1) only concerns unsecured creditors
#guard (buyerRightsPrevailOverUnsecuredCreditor {goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := false} == false)

-- safe harbor met but pre-existing fraudulent transfer (P02 P05): (3)(b) still preserves creditor rights
#guard (buyerRightsPrevailOverUnsecuredCreditor {goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true, sellerRetainedPossession := true, retentionFraudulentOrVoidUnderStateLaw := true, sellerIsMerchant := true, retentionInGoodFaith := true, retentionInCurrentCourseOfTrade := true, retentionForCommerciallyReasonableTime := true, identificationForPreexistingClaim := true, wouldBeFraudulentTransferOrVoidablePreference := true} == false)

-- Division 9 does not change subdivision (2) (P02 P04): (2) is met independently
#guard (creditorMayTreatSaleAsVoid {goodsIdentified := true, buyerHasRecoveryRight := true, creditorUnsecured := true, sellerRetainedPossession := true, retentionFraudulentOrVoidUnderStateLaw := true, creditorRightsUnderDivision9 := true} == true)

end CaliforniaLaw.COM.S2402
