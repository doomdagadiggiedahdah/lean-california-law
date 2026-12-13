/-!
# Labor Code § 224

Status: **passed**

## The law

Stats. 1968, Ch. 559. In force from between 1968-01-01 and 1970-01-01 (exact day not in files).

**P01** The provisions of Sections 221, 222 and 223 shall in no way make it unlawful for an employer to withhold or divert any portion of an employee’s wages when the employer is required or empowered so to do by state or federal law or when a deduction is expressly authorized in writing by the employee to cover insurance premiums, hospital or medical dues, or other deductions not amounting to a rebate or deduction from the standard wage arrived at by collective bargaining or pursuant to wage agreement or statute, or when a deduction to cover health and welfare or pension plan contributions is expressly authorized by a collective bargaining or wage agreement.

**P02** Nothing in this section or any other provision of law shall be construed as authorizing an employer to withhold or divert any portion of an employee’s wages to pay any tax, fee or charge prohibited by Section 50026 of the Government Code, whether or not the employee authorizes such withholding or diversion.
-/

/-!
## Choices made where the text is open

- The "not amounting to a rebate or deduction from the standard wage" phrase could attach only to "other deductions", or to insurance premiums and medical dues too. I applied it to every written-authorized deduction, as the header says.
- P02 says "nothing ... shall be construed as authorizing" a Gov. Code 50026 charge. I let it override all routes, including a deduction required or empowered by law. Please confirm.
- The health/welfare/pension route needs authorization by a collective bargaining or wage agreement, not a written authorization from the employee. I did not require the employee's own writing for that route.
- Whether a deduction "amounts to a rebate" (reducesStandardWage) is a legal judgment. It is taken as a given fact.
- A written-authorized deduction that amounts to a rebate or deduction from the standard wage (with no other basis): the words "or other deductions not amounting to a rebate..." may limit only "other deductions", leaving written-authorized insurance premiums or hospital/medical dues allowed; the purpose is not captured, so the result is not forced.
-/

/-!
## Points a checker marked as unclear or missing

- the 'not amounting to a rebate or deduction from the standard wage' qualifier is applied to every deduction authorized in writing, including insurance premiums and hospital/medical dues. One could argue it limits only 'other deductions'. The code's reading is the stricter of the two, and the header states it.
- P02 overrides even the route where the deduction is required or empowered by law ('Nothing in this section or any other provision of law'). The code follows that wording.
-/

namespace CaliforniaLaw.LAB.S224

/-- One deduction or withholding from an employee's wages (P01, P02). -/
structure Case where
  /-- The employer is required or empowered by state or federal law to withhold or divert it (P01). -/
  requiredOrEmpoweredByLaw : Bool := false
  /-- The employee expressly authorized this deduction in writing. The purpose may be insurance
  premiums, hospital or medical dues, or any other deduction (P01); the purpose does not matter
  here, only that the written authorization exists. -/
  authorizedInWriting : Bool := false
  /-- The deduction amounts to a rebate or deduction from the standard wage arrived at by
  collective bargaining or by wage agreement or statute (P01). A written-authorized deduction
  qualifies only if this is false. -/
  reducesStandardWage : Bool := false
  /-- The deduction is for health and welfare or pension plan contributions (P01). -/
  isHealthWelfareOrPension : Bool := false
  /-- That health/welfare/pension deduction is expressly authorized by a collective
  bargaining or wage agreement (P01). -/
  authorizedByBargainingOrWageAgreement : Bool := false
  /-- The deduction pays a tax, fee or charge prohibited by Government Code Section 50026 (P02). -/
  prohibitedByGov50026 : Bool := false
  deriving DecidableEq, Repr

/-- Whether this deduction is NOT made unlawful by Labor Code Sections 221, 222 and 223
because of this section (P01), and not barred by P02 (P02 bars it even with employee
authorization). Does NOT cover other laws. -/
/- P01: "when the employer is required or empowered so to do by state or federal law or when a deduction is expressly authorized in writing by the employee to cover insurance premiums, hospital or medical dues, or other deductions not amounting to a rebate or deduction from the standard wage ... or when a deduction to cover health and welfare or pension plan contributions is expressly authorized by a collective bargaining or wage agreement."
   P02: "Nothing in this section or any other provision of law shall be construed as authorizing an employer to withhold or divert any portion of an employee's wages to pay any tax, fee or charge prohibited by Section 50026 of the Government Code, whether or not the employee authorizes such withholding or diversion."
   Reading: the "not amounting to a rebate" qualifier is applied to every written-authorized deduction (as the header says). P02 overrides all three routes, including required-by-law. -/
def deductionAllowed (c : Case) : Bool :=
  if c.prohibitedByGov50026 then false
  else
    c.requiredOrEmpoweredByLaw
      || (c.authorizedInWriting && !c.reducesStandardWage)
      || (c.isHealthWelfareOrPension && c.authorizedByBargainingOrWageAgreement)

-- Tests
#guard deductionAllowed {} == false
#guard deductionAllowed { requiredOrEmpoweredByLaw := true } == true
#guard deductionAllowed { authorizedInWriting := true } == true
#guard deductionAllowed { authorizedInWriting := true, reducesStandardWage := true } == false
#guard deductionAllowed { reducesStandardWage := true } == false
#guard deductionAllowed { isHealthWelfareOrPension := true } == false
#guard deductionAllowed { isHealthWelfareOrPension := true, authorizedByBargainingOrWageAgreement := true } == true
#guard deductionAllowed { authorizedByBargainingOrWageAgreement := true } == false
#guard deductionAllowed { isHealthWelfareOrPension := true, authorizedByBargainingOrWageAgreement := true, reducesStandardWage := true } == true
#guard deductionAllowed { authorizedInWriting := true, prohibitedByGov50026 := true } == false
#guard deductionAllowed { requiredOrEmpoweredByLaw := true, prohibitedByGov50026 := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no basis at all (P01): none of the exceptions applies
#guard (deductionAllowed {} == false)

-- required by law (P01): employer required or empowered by state or federal law
#guard (deductionAllowed {requiredOrEmpoweredByLaw := true} == true)

-- written authorization, not cutting standard wage (P01): expressly authorized in writing, not a rebate from standard wage
#guard (deductionAllowed {authorizedInWriting := true, reducesStandardWage := false} == true)

-- required by law even though it reduces standard wage (P01): the law branch has no standard-wage condition
#guard (deductionAllowed {requiredOrEmpoweredByLaw := true, reducesStandardWage := true} == true)

-- pension under bargaining agreement (P01): health/welfare/pension authorized by collective bargaining or wage agreement
#guard (deductionAllowed {isHealthWelfareOrPension := true, authorizedByBargainingOrWageAgreement := true} == true)

-- pension without agreement authorization (P01): needs express authorization by agreement (or another branch)
#guard (deductionAllowed {isHealthWelfareOrPension := true, authorizedByBargainingOrWageAgreement := false} == false)

-- agreement authorization but not health/pension (P01): agreement branch only covers health and welfare or pension contributions
#guard (deductionAllowed {isHealthWelfareOrPension := false, authorizedByBargainingOrWageAgreement := true} == false)

-- pension under agreement that reduces standard wage (P01): the standard-wage limit is attached to the written-authorization branch, not the agreement branch
#guard (deductionAllowed {isHealthWelfareOrPension := true, authorizedByBargainingOrWageAgreement := true, reducesStandardWage := true} == true)

-- written authorization for prohibited fee (P01 P02): barred whether or not the employee authorizes
#guard (deductionAllowed {authorizedInWriting := true, prohibitedByGov50026 := true} == false)

-- law-empowered but prohibited fee (P02): no provision of law construed as authorizing it
#guard (deductionAllowed {requiredOrEmpoweredByLaw := true, prohibitedByGov50026 := true} == false)

-- agreement pension but prohibited fee (P02): P02 overrides every P01 basis
#guard (deductionAllowed {isHealthWelfareOrPension := true, authorizedByBargainingOrWageAgreement := true, prohibitedByGov50026 := true} == false)

-- all bases at once (P01): any basis suffices
#guard (deductionAllowed {requiredOrEmpoweredByLaw := true, authorizedInWriting := true, isHealthWelfareOrPension := true, authorizedByBargainingOrWageAgreement := true} == true)

-- written plus pension under agreement, reduces wage (P01): agreement branch independently allows it
#guard (deductionAllowed {authorizedInWriting := true, reducesStandardWage := true, isHealthWelfareOrPension := true, authorizedByBargainingOrWageAgreement := true} == true)

end CaliforniaLaw.LAB.S224
