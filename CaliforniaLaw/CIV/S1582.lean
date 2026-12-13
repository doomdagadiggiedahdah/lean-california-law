/-!
# Civil Code § 1582

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** If a proposal prescribes any conditions concerning the communication of its acceptance, the proposer is not bound unless they are conformed to; but in other cases any reasonable and usual mode may be adopted.
-/

/-!
## Choices made where the text is open

- What makes a mode "reasonable and usual" is left to a court; the model takes it as a given boolean.
- If conditions are prescribed and met, the text says only that the proposer is "not bound unless" they are met; it does not strictly say the proposer is bound when they are. The model treats conformity as sufficient for this section's purposes.
- If conditions are prescribed, the model does not let a reasonable and usual mode save a non-conforming acceptance (the "but in other cases" wording).
-/

/-!
## Points a checker marked as unclear or missing

- P01 makes following the conditions necessary, not sufficient; the code returns true when they are followed. The docstring limits the output to the mode-of-communication question, which is a fair reading.
- when no conditions exist, the code returns false for a mode that is not reasonable and usual. The section only authorises reasonable and usual modes and does not expressly say other modes fail; treating them as unauthorised is fair.
-/

namespace CaliforniaLaw.CIV.S1582

/-- Facts about a proposal and its acceptance (P01). -/
structure Case where
  /-- The proposal prescribes conditions concerning how acceptance is to be communicated. -/
  proposalPrescribesConditions : Bool := false
  /-- The acceptance was communicated in conformity with those prescribed conditions (only relevant if conditions were prescribed). -/
  acceptanceConformsToConditions : Bool := false
  /-- The mode of communicating acceptance used was a reasonable and usual mode (relevant when no conditions were prescribed). -/
  modeReasonableAndUsual : Bool := false
  deriving DecidableEq, Repr

/-- Whether the proposer is bound by the acceptance as far as its mode of communication goes (true = bound). Does NOT cover other requirements of contract formation (capacity, consent, consideration, timing). -/
-- "If a proposal prescribes any conditions concerning the communication of its acceptance, the
-- proposer is not bound unless they are conformed to; but in other cases any reasonable and
-- usual mode may be adopted."
def proposerBound (c : Case) : Bool :=
  if c.proposalPrescribesConditions then c.acceptanceConformsToConditions
  else c.modeReasonableAndUsual

#guard proposerBound { proposalPrescribesConditions := true, acceptanceConformsToConditions := true } = true
#guard proposerBound { proposalPrescribesConditions := true, acceptanceConformsToConditions := false } = false
#guard proposerBound { proposalPrescribesConditions := true, acceptanceConformsToConditions := false, modeReasonableAndUsual := true } = false
#guard proposerBound { proposalPrescribesConditions := true, acceptanceConformsToConditions := true, modeReasonableAndUsual := false } = true
#guard proposerBound { proposalPrescribesConditions := false, modeReasonableAndUsual := true } = true
#guard proposerBound { proposalPrescribesConditions := false, modeReasonableAndUsual := false } = false
#guard proposerBound { proposalPrescribesConditions := false, acceptanceConformsToConditions := true } = false
#guard proposerBound {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- conditions prescribed and conformed (P01): conditions conformed to
#guard (proposerBound {proposalPrescribesConditions := true, acceptanceConformsToConditions := true} == true)

-- conditions prescribed, not conformed, reasonable mode (P01): not bound unless conditions conformed to
#guard (proposerBound {proposalPrescribesConditions := true, acceptanceConformsToConditions := false, modeReasonableAndUsual := true} == false)

-- conditions prescribed, not conformed (P01): not bound unless conformed
#guard (proposerBound {proposalPrescribesConditions := true} == false)

-- no conditions, reasonable mode (P01): any reasonable and usual mode may be adopted
#guard (proposerBound {modeReasonableAndUsual := true} == true)

-- no conditions, unreasonable mode (P01): only reasonable and usual mode allowed
#guard (proposerBound {} == false)

-- conditions conformed, mode unusual (P01): prescribed conditions govern
#guard (proposerBound {proposalPrescribesConditions := true, acceptanceConformsToConditions := true, modeReasonableAndUsual := false} == true)

-- conditions conformed and reasonable (P01): conformed
#guard (proposerBound {proposalPrescribesConditions := true, acceptanceConformsToConditions := true, modeReasonableAndUsual := true} == true)

-- no conditions, reasonable, conform flag ignored (P01): no conditions to conform to
#guard (proposerBound {proposalPrescribesConditions := false, acceptanceConformsToConditions := false, modeReasonableAndUsual := true} == true)

-- no conditions, reasonable, conform flag true (P01): reasonable mode
#guard (proposerBound {proposalPrescribesConditions := false, acceptanceConformsToConditions := true, modeReasonableAndUsual := true} == true)

-- no conditions, unreasonable, conform flag true (P01): with no conditions, mode must be reasonable and usual
#guard (proposerBound {proposalPrescribesConditions := false, acceptanceConformsToConditions := true, modeReasonableAndUsual := false} == false)

-- conditions, nothing conforms, unreasonable (P01): not conformed
#guard (proposerBound {proposalPrescribesConditions := true, acceptanceConformsToConditions := false, modeReasonableAndUsual := false} == false)

-- decide form: reasonable mode (P01): reasonable mode allowed
#guard (decide (proposerBound {modeReasonableAndUsual := true} = true))

end CaliforniaLaw.CIV.S1582
