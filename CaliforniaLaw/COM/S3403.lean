/-!
# Commercial Code § 3403

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) Unless otherwise provided in this division or Division 4 (commencing with Section 4101), an unauthorized signature is ineffective except as the signature of the unauthorized signer in favor of a person who in good faith pays the instrument or takes it for value.

**P02** An unauthorized signature may be ratified for all purposes of this division.

**P03** (b) If the signature of more than one person is required to constitute the authorized signature of an organization, the signature of the
organization is unauthorized if one of the required signatures is lacking.

**P04** (c) The civil or criminal liability of a person who makes an unauthorized signature is not affected by any provision of this division which makes the unauthorized signature effective for the purposes of this division.
-/

/-!
## Choices made where the text is open

- "Unless otherwise provided" does not say whether another provision makes the signature effective or ineffective. I treat otherwiseProvided as making it effective for the purported signer, and ignore it for the unauthorized signer's own effectiveness. A person should confirm.
- Ratification is read as making the signature effective for the purported signer for all purposes; it does not change the signer's own effectiveness.
- "Pays the instrument or takes it for value" is one flag, paidOrTookForValue; good faith is required in addition.
- A multi-signature organization with a missing required signature is treated as unauthorized even if the unauthorized flag is false.
- Unauthorized signature where another provision of Division 3 or 4 "provides otherwise": the section does not say what that other provision yields, so effectiveness either way is not forced.
- Organization signature with a required signature lacking that is later ratified: whether P02 ratification cures a P03 deficiency.
- effectiveAgainstUnauthorizedSigner for an authorized signature, for a ratified signature, or for a multi-signature organization lacking a signature (which person is "the unauthorized signer").
-/

/-!
## Points a checker marked as unclear or missing

- P01 'Unless otherwise provided in this division or Division 4'. The code reads otherwiseProvided as making the signature effective for the purported signer and ignores it in effectiveAgainstUnauthorizedSigner. The section does not say what the other provisions do, so this is a fair simplification. GAP: the facts cannot express which other provision applies or what it provides.
- in 'in good faith pays the instrument or takes it for value', it is not clear whether good faith also qualifies 'takes it for value'. The code requires good faith in both cases, which is a fair reading.
- P03 is triggered only when organizationMultiSig is true. Input with organizationMultiSig=false but requiredSignatures=2 and presentSignatures=1 is inconsistent with the field's meaning, so it is not a counterexample. Still, the redundant flag lets inconsistent facts escape P03.
-/

namespace CaliforniaLaw.COM.S3403

/-- An instrument bearing a signature. -/
structure Case where
  /-- The signature is unauthorized (P01). -/
  unauthorized : Bool := false
  /-- Another provision of this division or Division 4 provides otherwise for this situation (P01). -/
  otherwiseProvided : Bool := false
  /-- The unauthorized signature has been ratified (P02). -/
  ratified : Bool := false
  /-- The signature is that of an organization requiring more than one signature (P03). -/
  organizationMultiSig : Bool := false
  /-- Number of signatures required for the organization's authorized signature (P03). -/
  requiredSignatures : Nat := 1
  /-- Number of required signatures actually present and authorized (P03). -/
  presentSignatures : Nat := 1
  /-- The person asserting the signature paid the instrument or took it for value (P01). -/
  paidOrTookForValue : Bool := false
  /-- That person acted in good faith (P01). -/
  goodFaith : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the signature is unauthorized, either by the flag or because a required signature of an organization is lacking (P03). -/
-- "If the signature of more than one person is required to constitute the authorized signature of
-- an organization, the signature of the organization is unauthorized if one of the required
-- signatures is lacking."
def isUnauth (c : Case) : Bool :=
  c.unauthorized || (c.organizationMultiSig && Nat.blt c.presentSignatures c.requiredSignatures)

/-- True if the signature is effective as the signature of the person it purports to be (the represented person or organization) (P01, P02, P03). Does not cover the signer's own liability. -/
-- "Unless otherwise provided in this division or Division 4 ..., an unauthorized signature is
-- ineffective except as the signature of the unauthorized signer ... An unauthorized signature may
-- be ratified for all purposes of this division."
-- Effective if authorized, or ratified, or another provision "otherwise provides" (read as making it
-- effective; the text does not say how).
def effectiveForPurportedSigner (c : Case) : Bool :=
  !isUnauth c || c.ratified || c.otherwiseProvided

/-- True if the signature is effective as the signature of the unauthorized signer himself in favor of a person who in good faith pays or takes for value (P01). Civil or criminal liability of the signer is unaffected (P04) and not covered here. -/
-- "... an unauthorized signature is ineffective except as the signature of the unauthorized signer
-- in favor of a person who in good faith pays the instrument or takes it for value."
-- Both value and good faith are needed.
def effectiveAgainstUnauthorizedSigner (c : Case) : Bool :=
  isUnauth c && c.paidOrTookForValue && c.goodFaith

#guard effectiveForPurportedSigner {} = true
#guard effectiveForPurportedSigner { unauthorized := true } = false
#guard effectiveForPurportedSigner { unauthorized := true, ratified := true } = true
#guard effectiveForPurportedSigner { unauthorized := true, otherwiseProvided := true } = true
#guard effectiveForPurportedSigner { organizationMultiSig := true, requiredSignatures := 2, presentSignatures := 1 } = false
#guard effectiveForPurportedSigner { organizationMultiSig := true, requiredSignatures := 2, presentSignatures := 2 } = true
#guard effectiveAgainstUnauthorizedSigner { unauthorized := true, paidOrTookForValue := true, goodFaith := true } = true
#guard effectiveAgainstUnauthorizedSigner { unauthorized := true, paidOrTookForValue := true, goodFaith := false } = false
#guard effectiveAgainstUnauthorizedSigner { unauthorized := true, paidOrTookForValue := false, goodFaith := true } = false
#guard effectiveAgainstUnauthorizedSigner { unauthorized := false, paidOrTookForValue := true, goodFaith := true } = false
#guard effectiveAgainstUnauthorizedSigner { organizationMultiSig := true, requiredSignatures := 3, presentSignatures := 2, paidOrTookForValue := true, goodFaith := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- authorized single signature (P01): nothing unauthorized
#guard (effectiveForPurportedSigner {} == true)

-- unauthorized, not ratified (P01): unauthorized signature is ineffective
#guard (effectiveForPurportedSigner {unauthorized := true} == false)

-- unauthorized, ratified (P02): may be ratified for all purposes
#guard (effectiveForPurportedSigner {unauthorized := true, ratified := true} == true)

-- unauthorized, good faith taker for value (P01): good faith taker gets only the signer's own signature, not the purported signer's
#guard (effectiveForPurportedSigner {unauthorized := true, goodFaith := true, paidOrTookForValue := true} == false)

-- org needs 2, has 1 (P03): one required signature lacking makes the organization's signature unauthorized
#guard (effectiveForPurportedSigner {organizationMultiSig := true, requiredSignatures := 2, presentSignatures := 1} == false)

-- org needs 2, has 2 (P03): no required signature lacking
#guard (effectiveForPurportedSigner {organizationMultiSig := true, requiredSignatures := 2, presentSignatures := 2} == true)

-- org needs 3, has 2 (P03): one lacking
#guard (effectiveForPurportedSigner {organizationMultiSig := true, requiredSignatures := 3, presentSignatures := 2} == false)

-- org needs 3, has 3 (P03): all present
#guard (effectiveForPurportedSigner {organizationMultiSig := true, requiredSignatures := 3, presentSignatures := 3} == true)

-- org needs 3, has 0 (P03): required signatures lacking
#guard (effectiveForPurportedSigner {organizationMultiSig := true, requiredSignatures := 3, presentSignatures := 0} == false)

-- signer liable to good faith payer (P01): effective as signature of the unauthorized signer for good faith payer/taker for value
#guard (effectiveAgainstUnauthorizedSigner {unauthorized := true, goodFaith := true, paidOrTookForValue := true} == true)

-- no good faith (P01): requires good faith
#guard (effectiveAgainstUnauthorizedSigner {unauthorized := true, goodFaith := false, paidOrTookForValue := true} == false)

-- good faith but no value (P01): must pay or take for value
#guard (effectiveAgainstUnauthorizedSigner {unauthorized := true, goodFaith := true, paidOrTookForValue := false} == false)

-- neither good faith nor value (P01): no qualifying person
#guard (effectiveAgainstUnauthorizedSigner {unauthorized := true} == false)

-- both functions on same unauthorized facts (P01): ineffective for represented person but effective against the signer
#guard (effectiveForPurportedSigner {unauthorized := true, goodFaith := true, paidOrTookForValue := true} == false && effectiveAgainstUnauthorizedSigner {unauthorized := true, goodFaith := true, paidOrTookForValue := true} == true)

end CaliforniaLaw.COM.S3403
