/-!
# Civil Code § 1940.8

Status: **passed**

## The law

Stats. 2000, Ch. 234, Sec. 2 (SB 2143, 1999-00 session). In force from 2001-01-01.

**P01** A landlord of a residential dwelling unit shall provide each new tenant that occupies the unit with a copy of the notice provided by a registered structural pest control company pursuant to Section 8538 of the Business and Professions Code, if a contract for periodic pest control service has been executed.
-/

/-!
## Choices made where the text is open

- If a periodic contract exists but no Section 8538 notice was ever provided, the text is silent; I treat the duty as not arising.
- "If a contract ... has been executed" does not say by whom or when (before the tenant moved in?); I take it as a plain fact.
- Residential unit, new tenant, periodic contract executed, but no Section 8538 notice was provided by the pest control company: the text only says the landlord must give a copy "of the notice provided"; it doesn't say whether the duty exists when no such notice has been given.
-/

/-!
## Points a checker marked as unclear or missing

- the code requires that a §8538 notice was actually provided by a registered company. The text gives the duty when there is a periodic contract and a new tenant, and the thing to hand over is 'the notice provided'. Without a notice there is nothing to copy, so making the duty depend on the notice existing is a fair reading.
- newTenant merges 'new' and 'occupies the unit'. That is acceptable as long as the flag is read as both together.
-/

namespace CaliforniaLaw.CIV.S1940_8

/-- Facts of a residential tenancy (CIV 1940.8). -/
structure Case where
  /-- The unit is a residential dwelling unit (P01). -/
  residentialUnit : Bool := false
  /-- The tenant is a new tenant occupying the unit (P01). -/
  newTenant : Bool := false
  /-- A contract for periodic pest control service has been executed (P01). -/
  periodicPestContractExecuted : Bool := false
  /-- A registered structural pest control company provided a notice under B&P Code Section 8538 (P01). -/
  section8538NoticeProvided : Bool := false
  deriving DecidableEq, Repr

/-- Whether the landlord must give the new tenant a copy of the Section 8538 notice (true = must). Does not cover remedies for failure. -/
-- "A landlord of a residential dwelling unit shall provide each new tenant that occupies the unit with
-- a copy of the notice provided by a registered structural pest control company pursuant to Section
-- 8538 of the Business and Professions Code, if a contract for periodic pest control service has been
-- executed."
-- Reading: all four facts are required; a copy cannot be given if no notice was provided.
def mustProvideCopy (c : Case) : Bool :=
  c.residentialUnit && c.newTenant && c.periodicPestContractExecuted && c.section8538NoticeProvided

#guard mustProvideCopy { residentialUnit := true, newTenant := true, periodicPestContractExecuted := true, section8538NoticeProvided := true } = true
#guard mustProvideCopy { residentialUnit := false, newTenant := true, periodicPestContractExecuted := true, section8538NoticeProvided := true } = false
#guard mustProvideCopy { residentialUnit := true, newTenant := false, periodicPestContractExecuted := true, section8538NoticeProvided := true } = false
#guard mustProvideCopy { residentialUnit := true, newTenant := true, periodicPestContractExecuted := false, section8538NoticeProvided := true } = false
#guard mustProvideCopy { residentialUnit := true, newTenant := true, periodicPestContractExecuted := true, section8538NoticeProvided := false } = false
#guard mustProvideCopy {} = false
#guard mustProvideCopy { residentialUnit := true, newTenant := true } = false
#guard mustProvideCopy { periodicPestContractExecuted := true, section8538NoticeProvided := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): residential unit, new tenant, contract executed, notice exists
#guard (mustProvideCopy {residentialUnit := true, newTenant := true, periodicPestContractExecuted := true, section8538NoticeProvided := true} == true)

-- not residential (P01): applies to residential dwelling units
#guard (mustProvideCopy {residentialUnit := false, newTenant := true, periodicPestContractExecuted := true, section8538NoticeProvided := true} == false)

-- not new tenant (P01): duty runs to each new tenant
#guard (mustProvideCopy {residentialUnit := true, newTenant := false, periodicPestContractExecuted := true, section8538NoticeProvided := true} == false)

-- no periodic contract (P01): only if a contract for periodic pest control service has been executed
#guard (mustProvideCopy {residentialUnit := true, newTenant := true, periodicPestContractExecuted := false, section8538NoticeProvided := true} == false)

-- default (P01): no conditions met
#guard (mustProvideCopy {} == false)

-- no contract, not new tenant (P01): two conditions missing
#guard (mustProvideCopy {residentialUnit := true, newTenant := false, periodicPestContractExecuted := false, section8538NoticeProvided := true} == false)

-- commercial unit, no contract (P01): two conditions missing
#guard (mustProvideCopy {residentialUnit := false, newTenant := true, periodicPestContractExecuted := false, section8538NoticeProvided := true} == false)

-- no contract and no notice (P01): no periodic contract executed
#guard (mustProvideCopy {residentialUnit := true, newTenant := true, periodicPestContractExecuted := false, section8538NoticeProvided := false} == false)

-- not residential, not new, contract and notice (P01): neither residential nor new tenant
#guard (mustProvideCopy {residentialUnit := false, newTenant := false, periodicPestContractExecuted := true, section8538NoticeProvided := true} == false)

-- not residential, no notice (P01): not a residential dwelling unit
#guard (mustProvideCopy {residentialUnit := false, newTenant := true, periodicPestContractExecuted := true, section8538NoticeProvided := false} == false)

-- not new tenant, no notice (P01): not a new tenant
#guard (mustProvideCopy {residentialUnit := true, newTenant := false, periodicPestContractExecuted := true, section8538NoticeProvided := false} == false)

-- only residential (P01): other conditions missing
#guard (mustProvideCopy {residentialUnit := true} == false)

end CaliforniaLaw.CIV.S1940_8
