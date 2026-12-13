/-!
# Commercial Code § 8306

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) A person who guarantees a signature of an endorser of a security certificate warrants that at the time of signing all of the following were true:

**P02** (1) The signature was genuine.

**P03** (2) The signer was an appropriate person to endorse, or if the signature is by an agent, the agent had actual authority to act on behalf of the appropriate person.

**P04** (3) The signer had legal capacity to sign.

**P05** (b) A person who guarantees a signature of the originator of an instruction warrants that at the time of signing all of the following were true:

**P06** (1) The signature was genuine.

**P07** (2) The signer was an appropriate person to originate the instruction, or if the signature is by an agent, the agent had actual authority to act on behalf of the appropriate person, if the person specified in the instruction as the registered
owner was, in fact, the registered owner, as to which fact the signature guarantor does not make a warranty.

**P08** (3) The signer had legal capacity to sign.

**P09** (c) A person who specially guarantees the signature of an originator of an instruction makes the warranties of a signature guarantor under subdivision (b) and also warrants that at the time the instruction is presented to the issuer all of the following are true:

**P10** (1) The person specified in the instruction as the registered owner of the uncertificated security will be the registered owner.

**P11** (2) The transfer of the uncertificated security requested in the instruction will be registered by the issuer free from all liens, security interests, restrictions, and claims other than those specified in the instruction.

**P12** (d) A guarantor under subdivisions (a) and (b) or a special guarantor under subdivision (c) does not otherwise
warrant the rightfulness of the transfer.

**P13** (e) A person who guarantees an endorsement of a security certificate makes the warranties of a signature guarantor under subdivision (a) and also warrants the rightfulness of the transfer in all respects.

**P14** (f) A person who guarantees an instruction requesting the transfer of an uncertificated security makes the warranties of a special signature guarantor under subdivision (c) and also warrants the rightfulness of the transfer in all respects.

**P15** (g) An issuer may not require a special guaranty of signature, a guaranty of endorsement, or a guaranty of instruction as a condition to registration of transfer.

**P16** (h) The warranties under this section are made to a person taking or dealing with the security in reliance on the guaranty, and the guarantor is liable to the person for loss resulting from their breach.

**P17** An endorser or originator of an instruction whose
signature, endorsement, or instruction has been guaranteed is liable to a guarantor for any loss suffered by the guarantor as a result of breach of the warranties of the guarantor.
-/

/-!
## Choices made where the text is open

- P07: "...appropriate person to originate the instruction, or ... agent had actual authority ..., if the person specified in the instruction as the registered owner was, in fact, the registered owner, as to which fact the signature guarantor does not make a warranty." I read the "if" as limiting that warranty to cases where the named owner really was the registered owner (so if the named owner was not, an inappropriate signer breaches nothing). Another reading makes the warranty unconditional. Which is right?
- Special guaranty (P09) and instruction guaranty (P14) inherit the same conditional from (b).
- Header gap: loss is a single figure for all breaches; if only some warranties are false, the whole loss is still returned.
- Reliance (P16) is required for any liability; the section does not say what happens to a claimant who did not rely.
- Under P12, kinds other than endorsement and instruction give no rightfulness warranty, so a wrongful but otherwise sound transfer gives 0 for them.
- P07: when the person named in the instruction was NOT the registered owner and the signer was also not an appropriate person, it is unclear whether the conditional (b)(2) warranty is breached (the condition "if the person specified ... was, in fact, the registered owner" fails), so such cases are left out.
- P07/P10: for a special guaranty, whether a false "was registered owner" fact affects the "will be registered owner" warranty when both are false is not spelled out.
-/

/-!
## Points a checker marked as unclear or missing

- In P07, the code makes the appropriate-person/authority warranty conditional on the named owner actually being the registered owner. That follows the text's 'if ... as to which fact the signature guarantor does not make a warranty'.
-/

namespace CaliforniaLaw.COM.S8306

/-- What kind of guaranty the guarantor gave. -/
inductive GuarantyKind where
  /-- Guaranty of the signature of an endorser of a security certificate (P01). -/
  | signatureOfEndorser
  /-- Guaranty of the signature of the originator of an instruction (P05). -/
  | signatureOfOriginator
  /-- Special guaranty of the signature of an originator of an instruction (P09). -/
  | specialSignatureOfOriginator
  /-- Guaranty of an endorsement of a security certificate (P13). -/
  | endorsement
  /-- Guaranty of an instruction requesting transfer of an uncertificated security (P14). -/
  | instruction
  deriving DecidableEq, Repr

/-- Facts about one guaranty and one claim. -/
structure Case where
  /-- Kind of guaranty given. -/
  kind : GuarantyKind := GuarantyKind.signatureOfEndorser
  /-- At the time of signing the signature was genuine (P02, P06). -/
  signatureGenuine : Bool := true
  /-- At signing, the signer was an appropriate person to endorse/originate, or, if signed by an agent, the agent had actual authority for the appropriate person (P03, P07). -/
  signerAppropriateOrAgentAuthorized : Bool := true
  /-- At signing, the signer had legal capacity to sign (P04, P08). -/
  signerHadCapacity : Bool := true
  /-- The person named in the instruction as registered owner was in fact the registered owner. The guarantor makes no warranty about this fact (P07). -/
  namedOwnerWasRegisteredOwner : Bool := true
  /-- At presentation to the issuer, the person named as registered owner of the uncertificated security is/will be the registered owner (P10). -/
  namedOwnerWillBeRegisteredOwner : Bool := true
  /-- At presentation, the requested transfer will be registered free of all liens, security interests, restrictions and claims other than those specified in the instruction (P11). -/
  transferFreeOfLiensAndClaims : Bool := true
  /-- The transfer was rightful in all respects (P13, P14). -/
  transferRightful : Bool := true
  /-- The claimant took or dealt with the security in reliance on the guaranty (P16). -/
  claimantRelied : Bool := true
  /-- Claimant's loss in cents that results from the breach of any warranty that is false (causation already decided) (P16). -/
  lossFromBreachCents : Nat := 0
  deriving DecidableEq, Repr

-- Helper: some warranty under subdivision (a) is false.
-- "(a) A person who guarantees a signature of an endorser ... warrants that at the time of
-- signing all of the following were true: (1) The signature was genuine. (2) The signer was an
-- appropriate person to endorse, or if the signature is by an agent, the agent had actual
-- authority ... (3) The signer had legal capacity to sign."
def endorserWarrantyBroken (c : Case) : Bool :=
  !c.signatureGenuine || !c.signerAppropriateOrAgentAuthorized || !c.signerHadCapacity

-- Helper: some warranty under subdivision (b) is false.
-- "(b) ... (2) The signer was an appropriate person to originate the instruction, or if the
-- signature is by an agent, the agent had actual authority ..., if the person specified in the
-- instruction as the registered owner was, in fact, the registered owner, as to which fact the
-- signature guarantor does not make a warranty."
-- Reading: the appropriateness warranty only bites where the named owner was in fact the
-- registered owner (the "if" qualifies item (2)); see the open points above.
def originatorWarrantyBroken (c : Case) : Bool :=
  !c.signatureGenuine ||
  (c.namedOwnerWasRegisteredOwner && !c.signerAppropriateOrAgentAuthorized) ||
  !c.signerHadCapacity

-- Helper: some warranty under subdivision (c) is false.
-- "(c) A person who specially guarantees the signature of an originator of an instruction makes
-- the warranties of a signature guarantor under subdivision (b) and also warrants ... (1) The
-- person specified in the instruction as the registered owner ... will be the registered owner.
-- (2) The transfer ... will be registered by the issuer free from all liens, security interests,
-- restrictions, and claims other than those specified in the instruction."
def specialWarrantyBroken (c : Case) : Bool :=
  originatorWarrantyBroken c || !c.namedOwnerWillBeRegisteredOwner || !c.transferFreeOfLiensAndClaims

-- Helper: some warranty made by this kind of guaranty is false.
-- "(d) ... does not otherwise warrant the rightfulness of the transfer." "(e) A person who
-- guarantees an endorsement ... makes the warranties of a signature guarantor under subdivision
-- (a) and also warrants the rightfulness of the transfer in all respects." "(f) A person who
-- guarantees an instruction ... makes the warranties of a special signature guarantor under
-- subdivision (c) and also warrants the rightfulness of the transfer in all respects."
def warrantyBroken (c : Case) : Bool :=
  match c.kind with
  | GuarantyKind.signatureOfEndorser => endorserWarrantyBroken c
  | GuarantyKind.signatureOfOriginator => originatorWarrantyBroken c
  | GuarantyKind.specialSignatureOfOriginator => specialWarrantyBroken c
  | GuarantyKind.endorsement => endorserWarrantyBroken c || !c.transferRightful
  | GuarantyKind.instruction => specialWarrantyBroken c || !c.transferRightful

/-- Amount in cents the guarantor is liable to the claimant for loss resulting from breach of the warranties this kind of guaranty makes (P01-P16): 0 if no warranty made by this guaranty kind is false or the claimant did not rely; otherwise the case's lossFromBreachCents. Does NOT cover the endorser's or originator's reimbursement liability to the guarantor (P17), or other remedies. -/
-- "(h) The warranties under this section are made to a person taking or dealing with the
-- security in reliance on the guaranty, and the guarantor is liable to the person for loss
-- resulting from their breach."
def guarantorLiabilityCents (c : Case) : Nat :=
  if c.claimantRelied && warrantyBroken c then c.lossFromBreachCents else 0

-- Tests
#guard guarantorLiabilityCents { lossFromBreachCents := 500 } == 0
#guard guarantorLiabilityCents { signatureGenuine := false, lossFromBreachCents := 500 } == 500
#guard guarantorLiabilityCents { signerHadCapacity := false, lossFromBreachCents := 500 } == 500
#guard guarantorLiabilityCents { signerAppropriateOrAgentAuthorized := false, lossFromBreachCents := 500 } == 500
#guard guarantorLiabilityCents { signatureGenuine := false, claimantRelied := false, lossFromBreachCents := 500 } == 0
#guard guarantorLiabilityCents { kind := GuarantyKind.signatureOfOriginator,
                                 signerAppropriateOrAgentAuthorized := false,
                                 namedOwnerWasRegisteredOwner := false, lossFromBreachCents := 500 } == 0
#guard guarantorLiabilityCents { kind := GuarantyKind.signatureOfOriginator,
                                 signerAppropriateOrAgentAuthorized := false, lossFromBreachCents := 500 } == 500
#guard guarantorLiabilityCents { transferRightful := false, lossFromBreachCents := 500 } == 0
#guard guarantorLiabilityCents { kind := GuarantyKind.endorsement, transferRightful := false,
                                 lossFromBreachCents := 500 } == 500
#guard guarantorLiabilityCents { kind := GuarantyKind.signatureOfOriginator,
                                 transferFreeOfLiensAndClaims := false, lossFromBreachCents := 500 } == 0
#guard guarantorLiabilityCents { kind := GuarantyKind.specialSignatureOfOriginator,
                                 transferFreeOfLiensAndClaims := false, lossFromBreachCents := 500 } == 500
#guard guarantorLiabilityCents { kind := GuarantyKind.specialSignatureOfOriginator,
                                 namedOwnerWillBeRegisteredOwner := false, lossFromBreachCents := 500 } == 500
#guard guarantorLiabilityCents { kind := GuarantyKind.instruction, transferRightful := false,
                                 lossFromBreachCents := 500 } == 500
#guard guarantorLiabilityCents { kind := GuarantyKind.signatureOfEndorser,
                                 transferFreeOfLiensAndClaims := false, lossFromBreachCents := 500 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- endorser sig guaranty, signature forged (P01 P02 P16): genuineness warranted under (a)(1); claimant relied
#guard (guarantorLiabilityCents {kind := GuarantyKind.signatureOfEndorser, signatureGenuine := false, lossFromBreachCents := 10000} == 10000)

-- endorser sig guaranty, signer not appropriate (P01 P03 P16): (a)(2) warranty breached
#guard (guarantorLiabilityCents {kind := GuarantyKind.signatureOfEndorser, signerAppropriateOrAgentAuthorized := false, lossFromBreachCents := 10000} == 10000)

-- endorser sig guaranty, signer lacked capacity (P01 P04 P16): (a)(3) warranty breached
#guard (guarantorLiabilityCents {kind := GuarantyKind.signatureOfEndorser, signerHadCapacity := false, lossFromBreachCents := 10000} == 10000)

-- endorser sig guaranty, transfer wrongful only (P01 P12): (d): signature guarantor does not warrant rightfulness
#guard (guarantorLiabilityCents {kind := GuarantyKind.signatureOfEndorser, transferRightful := false, lossFromBreachCents := 10000} == 0)

-- endorser sig guaranty, named owner will not be owner (P01 P09 P10): presentation warranties only made by special guarantor
#guard (guarantorLiabilityCents {kind := GuarantyKind.signatureOfEndorser, namedOwnerWillBeRegisteredOwner := false, lossFromBreachCents := 10000} == 0)

-- endorser sig guaranty, forged but no reliance (P01 P16): warranties run only to persons relying on the guaranty
#guard (guarantorLiabilityCents {kind := GuarantyKind.signatureOfEndorser, signatureGenuine := false, claimantRelied := false, lossFromBreachCents := 10000} == 0)

-- originator sig guaranty, forged (P05 P06 P16): (b)(1) breached
#guard (guarantorLiabilityCents {kind := GuarantyKind.signatureOfOriginator, signatureGenuine := false, lossFromBreachCents := 10000} == 10000)

-- originator sig guaranty, no capacity (P05 P08 P16): (b)(3) breached
#guard (guarantorLiabilityCents {kind := GuarantyKind.signatureOfOriginator, signerHadCapacity := false, lossFromBreachCents := 10000} == 10000)

-- originator sig guaranty, not appropriate, named owner was owner (P05 P07 P16): condition of (b)(2) met, warranty breached
#guard (guarantorLiabilityCents {kind := GuarantyKind.signatureOfOriginator, signerAppropriateOrAgentAuthorized := false, namedOwnerWasRegisteredOwner := true, lossFromBreachCents := 10000} == 10000)

-- originator sig guaranty, named owner was not owner only (P05 P07): guarantor makes no warranty as to that fact
#guard (guarantorLiabilityCents {kind := GuarantyKind.signatureOfOriginator, namedOwnerWasRegisteredOwner := false, lossFromBreachCents := 10000} == 0)

-- originator sig guaranty, will not be owner (P05 P10): only special guarantor warrants (c)(1)
#guard (guarantorLiabilityCents {kind := GuarantyKind.signatureOfOriginator, namedOwnerWillBeRegisteredOwner := false, lossFromBreachCents := 10000} == 0)

-- originator sig guaranty, liens (P05 P11): only special guarantor warrants (c)(2)
#guard (guarantorLiabilityCents {kind := GuarantyKind.signatureOfOriginator, transferFreeOfLiensAndClaims := false, lossFromBreachCents := 10000} == 0)

-- special guaranty, will not be owner (P09 P10 P16): (c)(1) breached
#guard (guarantorLiabilityCents {kind := GuarantyKind.specialSignatureOfOriginator, namedOwnerWillBeRegisteredOwner := false, lossFromBreachCents := 10000} == 10000)

-- special guaranty, liens (P09 P11 P16): (c)(2) breached
#guard (guarantorLiabilityCents {kind := GuarantyKind.specialSignatureOfOriginator, transferFreeOfLiensAndClaims := false, lossFromBreachCents := 10000} == 10000)

-- special guaranty, forged (P09 P06 P16): special guarantor makes (b) warranties
#guard (guarantorLiabilityCents {kind := GuarantyKind.specialSignatureOfOriginator, signatureGenuine := false, lossFromBreachCents := 10000} == 10000)

-- special guaranty, wrongful transfer only (P09 P12): (d): special guarantor does not otherwise warrant rightfulness
#guard (guarantorLiabilityCents {kind := GuarantyKind.specialSignatureOfOriginator, transferRightful := false, lossFromBreachCents := 10000} == 0)

-- endorsement guaranty, wrongful transfer (P13 P16): (e) warrants rightfulness in all respects
#guard (guarantorLiabilityCents {kind := GuarantyKind.endorsement, transferRightful := false, lossFromBreachCents := 10000} == 10000)

-- endorsement guaranty, capacity (P13 P04 P16): (e) includes (a) warranties
#guard (guarantorLiabilityCents {kind := GuarantyKind.endorsement, signerHadCapacity := false, lossFromBreachCents := 10000} == 10000)

-- endorsement guaranty, liens (P13 P11): (e) includes (a), not (c)
#guard (guarantorLiabilityCents {kind := GuarantyKind.endorsement, transferFreeOfLiensAndClaims := false, lossFromBreachCents := 10000} == 0)

-- endorsement guaranty, no breach (P13 P16): all warranties true
#guard (guarantorLiabilityCents {kind := GuarantyKind.endorsement, lossFromBreachCents := 10000} == 0)

-- instruction guaranty, wrongful transfer (P14 P16): (f) warrants rightfulness
#guard (guarantorLiabilityCents {kind := GuarantyKind.instruction, transferRightful := false, lossFromBreachCents := 7500} == 7500)

-- instruction guaranty, liens (P14 P11 P16): (f) includes (c) warranties
#guard (guarantorLiabilityCents {kind := GuarantyKind.instruction, transferFreeOfLiensAndClaims := false, lossFromBreachCents := 7500} == 7500)

-- instruction guaranty, forged, no reliance (P14 P16): no reliance, no liability
#guard (guarantorLiabilityCents {kind := GuarantyKind.instruction, signatureGenuine := false, claimantRelied := false, lossFromBreachCents := 7500} == 0)

-- instruction guaranty, named owner was not owner only (P14 P07): no warranty as to that fact; others true
#guard (guarantorLiabilityCents {kind := GuarantyKind.instruction, namedOwnerWasRegisteredOwner := false, lossFromBreachCents := 7500} == 0)

end CaliforniaLaw.COM.S8306
