/-!
# Commercial Code § 8204

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** A restriction on transfer of a security imposed by the issuer, even if otherwise lawful, is ineffective against a person without knowledge of the restriction unless either of the following applies:

**P02** (1) The security is certificated and the restriction is noted conspicuously on the security certificate.

**P03** (2) The security is uncertificated and the registered owner has been notified of the restriction.
-/

/-!
## Points a checker marked as unclear or missing

- Output 0 means 'this section does not make it ineffective'. It does not mean 'effective'. That covers persons with knowledge and restrictions not imposed by the issuer, which is a fair reading of a section that only states when a restriction is ineffective.
- 'Noted but not conspicuously' cannot be expressed separately; it is treated the same as not noted. That matches the text.
-/

namespace CaliforniaLaw.COM.S8204

/-- Facts about an issuer's restriction on transfer of a security and a person affected (COM 8204). -/
structure Case where
  /-- The restriction on transfer was imposed by the issuer (P01). -/
  imposedByIssuer : Bool := true
  /-- The person against whom the restriction is asserted has knowledge of the restriction (P01). -/
  personHasKnowledge : Bool := false
  /-- The security is certificated (true) or uncertificated (false) (P02, P03). -/
  certificated : Bool := true
  /-- For a certificated security: the restriction is noted conspicuously on the security certificate (P02). -/
  notedConspicuouslyOnCertificate : Bool := false
  /-- For an uncertificated security: the registered owner has been notified of the restriction (P03). -/
  registeredOwnerNotified : Bool := false
  deriving DecidableEq, Repr

/-- Helper: either exception applies. -/
-- "(1) The security is certificated and the restriction is noted conspicuously on the security certificate.
--  (2) The security is uncertificated and the registered owner has been notified of the restriction."
def exceptionApplies (c : Case) : Bool :=
  (c.certificated && c.notedConspicuouslyOnCertificate) ||
  (!c.certificated && c.registeredOwnerNotified)

/-- 1 if this section makes the restriction ineffective against the person (issuer-imposed, person without knowledge, and neither the certificated-and-noted nor the uncertificated-and-owner-notified condition holds); 0 if this section does not make it ineffective (effectiveness then depends on other law). -/
-- "A restriction on transfer of a security imposed by the issuer, even if otherwise lawful, is
--  ineffective against a person without knowledge of the restriction unless either of the following applies"
def restrictionIneffective (c : Case) : Nat :=
  if c.imposedByIssuer && !c.personHasKnowledge && !exceptionApplies c then 1 else 0

#guard restrictionIneffective {} == 1
#guard restrictionIneffective { personHasKnowledge := true } == 0
#guard restrictionIneffective { imposedByIssuer := false } == 0
#guard restrictionIneffective { notedConspicuouslyOnCertificate := true } == 0
#guard restrictionIneffective { certificated := false } == 1
#guard restrictionIneffective { certificated := false, registeredOwnerNotified := true } == 0
#guard restrictionIneffective { certificated := false, notedConspicuouslyOnCertificate := true } == 1
#guard restrictionIneffective { registeredOwnerNotified := true } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- certificated, not noted, no knowledge (P01 P02): no exception applies
#guard (restrictionIneffective {} == 1)

-- certificated, noted (P02): exception (1)
#guard (restrictionIneffective {notedConspicuouslyOnCertificate := true} == 0)

-- person has knowledge (P01): only ineffective against persons without knowledge
#guard (restrictionIneffective {personHasKnowledge := true} == 0)

-- uncertificated, not notified (P03): no exception
#guard (restrictionIneffective {certificated := false} == 1)

-- uncertificated, notified (P03): exception (2)
#guard (restrictionIneffective {certificated := false, registeredOwnerNotified := true} == 0)

-- certificated, owner notified but not noted (P02 P03): (2) applies only to uncertificated
#guard (restrictionIneffective {registeredOwnerNotified := true} == 1)

-- uncertificated, noted flag but not notified (P02 P03): (1) applies only to certificated
#guard (restrictionIneffective {certificated := false, notedConspicuouslyOnCertificate := true} == 1)

-- not imposed by issuer (P01): section covers issuer restrictions only
#guard (restrictionIneffective {imposedByIssuer := false} == 0)

-- knowledge and certificated noted (P01 P02): both knowledge and noting defeat the rule
#guard (restrictionIneffective {personHasKnowledge := true, notedConspicuouslyOnCertificate := true} == 0)

-- uncertificated, both flags (P03): owner notified
#guard (restrictionIneffective {certificated := false, registeredOwnerNotified := true, notedConspicuouslyOnCertificate := true} == 0)

-- certificated, both flags (P02): noted on certificate
#guard (restrictionIneffective {registeredOwnerNotified := true, notedConspicuouslyOnCertificate := true} == 0)

-- not issuer, uncertificated, not notified (P01): section covers issuer restrictions only
#guard (restrictionIneffective {imposedByIssuer := false, certificated := false} == 0)

-- knowledge and uncertificated not notified (P01 P03): knowledge defeats the rule
#guard (restrictionIneffective {personHasKnowledge := true, certificated := false} == 0)

end CaliforniaLaw.COM.S8204
