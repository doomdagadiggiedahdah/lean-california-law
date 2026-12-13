/-!
# Business and Professions Code § 17074

Status: **passed**

## The law

Stats. 1959, Ch. 1638. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Proof of transportation tariffs when fixed and approved by the Public Utilities Commission of the State of California is presumptive evidence of delivery cost.
-/

/-!
## Choices made where the text is open

- P01 "fixed and approved by the Public Utilities Commission": I read it as requiring both fixed and approved. If either one suffices, the rule changes from && to ||.
-/

/-!
## Points a checker marked as unclear or missing

- 'fixed and approved' is read as requiring both fixing and approval by the CPUC; this is the plain reading.
- the rebuttable nature of the presumption (presumptive, not conclusive) is not represented beyond the Bool.
-/

namespace CaliforniaLaw.BPC.S17074

/-- Facts about proof offered of a transportation tariff (P01). -/
structure Case where
  /-- Proof of a transportation tariff is being offered (P01). -/
  tariffProofOffered : Bool := false
  /-- The tariff was fixed by the Public Utilities Commission of California (P01). -/
  fixedByPUC : Bool := false
  /-- The tariff was approved by the Public Utilities Commission of California (P01). -/
  approvedByPUC : Bool := false
  deriving DecidableEq, Repr

/-- True (1) if the proof is presumptive evidence of delivery cost under P01; false (0) otherwise.
Does NOT cover whether the presumption is rebutted or the weight of the evidence. -/
/- "Proof of transportation tariffs when fixed and approved by the Public Utilities Commission
of the State of California is presumptive evidence of delivery cost."
Plainest reading: "fixed and approved" means both are required. Listed in the open points above. -/
def tariffIsPresumptiveEvidence (c : Case) : Bool :=
  c.tariffProofOffered && c.fixedByPUC && c.approvedByPUC

#guard tariffIsPresumptiveEvidence { tariffProofOffered := true, fixedByPUC := true, approvedByPUC := true }
#guard !tariffIsPresumptiveEvidence { tariffProofOffered := true, fixedByPUC := true, approvedByPUC := false }
#guard !tariffIsPresumptiveEvidence { tariffProofOffered := true, fixedByPUC := false, approvedByPUC := true }
#guard !tariffIsPresumptiveEvidence { tariffProofOffered := true }
#guard !tariffIsPresumptiveEvidence { fixedByPUC := true, approvedByPUC := true }
#guard !tariffIsPresumptiveEvidence {}
#guard !tariffIsPresumptiveEvidence { tariffProofOffered := false, fixedByPUC := false, approvedByPUC := true }
#guard tariffIsPresumptiveEvidence { tariffProofOffered := true, approvedByPUC := true, fixedByPUC := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- offered, fixed and approved (P01): tariff fixed and approved by PUC is presumptive evidence
#guard (tariffIsPresumptiveEvidence {tariffProofOffered := true, fixedByPUC := true, approvedByPUC := true} == true)

-- offered, fixed only (P01): must be fixed and approved
#guard (tariffIsPresumptiveEvidence {tariffProofOffered := true, fixedByPUC := true, approvedByPUC := false} == false)

-- offered, approved only (P01): must be fixed and approved
#guard (tariffIsPresumptiveEvidence {tariffProofOffered := true, fixedByPUC := false, approvedByPUC := true} == false)

-- offered, neither (P01): not fixed or approved by PUC
#guard (tariffIsPresumptiveEvidence {tariffProofOffered := true, fixedByPUC := false, approvedByPUC := false} == false)

-- not offered, fixed and approved (P01): no proof offered, so nothing is evidence
#guard (tariffIsPresumptiveEvidence {tariffProofOffered := false, fixedByPUC := true, approvedByPUC := true} == false)

-- not offered, fixed only (P01): no proof and not approved
#guard (tariffIsPresumptiveEvidence {tariffProofOffered := false, fixedByPUC := true, approvedByPUC := false} == false)

-- not offered, approved only (P01): no proof and not fixed
#guard (tariffIsPresumptiveEvidence {tariffProofOffered := false, fixedByPUC := false, approvedByPUC := true} == false)

-- nothing (P01): no condition met
#guard (tariffIsPresumptiveEvidence {} == false)

-- decide form, all met (P01): all conditions met
#guard (decide (tariffIsPresumptiveEvidence {tariffProofOffered := true, fixedByPUC := true, approvedByPUC := true} = true))

-- fixed-only and approved-only both fail (P01): conjunctive 'fixed and approved'
#guard ((!tariffIsPresumptiveEvidence {tariffProofOffered := true, fixedByPUC := true}) && (!tariffIsPresumptiveEvidence {tariffProofOffered := true, approvedByPUC := true}))

-- adding approval to fixed tariff changes result (P01): approval is the missing element
#guard (tariffIsPresumptiveEvidence {tariffProofOffered := true, fixedByPUC := true} != tariffIsPresumptiveEvidence {tariffProofOffered := true, fixedByPUC := true, approvedByPUC := true})

-- adding proof to fixed and approved tariff changes result (P01): proof must be offered
#guard (tariffIsPresumptiveEvidence {fixedByPUC := true, approvedByPUC := true} != tariffIsPresumptiveEvidence {tariffProofOffered := true, fixedByPUC := true, approvedByPUC := true})

end CaliforniaLaw.BPC.S17074
