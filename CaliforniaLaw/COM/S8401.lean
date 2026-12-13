/-!
# Commercial Code § 8401

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) If a certificated security in registered form is presented to an issuer with a request to register transfer or an instruction is presented to an issuer with a request to register transfer of an uncertificated security, the issuer shall register the transfer as requested if the following conditions are met:

**P02** (1) Under the terms of the security the person seeking registration of transfer is eligible to have the security registered in its name.

**P03** (2) The endorsement or instruction is made by the appropriate person or by an agent who has actual authority to act on behalf of the appropriate person.

**P04** (3) Reasonable assurance is given that the endorsement or instruction is genuine and authorized (Section 8402).

**P05** (4) Any applicable law relating to the collection of taxes has been complied with.

**P06** (5) The transfer does not violate any
restriction on transfer imposed by the issuer in accordance with Section 8204.

**P07** (6) A demand that the issuer not register transfer has not become effective under Section 8403, or the issuer has complied with subdivision (b) of Section 8403 but no legal process or indemnity bond is obtained as provided in subdivision (d) of Section 8403.

**P08** (7) The transfer is in fact rightful or is to a protected purchaser.

**P09** (b) If an issuer is under a duty to register a transfer of a security, the issuer is liable to a person presenting a certificated security or an instruction for registration or to the person’s principal for loss resulting from unreasonable delay in registration or failure or refusal to register the transfer.
-/

/-!
## Choices made where the text is open

- P09: "under a duty to register" is read as all seven (a) conditions holding. The loss is taken as the full amount given in the facts; the text sets no cap.
-/

/-!
## Points a checker marked as unclear or missing

- P01 covers only a certificated security 'in registered form' or an instruction for an uncertificated security. There is no fact for a certificated security in bearer form, which is outside the duty and so outside (b) liability. The code would impose the duty on it.
- P01 requires that a request to register transfer was presented. There is no fact for this.
-/

namespace CaliforniaLaw.COM.S8401

/-- Facts about one request to an issuer to register a transfer. -/
structure Case where
  /-- Under the terms of the security the person seeking registration is eligible to have it registered in its name (P02). -/
  eligibleUnderTerms : Bool := true
  /-- The endorsement or instruction is made by the appropriate person or by an agent with actual authority for that person (P03). -/
  madeByAppropriatePersonOrAuthorizedAgent : Bool := true
  /-- Reasonable assurance is given that the endorsement or instruction is genuine and authorized (Section 8402) (P04). -/
  reasonableAssuranceGiven : Bool := true
  /-- Any applicable tax-collection law has been complied with (P05). -/
  taxLawComplied : Bool := true
  /-- The transfer violates no restriction on transfer imposed by the issuer under Section 8204 (P06). -/
  noRestrictionViolated : Bool := true
  /-- Either no demand not to register has become effective under Section 8403, or the issuer complied with 8403(b) but no legal process or indemnity bond was obtained under 8403(d) (P07). -/
  noEffectiveDemandAgainst : Bool := true
  /-- The transfer is in fact rightful or is to a protected purchaser (P08). -/
  rightfulOrProtectedPurchaser : Bool := true
  /-- The issuer unreasonably delayed, failed, or refused to register (P09). -/
  issuerDelayedOrRefused : Bool := false
  /-- Loss in cents suffered by the person presenting (or the principal) resulting from the delay, failure or refusal (P09). -/
  lossCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the issuer must register the transfer as requested (P01): all seven conditions in subdivision (a) hold. -/
-- (a) "the issuer shall register the transfer as requested if the following conditions are met":
--     conditions (1)-(7) are joined as a list, all required.
def mustRegister (c : Case) : Bool :=
  c.eligibleUnderTerms
  && c.madeByAppropriatePersonOrAuthorizedAgent
  && c.reasonableAssuranceGiven
  && c.taxLawComplied
  && c.noRestrictionViolated
  && c.noEffectiveDemandAgainst
  && c.rightfulOrProtectedPurchaser

/-- Amount in cents the issuer is liable for under subdivision (b): the loss if it was under a duty to register and unreasonably delayed, failed or refused; otherwise 0. Does NOT cover other remedies. -/
-- (b) "If an issuer is under a duty to register a transfer of a security, the issuer is liable ...
--     for loss resulting from unreasonable delay in registration or failure or refusal to register".
--     Duty to register is read as mustRegister.
def issuerLiabilityCents (c : Case) : Nat :=
  if mustRegister c && c.issuerDelayedOrRefused then c.lossCents else 0

#guard mustRegister {} == true
#guard mustRegister { eligibleUnderTerms := false } == false
#guard mustRegister { madeByAppropriatePersonOrAuthorizedAgent := false } == false
#guard mustRegister { reasonableAssuranceGiven := false } == false
#guard mustRegister { taxLawComplied := false } == false
#guard mustRegister { noRestrictionViolated := false } == false
#guard mustRegister { noEffectiveDemandAgainst := false } == false
#guard mustRegister { rightfulOrProtectedPurchaser := false } == false
#guard issuerLiabilityCents { issuerDelayedOrRefused := true, lossCents := 500 } == 500
#guard issuerLiabilityCents { issuerDelayedOrRefused := true, lossCents := 0 } == 0
#guard issuerLiabilityCents { lossCents := 500 } == 0
#guard issuerLiabilityCents { issuerDelayedOrRefused := true, lossCents := 500, taxLawComplied := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01-P08): all seven conditions hold
#guard (mustRegister {} == true)

-- not eligible (P02): condition (1) fails
#guard (mustRegister {eligibleUnderTerms := false} == false)

-- not appropriate person (P03): condition (2) fails
#guard (mustRegister {madeByAppropriatePersonOrAuthorizedAgent := false} == false)

-- no reasonable assurance (P04): condition (3) fails
#guard (mustRegister {reasonableAssuranceGiven := false} == false)

-- tax law not complied (P05): condition (4) fails
#guard (mustRegister {taxLawComplied := false} == false)

-- restriction violated (P06): condition (5) fails
#guard (mustRegister {noRestrictionViolated := false} == false)

-- effective demand (P07): condition (6) fails
#guard (mustRegister {noEffectiveDemandAgainst := false} == false)

-- not rightful (P08): condition (7) fails
#guard (mustRegister {rightfulOrProtectedPurchaser := false} == false)

-- two conditions fail (P02 P05): conditions fail
#guard (mustRegister {eligibleUnderTerms := false, taxLawComplied := false} == false)

-- duty and refusal (P01 P09): liable for loss when under duty
#guard (issuerLiabilityCents {issuerDelayedOrRefused := true, lossCents := 5000} == 5000)

-- duty, no delay (P09): no unreasonable delay or refusal
#guard (issuerLiabilityCents {lossCents := 5000} == 0)

-- refusal but no duty (P04 P09): no duty to register
#guard (issuerLiabilityCents {reasonableAssuranceGiven := false, issuerDelayedOrRefused := true, lossCents := 5000} == 0)

-- refusal, demand effective (P07 P09): no duty to register
#guard (issuerLiabilityCents {noEffectiveDemandAgainst := false, issuerDelayedOrRefused := true, lossCents := 7500} == 0)

-- refusal, zero loss (P09): liability is the loss, which is zero
#guard (issuerLiabilityCents {issuerDelayedOrRefused := true, lossCents := 0} == 0)

-- refusal, one cent loss (P09): liable for the loss
#guard (issuerLiabilityCents {issuerDelayedOrRefused := true, lossCents := 1} == 1)

end CaliforniaLaw.COM.S8401
