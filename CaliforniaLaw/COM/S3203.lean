/-!
# Commercial Code § 3203

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) An instrument is transferred when it is delivered by a person other than its issuer for the purpose of giving to the person receiving delivery the right to enforce the instrument.

**P02** (b) Transfer of an instrument, whether or not the transfer is a negotiation, vests in the transferee any right of the transferor to enforce the instrument, including any right as a holder in due course, but the transferee cannot acquire rights of a holder in due course by a transfer, directly or
indirectly, from a holder in due course if the transferee engaged in fraud or illegality affecting the instrument.

**P03** (c) Unless otherwise agreed, if an instrument is transferred for value and the transferee does not become a holder because of lack of indorsement by the transferor, the transferee has a specifically enforceable right to the unqualified indorsement of the transferor, but negotiation of the instrument does not occur until the indorsement is made.

**P04** (d) If a transferor purports to transfer less than the entire instrument, negotiation of the instrument does not occur.

**P05** The transferee obtains no rights under this division and has only the rights of a partial assignee.
-/

/-!
## Choices made where the text is open

- P03 "negotiation does not occur until the indorsement is made": I apply it whenever the transferee is not a holder for lack of indorsement, regardless of value or any agreement otherwise. Is that right, or only under the "for value and unless otherwise agreed" conditions?
- P02 HDC rights: I require a transfer and that the transferor has HDC rights; fraud or illegality by the transferee blocks them. The text only mentions the fraud bar for transfers from a holder in due course; the header field transferorHasHdcRights covers both direct and indirect cases, so I apply the bar to all.
- P04/P05: I treat "no rights under this division" as also denying the right to compel indorsement in a partial transfer.
- Without a transfer (P01 not met) I return false for negotiation and HDC rights.
- Whether negotiationOccurred or transfereeGetsHdcRights depend on isTransferred being true (e.g. delivery by the issuer).
- Whether transfereeCanCompelIndorsement is false for a partial transfer (P05 says no rights under this division) when the P03 conditions are otherwise met.
- Whether transfereeCanCompelIndorsement stays true once the indorsement has already been made.
-/

/-!
## Points a checker marked as unclear or missing

- the clause deferring negotiation until indorsement is applied even when the transfer was not for value or there is a contrary agreement. That is a fair reading, because a non-holder is not negotiated to without the indorsement anyway.
- P02's vesting of the transferor's ordinary (non-HDC) right to enforce is not computed. It does not make any modelled answer wrong.
-/

namespace CaliforniaLaw.COM.S3203

/-- One attempted handing over of an instrument (COM 3203). -/
structure Case where
  /-- P01: the person delivering is someone other than the issuer of the instrument. -/
  delivererIsNotIssuer : Bool := true
  /-- P01: the instrument was delivered to the other person. -/
  delivered : Bool := true
  /-- P01: the delivery was made for the purpose of giving the recipient the right to enforce the instrument. -/
  purposeIsRightToEnforce : Bool := true
  /-- P04: the transferor purports to transfer less than the entire instrument. -/
  partialTransfer : Bool := false
  /-- P03: the instrument was transferred for value. -/
  forValue : Bool := false
  /-- P03: the transferee did not become a holder because of lack of indorsement by the transferor. -/
  notHolderOnlyForLackOfIndorsement : Bool := false
  /-- Apart from the indorsement question in P03 and the partial transfer in P04, the transfer meets every other requirement of negotiation (defined outside this section); false if the transferee is not a holder for any other reason, e.g. a special indorsement to a third person. -/
  negotiationOtherwiseSatisfied : Bool := true
  /-- P03: the parties agreed otherwise than the default right to an unqualified indorsement. -/
  agreedOtherwise : Bool := false
  /-- P03: the transferor has actually made the indorsement. -/
  indorsementMade : Bool := false
  /-- P02: the transferor holds holder-in-due-course rights, either as a holder in due course or by receiving them through an earlier transfer, directly or indirectly, from a holder in due course. -/
  transferorHasHdcRights : Bool := false
  /-- P02: the transferee engaged in fraud or illegality affecting the instrument. -/
  transfereeFraudOrIllegality : Bool := false
  deriving DecidableEq, Repr

-- "An instrument is transferred when it is delivered by a person other than its issuer for
-- the purpose of giving to the person receiving delivery the right to enforce the instrument."
/-- Whether the instrument is "transferred" under P01 (true = yes). Does not cover negotiation or rights. -/
def isTransferred (c : Case) : Bool :=
  c.delivererIsNotIssuer && c.delivered && c.purposeIsRightToEnforce

-- "If a transferor purports to transfer less than the entire instrument, negotiation of the
-- instrument does not occur." and "negotiation of the instrument does not occur until the
-- indorsement is made" (when the transferee is not a holder for lack of indorsement).
-- The "unless otherwise agreed" and "for value" of P03 attach to the right to compel
-- indorsement, not to the negotiation clause (see the open points above).
/-- Whether negotiation of the instrument has occurred (true = yes). This section only says when it does not occur: a partial transfer (P04), or lack of indorsement until it is made (P03). Does not cover whether the transfer happened or which rights pass. -/
def negotiationOccurred (c : Case) : Bool :=
  isTransferred c && !c.partialTransfer && c.negotiationOtherwiseSatisfied
    && (!c.notHolderOnlyForLackOfIndorsement || c.indorsementMade)

-- "Transfer of an instrument, whether or not the transfer is a negotiation, vests in the
-- transferee any right of the transferor ..., including any right as a holder in due course,
-- but the transferee cannot acquire rights of a holder in due course by a transfer ... from a
-- holder in due course if the transferee engaged in fraud or illegality affecting the
-- instrument." A partial transferee "obtains no rights under this division".
/-- Whether the transferee acquires holder-in-due-course rights from the transferor (P02). A partial transfer gives the transferee only partial-assignee rights and no rights under this division (P04). Does not cover other enforcement rights. -/
def transfereeGetsHdcRights (c : Case) : Bool :=
  isTransferred c && !c.partialTransfer && c.transferorHasHdcRights
    && !c.transfereeFraudOrIllegality

-- "Unless otherwise agreed, if an instrument is transferred for value and the transferee
-- does not become a holder because of lack of indorsement by the transferor, the transferee
-- has a specifically enforceable right to the unqualified indorsement of the transferor"
/-- Whether the transferee has a specifically enforceable right to the transferor's unqualified indorsement (P03): transferred for value, not a holder only for lack of the transferor's indorsement, and no agreement otherwise. -/
def transfereeCanCompelIndorsement (c : Case) : Bool :=
  isTransferred c && !c.partialTransfer && c.forValue
    && c.notHolderOnlyForLackOfIndorsement && !c.agreedOtherwise

#guard isTransferred ({} : Case) == true
#guard isTransferred ({ delivererIsNotIssuer := false } : Case) == false
#guard isTransferred ({ delivered := false } : Case) == false
#guard isTransferred ({ purposeIsRightToEnforce := false } : Case) == false
#guard negotiationOccurred ({} : Case) == true
#guard negotiationOccurred ({ partialTransfer := true } : Case) == false
#guard negotiationOccurred ({ notHolderOnlyForLackOfIndorsement := true } : Case) == false
#guard negotiationOccurred ({ notHolderOnlyForLackOfIndorsement := true, indorsementMade := true } : Case) == true
#guard negotiationOccurred ({ negotiationOtherwiseSatisfied := false } : Case) == false
#guard negotiationOccurred ({ delivered := false } : Case) == false
#guard transfereeGetsHdcRights ({ transferorHasHdcRights := true } : Case) == true
#guard transfereeGetsHdcRights ({ transferorHasHdcRights := true, transfereeFraudOrIllegality := true } : Case) == false
#guard transfereeGetsHdcRights ({ transferorHasHdcRights := true, partialTransfer := true } : Case) == false
#guard transfereeGetsHdcRights ({ transferorHasHdcRights := true, negotiationOtherwiseSatisfied := false } : Case) == true
#guard transfereeGetsHdcRights ({} : Case) == false
#guard transfereeCanCompelIndorsement ({ forValue := true, notHolderOnlyForLackOfIndorsement := true } : Case) == true
#guard transfereeCanCompelIndorsement ({ forValue := true, notHolderOnlyForLackOfIndorsement := true, agreedOtherwise := true } : Case) == false
#guard transfereeCanCompelIndorsement ({ notHolderOnlyForLackOfIndorsement := true } : Case) == false
#guard transfereeCanCompelIndorsement ({ forValue := true } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary transfer (P01): delivered by non-issuer to give right to enforce
#guard (isTransferred {} == true)

-- delivered by issuer (P01): must be a person other than issuer
#guard (isTransferred {delivererIsNotIssuer := false} == false)

-- not delivered (P01): delivery required
#guard (isTransferred {delivered := false} == false)

-- wrong purpose (P01): purpose must be giving right to enforce
#guard (isTransferred {purposeIsRightToEnforce := false} == false)

-- negotiation, nothing missing (P03 P04): all other requirements met, no bar applies
#guard (negotiationOccurred {} == true)

-- partial transfer (P04): negotiation does not occur
#guard (negotiationOccurred {partialTransfer := true} == false)

-- partial transfer even with indorsement (P04): partial transfer bars negotiation
#guard (negotiationOccurred {partialTransfer := true, indorsementMade := true} == false)

-- lacking indorsement, not made (P03): not until indorsement made
#guard (negotiationOccurred {forValue := true, notHolderOnlyForLackOfIndorsement := true} == false)

-- lacking indorsement, later made (P03): negotiation occurs once indorsement made
#guard (negotiationOccurred {forValue := true, notHolderOnlyForLackOfIndorsement := true, indorsementMade := true} == true)

-- other negotiation requirement fails (P03): not otherwise a negotiation
#guard (negotiationOccurred {negotiationOtherwiseSatisfied := false} == false)

-- HDC rights pass (P02): transfer vests transferor's rights incl. HDC
#guard (transfereeGetsHdcRights {transferorHasHdcRights := true} == true)

-- HDC rights pass without negotiation (P02 P03): whether or not the transfer is a negotiation
#guard (transfereeGetsHdcRights {transferorHasHdcRights := true, forValue := true, notHolderOnlyForLackOfIndorsement := true} == true)

-- transferee fraud (P02): fraud exception
#guard (transfereeGetsHdcRights {transferorHasHdcRights := true, transfereeFraudOrIllegality := true} == false)

-- transferor has no HDC rights (P02): nothing to vest
#guard (transfereeGetsHdcRights {} == false)

-- partial transfer of HDC (P04 P05): only partial assignee rights
#guard (transfereeGetsHdcRights {transferorHasHdcRights := true, partialTransfer := true} == false)

-- compel indorsement (P03): for value, lacking indorsement, no contrary agreement
#guard (transfereeCanCompelIndorsement {forValue := true, notHolderOnlyForLackOfIndorsement := true} == true)

-- not for value (P03): must be for value
#guard (transfereeCanCompelIndorsement {notHolderOnlyForLackOfIndorsement := true} == false)

-- agreed otherwise (P03): unless otherwise agreed
#guard (transfereeCanCompelIndorsement {forValue := true, notHolderOnlyForLackOfIndorsement := true, agreedOtherwise := true} == false)

-- not lacking indorsement (P03): transferee not missing holder status for lack of indorsement
#guard (transfereeCanCompelIndorsement {forValue := true} == false)

end CaliforniaLaw.COM.S3203
