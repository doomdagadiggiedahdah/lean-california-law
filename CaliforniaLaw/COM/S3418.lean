/-!
# Commercial Code § 3418

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) Except as provided in subdivision (c), if the drawee of a draft pays or accepts the draft and the drawee acted on the mistaken belief that (1) payment of the draft had not been stopped pursuant to Section 4403 or (2) the signature of the drawer of the draft was authorized, the drawee may recover the amount of the draft from the person to whom or for whose benefit payment was made or, in the case of acceptance, may revoke the acceptance.

**P02** Rights of the drawee under this subdivision are not affected by failure of the drawee to exercise
ordinary care in paying or accepting the draft.

**P03** (b) Except as provided in subdivision (c), if an instrument has been paid or accepted by mistake and the case is not covered by subdivision (a), the person paying or accepting may, to the extent permitted by the law governing mistake and restitution, (1) recover the payment from the person to whom or for whose benefit payment was made or (2) in the case of acceptance, may revoke the acceptance.

**P04** (c) The remedies provided by subdivision (a) or (b) may not be asserted against a person who took the instrument in good faith and for value or who in good faith changed position in reliance on the payment or acceptance.

**P05** This subdivision does not limit remedies provided by Section 3417 or 4407.

**P06** (d) Notwithstanding Section 4215, if an instrument is paid or accepted by mistake and
the payor or acceptor recovers payment or revokes acceptance under subdivision (a) or (b), the instrument is deemed not to have been paid or accepted and is treated as dishonored, and the person from whom payment is recovered has rights as a person entitled to enforce the dishonored instrument.
-/

/-!
## Choices made where the text is open

- P04: "good faith and for value" is read as both required; "or who in good faith changed position" as a separate ground. Either blocks both (a) and (b).
- P03: "the case is not covered by subdivision (a)" is read as (a)'s conditions not being met; a case blocked only by (c) still counts as covered by (a), so (b) does not apply to it either way.
- P03: whether "paid or accepted by mistake" in (b) is needed on top of the law-permits flag; I require both.
- P01: (a) is applied without requiring paidOrAcceptedByMistake, since the mistaken belief is the mistake.
- A drawee who acted on one of the (a) mistaken beliefs but where the separate "paid or accepted by mistake" flag is false: (a) does not mention that flag, but a payment on a mistaken belief is itself a mistake, so the flag combination may be inconsistent.
-/

/-!
## Points a checker marked as unclear or missing

- 'took the instrument in good faith and for value' is one combined flag. That matches the conjunction in P04.
- P05 (remedies under 3417/4407 are preserved) and P06 (treatment as dishonored) are outside remedyAvailable. Its doc states this.
-/

namespace CaliforniaLaw.COM.S3418

/-- Whether the instrument was paid or accepted (P01, P03). -/
inductive Action where
  /-- The instrument was paid. -/
  | paid
  /-- The instrument was accepted. -/
  | accepted
  deriving DecidableEq, Repr

/-- Facts about an instrument paid or accepted by mistake (P01-P06). -/
structure Case where
  /-- Whether the instrument was paid or accepted (P01, P03). -/
  action : Action := Action.paid
  /-- The instrument is a draft and the payor/acceptor is its drawee (P01). -/
  isDraftPaidOrAcceptedByDrawee : Bool := false
  /-- The drawee acted on the mistaken belief that payment of the draft had not been stopped under Section 4403 (P01(1)). -/
  mistakenBeliefPaymentNotStopped : Bool := false
  /-- The drawee acted on the mistaken belief that the drawer's signature was authorized (P01(2)). -/
  mistakenBeliefDrawerSignatureAuthorized : Bool := false
  /-- The instrument was paid or accepted by some mistake of any kind (P03). -/
  paidOrAcceptedByMistake : Bool := false
  /-- The law governing mistake and restitution permits recovery or revocation in this situation; one yes/no left to other law (P03). Used only when P01 does not cover the case. -/
  mistakeAndRestitutionLawPermits : Bool := false
  /-- The person from whom recovery is sought took the instrument in good faith and for value (P04). -/
  tookInGoodFaithAndForValue : Bool := false
  /-- That person in good faith changed position in reliance on the payment or acceptance (P04). -/
  changedPositionInGoodFaith : Bool := false
  deriving DecidableEq, Repr

-- (a): "if the drawee of a draft pays or accepts the draft and the drawee acted on the
-- mistaken belief that (1) payment of the draft had not been stopped ... or (2) the
-- signature of the drawer of the draft was authorized"
def coveredByA (c : Case) : Bool :=
  c.isDraftPaidOrAcceptedByDrawee &&
    (c.mistakenBeliefPaymentNotStopped || c.mistakenBeliefDrawerSignatureAuthorized)

-- (c): "may not be asserted against a person who took the instrument in good faith and
-- for value or who in good faith changed position in reliance"
def blockedByC (c : Case) : Bool :=
  c.tookInGoodFaithAndForValue || c.changedPositionInGoodFaith

/-- Whether the payor/acceptor may recover the payment from the payee (for payment) or revoke the acceptance (for acceptance) under (a) or (b): 1 = remedy available, 0 = not. Does NOT cover remedies under Sections 3417 or 4407, or the effects of recovery on dishonor (P06), or the amount. Failure to use ordinary care does not matter (P02). -/
-- (a) "the drawee may recover the amount of the draft ... or ... may revoke the acceptance."
-- "Rights of the drawee under this subdivision are not affected by failure of the drawee
-- to exercise ordinary care" -- so no ordinary-care fact is used.
-- (b) "if an instrument has been paid or accepted by mistake and the case is not covered
-- by subdivision (a), the person paying or accepting may, to the extent permitted by the
-- law governing mistake and restitution, (1) recover ... or (2) ... revoke the acceptance."
-- Reading: "not covered by (a)" means (a)'s conditions are not met (even if (c) blocks).
def remedyAvailable (c : Case) : Nat :=
  if blockedByC c then 0
  else if coveredByA c then 1
  else if c.paidOrAcceptedByMistake && c.mistakeAndRestitutionLawPermits then 1
  else 0

#guard remedyAvailable ({} : Case) = 0
#guard remedyAvailable { isDraftPaidOrAcceptedByDrawee := true, mistakenBeliefPaymentNotStopped := true } = 1
#guard remedyAvailable { isDraftPaidOrAcceptedByDrawee := true, mistakenBeliefDrawerSignatureAuthorized := true, action := Action.accepted } = 1
#guard remedyAvailable { isDraftPaidOrAcceptedByDrawee := true } = 0
#guard remedyAvailable { mistakenBeliefPaymentNotStopped := true } = 0
#guard remedyAvailable { isDraftPaidOrAcceptedByDrawee := true, mistakenBeliefPaymentNotStopped := true, tookInGoodFaithAndForValue := true } = 0
#guard remedyAvailable { isDraftPaidOrAcceptedByDrawee := true, mistakenBeliefPaymentNotStopped := true, changedPositionInGoodFaith := true } = 0
#guard remedyAvailable { paidOrAcceptedByMistake := true, mistakeAndRestitutionLawPermits := true } = 1
#guard remedyAvailable { paidOrAcceptedByMistake := true } = 0
#guard remedyAvailable { mistakeAndRestitutionLawPermits := true } = 0
#guard remedyAvailable { paidOrAcceptedByMistake := true, mistakeAndRestitutionLawPermits := true, changedPositionInGoodFaith := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing happened (P01 P03): no draft paid by drawee under mistaken belief and no mistake at all
#guard (remedyAvailable {} == 0)

-- drawee paid, believed not stopped (P01): (a)(1) lets drawee recover; restitution law not needed
#guard (remedyAvailable {isDraftPaidOrAcceptedByDrawee := true, mistakenBeliefPaymentNotStopped := true, paidOrAcceptedByMistake := true} == 1)

-- drawee paid, believed signature authorized (P01): (a)(2)
#guard (remedyAvailable {isDraftPaidOrAcceptedByDrawee := true, mistakenBeliefDrawerSignatureAuthorized := true, paidOrAcceptedByMistake := true} == 1)

-- drawee accepted, both beliefs (P01): drawee may revoke acceptance under (a)
#guard (remedyAvailable {action := Action.accepted, isDraftPaidOrAcceptedByDrawee := true, mistakenBeliefPaymentNotStopped := true, mistakenBeliefDrawerSignatureAuthorized := true, paidOrAcceptedByMistake := true} == 1)

-- (a) case, restitution law would not permit (P01 P03): (a) is not limited by the law of mistake and restitution; that limit is only in (b)
#guard (remedyAvailable {action := Action.accepted, isDraftPaidOrAcceptedByDrawee := true, mistakenBeliefPaymentNotStopped := true, paidOrAcceptedByMistake := true, mistakeAndRestitutionLawPermits := false} == 1)

-- (a) case against good-faith taker for value (P01 P04): (c) bars (a) remedies against good-faith taker for value
#guard (remedyAvailable {isDraftPaidOrAcceptedByDrawee := true, mistakenBeliefPaymentNotStopped := true, paidOrAcceptedByMistake := true, tookInGoodFaithAndForValue := true} == 0)

-- (a) case against person who changed position (P01 P04): (c) bars remedy against one who in good faith changed position
#guard (remedyAvailable {isDraftPaidOrAcceptedByDrawee := true, mistakenBeliefDrawerSignatureAuthorized := true, paidOrAcceptedByMistake := true, changedPositionInGoodFaith := true} == 0)

-- (a) acceptance, both (c) bars (P01 P04): (c) applies
#guard (remedyAvailable {action := Action.accepted, isDraftPaidOrAcceptedByDrawee := true, mistakenBeliefDrawerSignatureAuthorized := true, paidOrAcceptedByMistake := true, tookInGoodFaithAndForValue := true, changedPositionInGoodFaith := true} == 0)

-- other mistake, law permits (P03): (b) recovery to extent permitted
#guard (remedyAvailable {paidOrAcceptedByMistake := true, mistakeAndRestitutionLawPermits := true} == 1)

-- other mistake, law does not permit (P03): (b) only to extent permitted by mistake and restitution law
#guard (remedyAvailable {paidOrAcceptedByMistake := true, mistakeAndRestitutionLawPermits := false} == 0)

-- other mistake, acceptance, law permits (P03): (b)(2) revoke acceptance
#guard (remedyAvailable {action := Action.accepted, paidOrAcceptedByMistake := true, mistakeAndRestitutionLawPermits := true} == 1)

-- no mistake, law flag set (P03): (b) needs payment or acceptance by mistake
#guard (remedyAvailable {mistakeAndRestitutionLawPermits := true} == 0)

-- (b) against good-faith taker for value (P03 P04): (c) bars (b) remedies too
#guard (remedyAvailable {paidOrAcceptedByMistake := true, mistakeAndRestitutionLawPermits := true, tookInGoodFaithAndForValue := true} == 0)

-- (b) acceptance against changed position (P03 P04): (c)
#guard (remedyAvailable {action := Action.accepted, paidOrAcceptedByMistake := true, mistakeAndRestitutionLawPermits := true, changedPositionInGoodFaith := true} == 0)

-- drawee paid by other mistake, law permits (P01 P03): no (a) belief, so not covered by (a); (b) applies
#guard (remedyAvailable {isDraftPaidOrAcceptedByDrawee := true, paidOrAcceptedByMistake := true, mistakeAndRestitutionLawPermits := true} == 1)

-- drawee paid by other mistake, law does not permit (P01 P03): falls to (b), which restitution law does not permit
#guard (remedyAvailable {isDraftPaidOrAcceptedByDrawee := true, paidOrAcceptedByMistake := true} == 0)

-- not a drawee draft, beliefs set, law not permit (P01 P03): (a) needs drawee of a draft; (b) not permitted by restitution law
#guard (remedyAvailable {mistakenBeliefPaymentNotStopped := true, mistakenBeliefDrawerSignatureAuthorized := true, paidOrAcceptedByMistake := true} == 0)

end CaliforniaLaw.COM.S3418
