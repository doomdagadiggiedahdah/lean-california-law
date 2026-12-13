/-!
# Commercial Code § 8115

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** A securities intermediary that has transferred a financial asset pursuant to an effective entitlement order, or a broker or other agent or bailee that has dealt with a financial asset at the direction of its customer or principal, is not liable to a person having an adverse claim to the financial asset, unless the securities intermediary, or broker or other agent or bailee did one or more of the following:

**P02** (1) Took the action after it had been served with an injunction, restraining order, or other legal process enjoining it from doing so, issued by a court of competent jurisdiction, and had a reasonable opportunity to act on the injunction, restraining order, or other legal process.

**P03** (2) Acted in collusion with the wrongdoer in violating the rights of the adverse claimant.

**P04** (3) In the case of a security certificate that has been stolen, acted with notice of the adverse claim.
-/

/-!
## Choices made where the text is open

- The header has one fact for "served with legal process" and none for whether the court was "of competent jurisdiction". I assume the process was valid.
- "had a reasonable opportunity to act" is a judgment for a court. I use the header fact as given.
- Exception (3) says "acted with notice of the adverse claim" without saying when notice must exist. I take it as notice at the time of acting.
-/

/-!
## Points a checker marked as unclear or missing

- the requirement that the court have competent jurisdiction is folded into actedAfterServedWithProcess, not given its own flag. That is acceptable.
-/

namespace CaliforniaLaw.COM.S8115

/-- Facts for COM 8115: protection from liability to an adverse claimant. -/
structure Case where
  /-- The actor is a securities intermediary that transferred a financial asset pursuant to an effective entitlement order (P01). -/
  intermediaryTransferredPerEffectiveOrder : Bool := false
  /-- The actor is a broker or other agent or bailee that dealt with a financial asset at the direction of its customer or principal (P01). -/
  agentDealtAtCustomerDirection : Bool := false
  /-- The actor took the action after being served with an injunction, restraining order, or other legal process enjoining it, issued by a court of competent jurisdiction (P02). -/
  actedAfterServedWithProcess : Bool := false
  /-- The actor had a reasonable opportunity to act on that process (P02). -/
  hadReasonableOpportunityToAct : Bool := false
  /-- The actor acted in collusion with the wrongdoer in violating the adverse claimant's rights (P03). -/
  colluded : Bool := false
  /-- The asset is a security certificate that has been stolen (P04). -/
  certificateStolen : Bool := false
  /-- The actor acted with notice of the adverse claim (P04). -/
  actedWithNoticeOfAdverseClaim : Bool := false
  deriving DecidableEq, Repr

/-- Whether the actor is NOT liable to the person having an adverse claim to the financial asset (true = not liable by this section). Does NOT cover liability to anyone else or on other grounds. -/
/- "A securities intermediary that has transferred a financial asset pursuant to an effective entitlement
   order, or a broker or other agent or bailee that has dealt with a financial asset at the direction of
   its customer or principal, is not liable to a person having an adverse claim to the financial asset,
   unless ... did one or more of the following:
   (1) Took the action after it had been served with an injunction ... and had a reasonable opportunity
   to act on [it].
   (2) Acted in collusion with the wrongdoer ...
   (3) In the case of a security certificate that has been stolen, acted with notice of the adverse claim."
   Protected if either kind of actor; any one of the three exceptions removes protection. -/
def notLiableToAdverseClaimant (c : Case) : Bool :=
  (c.intermediaryTransferredPerEffectiveOrder || c.agentDealtAtCustomerDirection) &&
    !(c.actedAfterServedWithProcess && c.hadReasonableOpportunityToAct) &&
    !c.colluded &&
    !(c.certificateStolen && c.actedWithNoticeOfAdverseClaim)

#guard notLiableToAdverseClaimant {} = false
#guard notLiableToAdverseClaimant { intermediaryTransferredPerEffectiveOrder := true } = true
#guard notLiableToAdverseClaimant { agentDealtAtCustomerDirection := true } = true
#guard notLiableToAdverseClaimant { agentDealtAtCustomerDirection := true, actedAfterServedWithProcess := true, hadReasonableOpportunityToAct := true } = false
#guard notLiableToAdverseClaimant { agentDealtAtCustomerDirection := true, actedAfterServedWithProcess := true, hadReasonableOpportunityToAct := false } = true
#guard notLiableToAdverseClaimant { agentDealtAtCustomerDirection := true, actedAfterServedWithProcess := false, hadReasonableOpportunityToAct := true } = true
#guard notLiableToAdverseClaimant { intermediaryTransferredPerEffectiveOrder := true, colluded := true } = false
#guard notLiableToAdverseClaimant { intermediaryTransferredPerEffectiveOrder := true, certificateStolen := true, actedWithNoticeOfAdverseClaim := true } = false
#guard notLiableToAdverseClaimant { intermediaryTransferredPerEffectiveOrder := true, certificateStolen := false, actedWithNoticeOfAdverseClaim := true } = true
#guard notLiableToAdverseClaimant { intermediaryTransferredPerEffectiveOrder := true, certificateStolen := true, actedWithNoticeOfAdverseClaim := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- intermediary, clean (P01): not liable
#guard (notLiableToAdverseClaimant {intermediaryTransferredPerEffectiveOrder := true} == true)

-- agent, clean (P01): not liable
#guard (notLiableToAdverseClaimant {agentDealtAtCustomerDirection := true} == true)

-- neither actor type (P01): section protects only these actors
#guard (notLiableToAdverseClaimant {} == false)

-- served with process and opportunity (P02): exception (1)
#guard (notLiableToAdverseClaimant {intermediaryTransferredPerEffectiveOrder := true, actedAfterServedWithProcess := true, hadReasonableOpportunityToAct := true} == false)

-- served without opportunity (P02): needs reasonable opportunity too
#guard (notLiableToAdverseClaimant {intermediaryTransferredPerEffectiveOrder := true, actedAfterServedWithProcess := true} == true)

-- opportunity but not served (P02): not served
#guard (notLiableToAdverseClaimant {agentDealtAtCustomerDirection := true, hadReasonableOpportunityToAct := true} == true)

-- collusion (P03): exception (2)
#guard (notLiableToAdverseClaimant {agentDealtAtCustomerDirection := true, colluded := true} == false)

-- stolen certificate with notice (P04): exception (3)
#guard (notLiableToAdverseClaimant {intermediaryTransferredPerEffectiveOrder := true, certificateStolen := true, actedWithNoticeOfAdverseClaim := true} == false)

-- stolen certificate without notice (P04): needs notice
#guard (notLiableToAdverseClaimant {intermediaryTransferredPerEffectiveOrder := true, certificateStolen := true} == true)

-- notice, not stolen certificate (P04): notice alone not an exception
#guard (notLiableToAdverseClaimant {agentDealtAtCustomerDirection := true, actedWithNoticeOfAdverseClaim := true} == true)

-- multiple exceptions (P02 P03): one or more
#guard (notLiableToAdverseClaimant {agentDealtAtCustomerDirection := true, actedAfterServedWithProcess := true, hadReasonableOpportunityToAct := true, colluded := true} == false)

-- both actor types clean (P01): not liable
#guard (notLiableToAdverseClaimant {intermediaryTransferredPerEffectiveOrder := true, agentDealtAtCustomerDirection := true} == true)

end CaliforniaLaw.COM.S8115
