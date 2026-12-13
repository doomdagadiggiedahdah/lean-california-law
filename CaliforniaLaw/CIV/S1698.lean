/-!
# Civil Code § 1698

Status: **passed**

## The law

Stats. 1976, Ch. 109. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** (a) A contract in writing may be modified by a contract in writing.

**P02** (b) A contract in writing may be modified by an oral agreement to the extent that the oral agreement is executed by the parties.

**P03** (c) Unless the contract otherwise expressly provides, a contract in writing may be modified by an oral agreement supported by new consideration.

**P04** The statute of frauds (Section 1624) is required to be satisfied if the contract as modified is within its provisions.

**P05** (d) Nothing in this section precludes in an appropriate case the application of rules of law concerning estoppel, oral novation and substitution of a new agreement, rescission of a written contract by an oral agreement, waiver of a provision of a written contract, or oral independent collateral contracts.
-/

/-!
## Choices made where the text is open

- Is the statute of frauds requirement in P04 about the oral modification only, or also a written one? The model applies it to every form.
- Does P04 apply when the original contract is not in writing? The model's statuteOfFraudsRequired uses only the "within the statute" fact; modificationEffective is false when the original is not in writing, since the section concerns contracts in writing.
- Does "unless the contract otherwise expressly provides" in (c) cover only terms barring oral modification, or also other express terms? The model uses the single header field.
- When the contract bars (c) but some parts were executed, only the executed parts take effect, under (b).
- Whether an oral agreement is "executed" is counted by parts (the header's measure); a court may judge executed differently.
- P04 (statute of frauds) is placed inside subdivision (c); whether it also limits (a) written modifications and (b) executed oral modifications is not settled by the words, so cases with the modified contract within the statute of frauds under (a) or (b) are left out.
- Executed count greater than the total parts: an impossible input, not addressed by the section.
-/

/-!
## Points a checker marked as unclear or missing

- P04 (statute of frauds) sits inside subdivision (c), but the code applies it to every route, including (a) written and (b) executed oral modifications. Its wording ('if the contract as modified is within its provisions') is general, so this is a fair reading.
- The code reads the 'unless the contract otherwise expressly provides' limit as blocking only route (c), not (a) or (b). That matches where the words sit.
- P02's 'to the extent executed' is modeled as a count of parts. Partial performance that cannot be counted in discrete parts is not expressible.
- The P05 doctrines (estoppel, novation, rescission, waiver, collateral contracts) are recorded but never change modificationEffective. This is consistent with P05 being a savings clause.
-/

namespace CaliforniaLaw.CIV.S1698

/-- How the modification was made. -/
inductive ModificationForm where
  /-- By a contract in writing (P01). -/
  | writing
  /-- By oral agreement (P02, P03). -/
  | oral
  deriving DecidableEq, Repr

/-- Facts about one attempted modification of a written contract. -/
structure Case where
  /-- The original contract is in writing (P01). -/
  originalInWriting : Bool := true
  /-- Form of the modification (P01-P03). -/
  form : ModificationForm := ModificationForm.writing
  /-- For an oral modification: the number of parts (for example deliveries or payments) the oral agreement changes. 0 if not oral (P02). -/
  oralPartsTotal : Nat := 0
  /-- For an oral modification: how many of those parts the parties have executed (performed) (P02). Should not exceed oralPartsTotal. -/
  oralPartsExecuted : Nat := 0
  /-- For an oral modification: it is supported by new consideration (P03). -/
  newConsideration : Bool := false
  /-- The contract expressly provides otherwise, such as that it cannot be modified orally. This only blocks the route in (c) (new consideration); it does not block (b) executed oral modification (P03). -/
  contractExpresslyBarsOralModificationByConsideration : Bool := false
  /-- The contract as modified is within the statute of frauds (Section 1624) (P04). -/
  modifiedContractWithinStatuteOfFrauds : Bool := false
  /-- The statute of frauds is satisfied for the modified contract (P04). -/
  statuteOfFraudsSatisfied : Bool := false
  /-- Another doctrine applies in the appropriate case: estoppel, oral novation or substitution, rescission by oral agreement, waiver, or oral independent collateral contract (P05). Recorded only; not decided here. -/
  otherDoctrineApplies : Bool := false
  deriving DecidableEq, Repr

/-- Whether the statute of frauds must be satisfied for this modification (P04). -/
/- "The statute of frauds (Section 1624) is required to be satisfied if the contract as modified is within its provisions."
   Reading: depends only on the given field, regardless of form. -/
def statuteOfFraudsRequired (c : Case) : Bool :=
  c.modifiedContractWithinStatuteOfFrauds

/-- Helper: the statute of frauds requirement is met or does not apply. -/
def sofOk (c : Case) : Bool :=
  !statuteOfFraudsRequired c || c.statuteOfFraudsSatisfied

/-- Number of parts of an oral modification that are effective under (b) alone, because executed (P02): the executed count, up to the total, and 0 for a non-oral or non-written-contract case or when the statute of frauds is required but not satisfied. Does not count the whole agreement made effective by (c). -/
/- (b) "A contract in writing may be modified by an oral agreement to the extent that the oral agreement is executed by the parties." -/
def partsEffectiveByExecution (c : Case) : Nat :=
  if c.originalInWriting && c.form == ModificationForm.oral && sofOk c then
    min c.oralPartsExecuted c.oralPartsTotal
  else 0

/-- Whether the modification is effective at least in part under (a)-(c), including the statute of frauds requirement of P04 (P01-P04). Does not cover the other doctrines in P05. -/
/- (a) "A contract in writing may be modified by a contract in writing."
   (c) "Unless the contract otherwise expressly provides, a contract in writing may be modified by an oral agreement supported by new consideration."
   Reading: (c) makes the whole oral agreement effective unless the contract expressly provides otherwise. -/
def modificationEffective (c : Case) : Bool :=
  c.originalInWriting && sofOk c &&
    (match c.form with
     | ModificationForm.writing => true
     | ModificationForm.oral =>
         decide (partsEffectiveByExecution c > 0) ||
           (c.newConsideration && !c.contractExpresslyBarsOralModificationByConsideration))

#guard modificationEffective {}
#guard !modificationEffective { originalInWriting := false }
#guard !modificationEffective { modifiedContractWithinStatuteOfFrauds := true, statuteOfFraudsSatisfied := false }
#guard modificationEffective { modifiedContractWithinStatuteOfFrauds := true, statuteOfFraudsSatisfied := true }
#guard partsEffectiveByExecution { form := .oral, oralPartsTotal := 3, oralPartsExecuted := 2 } == 2
#guard partsEffectiveByExecution { form := .oral, oralPartsTotal := 3, oralPartsExecuted := 3 } == 3
#guard partsEffectiveByExecution { form := .oral, oralPartsTotal := 3, oralPartsExecuted := 4 } == 3
#guard partsEffectiveByExecution { form := .oral, oralPartsTotal := 3, oralPartsExecuted := 0 } == 0
#guard partsEffectiveByExecution { form := .writing, oralPartsTotal := 3, oralPartsExecuted := 2 } == 0
#guard partsEffectiveByExecution { form := .oral, oralPartsTotal := 3, oralPartsExecuted := 2, modifiedContractWithinStatuteOfFrauds := true } == 0
#guard modificationEffective { form := .oral, oralPartsTotal := 3, oralPartsExecuted := 1 }
#guard !modificationEffective { form := .oral, oralPartsTotal := 3, oralPartsExecuted := 0 }
#guard modificationEffective { form := .oral, newConsideration := true }
#guard !modificationEffective { form := .oral, newConsideration := true, contractExpresslyBarsOralModificationByConsideration := true }
#guard modificationEffective { form := .oral, newConsideration := true, contractExpresslyBarsOralModificationByConsideration := true, oralPartsTotal := 2, oralPartsExecuted := 1 }
#guard statuteOfFraudsRequired { modifiedContractWithinStatuteOfFrauds := true }
#guard !statuteOfFraudsRequired {}

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- oral, 3 of 5 executed (P02): effective to the extent executed
#guard (partsEffectiveByExecution {form := ModificationForm.oral, oralPartsTotal := 5, oralPartsExecuted := 3} == 3)

-- oral, 0 of 5 executed (P02): nothing executed
#guard (partsEffectiveByExecution {form := ModificationForm.oral, oralPartsTotal := 5, oralPartsExecuted := 0} == 0)

-- oral, 5 of 5 executed (P02): fully executed
#guard (partsEffectiveByExecution {form := ModificationForm.oral, oralPartsTotal := 5, oralPartsExecuted := 5} == 5)

-- oral executed, contract bars oral modification (P02 P03): 'unless the contract otherwise expressly provides' is only in (c)
#guard (partsEffectiveByExecution {form := ModificationForm.oral, oralPartsTotal := 4, oralPartsExecuted := 2, contractExpresslyBarsOralModificationByConsideration := true} == 2)

-- oral executed with consideration too (P02): count is executed parts only
#guard (partsEffectiveByExecution {form := ModificationForm.oral, oralPartsTotal := 4, oralPartsExecuted := 2, newConsideration := true} == 2)

-- original not in writing, parts (P02): section addresses contracts in writing
#guard (partsEffectiveByExecution {originalInWriting := false, form := ModificationForm.oral, oralPartsTotal := 4, oralPartsExecuted := 2} == 0)

-- written modification (P01): writing may be modified by writing
#guard (modificationEffective {form := ModificationForm.writing} == true)

-- original not in writing (P01): (a)-(c) concern contracts in writing
#guard (modificationEffective {originalInWriting := false, form := ModificationForm.writing} == false)

-- oral, 1 of 3 executed (P02): effective in part
#guard (modificationEffective {form := ModificationForm.oral, oralPartsTotal := 3, oralPartsExecuted := 1} == true)

-- oral, nothing executed, no consideration (P02 P03): neither (b) nor (c)
#guard (modificationEffective {form := ModificationForm.oral, oralPartsTotal := 3, oralPartsExecuted := 0} == false)

-- oral, new consideration, not barred (P03): (c)
#guard (modificationEffective {form := ModificationForm.oral, oralPartsTotal := 3, oralPartsExecuted := 0, newConsideration := true} == true)

-- oral, new consideration, contract bars (P03): contract expressly provides otherwise
#guard (modificationEffective {form := ModificationForm.oral, oralPartsTotal := 3, oralPartsExecuted := 0, newConsideration := true, contractExpresslyBarsOralModificationByConsideration := true} == false)

-- oral consideration, SOF required, not satisfied (P03 P04): statute of frauds must be satisfied
#guard (modificationEffective {form := ModificationForm.oral, oralPartsTotal := 3, oralPartsExecuted := 0, newConsideration := true, modifiedContractWithinStatuteOfFrauds := true} == false)

-- oral consideration, SOF required and satisfied (P03 P04): SOF satisfied
#guard (modificationEffective {form := ModificationForm.oral, oralPartsTotal := 3, oralPartsExecuted := 0, newConsideration := true, modifiedContractWithinStatuteOfFrauds := true, statuteOfFraudsSatisfied := true} == true)

-- fully executed, contract bars (P02): bar only affects (c)
#guard (modificationEffective {form := ModificationForm.oral, oralPartsTotal := 3, oralPartsExecuted := 3, contractExpresslyBarsOralModificationByConsideration := true} == true)

-- other doctrine only (P05): P05 doctrines not decided under (a)-(c)
#guard (modificationEffective {form := ModificationForm.oral, oralPartsTotal := 3, oralPartsExecuted := 0, otherDoctrineApplies := true} == false)

-- SOF required when within (P04): contract as modified within its provisions
#guard (statuteOfFraudsRequired {form := ModificationForm.oral, newConsideration := true, modifiedContractWithinStatuteOfFrauds := true} == true)

-- SOF not required when outside (P04): not within its provisions
#guard (statuteOfFraudsRequired {form := ModificationForm.oral, newConsideration := true} == false)

-- SOF not required, written modification outside (P04): not within its provisions
#guard (statuteOfFraudsRequired {form := ModificationForm.writing} == false)

end CaliforniaLaw.CIV.S1698
