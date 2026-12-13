/-!
# Labor Code § 402

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** No employer shall demand, exact, or accept any cash bond from any employee or applicant unless:

**P02** (a) The employee or applicant is entrusted with property of an equivalent value, or

**P03** (b) The employer advances regularly to the employee goods, wares, or merchandise to be delivered or sold by the employee, and for which the employer is reimbursed by the employee at regular periodic intervals, and the employer limits the cash bond to an amount sufficient to cover the value of the goods, wares, or merchandise so advanced during the period prior to the payment therefor.
-/

/-!
## Choices made where the text is open

- "Limits the cash bond to an amount sufficient to cover the value" of the goods: I read this as bond amount at most the value advanced before payment. It could also mean the bond may not be less than that value, or must equal it.
- In (a), "property of an equivalent value" is taken from the header's single fact. Whether it is equivalent to the bond or to something else is not stated.
- Whether the three parts of (b) all have to be met is read as yes (the "and" joins them). Exception (a) or (b) alone is enough (the "or").
- Under (b), a bond smaller than the value of goods advanced: "limits the cash bond to an amount sufficient to cover the value" could mean a cap (smaller is fine) or an amount that must equal/cover the value.
-/

/-!
## Points a checker marked as unclear or missing

- Exception (b) speaks only of 'the employee'. The Case has no field saying whether the person is an applicant, so an applicant could wrongly satisfy (b).
- Exception (a) 'property of an equivalent value' is a single Bool. The bond amount is not compared with the property's value.
-/

namespace CaliforniaLaw.LAB.S402

/-- Facts about an employer and a cash bond. -/
structure Case where
  /-- The employer demanded, exacted, or accepted a cash bond from an employee or applicant (P01). -/
  bondDemandedExactedOrAccepted : Bool := false
  /-- The employee or applicant is entrusted with property of equivalent value to the bond (P02). -/
  entrustedWithEquivalentProperty : Bool := false
  /-- The employer regularly advances goods, wares, or merchandise to the employee to be delivered or sold by the employee (P03). -/
  employerAdvancesGoodsRegularly : Bool := false
  /-- The employee reimburses the employer for those goods at regular periodic intervals (P03). -/
  reimbursedAtRegularIntervals : Bool := false
  /-- The cash bond amount, in cents (P03). -/
  bondAmountCents : Nat := 0
  /-- Value in cents of goods advanced during the period before payment for them (P03). -/
  valueAdvancedBeforePaymentCents : Nat := 0
  deriving DecidableEq, Repr

-- "(a) The employee or applicant is entrusted with property of an equivalent value"
def exceptionA (c : Case) : Bool := c.entrustedWithEquivalentProperty

-- "(b) The employer advances regularly to the employee goods, wares, or merchandise to be
-- delivered or sold by the employee, and for which the employer is reimbursed by the employee at
-- regular periodic intervals, and the employer limits the cash bond to an amount sufficient to
-- cover the value of the goods ... advanced during the period prior to the payment therefor."
-- All three parts required; "sufficient to cover" read as bond <= value advanced.
def exceptionB (c : Case) : Bool :=
  c.employerAdvancesGoodsRegularly && c.reimbursedAtRegularIntervals
    && c.bondAmountCents ≤ c.valueAdvancedBeforePaymentCents

/-- Whether the employer's demanding, exacting, or accepting of the cash bond is prohibited (true) (P01 to P03). Does not cover any penalty. -/
-- "No employer shall demand, exact, or accept any cash bond from any employee or applicant
-- unless: (a) ..., or (b) ..." Either exception suffices ("or").
def prohibited (c : Case) : Bool :=
  c.bondDemandedExactedOrAccepted && !(exceptionA c || exceptionB c)

def advB : Case :=
  { bondDemandedExactedOrAccepted := true, employerAdvancesGoodsRegularly := true,
    reimbursedAtRegularIntervals := true, bondAmountCents := 5000, valueAdvancedBeforePaymentCents := 5000 }

#guard prohibited {} == false
#guard prohibited { bondDemandedExactedOrAccepted := true } == true
#guard prohibited { bondDemandedExactedOrAccepted := true, entrustedWithEquivalentProperty := true } == false
#guard prohibited advB == false
#guard prohibited { advB with bondAmountCents := 5001 } == true
#guard prohibited { advB with bondAmountCents := 4999 } == false
#guard prohibited { advB with employerAdvancesGoodsRegularly := false } == true
#guard prohibited { advB with reimbursedAtRegularIntervals := false } == true
#guard prohibited { advB with reimbursedAtRegularIntervals := false, entrustedWithEquivalentProperty := true } == false
#guard prohibited { advB with bondDemandedExactedOrAccepted := false, bondAmountCents := 9999 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no bond (P01): no bond demanded
#guard (prohibited {} == false)

-- bond with no exception (P01): no exception applies
#guard (prohibited {bondDemandedExactedOrAccepted := true, bondAmountCents := 50000} == true)

-- entrusted with equivalent property (P01 P02): exception (a)
#guard (prohibited {bondDemandedExactedOrAccepted := true, entrustedWithEquivalentProperty := true, bondAmountCents := 50000} == false)

-- goods advanced, bond equals value (P03): bond limited to value advanced
#guard (prohibited {bondDemandedExactedOrAccepted := true, employerAdvancesGoodsRegularly := true, reimbursedAtRegularIntervals := true, bondAmountCents := 50000, valueAdvancedBeforePaymentCents := 50000} == false)

-- goods advanced, bond one cent over (P03): bond exceeds value, not limited
#guard (prohibited {bondDemandedExactedOrAccepted := true, employerAdvancesGoodsRegularly := true, reimbursedAtRegularIntervals := true, bondAmountCents := 50001, valueAdvancedBeforePaymentCents := 50000} == true)

-- bond equals value $1,000 (P03): at the limit
#guard (prohibited {bondDemandedExactedOrAccepted := true, employerAdvancesGoodsRegularly := true, reimbursedAtRegularIntervals := true, bondAmountCents := 100000, valueAdvancedBeforePaymentCents := 100000} == false)

-- bond $1,000.01 over value $1,000 (P03): over the limit
#guard (prohibited {bondDemandedExactedOrAccepted := true, employerAdvancesGoodsRegularly := true, reimbursedAtRegularIntervals := true, bondAmountCents := 100001, valueAdvancedBeforePaymentCents := 100000} == true)

-- advances but not reimbursed regularly (P03): (b) requires regular periodic reimbursement
#guard (prohibited {bondDemandedExactedOrAccepted := true, employerAdvancesGoodsRegularly := true, reimbursedAtRegularIntervals := false, bondAmountCents := 50000, valueAdvancedBeforePaymentCents := 50000} == true)

-- reimbursed but no regular advances (P03): (b) requires regular advances
#guard (prohibited {bondDemandedExactedOrAccepted := true, employerAdvancesGoodsRegularly := false, reimbursedAtRegularIntervals := true, bondAmountCents := 50000, valueAdvancedBeforePaymentCents := 50000} == true)

-- entrusted overrides excess over goods (P02 P03): (a) alone suffices
#guard (prohibited {bondDemandedExactedOrAccepted := true, entrustedWithEquivalentProperty := true, employerAdvancesGoodsRegularly := true, reimbursedAtRegularIntervals := true, bondAmountCents := 50001, valueAdvancedBeforePaymentCents := 50000} == false)

-- entrusted without goods (P02): (a)
#guard (prohibited {bondDemandedExactedOrAccepted := true, entrustedWithEquivalentProperty := true} == false)

-- no bond though conditions met (P01): nothing demanded, exacted or accepted
#guard (prohibited {employerAdvancesGoodsRegularly := true, reimbursedAtRegularIntervals := true, bondAmountCents := 50001, valueAdvancedBeforePaymentCents := 50000} == false)

-- bond equals value but no advances (P01 P03): no exception without regular advances and reimbursement
#guard (prohibited {bondDemandedExactedOrAccepted := true, bondAmountCents := 50000, valueAdvancedBeforePaymentCents := 50000} == true)

end CaliforniaLaw.LAB.S402
