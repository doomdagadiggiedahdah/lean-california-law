/-!
# Commercial Code § 3117

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** Subject to applicable law regarding exclusion of proof of contemporaneous or previous agreements, the obligation of a party to an instrument to pay the instrument may be modified, supplemented, or nullified by a separate agreement of the obligor and a person entitled to enforce the instrument, if the instrument is issued or the obligation is incurred in reliance on the agreement or as part of the same transaction giving rise to the agreement.

**P02** To the extent an obligation is modified, supplemented, or nullified by an agreement under this section, the agreement is a
defense to the obligation.
-/

/-!
## Choices made where the text is open

- "reliance on the agreement or as part of the same transaction": modelled as either one suffices (plainest reading of "or").
- "Subject to applicable law regarding exclusion of proof": modelled as the given fact proofExcluded defeating the defense entirely; a court may only exclude in part.
- Any effect (modifies, supplements, nullifies) makes the agreement a defense; the extent of the defense is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- The parol evidence limit is modelled as one proofExcluded flag. That is fair for 'subject to applicable law regarding exclusion of proof'.
- The extent of the defense under P02 ('to the extent') is not modelled; only whether a defense exists.
-/

namespace CaliforniaLaw.COM.S3117

/-- Effect of the separate agreement on the obligation to pay the instrument (P01, P02). -/
inductive Effect where
  /-- Modifies the obligation. -/
  | modifies
  /-- Supplements the obligation. -/
  | supplements
  /-- Nullifies the obligation. -/
  | nullifies
  /-- No effect on the obligation. -/
  | none
  deriving DecidableEq, Repr

structure Case where
  /-- There is a separate agreement between the obligor and a person entitled to enforce the instrument (P01). -/
  separateAgreement : Bool := false
  /-- The instrument was issued or the obligation incurred in reliance on the agreement (P01). -/
  issuedInReliance : Bool := false
  /-- The instrument was issued or obligation incurred as part of the same transaction giving rise to the agreement (P01). -/
  sameTransaction : Bool := false
  /-- Applicable law on exclusion of proof of contemporaneous or previous agreements (parol evidence) bars proof of the agreement (P01). -/
  proofExcluded : Bool := false
  /-- What the agreement does to the obligation (P01, P02). -/
  effect : Effect := .none
  deriving DecidableEq, Repr

/-- Whether the agreement is a defense to the obligation to pay the instrument (P01, P02).
    Does NOT cover the extent of the defense. -/
-- P01: "Subject to applicable law regarding exclusion of proof of contemporaneous or previous
-- agreements, the obligation of a party to an instrument to pay the instrument may be modified,
-- supplemented, or nullified by a separate agreement of the obligor and a person entitled to enforce
-- the instrument, if the instrument is issued or the obligation is incurred in reliance on the
-- agreement or as part of the same transaction giving rise to the agreement."
-- P02: "To the extent an obligation is modified, supplemented, or nullified by an agreement under
-- this section, the agreement is a defense to the obligation."
-- Reading: reliance OR same transaction; any effect other than none; proof not excluded.
def agreementIsDefense (c : Case) : Bool :=
  c.separateAgreement && (c.issuedInReliance || c.sameTransaction) && !c.proofExcluded
    && decide (c.effect ≠ Effect.none)

#guard agreementIsDefense { separateAgreement := true, issuedInReliance := true, effect := .modifies } = true
#guard agreementIsDefense { separateAgreement := true, sameTransaction := true, effect := .nullifies } = true
#guard agreementIsDefense { separateAgreement := true, sameTransaction := true, effect := .supplements } = true
#guard agreementIsDefense { separateAgreement := true, issuedInReliance := true, sameTransaction := true, effect := .none } = false
#guard agreementIsDefense { separateAgreement := true, effect := .modifies } = false
#guard agreementIsDefense { issuedInReliance := true, effect := .modifies } = false
#guard agreementIsDefense { separateAgreement := true, issuedInReliance := true, proofExcluded := true, effect := .modifies } = false
#guard agreementIsDefense {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- reliance, modifies (P01 P02): modified obligation, agreement is a defense
#guard (agreementIsDefense {separateAgreement := true, issuedInReliance := true, effect := Effect.modifies} == true)

-- same transaction, nullifies (P01 P02): same transaction suffices
#guard (agreementIsDefense {separateAgreement := true, sameTransaction := true, effect := Effect.nullifies} == true)

-- both, supplements (P01 P02): supplemented obligation listed in P02
#guard (agreementIsDefense {separateAgreement := true, issuedInReliance := true, sameTransaction := true, effect := Effect.supplements} == true)

-- no reliance nor same transaction (P01): one of the two links required
#guard (agreementIsDefense {separateAgreement := true, effect := Effect.modifies} == false)

-- no separate agreement (P01): needs a separate agreement
#guard (agreementIsDefense {issuedInReliance := true, effect := Effect.modifies} == false)

-- parol evidence excludes proof (P01): subject to exclusion of proof
#guard (agreementIsDefense {separateAgreement := true, issuedInReliance := true, proofExcluded := true, effect := Effect.modifies} == false)

-- agreement with no effect (P02): defense only to the extent modified, supplemented or nullified
#guard (agreementIsDefense {separateAgreement := true, issuedInReliance := true, effect := Effect.none} == false)

-- defaults (P01): nothing
#guard (agreementIsDefense {} == false)

-- same transaction, excluded, nullifies (P01): proof excluded
#guard (agreementIsDefense {separateAgreement := true, sameTransaction := true, proofExcluded := true, effect := Effect.nullifies} == false)

-- same transaction, supplements (P01 P02): supplements
#guard (agreementIsDefense {separateAgreement := true, sameTransaction := true, effect := Effect.supplements} == true)

-- reliance, nullifies (P01 P02): nullifies
#guard (agreementIsDefense {separateAgreement := true, issuedInReliance := true, effect := Effect.nullifies} == true)

-- no link, nullifies (P01): no reliance or same transaction
#guard (agreementIsDefense {separateAgreement := true, effect := Effect.nullifies} == false)

-- no agreement, both links, supplements (P01): no separate agreement
#guard (agreementIsDefense {issuedInReliance := true, sameTransaction := true, effect := Effect.supplements} == false)

end CaliforniaLaw.COM.S3117
