/-!
# Commercial Code § 3206

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) An indorsement limiting payment to a particular person or otherwise prohibiting further transfer or negotiation of the instrument is not effective to prevent further transfer or negotiation of the instrument.

**P02** (b) An indorsement stating a condition to the right of the indorsee to receive payment does not affect the right of the indorsee to enforce the instrument.

**P03** A person paying the instrument or taking it for value or collection may disregard the condition, and the rights and
liabilities of that person are not affected by whether the condition has been fulfilled.

**P04** (c) If an instrument bears an indorsement (i) described in subdivision (b) of Section 4201, or (ii) in blank or to a particular bank using the words “for deposit,” “for collection,” or other words indicating a purpose of having the instrument collected by a bank for the indorser or for a particular account, the following rules apply:

**P05** (1) A person, other than a bank, who purchases the instrument when so indorsed converts the instrument unless the amount paid for the instrument is received by the indorser or applied consistently with the indorsement.

**P06** (2) A depositary bank that purchases the instrument or takes it for collection when so indorsed converts the instrument unless the amount paid by the bank with respect to the
instrument is received by the indorser or applied consistently with the indorsement.

**P07** (3) A payor bank that is also the depositary bank or that takes the instrument for immediate payment over the counter from a person other than a collecting bank converts the instrument unless the proceeds of the instrument are received by the indorser or applied consistently with the indorsement.

**P08** (4) Except as otherwise provided in paragraph (3), a payor bank or intermediary bank may disregard the indorsement and is not liable if the proceeds of the instrument are not received by the indorser or applied consistently with the indorsement.

**P09** (d) Except for an indorsement covered by subdivision (c), if an instrument bears an indorsement using words to the effect that payment is to be made to the indorsee as agent, trustee, or other
fiduciary for the benefit of the indorser or another person, the following rules apply:

**P10** (1) Unless there is notice of breach of fiduciary duty as provided in Section 3307, a person who purchases the instrument from the indorsee or takes the instrument from the indorsee for collection or payment may pay the proceeds of payment or the value given for the instrument to the indorsee without regard to whether the indorsee violates a fiduciary duty to the indorser.

**P11** (2) A subsequent transferee of the instrument or person who pays the instrument is neither given notice nor otherwise affected by the restriction in the indorsement unless the transferee or payor knows that the fiduciary dealt with the instrument or its proceeds in breach of fiduciary duty.

**P12** (e) The presence on an instrument of an indorsement to which this
section applies does not prevent a purchaser of the instrument from becoming a holder in due course of the instrument unless the purchaser is a converter under subdivision (c) or has notice or knowledge of breach of fiduciary duty as stated in subdivision (d).

**P13** (f) In an action to enforce the obligation of a party to pay the instrument, the obligor has a defense if payment would violate an indorsement to which this section applies and the payment is not permitted by this section.
-/

/-!
## Choices made where the text is open

- P12: "has notice or knowledge of breach of fiduciary duty as stated in subdivision (d)" is read as applying only to a fiduciary indorsement. For other kinds the knowledge fact is ignored. Please confirm.
- P12: a purchaser who is a "converter under subdivision (c)" is taken to be someone for whom `converts` gives 1. Actors outside P05 to P07 are never converters.
- P05 to P07: the Actor cases are mapped one to one (non-bank purchaser, depositary bank, payor bank that is also depositary or takes over the counter). The other payor or intermediary bank (P08) never converts.
- P04: the actor "otherTransfereeOrPayor" with a collection indorsement is not covered by P05 to P08, so it gives 0 (no conversion).
- Header: no fact says whether the indorsement is one "described in Section 4201(b)". I rely on the `collection` kind. Section 4201(b) is not in this text.
- A collection indorsement with actor otherTransfereeOrPayor: P05-P08 do not clearly place this actor.
- A collection indorsement where the purchaser is not a converter but knows of a fiduciary breach: (d) excludes collection indorsements, but the effect on holder-in-due-course status is not spelled out.
- Holder-in-due-course for a payor or intermediary bank under P08: such a bank may not be a purchaser at all.
-/

/-!
## Points a checker marked as unclear or missing

- P12 - the knowledge exception is limited to fiduciary indorsements. This matches 'as stated in subdivision (d)'.
- P10-P11 - the code does not separate 'notice of breach under 3307' (P10) from 'knows' (P11). It uses a single knowsFiduciaryBreach flag and only uses it for the holder-in-due-course question.
- P01-P03, P13 - the ineffectiveness of restrictive indorsements, the disregard of conditional indorsements, and the obligor's defense are not computed.
-/

namespace CaliforniaLaw.COM.S3206

/-- Kind of indorsement on the instrument (P01-P09). -/
inductive IndorsementKind where
  /-- P01: limits payment to a particular person or prohibits further transfer; no other feature. -/
  | restrictive
  /-- P02-P03: states a condition to the indorsee's right to receive payment. -/
  | conditional
  /-- P04: indorsement described in Section 4201(b), or in blank / to a bank with "for deposit", "for collection" or similar words indicating collection by a bank for the indorser or an account. -/
  | collection
  /-- P09: words saying payment is to the indorsee as agent, trustee or other fiduciary (and not a `collection` indorsement). -/
  | fiduciary
  /-- None of the above. -/
  | none
  deriving DecidableEq, Repr

/-- Role of the person whose conduct is asked about (P05-P08). -/
inductive Actor where
  /-- P05: a person other than a bank who purchases the instrument. -/
  | nonBankPurchaser
  /-- P06: a depositary bank that purchases the instrument or takes it for collection. -/
  | depositaryBank
  /-- P07: a payor bank that is also the depositary bank, or that takes the instrument for immediate payment over the counter from a person other than a collecting bank. -/
  | payorBankAlsoDepositaryOrCounter
  /-- P08: any other payor bank, or an intermediary bank. -/
  | otherPayorOrIntermediaryBank
  /-- P10-P11: a person who purchases/takes from a fiduciary indorsee, or a later transferee or payor. -/
  | otherTransfereeOrPayor
  deriving DecidableEq, Repr

/-- The facts of one instrument and one actor. -/
structure Case where
  /-- Kind of indorsement (P01-P09). -/
  kind : IndorsementKind := IndorsementKind.none
  /-- Role of the actor (P05-P08). -/
  actor : Actor := Actor.nonBankPurchaser
  /-- P05-P08: the amount paid / proceeds were received by the indorser or applied consistently with the indorsement. -/
  proceedsReceivedOrAppliedConsistently : Bool := false
  /-- P10-P12: the actor has notice or knowledge that the fiduciary dealt with the instrument or proceeds in breach of fiduciary duty (including notice under Section 3307). -/
  knowsFiduciaryBreach : Bool := false
  deriving DecidableEq, Repr

/-- Whether the actor converts the instrument under subdivision (c) (P05-P08): 1 if converts, 0 otherwise. Covers only `collection` indorsements; a bank that "may disregard the indorsement and is not liable" gives 0. Does not cover fiduciary or other liability, or amount of damages. -/
-- (c)(1) "A person, other than a bank, who purchases the instrument when so indorsed converts the
-- instrument unless the amount paid for the instrument is received by the indorser or applied
-- consistently with the indorsement."
-- (c)(2) "A depositary bank that purchases the instrument or takes it for collection when so
-- indorsed converts the instrument unless the amount paid by the bank ... is received by the
-- indorser or applied consistently with the indorsement."
-- (c)(3) "A payor bank that is also the depositary bank or that takes the instrument for immediate
-- payment over the counter from a person other than a collecting bank converts the instrument
-- unless the proceeds ... are received by the indorser or applied consistently ..."
-- (c)(4) "Except as otherwise provided in paragraph (3), a payor bank or intermediary bank may
-- disregard the indorsement and is not liable ..."
def converts (c : Case) : Nat :=
  if c.kind == IndorsementKind.collection && !c.proceedsReceivedOrAppliedConsistently then
    (match c.actor with
     | Actor.nonBankPurchaser => 1
     | Actor.depositaryBank => 1
     | Actor.payorBankAlsoDepositaryOrCounter => 1
     | Actor.otherPayorOrIntermediaryBank => 0
     | Actor.otherTransfereeOrPayor => 0)
  else 0

/-- Whether the purchaser can become a holder in due course despite the indorsement (P12): 1 if the indorsement does not prevent it, 0 if it does. Only the effect of this section's indorsement is answered; other holder-in-due-course requirements are NOT covered. -/
-- "The presence on an instrument of an indorsement to which this section applies does not prevent
-- a purchaser of the instrument from becoming a holder in due course of the instrument unless the
-- purchaser is a converter under subdivision (c) or has notice or knowledge of breach of fiduciary
-- duty as stated in subdivision (d)."
-- Reading: the knowledge exception applies only to fiduciary indorsements (listed in the open points above).
def canBeHolderInDueCourse (c : Case) : Nat :=
  if converts c == 1 || (c.kind == IndorsementKind.fiduciary && c.knowsFiduciaryBreach) then 0 else 1

-- Tests
#guard converts { kind := IndorsementKind.collection } == 1
#guard converts { kind := IndorsementKind.collection, proceedsReceivedOrAppliedConsistently := true } == 0
#guard converts { kind := IndorsementKind.collection, actor := Actor.depositaryBank } == 1
#guard converts { kind := IndorsementKind.collection, actor := Actor.payorBankAlsoDepositaryOrCounter } == 1
#guard converts { kind := IndorsementKind.collection, actor := Actor.payorBankAlsoDepositaryOrCounter, proceedsReceivedOrAppliedConsistently := true } == 0
#guard converts { kind := IndorsementKind.collection, actor := Actor.otherPayorOrIntermediaryBank } == 0
#guard converts { kind := IndorsementKind.restrictive } == 0
#guard converts { kind := IndorsementKind.fiduciary } == 0
#guard canBeHolderInDueCourse { kind := IndorsementKind.collection } == 0
#guard canBeHolderInDueCourse { kind := IndorsementKind.collection, proceedsReceivedOrAppliedConsistently := true } == 1
#guard canBeHolderInDueCourse { kind := IndorsementKind.fiduciary, knowsFiduciaryBreach := true } == 0
#guard canBeHolderInDueCourse { kind := IndorsementKind.fiduciary } == 1
#guard canBeHolderInDueCourse { kind := IndorsementKind.restrictive } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nonbank purchaser, proceeds not applied (P04 P05): converts unless amount received or applied
#guard (converts {kind := IndorsementKind.collection, actor := Actor.nonBankPurchaser, proceedsReceivedOrAppliedConsistently := false} == 1)

-- nonbank purchaser, proceeds applied (P04 P05): amount received by indorser
#guard (converts {kind := IndorsementKind.collection, actor := Actor.nonBankPurchaser, proceedsReceivedOrAppliedConsistently := true} == 0)

-- depositary bank, not applied (P06): depositary bank converts
#guard (converts {kind := IndorsementKind.collection, actor := Actor.depositaryBank, proceedsReceivedOrAppliedConsistently := false} == 1)

-- depositary bank, applied (P06): applied consistently
#guard (converts {kind := IndorsementKind.collection, actor := Actor.depositaryBank, proceedsReceivedOrAppliedConsistently := true} == 0)

-- payor/depositary bank, not applied (P07): payor bank that is depositary converts
#guard (converts {kind := IndorsementKind.collection, actor := Actor.payorBankAlsoDepositaryOrCounter, proceedsReceivedOrAppliedConsistently := false} == 1)

-- payor/depositary bank, applied (P07): proceeds received
#guard (converts {kind := IndorsementKind.collection, actor := Actor.payorBankAlsoDepositaryOrCounter, proceedsReceivedOrAppliedConsistently := true} == 0)

-- intermediary bank, not applied (P08): may disregard and not liable
#guard (converts {kind := IndorsementKind.collection, actor := Actor.otherPayorOrIntermediaryBank, proceedsReceivedOrAppliedConsistently := false} == 0)

-- intermediary bank, applied (P08): not liable
#guard (converts {kind := IndorsementKind.collection, actor := Actor.otherPayorOrIntermediaryBank, proceedsReceivedOrAppliedConsistently := true} == 0)

-- restrictive indorsement nonbank (P01): subdivision (c) covers only collection indorsements
#guard (converts {kind := IndorsementKind.restrictive, actor := Actor.nonBankPurchaser, proceedsReceivedOrAppliedConsistently := false} == 0)

-- conditional indorsement depositary (P02 P03): condition may be disregarded
#guard (converts {kind := IndorsementKind.conditional, actor := Actor.depositaryBank, proceedsReceivedOrAppliedConsistently := false} == 0)

-- fiduciary indorsement nonbank (P09): not a collection indorsement
#guard (converts {kind := IndorsementKind.fiduciary, actor := Actor.nonBankPurchaser, proceedsReceivedOrAppliedConsistently := false} == 0)

-- HDC restrictive (P01 P12): does not prevent HDC
#guard (canBeHolderInDueCourse {kind := IndorsementKind.restrictive, actor := Actor.nonBankPurchaser} == 1)

-- HDC conditional (P02 P12): does not prevent HDC
#guard (canBeHolderInDueCourse {kind := IndorsementKind.conditional, actor := Actor.nonBankPurchaser} == 1)

-- HDC collection converter (P05 P12): purchaser is converter
#guard (canBeHolderInDueCourse {kind := IndorsementKind.collection, actor := Actor.nonBankPurchaser, proceedsReceivedOrAppliedConsistently := false} == 0)

-- HDC collection not converter (P05 P12): not a converter
#guard (canBeHolderInDueCourse {kind := IndorsementKind.collection, actor := Actor.nonBankPurchaser, proceedsReceivedOrAppliedConsistently := true} == 1)

-- HDC depositary converter (P06 P12): converter under (c)
#guard (canBeHolderInDueCourse {kind := IndorsementKind.collection, actor := Actor.depositaryBank, proceedsReceivedOrAppliedConsistently := false} == 0)

-- HDC fiduciary with knowledge (P11 P12): knowledge of breach
#guard (canBeHolderInDueCourse {kind := IndorsementKind.fiduciary, actor := Actor.otherTransfereeOrPayor, knowsFiduciaryBreach := true} == 0)

-- HDC fiduciary without knowledge (P10 P12): no notice of breach
#guard (canBeHolderInDueCourse {kind := IndorsementKind.fiduciary, actor := Actor.otherTransfereeOrPayor, knowsFiduciaryBreach := false} == 1)

-- HDC conditional with breach knowledge (P12): breach knowledge matters only under (d) fiduciary indorsement
#guard (canBeHolderInDueCourse {kind := IndorsementKind.conditional, actor := Actor.nonBankPurchaser, knowsFiduciaryBreach := true} == 1)

end CaliforniaLaw.COM.S3206
