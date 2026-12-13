/-!
# Civil Code § 1749.45

Status: **passed**

## The law

Stats. 2025, Ch. 207, Sec. 1 (SB 22, 2025-26 session). In force from 2026-01-01.

**P01** (a) As used in this title, “gift certificate” includes gift cards and electronic gift cards, but does not include any gift card usable with multiple sellers of goods or services, provided the expiration date, if any, is printed on the card.

**P02** This exemption does not apply to a gift card usable only with affiliated sellers of goods or services.

**P03** (b) Nothing in this title prohibits those fees or practices expressly permitted by Section 17538.9 of the Business and Professions Code with respect to a prepaid calling card, as defined in that section, that is issued solely to provide an access number and authorization code for prepaid calling services.
-/

/-!
## Choices made where the text is open

- "Provided the expiration date, if any, is printed on the card" is read as attaching to the multi-seller exclusion: a multi-seller card with no expiration date is excluded; one with an unprinted expiration date is not.
- A card that is both multi-seller and affiliated-only is treated as not excluded (P02 says the exemption does not apply to affiliated-only cards).
- The function ignores `isGiftCard`, as the header says it assumes the item is a gift card; other kinds of certificate are not covered.
- P03 (prepaid calling card fees and practices under B&P 17538.9) is not modelled; the header has no output for it.
- An item that is not a gift card or electronic gift card (`isGiftCard := false`): the header assumes a gift card and the function does not cover other gift certificates.
-/

/-!
## Points a checker marked as unclear or missing

- Inconsistent inputs (hasExpirationDate = false with expirationDatePrinted = true) are treated as having no expiration date, which is harmless.
- isGiftCard is never used; isGiftCertificate assumes the item is a gift card and returns 1 for anything not excluded. P03 (prepaid calling cards issued solely for access number and authorization code) is not modeled.
-/

namespace CaliforniaLaw.CIV.S1749_45

/-- Facts about one card or certificate. -/
structure Case where
  /-- It is a gift card or electronic gift card (P01). -/
  isGiftCard : Bool := false
  /-- The gift card is usable with multiple sellers of goods or services (P01). -/
  usableWithMultipleSellers : Bool := false
  /-- The card is usable only with affiliated sellers (P02). -/
  usableOnlyWithAffiliatedSellers : Bool := false
  /-- The card has an expiration date (P01). -/
  hasExpirationDate : Bool := false
  /-- The expiration date is printed on the card (P01). -/
  expirationDatePrinted : Bool := false
  deriving DecidableEq, Repr

/- (a) "'gift certificate' includes gift cards and electronic gift cards, but does not include
any gift card usable with multiple sellers of goods or services, provided the expiration date, if
any, is printed on the card. This exemption does not apply to a gift card usable only with
affiliated sellers of goods or services." -/
def excluded (c : Case) : Bool :=
  c.usableWithMultipleSellers && (!c.hasExpirationDate || c.expirationDatePrinted)
    && !c.usableOnlyWithAffiliatedSellers

/-- Answer 1 if the gift card is treated as a "gift certificate" for this title, 0 if it is
excluded (multi-seller card, with any expiration date printed on it, and not affiliated-only)
(P01, P02). Assumes the item is a gift card; does NOT cover prepaid calling cards (P03) or
other kinds of gift certificate. -/
def isGiftCertificate (c : Case) : Nat :=
  if excluded c then 0 else 1

#guard isGiftCertificate { isGiftCard := true } == 1
#guard isGiftCertificate { isGiftCard := true, usableWithMultipleSellers := true } == 0
#guard isGiftCertificate { isGiftCard := true, usableWithMultipleSellers := true, hasExpirationDate := true, expirationDatePrinted := true } == 0
#guard isGiftCertificate { isGiftCard := true, usableWithMultipleSellers := true, hasExpirationDate := true, expirationDatePrinted := false } == 1
#guard isGiftCertificate { isGiftCard := true, usableWithMultipleSellers := true, usableOnlyWithAffiliatedSellers := true } == 1
#guard isGiftCertificate { isGiftCard := true, hasExpirationDate := true, expirationDatePrinted := true } == 1
#guard isGiftCertificate { isGiftCard := true, usableOnlyWithAffiliatedSellers := true } == 1
#guard isGiftCertificate { isGiftCard := true, usableWithMultipleSellers := true, hasExpirationDate := false, expirationDatePrinted := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- single-seller card (P01): gift cards are included
#guard (isGiftCertificate {isGiftCard := true} == 1)

-- multi-seller, no expiration (P01): excluded; no expiration date to print
#guard (isGiftCertificate {isGiftCard := true, usableWithMultipleSellers := true} == 0)

-- multi-seller, expiration printed (P01): excluded
#guard (isGiftCertificate {isGiftCard := true, usableWithMultipleSellers := true, hasExpirationDate := true, expirationDatePrinted := true} == 0)

-- multi-seller, expiration not printed (P01): proviso not met, so not excluded
#guard (isGiftCertificate {isGiftCard := true, usableWithMultipleSellers := true, hasExpirationDate := true, expirationDatePrinted := false} == 1)

-- affiliated only, no expiration (P01 P02): exemption does not apply to affiliated sellers
#guard (isGiftCertificate {isGiftCard := true, usableWithMultipleSellers := true, usableOnlyWithAffiliatedSellers := true} == 1)

-- affiliated only, expiration printed (P01 P02): affiliated exception
#guard (isGiftCertificate {isGiftCard := true, usableWithMultipleSellers := true, usableOnlyWithAffiliatedSellers := true, hasExpirationDate := true, expirationDatePrinted := true} == 1)

-- affiliated only, expiration not printed (P01 P02): no exemption on either ground
#guard (isGiftCertificate {isGiftCard := true, usableWithMultipleSellers := true, usableOnlyWithAffiliatedSellers := true, hasExpirationDate := true} == 1)

-- single seller, expiration not printed (P01): not multi-seller
#guard (isGiftCertificate {isGiftCard := true, hasExpirationDate := true} == 1)

-- single seller, expiration printed (P01): not multi-seller
#guard (isGiftCertificate {isGiftCard := true, hasExpirationDate := true, expirationDatePrinted := true} == 1)

-- affiliated flag, not multi-seller (P01 P02): included either way
#guard (isGiftCertificate {isGiftCard := true, usableOnlyWithAffiliatedSellers := true} == 1)

-- multi-seller, printed flag without expiration (P01): no expiration or printed: excluded under any reading
#guard (isGiftCertificate {isGiftCard := true, usableWithMultipleSellers := true, expirationDatePrinted := true} == 0)

-- multi-seller explicit no expiration, not printed (P01): 'if any' — none to print
#guard (isGiftCertificate {isGiftCard := true, usableWithMultipleSellers := true, hasExpirationDate := false, expirationDatePrinted := false, usableOnlyWithAffiliatedSellers := false} == 0)

end CaliforniaLaw.CIV.S1749_45
