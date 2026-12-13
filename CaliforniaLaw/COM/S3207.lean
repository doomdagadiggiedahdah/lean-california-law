/-!
# Commercial Code § 3207

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** Reacquisition of an instrument occurs if it is transferred to a former holder, by negotiation or otherwise.

**P02** A former holder who reacquires the instrument may cancel indorsements made after the reacquirer first became a holder of the instrument.

**P03** If the cancellation causes the instrument to be payable to the reacquirer or to bearer, the reacquirer may negotiate the instrument.

**P04** An indorser whose indorsement is canceled is discharged, and the discharge is effective against any subsequent holder.
-/

/-!
## Choices made where the text is open

- P02/P04: the number discharged is the smaller of indorsementsCancelled and laterIndorsements, and 0 if there is no reacquisition. One indorser per indorsement, as the header says. If two indorsements are by the same person, the count could differ.
- P03: the reacquirer may negotiate only if cancellation actually happened (at least one permitted cancellation) and the instrument is then payable to the reacquirer or bearer. The text does not say whether a reacquirer who cancelled nothing but already holds a bearer instrument may negotiate. That is outside this section's rule here, so the answer is 0.
- P01: "transferred to a former holder, by negotiation or otherwise" is taken as the single fact transferredToFormerHolder.
- Cancellations claimed when there are no later indorsements (cancelled > 0, later = 0) combined with payability for P03: whether any cancellation occurred is not addressed.
-/

/-!
## Points a checker marked as unclear or missing

- mayCancelIndorsements returns 1 on reacquisition even if there are no later indorsements. The power exists but has nothing to act on, which is fair.
- indorsersDischarged counts one indorser per cancelled indorsement. If one indorser made several later indorsements, the count of indorsers discharged would be lower; the facts can't express this.
- indorsements made before the reacquirer first became a holder exist only implicitly (they are not counted in laterIndorsements). That matches P02, but the facts can't say which specific indorsements are cancelled.
-/

namespace CaliforniaLaw.COM.S3207

/-- Facts about one instrument and a person who got it back. -/
structure Case where
  /-- P01: the instrument was transferred (by negotiation or otherwise) to a former holder. -/
  transferredToFormerHolder : Bool := false
  /-- P02: number of indorsements made after the reacquirer first became a holder. -/
  laterIndorsements : Nat := 0
  /-- P02: number of those later indorsements the reacquirer chooses to cancel. -/
  indorsementsCancelled : Nat := 0
  /-- P03: after cancellation the instrument is payable to the reacquirer or to bearer. -/
  payableToReacquirerOrBearerAfterCancel : Bool := false
  deriving DecidableEq, Repr

/-- Whether the instrument is a reacquisition so the holder may cancel later indorsements (P01-P02): 1 yes, 0 no. -/
-- "Reacquisition of an instrument occurs if it is transferred to a former holder, by negotiation
-- or otherwise. A former holder who reacquires the instrument may cancel indorsements made after
-- the reacquirer first became a holder of the instrument."
def mayCancelIndorsements (c : Case) : Nat :=
  if c.transferredToFormerHolder then 1 else 0

/-- Number of indorsers discharged by the cancellation, effective against any subsequent holder (P04); equals the cancelled indorsements actually permitted (capped at later indorsements); one indorser per indorsement. -/
-- "An indorser whose indorsement is canceled is discharged, and the discharge is effective against
-- any subsequent holder."
def indorsersDischarged (c : Case) : Nat :=
  if c.transferredToFormerHolder then Nat.min c.indorsementsCancelled c.laterIndorsements else 0

/-- Whether the reacquirer may negotiate the instrument after cancellation (P03): 1 yes, 0 no. Requires reacquisition, at least one cancellation, and payable to reacquirer or bearer. Does NOT cover other negotiation rules. -/
-- "If the cancellation causes the instrument to be payable to the reacquirer or to bearer, the
-- reacquirer may negotiate the instrument."
def mayNegotiateAfterCancel (c : Case) : Nat :=
  if c.transferredToFormerHolder && decide (0 < indorsersDischarged c)
      && c.payableToReacquirerOrBearerAfterCancel then 1 else 0

-- Tests
#guard mayCancelIndorsements { transferredToFormerHolder := true } == 1
#guard mayCancelIndorsements {} == 0
#guard indorsersDischarged { transferredToFormerHolder := true, laterIndorsements := 3, indorsementsCancelled := 2 } == 2
#guard indorsersDischarged { transferredToFormerHolder := true, laterIndorsements := 3, indorsementsCancelled := 3 } == 3
#guard indorsersDischarged { transferredToFormerHolder := true, laterIndorsements := 3, indorsementsCancelled := 4 } == 3
#guard indorsersDischarged { transferredToFormerHolder := true, laterIndorsements := 0, indorsementsCancelled := 2 } == 0
#guard indorsersDischarged { laterIndorsements := 3, indorsementsCancelled := 2 } == 0
#guard mayNegotiateAfterCancel { transferredToFormerHolder := true, laterIndorsements := 1, indorsementsCancelled := 1, payableToReacquirerOrBearerAfterCancel := true } == 1
#guard mayNegotiateAfterCancel { transferredToFormerHolder := true, laterIndorsements := 1, indorsementsCancelled := 0, payableToReacquirerOrBearerAfterCancel := true } == 0
#guard mayNegotiateAfterCancel { transferredToFormerHolder := true, laterIndorsements := 1, indorsementsCancelled := 1 } == 0
#guard mayNegotiateAfterCancel { laterIndorsements := 1, indorsementsCancelled := 1, payableToReacquirerOrBearerAfterCancel := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- reacquired (P01 P02): transfer to former holder is reacquisition
#guard (mayCancelIndorsements {transferredToFormerHolder := true} == 1)

-- not reacquired (P01 P02): no reacquisition
#guard (mayCancelIndorsements {transferredToFormerHolder := false} == 0)

-- cancel 2 of 3 (P02 P04): each cancelled indorser discharged
#guard (indorsersDischarged {transferredToFormerHolder := true, laterIndorsements := 3, indorsementsCancelled := 2} == 2)

-- cancel all 3 (P02 P04): at the limit
#guard (indorsersDischarged {transferredToFormerHolder := true, laterIndorsements := 3, indorsementsCancelled := 3} == 3)

-- cancel 4 of 3 (P02 P04): only later indorsements may be cancelled
#guard (indorsersDischarged {transferredToFormerHolder := true, laterIndorsements := 3, indorsementsCancelled := 4} == 3)

-- cancel 1 of 2 (P02 P04): one cancelled
#guard (indorsersDischarged {transferredToFormerHolder := true, laterIndorsements := 2, indorsementsCancelled := 1} == 1)

-- not reacquired, tries to cancel (P02 P04): only a former holder who reacquires may cancel
#guard (indorsersDischarged {transferredToFormerHolder := false, laterIndorsements := 3, indorsementsCancelled := 2} == 0)

-- reacquired, nothing cancelled (P04): no cancellation, no discharge
#guard (indorsersDischarged {transferredToFormerHolder := true, laterIndorsements := 3, indorsementsCancelled := 0} == 0)

-- may negotiate (P03): cancellation makes it payable to reacquirer or bearer
#guard (mayNegotiateAfterCancel {transferredToFormerHolder := true, laterIndorsements := 1, indorsementsCancelled := 1, payableToReacquirerOrBearerAfterCancel := true} == 1)

-- not payable to reacquirer or bearer (P03): condition of P03 not met
#guard (mayNegotiateAfterCancel {transferredToFormerHolder := true, laterIndorsements := 1, indorsementsCancelled := 1, payableToReacquirerOrBearerAfterCancel := false} == 0)

-- no cancellation (P03): P03 requires the cancellation to cause payability
#guard (mayNegotiateAfterCancel {transferredToFormerHolder := true, laterIndorsements := 1, indorsementsCancelled := 0, payableToReacquirerOrBearerAfterCancel := true} == 0)

-- not reacquired, negotiate (P01 P03): no reacquirer
#guard (mayNegotiateAfterCancel {transferredToFormerHolder := false, laterIndorsements := 1, indorsementsCancelled := 1, payableToReacquirerOrBearerAfterCancel := true} == 0)

end CaliforniaLaw.COM.S3207
