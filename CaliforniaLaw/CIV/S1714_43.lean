/-!
# Civil Code § 1714.43

Status: **passed**

## The law

Stats. 2010, Ch. 556, Sec. 3 (SB 657, 2009-10 session). In force from 2012-01-01.

**P01** (a) (1) Every retail seller and manufacturer doing business in this state and having annual worldwide gross receipts that exceed one hundred million dollars ($100,000,000) shall disclose, as set forth in subdivision (c), its efforts to eradicate slavery and human trafficking from its direct supply chain for tangible goods offered for sale.

**P02** (2) For the
purposes of this section, the following definitions shall apply:

**P03** (A) “Doing business in this state” shall have the same meaning as set forth in Section 23101 of the Revenue and Taxation Code.

**P04** (B) “Gross receipts” shall have the same meaning as set forth in Section 25120 of the Revenue and Taxation Code.

**P05** (C) “Manufacturer” means a business entity with manufacturing as its principal business activity code, as reported on the entity’s tax return filed under Part 10.2 (commencing with Section 18401) of Division 2 of the Revenue and Taxation Code.

**P06** (D) “Retail seller” means a business entity with retail trade as its principal business activity code, as reported on the entity’s tax return filed under Part 10.2 (commencing with Section 18401) of Division 2 of
the Revenue and Taxation Code.

**P07** (b) The disclosure described in subdivision (a) shall be posted on the retail seller’s or manufacturer’s Internet Web site with a conspicuous and easily understood link to the required information placed on the business’ homepage.

**P08** In the event the retail seller or manufacturer does not have an Internet Web site, consumers shall be provided the written disclosure within 30 days of receiving a written request for the disclosure from a consumer.

**P09** (c) The disclosure described in subdivision (a) shall, at a minimum, disclose to what extent, if any, that the retail seller or manufacturer does each of the following:

**P10** (1) Engages in verification of product supply chains to evaluate and address risks of human trafficking and slavery.

**P11** The disclosure shall specify if the verification was not
conducted by a third party.

**P12** (2) Conducts audits of suppliers to evaluate supplier compliance with company standards for trafficking and slavery in supply chains.

**P13** The disclosure shall specify if the verification was not an independent, unannounced audit.

**P14** (3) Requires direct suppliers to certify that materials incorporated into the product comply with the laws regarding slavery and human trafficking of the country or countries in which they are doing business.

**P15** (4) Maintains internal accountability standards and procedures for employees or contractors failing to meet company standards regarding slavery and trafficking.

**P16** (5) Provides company employees and management, who have direct responsibility for supply chain management, training on human trafficking
and slavery, particularly with respect to mitigating risks within the supply chains of products.

**P17** (d) The exclusive remedy for a violation of this section shall be an action brought by the Attorney General for injunctive relief.

**P18** Nothing in this section shall limit remedies available for a violation of any other state or federal law.

**P19** (e) The provisions of this section shall take effect on January 1, 2012.
-/

/-!
## Choices made where the text is open

- P13 says "if the verification was not an independent, unannounced audit" but sits under the audits paragraph. Read as the audit. A person should confirm it is not a drafting slip for something else.
- P01: "retail seller and manufacturer" is read as each one separately (either kind of business is covered), not a business that is both.
- P07 and P08: if a business has a Web site, only posting with the homepage link is checked; a consumer written request is not checked in that case. The text does not say whether a Web site business must also answer written requests.
- P08: when there is no Web site and no consumer request yet, the model says compliant (nothing to provide). The text does not say a written disclosure must exist before a request.
- P08: a request still unanswered after 30 days is non-compliant; exactly 30 days is in time.
- P09: the model requires all five topics. "To what extent, if any" means a topic may be reported as none, but must still be covered.
- P01: "direct supply chain for tangible goods offered for sale" is not tested separately.
- P19 and header year: the test is by calendar year only (2012 or later), so a mid-year change in receipts or activity is not modelled.
- No Web site, written request received, not yet answered and fewer than 30 days have passed: whether that counts as compliant now.
- Whether a business without a Web site that receives no request must still have a disclosure covering the five topics prepared.
-/

/-!
## Points a checker marked as unclear or missing

- specifiesIfVerificationNotThirdParty and specifiesIfAuditNotIndependentUnannounced default to false. Their docs say they are true when the verification was by a third party or the audit was independent and unannounced, but they do not say what to set when no verification or audit happened at all. P11 and P13 then require nothing to be specified, so the caller should set them to true.
- whether the disclosure is limited to the direct supply chain for tangible goods, and whether the link is 'easily understood', are folded into Bool inputs.
-/

namespace CaliforniaLaw.CIV.S1714_43

/-- Principal business activity code of the business entity as reported on its California tax return (P05, P06). -/
inductive PrincipalActivity where
  /-- Manufacturing (P05). -/
  | manufacturing
  /-- Retail trade (P06). -/
  | retailTrade
  /-- Any other principal business activity. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a business and its supply-chain disclosure (CIV 1714.43, in force from 2012-01-01). -/
structure Case where
  /-- Calendar year in which the obligation is being tested. The section takes effect on 2012-01-01 (P19); earlier years are not covered. -/
  year : Nat := 2026
  /-- Principal business activity code as reported on the entity's tax return under Part 10.2 of Division 2 of the Revenue and Taxation Code (P05, P06). -/
  principalActivity : PrincipalActivity := PrincipalActivity.other
  /-- The business is "doing business in this state" as defined by Rev. & Tax. Code 23101 (P01, P03). One yes/no field; that definition is left to the other section. -/
  doingBusinessInCalifornia : Bool := false
  /-- Annual worldwide gross receipts in cents, as "gross receipts" is defined in Rev. & Tax. Code 25120 (P01, P04). The threshold is $100,000,000 = 10000000000 cents, and receipts must EXCEED it. -/
  annualWorldwideGrossReceiptsCents : Nat := 0
  /-- The business has an Internet Web site (P07, P08). -/
  hasWebsite : Bool := false
  /-- The disclosure is posted on the Web site (P07). -/
  disclosurePostedOnWebsite : Bool := false
  /-- A conspicuous and easily understood link to the disclosure is on the business's homepage (P07). -/
  conspicuousHomepageLink : Bool := false
  /-- A consumer has made a written request for the disclosure (P08). -/
  consumerWrittenRequestReceived : Bool := false
  /-- Days from receipt of the consumer's written request until the written disclosure was provided; none if not yet provided (P08). -/
  daysToProvideWrittenDisclosure : Option Nat := none
  /-- Days since the written request was received, if not yet answered (P08). -/
  daysSinceRequest : Nat := 0
  /-- The disclosure covers to what extent, if any, the business engages in verification of product supply chains to evaluate and address risks of human trafficking and slavery (P10). -/
  coversVerification : Bool := false
  /-- If the verification was not conducted by a third party, the disclosure says so (P11). True also when verification was by a third party. -/
  specifiesIfVerificationNotThirdParty : Bool := false
  /-- The disclosure covers to what extent, if any, the business audits suppliers for compliance with company standards on trafficking and slavery (P12). -/
  coversSupplierAudits : Bool := false
  /-- If the audit was not independent and unannounced, the disclosure says so (P13). True also when audits were independent and unannounced. -/
  specifiesIfAuditNotIndependentUnannounced : Bool := false
  /-- The disclosure covers to what extent, if any, direct suppliers must certify that materials comply with slavery and trafficking laws of the countries where they do business (P14). -/
  coversSupplierCertification : Bool := false
  /-- The disclosure covers to what extent, if any, the business maintains internal accountability standards and procedures for employees or contractors who fail to meet standards on slavery and trafficking (P15). -/
  coversInternalAccountability : Bool := false
  /-- The disclosure covers to what extent, if any, supply-chain management employees and management receive training on human trafficking and slavery (P16). -/
  coversTraining : Bool := false
  deriving DecidableEq, Repr

/-- True if the business must make the supply-chain disclosure: a retail seller or manufacturer (by principal activity), doing business in California, with annual worldwide gross receipts exceeding $100,000,000, in 2012 or later (P01-P06, P19). Does NOT say whether it complied. -/
-- P01: "Every retail seller and manufacturer doing business in this state and having annual
-- worldwide gross receipts that exceed one hundred million dollars ($100,000,000) shall
-- disclose ..."
-- P05/P06: manufacturer / retail seller = principal business activity code on the tax return.
-- "retail seller and manufacturer" is read as either one of the two (each is covered).
-- P19: "The provisions of this section shall take effect on January 1, 2012."
-- Receipts must exceed (strictly more than) 10000000000 cents.
def mustDisclose (c : Case) : Bool :=
  decide (c.year ≥ 2012)
    && (match c.principalActivity with
        | PrincipalActivity.manufacturing => true
        | PrincipalActivity.retailTrade => true
        | PrincipalActivity.other => false)
    && c.doingBusinessInCalifornia
    && decide (c.annualWorldwideGrossReceiptsCents > 10000000000)

/-- True if a business that must disclose has met the form and content requirements: posted with a conspicuous homepage link if it has a Web site, or otherwise provided in writing within 30 days of a consumer's written request; and covering all five required topics with the required specifications (P07-P16). Returns true when no disclosure is required. Does NOT cover remedies (only an Attorney General action for injunctive relief, P17). -/
-- P07: "The disclosure ... shall be posted on the retail seller's or manufacturer's Internet Web
-- site with a conspicuous and easily understood link to the required information placed on the
-- business' homepage."
-- P08: "In the event the retail seller or manufacturer does not have an Internet Web site,
-- consumers shall be provided the written disclosure within 30 days of receiving a written
-- request for the disclosure from a consumer." Exactly 30 days is in time. With no request
-- there is nothing yet to provide; with an unanswered request, compliant while 30 days or less
-- have passed.
-- P09-P16: the disclosure shall at a minimum disclose to what extent, if any, the business does
-- each of (1) verification [and specify if not by a third party], (2) supplier audits [and
-- specify if not independent unannounced], (3) supplier certification, (4) internal
-- accountability, (5) training. All five are required ("each of the following").
def disclosureCompliant (c : Case) : Bool :=
  if mustDisclose c then
    let formOk : Bool :=
      if c.hasWebsite then
        c.disclosurePostedOnWebsite && c.conspicuousHomepageLink
      else if c.consumerWrittenRequestReceived then
        (match c.daysToProvideWrittenDisclosure with
         | some d => decide (d ≤ 30)
         | none => decide (c.daysSinceRequest ≤ 30))
      else true
    let contentOk : Bool :=
      c.coversVerification && c.specifiesIfVerificationNotThirdParty
        && c.coversSupplierAudits && c.specifiesIfAuditNotIndependentUnannounced
        && c.coversSupplierCertification && c.coversInternalAccountability
        && c.coversTraining
    formOk && contentOk
  else true

-- mustDisclose
#guard mustDisclose { principalActivity := PrincipalActivity.retailTrade, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 10000000001 }
#guard !mustDisclose { principalActivity := PrincipalActivity.retailTrade, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 10000000000 }
#guard !mustDisclose { principalActivity := PrincipalActivity.retailTrade, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 9999999999 }
#guard mustDisclose { principalActivity := PrincipalActivity.manufacturing, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 20000000000 }
#guard !mustDisclose { principalActivity := PrincipalActivity.other, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 20000000000 }
#guard !mustDisclose { principalActivity := PrincipalActivity.manufacturing, doingBusinessInCalifornia := false, annualWorldwideGrossReceiptsCents := 20000000000 }
#guard mustDisclose { year := 2012, principalActivity := PrincipalActivity.manufacturing, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 20000000000 }
#guard !mustDisclose { year := 2011, principalActivity := PrincipalActivity.manufacturing, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 20000000000 }
-- disclosureCompliant
#guard disclosureCompliant {}
#guard disclosureCompliant { principalActivity := PrincipalActivity.retailTrade, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 10000000001, hasWebsite := true, disclosurePostedOnWebsite := true, conspicuousHomepageLink := true, coversVerification := true, specifiesIfVerificationNotThirdParty := true, coversSupplierAudits := true, specifiesIfAuditNotIndependentUnannounced := true, coversSupplierCertification := true, coversInternalAccountability := true, coversTraining := true }
#guard !disclosureCompliant { principalActivity := PrincipalActivity.retailTrade, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 10000000001, hasWebsite := true, disclosurePostedOnWebsite := true, conspicuousHomepageLink := false, coversVerification := true, specifiesIfVerificationNotThirdParty := true, coversSupplierAudits := true, specifiesIfAuditNotIndependentUnannounced := true, coversSupplierCertification := true, coversInternalAccountability := true, coversTraining := true }
#guard !disclosureCompliant { principalActivity := PrincipalActivity.retailTrade, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 10000000001, hasWebsite := true, disclosurePostedOnWebsite := true, conspicuousHomepageLink := true, coversVerification := true, specifiesIfVerificationNotThirdParty := true, coversSupplierAudits := true, specifiesIfAuditNotIndependentUnannounced := true, coversSupplierCertification := true, coversInternalAccountability := true, coversTraining := false }
#guard disclosureCompliant { principalActivity := PrincipalActivity.manufacturing, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 10000000001, consumerWrittenRequestReceived := true, daysToProvideWrittenDisclosure := some 30, coversVerification := true, specifiesIfVerificationNotThirdParty := true, coversSupplierAudits := true, specifiesIfAuditNotIndependentUnannounced := true, coversSupplierCertification := true, coversInternalAccountability := true, coversTraining := true }
#guard !disclosureCompliant { principalActivity := PrincipalActivity.manufacturing, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 10000000001, consumerWrittenRequestReceived := true, daysToProvideWrittenDisclosure := some 31, coversVerification := true, specifiesIfVerificationNotThirdParty := true, coversSupplierAudits := true, specifiesIfAuditNotIndependentUnannounced := true, coversSupplierCertification := true, coversInternalAccountability := true, coversTraining := true }
#guard !disclosureCompliant { principalActivity := PrincipalActivity.manufacturing, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 10000000001, consumerWrittenRequestReceived := true, daysSinceRequest := 31, coversVerification := true, specifiesIfVerificationNotThirdParty := true, coversSupplierAudits := true, specifiesIfAuditNotIndependentUnannounced := true, coversSupplierCertification := true, coversInternalAccountability := true, coversTraining := true }
#guard disclosureCompliant { principalActivity := PrincipalActivity.manufacturing, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 10000000001, consumerWrittenRequestReceived := true, daysSinceRequest := 30, coversVerification := true, specifiesIfVerificationNotThirdParty := true, coversSupplierAudits := true, specifiesIfAuditNotIndependentUnannounced := true, coversSupplierCertification := true, coversInternalAccountability := true, coversTraining := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- retailer just over threshold (P01 P06): receipts exceed $100,000,000
#guard (mustDisclose {principalActivity := PrincipalActivity.retailTrade, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 10000000001} == true)

-- retailer exactly at threshold (P01): must exceed, not equal
#guard (mustDisclose {principalActivity := PrincipalActivity.retailTrade, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 10000000000} == false)

-- retailer one cent under (P01): below threshold
#guard (mustDisclose {principalActivity := PrincipalActivity.retailTrade, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 9999999999} == false)

-- manufacturer over threshold (P01 P05): manufacturer covered
#guard (mustDisclose {principalActivity := PrincipalActivity.manufacturing, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 20000000000} == true)

-- other activity over threshold (P01 P05 P06): neither retail seller nor manufacturer
#guard (mustDisclose {principalActivity := PrincipalActivity.other, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 20000000000} == false)

-- not doing business in CA (P01 P03): must be doing business in this state
#guard (mustDisclose {principalActivity := PrincipalActivity.retailTrade, doingBusinessInCalifornia := false, annualWorldwideGrossReceiptsCents := 20000000000} == false)

-- year 2011 (P19): effective 2012-01-01
#guard (mustDisclose {year := 2011, principalActivity := PrincipalActivity.retailTrade, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 20000000000} == false)

-- year 2012 (P19): in effect
#guard (mustDisclose {year := 2012, principalActivity := PrincipalActivity.retailTrade, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 20000000000} == true)

-- not required: compliant regardless (P07): no disclosure required
#guard (disclosureCompliant {principalActivity := PrincipalActivity.other, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 20000000000, hasWebsite := true} == true)

-- full website disclosure (P07 P09 P10 P11 P12 P13 P14 P15 P16): all requirements met
#guard (disclosureCompliant {principalActivity := PrincipalActivity.retailTrade, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 20000000000, hasWebsite := true, disclosurePostedOnWebsite := true, conspicuousHomepageLink := true, coversVerification := true, specifiesIfVerificationNotThirdParty := true, coversSupplierAudits := true, specifiesIfAuditNotIndependentUnannounced := true, coversSupplierCertification := true, coversInternalAccountability := true, coversTraining := true} == true)

-- no homepage link (P07): link required on homepage
#guard (disclosureCompliant {principalActivity := PrincipalActivity.retailTrade, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 20000000000, hasWebsite := true, disclosurePostedOnWebsite := true, conspicuousHomepageLink := false, coversVerification := true, specifiesIfVerificationNotThirdParty := true, coversSupplierAudits := true, specifiesIfAuditNotIndependentUnannounced := true, coversSupplierCertification := true, coversInternalAccountability := true, coversTraining := true} == false)

-- not posted on website (P07): must be posted on Web site
#guard (disclosureCompliant {principalActivity := PrincipalActivity.retailTrade, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 20000000000, hasWebsite := true, disclosurePostedOnWebsite := false, conspicuousHomepageLink := true, coversVerification := true, specifiesIfVerificationNotThirdParty := true, coversSupplierAudits := true, specifiesIfAuditNotIndependentUnannounced := true, coversSupplierCertification := true, coversInternalAccountability := true, coversTraining := true} == false)

-- missing training topic (P16): training topic required
#guard (disclosureCompliant {principalActivity := PrincipalActivity.retailTrade, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 20000000000, hasWebsite := true, disclosurePostedOnWebsite := true, conspicuousHomepageLink := true, coversVerification := true, specifiesIfVerificationNotThirdParty := true, coversSupplierAudits := true, specifiesIfAuditNotIndependentUnannounced := true, coversSupplierCertification := true, coversInternalAccountability := true, coversTraining := false} == false)

-- missing third-party specification (P11): must specify if not third party
#guard (disclosureCompliant {principalActivity := PrincipalActivity.retailTrade, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 20000000000, hasWebsite := true, disclosurePostedOnWebsite := true, conspicuousHomepageLink := true, coversVerification := true, specifiesIfVerificationNotThirdParty := false, coversSupplierAudits := true, specifiesIfAuditNotIndependentUnannounced := true, coversSupplierCertification := true, coversInternalAccountability := true, coversTraining := true} == false)

-- missing audit specification (P13): must specify if not independent unannounced
#guard (disclosureCompliant {principalActivity := PrincipalActivity.retailTrade, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 20000000000, hasWebsite := true, disclosurePostedOnWebsite := true, conspicuousHomepageLink := true, coversVerification := true, specifiesIfVerificationNotThirdParty := true, coversSupplierAudits := true, specifiesIfAuditNotIndependentUnannounced := false, coversSupplierCertification := true, coversInternalAccountability := true, coversTraining := true} == false)

-- missing certification topic (P14): certification topic required
#guard (disclosureCompliant {principalActivity := PrincipalActivity.manufacturing, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 20000000000, hasWebsite := true, disclosurePostedOnWebsite := true, conspicuousHomepageLink := true, coversVerification := true, specifiesIfVerificationNotThirdParty := true, coversSupplierAudits := true, specifiesIfAuditNotIndependentUnannounced := true, coversSupplierCertification := false, coversInternalAccountability := true, coversTraining := true} == false)

-- no website, written disclosure on day 30 (P08): within 30 days
#guard (disclosureCompliant {principalActivity := PrincipalActivity.retailTrade, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 20000000000, hasWebsite := false, consumerWrittenRequestReceived := true, daysToProvideWrittenDisclosure := some 30, coversVerification := true, specifiesIfVerificationNotThirdParty := true, coversSupplierAudits := true, specifiesIfAuditNotIndependentUnannounced := true, coversSupplierCertification := true, coversInternalAccountability := true, coversTraining := true} == true)

-- no website, written disclosure on day 29 (P08): within 30 days
#guard (disclosureCompliant {principalActivity := PrincipalActivity.retailTrade, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 20000000000, hasWebsite := false, consumerWrittenRequestReceived := true, daysToProvideWrittenDisclosure := some 29, coversVerification := true, specifiesIfVerificationNotThirdParty := true, coversSupplierAudits := true, specifiesIfAuditNotIndependentUnannounced := true, coversSupplierCertification := true, coversInternalAccountability := true, coversTraining := true} == true)

-- no website, written disclosure on day 31 (P08): late
#guard (disclosureCompliant {principalActivity := PrincipalActivity.retailTrade, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 20000000000, hasWebsite := false, consumerWrittenRequestReceived := true, daysToProvideWrittenDisclosure := some 31, coversVerification := true, specifiesIfVerificationNotThirdParty := true, coversSupplierAudits := true, specifiesIfAuditNotIndependentUnannounced := true, coversSupplierCertification := true, coversInternalAccountability := true, coversTraining := true} == false)

-- no website, unanswered for 31 days (P08): 30 days passed without disclosure
#guard (disclosureCompliant {principalActivity := PrincipalActivity.retailTrade, doingBusinessInCalifornia := true, annualWorldwideGrossReceiptsCents := 20000000000, hasWebsite := false, consumerWrittenRequestReceived := true, daysToProvideWrittenDisclosure := (none : Option Nat), daysSinceRequest := 31, coversVerification := true, specifiesIfVerificationNotThirdParty := true, coversSupplierAudits := true, specifiesIfAuditNotIndependentUnannounced := true, coversSupplierCertification := true, coversInternalAccountability := true, coversTraining := true} == false)

end CaliforniaLaw.CIV.S1714_43
