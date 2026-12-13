/-!
# Commercial Code § 8301

Status: **passed**

## The law

Stats. 1999, Ch. 991, Sec. 33.3 (SB 45, 1999-00 session). In force from 2001-07-01.

**P01** (a) Delivery of a certificated security to a purchaser occurs when any of the following occur:

**P02** (1) The purchaser acquires possession of the security certificate.

**P03** (2) Another person, other than a securities intermediary, either acquires possession of the security certificate on behalf of the purchaser or, having previously acquired possession of the certificate, acknowledges that it holds for the purchaser.

**P04** (3) A securities intermediary acting on behalf of the purchaser acquires possession of the security certificate, only if the certificate is in registered form and is (A) registered in the name of the purchaser, (B) payable to the order of the purchaser, or (C) specially endorsed to the purchaser by an effective endorsement and has not been endorsed to the securities intermediary or in blank.

**P05** (b) Delivery of an uncertificated security to a purchaser
occurs when any of the following occur:

**P06** (1) The issuer registers the purchaser as the registered owner, upon original issue or registration of transfer.

**P07** (2) Another person, other than a securities intermediary, either becomes the registered owner of the uncertificated security on behalf of the purchaser or, having previously become the registered owner, acknowledges that it holds for the purchaser.
-/

/-!
## Choices made where the text is open

- In (a)(3), "and has not been endorsed to the securities intermediary or in blank" could attach only to option (C) or to all of (A), (B), (C). I applied it to (C) only. Please confirm.
- In (a)(3), "only if" is read as a condition that must be met for delivery through an intermediary, not as a separate extra requirement. Please confirm.
- The header has no field for whether the securities intermediary is acting on behalf of this purchaser beyond intermediaryPossesses, and none for whether the endorsement in (C) is "effective" beyond speciallyEndorsedToPurchaser; I treat those flags as already covering it.
- Whether the condition "has not been endorsed to the securities intermediary or in blank" in P04 limits only clause (C) or also (A) and (B) (e.g. registered in purchaser's name but also endorsed in blank).
-/

/-!
## Points a checker marked as unclear or missing

- the 'has not been endorsed to the securities intermediary or in blank' condition is attached to (C) only. That is the grammatical reading.
-/

namespace CaliforniaLaw.COM.S8301

/-- Whether the security is certificated or uncertificated. -/
inductive Kind where
  /-- P01: certificated security. -/
  | certificated
  /-- P05: uncertificated security. -/
  | uncertificated
  deriving DecidableEq, Repr

/-- Facts about a transfer of a security to a purchaser. -/
structure Case where
  /-- The kind of security. -/
  kind : Kind := Kind.certificated
  /-- P02: the purchaser acquires possession of the security certificate. -/
  purchaserPossesses : Bool := false
  /-- P03: a person other than a securities intermediary acquires possession of the certificate on behalf of the purchaser. -/
  otherAcquiresPossessionForPurchaser : Bool := false
  /-- P03: a person other than a securities intermediary, having previously acquired possession, acknowledges it holds for the purchaser. -/
  otherAcknowledgesHolding : Bool := false
  /-- P04: a securities intermediary acting on behalf of the purchaser acquires possession of the certificate. -/
  intermediaryPossesses : Bool := false
  /-- P04: the certificate is in registered form. -/
  registeredForm : Bool := false
  /-- P04(A): registered in the name of the purchaser. -/
  registeredInPurchaserName : Bool := false
  /-- P04(B): payable to the order of the purchaser. -/
  payableToPurchaserOrder : Bool := false
  /-- P04(C): specially endorsed to the purchaser by an effective endorsement. -/
  speciallyEndorsedToPurchaser : Bool := false
  /-- P04(C): the certificate has been endorsed to the securities intermediary or in blank. -/
  endorsedToIntermediaryOrBlank : Bool := false
  /-- P06: the issuer registers the purchaser as registered owner, on original issue or registration of transfer. -/
  issuerRegistersPurchaser : Bool := false
  /-- P07: a person other than a securities intermediary becomes registered owner on behalf of the purchaser. -/
  otherBecomesRegisteredOwnerForPurchaser : Bool := false
  /-- P07: a person other than a securities intermediary, having previously become registered owner, acknowledges it holds for the purchaser. -/
  otherRegisteredOwnerAcknowledges : Bool := false
  deriving DecidableEq, Repr

/- (a) "Delivery of a certificated security to a purchaser occurs when any of the following occur:
   (1) The purchaser acquires possession of the security certificate.
   (2) Another person, other than a securities intermediary, either acquires possession of the
   security certificate on behalf of the purchaser or, having previously acquired possession of
   the certificate, acknowledges that it holds for the purchaser.
   (3) A securities intermediary acting on behalf of the purchaser acquires possession of the
   security certificate, only if the certificate is in registered form and is (A) registered in
   the name of the purchaser, (B) payable to the order of the purchaser, or (C) specially
   endorsed to the purchaser by an effective endorsement and has not been endorsed to the
   securities intermediary or in blank."
   Reading: "has not been endorsed to the intermediary or in blank" attaches to (C) only.
   (b) "Delivery of an uncertificated security to a purchaser occurs when any of the following occur:
   (1) The issuer registers the purchaser as the registered owner, upon original issue or
   registration of transfer.
   (2) Another person, other than a securities intermediary, either becomes the registered owner
   of the uncertificated security on behalf of the purchaser or, having previously become the
   registered owner, acknowledges that it holds for the purchaser." -/
/-- 1 if delivery of the security to the purchaser has occurred under this section; 0 if not. Does not cover other ways of acquiring rights. -/
def deliveryOccurred (c : Case) : Nat :=
  let viaIntermediary := c.intermediaryPossesses && c.registeredForm
    && (c.registeredInPurchaserName || c.payableToPurchaserOrder
      || (c.speciallyEndorsedToPurchaser && !c.endorsedToIntermediaryOrBlank))
  let cert := c.purchaserPossesses || c.otherAcquiresPossessionForPurchaser
    || c.otherAcknowledgesHolding || viaIntermediary
  let uncert := c.issuerRegistersPurchaser || c.otherBecomesRegisteredOwnerForPurchaser
    || c.otherRegisteredOwnerAcknowledges
  match c.kind with
  | Kind.certificated => if cert then 1 else 0
  | Kind.uncertificated => if uncert then 1 else 0

#guard deliveryOccurred {} == 0
#guard deliveryOccurred { purchaserPossesses := true } == 1
#guard deliveryOccurred { otherAcquiresPossessionForPurchaser := true } == 1
#guard deliveryOccurred { otherAcknowledgesHolding := true } == 1
#guard deliveryOccurred { intermediaryPossesses := true } == 0
#guard deliveryOccurred { intermediaryPossesses := true, registeredForm := true } == 0
#guard deliveryOccurred { intermediaryPossesses := true, registeredForm := true, registeredInPurchaserName := true } == 1
#guard deliveryOccurred { intermediaryPossesses := true, registeredForm := true, payableToPurchaserOrder := true } == 1
#guard deliveryOccurred { intermediaryPossesses := true, registeredInPurchaserName := true } == 0
#guard deliveryOccurred { intermediaryPossesses := true, registeredForm := true, speciallyEndorsedToPurchaser := true } == 1
#guard deliveryOccurred { intermediaryPossesses := true, registeredForm := true, speciallyEndorsedToPurchaser := true, endorsedToIntermediaryOrBlank := true } == 0
#guard deliveryOccurred { kind := Kind.uncertificated, purchaserPossesses := true } == 0
#guard deliveryOccurred { kind := Kind.uncertificated, issuerRegistersPurchaser := true } == 1
#guard deliveryOccurred { kind := Kind.uncertificated, otherRegisteredOwnerAcknowledges := true } == 1
#guard deliveryOccurred { issuerRegistersPurchaser := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- certificated, nothing happened (P01): none of (a)(1)-(3) occurred
#guard (deliveryOccurred {} == 0)

-- purchaser possesses (P02): (a)(1)
#guard (deliveryOccurred {purchaserPossesses := true} == 1)

-- other person acquires for purchaser (P03): (a)(2) first branch
#guard (deliveryOccurred {otherAcquiresPossessionForPurchaser := true} == 1)

-- other person acknowledges holding (P03): (a)(2) second branch
#guard (deliveryOccurred {otherAcknowledgesHolding := true} == 1)

-- intermediary, registered in purchaser name (P04): (a)(3)(A)
#guard (deliveryOccurred {intermediaryPossesses := true, registeredForm := true, registeredInPurchaserName := true} == 1)

-- intermediary, payable to purchaser order (P04): (a)(3)(B)
#guard (deliveryOccurred {intermediaryPossesses := true, registeredForm := true, payableToPurchaserOrder := true} == 1)

-- intermediary, specially endorsed, not in blank (P04): (a)(3)(C)
#guard (deliveryOccurred {intermediaryPossesses := true, registeredForm := true, speciallyEndorsedToPurchaser := true} == 1)

-- intermediary, specially endorsed but also endorsed in blank (P04): (C) requires no endorsement to intermediary or in blank
#guard (deliveryOccurred {intermediaryPossesses := true, registeredForm := true, speciallyEndorsedToPurchaser := true, endorsedToIntermediaryOrBlank := true} == 0)

-- intermediary, not registered form (P04): (a)(3) only if registered form
#guard (deliveryOccurred {intermediaryPossesses := true, registeredInPurchaserName := true} == 0)

-- intermediary, registered form, no A/B/C (P04): none of (A)-(C)
#guard (deliveryOccurred {intermediaryPossesses := true, registeredForm := true} == 0)

-- registered to purchaser but intermediary lacks possession (P04): (a)(3) needs the intermediary to acquire possession
#guard (deliveryOccurred {registeredForm := true, registeredInPurchaserName := true} == 0)

-- uncertificated, nothing (P05): none of (b)(1)-(2)
#guard (deliveryOccurred {kind := Kind.uncertificated} == 0)

-- uncertificated, issuer registers purchaser (P06): (b)(1)
#guard (deliveryOccurred {kind := Kind.uncertificated, issuerRegistersPurchaser := true} == 1)

-- uncertificated, other becomes registered owner (P07): (b)(2) first branch
#guard (deliveryOccurred {kind := Kind.uncertificated, otherBecomesRegisteredOwnerForPurchaser := true} == 1)

-- uncertificated, other acknowledges (P07): (b)(2) second branch
#guard (deliveryOccurred {kind := Kind.uncertificated, otherRegisteredOwnerAcknowledges := true} == 1)

-- uncertificated with certificate possession fact (P02 P05): (a) methods are for certificated securities only
#guard (deliveryOccurred {kind := Kind.uncertificated, purchaserPossesses := true} == 0)

-- certificated with issuer registration fact (P01 P06): (b) methods are for uncertificated securities only
#guard (deliveryOccurred {issuerRegistersPurchaser := true} == 0)

end CaliforniaLaw.COM.S8301
