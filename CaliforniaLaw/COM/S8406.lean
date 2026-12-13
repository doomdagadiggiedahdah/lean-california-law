/-!
# Commercial Code § 8406

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** If a security certificate has been lost, apparently destroyed, or wrongfully taken, and the owner fails to notify the issuer of that fact within a reasonable time after the owner has notice of it and the issuer registers a transfer of the security before receiving notification, the owner may not assert against the issuer a claim for registering the transfer under Section 8404 or a claim to a new security certificate under Section 8405.
-/

/-!
## Choices made where the text is open

- What is a "reasonable time" for the owner to notify the issuer? This is left to the court. The rule takes it as a single yes/no fact.
- Does the owner's duty to notify start only when the owner actually knows (as the header assumes), or also when the owner should have known? I used actual notice.
-/

/-!
## Points a checker marked as unclear or missing

- P01 — the code does not bar an owner who never had notice of the loss. The text measures the failure to notify from 'after the owner has notice of it', so an owner who never had notice has not failed. That is a fair reading.
- 'reasonable time' is a single yes/no fact, ownerNotifiedWithinReasonableTime, rather than being worked out from dates.
-/

namespace CaliforniaLaw.COM.S8406

/-- Facts about one lost, destroyed or taken security certificate (COM 8406). -/
structure Case where
  /-- P01: the security certificate has been lost, apparently destroyed, or wrongfully taken. -/
  certificateLostDestroyedOrTaken : Bool := false
  /-- P01: the owner has notice of the loss, destruction or taking (false if the owner never learned of it). -/
  ownerHadNotice : Bool := false
  /-- P01: the owner notified the issuer within a reasonable time after having notice (one yes/no for the "reasonable time" question). Only meaningful when ownerHadNotice is true; if the owner had no notice, leave false. -/
  ownerNotifiedWithinReasonableTime : Bool := false
  /-- P01: the issuer registered a transfer of the security. -/
  issuerRegisteredTransfer : Bool := false
  /-- P01: the issuer registered the transfer before receiving notification from the owner. -/
  registeredBeforeReceivingNotification : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the owner may NOT assert against the issuer a claim for registering the transfer under Section 8404 or a claim to a new certificate under Section 8405 (P01): the certificate was lost/destroyed/taken, the owner had notice of it and did not notify within a reasonable time after that notice (an owner with no notice is not barred), and the issuer registered a transfer before receiving notification; 0 if this section does not bar them. 0 does not mean the claims succeed. -/
-- P01: "If a security certificate has been lost, apparently destroyed, or wrongfully taken, and
--   the owner fails to notify the issuer of that fact within a reasonable time after the owner has
--   notice of it and the issuer registers a transfer of the security before receiving
--   notification, the owner may not assert against the issuer a claim for registering the
--   transfer under Section 8404 or a claim to a new security certificate under Section 8405."
-- All four conditions are joined by "and", so all must hold. An owner without notice is not barred.
def ownerBarredFromClaims (c : Case) : Nat :=
  if c.certificateLostDestroyedOrTaken && c.ownerHadNotice
      && !c.ownerNotifiedWithinReasonableTime
      && c.issuerRegisteredTransfer && c.registeredBeforeReceivingNotification then 1 else 0

#guard ownerBarredFromClaims { certificateLostDestroyedOrTaken := true, ownerHadNotice := true, ownerNotifiedWithinReasonableTime := false, issuerRegisteredTransfer := true, registeredBeforeReceivingNotification := true } == 1
#guard ownerBarredFromClaims { certificateLostDestroyedOrTaken := true, ownerHadNotice := true, ownerNotifiedWithinReasonableTime := true, issuerRegisteredTransfer := true, registeredBeforeReceivingNotification := true } == 0
#guard ownerBarredFromClaims { certificateLostDestroyedOrTaken := true, ownerHadNotice := false, ownerNotifiedWithinReasonableTime := false, issuerRegisteredTransfer := true, registeredBeforeReceivingNotification := true } == 0
#guard ownerBarredFromClaims { certificateLostDestroyedOrTaken := false, ownerHadNotice := true, ownerNotifiedWithinReasonableTime := false, issuerRegisteredTransfer := true, registeredBeforeReceivingNotification := true } == 0
#guard ownerBarredFromClaims { certificateLostDestroyedOrTaken := true, ownerHadNotice := true, ownerNotifiedWithinReasonableTime := false, issuerRegisteredTransfer := false, registeredBeforeReceivingNotification := false } == 0
#guard ownerBarredFromClaims { certificateLostDestroyedOrTaken := true, ownerHadNotice := true, ownerNotifiedWithinReasonableTime := false, issuerRegisteredTransfer := true, registeredBeforeReceivingNotification := false } == 0
#guard ownerBarredFromClaims {} == 0
#guard ownerBarredFromClaims { certificateLostDestroyedOrTaken := true, ownerHadNotice := true, issuerRegisteredTransfer := true, registeredBeforeReceivingNotification := true } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): owner failed to notify, issuer registered first
#guard (ownerBarredFromClaims {certificateLostDestroyedOrTaken := true, ownerHadNotice := true, ownerNotifiedWithinReasonableTime := false, issuerRegisteredTransfer := true, registeredBeforeReceivingNotification := true} == 1)

-- owner notified in time (P01): no failure to notify
#guard (ownerBarredFromClaims {certificateLostDestroyedOrTaken := true, ownerHadNotice := true, ownerNotifiedWithinReasonableTime := true, issuerRegisteredTransfer := true, registeredBeforeReceivingNotification := true} == 0)

-- owner had no notice (P01): reasonable time runs only after owner has notice
#guard (ownerBarredFromClaims {certificateLostDestroyedOrTaken := true, ownerHadNotice := false, ownerNotifiedWithinReasonableTime := false, issuerRegisteredTransfer := true, registeredBeforeReceivingNotification := true} == 0)

-- no transfer registered (P01): issuer must register a transfer
#guard (ownerBarredFromClaims {certificateLostDestroyedOrTaken := true, ownerHadNotice := true, ownerNotifiedWithinReasonableTime := false, issuerRegisteredTransfer := false, registeredBeforeReceivingNotification := false} == 0)

-- registered after late notification (P01): registration must be before receiving notification
#guard (ownerBarredFromClaims {certificateLostDestroyedOrTaken := true, ownerHadNotice := true, ownerNotifiedWithinReasonableTime := false, issuerRegisteredTransfer := true, registeredBeforeReceivingNotification := false} == 0)

-- certificate not lost (P01): section only for lost, destroyed or taken certificates
#guard (ownerBarredFromClaims {certificateLostDestroyedOrTaken := false, ownerHadNotice := true, ownerNotifiedWithinReasonableTime := false, issuerRegisteredTransfer := true, registeredBeforeReceivingNotification := true} == 0)

-- all false (P01): no condition met
#guard (ownerBarredFromClaims {} == 0)

-- notified in time, no transfer (P01): two conditions fail
#guard (ownerBarredFromClaims {certificateLostDestroyedOrTaken := true, ownerHadNotice := true, ownerNotifiedWithinReasonableTime := true, issuerRegisteredTransfer := false} == 0)

-- no notice and registered after notification (P01): two conditions fail
#guard (ownerBarredFromClaims {certificateLostDestroyedOrTaken := true, ownerHadNotice := false, issuerRegisteredTransfer := true, registeredBeforeReceivingNotification := false} == 0)

-- not lost, no notice (P01): not lost/destroyed/taken
#guard (ownerBarredFromClaims {certificateLostDestroyedOrTaken := false, ownerHadNotice := false, issuerRegisteredTransfer := true, registeredBeforeReceivingNotification := true} == 0)

-- notified in time, registered after (P01): timely notice and registration after it
#guard (ownerBarredFromClaims {certificateLostDestroyedOrTaken := true, ownerHadNotice := true, ownerNotifiedWithinReasonableTime := true, issuerRegisteredTransfer := true, registeredBeforeReceivingNotification := false} == 0)

-- barred is exactly 1 (P01): notified defaults false: failed to notify, issuer registered first
#guard (decide (ownerBarredFromClaims {certificateLostDestroyedOrTaken := true, ownerHadNotice := true, issuerRegisteredTransfer := true, registeredBeforeReceivingNotification := true} = 1))

end CaliforniaLaw.COM.S8406
