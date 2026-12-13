/-!
# Commercial Code § 3201

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) “Negotiation” means a transfer of possession, whether voluntary or involuntary, of an instrument by a person other than the issuer to a person who thereby becomes its holder.

**P02** (b) Except for negotiation by a remitter, if an instrument is payable to an identified person, negotiation requires transfer of possession of the instrument and its indorsement by the holder.

**P03** If an instrument is payable to bearer, it may be negotiated by transfer of possession alone.
-/

/-!
## Choices made where the text is open

- For bearer paper, "may be negotiated by transfer of possession alone" could mean the (a) elements (non-issuer transferor, transferee becomes holder) are still needed. I kept them, as the header describes.
- For a remitter, the section says no indorsement is needed but does not say what else is needed. I kept the (a) elements, including that the transferee becomes a holder.
-/

/-!
## Points a checker marked as unclear or missing

- P02 - negotiation by a remitter is excused from indorsement but still needs the (a) elements: a non-issuer transferor and a transferee who becomes the holder. That is a fair reading of 'except for negotiation by a remitter'.
-/

namespace CaliforniaLaw.COM.S3201

/-- How the instrument is payable (P02). -/
inductive Payable where
  | toBearer
  | toIdentifiedPerson
deriving DecidableEq, Repr

/-- A transfer of an instrument (COM 3201). -/
structure Case where
  /-- How the instrument is payable (P02). -/
  payable : Payable := .toIdentifiedPerson
  /-- Possession of the instrument was transferred, voluntarily or involuntarily (P01). -/
  possessionTransferred : Bool := false
  /-- The transferor is the issuer of the instrument (P01). -/
  transferorIsIssuer : Bool := false
  /-- The transferee thereby becomes a holder of the instrument (P01). -/
  transfereeBecomesHolder : Bool := false
  /-- The transfer is by a remitter (P02). -/
  transferByRemitter : Bool := false
  /-- The holder indorsed the instrument (P02). -/
  indorsedByHolder : Bool := false
deriving DecidableEq, Repr

/-- 1 if the transfer is a "negotiation": possession transferred by a non-issuer to a person who becomes holder, and, if the instrument is payable to an identified person and the transfer is not by a remitter, also indorsed by the holder; bearer paper needs possession alone; else 0. -/
-- "(a) 'Negotiation' means a transfer of possession, whether voluntary or involuntary, of an
-- instrument by a person other than the issuer to a person who thereby becomes its holder."
-- "(b) Except for negotiation by a remitter, if an instrument is payable to an identified person,
-- negotiation requires transfer of possession of the instrument and its indorsement by the holder.
-- If an instrument is payable to bearer, it may be negotiated by transfer of possession alone."
-- Reading: the (a) elements always apply; (b) adds indorsement only for order paper, not by a remitter.
def isNegotiation (c : Case) : Nat :=
  let base := c.possessionTransferred && !c.transferorIsIssuer && c.transfereeBecomesHolder
  let extra :=
    match c.payable with
    | Payable.toBearer => true
    | Payable.toIdentifiedPerson => c.transferByRemitter || c.indorsedByHolder
  if base && extra then 1 else 0

#guard isNegotiation { payable := .toBearer, possessionTransferred := true, transfereeBecomesHolder := true } == 1
#guard isNegotiation { payable := .toBearer, possessionTransferred := true, transfereeBecomesHolder := true, transferorIsIssuer := true } == 0
#guard isNegotiation { payable := .toBearer, possessionTransferred := true, transfereeBecomesHolder := false } == 0
#guard isNegotiation { payable := .toBearer, possessionTransferred := false, transfereeBecomesHolder := true } == 0
#guard isNegotiation { possessionTransferred := true, transfereeBecomesHolder := true } == 0
#guard isNegotiation { possessionTransferred := true, transfereeBecomesHolder := true, indorsedByHolder := true } == 1
#guard isNegotiation { possessionTransferred := true, transfereeBecomesHolder := true, transferByRemitter := true } == 1
#guard isNegotiation { possessionTransferred := true, transfereeBecomesHolder := false, transferByRemitter := true } == 0
#guard isNegotiation { possessionTransferred := true, transfereeBecomesHolder := true, indorsedByHolder := true, transferorIsIssuer := true } == 0
#guard isNegotiation {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- order paper, indorsed (P01 P02): possession plus indorsement
#guard (isNegotiation {payable := .toIdentifiedPerson, possessionTransferred := true, transfereeBecomesHolder := true, indorsedByHolder := true} == 1)

-- order paper, not indorsed (P02): indorsement required
#guard (isNegotiation {payable := .toIdentifiedPerson, possessionTransferred := true, transfereeBecomesHolder := true, indorsedByHolder := false} == 0)

-- order paper by remitter, no indorsement (P01 P02): except for negotiation by a remitter
#guard (isNegotiation {payable := .toIdentifiedPerson, possessionTransferred := true, transfereeBecomesHolder := true, transferByRemitter := true} == 1)

-- order paper, indorsed, no possession (P01 P02): transfer of possession required
#guard (isNegotiation {payable := .toIdentifiedPerson, possessionTransferred := false, transfereeBecomesHolder := true, indorsedByHolder := true} == 0)

-- order paper by issuer (P01): transfer by a person other than the issuer
#guard (isNegotiation {payable := .toIdentifiedPerson, possessionTransferred := true, transferorIsIssuer := true, transfereeBecomesHolder := true, indorsedByHolder := true} == 0)

-- bearer paper, possession alone (P01 P03): bearer paper negotiated by possession alone
#guard (isNegotiation {payable := .toBearer, possessionTransferred := true, transfereeBecomesHolder := true} == 1)

-- bearer paper, also indorsed (P03): indorsement not needed but harmless
#guard (isNegotiation {payable := .toBearer, possessionTransferred := true, transfereeBecomesHolder := true, indorsedByHolder := true} == 1)

-- bearer paper, no possession (P01 P03): possession required
#guard (isNegotiation {payable := .toBearer, possessionTransferred := false, transfereeBecomesHolder := true} == 0)

-- bearer paper by issuer (P01): issuance is not negotiation
#guard (isNegotiation {payable := .toBearer, possessionTransferred := true, transferorIsIssuer := true, transfereeBecomesHolder := true} == 0)

-- bearer paper, transferee not holder (P01): transferee must thereby become holder
#guard (isNegotiation {payable := .toBearer, possessionTransferred := true, transfereeBecomesHolder := false} == 0)

-- order paper indorsed, transferee not holder (P01 P02): transferee must become holder
#guard (isNegotiation {payable := .toIdentifiedPerson, possessionTransferred := true, transfereeBecomesHolder := false, indorsedByHolder := true} == 0)

-- nothing (P01): no transfer
#guard (isNegotiation {} == 0)

end CaliforniaLaw.COM.S3201
