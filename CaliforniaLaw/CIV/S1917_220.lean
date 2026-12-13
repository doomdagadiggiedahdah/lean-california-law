/-!
# Civil Code § 1917.220

Status: **passed**

## The law

Stats. 1983, Ch. 557, Sec. 2. In force from between 1983-01-01 and 1985-01-01 (exact day not in files).

**P01** Pursuant to the authority contained in Section 1 of Article XV of the California Constitution, the restrictions upon rates of interest contained in Section 1 of Article XV of the California Constitution shall not apply to any obligation of, loan made by, or forbearance of, any pension fund or retirement system which is subject to the Employee Retirement Income Security Act of 1974 (P.L. 93-406).

**P02** This section creates and authorizes pension funds or retirement systems subject to the Employee Retirement Income Security Act of 1974 (P.L. 93-406) as an exempt class of persons pursuant to Section 1 of Article XV
of the Constitution.
-/

/-!
## Choices made where the text is open

- "any obligation of ... any pension fund": I read this as any obligation owed by the fund, plus loans it makes and forbearances it grants. Does it also cover obligations owed to the fund?
- Does the exemption need all three of: pension fund, ERISA coverage, and one of the listed involvements? I required all.
-/

namespace CaliforniaLaw.CIV.S1917_220

/-- How the pension fund is involved (P01). -/
inductive Involvement where
  /-- An obligation of the fund. -/
  | obligationOf
  /-- A loan made by the fund. -/
  | loanMadeBy
  /-- A forbearance of the fund. -/
  | forbearanceOf
  /-- Any other involvement (e.g. fund is only the borrower's lender's customer). -/
  | other
  deriving DecidableEq, Repr

/-- One obligation, loan or forbearance. -/
structure Case where
  /-- The party is a pension fund or retirement system (P01, P02). -/
  isPensionFundOrRetirementSystem : Bool := false
  /-- That fund or system is subject to the Employee Retirement Income Security Act of 1974 (P01, P02). -/
  subjectToERISA : Bool := false
  /-- How the fund is involved in the transaction (P01). -/
  involvement : Involvement := Involvement.other
  deriving DecidableEq, Repr

/-- Whether the interest-rate restrictions of Article XV, Section 1 of the California Constitution do NOT apply to this transaction (P01, P02). Does NOT say what the rate limit otherwise is. -/
-- "the restrictions upon rates of interest contained in Section 1 of Article XV of the California
-- Constitution shall not apply to any obligation of, loan made by, or forbearance of, any pension
-- fund or retirement system which is subject to the Employee Retirement Income Security Act of
-- 1974" and "This section creates and authorizes pension funds or retirement systems subject to
-- [ERISA] as an exempt class of persons".
def exemptFromRateLimit (c : Case) : Bool :=
  c.isPensionFundOrRetirementSystem && c.subjectToERISA && c.involvement != Involvement.other

#guard exemptFromRateLimit ({ isPensionFundOrRetirementSystem := true, subjectToERISA := true, involvement := Involvement.obligationOf } : Case) == true
#guard exemptFromRateLimit ({ isPensionFundOrRetirementSystem := true, subjectToERISA := true, involvement := Involvement.loanMadeBy } : Case) == true
#guard exemptFromRateLimit ({ isPensionFundOrRetirementSystem := true, subjectToERISA := true, involvement := Involvement.forbearanceOf } : Case) == true
#guard exemptFromRateLimit ({ isPensionFundOrRetirementSystem := true, subjectToERISA := true, involvement := Involvement.other } : Case) == false
#guard exemptFromRateLimit ({ isPensionFundOrRetirementSystem := true, subjectToERISA := false, involvement := Involvement.loanMadeBy } : Case) == false
#guard exemptFromRateLimit ({ isPensionFundOrRetirementSystem := false, subjectToERISA := true, involvement := Involvement.loanMadeBy } : Case) == false
#guard exemptFromRateLimit ({ subjectToERISA := true, involvement := Involvement.obligationOf } : Case) == false
#guard exemptFromRateLimit ({} : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ERISA fund obligation (P01 P02): obligation of an ERISA pension fund
#guard (exemptFromRateLimit {isPensionFundOrRetirementSystem := true, subjectToERISA := true, involvement := Involvement.obligationOf} == true)

-- ERISA fund loan (P01 P02): loan made by an ERISA pension fund
#guard (exemptFromRateLimit {isPensionFundOrRetirementSystem := true, subjectToERISA := true, involvement := Involvement.loanMadeBy} == true)

-- ERISA fund forbearance (P01 P02): forbearance of an ERISA pension fund
#guard (exemptFromRateLimit {isPensionFundOrRetirementSystem := true, subjectToERISA := true, involvement := Involvement.forbearanceOf} == true)

-- ERISA fund other involvement (P01): only obligations of, loans by, or forbearances of the fund
#guard (exemptFromRateLimit {isPensionFundOrRetirementSystem := true, subjectToERISA := true, involvement := Involvement.other} == false)

-- non-ERISA fund obligation (P01): fund must be subject to ERISA
#guard (exemptFromRateLimit {isPensionFundOrRetirementSystem := true, subjectToERISA := false, involvement := Involvement.obligationOf} == false)

-- non-ERISA fund loan (P01): fund must be subject to ERISA
#guard (exemptFromRateLimit {isPensionFundOrRetirementSystem := true, subjectToERISA := false, involvement := Involvement.loanMadeBy} == false)

-- non-ERISA fund forbearance (P01): fund must be subject to ERISA
#guard (exemptFromRateLimit {isPensionFundOrRetirementSystem := true, subjectToERISA := false, involvement := Involvement.forbearanceOf} == false)

-- non-ERISA fund other (P01): neither condition
#guard (exemptFromRateLimit {isPensionFundOrRetirementSystem := true, subjectToERISA := false, involvement := Involvement.other} == false)

-- not a fund, loan (P01): must be a pension fund or retirement system
#guard (exemptFromRateLimit {isPensionFundOrRetirementSystem := false, subjectToERISA := true, involvement := Involvement.loanMadeBy} == false)

-- not a fund, obligation (P01): must be a pension fund or retirement system
#guard (exemptFromRateLimit {isPensionFundOrRetirementSystem := false, subjectToERISA := true, involvement := Involvement.obligationOf} == false)

-- not a fund, forbearance (P01): must be a pension fund or retirement system
#guard (exemptFromRateLimit {isPensionFundOrRetirementSystem := false, subjectToERISA := true, involvement := Involvement.forbearanceOf} == false)

-- neither fund nor ERISA, loan (P01): no exempt party
#guard (exemptFromRateLimit {isPensionFundOrRetirementSystem := false, subjectToERISA := false, involvement := Involvement.loanMadeBy} == false)

-- all defaults (P01): no exempt party, other involvement
#guard (exemptFromRateLimit {} == false)

end CaliforniaLaw.CIV.S1917_220
