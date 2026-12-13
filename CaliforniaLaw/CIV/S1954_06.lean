/-!
# Civil Code § 1954.06

Status: **passed**

## The law

Stats. 2024, Ch. 519, Sec. 1 (SB 924, 2023-24 session). In force from 2025-01-01.

**P01** (a) As specified in subdivision (b), and except as provided in subdivision (j), beginning July 1, 2021, any landlord of an assisted housing development shall offer the tenant or tenants obligated on the lease of each unit in that housing development the option of having the tenant’s rental payment information reported to at least one nationwide consumer reporting agency that meets the definition in Section 603(p) of the federal Fair Credit Reporting Act (15 U.S.C.

**P02** Section 1681a(p)) or any other consumer reporting agency that meets the definition in Section 603(f) of the federal Fair Credit Reporting Act (15 U.S.C.

**P03** Section 1681a(f)) so long as the consumer reporting agency resells or otherwise furnishes rental payment information to a nationwide consumer reporting agency that meets the definition in Section 603(p) of the federal
Fair Credit Reporting Act (15 U.S.C.

**P04** Section 1681a(p)). A tenant’s election to have rent reported under this subdivision shall be in writing, as described in subdivision (c).

**P05** (b) For leases entered into on and after July 1, 2021, the offer of rent reporting shall be made at the time of the lease agreement and at least once annually thereafter.

**P06** For leases outstanding as of July 1, 2021, the offer of rent reporting shall be made no later than October 1, 2021, and at least once annually thereafter.

**P07** (c) Upon the agreement of the tenant, the landlord may provide the offer of rent reporting to the tenant by first-class United States mail or email.

**P08** The offer of rent reporting shall include a written election of rent reporting that contains all of the following:

**P09** (1) A statement that reporting of the tenant’s rental payment
information is optional.

**P10** (2) Identification of each consumer reporting agency to which rental payment information will be reported.

**P11** (3) If applicable, a statement that all of the tenant’s rental payments will be reported, regardless of whether the payments are timely, late, or missed.

**P12** (4) The amount of any fee charged pursuant to subdivision (f).

**P13** (5) Instructions on how to submit the written election of rent reporting to the landlord by first-class United States mail or email.

**P14** (6) A statement that the tenant may opt into rent reporting at any time following the initial offer by the landlord.

**P15** (7) A statement that the tenant
may elect to stop rent reporting at any time, but that they will not be able to resume rent reporting for at least six months after their election to opt out.

**P16** (8) Instructions on how to opt out of reporting rental payment information.

**P17** (9) A signature block that the tenant shall date and sign in order to accept the offer of rent reporting.

**P18** (d) If the offer of rent reporting is made by first-class United States mail, the landlord shall provide the tenant with a self-addressed, stamped envelope to return the written election of rent reporting.

**P19** (e) The written election to begin rent reporting shall not be accepted from the tenant at the time of the offer.

**P20** A tenant may submit their completed written election of rent reporting at any time after they receive
the offer of rent reporting from the landlord.

**P21** A tenant may request and shall obtain additional copies of the written election of rent reporting form from the landlord at any time.

**P22** (f) If a tenant elects to have that tenant’s rental payments reported to a consumer reporting agency under subdivision (a), the landlord may require that tenant to pay a fee not to exceed the lesser of the actual cost to the landlord to provide the service or ten dollars ($10) per month.

**P23** The payment or nonpayment of this fee by the tenant shall not be reported to a consumer reporting agency.

**P24** (g) If a tenant fails to pay any fee required by the landlord pursuant to subdivision (f), all of the following shall apply:

**P25** (1) The failure to pay the fee shall not be cause for termination of the tenancy, whether pursuant to Section 1161 of the Code
of Civil Procedure or otherwise.

**P26** (2) The landlord shall not deduct the unpaid fee from the tenant’s security deposit.

**P27** (3) If the fee remains unpaid for 30 days or more, the landlord may stop reporting the tenant’s rental payments and the tenant shall be unable to elect rent reporting again for a period of six months from the date on which the fee first became due.

**P28** (h) A tenant who elects to have rent reported as described in subdivision (a) may subsequently file a written request with their landlord to stop that reporting with which the landlord shall comply.

**P29** A tenant who elects to stop reporting shall not be allowed to elect rent reporting again for a period of at least six months from the date of the tenant’s written request to stop reporting.

**P30** (i) A
tenant who elects to have rent reported does not forfeit any rights under Sections 1941 to 1942, inclusive.

**P31** If a tenant makes deductions from rent or otherwise withholds rent as authorized by those sections, the deductions or withholding of rent shall not constitute a late rental payment.

**P32** A tenant invoking the right to repair and deduct or withhold rent under those sections shall notify their landlord of the deduction or withholding prior to the date rent is due.

**P33** This subdivision shall not be construed to relieve a housing provider of the obligation to maintain habitable premises.

**P34** (j) This section shall not apply to any landlord of an assisted housing development that contains 15 or fewer dwelling units, unless both of the following apply:

**P35** (1) The landlord owns more than one assisted housing development, regardless of the number of units in each assisted housing development.

**P36** (2) The landlord is one of the following:

**P37** (A) A real estate investment trust, as defined in Section 856 of Title 26 of the United States Code.

**P38** (B) A corporation.
(C) A limited liability company in which at least one member is a corporation.

**P39** (k) For purposes of this section, the following definitions shall apply:

**P40** (1) “Assisted housing development” has the same meaning as defined in Section 65863.10 of the Government Code.

**P41** (2) “Landlord” means an owner of residential real property containing five or more dwelling units.
-/

/-!
## Choices made where the text is open

- The "15 or fewer dwelling units" test uses developmentUnits; the five-unit "landlord" test uses propertyUnits. Confirm that the 15-unit test looks at the development, not at all the landlord's property.
- maxMonthlyFeeCents returns the lesser of actual cost and $10 whether or not the tenant has elected or a fee is charged. Should it be 0 when no tenant has elected?
- landlordMayStopReporting needs feeCharged and 30 or more unpaid days. It does not also check tenantElected or sectionApplies. Confirm.
- The July 1, 2021 start date (P01) and the offer timing in P05 and P06 are not modelled, because the header has no date or offer facts.
- The header has no fact for whether the landlord offered rent reporting, so the offer duties in P05 to P21 are not modelled.
- Maximum fee or stop-reporting when the tenant has not elected or no fee is charged.
- Owner with fewer than 5 property units but a development reported with more units (inconsistent inputs).
- Whether fee and stop-reporting answers depend on the section applying.
-/

/-!
## Points a checker marked as unclear or missing

- maxMonthlyFeeCents gives a nonzero cap even when tenantElected = false or the section does not apply. P22 allows a fee only from a tenant who elects, but the function is documented as the cap for an electing tenant, so this is a scoping choice and not an error.
- landlordMayStopReporting does not check tenantElected. Without an election there is no reporting to stop, so the answer has no practical effect.
- P41 counts units in 'residential real property' and P34 counts units in the 'assisted housing development'. The code keeps these as two separate fields (propertyUnits and developmentUnits), which is a fair reading.
- offer timing (P05-P06), offer content (P08-P17), the stamped envelope (P18), the 6-month re-election bar (P15, P27, P29) and the repair-and-deduct rules (P30-P33) are not modeled. No function claims to cover them.
- the July 1, 2021 start date (P01) has no date fact. It has no effect for any case after the section took effect.
-/

namespace CaliforniaLaw.CIV.S1954_06

/-- Kind of landlord entity (P35-P38). -/
inductive EntityKind where
  /-- A real estate investment trust as defined in 26 U.S.C. 856 (P37). -/
  | reit
  /-- A corporation (P38). -/
  | corporation
  /-- A limited liability company in which at least one member is a corporation (P38). -/
  | llcWithCorporateMember
  /-- Any other owner: individual, partnership, LLC with no corporate member, etc. -/
  | other
  deriving DecidableEq, Repr

/-- One landlord, one assisted housing development, one tenant (P01-P41). -/
structure Case where
  /-- Number of dwelling units in the residential real property the landlord owns (P41: "landlord" means an owner of residential real property with five or more units). -/
  propertyUnits : Nat := 0
  /-- Number of dwelling units in the assisted housing development in question (P34). -/
  developmentUnits : Nat := 0
  /-- Whether the development is an "assisted housing development" as defined in Gov. Code 65863.10 (P40). Defined elsewhere; one yes/no. -/
  isAssistedHousingDevelopment : Bool := false
  /-- Whether the landlord owns more than one assisted housing development, whatever their sizes (P35). -/
  ownsMultipleAssistedDevelopments : Bool := false
  /-- The landlord's entity kind (P36-P38). -/
  entity : EntityKind := EntityKind.other
  /-- Whether the tenant has elected rent reporting in writing (P04). -/
  tenantElected : Bool := false
  /-- Whether the landlord charges the tenant a reporting fee under subdivision (f) (P22). -/
  feeCharged : Bool := false
  /-- The landlord's actual cost to provide the reporting service, in cents per month (P22). -/
  actualCostCents : Nat := 0
  /-- Number of days the required fee has remained unpaid since it first became due (P27). -/
  feeUnpaidDays : Nat := 0
  deriving DecidableEq, Repr

/-- Whether this section applies to the landlord, i.e. whether the landlord must offer rent reporting (P01, P34-P41). Does not cover offer timing or content. -/
/- P41: "Landlord" means an owner of residential real property containing five or more dwelling units.
   P40: the development must be an assisted housing development.
   P34: "This section shall not apply to any landlord of an assisted housing development that contains
   15 or fewer dwelling units, unless both of the following apply:" (1) "owns more than one assisted
   housing development" AND (2) is a REIT, a corporation, or an LLC with a corporate member.
   The "unless" attaches to the 15-or-fewer exemption only, and needs both (1) and (2). -/
def sectionApplies (c : Case) : Bool :=
  let isLandlord : Bool := decide (5 ≤ c.propertyUnits)
  let bigEntity : Bool :=
    c.entity == EntityKind.reit || c.entity == EntityKind.corporation ||
      c.entity == EntityKind.llcWithCorporateMember
  let smallExempt : Bool :=
    decide (c.developmentUnits ≤ 15) && !(c.ownsMultipleAssistedDevelopments && bigEntity)
  c.isAssistedHousingDevelopment && isLandlord && !smallExempt

/-- Maximum fee, in cents per month, the landlord may require of an electing tenant (P22). Does not cover whether the section applies. -/
/- P22: "a fee not to exceed the lesser of the actual cost to the landlord to provide the service or
   ten dollars ($10) per month." Reading: this is the cap whatever feeCharged or tenantElected say. -/
def maxMonthlyFeeCents (c : Case) : Nat :=
  min c.actualCostCents 1000

/-- Whether the landlord may stop reporting the tenant's payments because the fee is unpaid (P27). Does not cover termination of tenancy or deposit deductions. -/
/- P27: "If the fee remains unpaid for 30 days or more, the landlord may stop reporting". -/
def landlordMayStopReporting (c : Case) : Bool :=
  c.feeCharged && decide (30 ≤ c.feeUnpaidDays)

def baseLandlord : Case :=
  { propertyUnits := 5, developmentUnits := 16, isAssistedHousingDevelopment := true }

#guard sectionApplies baseLandlord = true
#guard sectionApplies { baseLandlord with propertyUnits := 4 } = false
#guard sectionApplies { baseLandlord with isAssistedHousingDevelopment := false } = false
#guard sectionApplies { baseLandlord with developmentUnits := 15 } = false
#guard sectionApplies { baseLandlord with developmentUnits := 15, ownsMultipleAssistedDevelopments := true, entity := EntityKind.corporation } = true
#guard sectionApplies { baseLandlord with developmentUnits := 15, ownsMultipleAssistedDevelopments := true, entity := EntityKind.reit } = true
#guard sectionApplies { baseLandlord with developmentUnits := 15, ownsMultipleAssistedDevelopments := true, entity := EntityKind.llcWithCorporateMember } = true
#guard sectionApplies { baseLandlord with developmentUnits := 15, ownsMultipleAssistedDevelopments := true, entity := EntityKind.other } = false
#guard sectionApplies { baseLandlord with developmentUnits := 15, ownsMultipleAssistedDevelopments := false, entity := EntityKind.corporation } = false
#guard sectionApplies { baseLandlord with developmentUnits := 16, entity := EntityKind.other } = true
#guard maxMonthlyFeeCents { actualCostCents := 500 } = 500
#guard maxMonthlyFeeCents { actualCostCents := 1000 } = 1000
#guard maxMonthlyFeeCents { actualCostCents := 1001 } = 1000
#guard maxMonthlyFeeCents { actualCostCents := 0 } = 0
#guard landlordMayStopReporting { feeCharged := true, feeUnpaidDays := 30 } = true
#guard landlordMayStopReporting { feeCharged := true, feeUnpaidDays := 29 } = false
#guard landlordMayStopReporting { feeCharged := false, feeUnpaidDays := 40 } = false
#guard landlordMayStopReporting { feeCharged := true, feeUnpaidDays := 31 } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 20-unit assisted development (P01 P34 P41): landlord with 5+ units, over 15 in development
#guard (sectionApplies {propertyUnits := 20, developmentUnits := 20, isAssistedHousingDevelopment := true} == true)

-- not assisted housing (P01 P40): only assisted housing developments
#guard (sectionApplies {propertyUnits := 100, developmentUnits := 100, isAssistedHousingDevelopment := false} == false)

-- 16 units, other owner (P34): over 15
#guard (sectionApplies {propertyUnits := 16, developmentUnits := 16, isAssistedHousingDevelopment := true} == true)

-- 15 units, one development, other owner (P34): 15 or fewer, exemption
#guard (sectionApplies {propertyUnits := 15, developmentUnits := 15, isAssistedHousingDevelopment := true} == false)

-- 15 units, several developments, corporation (P34 P35 P38): both conditions lift exemption
#guard (sectionApplies {propertyUnits := 15, developmentUnits := 15, isAssistedHousingDevelopment := true, ownsMultipleAssistedDevelopments := true, entity := EntityKind.corporation} == true)

-- 15 units, several developments, REIT (P35 P37): both conditions
#guard (sectionApplies {propertyUnits := 15, developmentUnits := 15, isAssistedHousingDevelopment := true, ownsMultipleAssistedDevelopments := true, entity := EntityKind.reit} == true)

-- 15 units, several developments, LLC with corporate member (P35 P38): both conditions
#guard (sectionApplies {propertyUnits := 15, developmentUnits := 15, isAssistedHousingDevelopment := true, ownsMultipleAssistedDevelopments := true, entity := EntityKind.llcWithCorporateMember} == true)

-- 15 units, several developments, other owner (P35 P36): entity condition not met
#guard (sectionApplies {propertyUnits := 15, developmentUnits := 15, isAssistedHousingDevelopment := true, ownsMultipleAssistedDevelopments := true, entity := EntityKind.other} == false)

-- 15 units, one development, corporation (P35): multiple-development condition not met
#guard (sectionApplies {propertyUnits := 15, developmentUnits := 15, isAssistedHousingDevelopment := true, ownsMultipleAssistedDevelopments := false, entity := EntityKind.corporation} == false)

-- owner of 5 units, corporation with several developments (P41 P34): 5 units makes a landlord; exemption lifted
#guard (sectionApplies {propertyUnits := 5, developmentUnits := 5, isAssistedHousingDevelopment := true, ownsMultipleAssistedDevelopments := true, entity := EntityKind.corporation} == true)

-- owner of 4 units, corporation with several developments (P41): not a landlord under P41
#guard (sectionApplies {propertyUnits := 4, developmentUnits := 4, isAssistedHousingDevelopment := true, ownsMultipleAssistedDevelopments := true, entity := EntityKind.corporation} == false)

-- fee cost $5 (P22): lesser of 500 and 1000
#guard (maxMonthlyFeeCents {propertyUnits := 20, developmentUnits := 20, isAssistedHousingDevelopment := true, tenantElected := true, feeCharged := true, actualCostCents := 500} == 500)

-- fee cost $10 (P22): lesser of equal amounts
#guard (maxMonthlyFeeCents {propertyUnits := 20, developmentUnits := 20, isAssistedHousingDevelopment := true, tenantElected := true, feeCharged := true, actualCostCents := 1000} == 1000)

-- fee cost $10.01 (P22): capped at $10
#guard (maxMonthlyFeeCents {propertyUnits := 20, developmentUnits := 20, isAssistedHousingDevelopment := true, tenantElected := true, feeCharged := true, actualCostCents := 1001} == 1000)

-- fee cost $9.99 (P22): lesser is actual cost
#guard (maxMonthlyFeeCents {propertyUnits := 20, developmentUnits := 20, isAssistedHousingDevelopment := true, tenantElected := true, feeCharged := true, actualCostCents := 999} == 999)

-- no cost (P22): lesser of 0 and 1000
#guard (maxMonthlyFeeCents {propertyUnits := 20, developmentUnits := 20, isAssistedHousingDevelopment := true, tenantElected := true, feeCharged := true, actualCostCents := 0} == 0)

-- unpaid 29 days (P27): under 30
#guard (landlordMayStopReporting {propertyUnits := 20, developmentUnits := 20, isAssistedHousingDevelopment := true, tenantElected := true, feeCharged := true, actualCostCents := 500, feeUnpaidDays := 29} == false)

-- unpaid 30 days (P27): 30 or more
#guard (landlordMayStopReporting {propertyUnits := 20, developmentUnits := 20, isAssistedHousingDevelopment := true, tenantElected := true, feeCharged := true, actualCostCents := 500, feeUnpaidDays := 30} == true)

-- unpaid 45 days (P27): over 30
#guard (landlordMayStopReporting {propertyUnits := 20, developmentUnits := 20, isAssistedHousingDevelopment := true, tenantElected := true, feeCharged := true, actualCostCents := 500, feeUnpaidDays := 45} == true)

end CaliforniaLaw.CIV.S1954_06
