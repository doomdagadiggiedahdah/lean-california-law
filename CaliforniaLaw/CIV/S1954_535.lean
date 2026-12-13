/-!
# Civil Code § 1954.535

Status: **passed**

## The law

Stats. 1999, Ch. 590, Sec. 3 (SB 1098, 1999-00 session). In force from 2000-01-01.

**P01** Where an owner terminates or fails to renew a contract or recorded agreement with a governmental agency that provides for rent limitations to a qualified tenant, the tenant or tenants who were the beneficiaries of the contract or recorded agreement shall be given at least 90 days’ written notice of the effective date of the termination and shall not be obligated to pay more than the tenant’s portion of the rent, as calculated under the contract or recorded agreement to be terminated, for 90 days following receipt of the notice of termination of nonrenewal of
the contract.
-/

/-!
## Choices made where the text is open

- The text says "notice of termination of nonrenewal"; I read it as "termination or nonrenewal".
- The 90-day notice is of the effective date of termination, but the rent cap runs 90 days from receipt of the notice. I model both as 90 and do not compute how the two periods line up.
- "Qualified tenant" is not defined in this section; I treat tenantWasBeneficiary as covering it.
-/

/-!
## Points a checker marked as unclear or missing

- The facts cannot show whether the notice was written or when it was received. The 90-day rent cap runs from receipt of the notice (P01), so only its length is modelled, not when it starts and ends.
-/

namespace CaliforniaLaw.CIV.S1954_535

/-- Facts for CIV 1954.535. -/
structure Case where
  /-- True if the owner terminated or failed to renew a contract or recorded agreement with a governmental agency providing rent limitations to a qualified tenant. P01 -/
  ownerEndedRentLimitAgreement : Bool := false
  /-- True if the tenant was a beneficiary of that contract or agreement. P01 -/
  tenantWasBeneficiary : Bool := false
  deriving DecidableEq, Repr

/-- Minimum days of written notice of the effective date of termination that must be given to the tenant; 0 if the section does not apply. Does NOT cover other notice laws. -/
/- P01: "Where an owner terminates or fails to renew a contract or recorded agreement with a governmental agency that provides for rent limitations to a qualified tenant, the tenant or tenants who were the beneficiaries of the contract or recorded agreement shall be given at least 90 days' written notice of the effective date of the termination" -/
def minNoticeDays (c : Case) : Nat :=
  if c.ownerEndedRentLimitAgreement && c.tenantWasBeneficiary then 90 else 0

/-- Number of days after receipt of the notice during which the tenant is not obligated to pay more than the tenant's portion under the terminated agreement; 0 if the section does not apply. -/
/- P01: "shall not be obligated to pay more than the tenant's portion of the rent, as calculated under the contract or recorded agreement to be terminated, for 90 days following receipt of the notice" -/
def cappedRentDays (c : Case) : Nat :=
  if c.ownerEndedRentLimitAgreement && c.tenantWasBeneficiary then 90 else 0

#guard minNoticeDays { ownerEndedRentLimitAgreement := true, tenantWasBeneficiary := true } = 90
#guard minNoticeDays { ownerEndedRentLimitAgreement := true, tenantWasBeneficiary := false } = 0
#guard minNoticeDays { ownerEndedRentLimitAgreement := false, tenantWasBeneficiary := true } = 0
#guard minNoticeDays {} = 0
#guard cappedRentDays { ownerEndedRentLimitAgreement := true, tenantWasBeneficiary := true } = 90
#guard cappedRentDays { ownerEndedRentLimitAgreement := true, tenantWasBeneficiary := false } = 0
#guard cappedRentDays { ownerEndedRentLimitAgreement := false, tenantWasBeneficiary := true } = 0
#guard cappedRentDays {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- notice: owner ended agreement, beneficiary (P01): at least 90 days' written notice
#guard (minNoticeDays {ownerEndedRentLimitAgreement := true, tenantWasBeneficiary := true} == 90)

-- capped rent: owner ended agreement, beneficiary (P01): tenant's portion only for 90 days after receipt of notice
#guard (cappedRentDays {ownerEndedRentLimitAgreement := true, tenantWasBeneficiary := true} == 90)

-- notice: not a beneficiary (P01): protection is for beneficiaries of the agreement
#guard (minNoticeDays {ownerEndedRentLimitAgreement := true, tenantWasBeneficiary := false} == 0)

-- capped rent: not a beneficiary (P01): protection is for beneficiaries
#guard (cappedRentDays {ownerEndedRentLimitAgreement := true, tenantWasBeneficiary := false} == 0)

-- notice: agreement not ended (P01): section triggered only by owner termination or nonrenewal
#guard (minNoticeDays {ownerEndedRentLimitAgreement := false, tenantWasBeneficiary := true} == 0)

-- capped rent: agreement not ended (P01): no termination or nonrenewal
#guard (cappedRentDays {ownerEndedRentLimitAgreement := false, tenantWasBeneficiary := true} == 0)

-- notice: nothing (P01): section does not apply
#guard (minNoticeDays {} == 0)

-- capped rent: nothing (P01): section does not apply
#guard (cappedRentDays {} == 0)

-- notice equals capped period (P01): both are 90 days
#guard (minNoticeDays {ownerEndedRentLimitAgreement := true, tenantWasBeneficiary := true} == cappedRentDays {ownerEndedRentLimitAgreement := true, tenantWasBeneficiary := true})

-- notice (decide form) (P01): exactly 90
#guard (decide (minNoticeDays {ownerEndedRentLimitAgreement := true, tenantWasBeneficiary := true} = 90))

-- capped (decide form) (P01): exactly 90
#guard (decide (cappedRentDays {ownerEndedRentLimitAgreement := true, tenantWasBeneficiary := true} = 90))

-- capped, beneficiary of unended agreement (decide) (P01): no termination or nonrenewal
#guard (decide (cappedRentDays {tenantWasBeneficiary := true} = 0))

end CaliforniaLaw.CIV.S1954_535
