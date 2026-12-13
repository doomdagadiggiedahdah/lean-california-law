/-!
# Code of Civil Procedure § 482.110

Status: **passed**

## The law

Stats. 1976, Ch. 437. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** (a) The plaintiff’s application for a right to attach order and a writ of attachment pursuant to this title may include an estimate of the costs and allowable attorney’s fees.

**P02** (b) In the discretion of the court, the amount to be secured by the attachment may include an estimated amount for costs and allowable attorney’s fees.
-/

/-!
## Choices made where the text is open

- May the court add an estimate for costs and fees when the plaintiff's application did not include one? I required the application to include it.
- The enactment date is only known to fall between 1976-01-01 and 1978-01-01; this does not change the rule, but a person should confirm which version applies.
- Application does not include an estimate but the court chooses to include estimated costs and fees: (b) gives the court discretion without saying the estimate must come from the application.
-/

/-!
## Points a checker marked as unclear or missing

- P02 (b) does not expressly make the court's discretion depend on the application having included an estimate under P01 (a). The code adds the estimate only when applicationIncludesEstimate && courtIncludesEstimateInAmount. Because the estimate fields are defined as amounts 'stated in the application', it is coherent to tie inclusion to an application estimate. A reading where the court estimates on its own is also possible, but the facts do not model it.
- The model cannot separate allowable from non-allowable attorney's fees. estimatedAttorneyFeesCents is assumed to hold only allowable fees.
-/

namespace CaliforniaLaw.CCP.S482_110

/-- Facts about a plaintiff's attachment application. -/
structure Case where
  /-- P02 (b): the amount to be secured by the attachment before adding costs and fees, in cents (determined under other sections). -/
  baseAmountCents : Nat := 0
  /-- P01 (a): the application includes an estimate of costs and allowable attorney's fees. -/
  applicationIncludesEstimate : Bool := false
  /-- P01-P02: estimated costs, in cents, stated in the application. -/
  estimatedCostsCents : Nat := 0
  /-- P01-P02: estimated allowable attorney's fees, in cents, stated in the application. -/
  estimatedAttorneyFeesCents : Nat := 0
  /-- P02 (b): the court, in its discretion, decides to include the estimate in the amount to be secured. -/
  courtIncludesEstimateInAmount : Bool := false
  deriving DecidableEq, Repr

/-- The amount to be secured by the attachment, in cents (P02): base amount, plus estimated costs and fees only if the application included an estimate and the court chose to include it. Does NOT cover how the base amount is determined or any actual award of costs. -/
-- (a) "The plaintiff's application ... may include an estimate of the costs and allowable attorney's fees."
-- (b) "In the discretion of the court, the amount to be secured by the attachment may include an estimated amount for costs and allowable attorney's fees."
-- Plainest reading: the court can only add an estimate that the application supplied.
def amountToSecureCents (c : Case) : Nat :=
  if c.applicationIncludesEstimate && c.courtIncludesEstimateInAmount then
    c.baseAmountCents + c.estimatedCostsCents + c.estimatedAttorneyFeesCents
  else
    c.baseAmountCents

#guard amountToSecureCents {} = 0
#guard amountToSecureCents { baseAmountCents := 100000 } = 100000
#guard amountToSecureCents { baseAmountCents := 100000, applicationIncludesEstimate := true, estimatedCostsCents := 2000, estimatedAttorneyFeesCents := 3000, courtIncludesEstimateInAmount := true } = 105000
#guard amountToSecureCents { baseAmountCents := 100000, applicationIncludesEstimate := true, estimatedCostsCents := 2000, estimatedAttorneyFeesCents := 3000, courtIncludesEstimateInAmount := false } = 100000
#guard amountToSecureCents { baseAmountCents := 100000, applicationIncludesEstimate := false, estimatedCostsCents := 2000, estimatedAttorneyFeesCents := 3000, courtIncludesEstimateInAmount := true } = 100000
#guard amountToSecureCents { baseAmountCents := 100000, applicationIncludesEstimate := true, courtIncludesEstimateInAmount := true } = 100000
#guard amountToSecureCents { baseAmountCents := 0, applicationIncludesEstimate := true, estimatedCostsCents := 1, courtIncludesEstimateInAmount := true } = 1
#guard amountToSecureCents { baseAmountCents := 5, applicationIncludesEstimate := true, estimatedAttorneyFeesCents := 1, courtIncludesEstimateInAmount := true } = 6

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- estimate included and court includes (P01 P02): 100000 + 5000 + 20000
#guard (amountToSecureCents {baseAmountCents := 100000, applicationIncludesEstimate := true, estimatedCostsCents := 5000, estimatedAttorneyFeesCents := 20000, courtIncludesEstimateInAmount := true} == 125000)

-- court declines (P02): court's discretion not exercised
#guard (amountToSecureCents {baseAmountCents := 100000, applicationIncludesEstimate := true, estimatedCostsCents := 5000, estimatedAttorneyFeesCents := 20000, courtIncludesEstimateInAmount := false} == 100000)

-- odd amounts (P02): 123456 + 1000 + 2345
#guard (amountToSecureCents {baseAmountCents := 123456, applicationIncludesEstimate := true, estimatedCostsCents := 1000, estimatedAttorneyFeesCents := 2345, courtIncludesEstimateInAmount := true} == 126801)

-- costs only (P02): 50000 + 750
#guard (amountToSecureCents {baseAmountCents := 50000, applicationIncludesEstimate := true, estimatedCostsCents := 750, courtIncludesEstimateInAmount := true} == 50750)

-- fees only (P02): 50000 + 9900
#guard (amountToSecureCents {baseAmountCents := 50000, applicationIncludesEstimate := true, estimatedAttorneyFeesCents := 9900, courtIncludesEstimateInAmount := true} == 59900)

-- zero base (P02): 0 + 5000
#guard (amountToSecureCents {baseAmountCents := 0, applicationIncludesEstimate := true, estimatedCostsCents := 5000, courtIncludesEstimateInAmount := true} == 5000)

-- all zeros (P02): nothing
#guard (amountToSecureCents {} == 0)

-- base only, no estimate (P02): base unchanged
#guard (amountToSecureCents {baseAmountCents := 77777} == 77777)

-- estimate in application, court declines, large (P02): court did not include
#guard (amountToSecureCents {baseAmountCents := 1000000, applicationIncludesEstimate := true, estimatedCostsCents := 300000, estimatedAttorneyFeesCents := 400000} == 1000000)

-- large included (P02): 1000000 + 300000 + 400000
#guard (amountToSecureCents {baseAmountCents := 1000000, applicationIncludesEstimate := true, estimatedCostsCents := 300000, estimatedAttorneyFeesCents := 400000, courtIncludesEstimateInAmount := true} == 1700000)

-- included estimate zero (P02): estimates are zero
#guard (amountToSecureCents {baseAmountCents := 40000, applicationIncludesEstimate := true, courtIncludesEstimateInAmount := true} == 40000)

-- one cent each (P02): 1 + 1 + 1
#guard (amountToSecureCents {baseAmountCents := 1, applicationIncludesEstimate := true, estimatedCostsCents := 1, estimatedAttorneyFeesCents := 1, courtIncludesEstimateInAmount := true} == 3)

end CaliforniaLaw.CCP.S482_110
