/-!
# Civil Code § 1747.94

Status: **passed**

## The law

Stats. 1991, Ch. 608, Sec. 2 (AB 998, 1991-92 session). In force from 1992-01-01.

**P01** (a) In addition to any other disclosures required by law, a card issuer of a secured credit card shall, in every advertisement or solicitation to prospective cardholders, expressly identify the credit instrument offered as a “secured credit card” and prominently disclose that credit extended under the secured credit card is secured, and shall describe the security by item or type.

**P02** (b) Any deed of trust executed in connection with a secured credit card shall contain a statement that it is security for a secured credit card obligation.

**P03** However, failure to include the
statement shall not invalidate the deed of trust.

**P04** (c) This section does not apply to either of the following:

**P05** (1) Any credit card which is issued under an agreement or other instrument creating a purchase money security interest in property purchased with the credit card, but which does not pledge, hypothecate, or place a lien on other property of the cardholder or any co-obligor.

**P06** (2) Loans or extensions of credit subject to the Federal Home Equity Loan Consumer Protection Act of 1988 (P.

**P07** L. 100-709).
(d) Any violation of this section shall constitute unfair competition within the meaning of Section 17200 of the Business and Professions Code.
-/

/-!
## Choices made where the text is open

- The "which does not pledge, hypothecate, or place a lien on other property" qualifier is read as attaching to the purchase-money exemption (c)(1) only, not to the Home Equity exemption (c)(2).
- Each of the three ad disclosures is required together ("and"). Whether a disclosure is "prominent" is a fact supplied by the header, not decided here.
- The exemptions in (c) are read as also removing the deed of trust statement duty. This does not change the result, since omission never invalidates the deed.
- The unfair competition consequence in (d) is not modelled (the header excludes it); it shares piece P07 with the Home Equity exemption.
-/

/-!
## Points a checker marked as unclear or missing

- Nothing computes whether the deed-of-trust statement requirement (P02) was violated, so the code never gives an answer for that violation. The P07 unfair-competition consequence is also not modeled. No modeled answer contradicts the text.
-/

namespace CaliforniaLaw.CIV.S1747_94

/-- Facts about a secured credit card offering. -/
structure Case where
  /-- P01: the person is a card issuer of a secured credit card. -/
  isSecuredCardIssuer : Bool := true
  /-- P01: the communication is an advertisement or solicitation to prospective cardholders. -/
  isAdOrSolicitation : Bool := false
  /-- P01: the communication expressly identifies the instrument as a "secured credit card". -/
  identifiesAsSecuredCreditCard : Bool := false
  /-- P01: it prominently discloses that credit extended is secured. -/
  prominentlyDisclosesSecured : Bool := false
  /-- P01: it describes the security by item or type. -/
  describesSecurity : Bool := false
  /-- P05: card is issued under an agreement creating a purchase money security interest in property purchased with the card. -/
  purchaseMoneySecurityInterest : Bool := false
  /-- P05: the card pledges, hypothecates, or places a lien on other property of the cardholder or any co-obligor. -/
  pledgesOtherProperty : Bool := false
  /-- P06: the credit is subject to the federal Home Equity Loan Consumer Protection Act of 1988. -/
  subjectToHomeEquityAct : Bool := false
  /-- P02: a deed of trust was executed in connection with the secured credit card. -/
  deedOfTrustExecuted : Bool := false
  /-- P02: the deed of trust contains a statement that it is security for a secured credit card obligation. -/
  deedContainsStatement : Bool := false
  deriving DecidableEq, Repr

/-- Whether the advertisement or solicitation satisfies the section's disclosure requirements (all three of P01), or is exempt (P05-P07). True also if the section does not apply. Does NOT cover other laws or the unfair competition consequence (P07). -/
/- (a) "a card issuer of a secured credit card shall, in every advertisement or solicitation to prospective cardholders, expressly identify the credit instrument offered as a 'secured credit card' and prominently disclose that credit extended under the secured credit card is secured, and shall describe the security by item or type."
   (c) "This section does not apply to either of the following: (1) Any credit card which is issued under an agreement ... creating a purchase money security interest in property purchased with the credit card, but which does not pledge, hypothecate, or place a lien on other property of the cardholder or any co-obligor. (2) Loans or extensions of credit subject to the Federal Home Equity Loan Consumer Protection Act of 1988".
   Reading: all three disclosures are needed; the "does not pledge" qualifier attaches to exemption (1) only. -/
def adCompliant (c : Case) : Bool :=
  let exempt := (c.purchaseMoneySecurityInterest && !c.pledgesOtherProperty) || c.subjectToHomeEquityAct
  if !c.isSecuredCardIssuer || !c.isAdOrSolicitation || exempt then true
  else c.identifiesAsSecuredCreditCard && c.prominentlyDisclosesSecured && c.describesSecurity

/-- Whether the deed of trust is valid as far as this section goes (P02-P03): omitting the statement never invalidates it. Does NOT cover any other ground of invalidity. -/
/- "However, failure to include the statement shall not invalidate the deed of trust." -/
def deedNotInvalidatedBySection (c : Case) : Bool := true

#guard adCompliant {} = true
#guard adCompliant { isAdOrSolicitation := true } = false
#guard adCompliant { isAdOrSolicitation := true, identifiesAsSecuredCreditCard := true, prominentlyDisclosesSecured := true, describesSecurity := true } = true
#guard adCompliant { isAdOrSolicitation := true, identifiesAsSecuredCreditCard := true, prominentlyDisclosesSecured := true, describesSecurity := false } = false
#guard adCompliant { isAdOrSolicitation := true, identifiesAsSecuredCreditCard := true, prominentlyDisclosesSecured := false, describesSecurity := true } = false
#guard adCompliant { isAdOrSolicitation := true, identifiesAsSecuredCreditCard := false, prominentlyDisclosesSecured := true, describesSecurity := true } = false
#guard adCompliant { isAdOrSolicitation := true, purchaseMoneySecurityInterest := true } = true
#guard adCompliant { isAdOrSolicitation := true, purchaseMoneySecurityInterest := true, pledgesOtherProperty := true } = false
#guard adCompliant { isAdOrSolicitation := true, pledgesOtherProperty := false } = false
#guard adCompliant { isAdOrSolicitation := true, subjectToHomeEquityAct := true } = true
#guard adCompliant { isSecuredCardIssuer := false, isAdOrSolicitation := true } = true
#guard deedNotInvalidatedBySection { deedOfTrustExecuted := true, deedContainsStatement := false } = true
#guard deedNotInvalidatedBySection { deedOfTrustExecuted := true, deedContainsStatement := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ad with all three disclosures (P01): all requirements met
#guard (adCompliant {isAdOrSolicitation := true, identifiesAsSecuredCreditCard := true, prominentlyDisclosesSecured := true, describesSecurity := true} == true)

-- ad missing name (P01): must identify as secured credit card
#guard (adCompliant {isAdOrSolicitation := true, identifiesAsSecuredCreditCard := false, prominentlyDisclosesSecured := true, describesSecurity := true} == false)

-- ad missing prominent disclosure (P01): must prominently disclose credit is secured
#guard (adCompliant {isAdOrSolicitation := true, identifiesAsSecuredCreditCard := true, prominentlyDisclosesSecured := false, describesSecurity := true} == false)

-- ad missing security description (P01): must describe security by item or type
#guard (adCompliant {isAdOrSolicitation := true, identifiesAsSecuredCreditCard := true, prominentlyDisclosesSecured := true, describesSecurity := false} == false)

-- ad with nothing (P01): no disclosures
#guard (adCompliant {isAdOrSolicitation := true} == false)

-- not an ad (P01): duty applies only to ads and solicitations
#guard (adCompliant {isAdOrSolicitation := false} == true)

-- not a secured card issuer (P01): duty is on a secured credit card issuer
#guard (adCompliant {isSecuredCardIssuer := false, isAdOrSolicitation := true} == true)

-- PMSI card, no other lien (P04 P05): exempt purchase-money card
#guard (adCompliant {isAdOrSolicitation := true, purchaseMoneySecurityInterest := true, pledgesOtherProperty := false} == true)

-- PMSI card that also liens other property (P01 P05): exemption only if no lien on other property
#guard (adCompliant {isAdOrSolicitation := true, purchaseMoneySecurityInterest := true, pledgesOtherProperty := true} == false)

-- home equity credit (P04 P06): exempt under federal home equity act
#guard (adCompliant {isAdOrSolicitation := true, subjectToHomeEquityAct := true} == true)

-- other-property lien without PMSI, full disclosure (P01 P05): not exempt but complies
#guard (adCompliant {isAdOrSolicitation := true, pledgesOtherProperty := true, identifiesAsSecuredCreditCard := true, prominentlyDisclosesSecured := true, describesSecurity := true} == true)

-- deed without statement (P02 P03): failure to include statement does not invalidate
#guard (deedNotInvalidatedBySection {deedOfTrustExecuted := true, deedContainsStatement := false} == true)

-- deed with statement (P02): complies
#guard (deedNotInvalidatedBySection {deedOfTrustExecuted := true, deedContainsStatement := true} == true)

-- no deed (P02): nothing to invalidate
#guard (deedNotInvalidatedBySection {} == true)

-- deed without statement and bad ad (P01 P03): deed validity unaffected by ad violation
#guard (deedNotInvalidatedBySection {isAdOrSolicitation := true, deedOfTrustExecuted := true} == true)

end CaliforniaLaw.CIV.S1747_94
