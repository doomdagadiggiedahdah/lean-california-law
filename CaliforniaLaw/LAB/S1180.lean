/-!
# Labor Code § 1180

Status: **passed**

## The law

Stats. 1949, Ch. 1454. In force from between 1949-01-01 and 1951-01-01 (exact day not in files).

**P01** The proceedings and deliberations of the wage board shall be made a matter of record for the use of the commission, and shall be admissible as evidence in any proceedings before the commission.
-/

/-!
## Choices made where the text is open

- The section says nothing about admissibility outside proceedings before the commission; I return false there (this section grants none), but other rules may allow it.
- The duty to make the proceedings "a matter of record" is not modelled (no fact for it in the header).
-/

namespace CaliforniaLaw.LAB.S1180

/-- Facts about an item offered as evidence (LAB 1180, P01). -/
structure Case where
  /-- The item is the proceedings or deliberations of the wage board (P01). -/
  isWageBoardProceedings : Bool := false
  /-- The proceeding in which it is offered is before the commission (P01). -/
  proceedingBeforeCommission : Bool := false
  deriving DecidableEq, Repr

/-- Is the item admissible as evidence under this section? true = yes. Does NOT cover other evidence rules. -/
-- "The proceedings and deliberations of the wage board ... shall be admissible as evidence in any
-- proceedings before the commission."
-- Reading: admissible only if it is wage board proceedings and the proceeding is before the commission.
-- The duty to make them a matter of record is not modelled.
def isAdmissible (c : Case) : Bool :=
  c.isWageBoardProceedings && c.proceedingBeforeCommission

#guard isAdmissible { isWageBoardProceedings := true, proceedingBeforeCommission := true } = true
#guard isAdmissible { isWageBoardProceedings := true, proceedingBeforeCommission := false } = false
#guard isAdmissible { isWageBoardProceedings := false, proceedingBeforeCommission := true } = false
#guard isAdmissible {} = false
#guard isAdmissible { proceedingBeforeCommission := true } = false
#guard isAdmissible { isWageBoardProceedings := true } = false
#guard (!isAdmissible {}) = true
#guard (isAdmissible { isWageBoardProceedings := true, proceedingBeforeCommission := true } && true) = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- wage board record before commission (P01): admissible in proceedings before the commission
#guard (isAdmissible {isWageBoardProceedings := true, proceedingBeforeCommission := true} == true)

-- wage board record elsewhere (P01): section only makes it admissible before the commission
#guard (isAdmissible {isWageBoardProceedings := true, proceedingBeforeCommission := false} == false)

-- other item before commission (P01): section covers only wage board proceedings
#guard (isAdmissible {isWageBoardProceedings := false, proceedingBeforeCommission := true} == false)

-- neither (P01): not covered
#guard (isAdmissible {isWageBoardProceedings := false, proceedingBeforeCommission := false} == false)

-- defaults (P01): both false by default
#guard (isAdmissible {} == false)

-- only wage board set (P01): not before the commission
#guard (isAdmissible {isWageBoardProceedings := true} == false)

-- only commission set (P01): not wage board proceedings
#guard (isAdmissible {proceedingBeforeCommission := true} == false)

-- both set, decide form (P01): any proceedings before the commission
#guard (decide (isAdmissible {isWageBoardProceedings := true, proceedingBeforeCommission := true} = true))

-- elsewhere, negated (P01): not before the commission
#guard (!isAdmissible {isWageBoardProceedings := true})

-- fields in other order (P01): both conditions met
#guard (isAdmissible {proceedingBeforeCommission := true, isWageBoardProceedings := true} == true)

-- both conditions differ (P01): the commission forum matters
#guard (isAdmissible {isWageBoardProceedings := true, proceedingBeforeCommission := true} != isAdmissible {isWageBoardProceedings := true, proceedingBeforeCommission := false})

-- wage board matters (P01): only wage board record covered
#guard (isAdmissible {isWageBoardProceedings := true, proceedingBeforeCommission := true} != isAdmissible {isWageBoardProceedings := false, proceedingBeforeCommission := true})

end CaliforniaLaw.LAB.S1180
