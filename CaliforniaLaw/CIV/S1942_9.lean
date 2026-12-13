/-!
# Civil Code § 1942.9

Status: **passed**

## The law

Stats. 2021, Ch. 5, Sec. 6 (AB 81, 2021-22 session). In force from 2021-02-23.

**P01** (a) Notwithstanding any other law, a landlord shall not, with respect to a tenant who has COVID-19 rental debt, as that term is defined in Section 1179.02 of the Code of Civil Procedure, and who has submitted a declaration of COVID-19-related financial distress, as defined in Section 1179.02 of the Code of Civil Procedure, do either of the following:

**P02** (1) Charge a tenant, or attempt to collect from a tenant, fees assessed for the late payment of that COVID-19 rental debt.

**P03** (2) Increase fees charged to the tenant or charge the tenant fees for services previously provided by the landlord without charge.

**P04** (b) Notwithstanding any other law, a landlord who temporarily reduces or makes unavailable a service or amenity as the result of compliance with federal, state, or local public health orders or guidelines shall not be considered to have violated the rental or lease agreement, nor to have provided different terms or conditions of
tenancy or reduced services for purposes of any law, ordinance, rule, regulation, or initiative measure adopted by a local governmental entity that establishes a maximum amount that a landlord may charge a tenant for rent.
-/

/-!
## Choices made where the text is open

- Subdivision (a)(1) covers only late fees on COVID-19 rental debt; a late fee on other rent is read as "other" and not prohibited by this section.
- Whether "increase fees" in (a)(2) reaches every fee increase or only fees tied to the debt is unclear; read as any fee increase.
- Subdivision (b) is read as protecting only a reduction that is both temporary and caused by compliance with health orders or guidelines.
- Whether `serviceReductionProtected` should be true when no service was reduced but `reductionDueToHealthOrders` is true: (b) only addresses a landlord who reduces a service, so there is nothing to protect.
- Whether an increased fee or a fee for a previously free service is barred when it has nothing to do with the COVID-19 rental debt. (a)(2) reads as general, but this is not tested beyond the flag combinations above.
-/

/-!
## Points a checker marked as unclear or missing

- P03 (increase fees / fees for previously free services) is read as applying only to a tenant who has COVID-19 rental debt AND has submitted a declaration, like P02. That follows the structure of P01, so it is a fair reading.
- the attemptedCollection field has no effect on the result. Because charging and attempting to collect are both prohibited, this changes no answer.
-/

namespace CaliforniaLaw.CIV.S1942_9

/-- Kind of fee a landlord charges (P02, P03). -/
inductive FeeKind where
  /-- P02: a fee for late payment of the tenant's COVID-19 rental debt. -/
  | lateFeeOnCovidDebt
  /-- P03: an increase in fees charged to the tenant. -/
  | increasedFee
  /-- P03: a fee for a service the landlord previously provided without charge. -/
  | feeForPreviouslyFreeService
  /-- Any other fee. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a landlord, a tenant and a fee or service change. -/
structure Case where
  /-- P01: the tenant has COVID-19 rental debt as defined in CCP 1179.02. -/
  hasCovidRentalDebt : Bool := false
  /-- P01: the tenant submitted a declaration of COVID-19-related financial distress as defined in CCP 1179.02. -/
  submittedDistressDeclaration : Bool := false
  /-- P02, P03: the fee involved. -/
  fee : FeeKind := FeeKind.other
  /-- P02: the landlord attempts to collect, not only charge, the fee (counts as the same prohibition). -/
  attemptedCollection : Bool := false
  /-- P04: the landlord temporarily reduced or made unavailable a service or amenity. -/
  serviceTemporarilyReduced : Bool := false
  /-- P04: the reduction was a result of compliance with federal, state, or local public health orders or guidelines. -/
  reductionDueToHealthOrders : Bool := false
  deriving DecidableEq, Repr

/-- True when the landlord is prohibited from the fee under (a). Does not cover remedies. -/
-- "(a) Notwithstanding any other law, a landlord shall not, with respect to a tenant who has COVID-19 rental debt
-- ... and who has submitted a declaration of COVID-19-related financial distress ..., do either of the following:
-- (1) Charge a tenant, or attempt to collect from a tenant, fees assessed for the late payment of that COVID-19
-- rental debt. (2) Increase fees charged to the tenant or charge the tenant fees for services previously provided
-- by the landlord without charge."
-- Both tenant conditions ("and") are required. Charging or attempting to collect are both prohibited.
def feeProhibited (c : Case) : Bool :=
  c.hasCovidRentalDebt && c.submittedDistressDeclaration &&
  (match c.fee with
   | FeeKind.lateFeeOnCovidDebt => true
   | FeeKind.increasedFee => true
   | FeeKind.feeForPreviouslyFreeService => true
   | FeeKind.other => false)

/-- True when under (b) the service reduction is protected: not a lease violation, and not a change of terms or reduced service for local rent-cap laws. -/
-- "(b) ... a landlord who temporarily reduces or makes unavailable a service or amenity as the result of
-- compliance with federal, state, or local public health orders or guidelines shall not be considered to have
-- violated the rental or lease agreement, nor to have provided different terms ... or reduced services ..."
def serviceReductionProtected (c : Case) : Bool :=
  c.serviceTemporarilyReduced && c.reductionDueToHealthOrders

#guard feeProhibited { hasCovidRentalDebt := true, submittedDistressDeclaration := true, fee := FeeKind.lateFeeOnCovidDebt } == true
#guard feeProhibited { hasCovidRentalDebt := true, submittedDistressDeclaration := true, fee := FeeKind.lateFeeOnCovidDebt, attemptedCollection := true } == true
#guard feeProhibited { hasCovidRentalDebt := true, submittedDistressDeclaration := true, fee := FeeKind.increasedFee } == true
#guard feeProhibited { hasCovidRentalDebt := true, submittedDistressDeclaration := true, fee := FeeKind.feeForPreviouslyFreeService } == true
#guard feeProhibited { hasCovidRentalDebt := true, submittedDistressDeclaration := true } == false
#guard feeProhibited { hasCovidRentalDebt := true, fee := FeeKind.increasedFee } == false
#guard feeProhibited { submittedDistressDeclaration := true, fee := FeeKind.increasedFee } == false
#guard feeProhibited { fee := FeeKind.lateFeeOnCovidDebt } == false
#guard serviceReductionProtected { serviceTemporarilyReduced := true, reductionDueToHealthOrders := true } == true
#guard serviceReductionProtected { serviceTemporarilyReduced := true } == false
#guard serviceReductionProtected { reductionDueToHealthOrders := true } == false
#guard serviceReductionProtected {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- late fee, debt and declaration (P01 P02): charging a late fee on COVID debt is barred
#guard (feeProhibited { hasCovidRentalDebt := true, submittedDistressDeclaration := true, fee := FeeKind.lateFeeOnCovidDebt } == true)

-- attempt to collect late fee (P01 P02): attempting to collect is also barred
#guard (feeProhibited { hasCovidRentalDebt := true, submittedDistressDeclaration := true, fee := FeeKind.lateFeeOnCovidDebt, attemptedCollection := true } == true)

-- increased fee (P01 P03): increasing fees is barred
#guard (feeProhibited { hasCovidRentalDebt := true, submittedDistressDeclaration := true, fee := FeeKind.increasedFee } == true)

-- fee for previously free service (P01 P03): charging for formerly free services is barred
#guard (feeProhibited { hasCovidRentalDebt := true, submittedDistressDeclaration := true, fee := FeeKind.feeForPreviouslyFreeService } == true)

-- other fee (P01): only listed fees are barred
#guard (feeProhibited { hasCovidRentalDebt := true, submittedDistressDeclaration := true, fee := FeeKind.other } == false)

-- late fee, no declaration (P01 P02): tenant must have submitted declaration
#guard (feeProhibited { hasCovidRentalDebt := true, submittedDistressDeclaration := false, fee := FeeKind.lateFeeOnCovidDebt } == false)

-- increased fee, no debt (P01 P03): tenant must have COVID-19 rental debt
#guard (feeProhibited { hasCovidRentalDebt := false, submittedDistressDeclaration := true, fee := FeeKind.increasedFee } == false)

-- collection attempt, no declaration (P01 P02): both conditions required
#guard (feeProhibited { hasCovidRentalDebt := true, fee := FeeKind.lateFeeOnCovidDebt, attemptedCollection := true } == false)

-- nothing (P01): no debt, no declaration, other fee
#guard (feeProhibited {} == false)

-- free service fee, neither condition (P01 P03): neither debt nor declaration
#guard (feeProhibited { fee := FeeKind.feeForPreviouslyFreeService } == false)

-- reduction due to health orders (P04): protected under (b)
#guard (serviceReductionProtected { serviceTemporarilyReduced := true, reductionDueToHealthOrders := true } == true)

-- reduction not due to health orders (P04): must result from compliance with health orders
#guard (serviceReductionProtected { serviceTemporarilyReduced := true, reductionDueToHealthOrders := false } == false)

-- reduction protected regardless of debt (P04): (b) does not depend on tenant debt
#guard (serviceReductionProtected { hasCovidRentalDebt := true, submittedDistressDeclaration := true, fee := FeeKind.lateFeeOnCovidDebt, serviceTemporarilyReduced := true, reductionDueToHealthOrders := true } == true)

-- late fee barred alongside protected reduction (P01 P02 P04): (b) does not lift (a)
#guard (feeProhibited { hasCovidRentalDebt := true, submittedDistressDeclaration := true, fee := FeeKind.lateFeeOnCovidDebt, serviceTemporarilyReduced := true, reductionDueToHealthOrders := true } == true)

end CaliforniaLaw.CIV.S1942_9
