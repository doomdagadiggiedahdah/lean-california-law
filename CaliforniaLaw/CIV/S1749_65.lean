/-!
# Civil Code § 1749.65

Status: **passed**

## The law

Stats. 1999, Ch. 586, Sec. 1 (SB 926, 1999-00 session). In force from 2000-07-01.

**P01** (a) Notwithstanding any other provision of law, no club card issuer may sell or share a cardholder’s name, address, telephone number, or other personal identification information.

**P02** (b) Nothing in this section is intended to prevent a club card issuer from providing names and addresses of cardholders to a third party for purposes of mailing supermarket club card information to cardholders on behalf of the club card issuer.

**P03** However, that third party
shall not use the information for any other purpose.

**P04** (c) Notwithstanding subdivision (a), this section does not prohibit a club card issuer from sharing marketing information that includes cardholder names and addresses if the club card issuer complies with all of the following:

**P05** (1) The club card issuer charges an annual fee for its supermarket club card.

**P06** (2) The club card issuer requires cardholders to renew supermarket club cards annually and to pay an annual renewal fee.

**P07** (3) The club card issuer allows only cardholders, and not members of the public, to make purchases in the supermarket.

**P08** (4) The club card issuer provides a privacy statement to the cardholder in the supermarket club card
application and in the club card issuer’s annual renewal material notifying cardholders that outside companies will be receiving marketing information including names and addresses of cardholders, and the cardholder has agreed to allow the club card issuer to share this information.

**P09** (5) Prior to selling or transferring names and addresses of cardholders to an outside company, the club card issuer has obtained a written confidentiality agreement from the outside company that the outside company will not sell or share the information with any other entity.
-/

/-!
## Choices made where the text is open

- P04 allows "sharing" marketing information; it does not mention selling. The header has one marketingInfoWithNamesAddresses option, so I treat sharing and selling to an outside company the same way when all five conditions are met. Confirm.
- P04(4) requires the privacy statement in both the application and the renewal material, plus the cardholder's agreement; I required all three.
- P02 lets the issuer give names and addresses to a mailer; I treat any extra information (such as telephone numbers) as a violation, as the header says.
-/

/-!
## Points a checker marked as unclear or missing

- The code treats any marketing information that also contains PII beyond names and addresses as outside (c). 'Marketing information that includes names and addresses' could be read more broadly, but the narrow reading fits P01.
- The P03 duty of the third-party mailer and the purpose limitation of the (b) mailing are not modeled; the code models the issuer only.
-/

namespace CaliforniaLaw.CIV.S1749_65

/-- What the club card issuer did with cardholder information. -/
inductive Disclosure where
  /-- Nothing was sold or shared. -/
  | noDisclosure
  /-- Sold or shared cardholder information in a way not described by the next two options (P01). -/
  | saleOrShare
  /-- Gave names and addresses to a third party to mail club card information to cardholders on the issuer's behalf (P02). -/
  | mailingForIssuer
  /-- Shared marketing information that includes cardholder names and addresses with an outside company (P04). -/
  | marketingInfoWithNamesAddresses
  deriving DecidableEq, Repr

/-- One club card issuer's handling of cardholder information. -/
structure Case where
  /-- What the issuer did. -/
  disclosure : Disclosure := Disclosure.noDisclosure
  /-- The disclosed information included anything beyond names and addresses (e.g. telephone numbers or other personal identification information). Such extra information is outside the (b) and (c) exceptions (P01, P02, P04). -/
  includesInfoBeyondNamesAndAddresses : Bool := false
  /-- Issuer charges an annual fee for its supermarket club card (P05). -/
  chargesAnnualFee : Bool := false
  /-- Issuer requires annual renewal and an annual renewal fee (P06). -/
  requiresAnnualRenewalAndFee : Bool := false
  /-- Only cardholders, not the public, may make purchases in the supermarket (P07). -/
  onlyCardholdersMayPurchase : Bool := false
  /-- Privacy statement in the card application gives the notice described in P08 (P08). -/
  privacyStatementInApplication : Bool := false
  /-- Privacy statement in the annual renewal material gives the notice described in P08 (P08). -/
  privacyStatementInRenewal : Bool := false
  /-- The cardholder has agreed to allow the issuer to share the information (P08). -/
  cardholderAgreedToShare : Bool := false
  /-- Before selling or transferring names and addresses to the outside company, the issuer obtained a written confidentiality agreement that the company will not sell or share it further (P09). -/
  hasWrittenConfidentialityAgreement : Bool := false
  deriving DecidableEq, Repr

/- P04: "if the club card issuer complies with all of the following: (1) annual fee, (2) requires
   annual renewal and annual renewal fee, (3) only cardholders ... make purchases, (4) privacy
   statement ... in the supermarket club card application and in the ... annual renewal material
   ... and the cardholder has agreed, (5) written confidentiality agreement". All are required. -/
def allConditionsMet (c : Case) : Bool :=
  c.chargesAnnualFee && c.requiresAnnualRenewalAndFee && c.onlyCardholdersMayPurchase &&
  c.privacyStatementInApplication && c.privacyStatementInRenewal &&
  c.cardholderAgreedToShare && c.hasWrittenConfidentialityAgreement

/- P01: "no club card issuer may sell or share a cardholder's name, address, telephone number, or
   other personal identification information."
   P02: "Nothing ... prevent[s] a club card issuer from providing names and addresses of
   cardholders to a third party for purposes of mailing" - names and addresses only.
   P04: "this section does not prohibit ... sharing marketing information that includes cardholder
   names and addresses if ..." - names and addresses only, and all conditions met. -/
/-- True if the ISSUER's conduct violates the section. Does NOT cover the third-party mailer's own duty under P03 not to use the information for other purposes (not modeled, and not attributed to the issuer), and does NOT cover penalties. -/
def issuerViolatesSection (c : Case) : Bool :=
  match c.disclosure with
  | Disclosure.noDisclosure => false
  | Disclosure.saleOrShare => true
  | Disclosure.mailingForIssuer => c.includesInfoBeyondNamesAndAddresses
  | Disclosure.marketingInfoWithNamesAddresses =>
      c.includesInfoBeyondNamesAndAddresses || !allConditionsMet c

#guard issuerViolatesSection ({} : Case) = false
#guard issuerViolatesSection { disclosure := Disclosure.saleOrShare } = true
#guard issuerViolatesSection { disclosure := Disclosure.mailingForIssuer } = false
#guard issuerViolatesSection { disclosure := Disclosure.mailingForIssuer, includesInfoBeyondNamesAndAddresses := true } = true
#guard issuerViolatesSection { disclosure := Disclosure.marketingInfoWithNamesAddresses } = true
#guard issuerViolatesSection { disclosure := Disclosure.marketingInfoWithNamesAddresses, chargesAnnualFee := true, requiresAnnualRenewalAndFee := true, onlyCardholdersMayPurchase := true, privacyStatementInApplication := true, privacyStatementInRenewal := true, cardholderAgreedToShare := true, hasWrittenConfidentialityAgreement := true } = false
#guard issuerViolatesSection { disclosure := Disclosure.marketingInfoWithNamesAddresses, chargesAnnualFee := false, requiresAnnualRenewalAndFee := true, onlyCardholdersMayPurchase := true, privacyStatementInApplication := true, privacyStatementInRenewal := true, cardholderAgreedToShare := true, hasWrittenConfidentialityAgreement := true } = true
#guard issuerViolatesSection { disclosure := Disclosure.marketingInfoWithNamesAddresses, chargesAnnualFee := true, requiresAnnualRenewalAndFee := false, onlyCardholdersMayPurchase := true, privacyStatementInApplication := true, privacyStatementInRenewal := true, cardholderAgreedToShare := true, hasWrittenConfidentialityAgreement := true } = true
#guard issuerViolatesSection { disclosure := Disclosure.marketingInfoWithNamesAddresses, chargesAnnualFee := true, requiresAnnualRenewalAndFee := true, onlyCardholdersMayPurchase := false, privacyStatementInApplication := true, privacyStatementInRenewal := true, cardholderAgreedToShare := true, hasWrittenConfidentialityAgreement := true } = true
#guard issuerViolatesSection { disclosure := Disclosure.marketingInfoWithNamesAddresses, chargesAnnualFee := true, requiresAnnualRenewalAndFee := true, onlyCardholdersMayPurchase := true, privacyStatementInApplication := true, privacyStatementInRenewal := false, cardholderAgreedToShare := true, hasWrittenConfidentialityAgreement := true } = true
#guard issuerViolatesSection { disclosure := Disclosure.marketingInfoWithNamesAddresses, chargesAnnualFee := true, requiresAnnualRenewalAndFee := true, onlyCardholdersMayPurchase := true, privacyStatementInApplication := true, privacyStatementInRenewal := true, cardholderAgreedToShare := false, hasWrittenConfidentialityAgreement := true } = true
#guard issuerViolatesSection { disclosure := Disclosure.marketingInfoWithNamesAddresses, chargesAnnualFee := true, requiresAnnualRenewalAndFee := true, onlyCardholdersMayPurchase := true, privacyStatementInApplication := true, privacyStatementInRenewal := true, cardholderAgreedToShare := true, hasWrittenConfidentialityAgreement := false } = true
#guard issuerViolatesSection { disclosure := Disclosure.marketingInfoWithNamesAddresses, includesInfoBeyondNamesAndAddresses := true, chargesAnnualFee := true, requiresAnnualRenewalAndFee := true, onlyCardholdersMayPurchase := true, privacyStatementInApplication := true, privacyStatementInRenewal := true, cardholderAgreedToShare := true, hasWrittenConfidentialityAgreement := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no disclosure (P01): nothing sold or shared
#guard (issuerViolatesSection {} == false)

-- plain sale (P01): prohibited
#guard (issuerViolatesSection { disclosure := Disclosure.saleOrShare } == true)

-- plain sale with all (c) conditions (P01 P04): (c) covers only sharing marketing information with names and addresses
#guard (issuerViolatesSection { disclosure := Disclosure.saleOrShare, chargesAnnualFee := true, requiresAnnualRenewalAndFee := true, onlyCardholdersMayPurchase := true, privacyStatementInApplication := true, privacyStatementInRenewal := true, cardholderAgreedToShare := true, hasWrittenConfidentialityAgreement := true } == true)

-- mailing for issuer (P02): (b) exception
#guard (issuerViolatesSection { disclosure := Disclosure.mailingForIssuer } == false)

-- mailing with phone numbers (P01 P02): (b) covers only names and addresses
#guard (issuerViolatesSection { disclosure := Disclosure.mailingForIssuer, includesInfoBeyondNamesAndAddresses := true } == true)

-- marketing all conditions met (P04 P05 P06 P07 P08 P09): (c) exception
#guard (issuerViolatesSection { disclosure := Disclosure.marketingInfoWithNamesAddresses, chargesAnnualFee := true, requiresAnnualRenewalAndFee := true, onlyCardholdersMayPurchase := true, privacyStatementInApplication := true, privacyStatementInRenewal := true, cardholderAgreedToShare := true, hasWrittenConfidentialityAgreement := true } == false)

-- marketing no annual fee (P05): all conditions required
#guard (issuerViolatesSection { disclosure := Disclosure.marketingInfoWithNamesAddresses, chargesAnnualFee := false, requiresAnnualRenewalAndFee := true, onlyCardholdersMayPurchase := true, privacyStatementInApplication := true, privacyStatementInRenewal := true, cardholderAgreedToShare := true, hasWrittenConfidentialityAgreement := true } == true)

-- marketing no renewal fee (P06): all conditions required
#guard (issuerViolatesSection { disclosure := Disclosure.marketingInfoWithNamesAddresses, chargesAnnualFee := true, requiresAnnualRenewalAndFee := false, onlyCardholdersMayPurchase := true, privacyStatementInApplication := true, privacyStatementInRenewal := true, cardholderAgreedToShare := true, hasWrittenConfidentialityAgreement := true } == true)

-- marketing public may purchase (P07): all conditions required
#guard (issuerViolatesSection { disclosure := Disclosure.marketingInfoWithNamesAddresses, chargesAnnualFee := true, requiresAnnualRenewalAndFee := true, onlyCardholdersMayPurchase := false, privacyStatementInApplication := true, privacyStatementInRenewal := true, cardholderAgreedToShare := true, hasWrittenConfidentialityAgreement := true } == true)

-- marketing no statement in application (P08): statement needed in both
#guard (issuerViolatesSection { disclosure := Disclosure.marketingInfoWithNamesAddresses, chargesAnnualFee := true, requiresAnnualRenewalAndFee := true, onlyCardholdersMayPurchase := true, privacyStatementInApplication := false, privacyStatementInRenewal := true, cardholderAgreedToShare := true, hasWrittenConfidentialityAgreement := true } == true)

-- marketing no statement in renewal (P08): statement needed in both
#guard (issuerViolatesSection { disclosure := Disclosure.marketingInfoWithNamesAddresses, chargesAnnualFee := true, requiresAnnualRenewalAndFee := true, onlyCardholdersMayPurchase := true, privacyStatementInApplication := true, privacyStatementInRenewal := false, cardholderAgreedToShare := true, hasWrittenConfidentialityAgreement := true } == true)

-- marketing cardholder did not agree (P08): agreement required
#guard (issuerViolatesSection { disclosure := Disclosure.marketingInfoWithNamesAddresses, chargesAnnualFee := true, requiresAnnualRenewalAndFee := true, onlyCardholdersMayPurchase := true, privacyStatementInApplication := true, privacyStatementInRenewal := true, cardholderAgreedToShare := false, hasWrittenConfidentialityAgreement := true } == true)

-- marketing no confidentiality agreement (P09): written agreement required
#guard (issuerViolatesSection { disclosure := Disclosure.marketingInfoWithNamesAddresses, chargesAnnualFee := true, requiresAnnualRenewalAndFee := true, onlyCardholdersMayPurchase := true, privacyStatementInApplication := true, privacyStatementInRenewal := true, cardholderAgreedToShare := true, hasWrittenConfidentialityAgreement := false } == true)

-- marketing nothing met (P01 P04): no condition met
#guard (issuerViolatesSection { disclosure := Disclosure.marketingInfoWithNamesAddresses } == true)

-- marketing with phone numbers (P01 P04): (c) reaches names and addresses only; phone numbers stay prohibited by (a)
#guard (issuerViolatesSection { disclosure := Disclosure.marketingInfoWithNamesAddresses, includesInfoBeyondNamesAndAddresses := true, chargesAnnualFee := true, requiresAnnualRenewalAndFee := true, onlyCardholdersMayPurchase := true, privacyStatementInApplication := true, privacyStatementInRenewal := true, cardholderAgreedToShare := true, hasWrittenConfidentialityAgreement := true } == true)

end CaliforniaLaw.CIV.S1749_65
