/-!
# Commercial Code § 8304

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) An endorsement may be in blank or special.

**P02** An endorsement in blank includes an endorsement to bearer.

**P03** A special endorsement specifies to whom a security is to be transferred or who has power to transfer it.

**P04** A holder may convert a blank endorsement to a special endorsement.

**P05** (b) An endorsement purporting to be only of part of a security certificate representing units intended by the issuer to be separately transferable is effective to the extent of the endorsement.

**P06** (c) An endorsement, whether special or in blank, does not constitute a transfer until delivery of the certificate on which it appears or, if the endorsement is on a separate document, until delivery of both the document and the certificate.

**P07** (d) If a security certificate in registered form has been delivered to a purchaser without a necessary endorsement, the purchaser may become a protected purchaser only when the
endorsement is supplied.

**P08** However, against a transferor, a transfer is complete upon delivery and the purchaser has a specifically enforceable right to have any necessary endorsement supplied.

**P09** (e) An endorsement of a security certificate in bearer form may give notice of an adverse claim to the certificate, but it does not otherwise affect a right to registration that the holder possesses.

**P10** (f) Unless otherwise agreed, a person making an endorsement assumes only the obligations provided in Section 8108 and not an obligation that the security will be honored by the issuer.
-/

/-!
## Choices made where the text is open

- purchaserMayBeProtected returns false outside the "registered form, delivered without a necessary endorsement" situation. The section only restricts that situation; should other cases return true (not barred by this section)?
- transferCompleteAgainstTransferor treats delivery as already included in deliveredWithoutNecessaryEndorsement and ignores certificateDelivered. Should certificateDelivered also be required?
- Partial endorsement (P05): when the units are not intended to be separately transferable I return 0, though the section only says it is effective "to the extent of the endorsement" in the other case, not that it is void here.
- "Necessary endorsement" is a given fact; what makes an endorsement necessary is left to other law.
- Partial endorsement where the units are not intended to be separately transferable: P05 does not say it is ineffective, only that it is effective in the separately-transferable case.
- purchaserMayBeProtected / transferCompleteAgainstTransferor when the certificate is not in registered form or was not delivered without a necessary endorsement: P07-P08 are silent.
-/

/-!
## Points a checker marked as unclear or missing

- purchaserMayBeProtected returns false outside the P07 situation (for example, a certificate delivered already properly endorsed, or a bearer certificate). P07 only restricts that one situation, so the section is silent elsewhere. The doc comment says false means 'the section gives no permission there', which is a fair scoping choice.
- unitsEffectivelyEndorsed returns 0 when the units are not intended to be separately transferable. P05 says nothing about that case, so 0 means 'not made effective by this section' rather than a decision that the endorsement is ineffective.
-/

namespace CaliforniaLaw.COM.S8304

/-- Form of an endorsement (P01-P03). -/
inductive EndorsementKind where
  /-- Endorsement in blank, including to bearer (P02). -/
  | blank
  /-- Special endorsement specifying to whom the security is to be transferred or who has power to transfer it (P03). -/
  | special
  deriving DecidableEq, Repr

/-- Facts about one endorsed security certificate (COM 8304). -/
structure Case where
  /-- The kind of endorsement (P01-P03). -/
  kind : EndorsementKind := EndorsementKind.blank
  /-- The endorsement is on a separate document rather than on the certificate itself (P06). -/
  endorsementOnSeparateDocument : Bool := false
  /-- The certificate has been delivered (P06). -/
  certificateDelivered : Bool := false
  /-- The separate endorsement document has been delivered (P06). Irrelevant if the endorsement is on the certificate. -/
  endorsementDocumentDelivered : Bool := false
  /-- The certificate is in registered form (P07). -/
  registeredForm : Bool := false
  /-- The certificate was delivered to a purchaser without a necessary endorsement (P07). -/
  deliveredWithoutNecessaryEndorsement : Bool := false
  /-- The necessary endorsement has since been supplied (P07). -/
  necessaryEndorsementSupplied : Bool := false
  /-- The issuer intended the units represented by the certificate to be separately transferable (P05). -/
  unitsSeparatelyTransferable : Bool := false
  /-- Number of units the endorsement purports to cover when it covers only part of the certificate (P05). -/
  unitsEndorsed : Nat := 0
  deriving DecidableEq, Repr

/-- True if the endorsement constitutes a transfer: the certificate has been delivered and, if the endorsement is on a separate document, that document has been delivered too (P06). -/
-- "(c) An endorsement, whether special or in blank, does not constitute a transfer until delivery
-- of the certificate on which it appears or, if the endorsement is on a separate document, until
-- delivery of both the document and the certificate."
def endorsementIsTransfer (c : Case) : Bool :=
  c.certificateDelivered && (if c.endorsementOnSeparateDocument then c.endorsementDocumentDelivered else true)

/-- True if a purchaser who received a registered-form certificate without a necessary endorsement may become a protected purchaser: only once the endorsement is supplied (P07). Does NOT cover other requirements for protected-purchaser status. -/
-- "(d) If a security certificate in registered form has been delivered to a purchaser without a
-- necessary endorsement, the purchaser may become a protected purchaser only when the
-- endorsement is supplied."
-- Reading: outside that situation the function returns false (the section gives no permission there).
def purchaserMayBeProtected (c : Case) : Bool :=
  c.registeredForm && c.deliveredWithoutNecessaryEndorsement && c.necessaryEndorsementSupplied

/-- True if, as against the transferor, the transfer is complete on delivery of a registered-form certificate delivered without a necessary endorsement (P08). -/
-- "However, against a transferor, a transfer is complete upon delivery and the purchaser has a
-- specifically enforceable right to have any necessary endorsement supplied."
-- Reading: delivery is already part of deliveredWithoutNecessaryEndorsement.
def transferCompleteAgainstTransferor (c : Case) : Bool :=
  c.registeredForm && c.deliveredWithoutNecessaryEndorsement

/-- Number of units to which a partial endorsement is effective (P05): `unitsEndorsed` if the units are intended by the issuer to be separately transferable, otherwise 0 (the section makes it effective only in that case). -/
-- "(b) An endorsement purporting to be only of part of a security certificate representing units
-- intended by the issuer to be separately transferable is effective to the extent of the
-- endorsement."
def unitsEffectivelyEndorsed (c : Case) : Nat :=
  if c.unitsSeparatelyTransferable then c.unitsEndorsed else 0

-- Tests
#guard endorsementIsTransfer { certificateDelivered := true }
#guard !endorsementIsTransfer {}
#guard !endorsementIsTransfer { endorsementOnSeparateDocument := true, certificateDelivered := true }
#guard !endorsementIsTransfer { endorsementOnSeparateDocument := true, endorsementDocumentDelivered := true }
#guard endorsementIsTransfer { endorsementOnSeparateDocument := true, certificateDelivered := true,
                               endorsementDocumentDelivered := true }
#guard endorsementIsTransfer { kind := EndorsementKind.special, certificateDelivered := true }
#guard purchaserMayBeProtected { registeredForm := true, deliveredWithoutNecessaryEndorsement := true,
                                 necessaryEndorsementSupplied := true }
#guard !purchaserMayBeProtected { registeredForm := true, deliveredWithoutNecessaryEndorsement := true }
#guard transferCompleteAgainstTransferor { registeredForm := true, deliveredWithoutNecessaryEndorsement := true }
#guard !transferCompleteAgainstTransferor { deliveredWithoutNecessaryEndorsement := true }
#guard unitsEffectivelyEndorsed { unitsSeparatelyTransferable := true, unitsEndorsed := 5 } == 5
#guard unitsEffectivelyEndorsed { unitsEndorsed := 5 } == 0
#guard unitsEffectivelyEndorsed { unitsSeparatelyTransferable := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- on certificate, delivered (P06): delivery of certificate
#guard (endorsementIsTransfer {certificateDelivered := true} == true)

-- on certificate, not delivered (P06): no transfer until delivery
#guard (endorsementIsTransfer {} == false)

-- special endorsement not delivered (P06): special or blank alike
#guard (endorsementIsTransfer {kind := EndorsementKind.special} == false)

-- separate document, both delivered (P06): both delivered
#guard (endorsementIsTransfer {kind := EndorsementKind.special, endorsementOnSeparateDocument := true, certificateDelivered := true, endorsementDocumentDelivered := true} == true)

-- separate document, only certificate (P06): document also needed
#guard (endorsementIsTransfer {endorsementOnSeparateDocument := true, certificateDelivered := true} == false)

-- separate document, only document (P06): certificate also needed
#guard (endorsementIsTransfer {endorsementOnSeparateDocument := true, endorsementDocumentDelivered := true} == false)

-- protected after supplied (P07): endorsement supplied
#guard (purchaserMayBeProtected {registeredForm := true, certificateDelivered := true, deliveredWithoutNecessaryEndorsement := true, necessaryEndorsementSupplied := true} == true)

-- not protected before supplied (P07): only when supplied
#guard (purchaserMayBeProtected {registeredForm := true, certificateDelivered := true, deliveredWithoutNecessaryEndorsement := true} == false)

-- complete against transferor, not supplied (P08): complete upon delivery
#guard (transferCompleteAgainstTransferor {registeredForm := true, certificateDelivered := true, deliveredWithoutNecessaryEndorsement := true} == true)

-- complete against transferor, supplied (P08): complete upon delivery
#guard (transferCompleteAgainstTransferor {registeredForm := true, certificateDelivered := true, deliveredWithoutNecessaryEndorsement := true, necessaryEndorsementSupplied := true} == true)

-- partial endorsement separately transferable (P05): effective to extent of endorsement
#guard (unitsEffectivelyEndorsed {unitsSeparatelyTransferable := true, unitsEndorsed := 40} == 40)

-- partial endorsement zero units (P05): extent is zero
#guard (unitsEffectivelyEndorsed {unitsSeparatelyTransferable := true, unitsEndorsed := 0} == 0)

end CaliforniaLaw.COM.S8304
