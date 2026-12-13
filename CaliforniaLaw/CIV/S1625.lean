/-!
# Civil Code § 1625

Status: **passed**

## The law

Stats. 1905, Ch. 451. In force from between 1905-01-01 and 1907-01-01 (exact day not in files).

**P01** The execution of a contract in writing, whether the law requires it to be written or not, supersedes all the negotiations or stipulations concerning its matter which preceded or accompanied the execution of the instrument.
-/

/-!
## Choices made where the text is open

- "Concerning its matter": whether a given negotiation concerns the matter of the contract is a fact left to the court; the function takes it as given by concernsSameMatter.
-/

namespace CaliforniaLaw.CIV.S1625

/-- When a negotiation or stipulation happened relative to execution of the writing (P01). -/
inductive Timing where
  /-- Before or at the same time as execution of the instrument. -/
  | precededOrAccompanied
  /-- After execution of the instrument. -/
  | after
  deriving DecidableEq, Repr

structure Case where
  /-- A contract in writing was executed (whether or not the law requires a writing) (P01). -/
  writtenContractExecuted : Bool := false
  /-- The negotiation or stipulation concerns the matter of the contract (P01). -/
  concernsSameMatter : Bool := true
  /-- When the negotiation or stipulation happened relative to execution (P01). -/
  timing : Timing := Timing.precededOrAccompanied
  deriving DecidableEq, Repr

/-- Whether the negotiation or stipulation is superseded by the written contract (P01). Does NOT cover exceptions (fraud, mistake, etc.) found elsewhere. -/
-- "The execution of a contract in writing, whether the law requires it to be written or not, supersedes all the
-- negotiations or stipulations concerning its matter which preceded or accompanied the execution of the instrument."
def superseded (c : Case) : Bool :=
  c.writtenContractExecuted && c.concernsSameMatter && c.timing == Timing.precededOrAccompanied

#guard superseded { writtenContractExecuted := true } == true
#guard superseded {} == false
#guard superseded { writtenContractExecuted := true, concernsSameMatter := false } == false
#guard superseded { writtenContractExecuted := true, timing := Timing.after } == false
#guard superseded { writtenContractExecuted := false, timing := Timing.after } == false
#guard superseded { writtenContractExecuted := false, concernsSameMatter := false } == false
#guard superseded { writtenContractExecuted := true, concernsSameMatter := true, timing := Timing.precededOrAccompanied } == true
#guard superseded { writtenContractExecuted := true, concernsSameMatter := false, timing := Timing.after } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- prior negotiation on same matter (P01): execution supersedes prior negotiations on its matter
#guard (superseded ({ writtenContractExecuted := true, concernsSameMatter := true, timing := Timing.precededOrAccompanied } : Case) == true)

-- defaults plus executed (P01): same matter and preceding by default
#guard (superseded ({ writtenContractExecuted := true } : Case) == true)

-- no written contract executed (P01): supersession comes from execution of a writing
#guard (superseded ({ writtenContractExecuted := false, concernsSameMatter := true, timing := Timing.precededOrAccompanied } : Case) == false)

-- defaults (P01): no writing executed by default
#guard (superseded ({} : Case) == false)

-- different matter (P01): only negotiations concerning its matter
#guard (superseded ({ writtenContractExecuted := true, concernsSameMatter := false, timing := Timing.precededOrAccompanied } : Case) == false)

-- after execution (P01): only those preceding or accompanying execution
#guard (superseded ({ writtenContractExecuted := true, concernsSameMatter := true, timing := Timing.after } : Case) == false)

-- after and different matter (P01): neither condition met
#guard (superseded ({ writtenContractExecuted := true, concernsSameMatter := false, timing := Timing.after } : Case) == false)

-- not executed, after (P01): no writing
#guard (superseded ({ writtenContractExecuted := false, concernsSameMatter := true, timing := Timing.after } : Case) == false)

-- not executed, different matter (P01): no writing
#guard (superseded ({ writtenContractExecuted := false, concernsSameMatter := false, timing := Timing.precededOrAccompanied } : Case) == false)

-- nothing satisfied (P01): no condition met
#guard (superseded ({ writtenContractExecuted := false, concernsSameMatter := false, timing := Timing.after } : Case) == false)

-- accompanying stipulation, explicit timing (P01): accompanied execution counts
#guard (superseded ({ writtenContractExecuted := true, timing := Timing.precededOrAccompanied } : Case) == true)

-- after, defaults otherwise (P01): subsequent stipulations not superseded
#guard (superseded ({ writtenContractExecuted := true, timing := Timing.after } : Case) == false)

end CaliforniaLaw.CIV.S1625
