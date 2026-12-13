/-!
# Civil Code § 1917.613

Status: **passed**

## The law

Stats. 1984, Ch. 1701, Sec. 1. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** A shared appreciation loan for seniors shall not be subject to any provision of this code or the Financial Code which limits the interest rate or change of interest rate of variable interest rate or renegotiable interest instruments, or which requires particular language or provisions in security instruments securing variable or renegotiable rate obligations or in evidences of those debts.

**P02** This section is declaratory of existing law.
-/

/-!
## Choices made where the text is open

- "limits the interest rate or change of interest rate of variable interest rate or renegotiable interest instruments": does "of variable ... instruments" qualify only the change of rate, or also the limit on the interest rate? The header has a plain "limits interest rate" kind and no fact for whether the instrument is variable or renegotiable, so I exempt any interest-rate limit. Header may be missing a fact (is the instrument variable or renegotiable).
- The third exemption (requiring particular language) is stated for variable or renegotiable obligations; the header has no such fact either, so I exempt every provision of that kind.
- "this code" is the Civil Code; I read it together with the Financial Code as the one flag inCivilOrFinancialCode.
- P02 (declaratory of existing law) is not modelled; it may matter for older loans.
- Provision outside the Civil Code and Financial Code (inCivilOrFinancialCode := false): P01 doesn't exempt it, but the header says the function does not cover other codes, so what it should return isn't settled.
-/

/-!
## Points a checker marked as unclear or missing

- In P01, 'of variable interest rate or renegotiable interest instruments' qualifies both 'limits the interest rate' and 'change of interest rate'. A general interest-rate cap that is not directed at variable or renegotiable instruments, such as a cap on all loans, falls outside the exemption. ProvisionKind.limitsInterestRate does not carry that restriction, and Case has no field for whether the provision concerns variable or renegotiable instruments. A general rate cap entered as .limitsInterestRate would wrongly come out exempt (false). The data model cannot separate the two cases, so I record this as a gap, not a counterexample.
-/

namespace CaliforniaLaw.CIV.S1917_613

/-- Kind of legal provision. -/
inductive ProvisionKind where
  /-- Limits the interest rate (P01). -/
  | limitsInterestRate
  /-- Limits the change of interest rate of variable or renegotiable instruments (P01). -/
  | limitsRateChange
  /-- Requires particular language or provisions in security instruments or evidences of debt for variable/renegotiable rate obligations (P01). -/
  | requiresLanguage
  /-- Any other provision. -/
  | other
  deriving DecidableEq, Repr

structure Case where
  /-- The loan is a shared appreciation loan for seniors (P01). -/
  isSharedAppreciationLoanForSeniors : Bool := false
  /-- Kind of provision whose application is in question (P01). -/
  provision : ProvisionKind := ProvisionKind.other
  /-- The provision is in the Civil Code or the Financial Code (P01). -/
  inCivilOrFinancialCode : Bool := true
  deriving DecidableEq, Repr

/-- Whether the provision applies to the loan. `false` means the loan is exempt from it under P01. Does NOT cover
provisions of other codes or whether the loan qualifies beyond the given field. -/
/- P01: "A shared appreciation loan for seniors shall not be subject to any provision of this code or
   the Financial Code which limits the interest rate or change of interest rate of variable interest
   rate or renegotiable interest instruments, or which requires particular language or provisions in
   security instruments securing variable or renegotiable rate obligations or in evidences of those
   debts."
   The loan is exempt only if it is a shared appreciation loan for seniors, the provision is in one
   of the two codes, and the provision is one of the three listed kinds. -/
def provisionApplies (c : Case) : Bool :=
  let exemptKind :=
    c.provision == ProvisionKind.limitsInterestRate ||
    c.provision == ProvisionKind.limitsRateChange ||
    c.provision == ProvisionKind.requiresLanguage
  !(c.isSharedAppreciationLoanForSeniors && c.inCivilOrFinancialCode && exemptKind)

#guard provisionApplies { isSharedAppreciationLoanForSeniors := true, provision := .limitsInterestRate } == false
#guard provisionApplies { isSharedAppreciationLoanForSeniors := true, provision := .limitsRateChange } == false
#guard provisionApplies { isSharedAppreciationLoanForSeniors := true, provision := .requiresLanguage } == false
#guard provisionApplies { isSharedAppreciationLoanForSeniors := true, provision := .other } == true
#guard provisionApplies { isSharedAppreciationLoanForSeniors := false, provision := .limitsInterestRate } == true
#guard provisionApplies { isSharedAppreciationLoanForSeniors := true, provision := .limitsInterestRate, inCivilOrFinancialCode := false } == true
#guard provisionApplies { isSharedAppreciationLoanForSeniors := false, provision := .requiresLanguage } == true
#guard provisionApplies {} == true
#guard provisionApplies { isSharedAppreciationLoanForSeniors := true, provision := .requiresLanguage, inCivilOrFinancialCode := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- SAL seniors, interest rate limit (P01): not subject to provisions limiting the interest rate
#guard (provisionApplies { isSharedAppreciationLoanForSeniors := true, provision := ProvisionKind.limitsInterestRate, inCivilOrFinancialCode := true } == false)

-- SAL seniors, rate change limit (P01): not subject to provisions limiting change of interest rate
#guard (provisionApplies { isSharedAppreciationLoanForSeniors := true, provision := ProvisionKind.limitsRateChange, inCivilOrFinancialCode := true } == false)

-- SAL seniors, required language (P01): not subject to provisions requiring particular language in security instruments or evidences of debt
#guard (provisionApplies { isSharedAppreciationLoanForSeniors := true, provision := ProvisionKind.requiresLanguage, inCivilOrFinancialCode := true } == false)

-- SAL seniors, other provision (P01): exemption covers only the listed kinds of provisions
#guard (provisionApplies { isSharedAppreciationLoanForSeniors := true, provision := ProvisionKind.other, inCivilOrFinancialCode := true } == true)

-- other loan, interest rate limit (P01): exemption only for shared appreciation loans for seniors
#guard (provisionApplies { isSharedAppreciationLoanForSeniors := false, provision := ProvisionKind.limitsInterestRate, inCivilOrFinancialCode := true } == true)

-- other loan, rate change limit (P01): exemption only for shared appreciation loans for seniors
#guard (provisionApplies { isSharedAppreciationLoanForSeniors := false, provision := ProvisionKind.limitsRateChange, inCivilOrFinancialCode := true } == true)

-- other loan, required language (P01): exemption only for shared appreciation loans for seniors
#guard (provisionApplies { isSharedAppreciationLoanForSeniors := false, provision := ProvisionKind.requiresLanguage, inCivilOrFinancialCode := true } == true)

-- other loan, other provision (P01): neither the loan nor the provision is covered
#guard (provisionApplies { isSharedAppreciationLoanForSeniors := false, provision := ProvisionKind.other, inCivilOrFinancialCode := true } == true)

-- default case (P01): default is not a senior SAL and other provision
#guard (provisionApplies {} == true)

-- SAL seniors, default provision kind (P01): default provision is other, which is not exempted
#guard (provisionApplies { isSharedAppreciationLoanForSeniors := true } == true)

-- SAL seniors, interest limit, default code field (P01): code field defaults to Civil/Financial Code; interest limit exempted
#guard (provisionApplies { isSharedAppreciationLoanForSeniors := true, provision := ProvisionKind.limitsInterestRate } == false)

-- SAL seniors, language, default code field (P01): required-language provisions exempted
#guard (provisionApplies { isSharedAppreciationLoanForSeniors := true, provision := ProvisionKind.requiresLanguage } == false)

-- declaratory clause does not change result (P01 P02): P02 only declares existing law; P01 exemption stands
#guard (decide (provisionApplies ({ isSharedAppreciationLoanForSeniors := true, provision := ProvisionKind.limitsRateChange } : Case) = false))

end CaliforniaLaw.CIV.S1917_613
