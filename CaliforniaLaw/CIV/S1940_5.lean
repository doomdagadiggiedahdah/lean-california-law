/-!
# Civil Code § 1940.5

Status: **passed**

## The law

Stats. 1996, Ch. 1137, Sec. 52 (SB 1077, 1995-96 session). In force from 1997-01-01.

**P01** An owner or an owner’s agent shall not refuse to rent a dwelling unit in a structure which received its valid certificate of occupancy after January 1, 1973, to an otherwise qualified prospective tenant or refuse to continue to rent to an existing tenant solely on the basis of that tenant’s possession of a waterbed or other bedding with liquid filling material where all of the following requirements and conditions are met:

**P02** (a) A tenant or prospective tenant furnishes to the owner, prior to
installation, a valid waterbed insurance policy or certificate of insurance for property damage.

**P03** The policy shall be issued by a company licensed to do business in California and possessing a Best’s Insurance Report rating of “B” or higher.

**P04** The insurance policy shall be maintained in full force and effect until the bedding is permanently removed from the rental premises.

**P05** The policy shall be written for no less than one hundred thousand dollars ($100,000) of coverage.

**P06** The policy shall cover, up to the limits of the policy, replacement value of all property damage, including loss of use, incurred by the rental property owner or other caused by or arising out of the ownership, maintenance, use, or removal of the waterbed on the rental premises only, except for any damage caused intentionally or at the direction of the insured, or for any damage caused by or resulting from fire.

**P07** The owner may require the tenant to produce evidence of insurance at any time.

**P08** The carrier shall give the owner notice of cancellation
or nonrenewal 10 days prior to this action.

**P09** Every application for a policy shall contain the information as provided in subdivisions (a), (b), and (c) of Section 1962 and Section 1962.5.

**P10** (b) The bedding shall conform to the pounds-per-square foot weight limitation and placement as dictated by the floor load capacity of the residential structure.

**P11** The weight shall be distributed on a pedestal or frame which is substantially the dimensions of the mattress itself.

**P12** (c) The tenant or prospective tenant shall install, maintain and remove the bedding, including, but not limited to, the mattress and frame, according to standard methods of installation, maintenance, and removal as prescribed by the manufacturer, retailer, or state law, whichever provides the higher degree of safety.

**P13** The tenant shall notify the owner or owner’s agent in writing of the intent to install, remove, or move the
waterbed.

**P14** The notice shall be delivered 24 hours prior to the installation, removal, or movement.

**P15** The owner or the owner’s agent may be present at the time of installation, removal, or movement at the owner’s or the owner’s agent’s option.

**P16** If the bedding is installed or moved by any person other than the tenant or prospective tenant, the tenant or prospective tenant shall deliver to the owner or to the owner’s agent a written installation receipt stating the installer’s name, address, and business affiliation where appropriate.

**P17** (d) Any new bedding installation shall conform to the owner’s or the owner’s agent’s reasonable structural specifications for placement within the rental property and shall be consistent with floor capacity of the rental dwelling unit.

**P18** (e) The tenant or prospective tenant shall comply with the minimum component specification list prescribed by the
manufacturer, retailer, or state law, whichever provides the higher degree of safety.

**P19** (f) Subject to the notice requirements of Section 1954, the owner, or the owner’s agent, shall have the right to inspect the bedding installation upon completion, and periodically thereafter, to insure its conformity with this section.

**P20** If installation or maintenance is not in conformity with this section, the owner may serve the tenant with a written notice of breach of the rental agreement.

**P21** The owner may give the tenant three days either to bring the installation into conformity with those standards or to remove the bedding, unless there is an immediate danger to the structure, in which case there shall be immediate corrective action.

**P22** If the bedding is installed by any person other than the tenant or prospective tenant, the tenant or prospective tenant shall deliver to the owner or to the owner’s agent a written installation receipt stating the installer’s
name and business affiliation where appropriate.

**P23** (g) Notwithstanding Section 1950.5, an owner or owner’s agent is entitled to increase the security deposit on the dwelling unit in an amount equal to one-half of one months’ rent.

**P24** The owner or owner’s agent may charge a tenant, lessee, or sublessee a reasonable fee to cover administration costs.

**P25** In no event does this section authorize the payment of a rebate of premium in violation of Article 5 (commencing with Section 750) of Chapter 1 of Part 2 of Division 1 of the Insurance Code.

**P26** (h) Failure of the owner, or owner’s agent, to exercise any of his or her rights pursuant to this section does not constitute grounds for denial of an insurance claim.

**P27** (i) As used in this section, “tenant” includes any lessee, and “rental” means any rental or lease.
-/

/-!
## Choices made where the text is open

- P16 and P22 both require an installation receipt but are worded differently. P16 says "installed or moved" and asks for the installer's address. P22 says only "installed" and omits the address. I used one field and followed P16. Which wording governs?
- Is the owner's inspection right in (f) (P19) a condition of the refusal ban? The header has `allowedInspection`, so I treated it as one. If it is not a condition, remove it.
- "10 days prior" (carrier notice) and "24 hours prior" (tenant notice) are read as at least that many. Please confirm.
- Is the P07 duty to produce evidence on request a condition of the ban? I treated it as one, using the header field.
- P06 contains the phrase "incurred by the rental property owner or other". I read it as including others and did not model it further.
- One-half of one month's rent is rounded down to the whole cent. Does the (g) increase apply only when the (a)-(f) conditions are met? I did not link them.
- The header has no field for whether the policy was in force when evidence was demanded, apart from `policyMaintained`. I treat that field as covering it.
- P20 lets the owner serve a notice of breach. The header has no field for whether a notice was served, so cureDays gives only the number of days allowed.
- Deposit increase when the monthly rent is an odd number of cents: no rounding rule.
- Whether a carrier notice period longer than 10 days satisfies "10 days prior" (P08).
- Whether the tenant's failure to produce insurance evidence on request (P07) or to allow inspection (P19, subdivision (f)) removes the protection against refusal.
-/

/-!
## Points a checker marked as unclear or missing

- P14 '24 hours prior' read as at least 24 hours; P08 '10 days prior' read as at least 10 days. Fair readings.
- P19 inspection and P07 production of insurance evidence treated as conditions of the protection (defaulting true when not requested). P01 says 'all of the following requirements and conditions are met', so including them is defensible.
- P23 deposit increase 'equal to one-half of one months' rent' with odd cents floored; a one-cent rounding choice.
- otherwiseQualified is required even for an existing tenant, though P01 attaches 'otherwise qualified' only to prospective tenants; a user can set it true, so no answer is forced wrong.
- the P01 date test is a single Bool 'after January 1, 1973'; whether a certificate dated exactly 1973-01-01 qualifies depends on how the user fills it (it should not).
-/

namespace CaliforniaLaw.CIV.S1940_5

/-- Facts about a waterbed rental situation under CIV 1940.5.
Reading rule for every compliance field below (insurance, weight, frame, standard methods, notice, receipt, owner specs, components): it is true if the requirement has been met, or, when nothing is installed yet (prospective tenant), if the tenant has committed to / is ready to meet it. Default false means not met. -/
structure Case where
  /-- P01: the structure received its valid certificate of occupancy after January 1, 1973. -/
  occupancyCertificateAfter1973 : Bool := false
  /-- P01: the tenant or prospective tenant is otherwise qualified. -/
  otherwiseQualified : Bool := false
  /-- P01: the owner's refusal (to rent or continue renting) would be solely because of the waterbed or liquid-filled bedding. -/
  refusalSolelyBecauseOfWaterbed : Bool := false
  /-- P02: a valid waterbed insurance policy or certificate of insurance was furnished to the owner before installation. -/
  insuranceFurnishedBeforeInstall : Bool := false
  /-- P03: insurer is licensed to do business in California. -/
  insurerLicensedInCA : Bool := false
  /-- P03: insurer has a Best's Insurance Report rating of "B" or higher. -/
  insurerBestsBOrHigher : Bool := false
  /-- P04: the policy is maintained in force until the bedding is permanently removed. -/
  policyMaintained : Bool := false
  /-- P05: coverage amount in cents (must be at least 10,000,000). -/
  coverageCents : Nat := 0
  /-- P06: the policy covers replacement value of property damage including loss of use, as the section describes (excluding intentional and fire damage). -/
  coverageScopeAsRequired : Bool := false
  /-- P08: days of notice the carrier must give the owner before cancellation or nonrenewal under the policy. -/
  carrierNoticeDays : Nat := 0
  /-- P09: the policy application contains the information required by Sections 1962(a)-(c) and 1962.5. -/
  applicationHasRequiredInfo : Bool := false
  /-- P10: the bedding conforms to the floor-load weight limit and placement of the structure. -/
  withinFloorLoadLimit : Bool := false
  /-- P11: the weight is distributed on a pedestal or frame substantially the dimensions of the mattress. -/
  onProperPedestalOrFrame : Bool := false
  /-- P12: installation, maintenance and removal follow standard methods (manufacturer, retailer or state law, whichever is safer). -/
  standardMethodsFollowed : Bool := false
  /-- P13: the tenant gave the owner written notice of intent to install, remove or move the waterbed. -/
  writtenNoticeGiven : Bool := false
  /-- P14: hours before installation, removal or movement that the notice was delivered. -/
  noticeHoursBefore : Nat := 0
  /-- P16: the bedding was installed or moved by someone other than the tenant. -/
  installedByOther : Bool := false
  /-- P16, P22: the tenant delivered the written installation receipt (installer's name, address, business affiliation). -/
  installationReceiptDelivered : Bool := false
  /-- P17: the installation conforms to the owner's reasonable structural specifications and floor capacity. -/
  meetsOwnerStructuralSpecs : Bool := false
  /-- P18: the tenant complies with the minimum component specification list (manufacturer, retailer or state law, whichever is safer). -/
  meetsComponentSpecs : Bool := false
  /-- P21: there is immediate danger to the structure. -/
  immediateDanger : Bool := false
  /-- P07: the owner asked to see evidence of insurance and the tenant produced it (true also if the owner never asked). -/
  producedInsuranceEvidenceWhenAsked : Bool := true
  /-- P19: the tenant allowed the owner's noticed inspection of the bedding (true also if no inspection was requested). -/
  allowedInspection : Bool := true
  /-- P23: the monthly rent of the unit, in cents. -/
  monthlyRentCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the owner is forbidden from refusing to rent or continue renting because of the waterbed (P01: refusal is solely over the waterbed, tenant is qualified, building after 1973, and every condition (a)-(e) is met). Does NOT cover the owner's remedies for breach. -/
/- P01: "An owner or an owner's agent shall not refuse to rent a dwelling unit in a structure which received its valid certificate of occupancy after January 1, 1973, to an otherwise qualified prospective tenant or refuse to continue to rent to an existing tenant solely on the basis of that tenant's possession of a waterbed ... where all of the following requirements and conditions are met"
   P02-P09: insurance furnished; insurer licensed with Best's "B" or higher; maintained; "no less than one hundred thousand dollars ($100,000)"; scope; evidence on request; "10 days prior" carrier notice (read as at least 10); application information.
   P10-P12: floor load; pedestal or frame; standard methods. P13-P14: written notice "24 hours prior" (read as at least 24).
   P16: "the tenant or prospective tenant shall deliver ... a written installation receipt" when installed or moved by another.
   P17-P19: owner's structural specs; component list; inspection (read as a condition; see the open points above). -/
def refusalProhibited (c : Case) : Bool :=
  c.occupancyCertificateAfter1973 && c.otherwiseQualified && c.refusalSolelyBecauseOfWaterbed &&
  c.insuranceFurnishedBeforeInstall && c.insurerLicensedInCA && c.insurerBestsBOrHigher &&
  c.policyMaintained && decide (c.coverageCents ≥ 10000000) && c.coverageScopeAsRequired &&
  c.producedInsuranceEvidenceWhenAsked && decide (c.carrierNoticeDays ≥ 10) &&
  c.applicationHasRequiredInfo && c.withinFloorLoadLimit && c.onProperPedestalOrFrame &&
  c.standardMethodsFollowed && c.writtenNoticeGiven && decide (c.noticeHoursBefore ≥ 24) &&
  (!c.installedByOther || c.installationReceiptDelivered) &&
  c.meetsOwnerStructuralSpecs && c.meetsComponentSpecs && c.allowedInspection

/-- The most, in cents, the owner may increase the security deposit under (g): one-half of one month's rent (P23). Does NOT cover the administrative fee or the base deposit under Section 1950.5. -/
/- P23: "an owner or owner's agent is entitled to increase the security deposit on the dwelling unit in an amount equal to one-half of one months' rent." Odd cents round down. -/
def maxDepositIncreaseCents (c : Case) : Nat :=
  c.monthlyRentCents / 2

/-- Days the owner may give the tenant, after a written breach notice, to conform the installation or remove the bedding: 3, or 0 when immediate danger requires immediate corrective action (P21). -/
/- P20-P21: "The owner may give the tenant three days either to bring the installation into conformity with those standards or to remove the bedding, unless there is an immediate danger to the structure, in which case there shall be immediate corrective action." -/
def cureDays (c : Case) : Nat :=
  if c.immediateDanger then 0 else 3

def okCase : Case :=
  { occupancyCertificateAfter1973 := true, otherwiseQualified := true,
    refusalSolelyBecauseOfWaterbed := true, insuranceFurnishedBeforeInstall := true,
    insurerLicensedInCA := true, insurerBestsBOrHigher := true, policyMaintained := true,
    coverageCents := 10000000, coverageScopeAsRequired := true, carrierNoticeDays := 10,
    applicationHasRequiredInfo := true, withinFloorLoadLimit := true,
    onProperPedestalOrFrame := true, standardMethodsFollowed := true,
    writtenNoticeGiven := true, noticeHoursBefore := 24, meetsOwnerStructuralSpecs := true,
    meetsComponentSpecs := true }

#guard refusalProhibited okCase = true
#guard refusalProhibited { okCase with coverageCents := 9999999 } = false
#guard refusalProhibited { okCase with coverageCents := 10000001 } = true
#guard refusalProhibited { okCase with noticeHoursBefore := 23 } = false
#guard refusalProhibited { okCase with noticeHoursBefore := 25 } = true
#guard refusalProhibited { okCase with carrierNoticeDays := 9 } = false
#guard refusalProhibited { okCase with carrierNoticeDays := 11 } = true
#guard refusalProhibited { okCase with occupancyCertificateAfter1973 := false } = false
#guard refusalProhibited { okCase with installedByOther := true } = false
#guard refusalProhibited { okCase with installedByOther := true, installationReceiptDelivered := true } = true
#guard refusalProhibited { okCase with allowedInspection := false } = false
#guard maxDepositIncreaseCents { monthlyRentCents := 150000 } = 75000
#guard maxDepositIncreaseCents { monthlyRentCents := 150001 } = 75000
#guard maxDepositIncreaseCents {} = 0
#guard cureDays {} = 3
#guard cureDays { immediateDanger := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01 P02 P03 P04 P05 P06 P08 P09 P10 P11 P12 P13 P14 P17 P18): every condition met at the limits
#guard (refusalProhibited {occupancyCertificateAfter1973 := true, otherwiseQualified := true, refusalSolelyBecauseOfWaterbed := true, insuranceFurnishedBeforeInstall := true, insurerLicensedInCA := true, insurerBestsBOrHigher := true, policyMaintained := true, coverageCents := 10000000, coverageScopeAsRequired := true, carrierNoticeDays := 10, applicationHasRequiredInfo := true, withinFloorLoadLimit := true, onProperPedestalOrFrame := true, standardMethodsFollowed := true, writtenNoticeGiven := true, noticeHoursBefore := 24, meetsOwnerStructuralSpecs := true, meetsComponentSpecs := true} == true)

-- coverage one cent short (P05): less than $100,000
#guard (refusalProhibited {occupancyCertificateAfter1973 := true, otherwiseQualified := true, refusalSolelyBecauseOfWaterbed := true, insuranceFurnishedBeforeInstall := true, insurerLicensedInCA := true, insurerBestsBOrHigher := true, policyMaintained := true, coverageCents := 9999999, coverageScopeAsRequired := true, carrierNoticeDays := 10, applicationHasRequiredInfo := true, withinFloorLoadLimit := true, onProperPedestalOrFrame := true, standardMethodsFollowed := true, writtenNoticeGiven := true, noticeHoursBefore := 24, meetsOwnerStructuralSpecs := true, meetsComponentSpecs := true} == false)

-- coverage above minimum (P05): no less than $100,000
#guard (refusalProhibited {occupancyCertificateAfter1973 := true, otherwiseQualified := true, refusalSolelyBecauseOfWaterbed := true, insuranceFurnishedBeforeInstall := true, insurerLicensedInCA := true, insurerBestsBOrHigher := true, policyMaintained := true, coverageCents := 10000001, coverageScopeAsRequired := true, carrierNoticeDays := 10, applicationHasRequiredInfo := true, withinFloorLoadLimit := true, onProperPedestalOrFrame := true, standardMethodsFollowed := true, writtenNoticeGiven := true, noticeHoursBefore := 24, meetsOwnerStructuralSpecs := true, meetsComponentSpecs := true} == true)

-- notice 23 hours (P14): notice must be 24 hours prior
#guard (refusalProhibited {occupancyCertificateAfter1973 := true, otherwiseQualified := true, refusalSolelyBecauseOfWaterbed := true, insuranceFurnishedBeforeInstall := true, insurerLicensedInCA := true, insurerBestsBOrHigher := true, policyMaintained := true, coverageCents := 10000000, coverageScopeAsRequired := true, carrierNoticeDays := 10, applicationHasRequiredInfo := true, withinFloorLoadLimit := true, onProperPedestalOrFrame := true, standardMethodsFollowed := true, writtenNoticeGiven := true, noticeHoursBefore := 23, meetsOwnerStructuralSpecs := true, meetsComponentSpecs := true} == false)

-- notice 25 hours (P14): more than 24 hours notice
#guard (refusalProhibited {occupancyCertificateAfter1973 := true, otherwiseQualified := true, refusalSolelyBecauseOfWaterbed := true, insuranceFurnishedBeforeInstall := true, insurerLicensedInCA := true, insurerBestsBOrHigher := true, policyMaintained := true, coverageCents := 10000000, coverageScopeAsRequired := true, carrierNoticeDays := 10, applicationHasRequiredInfo := true, withinFloorLoadLimit := true, onProperPedestalOrFrame := true, standardMethodsFollowed := true, writtenNoticeGiven := true, noticeHoursBefore := 25, meetsOwnerStructuralSpecs := true, meetsComponentSpecs := true} == true)

-- carrier notice 9 days (P08): carrier must give 10 days notice
#guard (refusalProhibited {occupancyCertificateAfter1973 := true, otherwiseQualified := true, refusalSolelyBecauseOfWaterbed := true, insuranceFurnishedBeforeInstall := true, insurerLicensedInCA := true, insurerBestsBOrHigher := true, policyMaintained := true, coverageCents := 10000000, coverageScopeAsRequired := true, carrierNoticeDays := 9, applicationHasRequiredInfo := true, withinFloorLoadLimit := true, onProperPedestalOrFrame := true, standardMethodsFollowed := true, writtenNoticeGiven := true, noticeHoursBefore := 24, meetsOwnerStructuralSpecs := true, meetsComponentSpecs := true} == false)

-- no written notice (P13): written notice required
#guard (refusalProhibited {occupancyCertificateAfter1973 := true, otherwiseQualified := true, refusalSolelyBecauseOfWaterbed := true, insuranceFurnishedBeforeInstall := true, insurerLicensedInCA := true, insurerBestsBOrHigher := true, policyMaintained := true, coverageCents := 10000000, coverageScopeAsRequired := true, carrierNoticeDays := 10, applicationHasRequiredInfo := true, withinFloorLoadLimit := true, onProperPedestalOrFrame := true, standardMethodsFollowed := true, writtenNoticeGiven := false, noticeHoursBefore := 24, meetsOwnerStructuralSpecs := true, meetsComponentSpecs := true} == false)

-- installed by other, no receipt (P16): receipt required when another installs
#guard (refusalProhibited {occupancyCertificateAfter1973 := true, otherwiseQualified := true, refusalSolelyBecauseOfWaterbed := true, insuranceFurnishedBeforeInstall := true, insurerLicensedInCA := true, insurerBestsBOrHigher := true, policyMaintained := true, coverageCents := 10000000, coverageScopeAsRequired := true, carrierNoticeDays := 10, applicationHasRequiredInfo := true, withinFloorLoadLimit := true, onProperPedestalOrFrame := true, standardMethodsFollowed := true, writtenNoticeGiven := true, noticeHoursBefore := 24, installedByOther := true, installationReceiptDelivered := false, meetsOwnerStructuralSpecs := true, meetsComponentSpecs := true} == false)

-- installed by other, receipt delivered (P16): receipt delivered
#guard (refusalProhibited {occupancyCertificateAfter1973 := true, otherwiseQualified := true, refusalSolelyBecauseOfWaterbed := true, insuranceFurnishedBeforeInstall := true, insurerLicensedInCA := true, insurerBestsBOrHigher := true, policyMaintained := true, coverageCents := 10000000, coverageScopeAsRequired := true, carrierNoticeDays := 10, applicationHasRequiredInfo := true, withinFloorLoadLimit := true, onProperPedestalOrFrame := true, standardMethodsFollowed := true, writtenNoticeGiven := true, noticeHoursBefore := 24, installedByOther := true, installationReceiptDelivered := true, meetsOwnerStructuralSpecs := true, meetsComponentSpecs := true} == true)

-- older building (P01): certificate not after 1973
#guard (refusalProhibited {occupancyCertificateAfter1973 := false, otherwiseQualified := true, refusalSolelyBecauseOfWaterbed := true, insuranceFurnishedBeforeInstall := true, insurerLicensedInCA := true, insurerBestsBOrHigher := true, policyMaintained := true, coverageCents := 10000000, coverageScopeAsRequired := true, carrierNoticeDays := 10, applicationHasRequiredInfo := true, withinFloorLoadLimit := true, onProperPedestalOrFrame := true, standardMethodsFollowed := true, writtenNoticeGiven := true, noticeHoursBefore := 24, meetsOwnerStructuralSpecs := true, meetsComponentSpecs := true} == false)

-- refusal for other reasons (P01): not solely on basis of waterbed
#guard (refusalProhibited {occupancyCertificateAfter1973 := true, otherwiseQualified := true, refusalSolelyBecauseOfWaterbed := false, insuranceFurnishedBeforeInstall := true, insurerLicensedInCA := true, insurerBestsBOrHigher := true, policyMaintained := true, coverageCents := 10000000, coverageScopeAsRequired := true, carrierNoticeDays := 10, applicationHasRequiredInfo := true, withinFloorLoadLimit := true, onProperPedestalOrFrame := true, standardMethodsFollowed := true, writtenNoticeGiven := true, noticeHoursBefore := 24, meetsOwnerStructuralSpecs := true, meetsComponentSpecs := true} == false)

-- insurer below B (P03): rating B or higher required
#guard (refusalProhibited {occupancyCertificateAfter1973 := true, otherwiseQualified := true, refusalSolelyBecauseOfWaterbed := true, insuranceFurnishedBeforeInstall := true, insurerLicensedInCA := true, insurerBestsBOrHigher := false, policyMaintained := true, coverageCents := 10000000, coverageScopeAsRequired := true, carrierNoticeDays := 10, applicationHasRequiredInfo := true, withinFloorLoadLimit := true, onProperPedestalOrFrame := true, standardMethodsFollowed := true, writtenNoticeGiven := true, noticeHoursBefore := 24, meetsOwnerStructuralSpecs := true, meetsComponentSpecs := true} == false)

-- no frame (P11): weight must be on proper pedestal or frame
#guard (refusalProhibited {occupancyCertificateAfter1973 := true, otherwiseQualified := true, refusalSolelyBecauseOfWaterbed := true, insuranceFurnishedBeforeInstall := true, insurerLicensedInCA := true, insurerBestsBOrHigher := true, policyMaintained := true, coverageCents := 10000000, coverageScopeAsRequired := true, carrierNoticeDays := 10, applicationHasRequiredInfo := true, withinFloorLoadLimit := true, onProperPedestalOrFrame := false, standardMethodsFollowed := true, writtenNoticeGiven := true, noticeHoursBefore := 24, meetsOwnerStructuralSpecs := true, meetsComponentSpecs := true} == false)

-- component specs not met (P18): condition (e) fails
#guard (refusalProhibited {occupancyCertificateAfter1973 := true, otherwiseQualified := true, refusalSolelyBecauseOfWaterbed := true, insuranceFurnishedBeforeInstall := true, insurerLicensedInCA := true, insurerBestsBOrHigher := true, policyMaintained := true, coverageCents := 10000000, coverageScopeAsRequired := true, carrierNoticeDays := 10, applicationHasRequiredInfo := true, withinFloorLoadLimit := true, onProperPedestalOrFrame := true, standardMethodsFollowed := true, writtenNoticeGiven := true, noticeHoursBefore := 24, meetsOwnerStructuralSpecs := true, meetsComponentSpecs := false} == false)

-- defaults (P01): nothing met
#guard (refusalProhibited {} == false)

-- deposit half of 2000 dollars (P23): one-half of one month's rent
#guard (maxDepositIncreaseCents {monthlyRentCents := 200000} == 100000)

-- deposit half of 1234.56 (P23): 123456 / 2 = 61728
#guard (maxDepositIncreaseCents {monthlyRentCents := 123456} == 61728)

-- deposit zero rent (P23): half of zero
#guard (maxDepositIncreaseCents {monthlyRentCents := 0} == 0)

-- cure days ordinary (P21): three days
#guard (cureDays {} == 3)

-- cure days immediate danger (P21): immediate corrective action
#guard (cureDays {immediateDanger := true} == 0)

end CaliforniaLaw.CIV.S1940_5
