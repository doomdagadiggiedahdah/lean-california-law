/-!
# Commercial Code § 8112

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) The interest of a debtor in a certificated security may be reached by a creditor only by actual seizure of the security certificate by the officer making the attachment or levy, except as otherwise provided in subdivision (d).

**P02** However, a certificated security for which the certificate has been surrendered to the issuer may be reached by a creditor by legal process upon the issuer.

**P03** (b) The interest of a debtor in an uncertificated security may be reached by a creditor only by legal process upon the issuer at its chief executive office in the United States, except as otherwise provided in subdivision (d).

**P04** (c) The interest of a debtor in a security entitlement may be reached by a creditor only by legal process upon the securities intermediary with whom the debtor’s securities account is maintained, except as otherwise provided in subdivision (d).

**P05** (d) The interest of a debtor in a
certificated security for which the certificate is in the possession of a secured party, or in an uncertificated security registered in the name of a secured party, or a security entitlement maintained in the name of a secured party, may be reached by a creditor by legal process upon the secured party.

**P06** (e) A creditor whose debtor is the owner of a certificated security, uncertificated security, or security entitlement is entitled to aid from a court of competent jurisdiction, by injunction or otherwise, in reaching the certificated security, uncertificated security, or security entitlement or in satisfying the claim by means allowed at law or in equity in regard to property that cannot readily be reached by other legal process.
-/

/-!
## Choices made where the text is open

- If a certificate is both surrendered to the issuer and held by a secured party, which rule wins? The secured-party rule in (d) was chosen.
- Subdivision (e) court aid (injunction or otherwise) is not modelled; whether property "cannot readily be reached by other legal process" is for the court.
- A certificated security flagged both as surrendered to the issuer and as held by a secured party: the facts conflict and the section does not rank P02 against P05.
-/

/-!
## Points a checker marked as unclear or missing

- the code returns a single method. When (d) applies to a certificated security, the words are 'may be reached ... by legal process upon the secured party'. They don't clearly say whether seizure remains available as well. The code treats (d) as replacing the default method, which is a fair reading of 'only ... except as otherwise provided in (d)'.
- P02 allows legal process on the issuer once the certificate has been surrendered. It doesn't say 'only', so seizure might still be possible. The model returns processOnIssuer alone.
- the court-aid remedy in (e) (P06) isn't modeled at all. It is always available to a creditor whose debtor owns the security.
-/

namespace CaliforniaLaw.COM.S8112

/-- The form of the debtor's interest (P01, P03, P04). -/
inductive InterestKind where
  /-- A certificated security (P01). -/
  | certificated
  /-- An uncertificated security (P03). -/
  | uncertificated
  /-- A security entitlement (P04). -/
  | securityEntitlement
  deriving DecidableEq, Repr

/-- Facts about the debtor's interest. -/
structure Case where
  /-- Kind of interest the debtor holds (P01, P03, P04). -/
  kind : InterestKind := .certificated
  /-- For a certificated security: the certificate has been surrendered to the issuer (P02). -/
  certificateSurrenderedToIssuer : Bool := false
  /-- For a certificated security: the certificate is in the possession of a secured party (P05). -/
  certificateHeldBySecuredParty : Bool := false
  /-- For an uncertificated security: it is registered in the name of a secured party (P05). -/
  registeredInSecuredPartyName : Bool := false
  /-- For a security entitlement: it is maintained in the name of a secured party (P05). -/
  entitlementInSecuredPartyName : Bool := false
  deriving DecidableEq, Repr

/-- The way a creditor may reach the interest. -/
inductive ReachMethod where
  /-- Actual seizure of the certificate by the officer making the attachment or levy (P01). -/
  | seizeCertificate
  /-- Legal process upon the issuer (P02). -/
  | processOnIssuer
  /-- Legal process upon the issuer at its chief executive office in the United States (P03). -/
  | processOnIssuerChiefExecOffice
  /-- Legal process upon the securities intermediary with whom the securities account is maintained (P04). -/
  | processOnIntermediary
  /-- Legal process upon the secured party (P05). -/
  | processOnSecuredParty
  deriving DecidableEq, Repr

/-- The single method by which the creditor may reach the debtor's interest under subdivisions (a)-(d)
(P01-P05). Does NOT cover the court-aid remedy in subdivision (e) (P06). -/
-- (a) "only by actual seizure of the security certificate ... except as otherwise provided in subdivision (d)."
-- "However, a certificated security for which the certificate has been surrendered to the issuer may be
-- reached by a creditor by legal process upon the issuer."
-- (b) "uncertificated security ... only by legal process upon the issuer at its chief executive office
-- in the United States, except as otherwise provided in subdivision (d)."
-- (c) "security entitlement ... only by legal process upon the securities intermediary ... except as
-- otherwise provided in subdivision (d)."
-- (d) "certificated security for which the certificate is in the possession of a secured party, or ...
-- uncertificated security registered in the name of a secured party, or a security entitlement
-- maintained in the name of a secured party, may be reached ... by legal process upon the secured party."
-- Reading: (d) is checked first because the others yield to it. If a certificate were both surrendered
-- and held by a secured party (unlikely), the secured party rule wins (see the open points above).
def reachMethod (c : Case) : ReachMethod :=
  match c.kind with
  | InterestKind.certificated =>
    if c.certificateHeldBySecuredParty then ReachMethod.processOnSecuredParty
    else if c.certificateSurrenderedToIssuer then ReachMethod.processOnIssuer
    else ReachMethod.seizeCertificate
  | InterestKind.uncertificated =>
    if c.registeredInSecuredPartyName then ReachMethod.processOnSecuredParty
    else ReachMethod.processOnIssuerChiefExecOffice
  | InterestKind.securityEntitlement =>
    if c.entitlementInSecuredPartyName then ReachMethod.processOnSecuredParty
    else ReachMethod.processOnIntermediary

#guard reachMethod {} = ReachMethod.seizeCertificate
#guard reachMethod { certificateSurrenderedToIssuer := true } = ReachMethod.processOnIssuer
#guard reachMethod { certificateHeldBySecuredParty := true } = ReachMethod.processOnSecuredParty
#guard reachMethod { kind := InterestKind.uncertificated } = ReachMethod.processOnIssuerChiefExecOffice
#guard reachMethod { kind := InterestKind.uncertificated, registeredInSecuredPartyName := true } = ReachMethod.processOnSecuredParty
#guard reachMethod { kind := InterestKind.securityEntitlement } = ReachMethod.processOnIntermediary
#guard reachMethod { kind := InterestKind.securityEntitlement, entitlementInSecuredPartyName := true } = ReachMethod.processOnSecuredParty
#guard reachMethod { kind := InterestKind.uncertificated, certificateHeldBySecuredParty := true } = ReachMethod.processOnIssuerChiefExecOffice

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain certificated (P01): certificated security reached only by actual seizure of the certificate
#guard (reachMethod {kind := .certificated} == ReachMethod.seizeCertificate)

-- certificate surrendered to issuer (P02): surrendered certificate: legal process upon the issuer
#guard (reachMethod {kind := .certificated, certificateSurrenderedToIssuer := true} == ReachMethod.processOnIssuer)

-- certificate held by secured party (P01 P05): subdivision (d) exception: process upon the secured party
#guard (reachMethod {kind := .certificated, certificateHeldBySecuredParty := true} == ReachMethod.processOnSecuredParty)

-- plain uncertificated (P03): process upon issuer at its chief executive office in the US
#guard (reachMethod {kind := .uncertificated} == ReachMethod.processOnIssuerChiefExecOffice)

-- uncertificated registered to secured party (P03 P05): subdivision (d) exception
#guard (reachMethod {kind := .uncertificated, registeredInSecuredPartyName := true} == ReachMethod.processOnSecuredParty)

-- plain security entitlement (P04): process upon the securities intermediary
#guard (reachMethod {kind := .securityEntitlement} == ReachMethod.processOnIntermediary)

-- entitlement in secured party name (P04 P05): subdivision (d) exception
#guard (reachMethod {kind := .securityEntitlement, entitlementInSecuredPartyName := true} == ReachMethod.processOnSecuredParty)

-- uncertificated, certificate-held flag irrelevant (P03 P05): (d) for uncertificated requires registration in secured party's name, not certificate possession
#guard (reachMethod {kind := .uncertificated, certificateHeldBySecuredParty := true} == ReachMethod.processOnIssuerChiefExecOffice)

-- uncertificated, surrender flag irrelevant (P02 P03): P02 applies only to certificated securities
#guard (reachMethod {kind := .uncertificated, certificateSurrenderedToIssuer := true} == ReachMethod.processOnIssuerChiefExecOffice)

-- entitlement, registration flag irrelevant (P04 P05): (d) for entitlements requires the entitlement maintained in secured party's name
#guard (reachMethod {kind := .securityEntitlement, registeredInSecuredPartyName := true} == ReachMethod.processOnIntermediary)

-- entitlement, certificate flag irrelevant (P04 P05): certificate possession applies only to certificated securities
#guard (reachMethod {kind := .securityEntitlement, certificateHeldBySecuredParty := true} == ReachMethod.processOnIntermediary)

-- certificated, entitlement flag irrelevant (P01 P05): (d) for certificated requires certificate in secured party's possession
#guard (reachMethod {kind := .certificated, entitlementInSecuredPartyName := true} == ReachMethod.seizeCertificate)

-- certificated, registration flag irrelevant (P01 P05): registration in secured party name applies to uncertificated securities
#guard (reachMethod {kind := .certificated, registeredInSecuredPartyName := true} == ReachMethod.seizeCertificate)

end CaliforniaLaw.COM.S8112
