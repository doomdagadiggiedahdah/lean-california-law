/-!
# Commercial Code § 8205

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** An unauthorized signature placed on a security certificate before or in the course of issue is ineffective, but the signature is effective in favor of a purchaser for value of the certificated security if the purchaser is without notice of the lack of authority and the signing has been done by one of the following:

**P02** (1) An authenticating trustee, registrar, transfer agent, or other person entrusted by the issuer with the signing of the security certificate or of similar security certificates, or the immediate preparation for signing of any of them.

**P03** (2) An employee of the issuer, or of any of the persons listed in paragraph (1), entrusted with responsible handling of the security certificate.
-/

/-!
## Choices made where the text is open

- For a signature that is authorized, or placed after issue, the section says nothing; I return 0 ("not made effective by this section"). Is that the wanted meaning of 0?
- "Without notice" is read as a plain yes/no on purchaserHadNotice; what counts as notice is left to other law.
- Is "entrusted ... with the signing of ... similar security certificates" met by the single yes/no field signerEntrustedPerson? I assumed yes.
- Unauthorized signature placed after issue: the section addresses only signatures placed before or in the course of issue.
-/

/-!
## Points a checker marked as unclear or missing

- The code returns 0 when the signature is authorized or was placed after issue. This section does not address those cases, and the docstring says so.
-/

namespace CaliforniaLaw.COM.S8205

/-- An unauthorized signature on a security certificate and a claimant (P01-P03). -/
structure Case where
  /-- True if the signature was placed before or in the course of issue (P01). -/
  beforeOrDuringIssue : Bool := true
  /-- True if the signature is unauthorized (P01). -/
  signatureUnauthorized : Bool := true
  /-- True if the claimant is a purchaser for value of the certificated security (P01). -/
  claimantPurchaserForValue : Bool := false
  /-- True if the purchaser had notice of the lack of authority (P01). -/
  purchaserHadNotice : Bool := false
  /-- True if the signer is an authenticating trustee, registrar, transfer agent, or other person entrusted by the issuer with signing the certificate or similar certificates, or their immediate preparation for signing (P02). -/
  signerEntrustedPerson : Bool := false
  /-- True if the signer is an employee of the issuer or of a person in P02, entrusted with responsible handling of the certificate (P03). -/
  signerEntrustedEmployee : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the unauthorized signature is effective in favor of this claimant under this section, 0 if it is ineffective. Does NOT cover authorized signatures or other law. -/
-- "An unauthorized signature placed on a security certificate before or in the course of issue is
-- ineffective, but the signature is effective in favor of a purchaser for value of the certificated
-- security if the purchaser is without notice of the lack of authority and the signing has been done
-- by one of the following: (1) An authenticating trustee, registrar, transfer agent, or other person
-- entrusted ... (2) An employee of the issuer, or of any of the persons listed in paragraph (1),
-- entrusted with responsible handling of the security certificate."
-- Outside the section's scope (not unauthorized, or not before/during issue) the section makes
-- nothing effective, so 0.
def effectiveForClaimant (c : Case) : Nat :=
  if c.beforeOrDuringIssue && c.signatureUnauthorized && c.claimantPurchaserForValue
      && !c.purchaserHadNotice && (c.signerEntrustedPerson || c.signerEntrustedEmployee)
  then 1 else 0

#guard effectiveForClaimant { claimantPurchaserForValue := true, signerEntrustedPerson := true } == 1
#guard effectiveForClaimant { claimantPurchaserForValue := true, signerEntrustedEmployee := true } == 1
#guard effectiveForClaimant { claimantPurchaserForValue := true } == 0
#guard effectiveForClaimant { signerEntrustedPerson := true } == 0
#guard effectiveForClaimant { claimantPurchaserForValue := true, signerEntrustedPerson := true, purchaserHadNotice := true } == 0
#guard effectiveForClaimant { claimantPurchaserForValue := true, signerEntrustedPerson := true, beforeOrDuringIssue := false } == 0
#guard effectiveForClaimant { claimantPurchaserForValue := true, signerEntrustedPerson := true, signatureUnauthorized := false } == 0
#guard effectiveForClaimant { claimantPurchaserForValue := true, signerEntrustedPerson := true, signerEntrustedEmployee := true } == 1
#guard effectiveForClaimant {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- PFV no notice, entrusted person (P01 P02): entrusted signer, PFV without notice
#guard (effectiveForClaimant {claimantPurchaserForValue := true, signerEntrustedPerson := true} == 1)

-- PFV no notice, entrusted employee (P01 P03): employee entrusted with responsible handling
#guard (effectiveForClaimant {claimantPurchaserForValue := true, signerEntrustedEmployee := true} == 1)

-- PFV no notice, both (P02 P03): either suffices
#guard (effectiveForClaimant {claimantPurchaserForValue := true, signerEntrustedPerson := true, signerEntrustedEmployee := true} == 1)

-- PFV no notice, stranger signer (P01): signer not in listed categories
#guard (effectiveForClaimant {claimantPurchaserForValue := true} == 0)

-- PFV with notice, entrusted person (P01): must be without notice
#guard (effectiveForClaimant {claimantPurchaserForValue := true, purchaserHadNotice := true, signerEntrustedPerson := true} == 0)

-- PFV with notice, employee (P01): must be without notice
#guard (effectiveForClaimant {claimantPurchaserForValue := true, purchaserHadNotice := true, signerEntrustedEmployee := true} == 0)

-- not PFV, entrusted person (P01): must be purchaser for value
#guard (effectiveForClaimant {claimantPurchaserForValue := false, signerEntrustedPerson := true} == 0)

-- not PFV, employee (P01): must be purchaser for value
#guard (effectiveForClaimant {claimantPurchaserForValue := false, signerEntrustedEmployee := true} == 0)

-- defaults (P01): unauthorized signature ineffective
#guard (effectiveForClaimant {} == 0)

-- not PFV, notice, both signers (P01): not PFV and notice
#guard (effectiveForClaimant {purchaserHadNotice := true, signerEntrustedPerson := true, signerEntrustedEmployee := true} == 0)

-- PFV with notice, stranger (P01): fails every condition
#guard (effectiveForClaimant {claimantPurchaserForValue := true, purchaserHadNotice := true} == 0)

-- during issue, PFV, employee, explicit (P01 P03): all conditions met
#guard (effectiveForClaimant {beforeOrDuringIssue := true, signatureUnauthorized := true, claimantPurchaserForValue := true, purchaserHadNotice := false, signerEntrustedEmployee := true} == 1)

end CaliforniaLaw.COM.S8205
