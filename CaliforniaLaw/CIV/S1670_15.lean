/-!
# Civil Code § 1670.15

Status: **passed**

## The law

Stats. 2025, Ch. 350, Sec. 1 (SB 82, 2025-26 session). In force from 2026-01-01.

**P01** (a) As used in this section, the following definitions shall apply:

**P02** (1) “Consumer” has the same meaning as defined in subdivision (c) of Section 302 of the Business and Professions Code.

**P03** (2) “Consumer use agreement” means a contract between a person and a consumer that the consumer enters into in order to use, receive, or otherwise enjoy a good, service, money, or credit.

**P04** (3) “Person” has the same meaning as defined in subdivision (d) of Section 302 of the Business and Professions Code.

**P05** (b) Dispute resolution terms and conditions of a consumer use agreement shall be limited to the use, payment, or provision of the good, service, money, or credit provided by that consumer use agreement.

**P06** (c) A waiver of the provisions of this section is contrary to public policy and void and unenforceable.

**P07** (d) This section shall be liberally construed for the purpose of protecting consumers.

**P08** (e) The duties and obligations imposed by this section are cumulative with duties or obligations imposed under any other law, shall not be construed to relieve any party from any duties or obligations imposed under any other law, and do not limit any rights or remedies under any other law.
-/

/-!
## Choices made where the text is open

- Liberal construction (P07) might widen what counts as a dispute resolution term or narrow what counts as "limited to" use, payment or provision. I did not model any effect.
- The definitions of "consumer" and "person" are in Bus. & Prof. Code 302, which is not in this text. "Person" has no field in the header, so I assumed it is satisfied.
- The section does not say what happens to a term that violates (b), for example whether it is void. The function only returns 0 for a violation.
- Agreement marked as a consumer use agreement but isConsumer is false: the definition of consumer use agreement already requires a consumer, so the facts conflict and the result is not fixed by the text.
-/

/-!
## Points a checker marked as unclear or missing

- the model requires isConsumer separately from isConsumerUseAgreement, even though P03's definition already implies a consumer. The two can disagree only if the inputs are inconsistent.
- 'consumer' and 'person' come from Bus. & Prof. Code 302(c)/(d), which is not in the section. The model reduces them to yes/no fields.
-/

namespace CaliforniaLaw.CIV.S1670_15

/-- A dispute resolution term in a consumer use agreement (CIV 1670.15 P05). -/
structure Case where
  /-- The agreement is a contract between a person and a consumer that the consumer enters into to use, receive or enjoy a good, service, money or credit (P03). -/
  isConsumerUseAgreement : Bool := false
  /-- The other party is a "consumer" as defined in Bus. & Prof. Code 302(c) (P02); one yes/no field. -/
  isConsumer : Bool := false
  /-- The term in question is a dispute resolution term or condition of the agreement (P05). -/
  isDisputeResolutionTerm : Bool := false
  /-- The term is limited to the use, payment, or provision of the good, service, money or credit provided by this agreement (P05). -/
  limitedToUsePaymentOrProvision : Bool := false
  /-- The consumer purportedly waived the protection of this section (P06). -/
  consumerWaivedSection : Bool := false
  deriving DecidableEq, Repr

/- P05: "Dispute resolution terms and conditions of a consumer use agreement shall be limited to the use, payment, or provision of the good, service, money, or credit provided by that consumer use agreement."
   P06: "A waiver of the provisions of this section is contrary to public policy and void and unenforceable." So the waiver field is ignored.
   A term violates (b) only if it is a dispute resolution term of a consumer use agreement with a consumer and is not so limited. -/
/-- Whether the dispute resolution term complies with the section: 1 if it is permitted, 0 if it violates subdivision (b).
Waiver is void (P06), so it does not change the answer. Does NOT cover remedies, or other laws (P08). -/
def termComplies (c : Case) : Nat :=
  if c.isConsumerUseAgreement && c.isConsumer && c.isDisputeResolutionTerm && !c.limitedToUsePaymentOrProvision then 0 else 1

#guard termComplies { isConsumerUseAgreement := true, isConsumer := true, isDisputeResolutionTerm := true } == 0
#guard termComplies { isConsumerUseAgreement := true, isConsumer := true, isDisputeResolutionTerm := true, limitedToUsePaymentOrProvision := true } == 1
#guard termComplies { isConsumerUseAgreement := true, isConsumer := true, isDisputeResolutionTerm := true, consumerWaivedSection := true } == 0
#guard termComplies { isConsumerUseAgreement := true, isConsumer := true, isDisputeResolutionTerm := true, limitedToUsePaymentOrProvision := true, consumerWaivedSection := true } == 1
#guard termComplies { isConsumer := true, isDisputeResolutionTerm := true } == 1
#guard termComplies { isConsumerUseAgreement := true, isDisputeResolutionTerm := true } == 1
#guard termComplies { isConsumerUseAgreement := true, isConsumer := true } == 1
#guard termComplies {} == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- unlimited dispute term (P03 P05): dispute terms must be limited to the agreement's good/service
#guard (termComplies {isConsumerUseAgreement := true, isConsumer := true, isDisputeResolutionTerm := true, limitedToUsePaymentOrProvision := false} == 0)

-- limited dispute term (P05): limited as required
#guard (termComplies {isConsumerUseAgreement := true, isConsumer := true, isDisputeResolutionTerm := true, limitedToUsePaymentOrProvision := true} == 1)

-- waiver does not save unlimited term (P05 P06): waiver is void
#guard (termComplies {isConsumerUseAgreement := true, isConsumer := true, isDisputeResolutionTerm := true, limitedToUsePaymentOrProvision := false, consumerWaivedSection := true} == 0)

-- waiver with limited term (P05 P06): term is limited; waiver irrelevant
#guard (termComplies {isConsumerUseAgreement := true, isConsumer := true, isDisputeResolutionTerm := true, limitedToUsePaymentOrProvision := true, consumerWaivedSection := true} == 1)

-- not a consumer use agreement (P03 P05): subdivision (b) only governs consumer use agreements
#guard (termComplies {isConsumerUseAgreement := false, isConsumer := true, isDisputeResolutionTerm := true, limitedToUsePaymentOrProvision := false} == 1)

-- not a dispute resolution term (P05): (b) limits only dispute resolution terms
#guard (termComplies {isConsumerUseAgreement := true, isConsumer := true, isDisputeResolutionTerm := false, limitedToUsePaymentOrProvision := false} == 1)

-- all defaults (P05): nothing triggers (b)
#guard (termComplies {} == 1)

-- not CUA, limited (P05): no violation
#guard (termComplies {isConsumerUseAgreement := false, isConsumer := true, isDisputeResolutionTerm := true, limitedToUsePaymentOrProvision := true} == 1)

-- not dispute term, waived (P05 P06): (b) not engaged
#guard (termComplies {isConsumerUseAgreement := true, isConsumer := true, isDisputeResolutionTerm := false, consumerWaivedSection := true} == 1)

-- not CUA, waived, unlimited (P05 P06): (b) not engaged
#guard (termComplies {isConsumerUseAgreement := false, isConsumer := true, isDisputeResolutionTerm := true, consumerWaivedSection := true} == 1)

-- neither CUA nor dispute term (P05): (b) not engaged
#guard (termComplies {isConsumerUseAgreement := false, isConsumer := true, isDisputeResolutionTerm := false} == 1)

-- unlimited dispute term, waived and default limited flag (P05 P06): default limited flag is false; waiver void
#guard (termComplies {isConsumerUseAgreement := true, isConsumer := true, isDisputeResolutionTerm := true, consumerWaivedSection := true} == 0)

end CaliforniaLaw.CIV.S1670_15
