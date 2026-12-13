/-!
# Commercial Code § 8405

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) If an owner of a certificated security, whether in registered or bearer form, claims that the certificate has been lost, destroyed, or wrongfully taken, the issuer shall issue a new certificate if the owner does all of the following:

**P02** (1) So requests before the issuer has notice that the certificate has been acquired by a protected purchaser.

**P03** (2) Files with the issuer a sufficient indemnity bond.

**P04** (3) Satisfies other reasonable requirements imposed by the issuer.

**P05** (b) If, after the issue of a new security certificate, a protected purchaser of the original certificate presents it for registration of transfer, the issuer shall register the transfer unless an overissue would result.

**P06** In that case, the issuer’s liability is governed by Section 8210.

**P07** In addition to any rights on the indemnity bond, an issuer may recover the new certificate from a person to whom
it was issued or any person taking under that person, except a protected purchaser.
-/

/-!
## Choices made where the text is open

- P07: "except a protected purchaser" could attach only to "any person taking under that person" or to both holders. I applied it to both.
- P03 and P04: whether a bond is "sufficient" and a requirement "reasonable" are for the issuer or a court; taken as yes/no facts.
- P05: the rule requires only a protected-purchaser presentation and no overissue; whether the issuer must register for a purchaser who is not protected is not covered.
-/

/-!
## Points a checker marked as unclear or missing

- mustRegisterTransfer does not check newCertificateIssued. P05 applies only after a new certificate is issued, but the docstring of protectedPurchaserPresentsOriginal builds that condition in. So the code only goes wrong for contradictory inputs (newCertificateIssued false while protectedPurchaserPresentsOriginal is true).
-/

namespace CaliforniaLaw.COM.S8405

/-- Facts about one owner's claim of a lost, destroyed or wrongfully taken security certificate (COM 8405). -/
structure Case where
  /-- P01: the owner of a certificated security (registered or bearer form) claims the certificate has been lost, destroyed, or wrongfully taken. -/
  ownerClaimsLostDestroyedOrTaken : Bool := false
  /-- P02: the owner requested a new certificate before the issuer had notice that the certificate had been acquired by a protected purchaser. -/
  requestedBeforeNoticeOfProtectedPurchaser : Bool := false
  /-- P03: the owner filed with the issuer a sufficient indemnity bond. -/
  filedSufficientIndemnityBond : Bool := false
  /-- P04: the owner satisfied other reasonable requirements imposed by the issuer. -/
  satisfiedOtherReasonableRequirements : Bool := false
  /-- P05: after a new certificate was issued, a protected purchaser of the original certificate presented it for registration of transfer. -/
  protectedPurchaserPresentsOriginal : Bool := false
  /-- P05: registering that transfer would result in an overissue. -/
  overissueWouldResult : Bool := false
  /-- P07: a new certificate has been issued and the question concerns recovering it from a person. -/
  newCertificateIssued : Bool := false
  /-- P07: the person holding the new certificate is the person to whom it was issued, or a person taking under that person. -/
  holderIsRecipientOrTakesUnderRecipient : Bool := false
  /-- P07: that holder is a protected purchaser. -/
  holderIsProtectedPurchaser : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the issuer must issue a new certificate under (a) (P01-P04): all of the owner's claim, timely request, sufficient bond and other reasonable requirements hold; 0 otherwise. Does not cover whether a bond is "sufficient" beyond the yes/no field, or Section 8406 notice rules. -/
/- "the issuer shall issue a new certificate if the owner does all of the following: (1) So requests before the issuer has notice that the certificate has been acquired by a protected purchaser. (2) Files with the issuer a sufficient indemnity bond. (3) Satisfies other reasonable requirements imposed by the issuer." -/
def mustIssueNewCertificate (c : Case) : Nat :=
  if c.ownerClaimsLostDestroyedOrTaken && c.requestedBeforeNoticeOfProtectedPurchaser
      && c.filedSufficientIndemnityBond && c.satisfiedOtherReasonableRequirements then 1 else 0

/-- 1 if the issuer must register the transfer when a protected purchaser presents the original certificate after a new one issued (P05): requires the presentation and no overissue; 0 if no obligation arises or an overissue would result (then liability is governed by Section 8210, not covered). -/
/- "the issuer shall register the transfer unless an overissue would result." -/
def mustRegisterTransfer (c : Case) : Nat :=
  if c.protectedPurchaserPresentsOriginal && !c.overissueWouldResult then 1 else 0

/-- 1 if the issuer may recover the new certificate from the holder (P07): a new certificate was issued, the holder is the recipient or takes under the recipient, and is not a protected purchaser; 0 otherwise. Does not cover rights on the indemnity bond. -/
/- "an issuer may recover the new certificate from a person to whom it was issued or any person taking under that person, except a protected purchaser."
   Plainest reading: the exception for a protected purchaser applies to both kinds of holder. -/
def issuerMayRecoverNewCertificate (c : Case) : Nat :=
  if c.newCertificateIssued && c.holderIsRecipientOrTakesUnderRecipient
      && !c.holderIsProtectedPurchaser then 1 else 0

#guard mustIssueNewCertificate { ownerClaimsLostDestroyedOrTaken := true, requestedBeforeNoticeOfProtectedPurchaser := true, filedSufficientIndemnityBond := true, satisfiedOtherReasonableRequirements := true } == 1
#guard mustIssueNewCertificate {} == 0
#guard mustIssueNewCertificate { requestedBeforeNoticeOfProtectedPurchaser := true, filedSufficientIndemnityBond := true, satisfiedOtherReasonableRequirements := true } == 0
#guard mustIssueNewCertificate { ownerClaimsLostDestroyedOrTaken := true, filedSufficientIndemnityBond := true, satisfiedOtherReasonableRequirements := true } == 0
#guard mustIssueNewCertificate { ownerClaimsLostDestroyedOrTaken := true, requestedBeforeNoticeOfProtectedPurchaser := true, satisfiedOtherReasonableRequirements := true } == 0
#guard mustIssueNewCertificate { ownerClaimsLostDestroyedOrTaken := true, requestedBeforeNoticeOfProtectedPurchaser := true, filedSufficientIndemnityBond := true } == 0
#guard mustRegisterTransfer { protectedPurchaserPresentsOriginal := true } == 1
#guard mustRegisterTransfer { protectedPurchaserPresentsOriginal := true, overissueWouldResult := true } == 0
#guard mustRegisterTransfer { overissueWouldResult := false } == 0
#guard issuerMayRecoverNewCertificate { newCertificateIssued := true, holderIsRecipientOrTakesUnderRecipient := true } == 1
#guard issuerMayRecoverNewCertificate { newCertificateIssued := true, holderIsRecipientOrTakesUnderRecipient := true, holderIsProtectedPurchaser := true } == 0
#guard issuerMayRecoverNewCertificate { holderIsRecipientOrTakesUnderRecipient := true } == 0
#guard issuerMayRecoverNewCertificate { newCertificateIssued := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all four conditions (P01 P02 P03 P04): owner does all of the following
#guard (mustIssueNewCertificate { ownerClaimsLostDestroyedOrTaken := true, requestedBeforeNoticeOfProtectedPurchaser := true, filedSufficientIndemnityBond := true, satisfiedOtherReasonableRequirements := true } == 1)

-- no claim of loss (P01): no claim
#guard (mustIssueNewCertificate { ownerClaimsLostDestroyedOrTaken := false, requestedBeforeNoticeOfProtectedPurchaser := true, filedSufficientIndemnityBond := true, satisfiedOtherReasonableRequirements := true } == 0)

-- request after notice of protected purchaser (P02): (1) fails
#guard (mustIssueNewCertificate { ownerClaimsLostDestroyedOrTaken := true, requestedBeforeNoticeOfProtectedPurchaser := false, filedSufficientIndemnityBond := true, satisfiedOtherReasonableRequirements := true } == 0)

-- no bond (P03): (2) fails
#guard (mustIssueNewCertificate { ownerClaimsLostDestroyedOrTaken := true, requestedBeforeNoticeOfProtectedPurchaser := true, filedSufficientIndemnityBond := false, satisfiedOtherReasonableRequirements := true } == 0)

-- other requirements unmet (P04): (3) fails
#guard (mustIssueNewCertificate { ownerClaimsLostDestroyedOrTaken := true, requestedBeforeNoticeOfProtectedPurchaser := true, filedSufficientIndemnityBond := true, satisfiedOtherReasonableRequirements := false } == 0)

-- only claim (P01): conditions not met
#guard (mustIssueNewCertificate { ownerClaimsLostDestroyedOrTaken := true } == 0)

-- protected purchaser presents, no overissue (P05): shall register
#guard (mustRegisterTransfer { protectedPurchaserPresentsOriginal := true, overissueWouldResult := false } == 1)

-- protected purchaser presents, overissue (P05 P06): unless an overissue would result
#guard (mustRegisterTransfer { protectedPurchaserPresentsOriginal := true, overissueWouldResult := true } == 0)

-- no presentation (P05): no obligation arises
#guard (mustRegisterTransfer { protectedPurchaserPresentsOriginal := false } == 0)

-- recover from recipient (P07): may recover
#guard (issuerMayRecoverNewCertificate { newCertificateIssued := true, holderIsRecipientOrTakesUnderRecipient := true, holderIsProtectedPurchaser := false } == 1)

-- holder taking under recipient is protected purchaser (P07): except a protected purchaser
#guard (issuerMayRecoverNewCertificate { newCertificateIssued := true, holderIsRecipientOrTakesUnderRecipient := true, holderIsProtectedPurchaser := true } == 0)

-- holder unrelated to recipient (P07): not recipient or taking under
#guard (issuerMayRecoverNewCertificate { newCertificateIssued := true, holderIsRecipientOrTakesUnderRecipient := false } == 0)

-- no new certificate issued (P07): nothing to recover
#guard (issuerMayRecoverNewCertificate { newCertificateIssued := false, holderIsRecipientOrTakesUnderRecipient := true } == 0)

end CaliforniaLaw.COM.S8405
