/-!
# Civil Code § 1748.30

Status: **passed**

## The law

Stats. 1999, Ch. 244, Sec. 1 (SB 313, 1999-00 session). In force from 2000-01-01.

**P01** For purposes of this title, the following definitions shall apply:

**P02** (a) “Accepted debit card” means any debit card which the debit cardholder has requested and received or has signed, or has used, or has authorized another person to use, for the purpose of obtaining money, property, labor, or services.

**P03** Any debit card issued in renewal of, or in substitution for, an accepted debit card becomes an accepted debit card when received by the debit cardholder, whether the debit card is issued by the same
or by a successor card issuer.

**P04** (b) “Account” means a demand deposit (checking), savings, or other consumer asset account, other than an occasional or incidental credit balance in a credit plan, established primarily for personal, family, or household purposes.

**P05** (c) “Adequate notice” has the same meaning as found in subdivision (k) of Section 1747.02.

**P06** (d) “Debit card” means an accepted debit card or other means of access to a debit cardholder’s account that may be used to initiate electronic funds transfers and may be used without unique identifying information such as a personal identification number to initiate access to the debit cardholder’s account.

**P07** (e) “Debit card issuer” means any person who issues a debit card or the agent of that person for that
purpose.

**P08** (f) “Debit cardholder” means a natural person to whom a debit card is issued.

**P09** (g) “Unauthorized use” means the use of a debit card by a person, other than the debit cardholder, to initiate an electronic fund transfer from the debit cardholder’s account without actual authority to initiate the transfer and from which the debit cardholder receives no benefit.

**P10** The term does not include an electronic fund transfer initiated in any of the following manners:

**P11** (1) By a person who was furnished the debit card to the debit cardholder’s account by the debit cardholder, unless the debit cardholder has notified the debit card issuer that transfers by that person are no longer authorized.

**P12** (2) With fraudulent intent by the debit cardholder or any person
acting in concert with the debit cardholder.

**P13** (3) By the debit card issuer or its employee.
-/

/-!
## Choices made where the text is open

- P11 says the card was "furnished ... to the debit cardholder's account by the debit cardholder"; this looks garbled. Read as: the cardholder furnished the card to the user.
- P09 "without actual authority ... and from which the debit cardholder receives no benefit": read as both required.
- P11 exclusion: if the cardholder furnished the card and then notified the issuer, the later use is treated as not excluded (so it can be unauthorized). The header has no field for whether the notice came before the use.
- P05 and P02/P03 (adequate notice, accepted debit card) are not modelled beyond the isDebitCard fact.
-/

/-!
## Points a checker marked as unclear or missing

- P05 'adequate notice', P07 issuer and P08 natural-person cardholder definitions are not modelled; they do not affect the computed answer given the input facts.
-/

namespace CaliforniaLaw.CIV.S1748_30

/-- Facts about one use of a card to initiate an electronic fund transfer (CIV 1748.30). -/
structure Case where
  /-- True if the card is a debit card: an accepted debit card or other means of access to the cardholder's account, usable to initiate electronic fund transfers and usable without unique identifying information such as a PIN (P06). -/
  isDebitCard : Bool := true
  /-- True if the account is a consumer demand deposit, savings or other consumer asset account (not an occasional credit balance in a credit plan) established primarily for personal, family or household purposes (P04). -/
  accountIsConsumerAccount : Bool := true
  /-- True if the user is a person other than the debit cardholder (P09). -/
  userIsNotCardholder : Bool := true
  /-- True if the user had actual authority to initiate the transfer (P09). -/
  userHadActualAuthority : Bool := false
  /-- True if the cardholder received a benefit from the transfer (P09). -/
  cardholderReceivedBenefit : Bool := false
  /-- True if the cardholder furnished the card to the user (P11). -/
  cardholderFurnishedCardToUser : Bool := false
  /-- True if the cardholder notified the issuer that transfers by that user are no longer authorized (P11). -/
  cardholderNotifiedNoLongerAuthorized : Bool := false
  /-- True if the transfer was initiated with fraudulent intent by the cardholder or someone acting in concert with them (P12). -/
  fraudulentIntentByCardholderOrConfederate : Bool := false
  /-- True if the transfer was initiated by the debit card issuer or its employee (P13). -/
  initiatedByIssuerOrEmployee : Bool := false
  deriving DecidableEq, Repr

/-- Whether the use is an "unauthorized use" as defined: 1 yes, 0 no. It does NOT cover liability for the loss. -/
-- P09: "the use of a debit card by a person, other than the debit cardholder, to initiate an electronic fund transfer from the debit cardholder's account without actual authority to initiate the transfer and from which the debit cardholder receives no benefit."
--   Both conditions (no authority AND no benefit) are required.
-- P11: excluded "By a person who was furnished the debit card ... by the debit cardholder, unless the debit cardholder has notified the debit card issuer that transfers by that person are no longer authorized."
--   The "unless" attaches to the exclusion: furnished and not notified => excluded.
-- P12: excluded "With fraudulent intent by the debit cardholder or any person acting in concert"
-- P13: excluded "By the debit card issuer or its employee."
-- P04/P06: the card must be a debit card and the account a consumer account.
def isUnauthorizedUse (c : Case) : Nat :=
  if c.isDebitCard && c.accountIsConsumerAccount && c.userIsNotCardholder
      && !c.userHadActualAuthority && !c.cardholderReceivedBenefit
      && !(c.cardholderFurnishedCardToUser && !c.cardholderNotifiedNoLongerAuthorized)
      && !c.fraudulentIntentByCardholderOrConfederate
      && !c.initiatedByIssuerOrEmployee then 1 else 0

#guard isUnauthorizedUse {} = 1
#guard isUnauthorizedUse { isDebitCard := false } = 0
#guard isUnauthorizedUse { accountIsConsumerAccount := false } = 0
#guard isUnauthorizedUse { userIsNotCardholder := false } = 0
#guard isUnauthorizedUse { userHadActualAuthority := true } = 0
#guard isUnauthorizedUse { cardholderReceivedBenefit := true } = 0
#guard isUnauthorizedUse { cardholderFurnishedCardToUser := true } = 0
#guard isUnauthorizedUse { cardholderFurnishedCardToUser := true, cardholderNotifiedNoLongerAuthorized := true } = 1
#guard isUnauthorizedUse { fraudulentIntentByCardholderOrConfederate := true } = 0
#guard isUnauthorizedUse { initiatedByIssuerOrEmployee := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- stranger, no authority, no benefit (P09): all elements met
#guard (isUnauthorizedUse {} == 1)

-- cardholder uses card (P09): must be someone other than cardholder
#guard (isUnauthorizedUse {userIsNotCardholder := false} == 0)

-- user had actual authority (P09): requires no actual authority
#guard (isUnauthorizedUse {userHadActualAuthority := true} == 0)

-- cardholder benefited (P09): requires no benefit
#guard (isUnauthorizedUse {cardholderReceivedBenefit := true} == 0)

-- card furnished, not revoked (P11): excluded
#guard (isUnauthorizedUse {cardholderFurnishedCardToUser := true} == 0)

-- card furnished, issuer notified (P11): unless clause restores
#guard (isUnauthorizedUse {cardholderFurnishedCardToUser := true, cardholderNotifiedNoLongerAuthorized := true} == 1)

-- notice without furnishing (P09 P11): exclusion not triggered
#guard (isUnauthorizedUse {cardholderNotifiedNoLongerAuthorized := true} == 1)

-- fraud with cardholder (P12): excluded
#guard (isUnauthorizedUse {fraudulentIntentByCardholderOrConfederate := true} == 0)

-- issuer or employee (P13): excluded
#guard (isUnauthorizedUse {initiatedByIssuerOrEmployee := true} == 0)

-- not a debit card (P06 P09): must be use of a debit card
#guard (isUnauthorizedUse {isDebitCard := false} == 0)

-- not a consumer account (P04 P09): transfer from an account as defined
#guard (isUnauthorizedUse {accountIsConsumerAccount := false} == 0)

-- furnished, notified, but fraud (P11 P12): fraud exclusion still applies
#guard (isUnauthorizedUse {cardholderFurnishedCardToUser := true, cardholderNotifiedNoLongerAuthorized := true, fraudulentIntentByCardholderOrConfederate := true} == 0)

end CaliforniaLaw.CIV.S1748_30
