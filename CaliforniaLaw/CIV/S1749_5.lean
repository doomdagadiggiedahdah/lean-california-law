/-!
# Civil Code § 1749.5

Status: **passed with doubts**

## The law

Stats. 2025, Ch. 207, Sec. 3 (SB 22, 2025-26 session). In force from 2026-04-01.

**P01** (a) It is unlawful for any person or entity to sell a gift certificate to a purchaser that contains any of the following:

**P02** (1) An expiration date.
(2) A service fee, including, but not limited to, a service fee for dormancy, except as provided in subdivision (f).

**P03** (b) (1) A gift certificate sold after January 1, 1997, is redeemable in cash for its cash value or subject to replacement with a new gift certificate at no cost to the purchaser or holder.

**P04** (2) Notwithstanding paragraph (1), a gift certificate with a cash value of less
than fifteen dollars ($15) is redeemable in cash for its cash value.

**P05** (c) Paragraph (2) of subdivision (b) shall not apply to a gift certificate that is donated to a nonprofit or a charitable organization without any money or other thing of value being given in exchange if the gift certificate has a disclaimer in at least 10-point font that the card is not redeemable for cash under California state law.

**P06** (d) A gift certificate sold without an expiration date is valid until redeemed or replaced.

**P07** (e) This section does not apply to any of the following gift certificates issued on or after January 1, 1998, if the expiration date appears in capital letters in at least 10-point font on the front of the gift certificate:

**P08** (1) A gift certificate that is
distributed by the issuer to a consumer pursuant to an awards, loyalty, or promotional program without any money or other thing of value being given in exchange for the gift certificate by the consumer.

**P09** (2) A gift certificate that is donated or sold below face value at a volume discount to an employer or to a nonprofit or a charitable organization for fundraising purposes if the expiration date on that gift certificate is not more than 30 days after the date of sale.

**P10** (3) A gift certificate that is issued for perishable food products.

**P11** (f) Paragraph (2) of subdivision (a) does not apply to a dormancy fee on a gift card that meets all of the following criteria:

**P12** (1) The remaining value of the gift card is five dollars ($5) or less each time the fee is
assessed.

**P13** (2) The fee does not exceed one dollar ($1) per month.

**P14** (3) There has been no activity on the gift card for 24 consecutive months, including, but not limited to, purchases, the adding of value, or balance inquiries.

**P15** (4) The holder may reload or add value to the gift card.

**P16** (5) A statement is printed on the gift card in at least 10-point font stating the amount of the fee, how often the fee will occur, that the fee is triggered by inactivity of the gift card, and at what point the fee will be charged.

**P17** The statement may appear on the front or back of the gift card, but shall appear in a location where it is visible to any purchaser prior to the purchase thereof.

**P18** (g) An issuer of gift
certificates may accept funds from one or more contributors toward the purchase of a gift certificate intended to be a gift for a recipient if each contributor is provided with a full refund of the amount that the contributor paid toward the purchase of the gift certificate upon the occurrence of all of the following:

**P19** (1) The funds are contributed for the purpose of being redeemed by the recipient by purchasing a gift certificate.

**P20** (2) The time in which the recipient may redeem the funds by purchasing a gift certificate is clearly disclosed in writing to the contributors and the recipient.

**P21** (3) The recipient does not redeem the funds within the time described in paragraph (2).

**P22** (h) The prohibition described in paragraph (2) of subdivision (a), and the
exemption from that prohibition described in subdivision (f), shall apply only to gift certificates issued on or after January 1, 2004.

**P23** (i) For purposes of this section, “cash” includes, but is not limited to, currency or check.

**P24** If accepted by both parties, an electronic funds transfer or an application of the balance to a subscriber’s wireless telecommunications account is permissible.

**P25** (j) This section shall become operative on April 1, 2026.
-/

/-!
## Doubts

- The field name recipientRedeemedInTime and its doc ('The recipient did not redeem within that time') have opposite polarity. Careful readers will fill it oppositely, which flips the refund answer. For example: Contributors pool $100 toward a gift certificate. The redemption window was disclosed in writing, and the recipient never redeemed. One reader sets recipientRedeemedInTime = false, following the name; another sets it true, following the doc. One gets a refund of $100 and the other gets 0.
- Subdivision (c) disapplies only (b)(2), the under-$15 cash rule. (b)(1), cash or replacement, still applies. But the Redemption.notRequired doc lists 'charity disclaimer' as a notRequired case, and the redemptionRight doc ('unless donated-to-charity exception (c) applies; otherwise cash or replacement') can be read either way. For example: A $10 gift certificate sold after 1997 is donated to a charity for nothing in return and carries the 10-point no-cash disclaimer. The section still gives cash or replacement under (b)(1), but following the type doc the answer is notRequired.
-/

/-!
## Choices made where the text is open

- (e) says "This section does not apply" to the listed certificates. I read that as lifting both the (a) prohibition and the (b) cash-redemption rule, so mustRedeemInCash is 0 for (e)-exempt certificates. The header comment for mustRedeemInCash mentions only the charity exception; a person should confirm.
- (e) exempts a certificate only if the expiration date appears in capitals on the front. A certificate with a service fee but no expiration date therefore cannot use (e), because the caps condition is about the expiration date. Read that way.
- (e)(2) "not more than 30 days": read as 30 or fewer days from sale to expiration.
- (f)(3) "no activity for 24 consecutive months": read as at least 24.
- (h) limits only the service-fee prohibition and the (f) exemption to certificates issued on or after 2004-01-01. Expiration dates are prohibited regardless of issue date once sold on or after 2026-04-01.
- The header's mustRedeemInCash has no operative-date gate; I did not add one. Should the cash rule also be 0 for sales before April 1, 2026 (P25)? Header may be missing this.
- (b)(2) "less than fifteen dollars" is read as strictly under 1500 cents.
- (c) needs both the no-consideration donation and the 10-point disclaimer.
- Subdivision (g) (contributor refunds) and (i) (definition of cash) are not modelled.
- The header gives one saleDate and one issueDate; if a certificate is sold before it is issued the rule uses both as given.
- A dormancy-fee card that is a "gift card" versus a "gift certificate": whether (f) covers every certificate or only cards; assumed covered via feeIsDormancyFee.
- A certificate exempt under (e) that also carries a non-dormancy service fee: (e) says "this section does not apply", which on its face also removes the fee prohibition, but (e) is framed around the expiration date.
- Whether (b)(2) cash redemption applies to certificates sold before April 1, 2026 or before January 1, 1997.
- Whether the (e) exemptions also remove the (b)(2) cash-redemption duty.
-/

/-!
## Points a checker marked as unclear or missing

- mustRedeemInCash has no date field, so it ignores the April 1, 2026 operative date (P25). It also ignores the 'sold after January 1, 1997' qualifier in (b)(1), which (b)(2) may or may not inherit.
- Treating (e) exempt certificates as outside the cash-redemption rule follows 'This section does not apply'.
- Dormancy conditions are checked once, not 'each time the fee is assessed' (P12). The contributor refund rule in (g) and the definition of cash in (i) are not modelled.
-/

namespace CaliforniaLaw.CIV.S1749_5

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one gift certificate/card (CIV 1749.5). Money in cents. -/
structure Case where
  /-- P25: date of sale (section operative April 1, 2026). -/
  saleDate : Date := {}
  /-- P07, P22: date the certificate was issued. -/
  issueDate : Date := {}
  /-- P01-P02: the certificate has an expiration date. -/
  hasExpirationDate : Bool := false
  /-- P02: the certificate has a service fee (including dormancy fee). -/
  hasServiceFee : Bool := false
  /-- P04: cash value in cents. -/
  cashValueCents : Nat := 0
  /-- P07: expiration date appears in capital letters in at least 10-point font on the front. -/
  expirationInCapsOnFront : Bool := false
  /-- P08: distributed by issuer under an awards, loyalty or promotional program with nothing given in exchange. -/
  promotionalNoConsideration : Bool := false
  /-- P09: donated or sold below face value at a volume discount to an employer, nonprofit or charity for fundraising. -/
  fundraisingVolumeSale : Bool := false
  /-- P09: days from the date of sale to the expiration date. -/
  daysSaleToExpiration : Nat := 0
  /-- P10: issued for perishable food products. -/
  perishableFood : Bool := false
  /-- P05: donated to a nonprofit or charity with nothing given in exchange. -/
  donatedToCharityNoConsideration : Bool := false
  /-- P05: it has a disclaimer in at least 10-point font that it is not redeemable for cash under California law. -/
  noCashDisclaimer : Bool := false
  /-- P11: the fee is a dormancy fee on a gift card. -/
  feeIsDormancyFee : Bool := false
  /-- P12: remaining value is 500 cents or less each time the fee is assessed. -/
  remainingValueAtMost500 : Bool := false
  /-- P13: the fee does not exceed 100 cents per month. -/
  feeAtMost100PerMonth : Bool := false
  /-- P14: months of consecutive inactivity (including balance inquiries). -/
  inactiveMonths : Nat := 0
  /-- P15: the holder may reload or add value. -/
  reloadable : Bool := false
  /-- P16-P17: the fee statement (amount, frequency, trigger, when charged) is printed in at least 10-point font, visible before purchase. -/
  feeStatementPrinted : Bool := false
  deriving DecidableEq, Repr

/-- a is on or before b (helper). -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year ∨ (a.year = b.year ∧ (a.month < b.month ∨ (a.month = b.month ∧ a.day ≤ b.day))))

-- (e): "This section does not apply to any of the following gift certificates issued on or after
-- January 1, 1998, if the expiration date appears in capital letters in at least 10-point font on
-- the front of the gift certificate: (1) ... awards, loyalty, or promotional program without any
-- money ... in exchange ... (2) ... donated or sold below face value at a volume discount to an
-- employer or to a nonprofit or a charitable organization for fundraising purposes if the expiration
-- date ... is not more than 30 days after the date of sale. (3) ... issued for perishable food products."
-- Reading: the capital-letters/front condition and the 1998 date attach to all three items; the
-- 30-day limit attaches only to item (2). "This section does not apply" is read as lifting both
-- (a) and (b).
/-- Certificate is exempt from the whole section under (e) (helper). -/
def eExempt (c : Case) : Bool :=
  dateLe { year := 1998, month := 1, day := 1 } c.issueDate
  && c.expirationInCapsOnFront
  && (c.promotionalNoConsideration
      || (c.fundraisingVolumeSale && decide (c.daysSaleToExpiration ≤ 30))
      || c.perishableFood)

-- (f): "Paragraph (2) of subdivision (a) does not apply to a dormancy fee on a gift card that meets
-- all of the following criteria: (1) ... five dollars ($5) or less each time the fee is assessed.
-- (2) The fee does not exceed one dollar ($1) per month. (3) ... no activity ... for 24 consecutive
-- months ... (4) The holder may reload ... (5) A statement is printed on the gift card in at least
-- 10-point font ..."
-- "24 consecutive months" is read as at least 24.
/-- Dormancy fee meets all of the (f) criteria (helper). -/
def dormancyFeeExempt (c : Case) : Bool :=
  c.feeIsDormancyFee && c.remainingValueAtMost500 && c.feeAtMost100PerMonth
  && decide (c.inactiveMonths ≥ 24) && c.reloadable && c.feeStatementPrinted

/-- 1 if selling this certificate is unlawful under subdivision (a) (expiration date or service fee), after the exemptions of (e), (f) and (h), and 0 otherwise. Is 0 if sale is before April 1, 2026. Does not cover the contributor refund rule in (g). -/
-- (a): "It is unlawful for any person or entity to sell a gift certificate to a purchaser that
-- contains any of the following: (1) An expiration date. (2) A service fee, including, but not
-- limited to, a service fee for dormancy, except as provided in subdivision (f)."
-- (h): "The prohibition described in paragraph (2) of subdivision (a), and the exemption ... in
-- subdivision (f), shall apply only to gift certificates issued on or after January 1, 2004."
-- (j): "This section shall become operative on April 1, 2026."
-- Reading: the (f) "except" attaches only to the service-fee item (a)(2); the 2004 date limits
-- only the fee item, not the expiration-date item.
def saleUnlawful (c : Case) : Nat :=
  let operative := dateLe { year := 2026, month := 4, day := 1 } c.saleDate
  let feeBad := c.hasServiceFee
    && dateLe { year := 2004, month := 1, day := 1 } c.issueDate
    && !dormancyFeeExempt c
  if operative && !eExempt c && (c.hasExpirationDate || feeBad) then 1 else 0

/-- 1 if the holder can demand cash for the full cash value because the value is under 1500 cents and the charity-donation exception of (c) does not apply; 0 otherwise (cash or replacement certificate at no cost applies instead, per (b)(1)). -/
-- (b)(2): "Notwithstanding paragraph (1), a gift certificate with a cash value of less than fifteen
-- dollars ($15) is redeemable in cash for its cash value."
-- (c): "Paragraph (2) of subdivision (b) shall not apply to a gift certificate that is donated to a
-- nonprofit or a charitable organization without any money or other thing of value being given in
-- exchange if the gift certificate has a disclaimer in at least 10-point font ..."
-- Reading: exactly 1500 cents is not "less than"; both donation and disclaimer are needed for (c);
-- certificates exempt under (e) are outside the section entirely (flagged in the open points above).
def mustRedeemInCash (c : Case) : Nat :=
  let charityException := c.donatedToCharityNoConsideration && c.noCashDisclaimer
  if decide (c.cashValueCents < 1500) && !charityException && !eExempt c then 1 else 0

#guard saleUnlawful {} = 0
#guard saleUnlawful { saleDate := { year := 2026, month := 4, day := 1 },hasExpirationDate := true } = 1
-- day before operative date
#guard saleUnlawful { saleDate := { year := 2026, month := 3, day := 31 },hasExpirationDate := true } = 0
#guard saleUnlawful { saleDate := { year := 2026, month := 5, day := 1 } } = 0
-- fee: issued 2004-01-01 prohibited, 2003-12-31 not
#guard saleUnlawful { saleDate := { year := 2026, month := 5, day := 1 },issueDate := { year := 2004, month := 1, day := 1 }, hasServiceFee := true } = 1
#guard saleUnlawful { saleDate := { year := 2026, month := 5, day := 1 },issueDate := { year := 2003, month := 12, day := 31 }, hasServiceFee := true } = 0
-- expiration date on a pre-2004 certificate is still unlawful
#guard saleUnlawful { saleDate := { year := 2026, month := 5, day := 1 },issueDate := { year := 2003, month := 12, day := 31 }, hasExpirationDate := true } = 1
-- dormancy fee exemption: 24 months exact ok, 23 not
#guard saleUnlawful { saleDate := { year := 2026, month := 5, day := 1 },issueDate := { year := 2020, month := 1, day := 1 }, hasServiceFee := true,feeIsDormancyFee := true, remainingValueAtMost500 := true, feeAtMost100PerMonth := true,inactiveMonths := 24, reloadable := true, feeStatementPrinted := true } = 0
#guard saleUnlawful { saleDate := { year := 2026, month := 5, day := 1 },issueDate := { year := 2020, month := 1, day := 1 }, hasServiceFee := true,feeIsDormancyFee := true, remainingValueAtMost500 := true, feeAtMost100PerMonth := true,inactiveMonths := 23, reloadable := true, feeStatementPrinted := true } = 1
-- (e) exemptions
#guard saleUnlawful { saleDate := { year := 2026, month := 5, day := 1 },issueDate := { year := 2020, month := 1, day := 1 }, hasExpirationDate := true,expirationInCapsOnFront := true, promotionalNoConsideration := true } = 0
#guard saleUnlawful { saleDate := { year := 2026, month := 5, day := 1 },issueDate := { year := 2020, month := 1, day := 1 }, hasExpirationDate := true,promotionalNoConsideration := true } = 1
#guard saleUnlawful { saleDate := { year := 2026, month := 5, day := 1 },issueDate := { year := 2020, month := 1, day := 1 }, hasExpirationDate := true,expirationInCapsOnFront := true, fundraisingVolumeSale := true, daysSaleToExpiration := 30 } = 0
#guard saleUnlawful { saleDate := { year := 2026, month := 5, day := 1 },issueDate := { year := 2020, month := 1, day := 1 }, hasExpirationDate := true,expirationInCapsOnFront := true, fundraisingVolumeSale := true, daysSaleToExpiration := 31 } = 1
#guard saleUnlawful { saleDate := { year := 2026, month := 5, day := 1 },issueDate := { year := 1997, month := 12, day := 31 }, hasExpirationDate := true,expirationInCapsOnFront := true, perishableFood := true } = 1
-- cash redemption: 1499 yes, 1500 no, charity exception
#guard mustRedeemInCash { cashValueCents := 1499 } = 1
#guard mustRedeemInCash { cashValueCents := 1500 } = 0
#guard mustRedeemInCash { cashValueCents := 1000, donatedToCharityNoConsideration := true,noCashDisclaimer := true } = 0
#guard mustRedeemInCash { cashValueCents := 1000, donatedToCharityNoConsideration := true } = 1
#guard mustRedeemInCash { cashValueCents := 1000, noCashDisclaimer := true } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- expiration date, sold June 2026 (P01 P02 P25): expiration date prohibited
#guard (saleUnlawful { saleDate := ⟨2026, 6, 1⟩, issueDate := ⟨2026, 6, 1⟩, hasExpirationDate := true } == 1)

-- expiration date, sold day before operative (P25): operative April 1, 2026
#guard (saleUnlawful { saleDate := ⟨2026, 3, 31⟩, issueDate := ⟨2026, 3, 31⟩, hasExpirationDate := true } == 0)

-- expiration date, sold on operative date (P01 P25): operative on April 1, 2026
#guard (saleUnlawful { saleDate := ⟨2026, 4, 1⟩, issueDate := ⟨2026, 4, 1⟩, hasExpirationDate := true } == 1)

-- no expiration, no fee (P01): nothing prohibited
#guard (saleUnlawful { saleDate := ⟨2026, 6, 1⟩, issueDate := ⟨2026, 6, 1⟩ } == 0)

-- non-dormancy service fee (P02): service fee prohibited
#guard (saleUnlawful { saleDate := ⟨2026, 6, 1⟩, issueDate := ⟨2026, 6, 1⟩, hasServiceFee := true } == 1)

-- dormancy fee meeting all (f) criteria (P11 P12 P13 P14 P15 P16): (f) exemption, 24 months inactivity
#guard (saleUnlawful { saleDate := ⟨2026, 6, 1⟩, issueDate := ⟨2026, 6, 1⟩, hasServiceFee := true, feeIsDormancyFee := true, remainingValueAtMost500 := true, feeAtMost100PerMonth := true, inactiveMonths := 24, reloadable := true, feeStatementPrinted := true } == 0)

-- dormancy fee after 23 months (P14): needs 24 consecutive months
#guard (saleUnlawful { saleDate := ⟨2026, 6, 1⟩, issueDate := ⟨2026, 6, 1⟩, hasServiceFee := true, feeIsDormancyFee := true, remainingValueAtMost500 := true, feeAtMost100PerMonth := true, inactiveMonths := 23, reloadable := true, feeStatementPrinted := true } == 1)

-- dormancy fee after 25 months (P14): more than 24 months
#guard (saleUnlawful { saleDate := ⟨2026, 6, 1⟩, issueDate := ⟨2026, 6, 1⟩, hasServiceFee := true, feeIsDormancyFee := true, remainingValueAtMost500 := true, feeAtMost100PerMonth := true, inactiveMonths := 25, reloadable := true, feeStatementPrinted := true } == 0)

-- dormancy fee, not reloadable (P15): all criteria required
#guard (saleUnlawful { saleDate := ⟨2026, 6, 1⟩, issueDate := ⟨2026, 6, 1⟩, hasServiceFee := true, feeIsDormancyFee := true, remainingValueAtMost500 := true, feeAtMost100PerMonth := true, inactiveMonths := 30, reloadable := false, feeStatementPrinted := true } == 1)

-- dormancy fee, balance over $5 (P12): value must be $5 or less
#guard (saleUnlawful { saleDate := ⟨2026, 6, 1⟩, issueDate := ⟨2026, 6, 1⟩, hasServiceFee := true, feeIsDormancyFee := true, remainingValueAtMost500 := false, feeAtMost100PerMonth := true, inactiveMonths := 30, reloadable := true, feeStatementPrinted := true } == 1)

-- dormancy fee, no printed statement (P16): statement required
#guard (saleUnlawful { saleDate := ⟨2026, 6, 1⟩, issueDate := ⟨2026, 6, 1⟩, hasServiceFee := true, feeIsDormancyFee := true, remainingValueAtMost500 := true, feeAtMost100PerMonth := true, inactiveMonths := 30, reloadable := true, feeStatementPrinted := false } == 1)

-- service fee, issued 2003 (P22): fee prohibition only for certificates issued on or after Jan 1, 2004
#guard (saleUnlawful { saleDate := ⟨2026, 6, 1⟩, issueDate := ⟨2003, 12, 31⟩, hasServiceFee := true } == 0)

-- service fee, issued Jan 1 2004 (P22): issued on Jan 1, 2004
#guard (saleUnlawful { saleDate := ⟨2026, 6, 1⟩, issueDate := ⟨2004, 1, 1⟩, hasServiceFee := true } == 1)

-- promotional certificate, caps expiration (P07 P08): (e)(1) exemption
#guard (saleUnlawful { saleDate := ⟨2026, 6, 1⟩, issueDate := ⟨2026, 6, 1⟩, hasExpirationDate := true, expirationInCapsOnFront := true, promotionalNoConsideration := true } == 0)

-- promotional certificate, no caps (P07 P08): (e) needs capitals on front
#guard (saleUnlawful { saleDate := ⟨2026, 6, 1⟩, issueDate := ⟨2026, 6, 1⟩, hasExpirationDate := true, expirationInCapsOnFront := false, promotionalNoConsideration := true } == 1)

-- fundraising sale, expires in 30 days (P07 P09): not more than 30 days
#guard (saleUnlawful { saleDate := ⟨2026, 6, 1⟩, issueDate := ⟨2026, 6, 1⟩, hasExpirationDate := true, expirationInCapsOnFront := true, fundraisingVolumeSale := true, daysSaleToExpiration := 30 } == 0)

-- fundraising sale, expires in 31 days (P07 P09): more than 30 days
#guard (saleUnlawful { saleDate := ⟨2026, 6, 1⟩, issueDate := ⟨2026, 6, 1⟩, hasExpirationDate := true, expirationInCapsOnFront := true, fundraisingVolumeSale := true, daysSaleToExpiration := 31 } == 1)

-- perishable food, caps (P07 P10): (e)(3)
#guard (saleUnlawful { saleDate := ⟨2026, 6, 1⟩, issueDate := ⟨2026, 6, 1⟩, hasExpirationDate := true, expirationInCapsOnFront := true, perishableFood := true } == 0)

-- perishable food, issued 1997 (P07 P10): (e) only for issued on or after Jan 1, 1998
#guard (saleUnlawful { saleDate := ⟨2026, 6, 1⟩, issueDate := ⟨1997, 12, 31⟩, hasExpirationDate := true, expirationInCapsOnFront := true, perishableFood := true } == 1)

-- value $14.99 (P04): less than $15
#guard (mustRedeemInCash { saleDate := ⟨2026, 6, 1⟩, issueDate := ⟨2026, 6, 1⟩, cashValueCents := 1499 } == 1)

-- value $15.00 (P03 P04): not less than $15
#guard (mustRedeemInCash { saleDate := ⟨2026, 6, 1⟩, issueDate := ⟨2026, 6, 1⟩, cashValueCents := 1500 } == 0)

-- donated with disclaimer (P05): (c) exception
#guard (mustRedeemInCash { saleDate := ⟨2026, 6, 1⟩, issueDate := ⟨2026, 6, 1⟩, cashValueCents := 1000, donatedToCharityNoConsideration := true, noCashDisclaimer := true } == 0)

-- donated without disclaimer (P05): disclaimer required for (c)
#guard (mustRedeemInCash { saleDate := ⟨2026, 6, 1⟩, issueDate := ⟨2026, 6, 1⟩, cashValueCents := 1000, donatedToCharityNoConsideration := true, noCashDisclaimer := false } == 1)

-- disclaimer but not donated (P04 P05): (c) requires donation
#guard (mustRedeemInCash { saleDate := ⟨2026, 6, 1⟩, issueDate := ⟨2026, 6, 1⟩, cashValueCents := 1000, noCashDisclaimer := true } == 1)

end CaliforniaLaw.CIV.S1749_5
