/-!
# Civil Code § 1954.203

Status: **passed**

## The law

Stats. 2016, Ch. 623, Sec. 2 (SB 7, 2015-16 session). In force from 2018-01-01.

**P01** (a) Submeters used to separately bill tenants for water service shall satisfy each of the following requirements:

**P02** (1) The submeter shall be inspected, tested, and verified for commercial purposes pursuant to law, including, but not limited to, Section 12500.5 of the Business and Professions Code.

**P03** (2) The submeter shall conform to
all laws regarding installation, maintenance, repair, and use, including, but not limited to, regulations established pursuant to Section 12107 of the Business and Professions Code.

**P04** (3) The submeter shall measure only water that is supplied for the exclusive use of the particular dwelling unit, and only to an area within the exclusive possession and control of the tenant of the dwelling unit.

**P05** (4) The submeter shall be capable of being accessed and read by the tenant of the dwelling unit and read by the landlord without entering the dwelling unit.

**P06** A submeter installed before January 1, 2018, may be read by the landlord after entry into the unit, in accordance with this chapter and Section 1954.

**P07** (5) The submeter shall be reinspected and recalibrated within the time limits specified in law or regulation.

**P08** (b) This section does not require a water purveyor to assume responsibility for ensuring compliance with any law or regulation governing installation, certification, maintenance, and testing of submeters and associated onsite plumbing.
-/

/-!
## Choices made where the text is open

- P06: the pre-2018 exception is read as relaxing only the landlord's "without entering" reading; the tenant must still be able to read the submeter. Is that right?
- P06: the exception says reading after entry must be "in accordance with this chapter and Section 1954" (notice and entry rules). That is not modelled, since the header has no fact for it.
- P02/P03/P05: "pursuant to law" and "within the time limits specified in law or regulation" are taken as given facts from the header.
- P04: both exclusive-use measurement conditions are required together.
-/

/-!
## Points a checker marked as unclear or missing

- P06's pre-2018 exception is applied only to the landlord-reads-without-entering requirement. Tenant access and reading are still required. That matches the text.
- Installation exactly on 2018-01-01 is treated as not 'before January 1, 2018'. That is correct for a strict 'before'.
- P08 (the water purveyor is not responsible for compliance) has no output. It does not affect whether the submeter is allowed.
- Being in scope (a submeter used to separately bill tenants for water) is assumed, not tested.
-/

namespace CaliforniaLaw.CIV.S1954_203

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one submeter used to separately bill a tenant for water service (CIV 1954.203). -/
structure Case where
  /-- Date the submeter was installed (P06). A submeter installed before 2018-01-01 may be read by the landlord after entering the unit. -/
  installedOn : Date := {}
  /-- Inspected, tested and verified for commercial purposes pursuant to law, including B&P 12500.5 (P02). -/
  inspectedAndVerified : Bool := false
  /-- Conforms to all laws on installation, maintenance, repair and use, including regulations under B&P 12107 (P03). -/
  conformsToInstallationLaws : Bool := false
  /-- Measures only water supplied for the exclusive use of this dwelling unit (P04). -/
  measuresOnlyExclusiveUseWater : Bool := false
  /-- Measures only an area within the exclusive possession and control of the tenant (P04). -/
  measuresOnlyTenantControlledArea : Bool := false
  /-- The tenant can access and read the submeter (P05). -/
  tenantCanRead : Bool := false
  /-- The landlord can read the submeter without entering the dwelling unit (P05). -/
  landlordCanReadWithoutEntering : Bool := false
  /-- Reinspected and recalibrated within the time limits specified in law or regulation (P07). -/
  reinspectedOnTime : Bool := false
  deriving DecidableEq, Repr

/-- True when the submeter satisfies every requirement of subdivision (a) (P01 to P07), so it may be used to separately bill the tenant for water service. It does not cover the water purveyor's responsibility (P08), which is none. -/
/- "Submeters used to separately bill tenants for water service shall satisfy each of the following requirements:" (1) inspected, tested and verified; (2) conform to all laws on installation; (3) measure only water for the exclusive use of the unit, and only to an area within the tenant's exclusive possession and control; (4) capable of being accessed and read by the tenant and read by the landlord without entering the dwelling unit. "A submeter installed before January 1, 2018, may be read by the landlord after entry into the unit" -- this relaxes only the landlord-without-entering part; (5) reinspected and recalibrated within the time limits. -/
def submeterAllowed (c : Case) : Bool :=
  let installedKey : Nat := c.installedOn.year * 10000 + c.installedOn.month * 100 + c.installedOn.day
  let preExisting : Bool := decide (installedKey < 20180101)
  c.inspectedAndVerified && c.conformsToInstallationLaws &&
    c.measuresOnlyExclusiveUseWater && c.measuresOnlyTenantControlledArea &&
    c.tenantCanRead && (c.landlordCanReadWithoutEntering || preExisting) &&
    c.reinspectedOnTime

def tOk : Case :=
  { installedOn := { year := 2018, month := 1, day := 1 }, inspectedAndVerified := true,
    conformsToInstallationLaws := true, measuresOnlyExclusiveUseWater := true,
    measuresOnlyTenantControlledArea := true, tenantCanRead := true,
    landlordCanReadWithoutEntering := true, reinspectedOnTime := true }

#guard submeterAllowed tOk = true
#guard submeterAllowed { tOk with inspectedAndVerified := false } = false
#guard submeterAllowed { tOk with conformsToInstallationLaws := false } = false
#guard submeterAllowed { tOk with measuresOnlyExclusiveUseWater := false } = false
#guard submeterAllowed { tOk with measuresOnlyTenantControlledArea := false } = false
#guard submeterAllowed { tOk with tenantCanRead := false } = false
#guard submeterAllowed { tOk with reinspectedOnTime := false } = false
#guard submeterAllowed { tOk with landlordCanReadWithoutEntering := false } = false
#guard submeterAllowed { tOk with landlordCanReadWithoutEntering := false, installedOn := { year := 2017, month := 12, day := 31 } } = true
#guard submeterAllowed { tOk with landlordCanReadWithoutEntering := false, installedOn := { year := 2018, month := 1, day := 1 } } = false
#guard submeterAllowed { tOk with landlordCanReadWithoutEntering := false, installedOn := { year := 2017, month := 12, day := 31 }, tenantCanRead := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all requirements, installed 2019 (P01 P02 P03 P04 P05 P07): every requirement met
#guard (submeterAllowed {installedOn := {year := 2019, month := 5, day := 1}, inspectedAndVerified := true, conformsToInstallationLaws := true, measuresOnlyExclusiveUseWater := true, measuresOnlyTenantControlledArea := true, tenantCanRead := true, landlordCanReadWithoutEntering := true, reinspectedOnTime := true} == true)

-- not inspected (P02): P02 fails
#guard (submeterAllowed {installedOn := {year := 2019, month := 5, day := 1}, inspectedAndVerified := false, conformsToInstallationLaws := true, measuresOnlyExclusiveUseWater := true, measuresOnlyTenantControlledArea := true, tenantCanRead := true, landlordCanReadWithoutEntering := true, reinspectedOnTime := true} == false)

-- not conforming (P03): P03 fails
#guard (submeterAllowed {installedOn := {year := 2019, month := 5, day := 1}, inspectedAndVerified := true, conformsToInstallationLaws := false, measuresOnlyExclusiveUseWater := true, measuresOnlyTenantControlledArea := true, tenantCanRead := true, landlordCanReadWithoutEntering := true, reinspectedOnTime := true} == false)

-- measures shared water (P04): P04 fails
#guard (submeterAllowed {installedOn := {year := 2019, month := 5, day := 1}, inspectedAndVerified := true, conformsToInstallationLaws := true, measuresOnlyExclusiveUseWater := false, measuresOnlyTenantControlledArea := true, tenantCanRead := true, landlordCanReadWithoutEntering := true, reinspectedOnTime := true} == false)

-- measures area outside tenant control (P04): P04 fails
#guard (submeterAllowed {installedOn := {year := 2019, month := 5, day := 1}, inspectedAndVerified := true, conformsToInstallationLaws := true, measuresOnlyExclusiveUseWater := true, measuresOnlyTenantControlledArea := false, tenantCanRead := true, landlordCanReadWithoutEntering := true, reinspectedOnTime := true} == false)

-- tenant cannot read (P05): P05 fails
#guard (submeterAllowed {installedOn := {year := 2019, month := 5, day := 1}, inspectedAndVerified := true, conformsToInstallationLaws := true, measuresOnlyExclusiveUseWater := true, measuresOnlyTenantControlledArea := true, tenantCanRead := false, landlordCanReadWithoutEntering := true, reinspectedOnTime := true} == false)

-- landlord must enter, installed 2019 (P05 P06): P05 fails, no grandfather
#guard (submeterAllowed {installedOn := {year := 2019, month := 5, day := 1}, inspectedAndVerified := true, conformsToInstallationLaws := true, measuresOnlyExclusiveUseWater := true, measuresOnlyTenantControlledArea := true, tenantCanRead := true, landlordCanReadWithoutEntering := false, reinspectedOnTime := true} == false)

-- not reinspected (P07): P07 fails
#guard (submeterAllowed {installedOn := {year := 2019, month := 5, day := 1}, inspectedAndVerified := true, conformsToInstallationLaws := true, measuresOnlyExclusiveUseWater := true, measuresOnlyTenantControlledArea := true, tenantCanRead := true, landlordCanReadWithoutEntering := true, reinspectedOnTime := false} == false)

-- landlord must enter, installed 2017-12-31 (P06): installed before January 1, 2018
#guard (submeterAllowed {installedOn := {year := 2017, month := 12, day := 31}, inspectedAndVerified := true, conformsToInstallationLaws := true, measuresOnlyExclusiveUseWater := true, measuresOnlyTenantControlledArea := true, tenantCanRead := true, landlordCanReadWithoutEntering := false, reinspectedOnTime := true} == true)

-- landlord must enter, installed 2018-01-01 (P05 P06): not before January 1, 2018
#guard (submeterAllowed {installedOn := {year := 2018, month := 1, day := 1}, inspectedAndVerified := true, conformsToInstallationLaws := true, measuresOnlyExclusiveUseWater := true, measuresOnlyTenantControlledArea := true, tenantCanRead := true, landlordCanReadWithoutEntering := false, reinspectedOnTime := true} == false)

-- old meter, tenant cannot read (P05 P06): grandfather only covers landlord reading
#guard (submeterAllowed {installedOn := {year := 2017, month := 6, day := 1}, inspectedAndVerified := true, conformsToInstallationLaws := true, measuresOnlyExclusiveUseWater := true, measuresOnlyTenantControlledArea := true, tenantCanRead := false, landlordCanReadWithoutEntering := false, reinspectedOnTime := true} == false)

-- old meter, not reinspected (P06 P07): P07 still applies
#guard (submeterAllowed {installedOn := {year := 2017, month := 6, day := 1}, inspectedAndVerified := true, conformsToInstallationLaws := true, measuresOnlyExclusiveUseWater := true, measuresOnlyTenantControlledArea := true, tenantCanRead := true, landlordCanReadWithoutEntering := false, reinspectedOnTime := false} == false)

-- old meter, all met (P01 P05): every requirement met
#guard (submeterAllowed {installedOn := {year := 2017, month := 6, day := 1}, inspectedAndVerified := true, conformsToInstallationLaws := true, measuresOnlyExclusiveUseWater := true, measuresOnlyTenantControlledArea := true, tenantCanRead := true, landlordCanReadWithoutEntering := true, reinspectedOnTime := true} == true)

end CaliforniaLaw.CIV.S1954_203
