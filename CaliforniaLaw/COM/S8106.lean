/-!
# Commercial Code § 8106

Status: **passed**

## The law

Stats. 2023, Ch. 210, Sec. 21 (SB 95, 2023-24 session). In force from 2024-01-01.

**P01** (a) A purchaser has “control” of a certificated security in bearer form if the certificated security is delivered to the purchaser.

**P02** (b) A purchaser has “control” of a certificated security in registered form if the certificated security is delivered to the purchaser, and either of the following applies:

**P03** (1) The certificate is endorsed to the purchaser or in blank by an effective endorsement.

**P04** (2) The certificate is registered in the name of the purchaser, upon original issue or registration of transfer by the issuer.

**P05** (c) A purchaser has “control” of an uncertificated security if either of the following applies:

**P06** (1) The uncertificated security is delivered to the purchaser; or

**P07** (2) The issuer has agreed that it will comply with instructions originated by the purchaser without further consent by the registered owner.

**P08** (d) A purchaser has “control” of a security entitlement if any of the following apply:

**P09** (1) The purchaser becomes the entitlement holder.

**P10** (2) The securities intermediary has agreed that it will comply with entitlement orders originated by the
purchaser without further consent by the entitlement holder.

**P11** (3) Another
person, other than the transferor to the purchaser of an interest in the security entitlement, satisfies either of the following conditions:

**P12** (A) The person has control of the security entitlement and acknowledges that it has control on behalf of the purchaser.

**P13** (B) The person obtains control of the security entitlement after having acknowledged that it will obtain control of the security entitlement on behalf of the purchaser.

**P14** (e) If an interest in a security entitlement is granted by the entitlement holder to the entitlement holder’s own securities intermediary, the securities intermediary has control.

**P15** (f) A purchaser who has satisfied the
requirements of subdivision (c) or (d) has control, even if the registered owner in the case of subdivision (c) or the entitlement holder in the case of subdivision (d) retains the right to make substitutions for the uncertificated security or security entitlement, to originate instructions or entitlement orders to the issuer or securities intermediary, or otherwise to deal with the uncertificated security or security entitlement.

**P16** (g) An issuer or a securities intermediary may not enter into an agreement of the kind described in paragraph (2) of subdivision (c) or paragraph (2) of subdivision (d) without the consent of the registered owner or entitlement holder, but an issuer or a securities intermediary is not required to enter into such an agreement even though the registered owner or entitlement holder so directs.

**P17** An issuer or
securities intermediary that has entered into such an agreement is not required to confirm the existence of the agreement to another party unless requested to do so by the registered owner or entitlement holder.

**P18** (h) A person that has control under this section is not required to acknowledge that it has control on behalf of a purchaser.

**P19** (i) If a person acknowledges that it has or will obtain control on behalf of a purchaser, unless the person otherwise agrees or law other than this division or Division 9 (commencing with Section 9101) otherwise provides, the person does not owe any duty to the purchaser and is not required to confirm the acknowledgment to any other person.
-/

/-!
## Choices made where the text is open

- P16: An issuer or intermediary may not enter an agreement (P07, P10) without the owner's or holder's consent. Does a missing consent mean there is no "control"? The header has no consent flag, so the agreement flags are taken as given. The header may be missing a consent fact.
- P14: The header folds "the purchaser is the holder's own intermediary" into one flag; modelled as giving control for a security entitlement.
- Whether grantedToOwnIntermediary (P14) gives control when the kind is not securityEntitlement is left out.
-/

namespace CaliforniaLaw.COM.S8106

/-- Kind of security or interest the purchaser is claiming control of (P01-P08). -/
inductive Kind where
  /-- Certificated security in bearer form (P01). -/
  | bearerCertificated
  /-- Certificated security in registered form (P02). -/
  | registeredCertificated
  /-- Uncertificated security (P05). -/
  | uncertificated
  /-- Security entitlement (P08). -/
  | securityEntitlement
  deriving DecidableEq, Repr

/-- Facts about whether a purchaser has "control" under COM 8106. -/
structure Case where
  /-- The kind of security or interest at issue. -/
  kind : Kind := Kind.bearerCertificated
  /-- True if the security is delivered to the purchaser (P01, P02, P06). -/
  delivered : Bool := false
  /-- True if the certificate is endorsed to the purchaser or in blank by an effective endorsement (P03). -/
  effectivelyEndorsed : Bool := false
  /-- True if the certificate is registered in the purchaser's name, upon original issue or registration of transfer by the issuer (P04). -/
  registeredInPurchaserName : Bool := false
  /-- True if the issuer has agreed to comply with instructions originated by the purchaser without further consent by the registered owner (P07). -/
  issuerAgreedToFollowPurchaser : Bool := false
  /-- True if the purchaser becomes the entitlement holder (P09). -/
  purchaserIsEntitlementHolder : Bool := false
  /-- True if the securities intermediary has agreed to comply with entitlement orders originated by the purchaser without further consent by the entitlement holder (P10). -/
  intermediaryAgreedToFollowPurchaser : Bool := false
  /-- True if another person, other than the transferor to the purchaser, has control of the security entitlement and acknowledges it has control on behalf of the purchaser (P11, P12). -/
  otherPersonHasControlAndAcknowledged : Bool := false
  /-- True if another person, other than the transferor to the purchaser, obtains control of the security entitlement after acknowledging it will obtain control on behalf of the purchaser (P11, P13). -/
  otherPersonObtainedControlAfterAcknowledging : Bool := false
  /-- True if the interest in the security entitlement was granted by the entitlement holder to the holder's own securities intermediary, and the purchaser is that intermediary (P14). -/
  grantedToOwnIntermediary : Bool := false
  deriving DecidableEq, Repr

/-- True if the purchaser has "control" under subdivisions (a)-(e) (P01-P14). Retained rights of the owner or holder to deal with the security do not defeat control (P15). Does NOT cover duties of acknowledging persons or issuer agreements' enforceability (P16-P19). -/
-- "(a) ... bearer form if the certificated security is delivered to the purchaser."
-- "(b) ... registered form if ... delivered ..., and either ... (1) endorsed to the purchaser
--  or in blank by an effective endorsement. (2) registered in the name of the purchaser"
-- "(c) ... uncertificated security if either ... (1) delivered ...; or (2) The issuer has agreed ..."
-- "(d) ... security entitlement if any of the following ..." (1) entitlement holder, (2) intermediary
--  agreed, (3) another person acknowledges (A) or (B); "(e) ... the securities intermediary has control."
-- "(f) ... retains the right to make substitutions ..." -- retained rights change nothing, so no input.
def hasControl (c : Case) : Bool :=
  match c.kind with
  | Kind.bearerCertificated => c.delivered
  | Kind.registeredCertificated =>
      c.delivered && (c.effectivelyEndorsed || c.registeredInPurchaserName)
  | Kind.uncertificated => c.delivered || c.issuerAgreedToFollowPurchaser
  | Kind.securityEntitlement =>
      c.purchaserIsEntitlementHolder || c.intermediaryAgreedToFollowPurchaser
        || c.otherPersonHasControlAndAcknowledged
        || c.otherPersonObtainedControlAfterAcknowledging
        || c.grantedToOwnIntermediary

#guard hasControl { kind := Kind.bearerCertificated, delivered := true }
#guard !hasControl { kind := Kind.bearerCertificated }
#guard !hasControl { kind := Kind.bearerCertificated, issuerAgreedToFollowPurchaser := true, effectivelyEndorsed := true }
#guard !hasControl { kind := Kind.registeredCertificated, delivered := true }
#guard hasControl { kind := Kind.registeredCertificated, delivered := true, effectivelyEndorsed := true }
#guard hasControl { kind := Kind.registeredCertificated, delivered := true, registeredInPurchaserName := true }
#guard !hasControl { kind := Kind.registeredCertificated, effectivelyEndorsed := true, registeredInPurchaserName := true }
#guard hasControl { kind := Kind.uncertificated, delivered := true }
#guard hasControl { kind := Kind.uncertificated, issuerAgreedToFollowPurchaser := true }
#guard !hasControl { kind := Kind.uncertificated, effectivelyEndorsed := true, intermediaryAgreedToFollowPurchaser := true }
#guard hasControl { kind := Kind.securityEntitlement, purchaserIsEntitlementHolder := true }
#guard hasControl { kind := Kind.securityEntitlement, intermediaryAgreedToFollowPurchaser := true }
#guard hasControl { kind := Kind.securityEntitlement, otherPersonHasControlAndAcknowledged := true }
#guard hasControl { kind := Kind.securityEntitlement, otherPersonObtainedControlAfterAcknowledging := true }
#guard hasControl { kind := Kind.securityEntitlement, grantedToOwnIntermediary := true }
#guard !hasControl { kind := Kind.securityEntitlement, delivered := true, issuerAgreedToFollowPurchaser := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- bearer delivered (P01): delivery suffices for bearer form
#guard (hasControl { kind := Kind.bearerCertificated, delivered := true } == true)

-- bearer not delivered (P01): no delivery
#guard (hasControl { kind := Kind.bearerCertificated, delivered := false } == false)

-- bearer not delivered, issuer agreement (P01 P05): issuer agreement route is for uncertificated securities only
#guard (hasControl { kind := Kind.bearerCertificated, delivered := false, issuerAgreedToFollowPurchaser := true } == false)

-- registered delivered only (P02): needs endorsement or registration as well
#guard (hasControl { kind := Kind.registeredCertificated, delivered := true } == false)

-- registered delivered and endorsed (P02 P03): delivery plus effective endorsement
#guard (hasControl { kind := Kind.registeredCertificated, delivered := true, effectivelyEndorsed := true } == true)

-- registered delivered and in purchaser's name (P02 P04): delivery plus registration
#guard (hasControl { kind := Kind.registeredCertificated, delivered := true, registeredInPurchaserName := true } == true)

-- registered endorsed and in name but not delivered (P02): delivery is required
#guard (hasControl { kind := Kind.registeredCertificated, delivered := false, effectivelyEndorsed := true, registeredInPurchaserName := true } == false)

-- uncertificated delivered (P05 P06): delivery
#guard (hasControl { kind := Kind.uncertificated, delivered := true } == true)

-- uncertificated issuer agreed (P05 P07): issuer agreement
#guard (hasControl { kind := Kind.uncertificated, issuerAgreedToFollowPurchaser := true } == true)

-- uncertificated neither (P05): neither delivery nor agreement
#guard (hasControl { kind := Kind.uncertificated, effectivelyEndorsed := true, registeredInPurchaserName := true } == false)

-- entitlement holder (P08 P09): purchaser becomes entitlement holder
#guard (hasControl { kind := Kind.securityEntitlement, purchaserIsEntitlementHolder := true } == true)

-- intermediary agreed (P08 P10): intermediary agreement
#guard (hasControl { kind := Kind.securityEntitlement, intermediaryAgreedToFollowPurchaser := true } == true)

-- other person has control and acknowledged (P11 P12): (d)(3)(A)
#guard (hasControl { kind := Kind.securityEntitlement, otherPersonHasControlAndAcknowledged := true } == true)

-- other person obtained control after acknowledging (P11 P13): (d)(3)(B)
#guard (hasControl { kind := Kind.securityEntitlement, otherPersonObtainedControlAfterAcknowledging := true } == true)

-- granted to own intermediary (P14): intermediary has control under (e)
#guard (hasControl { kind := Kind.securityEntitlement, grantedToOwnIntermediary := true } == true)

-- entitlement nothing (P08): no route met
#guard (hasControl { kind := Kind.securityEntitlement } == false)

-- entitlement delivered only (P08): delivery and issuer agreement are not routes for entitlements
#guard (hasControl { kind := Kind.securityEntitlement, delivered := true, issuerAgreedToFollowPurchaser := true } == false)

-- uncertificated delivered and agreed (P05 P06 P07): either suffices
#guard (hasControl { kind := Kind.uncertificated, delivered := true, issuerAgreedToFollowPurchaser := true } == true)

end CaliforniaLaw.COM.S8106
