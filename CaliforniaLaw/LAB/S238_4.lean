/-!
# Labor Code § 238.4

Status: **passed**

## The law

Stats. 2015, Ch. 803, Sec. 8 (SB 588, 2015-16 session). In force from 2016-01-01.

**P01** (a) If an employer in the long-term care industry that is also required to obtain a license from the State Department of Public Health or the State Department of Social Services pursuant to Division 2 (commencing with Section 1200) of the Health and Safety Code, is found to be in violation of Section 238, the State Department of Public Health or the State Department of Social Services may deny a new license or the renewal of an existing license for that employer.

**P02** (b) If the Labor Commissioner finds that an employer in the long-term care industry is conducting business in violation of Section 238, the Labor Commissioner shall notify the State Department of Public Health or the State Department of Social
Services.

**P03** (c) For purposes of this section “long-term care” means the operation of a skilled nursing facility, intermediate care facility, congregate living health facility, hospice facility, adult residential facility, residential care facility for persons with chronic life-threatening illness, residential care facility for the elderly, continuing care retirement community, home health agency, or home care organization, as those terms are used in Division 2 (commencing with Section 1200) of the Health and Safety Code.
-/

/-!
## Choices made where the text is open

- P01 "is found to be in violation of Section 238": the text does not say who must make the finding. I use the header field foundInViolationOf238 as given.
- P02 requires notice only when the Labor Commissioner finds a violation; I did not require licenseRequired for the notice duty, since P02 does not mention a license. Confirm.
- P02 "conducting business in violation": I treat this as the same fact as the commissioner's finding.
- Whether a Labor Commissioner finding (P02) by itself counts as "found to be in violation" under P01 when the separate foundInViolationOf238 fact is false.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'is found to be in violation' doesn't say who makes the finding. The code keeps it as a separate flag from the commissioner's finding, which is a fair choice.
- Option LongTermCareKind lets an employer have only one kind of operation. That doesn't change any output, because isSome is all that matters.
-/

namespace CaliforniaLaw.LAB.S238_4

/-- Kind of long-term care operation (LAB 238.4 P03). -/
inductive LongTermCareKind where
  /-- Skilled nursing facility. -/
  | skilledNursing
  /-- Intermediate care facility. -/
  | intermediateCare
  /-- Congregate living health facility. -/
  | congregateLiving
  /-- Hospice facility. -/
  | hospice
  /-- Adult residential facility. -/
  | adultResidential
  /-- Residential care facility for persons with chronic life-threatening illness. -/
  | chronicIllnessResidential
  /-- Residential care facility for the elderly. -/
  | elderlyResidential
  /-- Continuing care retirement community. -/
  | continuingCare
  /-- Home health agency. -/
  | homeHealthAgency
  /-- Home care organization. -/
  | homeCareOrganization
  deriving DecidableEq, Repr

/-- Facts about one employer (LAB 238.4). -/
structure Case where
  /-- The kind of long-term care the employer operates, or none if it is not in the long-term care industry (P03). -/
  kind : Option LongTermCareKind := none
  /-- The employer must obtain a license from the State Department of Public Health or Social Services under Division 2 of the Health and Safety Code (P01). -/
  licenseRequired : Bool := false
  /-- The employer is found to be in violation of Section 238 (P01). -/
  foundInViolationOf238 : Bool := false
  /-- The Labor Commissioner has found the employer is conducting business in violation of Section 238 (P02). -/
  commissionerFoundViolation : Bool := false
  deriving DecidableEq, Repr

/- P03: "'long-term care' means the operation of a skilled nursing facility, intermediate care facility, ... or home care organization" -/
/-- Helper: the employer is in the long-term care industry. -/
def isLongTermCare (c : Case) : Bool := c.kind.isSome

/- P01: "If an employer in the long-term care industry that is also required to obtain a license ... is found to be in violation of Section 238, the [Department] may deny a new license or the renewal of an existing license" -/
/-- Whether the licensing department (Public Health or Social Services) is authorized to deny a new license or renewal for this employer (P01). It is permission, not a duty. -/
def mayDenyLicense (c : Case) : Bool :=
  isLongTermCare c && c.licenseRequired && c.foundInViolationOf238

/- P02: "If the Labor Commissioner finds that an employer in the long-term care industry is conducting business in violation of Section 238, the Labor Commissioner shall notify ..." -/
/-- Whether the Labor Commissioner must notify the licensing department (P02). -/
def mustNotifyDepartment (c : Case) : Bool :=
  isLongTermCare c && c.commissionerFoundViolation

#guard mayDenyLicense { kind := some LongTermCareKind.hospice, licenseRequired := true, foundInViolationOf238 := true } = true
#guard mayDenyLicense { kind := some LongTermCareKind.hospice, licenseRequired := false, foundInViolationOf238 := true } = false
#guard mayDenyLicense { kind := some LongTermCareKind.hospice, licenseRequired := true, foundInViolationOf238 := false } = false
#guard mayDenyLicense { kind := none, licenseRequired := true, foundInViolationOf238 := true } = false
#guard mayDenyLicense { kind := some LongTermCareKind.homeCareOrganization, licenseRequired := true, foundInViolationOf238 := true } = true
#guard mustNotifyDepartment { kind := some LongTermCareKind.skilledNursing, commissionerFoundViolation := true } = true
#guard mustNotifyDepartment { kind := some LongTermCareKind.skilledNursing, commissionerFoundViolation := false } = false
#guard mustNotifyDepartment { kind := none, commissionerFoundViolation := true } = false
#guard mustNotifyDepartment { kind := some LongTermCareKind.continuingCare, commissionerFoundViolation := true, licenseRequired := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- skilled nursing, licensed, violation (P01 P03): all conditions met
#guard (mayDenyLicense {kind := some LongTermCareKind.skilledNursing, licenseRequired := true, foundInViolationOf238 := true} == true)

-- hospice, licensed, violation (P01 P03): hospice is long-term care
#guard (mayDenyLicense {kind := some LongTermCareKind.hospice, licenseRequired := true, foundInViolationOf238 := true} == true)

-- home care org, licensed, violation (P01 P03): home care organization is long-term care
#guard (mayDenyLicense {kind := some LongTermCareKind.homeCareOrganization, licenseRequired := true, foundInViolationOf238 := true} == true)

-- elderly residential, licensed, violation (P01 P03): listed kind
#guard (mayDenyLicense {kind := some LongTermCareKind.elderlyResidential, licenseRequired := true, foundInViolationOf238 := true} == true)

-- not long-term care (P01 P03): must be long-term care employer
#guard (mayDenyLicense {kind := (none : Option LongTermCareKind), licenseRequired := true, foundInViolationOf238 := true} == false)

-- no license required (P01): must also be required to obtain license
#guard (mayDenyLicense {kind := some LongTermCareKind.skilledNursing, licenseRequired := false, foundInViolationOf238 := true} == false)

-- no violation found (P01): must be found in violation
#guard (mayDenyLicense {kind := some LongTermCareKind.skilledNursing, licenseRequired := true, foundInViolationOf238 := false} == false)

-- continuing care, licensed, violation (P01 P03): listed kind
#guard (mayDenyLicense {kind := some LongTermCareKind.continuingCare, licenseRequired := true, foundInViolationOf238 := true} == true)

-- notify: intermediate care, commissioner finding (P02 P03): commissioner finds long-term care employer in violation
#guard (mustNotifyDepartment {kind := some LongTermCareKind.intermediateCare, commissionerFoundViolation := true} == true)

-- notify: home health, commissioner finding (P02 P03): listed kind
#guard (mustNotifyDepartment {kind := some LongTermCareKind.homeHealthAgency, licenseRequired := true, commissionerFoundViolation := true} == true)

-- notify: no commissioner finding (P02): requires Labor Commissioner finding
#guard (mustNotifyDepartment {kind := some LongTermCareKind.adultResidential, foundInViolationOf238 := true, commissionerFoundViolation := false} == false)

-- notify: not long-term care (P02): only long-term care employers
#guard (mustNotifyDepartment {kind := (none : Option LongTermCareKind), commissionerFoundViolation := true} == false)

-- notify: congregate living (P02 P03): listed kind
#guard (mustNotifyDepartment {kind := some LongTermCareKind.congregateLiving, commissionerFoundViolation := true} == true)

-- notify: chronic illness residential (P02 P03): listed kind
#guard (mustNotifyDepartment {kind := some LongTermCareKind.chronicIllnessResidential, commissionerFoundViolation := true} == true)

-- deny: chronic illness, not licensed (P01): license not required
#guard (mayDenyLicense {kind := some LongTermCareKind.chronicIllnessResidential, foundInViolationOf238 := true} == false)

-- all defaults (P01 P02): nothing applies
#guard (mayDenyLicense {} == false && mustNotifyDepartment {} == false)

end CaliforniaLaw.LAB.S238_4
