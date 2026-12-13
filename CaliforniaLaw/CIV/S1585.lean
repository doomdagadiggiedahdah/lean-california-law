/-!
# Civil Code § 1585

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** An acceptance must be absolute and unqualified, or must include in itself an acceptance of that character which the proposer can separate from the rest, and which will conclude the person accepting.

**P02** A qualified acceptance is a new proposal.
-/

/-!
## Choices made where the text is open

- Whether a part of a response is "separable" by the proposer and "will conclude the person accepting" is left to the caller's flag; a court may decide it.
-/

/-!
## Points a checker marked as unclear or missing

- includesSeparableAbsoluteAcceptance bundles three conditions (the inner acceptance is of that character, it is separable by the proposer, and it concludes the acceptor) into one flag. The user must judge all three together; no case can show them separately.
-/

namespace CaliforniaLaw.CIV.S1585

/-- The legal effect of a purported acceptance. -/
inductive Effect where
  /-- It is an acceptance that concludes the person accepting (P01). -/
  | concludesAcceptance
  /-- It is a qualified acceptance, which is a new proposal (P02). -/
  | newProposal
  deriving DecidableEq, Repr

/-- Facts about a response to a proposal (CIV 1585). -/
structure Case where
  /-- P01: the response is absolute and unqualified. -/
  absoluteAndUnqualified : Bool := false
  /-- P01: the response includes within itself an absolute, unqualified acceptance which the proposer can separate from the rest and which will conclude the person accepting. -/
  includesSeparableAbsoluteAcceptance : Bool := false
  deriving DecidableEq, Repr

/-- The effect of the response: `concludesAcceptance` if it is absolute and unqualified or contains a separable one (P01); otherwise it is a qualified acceptance and so `newProposal` (P02). Does NOT cover whether a contract is otherwise formed, timing or manner of acceptance. -/
-- P01: "An acceptance must be absolute and unqualified, or must include in itself an acceptance
-- of that character which the proposer can separate from the rest, and which will conclude the
-- person accepting."
-- P02: "A qualified acceptance is a new proposal."
def effect (c : Case) : Effect :=
  if c.absoluteAndUnqualified || c.includesSeparableAbsoluteAcceptance then
    Effect.concludesAcceptance
  else
    Effect.newProposal

#guard effect { absoluteAndUnqualified := true } = Effect.concludesAcceptance
#guard effect { includesSeparableAbsoluteAcceptance := true } = Effect.concludesAcceptance
#guard effect { absoluteAndUnqualified := true, includesSeparableAbsoluteAcceptance := true } = Effect.concludesAcceptance
#guard effect {} = Effect.newProposal
#guard effect { absoluteAndUnqualified := false, includesSeparableAbsoluteAcceptance := false } = Effect.newProposal
#guard effect { includesSeparableAbsoluteAcceptance := false, absoluteAndUnqualified := true } ≠ Effect.newProposal
#guard effect { includesSeparableAbsoluteAcceptance := true } ≠ Effect.newProposal
#guard effect {} ≠ Effect.concludesAcceptance

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- absolute and unqualified (P01): an absolute and unqualified acceptance is an acceptance
#guard (effect {absoluteAndUnqualified := true} == Effect.concludesAcceptance)

-- absolute is not a new proposal (P01 P02): not qualified, so not a new proposal
#guard (effect {absoluteAndUnqualified := true} != Effect.newProposal)

-- separable absolute part (P01): includes a separable acceptance that concludes the acceptor
#guard (effect {includesSeparableAbsoluteAcceptance := true} == Effect.concludesAcceptance)

-- separable part is not a new proposal (P01 P02): P01 is met by the separable part
#guard (effect {includesSeparableAbsoluteAcceptance := true} != Effect.newProposal)

-- both conditions (P01): either branch of P01 suffices
#guard (effect {absoluteAndUnqualified := true, includesSeparableAbsoluteAcceptance := true} == Effect.concludesAcceptance)

-- both conditions not new proposal (P01 P02): P01 satisfied
#guard (effect {absoluteAndUnqualified := true, includesSeparableAbsoluteAcceptance := true} != Effect.newProposal)

-- qualified, no separable part (P02): a qualified acceptance is a new proposal
#guard (effect {} == Effect.newProposal)

-- qualified does not conclude (P01 P02): fails P01
#guard (effect {} != Effect.concludesAcceptance)

-- explicit false flags (P02): neither branch of P01
#guard (effect {absoluteAndUnqualified := false, includesSeparableAbsoluteAcceptance := false} == Effect.newProposal)

-- decide absolute (P01): absolute alone suffices
#guard (decide (effect {absoluteAndUnqualified := true, includesSeparableAbsoluteAcceptance := false} = Effect.concludesAcceptance))

-- decide separable (P01): separable alone suffices
#guard (decide (effect {absoluteAndUnqualified := false, includesSeparableAbsoluteAcceptance := true} = Effect.concludesAcceptance))

-- decide qualified (P02): qualified acceptance is a new proposal
#guard (decide (effect {absoluteAndUnqualified := false, includesSeparableAbsoluteAcceptance := false} = Effect.newProposal))

end CaliforniaLaw.CIV.S1585
