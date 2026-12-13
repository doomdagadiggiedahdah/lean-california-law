/-!
# Civil Code § 1738.9

Status: **passed**

## The law

Stats. 1975, Ch. 953. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** This title shall not apply to a written contract executed prior to the effective date of this title, unless either the parties agree by mutual written consent that this title shall apply or such contract is extended or renewed after the effective date of this title.

**P02** The provisions of this title shall prevail over any conflicting or inconsistent provisions of the Commercial Code affecting the subject matter of this title.
-/

/-!
## Choices made where the text is open

- The effective date of "this title" is not in the files; the model uses only the header facts about whether the contract came before it.
- The section only carves out written contracts made before the effective date. An unwritten contract made earlier is treated as covered. A person should confirm.
- "Extended or renewed after the effective date" is a single yes/no fact; whether an extension or renewal by conduct counts is left to a court.
- What counts as a "conflicting or inconsistent" Commercial Code provision is taken from the header fact; a court decides.
- If the title does not apply to a contract, the model says the title does not prevail over the Commercial Code for that contract.
-/

/-!
## Points a checker marked as unclear or missing

- P01 speaks only of written contracts. The code treats a pre-effective-date non-written contract as covered, but the section is silent on that case.
- P02 is modeled as requiring the title to apply to the contract. That is a fair reading.
-/

namespace CaliforniaLaw.CIV.S1738_9

/-- Facts about a contract and the title's effective date (Civil Code 1738.9). -/
structure Case where
  /-- The contract is a written contract (P01). -/
  isWrittenContract : Bool := true
  /-- The contract was executed before the effective date of the title (P01). -/
  executedBeforeEffectiveDate : Bool := false
  /-- The parties agreed by mutual written consent that the title applies (P01). -/
  mutualWrittenConsentToApply : Bool := false
  /-- The contract was extended or renewed after the effective date of the title (P01). -/
  extendedOrRenewedAfterEffectiveDate : Bool := false
  /-- A provision of the title conflicts or is inconsistent with a Commercial Code provision on the same subject matter (P02). -/
  conflictsWithCommercialCode : Bool := false
  deriving DecidableEq, Repr

/-- True if the title applies to the contract: false only for a written contract executed before the effective date with neither mutual written consent nor extension or renewal after that date. -/
-- "This title shall not apply to a written contract executed prior to the effective date of
-- this title, unless either the parties agree by mutual written consent that this title shall
-- apply or such contract is extended or renewed after the effective date of this title."
-- The "unless either ... or ..." means one of the two is enough.
def titleApplies (c : Case) : Bool :=
  !(c.isWrittenContract && c.executedBeforeEffectiveDate)
  || c.mutualWrittenConsentToApply
  || c.extendedOrRenewedAfterEffectiveDate

/-- True if the title's provision prevails over the conflicting Commercial Code provision (requires the title to apply and a conflict, P02). -/
-- "The provisions of this title shall prevail over any conflicting or inconsistent provisions
-- of the Commercial Code affecting the subject matter of this title."
def titlePrevailsOverCommercialCode (c : Case) : Bool :=
  titleApplies c && c.conflictsWithCommercialCode

#guard titleApplies ({} : Case)
#guard !titleApplies ({ executedBeforeEffectiveDate := true } : Case)
#guard titleApplies ({ executedBeforeEffectiveDate := true, mutualWrittenConsentToApply := true } : Case)
#guard titleApplies ({ executedBeforeEffectiveDate := true, extendedOrRenewedAfterEffectiveDate := true } : Case)
#guard titleApplies ({ executedBeforeEffectiveDate := true, mutualWrittenConsentToApply := true, extendedOrRenewedAfterEffectiveDate := true } : Case)
#guard titleApplies ({ isWrittenContract := false, executedBeforeEffectiveDate := true } : Case)
#guard titleApplies ({ executedBeforeEffectiveDate := false } : Case)
#guard !titlePrevailsOverCommercialCode ({} : Case)
#guard titlePrevailsOverCommercialCode ({ conflictsWithCommercialCode := true } : Case)
#guard !titlePrevailsOverCommercialCode ({ executedBeforeEffectiveDate := true, conflictsWithCommercialCode := true } : Case)
#guard titlePrevailsOverCommercialCode ({ executedBeforeEffectiveDate := true, extendedOrRenewedAfterEffectiveDate := true, conflictsWithCommercialCode := true } : Case)

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- contract after effective date (P01): not executed before effective date
#guard (titleApplies {} == true)

-- written, before, no exception (P01): pre-existing written contract excluded
#guard (titleApplies {executedBeforeEffectiveDate := true} == false)

-- before, mutual consent (P01): parties agreed in writing
#guard (titleApplies {executedBeforeEffectiveDate := true, mutualWrittenConsentToApply := true} == true)

-- before, renewed after (P01): extended or renewed after effective date
#guard (titleApplies {executedBeforeEffectiveDate := true, extendedOrRenewedAfterEffectiveDate := true} == true)

-- before, both exceptions (P01): either suffices
#guard (titleApplies {executedBeforeEffectiveDate := true, mutualWrittenConsentToApply := true, extendedOrRenewedAfterEffectiveDate := true} == true)

-- not written, before (P01): exclusion covers only written contracts
#guard (titleApplies {isWrittenContract := false, executedBeforeEffectiveDate := true} == true)

-- prevails on conflict (P02): title prevails over conflicting Commercial Code
#guard (titlePrevailsOverCommercialCode {conflictsWithCommercialCode := true} == true)

-- no conflict (P02): nothing to prevail over
#guard (titlePrevailsOverCommercialCode {} == false)

-- conflict but title does not apply (P01 P02): title does not apply to contract
#guard (titlePrevailsOverCommercialCode {executedBeforeEffectiveDate := true, conflictsWithCommercialCode := true} == false)

-- conflict, renewed after (P01 P02): title applies and conflicts
#guard (titlePrevailsOverCommercialCode {executedBeforeEffectiveDate := true, extendedOrRenewedAfterEffectiveDate := true, conflictsWithCommercialCode := true} == true)

-- conflict, consent (P01 P02): title applies and conflicts
#guard (titlePrevailsOverCommercialCode {executedBeforeEffectiveDate := true, mutualWrittenConsentToApply := true, conflictsWithCommercialCode := true} == true)

-- no conflict, title applies via renewal (P02): no conflict
#guard (titlePrevailsOverCommercialCode {executedBeforeEffectiveDate := true, extendedOrRenewedAfterEffectiveDate := true} == false)

end CaliforniaLaw.CIV.S1738_9
