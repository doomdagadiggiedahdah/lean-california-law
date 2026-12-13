/-!
# Commercial Code § 3204

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) “Indorsement” means a signature, other than that of a signer as maker, drawer, or acceptor, that alone or accompanied by other words is made on an instrument for the purpose of (1) negotiating the instrument, (2) restricting payment of the instrument, or (3) incurring indorser’s liability on the instrument, but regardless of the intent of the signer, a signature and its accompanying words is an indorsement unless the accompanying words, terms of the instrument, place of the signature, or other circumstances unambiguously indicate that the
signature was made for a purpose other than indorsement.

**P02** For the purpose of determining whether a signature is made on an instrument, a paper affixed to the instrument is a part of the instrument.

**P03** (b) “Indorser” means a person who makes an indorsement.

**P04** (c) For the purpose of determining whether the transferee of an instrument is a holder, an indorsement that transfers a security interest in the instrument is effective as an unqualified indorsement of the instrument.

**P05** (d) If an instrument is payable to a holder under a name that is not the name of the holder, indorsement may be made by the holder in the name stated in the instrument or in the holder’s name or both, but signature in both names may be required by a person paying or taking the instrument for value or collection.
-/

/-!
## Choices made where the text is open

- P01: the definition lists three purposes (negotiate, restrict payment, incur liability), but then says "regardless of the intent of the signer, a signature ... is an indorsement unless ... unambiguously indicate that the signature was made for a purpose other than indorsement". I read this as: any signature on the instrument by someone other than a maker, drawer or acceptor is an indorsement unless the other-purpose fact is true. The three purpose flags then do not change the result. Please confirm.
- P01: "other than that of a signer as maker, drawer, or acceptor" is taken as: capacity must be `other`.
- P02: a paper affixed to the instrument counts as part of it. The onInstrument flag is assumed to already include that.
- P04: "an indorsement that transfers a security interest" is read as needing the signature to be an indorsement under P01 first.
- An indorsement that does not transfer a security interest: P04 does not say whether it counts as unqualified for holder status.
- A stated indorsement purpose combined with circumstances unambiguously indicating another purpose: contradictory facts not addressed.
-/

/-!
## Points a checker marked as unclear or missing

- isIndorsement ignores the three purpose flags. The 'regardless of the intent of the signer ... unless unambiguously' clause makes a signature an indorsement by default, so ignoring them is a fair reading.
- P05 (instrument payable under a name not the holder's; indorsing in either or both names; a payor/taker may demand both) is not modeled. P03 (indorser definition) is not modeled either.
-/

namespace CaliforniaLaw.COM.S3204

/-- Capacity in which the signer signed (P01). -/
inductive Capacity where
  /-- Signed as maker. -/
  | maker
  /-- Signed as drawer. -/
  | drawer
  /-- Signed as acceptor. -/
  | acceptor
  /-- Any other capacity. -/
  | other
  deriving DecidableEq, Repr

/-- A signature that may or may not be an indorsement (COM 3204). -/
structure Case where
  /-- P01: capacity of the signer. -/
  capacity : Capacity := Capacity.other
  /-- P01/P02: the signature is on the instrument (a paper affixed to it counts as part of it). -/
  onInstrument : Bool := true
  /-- P01: purpose was negotiating the instrument. -/
  purposeNegotiate : Bool := false
  /-- P01: purpose was restricting payment of the instrument. -/
  purposeRestrictPayment : Bool := false
  /-- P01: purpose was incurring indorser's liability. -/
  purposeIndorserLiability : Bool := false
  /-- P01: the words, terms of the instrument, place of signature or other circumstances unambiguously indicate a purpose other than indorsement. -/
  unambiguouslyOtherPurpose : Bool := false
  /-- P04: the signature transfers a security interest in the instrument. -/
  transfersSecurityInterest : Bool := false
  deriving DecidableEq, Repr

/-- Whether the signature is an indorsement under P01 (true = yes); the signer's intent is irrelevant. Does not cover who is an indorser's liability or holder status. -/
-- "'Indorsement' means a signature, other than that of a signer as maker, drawer, or acceptor,
-- that alone or accompanied by other words is made on an instrument for the purpose of (1)
-- negotiating the instrument, (2) restricting payment of the instrument, or (3) incurring
-- indorser's liability on the instrument, but regardless of the intent of the signer, a signature
-- and its accompanying words is an indorsement unless the accompanying words, terms of the
-- instrument, place of the signature, or other circumstances unambiguously indicate that the
-- signature was made for a purpose other than indorsement."
-- Reading: not maker/drawer/acceptor, on the instrument, and not unambiguously for another
-- purpose. The three purpose flags do not change the result (the open points above).
def isIndorsement (c : Case) : Bool :=
  c.capacity == Capacity.other && c.onInstrument && !c.unambiguouslyOtherPurpose

/-- Whether the indorsement counts as an unqualified indorsement when deciding if the transferee is a holder (P04). Does not cover other effects. -/
-- "For the purpose of determining whether the transferee of an instrument is a holder, an
-- indorsement that transfers a security interest in the instrument is effective as an unqualified
-- indorsement of the instrument."
def effectiveAsUnqualifiedForHolder (c : Case) : Bool :=
  isIndorsement c && c.transfersSecurityInterest

-- Tests
#guard isIndorsement {} == true
#guard isIndorsement { capacity := Capacity.maker } == false
#guard isIndorsement { capacity := Capacity.drawer } == false
#guard isIndorsement { capacity := Capacity.acceptor } == false
#guard isIndorsement { onInstrument := false } == false
#guard isIndorsement { unambiguouslyOtherPurpose := true } == false
#guard isIndorsement { purposeNegotiate := true } == true
#guard isIndorsement { purposeNegotiate := true, unambiguouslyOtherPurpose := true } == false
#guard effectiveAsUnqualifiedForHolder { transfersSecurityInterest := true } == true
#guard effectiveAsUnqualifiedForHolder {} == false
#guard effectiveAsUnqualifiedForHolder { transfersSecurityInterest := true, capacity := Capacity.maker } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- other capacity, no stated purpose (P01): regardless of intent, a signature is an indorsement unless unambiguously otherwise
#guard (isIndorsement {} == true)

-- signed to negotiate (P01): purpose of negotiating
#guard (isIndorsement {purposeNegotiate := true} == true)

-- signed to restrict payment (P01): purpose of restricting payment
#guard (isIndorsement {purposeRestrictPayment := true} == true)

-- signed for indorser liability (P01): purpose of incurring indorser's liability
#guard (isIndorsement {purposeIndorserLiability := true} == true)

-- maker (P01): other than that of a signer as maker
#guard (isIndorsement {capacity := .maker} == false)

-- drawer (P01): other than drawer
#guard (isIndorsement {capacity := .drawer} == false)

-- acceptor (P01): other than acceptor
#guard (isIndorsement {capacity := .acceptor} == false)

-- maker even with negotiate purpose (P01): maker signature excluded
#guard (isIndorsement {capacity := .maker, purposeNegotiate := true} == false)

-- unambiguously other purpose (P01): unless circumstances unambiguously indicate other purpose
#guard (isIndorsement {unambiguouslyOtherPurpose := true} == false)

-- not on instrument (P01 P02): must be made on an instrument (affixed paper counts)
#guard (isIndorsement {onInstrument := false} == false)

-- security-interest indorsement (P04): indorsement transferring security interest effective as unqualified
#guard (effectiveAsUnqualifiedForHolder {transfersSecurityInterest := true} == true)

-- security-interest indorsement with negotiate purpose (P01 P04): an indorsement transferring a security interest
#guard (effectiveAsUnqualifiedForHolder {transfersSecurityInterest := true, purposeNegotiate := true} == true)

-- maker signature transferring security interest (P01 P04): not an indorsement at all
#guard (effectiveAsUnqualifiedForHolder {capacity := .maker, transfersSecurityInterest := true} == false)

-- security interest but unambiguously other purpose (P01 P04): not an indorsement
#guard (effectiveAsUnqualifiedForHolder {transfersSecurityInterest := true, unambiguouslyOtherPurpose := true} == false)

end CaliforniaLaw.COM.S3204
