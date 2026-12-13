/-!
# Civil Code § 1589

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** A voluntary acceptance of the benefit of a transaction is equivalent to a consent to all the obligations arising from it, so far as the facts are known, or ought to be known, to the person accepting.
-/

/-!
## Choices made where the text is open

- "so far as the facts are known, or ought to be known" could limit the extent of consent obligation by obligation (my reading) or be a general limit on the whole transaction. Confirm.
- What "ought to be known" requires (a reasonable-person standard) is left to a court; I take it as a given fact.
- What counts as "voluntary" acceptance is left to a court; taken as a given fact.
-/

/-!
## Points a checker marked as unclear or missing

- 'so far as the facts are known' is read as all-or-nothing for each obligation, rather than as a partial extent of a single obligation. That is a fair reading given the per-obligation Case.
-/

namespace CaliforniaLaw.CIV.S1589

/-- Facts about a person accepting a transaction's benefit and one obligation arising from it (CIV 1589). -/
structure Case where
  /-- The person accepted the benefit of the transaction voluntarily (P01). -/
  voluntaryAcceptance : Bool := false
  /-- The obligation arises from that transaction (P01). -/
  obligationArisesFromTransaction : Bool := false
  /-- The person actually knows the facts relating to the obligation (P01). -/
  factsKnown : Bool := false
  /-- The person ought to know those facts (P01). -/
  factsOughtToBeKnown : Bool := false
  deriving DecidableEq, Repr

/- "A voluntary acceptance of the benefit of a transaction is equivalent to a consent to all the obligations arising from it,
   so far as the facts are known, or ought to be known, to the person accepting."
   "so far as" is read as: consent to this obligation only if its facts are known or ought to be known. -/
/-- Whether the acceptance is equivalent to consent to this obligation. Does NOT cover whether the obligation is otherwise enforceable. -/
def consentsToObligation (c : Case) : Bool :=
  c.voluntaryAcceptance && c.obligationArisesFromTransaction && (c.factsKnown || c.factsOughtToBeKnown)

#guard consentsToObligation { voluntaryAcceptance := true, obligationArisesFromTransaction := true, factsKnown := true } = true
#guard consentsToObligation { voluntaryAcceptance := true, obligationArisesFromTransaction := true, factsOughtToBeKnown := true } = true
#guard consentsToObligation { voluntaryAcceptance := true, obligationArisesFromTransaction := true, factsKnown := true, factsOughtToBeKnown := true } = true
#guard consentsToObligation { voluntaryAcceptance := true, obligationArisesFromTransaction := true } = false
#guard consentsToObligation { obligationArisesFromTransaction := true, factsKnown := true } = false
#guard consentsToObligation { voluntaryAcceptance := true, factsKnown := true } = false
#guard consentsToObligation { voluntaryAcceptance := true, factsOughtToBeKnown := true } = false
#guard consentsToObligation { factsKnown := true, factsOughtToBeKnown := true } = false
#guard consentsToObligation {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all facts (P01): voluntary, arising, known
#guard (consentsToObligation {voluntaryAcceptance := true, obligationArisesFromTransaction := true, factsKnown := true, factsOughtToBeKnown := true} == true)

-- known only (P01): known suffices
#guard (consentsToObligation {voluntaryAcceptance := true, obligationArisesFromTransaction := true, factsKnown := true} == true)

-- ought to know only (P01): ought to be known suffices
#guard (consentsToObligation {voluntaryAcceptance := true, obligationArisesFromTransaction := true, factsOughtToBeKnown := true} == true)

-- neither known nor ought (P01): only so far as facts known or ought to be
#guard (consentsToObligation {voluntaryAcceptance := true, obligationArisesFromTransaction := true} == false)

-- not voluntary (P01): must be voluntary
#guard (consentsToObligation {voluntaryAcceptance := false, obligationArisesFromTransaction := true, factsKnown := true} == false)

-- not voluntary, both knowledge (P01): must be voluntary
#guard (consentsToObligation {voluntaryAcceptance := false, obligationArisesFromTransaction := true, factsKnown := true, factsOughtToBeKnown := true} == false)

-- obligation not from transaction (P01): only obligations arising from it
#guard (consentsToObligation {voluntaryAcceptance := true, obligationArisesFromTransaction := false, factsKnown := true} == false)

-- not from transaction, ought (P01): only obligations arising from it
#guard (consentsToObligation {voluntaryAcceptance := true, obligationArisesFromTransaction := false, factsOughtToBeKnown := true} == false)

-- nothing (P01): no facts
#guard (consentsToObligation {} == false)

-- voluntary only (P01): missing other elements
#guard (consentsToObligation {voluntaryAcceptance := true} == false)

-- arises and ought, not voluntary (P01): must be voluntary
#guard (consentsToObligation {obligationArisesFromTransaction := true, factsOughtToBeKnown := true} == false)

-- known only, nothing else (P01): missing voluntary and arising
#guard (consentsToObligation {factsKnown := true} == false)

end CaliforniaLaw.CIV.S1589
