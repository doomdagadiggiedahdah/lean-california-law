/-!
# Civil Code § 3288

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** In an action for the breach of an obligation not arising from contract, and in every case of oppression, fraud, or malice, interest may be given, in the discretion of the jury.
-/

/-!
## Choices made where the text is open

- The two categories (non-contract breach; oppression, fraud or malice) are read as alternatives, joined by "and in every case". Confirm that a case in either category is enough.
-/

/-!
## Points a checker marked as unclear or missing

- The facts cannot express a contract case that involves fraud as one combined situation. The oppressionFraudOrMalice flag alone covers it correctly, so no answer changes.
-/

namespace CaliforniaLaw.CIV.S3288

/-- An action in which interest might be given (CIV 3288). -/
structure Case where
  /-- P01: the action is for breach of an obligation not arising from contract. -/
  breachOfNonContractObligation : Bool := false
  /-- P01: the case is one of oppression, fraud, or malice. -/
  oppressionFraudOrMalice : Bool := false
  deriving DecidableEq, Repr

/-- True if the jury has discretion to give interest (P01). Does not cover whether it does, or the rate or amount. -/
-- "In an action for the breach of an obligation not arising from contract, and in every case
-- of oppression, fraud, or malice, interest may be given, in the discretion of the jury."
-- Reading: the two categories are alternatives (either one suffices).
def juryMayGiveInterest (c : Case) : Bool :=
  c.breachOfNonContractObligation || c.oppressionFraudOrMalice

#guard juryMayGiveInterest {} = false
#guard juryMayGiveInterest { breachOfNonContractObligation := true } = true
#guard juryMayGiveInterest { oppressionFraudOrMalice := true } = true
#guard juryMayGiveInterest { breachOfNonContractObligation := true, oppressionFraudOrMalice := true } = true
#guard juryMayGiveInterest { breachOfNonContractObligation := false, oppressionFraudOrMalice := false } = false
#guard juryMayGiveInterest { oppressionFraudOrMalice := false, breachOfNonContractObligation := true } = true
#guard juryMayGiveInterest { oppressionFraudOrMalice := true, breachOfNonContractObligation := false } = true
#guard (juryMayGiveInterest {} == false) = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- neither condition (defaults) (P01): not a non-contract breach and no oppression, fraud or malice
#guard (juryMayGiveInterest {} == false)

-- neither condition explicit (P01): neither category applies
#guard (juryMayGiveInterest {breachOfNonContractObligation := false, oppressionFraudOrMalice := false} == false)

-- non-contract breach only (P01): action for breach of obligation not arising from contract
#guard (juryMayGiveInterest {breachOfNonContractObligation := true} == true)

-- non-contract breach only explicit (P01): first category alone suffices
#guard (juryMayGiveInterest {breachOfNonContractObligation := true, oppressionFraudOrMalice := false} == true)

-- oppression/fraud/malice only (P01): every case of oppression, fraud, or malice
#guard (juryMayGiveInterest {oppressionFraudOrMalice := true} == true)

-- oppression/fraud/malice only explicit (P01): second category alone suffices
#guard (juryMayGiveInterest {breachOfNonContractObligation := false, oppressionFraudOrMalice := true} == true)

-- both conditions (P01): both categories met
#guard (juryMayGiveInterest {breachOfNonContractObligation := true, oppressionFraudOrMalice := true} == true)

-- neither via decide (P01): no category met
#guard (decide (juryMayGiveInterest {} = false))

-- breach via decide (P01): non-contract breach
#guard (decide (juryMayGiveInterest {breachOfNonContractObligation := true} = true))

-- malice via decide (P01): oppression, fraud or malice
#guard (decide (juryMayGiveInterest {oppressionFraudOrMalice := true} = true))

-- both via decide (P01): both categories
#guard (decide (juryMayGiveInterest {breachOfNonContractObligation := true, oppressionFraudOrMalice := true} = true))

-- neither is not true (P01): contract-type action without oppression, fraud or malice is not covered
#guard (juryMayGiveInterest {breachOfNonContractObligation := false} != true)

end CaliforniaLaw.CIV.S3288
