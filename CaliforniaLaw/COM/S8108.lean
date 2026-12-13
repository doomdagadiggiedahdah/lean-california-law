/-!
# Commercial Code § 8108

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) A person who transfers a certificated security to a purchaser for value warrants to the purchaser, and an endorser, if the transfer is by endorsement, warrants to any subsequent purchaser, all of the following:

**P02** (1) The certificate is genuine and has not been materially altered.

**P03** (2) The transferor or endorser does not know of any fact that might impair the validity of the security.

**P04** (3) There is no adverse claim to the security.

**P05** (4) The transfer does not violate any restriction on transfer.

**P06** (5) If the transfer is by endorsement, the endorsement is made by an appropriate person, or if the endorsement is by an agent, the agent has actual authority to act on behalf of the appropriate person.

**P07** (6) The transfer is otherwise effective and rightful.

**P08** (b) A person who originates
an instruction for registration of transfer of an uncertificated security to a purchaser for value warrants to the purchaser all of the following:

**P09** (1) The instruction is made by an appropriate person, or if the instruction is by an agent, the agent has actual authority to act on behalf of the appropriate person.

**P10** (2) The security is valid.

**P11** (3) There is no adverse claim to the security.

**P12** (4) At the time the instruction is presented to the issuer, all of the following will be applicable:

**P13** (A) The purchaser will be entitled to the registration of transfer.

**P14** (B) The transfer will be registered by the issuer free from all liens, security interests, restrictions, and claims other than those specified in the instruction.

**P15** (C) The transfer will not violate any restriction on transfer.

**P16** (D) The
requested transfer will otherwise be effective and rightful.

**P17** (c) A person who transfers an uncertificated security to a purchaser for value and does not originate an instruction in connection with the transfer warrants all of the following:

**P18** (1) The uncertificated security is valid.

**P19** (2) There is no adverse claim to the security.

**P20** (3) The transfer does not violate any restriction on transfer.

**P21** (4) The transfer is otherwise effective and rightful.

**P22** (d) A person who endorses a security certificate warrants all of the following to the issuer:

**P23** (1) There is no adverse claim to the security.

**P24** (2) The endorsement is effective.

**P25** (e) A person who originates an instruction for registration of transfer of an uncertificated security warrants all of the following to the
issuer:

**P26** (1) The instruction is effective.

**P27** (2) At the time the instruction is presented to the issuer the purchaser will be entitled to the registration of transfer.

**P28** (f) A person who presents a certificated security for registration of transfer or for payment or exchange warrants to the issuer that the person is entitled to the registration, payment, or exchange, but a purchaser for value and without notice of adverse claims to whom transfer is registered warrants only that the person has no knowledge of any unauthorized signature in a necessary endorsement.

**P29** (g) If a person acts as agent of another in delivering a certificated security to a purchaser, the identity of the principal was known to the person to whom the certificate was delivered, and the certificate delivered by the agent was received by the agent from the principal or received by the agent from another person at the direction of
the principal, the person delivering the security certificate warrants only that the delivering person has authority to act for the principal and does not know of any adverse claim to the certificated security.

**P30** (h) A secured party who redelivers a security certificate received, or after payment and on order of the debtor delivers the security certificate to another person, makes only the warranties of an agent under subdivision (g).

**P31** (i) Except as otherwise provided in subdivision (g), a broker acting for a customer makes to the issuer and a purchaser the warranties provided in subdivisions (a) to (f), inclusive.

**P32** A broker that delivers a security certificate to its customer, or causes its customer to be registered as the owner of an uncertificated security, makes to the customer the warranties provided in subdivision (a) or (b), and has the rights and privileges of a purchaser under this section.

**P33** The warranties of and in favor of the broker acting as
an agent are in addition to applicable warranties given by and in favor of the customer.
-/

/-!
## Choices made where the text is open

- P29/P30: I read the agent and secured-party limits as cutting the (a) warranties down to 2, so if no (a) warranty would arise (no value, not a subsequent purchaser from an endorser) the count stays 0. Should the 2 apply regardless of value?
- P28: the proviso (purchaser for value without notice warrants only no knowledge of an unauthorized signature) changes the content, not the count of one warranty. The header has no fact for it. Is that the intended reading?
- P01: for a subsequent purchaser from an endorser I count (a) as 6 if transferByEndorsement is true and 5 otherwise, though an endorser's warranty to a subsequent purchaser presupposes endorsement. The header does not tie the two flags together.
- P31-P33: broker rules are not modelled (the header says so).
- Agent delivering for a known principal (g), or secured party redelivering (h), where the purchaser did not give value: (g) speaks of "a purchaser" without requiring value, so the count could be 2 or 0.
- A subsequent purchaser from an endorser where the transfer is not marked as by endorsement: facts are inconsistent.
-/

/-!
## Points a checker marked as unclear or missing

- P29/P30. The code treats (g)/(h) only as limits on (a), giving 0 when the purchaser gave no value. (g) says an agent delivering 'to a purchaser' warrants authority and lack of knowledge of adverse claims, without saying 'for value', so it could be an independent source of 2 warranties. Both readings are fair.
- the count of (b) as 7 treats (4)(A)-(D) as four warranties. The count of (a) as 5 without endorsement drops (a)(5). Both are counting conventions the text allows.
- recipientIsSubsequentPurchaserFromEndorser can be true while transferByEndorsement is false. The code then gives 5 warranties to a non-value recipient. By the words, the endorser-to-subsequent-purchaser warranty exists only 'if the transfer is by endorsement'. The combination is internally inconsistent ('from an endorser'), so it is not listed as a counterexample.
- broker rules P31-P33 are not modeled. A broker delivering to its own customer makes the (a)/(b) warranties to the customer (P32), and its warranties are cumulative with the customer's (P33). These cannot be expressed.
- under (f) the protected-presenter proviso changes the content of the warranty, not the count. A count-based output cannot show this.
-/

namespace CaliforniaLaw.COM.S8108

/-- Which warranty subdivision's transaction this is (P01-P28). -/
inductive Kind where
  /-- (a) Transfer of a certificated security (P01-P07). -/
  | transferCertificated
  /-- (b) Originating an instruction to register transfer of an uncertificated security to a purchaser for value (P08-P16). -/
  | instructionToPurchaser
  /-- (c) Transfer of an uncertificated security to a purchaser for value without originating an instruction (P17-P21). -/
  | uncertificatedNoInstruction
  /-- (d) Endorsing a security certificate, warranties to the issuer (P22-P24). -/
  | endorserToIssuer
  /-- (e) Originating an instruction for registration, warranties to the issuer (P25-P27). -/
  | instructionToIssuer
  /-- (f) Presenting a certificated security for registration, payment or exchange, warranties to the issuer (P28). -/
  | presenter
  deriving DecidableEq, Repr

/-- Facts about one warrantor and one transaction. -/
structure Case where
  /-- Which subdivision's transaction this is (P01-P28). -/
  kind : Kind := Kind.transferCertificated
  /-- The recipient is a purchaser who gave value (P01, P08, P17). -/
  purchaserGaveValue : Bool := true
  /-- For `transferCertificated`: the transfer is by endorsement (P01, P06). Warranty (a)(5) applies only then. -/
  transferByEndorsement : Bool := false
  /-- For `transferCertificated`: the recipient is a subsequent purchaser from an endorser, not the endorser's own transferee. An endorser warrants to any subsequent purchaser, whether or not that purchaser gave value (P01). -/
  recipientIsSubsequentPurchaserFromEndorser : Bool := false
  /-- For `transferCertificated`: the warrantor acts as agent delivering the certificated security to a purchaser, the principal's identity was known to the recipient, and the certificate came from the principal or at the principal's direction (P29). Not available for uncertificated securities. -/
  agentDeliveringKnownPrincipal : Bool := false
  /-- For `transferCertificated`: the warrantor is a secured party who redelivers a certificate received, or after payment and on the debtor's order delivers it to another person (P30). -/
  securedPartyRedelivering : Bool := false
  deriving DecidableEq, Repr

/-- Number of separate warranties the warrantor makes in this transaction. Each numbered item counts one; in (b), (4)(A)-(D) count four separately, so (b) = 3 + 4 = 7.
(a) = 6 with endorsement, 5 without; it applies to the direct transferee only if value was given, and to a subsequent purchaser from an endorser regardless of value; otherwise 0.
(c) = 4 and (b) = 7 only if the purchaser gave value, else 0. (d) = 2, (e) = 2, (f) = 1.
(g) and (h), only for certificated delivery, replace the (a) count with 2 (authority to act for the principal; no knowledge of adverse claim).
Does NOT cover broker rules or remedies. -/
-- (a) "A person who transfers a certificated security to a purchaser for value warrants ... and an
--     endorser, if the transfer is by endorsement, warrants to any subsequent purchaser": six items
--     (five without endorsement, since (5) applies only "If the transfer is by endorsement").
-- (b) three items plus (4)(A)-(D) = 7, to a purchaser for value.
-- (c) four items, to a purchaser for value.  (d) 2.  (e) 2.
-- (f) "warrants to the issuer that the person is entitled": 1. The proviso for a purchaser for value
--     without notice changes WHAT is warranted (only no knowledge of unauthorized signature), still
--     one warranty, so the count is 1 either way.
-- (g) agent "warrants only that the delivering person has authority to act for the principal and
--     does not know of any adverse claim": 2. (h) secured party "makes only the warranties of an
--     agent under subdivision (g)": 2. Read as limiting the (a) warranties, so they apply only where
--     (a) warranties would arise; otherwise 0. (Listed in the open points above.)
def warrantyCount (c : Case) : Nat :=
  match c.kind with
  | Kind.transferCertificated =>
    if c.purchaserGaveValue || c.recipientIsSubsequentPurchaserFromEndorser then
      if c.agentDeliveringKnownPrincipal || c.securedPartyRedelivering then 2
      else if c.transferByEndorsement then 6 else 5
    else 0
  | Kind.instructionToPurchaser => if c.purchaserGaveValue then 7 else 0
  | Kind.uncertificatedNoInstruction => if c.purchaserGaveValue then 4 else 0
  | Kind.endorserToIssuer => 2
  | Kind.instructionToIssuer => 2
  | Kind.presenter => 1

#guard warrantyCount {} == 5
#guard warrantyCount { transferByEndorsement := true } == 6
#guard warrantyCount { purchaserGaveValue := false } == 0
#guard warrantyCount { purchaserGaveValue := false, transferByEndorsement := true, recipientIsSubsequentPurchaserFromEndorser := true } == 6
#guard warrantyCount { agentDeliveringKnownPrincipal := true } == 2
#guard warrantyCount { securedPartyRedelivering := true, transferByEndorsement := true } == 2
#guard warrantyCount { agentDeliveringKnownPrincipal := true, purchaserGaveValue := false } == 0
#guard warrantyCount { kind := Kind.instructionToPurchaser } == 7
#guard warrantyCount { kind := Kind.instructionToPurchaser, purchaserGaveValue := false } == 0
#guard warrantyCount { kind := Kind.uncertificatedNoInstruction } == 4
#guard warrantyCount { kind := Kind.uncertificatedNoInstruction, purchaserGaveValue := false } == 0
#guard warrantyCount { kind := Kind.endorserToIssuer, purchaserGaveValue := false } == 2
#guard warrantyCount { kind := Kind.instructionToIssuer } == 2
#guard warrantyCount { kind := Kind.presenter } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- certificated, no endorsement, value (P01 P02 P03 P04 P05 P07): (a)(1)-(4),(6); (5) only for endorsement
#guard (warrantyCount {kind := Kind.transferCertificated} == 5)

-- certificated by endorsement, value (P01 P06): all six of (a)
#guard (warrantyCount {kind := Kind.transferCertificated, transferByEndorsement := true} == 6)

-- certificated, no value, direct transferee (P01): (a) runs to a purchaser for value
#guard (warrantyCount {kind := Kind.transferCertificated, purchaserGaveValue := false} == 0)

-- endorser to subsequent purchaser without value (P01 P06): endorser warrants to any subsequent purchaser
#guard (warrantyCount {kind := Kind.transferCertificated, purchaserGaveValue := false, transferByEndorsement := true, recipientIsSubsequentPurchaserFromEndorser := true} == 6)

-- endorser to subsequent purchaser with value (P01 P06): all six (a) warranties
#guard (warrantyCount {kind := Kind.transferCertificated, transferByEndorsement := true, recipientIsSubsequentPurchaserFromEndorser := true} == 6)

-- agent delivering for known principal (P29): (g) agent warrants only authority and no knowledge of adverse claim
#guard (warrantyCount {kind := Kind.transferCertificated, agentDeliveringKnownPrincipal := true} == 2)

-- agent delivering, endorsed (P29): (g) 'warrants only' two
#guard (warrantyCount {kind := Kind.transferCertificated, transferByEndorsement := true, agentDeliveringKnownPrincipal := true} == 2)

-- secured party redelivering (P30): (h) only the warranties of an agent under (g)
#guard (warrantyCount {kind := Kind.transferCertificated, securedPartyRedelivering := true} == 2)

-- instruction to purchaser for value (P08 P09 P10 P11 P12 P13 P14 P15 P16): 3 + 4 sub-items
#guard (warrantyCount {kind := Kind.instructionToPurchaser} == 7)

-- instruction to purchaser without value (P08): (b) runs to purchaser for value
#guard (warrantyCount {kind := Kind.instructionToPurchaser, purchaserGaveValue := false} == 0)

-- instruction, agent flag ignored (P08 P29): (g) concerns certificated securities only
#guard (warrantyCount {kind := Kind.instructionToPurchaser, agentDeliveringKnownPrincipal := true} == 7)

-- uncertificated no instruction, value (P17 P18 P19 P20 P21): four warranties of (c)
#guard (warrantyCount {kind := Kind.uncertificatedNoInstruction} == 4)

-- uncertificated no instruction, no value (P17): (c) needs purchaser for value
#guard (warrantyCount {kind := Kind.uncertificatedNoInstruction, purchaserGaveValue := false} == 0)

-- endorser to issuer (P22 P23 P24): two warranties of (d)
#guard (warrantyCount {kind := Kind.endorserToIssuer} == 2)

-- endorser to issuer, no value (P22): (d) does not depend on value
#guard (warrantyCount {kind := Kind.endorserToIssuer, purchaserGaveValue := false} == 2)

-- instruction to issuer (P25 P26 P27): two warranties of (e)
#guard (warrantyCount {kind := Kind.instructionToIssuer} == 2)

-- presenter (P28): (f) single warranty
#guard (warrantyCount {kind := Kind.presenter} == 1)

-- presenter, no value (P28): (f) does not depend on value
#guard (warrantyCount {kind := Kind.presenter, purchaserGaveValue := false} == 1)

end CaliforniaLaw.COM.S8108
