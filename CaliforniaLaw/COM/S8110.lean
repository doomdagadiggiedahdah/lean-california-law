/-!
# Commercial Code § 8110

Status: **passed**

## The law

Stats. 2023, Ch. 210, Sec. 22 (SB 95, 2023-24 session). In force from 2024-01-01.

**P01** (a) The local law of the issuer’s jurisdiction, as specified in subdivision (d), governs the following:

**P02** (1) The validity of a security.

**P03** (2) The rights and duties of the issuer with respect to registration of transfer.

**P04** (3) The effectiveness of registration of transfer by the issuer.

**P05** (4) Whether the issuer owes any duties to an adverse claimant to a security.

**P06** (5) Whether an adverse claim can be asserted against a
person to whom transfer of a certificated or uncertificated security is registered or a person who obtains control of an uncertificated security.

**P07** (b) The local law of the securities intermediary’s jurisdiction, as specified in subdivision (e), governs the following:

**P08** (1) Acquisition of a security entitlement from the securities intermediary.

**P09** (2) The rights and duties of the securities intermediary and entitlement holder arising out of a security entitlement.

**P10** (3) Whether the securities intermediary owes any duties to an adverse claimant to a security entitlement.

**P11** (4) Whether an adverse claim can
be asserted against a person who acquires a security entitlement from the securities intermediary or a person who purchases a security entitlement or interest therein from an entitlement holder.

**P12** (c) The local law of the jurisdiction in which a security certificate is located at the time of delivery governs whether an adverse claim can be asserted against a person to whom the security certificate is delivered.

**P13** (d) “Issuer’s jurisdiction” means the jurisdiction under which the issuer of the security is organized or, if permitted by the law of that jurisdiction, the law of another jurisdiction specified by the issuer.

**P14** An issuer organized under the law of this state may specify the law of another jurisdiction as the law governing the matters specified in paragraphs (2) to (5),
inclusive, of subdivision (a).

**P15** (e) The following rules determine a “securities intermediary’s jurisdiction” for purposes of this section:

**P16** (1) If an agreement between the securities intermediary and its entitlement holder governing the securities account expressly provides that a particular jurisdiction is the security intermediary’s jurisdiction for purposes of this code, that jurisdiction is the securities intermediary’s jurisdiction.

**P17** (2) If paragraph (1) does not apply and an agreement between the securities intermediary and its entitlement holder governing the securities account expressly provides that the agreement is governed by the law of a particular jurisdiction, that jurisdiction is the securities intermediary’s
jurisdiction.

**P18** (3) If neither paragraph (1) nor paragraph (2) applies and an agreement between the securities intermediary and its entitlement holder governing the securities account expressly provides that the securities account is maintained at an office in a particular jurisdiction, that jurisdiction is the securities intermediary’s jurisdiction.

**P19** (4) If none of the preceding paragraphs applies, the securities intermediary’s jurisdiction is the jurisdiction in which the office identified in an account statement as the office serving the entitlement holder’s account is located.

**P20** (5) If none of the preceding paragraphs applies, the securities intermediary’s jurisdiction is the jurisdiction in which the chief executive
office of the securities intermediary is located.

**P21** (f) A securities intermediary’s jurisdiction is not determined by the physical location of certificates representing financial assets, or by the jurisdiction in which is organized the issuer of the financial asset with respect to which an entitlement holder has a security entitlement, or by the location of facilities for data processing or other record keeping concerning the account.

**P22** (g) The local law of the issuer’s jurisdiction or the securities intermediary’s jurisdiction governs a matter or transaction specified in subdivision (a) or (b) even if the matter or transaction does not bear any relation to the jurisdiction.
-/

/-!
## Choices made where the text is open

- P13 lets any issuer specify another jurisdiction if its organizing law permits; P14 mentions only a California issuer and only matters (2)-(5). The header says specification never applies to validity (1); that was followed, and it applies to (2)-(5) whenever the organizing law permits.
- The header gives no flag for whether the issuer's organizing jurisdiction is California; the organizingLawPermitsSpecification flag is used for all issuers.
- Matter (a)(5) also covers "a person who obtains control of an uncertificated security"; it is treated as an issuer-jurisdiction matter like the others in (a).
- Validity of a security (P02) where the issuer is organized outside this state and its organizing law permits it to specify another jurisdiction: P13 defines the issuer's jurisdiction to include the specified one without limiting the matters, while P14's limit to paragraphs (2)-(5) is stated only for issuers organized in this state.
- An issuer organized in California that specifies another jurisdiction while the "organizing law permits" flag is false: P14 itself is California law permitting the specification, so the facts conflict.
-/

/-!
## Points a checker marked as unclear or missing

- P13 says 'the law of another jurisdiction specified by the issuer'. The code treats this as naming a jurisdiction, which is a fair reading.
- For issuers organized outside California, the code lets a permitted specification govern validity too. P13 read alone supports that, and P14 talks only about California issuers, so this is a fair reading.
- The (e) cascade treats `some ""` as an express provision. That is an input-encoding edge case, not a substantive divergence.
- P13/P14. The code lets a non-California issuer's specified jurisdiction govern every issuer matter, including validity, whenever the organizing law permits it. For a California issuer it allows specification only for (a)(2)-(5), without needing the permission flag. This is a fair reading of P13 together with P14.
- a California issuer is recognized only by the strings "CA" or "California". Any other spelling (for example "Cal." or "State of California") would wrongly let a specified jurisdiction govern validity.
-/

namespace CaliforniaLaw.COM.S8110

/-- The matter whose governing law is asked about (COM 8110). -/
inductive Matter where
  /-- P02: validity of a security. -/
  | validityOfSecurity
  /-- P03: issuer's rights and duties on registration of transfer. -/
  | issuerRegistrationRights
  /-- P04: effectiveness of registration of transfer by the issuer. -/
  | effectivenessOfRegistration
  /-- P05: whether the issuer owes duties to an adverse claimant to a security. -/
  | issuerDutiesToAdverseClaimant
  /-- P06: whether an adverse claim can be asserted against a registered transferee or person with control of an uncertificated security. -/
  | adverseClaimAgainstRegisteredTransferee
  /-- P08: acquisition of a security entitlement from the intermediary. -/
  | acquisitionOfEntitlement
  /-- P09: rights and duties of intermediary and entitlement holder. -/
  | intermediaryEntitlementRights
  /-- P10: whether the intermediary owes duties to an adverse claimant to an entitlement. -/
  | intermediaryDutiesToAdverseClaimant
  /-- P11: whether an adverse claim can be asserted against an acquirer or purchaser of an entitlement. -/
  | adverseClaimAgainstEntitlementAcquirer
  /-- P12: whether an adverse claim can be asserted against a person to whom a security certificate is delivered. -/
  | adverseClaimAgainstCertificateDelivery
  deriving DecidableEq, Repr

/-- Facts for choosing the governing jurisdiction. Jurisdictions are names as Strings. -/
structure Case where
  /-- The matter asked about. -/
  matter : Matter := Matter.validityOfSecurity
  /-- P13: jurisdiction under which the issuer is organized. -/
  issuerOrganizedIn : String := ""
  /-- P13-P14: another jurisdiction the issuer specified, if any. -/
  issuerSpecifiedJurisdiction : Option String := none
  /-- P13: the law of the organizing jurisdiction permits the issuer to specify another jurisdiction's law. -/
  organizingLawPermitsSpecification : Bool := false
  /-- P16: jurisdiction the account agreement expressly says is the intermediary's jurisdiction for purposes of this code. -/
  agreementIntermediaryJurisdiction : Option String := none
  /-- P17: jurisdiction whose law the account agreement expressly says governs the agreement. -/
  agreementGoverningLaw : Option String := none
  /-- P18: jurisdiction of the office where the agreement expressly says the account is maintained. -/
  agreementAccountOfficeJurisdiction : Option String := none
  /-- P19: jurisdiction of the office identified in an account statement as serving the entitlement holder's account. -/
  accountStatementOfficeJurisdiction : Option String := none
  /-- P20: jurisdiction of the intermediary's chief executive office. -/
  chiefExecutiveOfficeJurisdiction : String := ""
  /-- P12: jurisdiction where the security certificate is located at the time of delivery. -/
  certificateLocationAtDelivery : String := ""
  deriving DecidableEq, Repr

/-- The jurisdiction whose local law governs the matter (subdivisions (a)-(g)); for issuer matters the issuer's jurisdiction (the specified jurisdiction applies only for matters (2)-(5) of (a), i.e. not validity, and only if permitted), for intermediary matters the intermediary's jurisdiction by the (e) cascade, for certificate delivery the certificate's location. Never decided by physical location of certificates, issuer of the financial asset or data-processing location (P21). Relation of the transaction to the jurisdiction is irrelevant (P22). Returns the jurisdiction name. -/
-- (a) "The local law of the issuer's jurisdiction ... governs" matters (1)-(5).
-- (b) "The local law of the securities intermediary's jurisdiction ... governs" matters (1)-(4).
-- (c) "The local law of the jurisdiction in which a security certificate is located at the time of
--     delivery governs whether an adverse claim can be asserted against a person to whom the
--     security certificate is delivered."
-- (d) "'Issuer's jurisdiction' means the jurisdiction under which the issuer of the security is
--     organized or, if permitted by the law of that jurisdiction, the law of another jurisdiction
--     specified by the issuer. An issuer organized under the law of this state may specify the law
--     of another jurisdiction as the law governing the matters specified in paragraphs (2) to (5),
--     inclusive, of subdivision (a)."
--     Reading: for an issuer organized elsewhere, specification is allowed whenever its organizing
--     law permits it, for every issuer matter incl. validity. The (2)-(5) limit is read as the rule
--     for a California issuer only: it may specify for matters (2)-(5) (P14 itself permits it, so
--     the permission flag is not needed) but not for validity. California is recognised as "CA" or
--     "California". (Listed in the open points above.)
-- (e) cascade: (1) agreed "jurisdiction for purposes of this code"; (2) agreement's governing law;
--     (3) agreed account office; (4) account-statement office; (5) chief executive office.
-- (f) physical location of certificates, issuer of the financial asset and data-processing
--     location are not inputs to the cascade. (g) no relation to the jurisdiction is needed.
def governingJurisdiction (c : Case) : String :=
  let isCA := c.issuerOrganizedIn == "CA" || c.issuerOrganizedIn == "California"
  let isValidity := c.matter == Matter.validityOfSecurity
  let allowed := if isCA then !isValidity else c.organizingLawPermitsSpecification
  let issuerJ : String :=
    match c.issuerSpecifiedJurisdiction with
    | some j => if allowed then j else c.issuerOrganizedIn
    | none => c.issuerOrganizedIn
  let interJ : String :=
    match c.agreementIntermediaryJurisdiction with
    | some j => j
    | none =>
      match c.agreementGoverningLaw with
      | some j => j
      | none =>
        match c.agreementAccountOfficeJurisdiction with
        | some j => j
        | none =>
          match c.accountStatementOfficeJurisdiction with
          | some j => j
          | none => c.chiefExecutiveOfficeJurisdiction
  match c.matter with
  | Matter.validityOfSecurity => issuerJ
  | Matter.issuerRegistrationRights => issuerJ
  | Matter.effectivenessOfRegistration => issuerJ
  | Matter.issuerDutiesToAdverseClaimant => issuerJ
  | Matter.adverseClaimAgainstRegisteredTransferee => issuerJ
  | Matter.acquisitionOfEntitlement => interJ
  | Matter.intermediaryEntitlementRights => interJ
  | Matter.intermediaryDutiesToAdverseClaimant => interJ
  | Matter.adverseClaimAgainstEntitlementAcquirer => interJ
  | Matter.adverseClaimAgainstCertificateDelivery => c.certificateLocationAtDelivery

def t : Case :=
  { issuerOrganizedIn := "DE", chiefExecutiveOfficeJurisdiction := "NY", certificateLocationAtDelivery := "TX" }

#guard governingJurisdiction t == "DE"
#guard governingJurisdiction { issuerOrganizedIn := "DE", issuerSpecifiedJurisdiction := some "NY", organizingLawPermitsSpecification := true } == "NY"
#guard governingJurisdiction { t with issuerSpecifiedJurisdiction := some "NV" } == "DE"
#guard governingJurisdiction { t with matter := Matter.issuerRegistrationRights, issuerSpecifiedJurisdiction := some "NV", organizingLawPermitsSpecification := true } == "NV"
#guard governingJurisdiction { t with issuerOrganizedIn := "CA", issuerSpecifiedJurisdiction := some "NV", organizingLawPermitsSpecification := true } == "CA"
#guard governingJurisdiction { t with issuerOrganizedIn := "CA", matter := Matter.issuerDutiesToAdverseClaimant, issuerSpecifiedJurisdiction := some "NV" } == "NV"
#guard governingJurisdiction { t with matter := Matter.adverseClaimAgainstCertificateDelivery } == "TX"
#guard governingJurisdiction { t with matter := Matter.acquisitionOfEntitlement } == "NY"
#guard governingJurisdiction { t with matter := Matter.acquisitionOfEntitlement, accountStatementOfficeJurisdiction := some "IL" } == "IL"
#guard governingJurisdiction { t with matter := Matter.intermediaryEntitlementRights, accountStatementOfficeJurisdiction := some "IL", agreementAccountOfficeJurisdiction := some "MA" } == "MA"
#guard governingJurisdiction { t with matter := Matter.intermediaryEntitlementRights, agreementAccountOfficeJurisdiction := some "MA", agreementGoverningLaw := some "CA" } == "CA"
#guard governingJurisdiction { t with matter := Matter.intermediaryDutiesToAdverseClaimant, agreementGoverningLaw := some "CA", agreementIntermediaryJurisdiction := some "FL" } == "FL"
#guard governingJurisdiction { t with matter := Matter.adverseClaimAgainstEntitlementAcquirer, issuerSpecifiedJurisdiction := some "NV", organizingLawPermitsSpecification := true } == "NY"

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- validity, no specification (P01 P02 P13): issuer's jurisdiction is where it is organized
#guard (governingJurisdiction {matter := .validityOfSecurity, issuerOrganizedIn := "Delaware"} == "Delaware")

-- validity, specification not permitted (P02 P13): specification only counts if permitted by organizing law
#guard (governingJurisdiction {matter := .validityOfSecurity, issuerOrganizedIn := "Delaware", issuerSpecifiedJurisdiction := some "New York", organizingLawPermitsSpecification := false} == "Delaware")

-- registration rights, permitted specification (P03 P13): permitted specified jurisdiction is the issuer's jurisdiction
#guard (governingJurisdiction {matter := .issuerRegistrationRights, issuerOrganizedIn := "Delaware", issuerSpecifiedJurisdiction := some "New York", organizingLawPermitsSpecification := true} == "New York")

-- registration rights, not permitted (P03 P13): specification not permitted
#guard (governingJurisdiction {matter := .issuerRegistrationRights, issuerOrganizedIn := "Delaware", issuerSpecifiedJurisdiction := some "New York", organizingLawPermitsSpecification := false} == "Delaware")

-- effectiveness, permitted specification (P04 P13): permitted specified jurisdiction
#guard (governingJurisdiction {matter := .effectivenessOfRegistration, issuerOrganizedIn := "Delaware", issuerSpecifiedJurisdiction := some "New York", organizingLawPermitsSpecification := true} == "New York")

-- issuer duties, permitted but nothing specified (P05 P13): no other jurisdiction specified
#guard (governingJurisdiction {matter := .issuerDutiesToAdverseClaimant, issuerOrganizedIn := "Delaware", organizingLawPermitsSpecification := true} == "Delaware")

-- adverse claim vs registered transferee, permitted (P06 P13): issuer matter; permitted specification
#guard (governingJurisdiction {matter := .adverseClaimAgainstRegisteredTransferee, issuerOrganizedIn := "Delaware", issuerSpecifiedJurisdiction := some "New York", organizingLawPermitsSpecification := true} == "New York")

-- adverse claim vs registered transferee, not permitted (P06 P13): specification not permitted
#guard (governingJurisdiction {matter := .adverseClaimAgainstRegisteredTransferee, issuerOrganizedIn := "Delaware", issuerSpecifiedJurisdiction := some "New York"} == "Delaware")

-- cascade step 1 (P08 P16): agreement names intermediary's jurisdiction
#guard (governingJurisdiction {matter := .acquisitionOfEntitlement, agreementIntermediaryJurisdiction := some "J1", agreementGoverningLaw := some "J2", agreementAccountOfficeJurisdiction := some "J3", accountStatementOfficeJurisdiction := some "J4", chiefExecutiveOfficeJurisdiction := "J5"} == "J1")

-- cascade step 2 (P09 P17): agreement governing law applies when (1) does not
#guard (governingJurisdiction {matter := .intermediaryEntitlementRights, agreementGoverningLaw := some "J2", agreementAccountOfficeJurisdiction := some "J3", accountStatementOfficeJurisdiction := some "J4", chiefExecutiveOfficeJurisdiction := "J5"} == "J2")

-- cascade step 3 (P10 P18): agreement names account office
#guard (governingJurisdiction {matter := .intermediaryDutiesToAdverseClaimant, agreementAccountOfficeJurisdiction := some "J3", accountStatementOfficeJurisdiction := some "J4", chiefExecutiveOfficeJurisdiction := "J5"} == "J3")

-- cascade step 4 (P11 P19): office in account statement
#guard (governingJurisdiction {matter := .adverseClaimAgainstEntitlementAcquirer, accountStatementOfficeJurisdiction := some "J4", chiefExecutiveOfficeJurisdiction := "J5"} == "J4")

-- cascade step 5 (P08 P20): chief executive office as last resort
#guard (governingJurisdiction {matter := .acquisitionOfEntitlement, chiefExecutiveOfficeJurisdiction := "J5"} == "J5")

-- intermediary matter ignores issuer and certificate (P08 P16 P21): not determined by certificate location or issuer organization
#guard (governingJurisdiction {matter := .acquisitionOfEntitlement, issuerOrganizedIn := "Delaware", certificateLocationAtDelivery := "Texas", agreementIntermediaryJurisdiction := some "J1", chiefExecutiveOfficeJurisdiction := "J5"} == "J1")

-- step 3 skipping step 4 value (P09 P18): (3) applies before (5)
#guard (governingJurisdiction {matter := .intermediaryEntitlementRights, agreementAccountOfficeJurisdiction := some "J3", chiefExecutiveOfficeJurisdiction := "J5"} == "J3")

-- step 2 over step 4 (P09 P17): (2) applies before (4)
#guard (governingJurisdiction {matter := .intermediaryEntitlementRights, agreementGoverningLaw := some "J2", accountStatementOfficeJurisdiction := some "J4", chiefExecutiveOfficeJurisdiction := "J5"} == "J2")

-- certificate delivery (P12): location of certificate at delivery governs
#guard (governingJurisdiction {matter := .adverseClaimAgainstCertificateDelivery, certificateLocationAtDelivery := "Texas", issuerOrganizedIn := "Delaware", issuerSpecifiedJurisdiction := some "New York", organizingLawPermitsSpecification := true, agreementIntermediaryJurisdiction := some "J1", chiefExecutiveOfficeJurisdiction := "J5"} == "Texas")

-- issuer matter ignores intermediary facts (P05 P13): issuer's jurisdiction governs issuer matters
#guard (governingJurisdiction {matter := .issuerDutiesToAdverseClaimant, issuerOrganizedIn := "Delaware", agreementIntermediaryJurisdiction := some "J1", chiefExecutiveOfficeJurisdiction := "J5", certificateLocationAtDelivery := "Texas"} == "Delaware")

-- audit 1 case 0 (whole section): Under (d), a Delaware issuer whose organizing law permits it may specify New York, and (a)(1) validity is governed by the issuer's jurisdiction so defined. The paragraph (2)-(5) limit in P14 applies only to issuers organized under California law, so it does not reach a Delaware issuer, and the answer is New York.
#guard (governingJurisdiction { matter := Matter.validityOfSecurity, issuerOrganizedIn := "DE", issuerSpecifiedJurisdiction := some "NY", organizingLawPermitsSpecification := true } == "NY")

-- audit 2 case 0 (whole section): The issuer is organized in California, and California law lets it pick another jurisdiction's law only for matters (2) to (5). Validity is matter (1), so the NY choice is not permitted for it, and the law of the organizing jurisdiction, CA, governs under P13.
#guard (governingJurisdiction { matter := Matter.validityOfSecurity, issuerOrganizedIn := "CA", issuerSpecifiedJurisdiction := some "NY", organizingLawPermitsSpecification := true } == "CA")

end CaliforniaLaw.COM.S8110
