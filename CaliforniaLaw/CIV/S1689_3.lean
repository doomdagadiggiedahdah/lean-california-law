/-!
# Civil Code § 1689.3

Status: **passed**

## The law

Stats. 1991, Ch. 596, Sec. 2 (AB 1283, 1991-92 session). In force from 1992-01-01.

**P01** Any patient who contracts directly with a dental office or plan for services may rescind the contract or plan until midnight of the third business day after the day on which the patient signs the contract or plan.

**P02** If services have been provided to the patient, the dental office shall be entitled to compensation for those services.
-/

/-!
## Choices made where the text is open

- P02 does not say it is limited to patients who contract directly; I limited compensation to direct contracts (the scope of P01). Is that right?
- P02 does not say whether the compensation right depends on the patient actually rescinding; I did not require it (the case has no rescission flag).
- Compensation when services were provided but the patient did not contract directly or rescinded too late: P02 sits in a section about rescission, so unclear whether it applies.
-/

/-!
## Points a checker marked as unclear or missing

- P02 compensation is limited by the code to direct contracts. P02 sits in a section scoped to the P01 patient, so this is a fair reading.
- Business days are counted by the caller; holidays and weekends are not modelled.
-/

namespace CaliforniaLaw.CIV.S1689_3

/-- A dental patient's contract (CIV-1689.3). -/
structure Case where
  /-- The patient contracts directly with a dental office or plan for services (P01). -/
  contractsDirectly : Bool := false
  /-- Number of business days after the day of signing on which the patient rescinds; 0 = the signing day itself, 3 = the third business day after (P01). Business days are counted by the caller. -/
  rescindBusinessDaysAfterSigning : Nat := 0
  /-- Services have been provided to the patient before rescission (P02). -/
  servicesProvided : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the patient may still rescind (until midnight of the third business day after signing), else 0. Does not cover the form of notice. -/
-- "Any patient who contracts directly with a dental office or plan for services may
-- rescind the contract or plan until midnight of the third business day after the day
-- on which the patient signs the contract or plan."
-- Day 3 is still allowed (until midnight of that day); day 4 is too late.
def canRescind (c : Case) : Nat :=
  if c.contractsDirectly && c.rescindBusinessDaysAfterSigning ≤ 3 then 1 else 0

/-- 1 if the dental office is entitled to compensation for services provided after rescission (P02), else 0. Does not say the amount. -/
-- "If services have been provided to the patient, the dental office shall be entitled
-- to compensation for those services."
-- Read as applying within this section's scope (direct contract).
def officeEntitledToCompensation (c : Case) : Nat :=
  if c.contractsDirectly && c.servicesProvided then 1 else 0

#guard canRescind { contractsDirectly := true, rescindBusinessDaysAfterSigning := 0 } == 1
#guard canRescind { contractsDirectly := true, rescindBusinessDaysAfterSigning := 2 } == 1
#guard canRescind { contractsDirectly := true, rescindBusinessDaysAfterSigning := 3 } == 1
#guard canRescind { contractsDirectly := true, rescindBusinessDaysAfterSigning := 4 } == 0
#guard canRescind { contractsDirectly := false, rescindBusinessDaysAfterSigning := 1 } == 0
#guard officeEntitledToCompensation { contractsDirectly := true, servicesProvided := true } == 1
#guard officeEntitledToCompensation { contractsDirectly := true, servicesProvided := false } == 0
#guard officeEntitledToCompensation { contractsDirectly := false, servicesProvided := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- signing day (P01): before the deadline
#guard (canRescind {contractsDirectly := true, rescindBusinessDaysAfterSigning := 0} == 1)

-- first business day (P01): before the deadline
#guard (canRescind {contractsDirectly := true, rescindBusinessDaysAfterSigning := 1} == 1)

-- second business day (P01): before the deadline
#guard (canRescind {contractsDirectly := true, rescindBusinessDaysAfterSigning := 2} == 1)

-- third business day (P01): until midnight of the third business day
#guard (canRescind {contractsDirectly := true, rescindBusinessDaysAfterSigning := 3} == 1)

-- fourth business day (P01): past midnight of the third business day
#guard (canRescind {contractsDirectly := true, rescindBusinessDaysAfterSigning := 4} == 0)

-- tenth business day (P01): long past the deadline
#guard (canRescind {contractsDirectly := true, rescindBusinessDaysAfterSigning := 10} == 0)

-- not direct, day 1 (P01): right is for patients contracting directly
#guard (canRescind {contractsDirectly := false, rescindBusinessDaysAfterSigning := 1} == 0)

-- not direct, day 0 (P01): right is for patients contracting directly
#guard (canRescind {contractsDirectly := false, rescindBusinessDaysAfterSigning := 0} == 0)

-- services provided do not bar rescission (P01 P02): P01 has no services condition; P02 only gives compensation
#guard (canRescind {contractsDirectly := true, rescindBusinessDaysAfterSigning := 2, servicesProvided := true} == 1)

-- compensation for services provided (P01 P02): services provided entitle the office to compensation
#guard (officeEntitledToCompensation {contractsDirectly := true, rescindBusinessDaysAfterSigning := 1, servicesProvided := true} == 1)

-- compensation on day 3 (P01 P02): services provided
#guard (officeEntitledToCompensation {contractsDirectly := true, rescindBusinessDaysAfterSigning := 3, servicesProvided := true} == 1)

-- no services, no compensation (P02): no services provided
#guard (officeEntitledToCompensation {contractsDirectly := true, rescindBusinessDaysAfterSigning := 1, servicesProvided := false} == 0)

-- no services, day 0 (P02): no services provided
#guard (officeEntitledToCompensation {contractsDirectly := true, rescindBusinessDaysAfterSigning := 0} == 0)

end CaliforniaLaw.CIV.S1689_3
