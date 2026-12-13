/-!
# Commercial Code § 8207

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) Before due presentment for registration of transfer of a certificated security in registered form or of an instruction requesting registration of transfer of an uncertificated security, the issuer or indenture trustee may treat the registered owner as the person exclusively entitled to vote, receive notifications, and otherwise exercise all the rights and powers of an owner.

**P02** (b) This division does not affect the liability of the registered owner of a security for a call, assessment, or the like.
-/

/-!
## Choices made where the text is open

- After due presentment the section is silent; I return false (no permission under this section), not "forbidden". Other law may still allow treating the person as owner.
- "may treat" is a permission; whether the issuer must or actually does is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P02 (the registered owner's liability for calls and assessments is not affected) is not modeled.
- 'due' presentment is a single boolean, so a presentment that is not due cannot be distinguished from no presentment. This is acceptable if the field is read as 'due presentment made'.
-/

namespace CaliforniaLaw.COM.S8207

/-- Facts about an issuer or trustee dealing with a registered owner. -/
structure Case where
  /-- True if the security is a certificated security in registered form, or an uncertificated security (P01). -/
  registeredOrUncertificated : Bool := false
  /-- True if the party acting is the issuer or an indenture trustee (P01). -/
  actorIsIssuerOrTrustee : Bool := false
  /-- True if the person is the registered owner of the security (P01). -/
  isRegisteredOwner : Bool := false
  /-- True if due presentment for registration of transfer, or an instruction requesting registration of transfer, has been made (P01). -/
  duePresentmentMade : Bool := false
  deriving DecidableEq, Repr

-- P01: "Before due presentment for registration of transfer of a certificated security in
-- registered form or of an instruction requesting registration of transfer of an uncertificated
-- security, the issuer or indenture trustee may treat the registered owner as the person
-- exclusively entitled to vote, receive notifications, and otherwise exercise all the rights
-- and powers of an owner."
-- Reading: after presentment, this subdivision gives no permission, so false.
/-- True if the issuer or indenture trustee may treat the person as exclusively entitled to vote, receive notifications and exercise all rights and powers of an owner (P01). Does NOT cover liability for calls or assessments (P02). -/
def mayTreatAsExclusiveOwner (c : Case) : Bool :=
  c.registeredOrUncertificated && c.actorIsIssuerOrTrustee && c.isRegisteredOwner && !c.duePresentmentMade

#guard mayTreatAsExclusiveOwner { registeredOrUncertificated := true, actorIsIssuerOrTrustee := true, isRegisteredOwner := true, duePresentmentMade := false }
#guard !mayTreatAsExclusiveOwner { registeredOrUncertificated := true, actorIsIssuerOrTrustee := true, isRegisteredOwner := true, duePresentmentMade := true }
#guard !mayTreatAsExclusiveOwner { registeredOrUncertificated := false, actorIsIssuerOrTrustee := true, isRegisteredOwner := true }
#guard !mayTreatAsExclusiveOwner { registeredOrUncertificated := true, actorIsIssuerOrTrustee := false, isRegisteredOwner := true }
#guard !mayTreatAsExclusiveOwner { registeredOrUncertificated := true, actorIsIssuerOrTrustee := true, isRegisteredOwner := false }
#guard !mayTreatAsExclusiveOwner {}
#guard mayTreatAsExclusiveOwner { registeredOrUncertificated := true, actorIsIssuerOrTrustee := true, isRegisteredOwner := true }
#guard !mayTreatAsExclusiveOwner { registeredOrUncertificated := true, isRegisteredOwner := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- registered owner before presentment (P01): issuer may treat registered owner as exclusively entitled
#guard (mayTreatAsExclusiveOwner {registeredOrUncertificated := true, actorIsIssuerOrTrustee := true, isRegisteredOwner := true, duePresentmentMade := false} == true)

-- after due presentment (P01): only before due presentment
#guard (mayTreatAsExclusiveOwner {registeredOrUncertificated := true, actorIsIssuerOrTrustee := true, isRegisteredOwner := true, duePresentmentMade := true} == false)

-- not the registered owner (P01): applies to the registered owner
#guard (mayTreatAsExclusiveOwner {registeredOrUncertificated := true, actorIsIssuerOrTrustee := true, isRegisteredOwner := false, duePresentmentMade := false} == false)

-- actor not issuer or trustee (P01): only issuer or indenture trustee
#guard (mayTreatAsExclusiveOwner {registeredOrUncertificated := true, actorIsIssuerOrTrustee := false, isRegisteredOwner := true, duePresentmentMade := false} == false)

-- bearer form security (P01): registered-form or uncertificated securities only
#guard (mayTreatAsExclusiveOwner {registeredOrUncertificated := false, actorIsIssuerOrTrustee := true, isRegisteredOwner := true, duePresentmentMade := false} == false)

-- nothing set (P01): no conditions met
#guard (mayTreatAsExclusiveOwner {} == false)

-- not owner and after presentment (P01): neither condition met
#guard (mayTreatAsExclusiveOwner {registeredOrUncertificated := true, actorIsIssuerOrTrustee := true, isRegisteredOwner := false, duePresentmentMade := true} == false)

-- bearer form after presentment (P01): neither condition met
#guard (mayTreatAsExclusiveOwner {registeredOrUncertificated := false, actorIsIssuerOrTrustee := true, isRegisteredOwner := true, duePresentmentMade := true} == false)

-- non-issuer after presentment (P01): neither condition met
#guard (mayTreatAsExclusiveOwner {registeredOrUncertificated := true, actorIsIssuerOrTrustee := false, isRegisteredOwner := true, duePresentmentMade := true} == false)

-- non-issuer, non-owner (P01): neither issuer nor registered owner
#guard (mayTreatAsExclusiveOwner {registeredOrUncertificated := true, actorIsIssuerOrTrustee := false, isRegisteredOwner := false, duePresentmentMade := false} == false)

-- bearer form, non-owner (P01): neither condition met
#guard (mayTreatAsExclusiveOwner {registeredOrUncertificated := false, actorIsIssuerOrTrustee := true, isRegisteredOwner := false, duePresentmentMade := false} == false)

-- only owner fact set (P01): security type and actor not shown
#guard (mayTreatAsExclusiveOwner {isRegisteredOwner := true} == false)

end CaliforniaLaw.COM.S8207
