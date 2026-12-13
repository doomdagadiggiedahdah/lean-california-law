/-!
# Commercial Code § 8407

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** A person acting as authenticating trustee, transfer agent, registrar, or other agent for an issuer in the registration of a transfer of its securities, in the issue of new security certificates or uncertificated securities, or in the cancellation of surrendered security certificates has the same obligation to the holder or owner of a certificated or uncertificated security with regard to the particular functions performed as the issuer has in regard to those functions.
-/

/-!
## Choices made where the text is open

- "or other agent for an issuer in the registration of a transfer..., in the issue of new ..., or in the cancellation": I read the agent role as required in all cases, and at least one of the three functions as enough. The text could also be read as covering only the listed agent types; I took the plainest reading.
-/

/-!
## Points a checker marked as unclear or missing

- the model cannot express what the issuer's obligation actually is, or whether the issuer has any obligation for a given function. Because the agent's obligation is 'the same' as the issuer's, it is empty when the issuer's is empty. The Bool only says the equivalence applies.
- the model cannot express which particular functions the obligation is limited to. The output is a single Bool even when several functions are performed.
-/

namespace CaliforniaLaw.COM.S8407

/-- Facts about one person performing a function for a securities issuer (Commercial Code 8407). -/
structure Case where
  /-- P01: the person acts as authenticating trustee, transfer agent, registrar, or other agent for an issuer. -/
  actsAsAgentForIssuer : Bool := false
  /-- P01: the function is registration of a transfer of the issuer's securities. -/
  registeringTransfer : Bool := false
  /-- P01: the function is issuing new security certificates or uncertificated securities. -/
  issuingNewSecurities : Bool := false
  /-- P01: the function is cancelling surrendered security certificates. -/
  cancellingCertificates : Bool := false
  deriving DecidableEq, Repr

/-- True if the person has, toward the holder or owner of a certificated or uncertificated security, the same obligation as the issuer for that particular function. Does NOT say what the issuer's obligation is, and covers only the functions performed. -/
/- "A person acting as authenticating trustee, transfer agent, registrar, or other agent for an issuer
in the registration of a transfer of its securities, in the issue of new security certificates or
uncertificated securities, or in the cancellation of surrendered security certificates has the same
obligation to the holder or owner ... as the issuer has in regard to those functions." -/
def hasIssuerObligation (c : Case) : Bool :=
  c.actsAsAgentForIssuer && (c.registeringTransfer || c.issuingNewSecurities || c.cancellingCertificates)

-- Tests
#guard hasIssuerObligation { actsAsAgentForIssuer := true, registeringTransfer := true } = true
#guard hasIssuerObligation { actsAsAgentForIssuer := true, issuingNewSecurities := true } = true
#guard hasIssuerObligation { actsAsAgentForIssuer := true, cancellingCertificates := true } = true
#guard hasIssuerObligation { actsAsAgentForIssuer := true } = false
#guard hasIssuerObligation { registeringTransfer := true } = false
#guard hasIssuerObligation { issuingNewSecurities := true, cancellingCertificates := true } = false
#guard hasIssuerObligation { actsAsAgentForIssuer := true, registeringTransfer := true, issuingNewSecurities := true, cancellingCertificates := true } = true
#guard hasIssuerObligation {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- agent registering transfer (P01): agent in registration of a transfer has issuer's obligation
#guard (hasIssuerObligation { actsAsAgentForIssuer := true, registeringTransfer := true } == true)

-- agent issuing new securities (P01): agent in issue of new certificates or uncertificated securities
#guard (hasIssuerObligation { actsAsAgentForIssuer := true, issuingNewSecurities := true } == true)

-- agent cancelling certificates (P01): agent in cancellation of surrendered certificates
#guard (hasIssuerObligation { actsAsAgentForIssuer := true, cancellingCertificates := true } == true)

-- agent all three functions (P01): all listed functions
#guard (hasIssuerObligation { actsAsAgentForIssuer := true, registeringTransfer := true, issuingNewSecurities := true, cancellingCertificates := true } == true)

-- agent registering and cancelling (P01): two listed functions
#guard (hasIssuerObligation { actsAsAgentForIssuer := true, registeringTransfer := true, cancellingCertificates := true } == true)

-- agent issuing and cancelling (P01): two listed functions
#guard (hasIssuerObligation { actsAsAgentForIssuer := true, issuingNewSecurities := true, cancellingCertificates := true } == true)

-- agent registering and issuing (P01): two listed functions
#guard (hasIssuerObligation { actsAsAgentForIssuer := true, registeringTransfer := true, issuingNewSecurities := true } == true)

-- agent performing no listed function (P01): obligation only with regard to the listed functions performed
#guard (hasIssuerObligation { actsAsAgentForIssuer := true } == false)

-- non-agent registering transfer (P01): not acting as agent for issuer
#guard (hasIssuerObligation { registeringTransfer := true } == false)

-- non-agent issuing (P01): not acting as agent for issuer
#guard (hasIssuerObligation { issuingNewSecurities := true } == false)

-- non-agent cancelling (P01): not acting as agent for issuer
#guard (hasIssuerObligation { cancellingCertificates := true } == false)

-- non-agent all functions (P01): not acting as agent for issuer
#guard (hasIssuerObligation { registeringTransfer := true, issuingNewSecurities := true, cancellingCertificates := true } == false)

-- nothing (P01): no agent, no function
#guard (hasIssuerObligation { actsAsAgentForIssuer := false } == false)

end CaliforniaLaw.COM.S8407
