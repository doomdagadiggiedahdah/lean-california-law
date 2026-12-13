/-!
# Commercial Code § 5118

Status: **passed**

## The law

Stats. 1999, Ch. 991, Sec. 29.5 (SB 45, 1999-00 session). In force from 2001-07-01.

**P01** (a) An issuer or nominated person has a security interest in a document presented under a letter of credit to the extent that the issuer or nominated person honors or gives value for the presentation.

**P02** (b) So long as and to the extent that an issuer or nominated person has not been reimbursed or has not otherwise recovered the value given with respect to a security interest in a document under subdivision (a), the security interest continues and is subject to Division 9 (commencing with Section 9101), subject to all of the following:

**P03** (1) A security agreement is not necessary to make the security interest enforceable under paragraph (3) of subdivision (b) of section 9203.

**P04** (2) If the document is presented in a medium other than a written or other tangible medium, the security interest is perfected.

**P05** (3) If the document is presented in a written or other tangible
medium and is not a certificated security, chattel paper, a document of title, an instrument, or a letter of credit, the security interest is perfected and has priority over a conflicting security interest in the document so long as the debtor does not have possession of the document.
-/

/-!
## Choices made where the text is open

- In (b)(3), does "so long as the debtor does not have possession" limit both perfection and priority, or only priority? I applied it to both.
- Is the interest still "perfected" under (b)(2)/(b)(3) once fully reimbursed? I treated perfection and priority as holding only while the interest continues (unrecovered value > 0).
- (b)(1) says no security agreement is needed "under" 9203(b)(3); I modelled securityAgreementRequired as always false and did not model other enforceability requirements.
- Header may lack a fact: whether the document is in fact one of the P05 excluded types is folded into docKind; when the debtor has possession of an excluded type, no rule here covers it (Division 9 decides).
- Partial recovery: I treated recovered amounts above value given as leaving 0, and partial value as proportional continuing interest ("to the extent").
- Perfection or priority when the value has been fully recovered (or none was given, or the claimant is not an issuer/nominated person): whether the functions should return false because no interest continues.
-/

/-!
## Points a checker marked as unclear or missing

- P05 'so long as the debtor does not have possession' could limit only priority, or both perfection and priority. The code applies it to both (perfectedByThisSection is false for tangibleOther when the debtor has possession). That is a fair reading.
- P01 'to the extent that ... honors or gives value' is modelled as one cents figure. Honoring and giving value are combined into valueGivenCents, which is a reasonable simplification.
-/

namespace CaliforniaLaw.COM.S5118

/-- How the document presented under a letter of credit is presented (P04, P05). -/
inductive DocKind where
  /-- Presented in a medium other than a written or other tangible medium (P04). -/
  | nonTangible
  /-- Written or tangible, and is a certificated security, chattel paper, document of title, instrument, or letter of credit (P05 exclusions). -/
  | tangibleExcludedType
  /-- Written or tangible, and none of the excluded types in P05 (P05). -/
  | tangibleOther
  deriving DecidableEq, Repr

/-- Facts about one document presented under a letter of credit (P01-P05). -/
structure Case where
  /-- The claimant is an issuer or nominated person (P01). -/
  isIssuerOrNominatedPerson : Bool := true
  /-- Value, in cents, the issuer or nominated person honored or gave for the presentation (P01). -/
  valueGivenCents : Nat := 0
  /-- Amount in cents already reimbursed or otherwise recovered with respect to that value (P02). -/
  recoveredCents : Nat := 0
  /-- How the document was presented (P04, P05). -/
  docKind : DocKind := .tangibleOther
  /-- The debtor has possession of the document (P05). -/
  debtorHasPossession : Bool := false
  /-- A written security agreement exists (P03). -/
  hasSecurityAgreement : Bool := false
  deriving DecidableEq, Repr

/-- Amount in cents of value for which the issuer or nominated person has a continuing security interest in the document: value given minus amount recovered, not below 0; 0 if not an issuer or nominated person. Does not cover Division 9 matters. -/
-- "(a) An issuer or nominated person has a security interest in a document presented under a letter of credit to the extent that the issuer or nominated person honors or gives value for the presentation."
-- "(b) So long as and to the extent that an issuer or nominated person has not been reimbursed or has not otherwise recovered the value given ... the security interest continues"
def securedAmountCents (c : Case) : Nat :=
  if c.isIssuerOrNominatedPerson then c.valueGivenCents - c.recoveredCents else 0

/-- Helper: the security interest continues (some value remains unrecovered). -/
def continues (c : Case) : Bool := securedAmountCents c > 0

/-- True when the security interest is perfected by subdivision (b)(2) or (b)(3) of this section while it continues. Does not cover perfection under Division 9. -/
-- "(2) If the document is presented in a medium other than a written or other tangible medium, the security interest is perfected."
-- "(3) ... the security interest is perfected and has priority ... so long as the debtor does not have possession of the document."
-- Reading: "so long as" governs both perfection and priority in (3).
def perfectedByThisSection (c : Case) : Bool :=
  continues c &&
  (match c.docKind with
   | .nonTangible => true
   | .tangibleExcludedType => false
   | .tangibleOther => !c.debtorHasPossession)

/-- True when the security interest has priority over a conflicting security interest in the document under subdivision (b)(3). False means this section does not give it priority (Division 9 may decide). -/
-- "(3) ... has priority over a conflicting security interest in the document so long as the debtor does not have possession of the document."
-- (b)(2) gives no priority.
def priorityByThisSection (c : Case) : Bool :=
  continues c && c.docKind == DocKind.tangibleOther && !c.debtorHasPossession

/-- True when a security agreement is required to make the security interest enforceable under this section (P03). -/
-- "(1) A security agreement is not necessary to make the security interest enforceable under paragraph (3) of subdivision (b) of section 9203."
def securityAgreementRequired (c : Case) : Bool := false

#guard securedAmountCents { valueGivenCents := 100, recoveredCents := 40 } == 60
#guard securedAmountCents { valueGivenCents := 100, recoveredCents := 100 } == 0
#guard securedAmountCents { valueGivenCents := 100, recoveredCents := 101 } == 0
#guard securedAmountCents { valueGivenCents := 100, recoveredCents := 99 } == 1
#guard securedAmountCents { isIssuerOrNominatedPerson := false, valueGivenCents := 100 } == 0
#guard perfectedByThisSection { valueGivenCents := 100, docKind := .nonTangible, debtorHasPossession := true }
#guard !perfectedByThisSection { valueGivenCents := 100, recoveredCents := 100, docKind := .nonTangible }
#guard perfectedByThisSection { valueGivenCents := 100 }
#guard !perfectedByThisSection { valueGivenCents := 100, debtorHasPossession := true }
#guard !perfectedByThisSection { valueGivenCents := 100, docKind := .tangibleExcludedType }
#guard priorityByThisSection { valueGivenCents := 100 }
#guard !priorityByThisSection { valueGivenCents := 100, docKind := .nonTangible }
#guard !priorityByThisSection { valueGivenCents := 100, debtorHasPossession := true }
#guard !securityAgreementRequired {}

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing recovered (P01 P02): full value given
#guard (securedAmountCents {valueGivenCents := 10000} == 10000)

-- partly recovered (P02): 10000 - 4000
#guard (securedAmountCents {valueGivenCents := 10000, recoveredCents := 4000} == 6000)

-- fully recovered (P02): nothing unrecovered
#guard (securedAmountCents {valueGivenCents := 10000, recoveredCents := 10000} == 0)

-- over recovered (P02): not below zero
#guard (securedAmountCents {valueGivenCents := 10000, recoveredCents := 12000} == 0)

-- recovered one cent less (P02): 1 cent left
#guard (securedAmountCents {valueGivenCents := 10000, recoveredCents := 9999} == 1)

-- no value given (P01): interest only to extent value given
#guard (securedAmountCents {valueGivenCents := 0} == 0)

-- not issuer or nominated person (P01): only issuer or nominated person
#guard (securedAmountCents {isIssuerOrNominatedPerson := false, valueGivenCents := 10000} == 0)

-- non-tangible perfected (P04): (b)(2)
#guard (perfectedByThisSection {valueGivenCents := 10000, docKind := .nonTangible} == true)

-- non-tangible, debtor possession (P04): (b)(2) has no possession condition
#guard (perfectedByThisSection {valueGivenCents := 10000, docKind := .nonTangible, debtorHasPossession := true} == true)

-- tangible other, no debtor possession (P05): (b)(3)
#guard (perfectedByThisSection {valueGivenCents := 10000, docKind := .tangibleOther} == true)

-- tangible other, debtor possession (P05): only so long as debtor lacks possession
#guard (perfectedByThisSection {valueGivenCents := 10000, docKind := .tangibleOther, debtorHasPossession := true} == false)

-- tangible excluded type (P05): excluded types not perfected by this section
#guard (perfectedByThisSection {valueGivenCents := 10000, docKind := .tangibleExcludedType} == false)

-- priority tangible other (P05): (b)(3) priority
#guard (priorityByThisSection {valueGivenCents := 10000, docKind := .tangibleOther} == true)

-- priority lost by debtor possession (P05): debtor has possession
#guard (priorityByThisSection {valueGivenCents := 10000, docKind := .tangibleOther, debtorHasPossession := true} == false)

-- no priority for non-tangible (P04): (b)(2) gives perfection only
#guard (priorityByThisSection {valueGivenCents := 10000, docKind := .nonTangible} == false)

-- no priority for excluded type (P05): excluded
#guard (priorityByThisSection {valueGivenCents := 10000, docKind := .tangibleExcludedType} == false)

-- no security agreement needed (P03): not necessary
#guard (securityAgreementRequired {valueGivenCents := 10000} == false)

-- no security agreement needed, has one (P03): never required
#guard (securityAgreementRequired {valueGivenCents := 10000, hasSecurityAgreement := true} == false)

end CaliforniaLaw.COM.S5118
