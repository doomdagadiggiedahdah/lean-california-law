/-!
# Commercial Code § 2612

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) An “installment contract” is one which requires or authorizes the delivery of goods in separate lots to be separately accepted, even though the contract contains a clause “each delivery is a separate contract” or its equivalent.

**P02** (2) The buyer may reject any installment which is nonconforming if the nonconformity substantially impairs the value of that installment and cannot be cured or if the nonconformity is a defect in the required documents; but if the nonconformity does not fall within subdivision (3) and the seller gives adequate assurance of its cure the buyer must accept that installment.

**P03** (3) Whenever nonconformity or default with respect to one or more installments substantially impairs the value of the whole contract there is a breach of the whole.

**P04** But the aggrieved party reinstates the contract if he accepts a nonconforming installment without seasonably notifying of cancellation or if he brings an action with respect only to past installments or demands performance as to future installments.
-/

/-!
## Choices made where the text is open

- Does the proviso in P02 ("must accept if ... adequate assurance of cure") also cover a defect in required documents, or only the value-impairment ground? I applied it to both.
- P03 speaks of "nonconformity or default", but the header has only one impairment field and no field for a default. I treated that one field as covering both. A fact for "default" may be missing from the header.
- P04 (reinstatement of the contract) is not modelled. It needs facts the header does not have: acceptance without notice of cancellation, an action on past installments only, and demand for future performance.
- Nonconformity impairs the installment and "cannot be cured", yet seller gives adequate assurance of cure and the whole is not impaired: the facts contradict each other, so it is unclear whether the must-accept rule overrides.
- Contract is not an installment contract (isInstallmentContract false): the section does not say whether buyerMayReject / wholeContractBreached should then return false or are just unaffected.
- Document defect marked true while installmentNonconforming is false: contradictory facts.
-/

/-!
## Points a checker marked as unclear or missing

- P02's 'but' proviso (must accept if not within (3) and the seller gives adequate assurance of cure) is applied to document defects too. That is a fair reading of the sentence.
- P04 (reinstatement: accepting a nonconforming installment without seasonable notice of cancellation, suing only on past installments, or demanding future performance) is not modelled. wholeContractBreached reports a breach of the whole even after the aggrieved party has reinstated the contract.
- P03 covers 'nonconformity or default'. A single field, impairsWholeContractValueSubstantially, stands for both, so a default with no nonconforming installment can be expressed only through that field.
-/

namespace CaliforniaLaw.COM.S2612

/-- Facts about one installment and the contract it belongs to. -/
structure Case where
  /-- The contract requires or authorizes delivery in separate lots to be separately accepted (an installment contract), whatever "separate contract" clauses say. Source: P01. -/
  isInstallmentContract : Bool := true
  /-- The installment is nonconforming. Source: P02. -/
  installmentNonconforming : Bool := false
  /-- The nonconformity substantially impairs the value of that installment. Source: P02. -/
  impairsInstallmentValueSubstantially : Bool := false
  /-- The nonconformity can be cured. Source: P02. -/
  nonconformityCurable : Bool := false
  /-- The nonconformity is a defect in the required documents. Source: P02. -/
  defectInRequiredDocuments : Bool := false
  /-- The seller gives adequate assurance of cure. Source: P02. -/
  sellerGivesAdequateAssuranceOfCure : Bool := false
  /-- The nonconformity or default in one or more installments substantially impairs the value of the whole contract. Source: P02, P03. -/
  impairsWholeContractValueSubstantially : Bool := false
  deriving DecidableEq, Repr

/- P01: "An 'installment contract' is one which requires or authorizes the delivery of goods in separate lots to be separately accepted"
   P02: "The buyer may reject any installment which is nonconforming if the nonconformity substantially impairs the value of that installment and cannot be cured or if the nonconformity is a defect in the required documents; but if the nonconformity does not fall within subdivision (3) and the seller gives adequate assurance of its cure the buyer must accept that installment."
   Reading chosen: the "but" proviso limits both grounds for rejection (including document defects). "Within subdivision (3)" = impairs the whole contract. -/
/-- True if the buyer may reject this installment under P02 (nonconforming and either impairing its value and not curable, or a document defect; but must accept if the nonconformity does not substantially impair the whole contract and the seller gives adequate assurance of cure). Does NOT cover breach of the whole (P03) or reinstatement (P04). -/
def buyerMayReject (c : Case) : Bool :=
  let ground := (c.impairsInstallmentValueSubstantially && !c.nonconformityCurable) || c.defectInRequiredDocuments
  let mustAccept := !c.impairsWholeContractValueSubstantially && c.sellerGivesAdequateAssuranceOfCure
  c.isInstallmentContract && c.installmentNonconforming && ground && !mustAccept

/- P03: "Whenever nonconformity or default with respect to one or more installments substantially impairs the value of the whole contract there is a breach of the whole."
   Applies within an installment contract; the header has no separate field for "default", so the one impairment field is used. -/
/-- True if there is a breach of the whole contract under P03. Does NOT cover reinstatement of the contract by the aggrieved party's later conduct (P04). -/
def wholeContractBreached (c : Case) : Bool :=
  c.isInstallmentContract && c.impairsWholeContractValueSubstantially

#guard buyerMayReject { installmentNonconforming := true, impairsInstallmentValueSubstantially := true } == true
#guard buyerMayReject { installmentNonconforming := true, impairsInstallmentValueSubstantially := true, nonconformityCurable := true } == false
#guard buyerMayReject { installmentNonconforming := true, defectInRequiredDocuments := true } == true
#guard buyerMayReject { impairsInstallmentValueSubstantially := true } == false
#guard buyerMayReject { installmentNonconforming := true, impairsInstallmentValueSubstantially := true, sellerGivesAdequateAssuranceOfCure := true } == false
#guard buyerMayReject { installmentNonconforming := true, impairsInstallmentValueSubstantially := true, sellerGivesAdequateAssuranceOfCure := true, impairsWholeContractValueSubstantially := true } == true
#guard buyerMayReject { installmentNonconforming := true, defectInRequiredDocuments := true, sellerGivesAdequateAssuranceOfCure := true } == false
#guard buyerMayReject { isInstallmentContract := false, installmentNonconforming := true, impairsInstallmentValueSubstantially := true } == false
#guard wholeContractBreached { impairsWholeContractValueSubstantially := true } == true
#guard wholeContractBreached {} == false
#guard wholeContractBreached { isInstallmentContract := false, impairsWholeContractValueSubstantially := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- impairs installment, not curable (P02): substantial impairment that cannot be cured allows rejection
#guard (buyerMayReject {installmentNonconforming := true, impairsInstallmentValueSubstantially := true, nonconformityCurable := false} == true)

-- impairs installment but curable (P02): curable non-document nonconformity is not a ground to reject
#guard (buyerMayReject {installmentNonconforming := true, impairsInstallmentValueSubstantially := true, nonconformityCurable := true} == false)

-- minor non-curable nonconformity (P02): no substantial impairment and no document defect
#guard (buyerMayReject {installmentNonconforming := true, impairsInstallmentValueSubstantially := false, nonconformityCurable := false} == false)

-- document defect only (P02): defect in required documents is a ground to reject
#guard (buyerMayReject {installmentNonconforming := true, defectInRequiredDocuments := true} == true)

-- conforming installment (P02): only nonconforming installments may be rejected
#guard (buyerMayReject {installmentNonconforming := false, impairsInstallmentValueSubstantially := true, nonconformityCurable := false} == false)

-- document defect, assurance of cure, whole not impaired (P02): outside subdivision (3) and seller assures cure: buyer must accept
#guard (buyerMayReject {installmentNonconforming := true, defectInRequiredDocuments := true, sellerGivesAdequateAssuranceOfCure := true} == false)

-- document defect, assurance, whole impaired (P02 P03): must-accept rule applies only when nonconformity is not within (3)
#guard (buyerMayReject {installmentNonconforming := true, defectInRequiredDocuments := true, sellerGivesAdequateAssuranceOfCure := true, impairsWholeContractValueSubstantially := true} == true)

-- document defect, whole impaired, no assurance (P02): document defect ground, no must-accept
#guard (buyerMayReject {installmentNonconforming := true, defectInRequiredDocuments := true, impairsWholeContractValueSubstantially := true} == true)

-- curable impairment plus document defect (P02): document defect is an independent ground
#guard (buyerMayReject {installmentNonconforming := true, impairsInstallmentValueSubstantially := true, nonconformityCurable := true, defectInRequiredDocuments := true} == true)

-- curable, doc defect, assurance, whole not impaired (P02): must accept when seller assures cure and (3) not met
#guard (buyerMayReject {installmentNonconforming := true, impairsInstallmentValueSubstantially := true, nonconformityCurable := true, defectInRequiredDocuments := true, sellerGivesAdequateAssuranceOfCure := true} == false)

-- curable, assurance, whole impaired, no doc defect (P02): no rejection ground under P02 (curable, no document defect)
#guard (buyerMayReject {installmentNonconforming := true, impairsInstallmentValueSubstantially := true, nonconformityCurable := true, sellerGivesAdequateAssuranceOfCure := true, impairsWholeContractValueSubstantially := true} == false)

-- not curable, whole impaired (P02): rejection ground met, no assurance
#guard (buyerMayReject {installmentNonconforming := true, impairsInstallmentValueSubstantially := true, nonconformityCurable := false, impairsWholeContractValueSubstantially := true} == true)

-- whole impaired: breach (P03): substantial impairment of the whole is breach of the whole
#guard (wholeContractBreached {installmentNonconforming := true, impairsWholeContractValueSubstantially := true} == true)

-- defaults: no breach (P03): whole not impaired
#guard (wholeContractBreached {} == false)

-- installment impaired only (P03): impairing one installment is not impairing the whole
#guard (wholeContractBreached {installmentNonconforming := true, impairsInstallmentValueSubstantially := true, nonconformityCurable := false} == false)

-- whole impaired despite cure assurance (P03): P03 has no cure exception
#guard (wholeContractBreached {installmentNonconforming := true, impairsInstallmentValueSubstantially := true, nonconformityCurable := true, sellerGivesAdequateAssuranceOfCure := true, impairsWholeContractValueSubstantially := true} == true)

-- whole impaired via default (P03): nonconformity or default impairing the whole
#guard (wholeContractBreached {installmentNonconforming := false, impairsWholeContractValueSubstantially := true} == true)

end CaliforniaLaw.COM.S2612
