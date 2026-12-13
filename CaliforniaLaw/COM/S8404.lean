/-!
# Commercial Code § 8404

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) Except as otherwise provided in Section 8406, an issuer is liable for wrongful registration of transfer if the issuer has registered a transfer of a security to a person not entitled to it, and the transfer was registered in any of the following circumstances:

**P02** (1) Pursuant to an ineffective endorsement or instruction.

**P03** (2) After a demand that the issuer not register transfer became effective under subdivision (a) of Section 8403(a) and the issuer did not comply with subdivision (b) of Section 8403.

**P04** (3) After the issuer had been served with an injunction, restraining order, or other legal process enjoining it from registering the transfer, issued by a court of competent jurisdiction, and the issuer had a reasonable opportunity to act on the injunction, restraining order, or other legal process.

**P05** (4) By an issuer acting in collusion with the wrongdoer.

**P06** (b) An issuer that is liable for wrongful registration of transfer under subdivision (a) on demand shall provide the person entitled to the security with a like certificated or uncertificated security, and any payments or distributions that the person did not receive as a result of the wrongful registration.

**P07** If an overissue would result, the issuer’s liability to provide the person with a like security is governed by Section 8210.

**P08** (c) Except as otherwise provided in subdivision (a) or in a law relating to the collection of taxes, an issuer is not liable to an owner or other person suffering loss as a result of the registration of a transfer of a security if registration was made pursuant to an effective endorsement or instruction.
-/

/-!
## Choices made where the text is open

- P03 refers to "subdivision (a) of Section 8403(a)", which looks like a drafting slip. I used the given Bool demandNotToRegisterEffective unchanged.
- Subdivision (c) says an issuer is not liable on an effective endorsement "except as otherwise provided in subdivision (a) or in a law relating to the collection of taxes". issuerLiable is only about (a), so tax-law liability (taxCollectionLawLiability) is not used. Should a combined liability function be added?
-/

namespace CaliforniaLaw.COM.S8404

/-- Facts about an issuer's registration of transfer of a security. -/
structure Case where
  /-- P01: the issuer registered a transfer of a security. -/
  issuerRegisteredTransfer : Bool := false
  /-- P01: the transfer was to a person not entitled to the security. -/
  transfereeNotEntitled : Bool := false
  /-- P02: registered pursuant to an ineffective endorsement or instruction. -/
  ineffectiveEndorsementOrInstruction : Bool := false
  /-- P03: a demand that the issuer not register transfer had become effective under Section 8403(a) before registration. -/
  demandNotToRegisterEffective : Bool := false
  /-- P03: the issuer complied with Section 8403(b) regarding that demand. -/
  issuerComplied8403b : Bool := false
  /-- P04: before registration the issuer had been served with an injunction, restraining order or other legal process from a court of competent jurisdiction enjoining the registration. -/
  servedWithInjunction : Bool := false
  /-- P04: the issuer had a reasonable opportunity to act on it. -/
  reasonableOpportunityToAct : Bool := false
  /-- P05: the issuer acted in collusion with the wrongdoer. -/
  issuerColluded : Bool := false
  /-- P01: Section 8406 provides otherwise for this situation (one yes/no, decided by that section). -/
  section8406Excepts : Bool := false
  /-- P08: the registration was made pursuant to an effective endorsement or instruction. -/
  effectiveEndorsementOrInstruction : Bool := false
  /-- P08: a law relating to the collection of taxes makes the issuer liable. -/
  taxCollectionLawLiability : Bool := false
  deriving DecidableEq, Repr

/-- True if the issuer is liable for wrongful registration of transfer under subdivision (a) (P01-P05). Does NOT cover the content of the remedy in (b), nor the overissue rule. -/
-- "(a) Except as otherwise provided in Section 8406, an issuer is liable for wrongful registration of transfer
-- if the issuer has registered a transfer of a security to a person not entitled to it, and the transfer was
-- registered in any of the following circumstances: (1) Pursuant to an ineffective endorsement or instruction.
-- (2) After a demand ... became effective ... and the issuer did not comply with ... (b) of Section 8403.
-- (3) After the issuer had been served with an injunction ... and the issuer had a reasonable opportunity to
-- act ... (4) By an issuer acting in collusion with the wrongdoer."
-- "any of" -> the four circumstances are alternatives; within (2) and (3) both parts are required.
-- Subdivision (c) (no liability on an effective endorsement) is "except as otherwise provided in (a)",
-- so an effective endorsement does not defeat circumstances (2)-(4); it needs no separate test.
def issuerLiable (c : Case) : Bool :=
  !c.section8406Excepts && c.issuerRegisteredTransfer && c.transfereeNotEntitled &&
  (c.ineffectiveEndorsementOrInstruction ||
   (c.demandNotToRegisterEffective && !c.issuerComplied8403b) ||
   (c.servedWithInjunction && c.reasonableOpportunityToAct) ||
   c.issuerColluded)

def base : Case := { issuerRegisteredTransfer := true, transfereeNotEntitled := true }

#guard !issuerLiable base
#guard issuerLiable { base with ineffectiveEndorsementOrInstruction := true }
#guard issuerLiable { base with demandNotToRegisterEffective := true }
#guard !issuerLiable { base with demandNotToRegisterEffective := true, issuerComplied8403b := true }
#guard issuerLiable { base with servedWithInjunction := true, reasonableOpportunityToAct := true }
#guard !issuerLiable { base with servedWithInjunction := true }
#guard issuerLiable { base with issuerColluded := true }
#guard !issuerLiable { base with issuerColluded := true, section8406Excepts := true }
#guard !issuerLiable { base with ineffectiveEndorsementOrInstruction := true, transfereeNotEntitled := false }
#guard !issuerLiable { base with ineffectiveEndorsementOrInstruction := true, issuerRegisteredTransfer := false }
#guard issuerLiable { base with effectiveEndorsementOrInstruction := true, issuerColluded := true }
#guard !issuerLiable { base with effectiveEndorsementOrInstruction := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ineffective endorsement (P01 P02): circumstance (1)
#guard (issuerLiable { issuerRegisteredTransfer := true, transfereeNotEntitled := true, ineffectiveEndorsementOrInstruction := true } == true)

-- demand effective, not complied (P01 P03): circumstance (2)
#guard (issuerLiable { issuerRegisteredTransfer := true, transfereeNotEntitled := true, demandNotToRegisterEffective := true, issuerComplied8403b := false } == true)

-- demand effective, complied (P01 P03): (2) requires noncompliance with 8403(b)
#guard (issuerLiable { issuerRegisteredTransfer := true, transfereeNotEntitled := true, demandNotToRegisterEffective := true, issuerComplied8403b := true } == false)

-- no demand, did not comply (P01 P03): (2) requires an effective demand
#guard (issuerLiable { issuerRegisteredTransfer := true, transfereeNotEntitled := true, demandNotToRegisterEffective := false, issuerComplied8403b := false } == false)

-- injunction with reasonable opportunity (P01 P04): circumstance (3)
#guard (issuerLiable { issuerRegisteredTransfer := true, transfereeNotEntitled := true, servedWithInjunction := true, reasonableOpportunityToAct := true } == true)

-- injunction without reasonable opportunity (P01 P04): (3) requires reasonable opportunity to act
#guard (issuerLiable { issuerRegisteredTransfer := true, transfereeNotEntitled := true, servedWithInjunction := true, reasonableOpportunityToAct := false } == false)

-- collusion (P01 P05): circumstance (4)
#guard (issuerLiable { issuerRegisteredTransfer := true, transfereeNotEntitled := true, issuerColluded := true } == true)

-- no listed circumstance (P01): liability requires one of the four circumstances
#guard (issuerLiable { issuerRegisteredTransfer := true, transfereeNotEntitled := true } == false)

-- transferee entitled (P01): must be a transfer to a person not entitled
#guard (issuerLiable { issuerRegisteredTransfer := true, transfereeNotEntitled := false, ineffectiveEndorsementOrInstruction := true, issuerColluded := true } == false)

-- no registration (P01): issuer must have registered a transfer
#guard (issuerLiable { issuerRegisteredTransfer := false, transfereeNotEntitled := true, issuerColluded := true } == false)

-- section 8406 excepts (P01): except as otherwise provided in 8406
#guard (issuerLiable { issuerRegisteredTransfer := true, transfereeNotEntitled := true, ineffectiveEndorsementOrInstruction := true, section8406Excepts := true } == false)

-- collusion even with effective endorsement (P01 P05 P08): (c) yields to subdivision (a); collusion is circumstance (4)
#guard (issuerLiable { issuerRegisteredTransfer := true, transfereeNotEntitled := true, effectiveEndorsementOrInstruction := true, issuerColluded := true } == true)

-- effective endorsement, no circumstance (P01 P08): no (a) circumstance
#guard (issuerLiable { issuerRegisteredTransfer := true, transfereeNotEntitled := true, effectiveEndorsementOrInstruction := true } == false)

-- tax law only does not create (a) liability (P01 P08): function covers liability under (a) only
#guard (issuerLiable { issuerRegisteredTransfer := true, transfereeNotEntitled := true, effectiveEndorsementOrInstruction := true, taxCollectionLawLiability := true } == false)

-- multiple circumstances (P01 P02 P04 P05): any of the circumstances suffices
#guard (issuerLiable { issuerRegisteredTransfer := true, transfereeNotEntitled := true, ineffectiveEndorsementOrInstruction := true, servedWithInjunction := true, reasonableOpportunityToAct := true, issuerColluded := true } == true)

-- 8406 excepts collusion case (P01): 8406 exception overrides
#guard (issuerLiable { issuerRegisteredTransfer := true, transfereeNotEntitled := true, issuerColluded := true, section8406Excepts := true } == false)

-- reasonable opportunity without injunction (P04): (3) requires service of injunction
#guard (issuerLiable { issuerRegisteredTransfer := true, transfereeNotEntitled := true, servedWithInjunction := false, reasonableOpportunityToAct := true } == false)

-- defaults (P01): nothing registered
#guard (issuerLiable {} == false)

end CaliforniaLaw.COM.S8404
