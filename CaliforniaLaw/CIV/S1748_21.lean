/-!
# Civil Code § 1748.21

Status: **passed**

## The law

Stats. 1986, Ch. 1397, Sec. 3. In force from between 1986-01-01 and 1988-01-01 (exact day not in files).

**P01** For the purposes of this title:

**P02** (a) “Charge card” means any card, plate, or other credit device pursuant to which the charge card issuer extends credit to the charge cardholder, primarily for personal, family, or household purposes where (1) the credit extended does not subject the charge cardholder to a finance charge and (2) the charge cardholder cannot automatically access credit that is repayable in installments.

**P03** (b) “Charge cardholder” means the person to whom a charge card is issued.

**P04** (c) “Charge card issuer” means any person that issues a charge card or that person’s agent with respect to the card.
-/

/-!
## Choices made where the text is open

- "Primarily for personal, family, or household purposes" is left to a court; the rule takes the supplied fact as given.
- Charge cardholder (P03) and charge card issuer (P04) definitions are not modelled, as the header says.
-/

/-!
## Points a checker marked as unclear or missing

- P03 (charge cardholder) and P04 (charge card issuer, including the issuer's agent with respect to the card) are not modeled. The facts cannot express who is a cardholder or issuer, or an agent's status.
-/

namespace CaliforniaLaw.CIV.S1748_21

/-- One credit device and how it works (Civ. Code 1748.21). -/
structure Case where
  /-- The device is a card, plate, or other credit device under which the issuer extends credit to the holder (P02). -/
  isCreditDevice : Bool := true
  /-- The credit is extended primarily for personal, family, or household purposes (P02). -/
  primarilyPersonalFamilyHousehold : Bool := true
  /-- The credit extended subjects the holder to a finance charge (P02(1)). -/
  subjectsHolderToFinanceCharge : Bool := false
  /-- The holder can automatically access credit that is repayable in installments (P02(2)). -/
  holderCanAutoAccessInstallmentCredit : Bool := false
  deriving DecidableEq, Repr

/-- True if the device is a "charge card": credit device, credit primarily personal/family/household, no finance charge, and no automatic access to installment-repayable credit (P02). The holder and issuer definitions (P03, P04) are not covered. -/
/- "'Charge card' means any card, plate, or other credit device pursuant to which the charge card issuer
   extends credit to the charge cardholder, primarily for personal, family, or household purposes where
   (1) the credit extended does not subject the charge cardholder to a finance charge and (2) the charge
   cardholder cannot automatically access credit that is repayable in installments."
   Both (1) and (2) are required ("and"). -/
def isChargeCard (c : Case) : Bool :=
  c.isCreditDevice && c.primarilyPersonalFamilyHousehold
    && !c.subjectsHolderToFinanceCharge && !c.holderCanAutoAccessInstallmentCredit

#guard isChargeCard {} == true
#guard isChargeCard { isCreditDevice := false } == false
#guard isChargeCard { primarilyPersonalFamilyHousehold := false } == false
#guard isChargeCard { subjectsHolderToFinanceCharge := true } == false
#guard isChargeCard { holderCanAutoAccessInstallmentCredit := true } == false
#guard isChargeCard { subjectsHolderToFinanceCharge := true, holderCanAutoAccessInstallmentCredit := true } == false
#guard isChargeCard { isCreditDevice := false, primarilyPersonalFamilyHousehold := false } == false
#guard isChargeCard { isCreditDevice := true, primarilyPersonalFamilyHousehold := true, subjectsHolderToFinanceCharge := false, holderCanAutoAccessInstallmentCredit := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain charge card (P02): credit device, personal, no finance charge, no installment access
#guard (isChargeCard {} == true)

-- finance charge (P02): condition (1) fails
#guard (isChargeCard { subjectsHolderToFinanceCharge := true } == false)

-- installment access (P02): condition (2) fails
#guard (isChargeCard { holderCanAutoAccessInstallmentCredit := true } == false)

-- both fail (P02): both conditions fail
#guard (isChargeCard { subjectsHolderToFinanceCharge := true, holderCanAutoAccessInstallmentCredit := true } == false)

-- business purpose (P02): not primarily personal
#guard (isChargeCard { primarilyPersonalFamilyHousehold := false } == false)

-- not credit device (P02): must be a credit device
#guard (isChargeCard { isCreditDevice := false } == false)

-- business with finance charge (P02): fails two conditions
#guard (isChargeCard { primarilyPersonalFamilyHousehold := false, subjectsHolderToFinanceCharge := true } == false)

-- not device, otherwise fine (P02): no credit device
#guard (isChargeCard { isCreditDevice := false, primarilyPersonalFamilyHousehold := true, subjectsHolderToFinanceCharge := false, holderCanAutoAccessInstallmentCredit := false } == false)

-- explicit all good (P02): all elements
#guard (isChargeCard { isCreditDevice := true, primarilyPersonalFamilyHousehold := true, subjectsHolderToFinanceCharge := false, holderCanAutoAccessInstallmentCredit := false } == true)

-- business with installment (P02): fails
#guard (isChargeCard { primarilyPersonalFamilyHousehold := false, holderCanAutoAccessInstallmentCredit := true } == false)

-- not device with finance charge (P02): fails
#guard (isChargeCard { isCreditDevice := false, subjectsHolderToFinanceCharge := true } == false)

-- all fail (P02): nothing met
#guard (isChargeCard { isCreditDevice := false, primarilyPersonalFamilyHousehold := false, subjectsHolderToFinanceCharge := true, holderCanAutoAccessInstallmentCredit := true } == false)

end CaliforniaLaw.CIV.S1748_21
