/-!
# Civil Code § 1917.210

Status: **passed**

## The law

Stats. 1983, Ch. 557, Sec. 2. In force from between 1983-01-01 and 1985-01-01 (exact day not in files).

**P01** Each pension fund or retirement system which is subject to the Employee Retirement Income Security Act of 1974 (P.L. 93-406), shall not be required to obtain any license or certificate in order to provide funds for any type of loan transaction permitted by law.
-/

/-!
## Choices made where the text is open

- Does the ERISA clause limit which funds are exempt (restrictive) or merely describe pension funds in general (the comma suggests the latter)? I used the restrictive reading: only ERISA-subject funds are exempt.
- "Loan transaction permitted by law" is taken from the header flag; what makes a loan permitted is not in this section.
-/

/-!
## Points a checker marked as unclear or missing

- the model assumes the lender is a pension fund or retirement system; there is no field for that condition.
-/

namespace CaliforniaLaw.CIV.S1917_210

/-- Facts about a lender that is a pension fund or retirement system. -/
structure Case where
  /-- The pension fund or retirement system is subject to ERISA (P.L. 93-406) (P01). -/
  subjectToErisa : Bool := false
  /-- The funds are provided for a loan transaction permitted by law (P01). -/
  loanPermittedByLaw : Bool := true
  deriving DecidableEq, Repr

/-- True if, under this section, the fund is NOT required to obtain any license or certificate to provide funds for the loan. False means this section gives no exemption (not that a license is required). -/
-- "Each pension fund or retirement system which is subject to the Employee Retirement Income Security Act of 1974 (P.L. 93-406), shall not be required to obtain any license or certificate in order to provide funds for any type of loan transaction permitted by law."
-- The ERISA clause is read as restricting which funds are covered.
def exemptFromLicense (c : Case) : Bool :=
  c.subjectToErisa && c.loanPermittedByLaw

#guard exemptFromLicense { subjectToErisa := true } == true
#guard exemptFromLicense { subjectToErisa := true, loanPermittedByLaw := true } == true
#guard exemptFromLicense { subjectToErisa := true, loanPermittedByLaw := false } == false
#guard exemptFromLicense { subjectToErisa := false } == false
#guard exemptFromLicense {} == false
#guard exemptFromLicense { subjectToErisa := false, loanPermittedByLaw := false } == false
#guard exemptFromLicense { loanPermittedByLaw := false, subjectToErisa := true } == false
#guard exemptFromLicense { loanPermittedByLaw := true, subjectToErisa := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not ERISA (P01): must be subject to ERISA
#guard (exemptFromLicense {} == false)

-- ERISA, lawful loan (P01): no license required
#guard (exemptFromLicense {subjectToErisa := true} == true)

-- ERISA, loan not permitted (P01): only loans permitted by law
#guard (exemptFromLicense {subjectToErisa := true, loanPermittedByLaw := false} == false)

-- not ERISA explicit lawful loan (P01): must be subject to ERISA
#guard (exemptFromLicense {subjectToErisa := false, loanPermittedByLaw := true} == false)

-- neither (P01): neither condition
#guard (exemptFromLicense {subjectToErisa := false, loanPermittedByLaw := false} == false)

-- both explicit (P01): both conditions
#guard (exemptFromLicense {subjectToErisa := true, loanPermittedByLaw := true} == true)

-- ERISA changes the result (P01): ERISA is the deciding fact
#guard (exemptFromLicense {subjectToErisa := true} != exemptFromLicense {})

-- unlawful loan only (P01): not ERISA and not lawful
#guard (exemptFromLicense {loanPermittedByLaw := false} == false)

-- decide both true (P01): both conditions
#guard (decide (exemptFromLicense {subjectToErisa := true, loanPermittedByLaw := true} = true))

-- lawfulness changes the result (P01): loan must be permitted by law
#guard (exemptFromLicense {subjectToErisa := true} && !exemptFromLicense {subjectToErisa := true, loanPermittedByLaw := false})

-- not neither (P01): neither condition
#guard (!exemptFromLicense {subjectToErisa := false, loanPermittedByLaw := false})

-- decide not ERISA (P01): must be subject to ERISA
#guard (decide (exemptFromLicense {subjectToErisa := false} = false))

end CaliforniaLaw.CIV.S1917_210
