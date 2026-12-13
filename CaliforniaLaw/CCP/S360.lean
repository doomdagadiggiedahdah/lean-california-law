/-!
# Code of Civil Procedure § 360

Status: **passed**

## The law

Stats. 1955, Ch. 417. In force from between 1955-01-01 and 1957-01-01 (exact day not in files).

**P01** No acknowledgment or promise is sufficient evidence of a new or continuing contract, by which to take the case out of the operation of this title, unless the same is contained in some writing, signed by the party to be charged thereby, provided that any payment on account of principal or interest due on a promissory note made by the party to be charged shall be deemed a sufficient acknowledgment or promise of a continuing contract to stop, from time to time as any such payment is made, the running of the time within which an action may be commenced upon the principal sum or upon any installment of principal or interest due on such note, and to start the running of a new
period of time, but no such payment of itself shall revive a cause of action once barred.
-/

/-!
## Choices made where the text is open

- The proviso lets a payment on a note count as acknowledgment without a signed writing; I model payment and writing as separate paths, as the header does.
- "no such payment of itself shall revive a cause of action once barred": I read it as a payment alone never restarts a barred claim. Whether a barred claim can be revived by a payment together with a signed writing is left to writingSufficient and is not decided here.
- The proviso covers "any installment of principal or interest due on such note"; I do not separately model installments.
- A signed writing made after the cause of action is already barred: the section's barred-cause limit speaks only of payments, and the writing rule is phrased as a necessary condition, so whether such a writing is sufficient is not stated.
-/

namespace CaliforniaLaw.CCP.S360

/-- Facts about an acknowledgment, promise, or payment offered to avoid the statute of limitations (P01). -/
structure Case where
  /-- The acknowledgment or promise is contained in some writing (P01). -/
  inWriting : Bool := false
  /-- The writing is signed by the party to be charged (P01). -/
  signedByPartyToBeCharged : Bool := false
  /-- A payment was made on account of principal or interest due on a promissory note made by the party to be charged (P01). -/
  paymentOnOwnPromissoryNote : Bool := false
  /-- The cause of action was already barred by the limitation period before the payment (P01). -/
  causeAlreadyBarred : Bool := false
  deriving DecidableEq, Repr

/-- Whether the acknowledgment or promise is sufficient evidence of a new or continuing contract by virtue of a signed writing (P01): in writing and signed by the party to be charged. Does NOT cover payments on a note. -/
-- "No acknowledgment or promise is sufficient evidence of a new or continuing contract ... unless
-- the same is contained in some writing, signed by the party to be charged thereby"
def writingSufficient (c : Case) : Bool :=
  c.inWriting && c.signedByPartyToBeCharged

/-- Whether a payment stops the running of the limitation period and starts a new period (P01): payment on principal or interest of the party's own promissory note, and the cause of action was not already barred (a payment never revives a barred cause). -/
-- "any payment on account of principal or interest due on a promissory note made by the party to
-- be charged shall be deemed a sufficient acknowledgment ... to stop ... the running of the time
-- ... and to start the running of a new period of time, but no such payment of itself shall
-- revive a cause of action once barred."
def paymentRestartsPeriod (c : Case) : Bool :=
  c.paymentOnOwnPromissoryNote && !c.causeAlreadyBarred

#guard writingSufficient { inWriting := true, signedByPartyToBeCharged := true } = true
#guard writingSufficient { inWriting := true } = false
#guard writingSufficient { signedByPartyToBeCharged := true } = false
#guard writingSufficient {} = false
#guard paymentRestartsPeriod { paymentOnOwnPromissoryNote := true } = true
#guard paymentRestartsPeriod { paymentOnOwnPromissoryNote := true, causeAlreadyBarred := true } = false
#guard paymentRestartsPeriod { causeAlreadyBarred := true } = false
#guard paymentRestartsPeriod {} = false
#guard paymentRestartsPeriod { paymentOnOwnPromissoryNote := true, inWriting := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- signed writing (P01): contained in writing signed by party to be charged
#guard (writingSufficient {inWriting := true, signedByPartyToBeCharged := true} == true)

-- writing not signed (P01): must be signed
#guard (writingSufficient {inWriting := true, signedByPartyToBeCharged := false} == false)

-- oral acknowledgment (P01): must be in writing
#guard (writingSufficient {inWriting := false, signedByPartyToBeCharged := false} == false)

-- signed but not in writing (P01): must be contained in some writing
#guard (writingSufficient {inWriting := false, signedByPartyToBeCharged := true} == false)

-- oral with note payment (P01): writing test is separate from payment
#guard (writingSufficient {paymentOnOwnPromissoryNote := true} == false)

-- payment, not barred (P01): payment stops running and starts new period
#guard (paymentRestartsPeriod {paymentOnOwnPromissoryNote := true, causeAlreadyBarred := false} == true)

-- payment, already barred (P01): no payment of itself revives a barred cause
#guard (paymentRestartsPeriod {paymentOnOwnPromissoryNote := true, causeAlreadyBarred := true} == false)

-- no payment (P01): no payment made
#guard (paymentRestartsPeriod {paymentOnOwnPromissoryNote := false} == false)

-- no payment, barred (P01): no payment
#guard (paymentRestartsPeriod {paymentOnOwnPromissoryNote := false, causeAlreadyBarred := true} == false)

-- payment without any writing (P01): payment deemed sufficient without a writing
#guard (paymentRestartsPeriod {paymentOnOwnPromissoryNote := true, inWriting := false, signedByPartyToBeCharged := false} == true)

-- signed writing does not make payment rule apply (P01): no payment on a note
#guard (paymentRestartsPeriod {inWriting := true, signedByPartyToBeCharged := true} == false)

-- payment, barred, with signed writing (P01): payment of itself does not revive
#guard (paymentRestartsPeriod {inWriting := true, signedByPartyToBeCharged := true, paymentOnOwnPromissoryNote := true, causeAlreadyBarred := true} == false)

end CaliforniaLaw.CCP.S360
