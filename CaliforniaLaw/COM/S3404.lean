/-!
# Commercial Code § 3404

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) If an impostor, by use of the mails or otherwise, induces the issuer of an instrument to issue the instrument to the impostor, or to a person acting in concert with the impostor, by impersonating the payee of the instrument or a person authorized to act for the payee, an indorsement of the instrument by any person in the name of the payee is effective as the indorsement of the payee in favor of a person who, in good faith, pays the instrument or takes it for value or for collection.

**P02** (b) If (i) a person whose intent determines to whom an instrument is payable (subdivision (a) or (b) of Section 3110) does not intend the person identified as payee to have any interest in the instrument, or (ii) the person identified as payee of an instrument is a fictitious person, the following rules apply until the instrument is negotiated by special indorsement:

**P03** (1) Any person in possession of the instrument is its holder.

**P04** (2) An indorsement by any person in the name of the payee stated in the instrument is effective as the indorsement of the payee in favor of a person who, in good faith, pays the instrument or takes it for value or for collection.

**P05** (c) Under subdivision (a) or (b), an indorsement is made in the name of a payee if (1) it is made in a name substantially similar to that of the payee or

**P06** (2) the instrument, whether or not indorsed, is deposited in a depositary bank to an account in a name substantially similar to that of the payee.

**P07** (d) With respect to an instrument to which subdivision (a) or (b) applies, if a person paying the instrument or taking it for value or for collection fails to exercise ordinary care in paying or taking the instrument and that failure contributes to loss resulting from payment of the instrument, the person bearing the loss may recover from the person failing to exercise ordinary care to the extent the failure to exercise ordinary care contributed to the loss.
-/

/-!
## Choices made where the text is open

- Subdivision (b) rules apply "until the instrument is negotiated by special indorsement". For (d), "an instrument to which subdivision (a) or (b) applies" could mean the instrument stops being within (b) after special indorsement, or that only the rules stop. I read it as the instrument still being within (b), so (d) still applies after special indorsement.
- Subdivision (d) does not say whether the indorsement must be effective for a recovery. I do not require it.
- The "ordinary care" failure and contributed loss are given as header facts. Who bears the loss and who the recovery runs against is not modelled.
- Subdivision (b)(1), that any person in possession is the holder, has no output in the header and is not modelled.
- Whether "in the name of the payee" in (c) is met by a substantially similar name is taken from one header flag for both the indorsement and deposit cases.
- Header gap: no fact on who made the indorsement or whether the person taking is the depositary bank. Not needed under the plain reading.
- Whether (d) recovery applies when the payer or taker lacked good faith, or the indorsement was not in the payee's name: (d) says only "an instrument to which subdivision (a) or (b) applies".
- Whether (d) applies to a (b) instrument after it has been negotiated by special indorsement.
-/

/-!
## Points a checker marked as unclear or missing

- recoverableLossCents applies (d) to a (b) instrument even after special indorsement ('instrument to which subdivision (b) applies'). Fair reading.
- P03 (person in possession is holder) is not modeled.
-/

namespace CaliforniaLaw.COM.S3404

/-- An instrument and the indorsement and payment/taking of it. -/
structure Case where
  /-- An impostor induced the issuer to issue the instrument to the impostor (or one acting in concert)
  by impersonating the payee or someone authorized for the payee (P01). -/
  impostorInducedIssue : Bool := false
  /-- The person whose intent determines the payee did not intend the identified payee to have any
  interest in the instrument (P02). -/
  payeeNotIntendedToHaveInterest : Bool := false
  /-- The identified payee is a fictitious person (P02). -/
  payeeFictitious : Bool := false
  /-- The instrument has been negotiated by special indorsement (P02). -/
  negotiatedBySpecialIndorsement : Bool := false
  /-- The indorsement was in a name substantially similar to the payee's, or the instrument was
  deposited in a depositary bank to an account in a substantially similar name (P05, P06). -/
  inPayeeName : Bool := false
  /-- The person who paid or took the instrument acted in good faith (P01, P04). -/
  takerGoodFaith : Bool := false
  /-- That person paid the instrument or took it for value or for collection (P01, P04). -/
  paidOrTookForValueOrCollection : Bool := false
  /-- That person failed to exercise ordinary care in paying or taking, and the failure contributed
  to the loss (P07). -/
  failedOrdinaryCareContributed : Bool := false
  /-- Portion of the loss, in cents, that the failure of ordinary care contributed to (P07). -/
  contributedLossCents : Nat := 0
  deriving DecidableEq, Repr

-- "(a) If an impostor ... induces the issuer of an instrument to issue the instrument to the
-- impostor ... by impersonating the payee ..." (P01)
def impostorRule (c : Case) : Bool := c.impostorInducedIssue

-- "(b) If (i) a person whose intent determines to whom an instrument is payable ... does not intend
-- the person identified as payee to have any interest in the instrument, or (ii) the person
-- identified as payee of an instrument is a fictitious person, the following rules apply until the
-- instrument is negotiated by special indorsement" (P02)
def fictitiousRule (c : Case) : Bool :=
  (c.payeeNotIntendedToHaveInterest || c.payeeFictitious) && !c.negotiatedBySpecialIndorsement

/-- Whether an indorsement in the payee's name is effective as the payee's indorsement in favor of the
paying/taking person (P01-P06). -/
-- "an indorsement of the instrument by any person in the name of the payee is effective as the
-- indorsement of the payee in favor of a person who, in good faith, pays the instrument or takes it
-- for value or for collection." (P01, P04)
-- "(c) ... an indorsement is made in the name of a payee if (1) it is made in a name substantially
-- similar to that of the payee or (2) the instrument ... is deposited ... to an account in a name
-- substantially similar to that of the payee." (P05, P06)
def indorsementEffective (c : Case) : Bool :=
  (impostorRule c || fictitiousRule c) && c.inPayeeName && c.takerGoodFaith
    && c.paidOrTookForValueOrCollection

/-- Maximum amount in cents the person bearing the loss may recover from the person who failed to
exercise ordinary care: the contributed part of the loss, 0 if rules do not apply (P07). -/
-- "With respect to an instrument to which subdivision (a) or (b) applies, if a person paying the
-- instrument or taking it for value or for collection fails to exercise ordinary care ... the person
-- bearing the loss may recover ... to the extent the failure to exercise ordinary care contributed to
-- the loss." (P07) Instrument-level reading: special indorsement does not remove (b) here.
def recoverableLossCents (c : Case) : Nat :=
  if (c.impostorInducedIssue || c.payeeNotIntendedToHaveInterest || c.payeeFictitious)
      && c.failedOrdinaryCareContributed then c.contributedLossCents else 0

def okBase : Case :=
  { inPayeeName := true, takerGoodFaith := true, paidOrTookForValueOrCollection := true }

#guard indorsementEffective { okBase with impostorInducedIssue := true } == true
#guard indorsementEffective { okBase with payeeFictitious := true } == true
#guard indorsementEffective { okBase with payeeNotIntendedToHaveInterest := true } == true
#guard indorsementEffective okBase == false
#guard indorsementEffective { okBase with payeeFictitious := true, negotiatedBySpecialIndorsement := true } == false
#guard indorsementEffective { okBase with impostorInducedIssue := true, negotiatedBySpecialIndorsement := true } == true
#guard indorsementEffective { okBase with impostorInducedIssue := true, inPayeeName := false } == false
#guard indorsementEffective { okBase with impostorInducedIssue := true, takerGoodFaith := false } == false
#guard indorsementEffective { okBase with impostorInducedIssue := true, paidOrTookForValueOrCollection := false } == false
#guard recoverableLossCents { impostorInducedIssue := true, failedOrdinaryCareContributed := true, contributedLossCents := 700 } == 700
#guard recoverableLossCents { payeeFictitious := true, failedOrdinaryCareContributed := true, contributedLossCents := 1 } == 1
#guard recoverableLossCents { impostorInducedIssue := true, contributedLossCents := 700 } == 0
#guard recoverableLossCents { failedOrdinaryCareContributed := true, contributedLossCents := 700 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- impostor, all conditions (P01 P05): (a) impostor rule
#guard (indorsementEffective {impostorInducedIssue := true, inPayeeName := true, takerGoodFaith := true, paidOrTookForValueOrCollection := true} == true)

-- impostor, no good faith (P01): only in favor of good-faith payer/taker
#guard (indorsementEffective {impostorInducedIssue := true, inPayeeName := true, takerGoodFaith := false, paidOrTookForValueOrCollection := true} == false)

-- impostor, not paid or taken (P01): must pay or take for value or collection
#guard (indorsementEffective {impostorInducedIssue := true, inPayeeName := true, takerGoodFaith := true, paidOrTookForValueOrCollection := false} == false)

-- impostor, not in payee name (P01 P05 P06): indorsement must be in the name of the payee
#guard (indorsementEffective {impostorInducedIssue := true, inPayeeName := false, takerGoodFaith := true, paidOrTookForValueOrCollection := true} == false)

-- impostor, special indorsement (P01 P02): special-indorsement limit is only in (b)
#guard (indorsementEffective {impostorInducedIssue := true, negotiatedBySpecialIndorsement := true, inPayeeName := true, takerGoodFaith := true, paidOrTookForValueOrCollection := true} == true)

-- fictitious payee (P02 P04): (b)(ii)
#guard (indorsementEffective {payeeFictitious := true, inPayeeName := true, takerGoodFaith := true, paidOrTookForValueOrCollection := true} == true)

-- payee not intended to have interest (P02 P04): (b)(i)
#guard (indorsementEffective {payeeNotIntendedToHaveInterest := true, inPayeeName := true, takerGoodFaith := true, paidOrTookForValueOrCollection := true} == true)

-- fictitious, after special indorsement (P02): (b) rules apply only until special indorsement
#guard (indorsementEffective {payeeFictitious := true, negotiatedBySpecialIndorsement := true, inPayeeName := true, takerGoodFaith := true, paidOrTookForValueOrCollection := true} == false)

-- not intended, after special indorsement (P02): (b) rules apply only until special indorsement
#guard (indorsementEffective {payeeNotIntendedToHaveInterest := true, negotiatedBySpecialIndorsement := true, inPayeeName := true, takerGoodFaith := true, paidOrTookForValueOrCollection := true} == false)

-- fictitious, no good faith (P04): good faith required
#guard (indorsementEffective {payeeFictitious := true, inPayeeName := true, takerGoodFaith := false, paidOrTookForValueOrCollection := true} == false)

-- no impostor or fictitious payee (P01 P02): neither (a) nor (b) applies
#guard (indorsementEffective {inPayeeName := true, takerGoodFaith := true, paidOrTookForValueOrCollection := true} == false)

-- effective despite lack of care (P01 P07): (d) allocates loss, does not undo effectiveness
#guard (indorsementEffective {impostorInducedIssue := true, inPayeeName := true, takerGoodFaith := true, paidOrTookForValueOrCollection := true, failedOrdinaryCareContributed := true, contributedLossCents := 100} == true)

-- recover contributed loss, impostor (P07): recover to the extent the failure contributed
#guard (recoverableLossCents {impostorInducedIssue := true, inPayeeName := true, takerGoodFaith := true, paidOrTookForValueOrCollection := true, failedOrdinaryCareContributed := true, contributedLossCents := 30000} == 30000)

-- recover contributed loss, fictitious (P02 P07): (b) applies
#guard (recoverableLossCents {payeeFictitious := true, inPayeeName := true, takerGoodFaith := true, paidOrTookForValueOrCollection := true, failedOrdinaryCareContributed := true, contributedLossCents := 25000} == 25000)

-- no failure of care (P07): no failure of care
#guard (recoverableLossCents {impostorInducedIssue := true, inPayeeName := true, takerGoodFaith := true, paidOrTookForValueOrCollection := true, failedOrdinaryCareContributed := false, contributedLossCents := 30000} == 0)

-- rules do not apply (P07): neither (a) nor (b) applies
#guard (recoverableLossCents {inPayeeName := true, takerGoodFaith := true, paidOrTookForValueOrCollection := true, failedOrdinaryCareContributed := true, contributedLossCents := 30000} == 0)

end CaliforniaLaw.COM.S3404
