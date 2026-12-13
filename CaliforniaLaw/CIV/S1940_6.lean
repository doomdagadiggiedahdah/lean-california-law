/-!
# Civil Code § 1940.6

Status: **passed**

## The law

Stats. 2002, Ch. 285, Sec. 1 (SB 1576, 2001-02 session). In force from 2003-01-01.

**P01** (a) The owner of a residential dwelling unit or the owner’s agent who applies to any public agency for a permit to demolish that residential dwelling unit shall give written notice of that fact to:

**P02** (1) A prospective tenant prior to the occurrence of any of the following actions by the owner or the owner’s agent:

**P03** (A) Entering into a rental agreement with a prospective tenant.

**P04** (B) Requiring or accepting payment from the prospective tenant for an application screening fee, as provided in Section 1950.6.

**P05** (C) Requiring or accepting any other fees from a prospective tenant.

**P06** (D) Requiring or accepting any writings that would initiate a tenancy.

**P07** (2) A current tenant, including a tenant who has entered into a rental agreement but has not yet taken possession of the dwelling unit, prior to applying to the public agency for the permit to demolish that residential dwelling unit.

**P08** (b) The notice shall include the earliest possible approximate date on which the owner expects the demolition to occur and the approximate date on which the owner will terminate the tenancy.

**P09** However,
in no case may the demolition for which the owner or the owner’s agent has applied occur prior to the earliest possible approximate date noticed.

**P10** (c) If a landlord fails to comply with subdivision (a) or (b), a tenant may bring an action in a court of competent jurisdiction.

**P11** The remedies the court may order shall include, but are not limited to, the following:

**P12** (1) In the case of a prospective tenant who moved into a residential dwelling unit and was not informed as required by subdivision (a) or (b), the actual damages suffered, moving expenses, and a civil penalty not to exceed two thousand five hundred dollars ($2,500) to be paid by the landlord to the tenant.

**P13** (2) In the case of a current tenant who was not informed as required by subdivision (a) or (b), the actual damages suffered, and a civil penalty not to
exceed two thousand five hundred dollars ($2,500) to be paid by the landlord to the tenant.

**P14** (3) In any action brought pursuant to this section, the prevailing party shall be entitled to reasonable attorney’s fees.

**P15** (d) The remedies available under this section are cumulative to other remedies available under law.

**P16** (e) This section shall not be construed to preempt other laws regarding landlord obligations or disclosures, including, but not limited to, those arising pursuant to Chapter 12.75 (commencing with Section 7060) of Division 7 of Title 1 of the Government Code.

**P17** (f) For purposes of this section:

**P18** (1) “Residential dwelling unit” has the same meaning as that contained in Section
1940.

**P19** (2) “Public agency” has the same meaning as that contained in Section 21063 of the Public Resources Code.
-/

/-!
## Choices made where the text is open

- Is demolishing before the noticed date (P09) itself a failure to comply with subdivision (b), so the tenant can sue? I read it as yes.
- A prospective tenant who did not move in: the text lists remedies only for one who moved in, but remedies are "not limited to" the list. I allow damages plus the penalty, and no moving expenses. Please confirm.
- The $2,500 penalty is a maximum ("not to exceed"), so the function returns the most the court may order.
- The text does not say which notice timing applies to a person who is both prospective and later current; the header's tenantKind field decides.
- Whether the duty arises when the application is made only by the owner or agent: I treat the header field appliedForDemolitionPermit as covering both.
- A prospective tenant who did not move in: whether the civil penalty and actual damages are available (P12 covers only one who moved in; P11 says remedies are not limited to those listed).
- A prospective tenant where none of the P02 trigger actions has yet happened: whether a duty to notify has yet been broken.
-/

/-!
## Points a checker marked as unclear or missing

- P12 lists remedies only for a prospective tenant who moved in. The code gives a prospective tenant who never moved in actual damages plus a $2,500 penalty. Because P11 says 'include, but are not limited to', that is a defensible reading.
- when the only failure is demolishing before the noticed date (P09), the tenant was arguably 'informed as required', so the P12/P13 penalty may not apply. The code still adds the $2,500 penalty. P11's open-ended remedy list makes this a fair choice.
- attorney's fees to the prevailing party (P14), which can go to the landlord, and cumulative remedies (P15) are not modelled.
-/

namespace CaliforniaLaw.CIV.S1940_6

/-- Kind of tenant claiming (CIV 1940.6). -/
inductive TenantKind where
  /-- A prospective tenant who moved in (P12) or one who had not entered any agreement, as noted by the other fields (P02). -/
  | prospective
  /-- A current tenant, including one who has a rental agreement but has not yet taken possession (P07). -/
  | current
  deriving DecidableEq, Repr

/-- Facts for a landlord's duty to give notice of a demolition permit application (CIV 1940.6). -/
structure Case where
  /-- The unit is a residential dwelling unit as defined in Section 1940 (P18). -/
  isResidentialDwellingUnit : Bool := true
  /-- The owner or agent applied to a public agency (as defined in Pub. Res. Code 21063) for a permit to demolish the unit (P01). -/
  appliedForDemolitionPermit : Bool := false
  /-- Whether the claimant is a prospective or a current tenant (P02, P07). -/
  tenantKind : TenantKind := TenantKind.current
  /-- Written notice of the application was given (P01). -/
  writtenNoticeGiven : Bool := false
  /-- Prospective tenant: notice came before any of: entering a rental agreement, requiring/accepting a screening fee, any other fee, or any writing that would initiate a tenancy (P02). -/
  noticeBeforeProspectiveTrigger : Bool := false
  /-- Current tenant: notice came before applying to the public agency for the permit (P07). -/
  noticeBeforeApplying : Bool := false
  /-- The notice states the earliest possible approximate demolition date and the approximate date the tenancy will end (P08). -/
  noticeHasBothDates : Bool := false
  /-- The demolition occurred before the earliest approximate date noticed (P09). -/
  demolishedBeforeNoticedDate : Bool := false
  /-- The prospective tenant moved into the unit without being informed as required (P12). -/
  prospectiveMovedIn : Bool := false
  /-- Actual damages the tenant suffered, in cents (P12, P13). -/
  actualDamagesCents : Nat := 0
  /-- Moving expenses of the tenant, in cents (P12). -/
  movingExpensesCents : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: the notice came at the required time for this kind of tenant (P02-P07). -/
def noticeTimely (c : Case) : Bool :=
  match c.tenantKind with
  | TenantKind.prospective => c.noticeBeforeProspectiveTrigger
  | TenantKind.current => c.noticeBeforeApplying

/-- True when the landlord failed to comply with subdivision (a) or (b), so the tenant may sue. It does NOT cover other laws (P16). -/
/- (a) "The owner of a residential dwelling unit or the owner's agent who applies to any public agency
   for a permit to demolish ... shall give written notice of that fact to: (1) A prospective tenant
   prior to ... [the listed actions] (2) A current tenant ... prior to applying to the public agency"
   (b) "The notice shall include the earliest possible approximate date on which the owner expects the
   demolition to occur and the approximate date on which the owner will terminate the tenancy.
   However, in no case may the demolition ... occur prior to the earliest possible approximate date noticed."
   (c) "If a landlord fails to comply with subdivision (a) or (b), a tenant may bring an action"
   Reading: demolishing before the noticed date counts as failing (b). -/
def landlordViolated (c : Case) : Bool :=
  c.isResidentialDwellingUnit && c.appliedForDemolitionPermit &&
    !(c.writtenNoticeGiven && noticeTimely c && c.noticeHasBothDates && !c.demolishedBeforeNoticedDate)

/-- Maximum monetary recovery in cents the court may order for the tenant: actual damages, plus moving expenses only for a prospective tenant who moved in, plus a civil penalty of up to 250000 cents. Zero if no violation. It does NOT include attorney's fees to the prevailing party (P14) or other cumulative remedies (P15). -/
/- (c)(1) "In the case of a prospective tenant who moved into a residential dwelling unit and was not
   informed ..., the actual damages suffered, moving expenses, and a civil penalty not to exceed two
   thousand five hundred dollars ($2,500)"
   (c)(2) "In the case of a current tenant ..., the actual damages suffered, and a civil penalty not to
   exceed two thousand five hundred dollars ($2,500)"
   Reading: a prospective tenant who did not move in gets damages and penalty, no moving expenses. -/
def maxMonetaryRemedyCents (c : Case) : Nat :=
  if landlordViolated c then
    match c.tenantKind with
    | TenantKind.prospective =>
        c.actualDamagesCents + (if c.prospectiveMovedIn then c.movingExpensesCents else 0) + 250000
    | TenantKind.current => c.actualDamagesCents + 250000
  else 0

#guard landlordViolated {} = false
#guard landlordViolated { appliedForDemolitionPermit := true } = true
#guard landlordViolated { appliedForDemolitionPermit := true, writtenNoticeGiven := true, noticeBeforeApplying := true, noticeHasBothDates := true } = false
#guard landlordViolated { appliedForDemolitionPermit := true, writtenNoticeGiven := true, noticeBeforeApplying := false, noticeHasBothDates := true } = true
#guard landlordViolated { appliedForDemolitionPermit := true, writtenNoticeGiven := true, noticeBeforeApplying := true, noticeHasBothDates := false } = true
#guard landlordViolated { appliedForDemolitionPermit := true, writtenNoticeGiven := true, noticeBeforeApplying := true, noticeHasBothDates := true, demolishedBeforeNoticedDate := true } = true
#guard landlordViolated { tenantKind := TenantKind.prospective, appliedForDemolitionPermit := true, writtenNoticeGiven := true, noticeBeforeProspectiveTrigger := true, noticeHasBothDates := true } = false
#guard landlordViolated { tenantKind := TenantKind.prospective, appliedForDemolitionPermit := true, writtenNoticeGiven := true, noticeBeforeApplying := true, noticeHasBothDates := true } = true
#guard landlordViolated { isResidentialDwellingUnit := false, appliedForDemolitionPermit := true } = false
#guard maxMonetaryRemedyCents { tenantKind := TenantKind.prospective, appliedForDemolitionPermit := true, prospectiveMovedIn := true, actualDamagesCents := 1000, movingExpensesCents := 500 } = 251500
#guard maxMonetaryRemedyCents { tenantKind := TenantKind.prospective, appliedForDemolitionPermit := true, prospectiveMovedIn := false, actualDamagesCents := 1000, movingExpensesCents := 500 } = 251000
#guard maxMonetaryRemedyCents { appliedForDemolitionPermit := true, actualDamagesCents := 1000, movingExpensesCents := 500 } = 251000
#guard maxMonetaryRemedyCents { actualDamagesCents := 1000 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- current tenant no notice (P01 P07 P10): no written notice given
#guard (landlordViolated {appliedForDemolitionPermit := true, tenantKind := TenantKind.current} == true)

-- current tenant no notice remedy (P13): $1,000 damages + $2,500 penalty
#guard (maxMonetaryRemedyCents {appliedForDemolitionPermit := true, tenantKind := TenantKind.current, actualDamagesCents := 100000} == 350000)

-- current tenant full compliance (P01 P07 P08): timely notice with both dates
#guard (landlordViolated {appliedForDemolitionPermit := true, tenantKind := TenantKind.current, writtenNoticeGiven := true, noticeBeforeApplying := true, noticeHasBothDates := true} == false)

-- compliance remedy zero (P10): no violation
#guard (maxMonetaryRemedyCents {appliedForDemolitionPermit := true, tenantKind := TenantKind.current, writtenNoticeGiven := true, noticeBeforeApplying := true, noticeHasBothDates := true, actualDamagesCents := 100000} == 0)

-- current notice after applying (P07): notice must precede the application
#guard (landlordViolated {appliedForDemolitionPermit := true, tenantKind := TenantKind.current, writtenNoticeGiven := true, noticeBeforeApplying := false, noticeHasBothDates := true} == true)

-- current notice missing dates (P08): notice must include both dates
#guard (landlordViolated {appliedForDemolitionPermit := true, tenantKind := TenantKind.current, writtenNoticeGiven := true, noticeBeforeApplying := true, noticeHasBothDates := false} == true)

-- demolished before noticed date (P09): demolition may not occur before the noticed date (subdivision (b))
#guard (landlordViolated {appliedForDemolitionPermit := true, tenantKind := TenantKind.current, writtenNoticeGiven := true, noticeBeforeApplying := true, noticeHasBothDates := true, demolishedBeforeNoticedDate := true} == true)

-- no permit application (P01): duty arises only on applying for a demolition permit
#guard (landlordViolated {appliedForDemolitionPermit := false, tenantKind := TenantKind.current} == false)

-- not residential unit (P01 P18): only residential dwelling units
#guard (landlordViolated {isResidentialDwellingUnit := false, appliedForDemolitionPermit := true, tenantKind := TenantKind.current} == false)

-- prospective moved in, no notice (P02 P12): no notice given
#guard (landlordViolated {appliedForDemolitionPermit := true, tenantKind := TenantKind.prospective, prospectiveMovedIn := true} == true)

-- prospective moved in remedy (P12): $500 + $300 moving + $2,500 = $3,300
#guard (maxMonetaryRemedyCents {appliedForDemolitionPermit := true, tenantKind := TenantKind.prospective, prospectiveMovedIn := true, actualDamagesCents := 50000, movingExpensesCents := 30000} == 330000)

-- prospective notice after trigger (P02): notice must precede agreement/fees/writings
#guard (landlordViolated {appliedForDemolitionPermit := true, tenantKind := TenantKind.prospective, writtenNoticeGiven := true, noticeBeforeProspectiveTrigger := false, noticeHasBothDates := true, prospectiveMovedIn := true} == true)

-- prospective full compliance (P02 P08): timely notice with both dates
#guard (landlordViolated {appliedForDemolitionPermit := true, tenantKind := TenantKind.prospective, writtenNoticeGiven := true, noticeBeforeProspectiveTrigger := true, noticeHasBothDates := true} == false)

-- current tenant no moving expenses (P13): current tenant: damages plus penalty only
#guard (maxMonetaryRemedyCents {appliedForDemolitionPermit := true, tenantKind := TenantKind.current, actualDamagesCents := 0, movingExpensesCents := 30000} == 250000)

-- current tenant damages 1 cent (P13): 1 cent + $2,500 penalty
#guard (maxMonetaryRemedyCents {appliedForDemolitionPermit := true, tenantKind := TenantKind.current, actualDamagesCents := 1} == 250001)

-- prospective moved in no damages (P12): penalty up to $2,500
#guard (maxMonetaryRemedyCents {appliedForDemolitionPermit := true, tenantKind := TenantKind.prospective, prospectiveMovedIn := true} == 250000)

end CaliforniaLaw.CIV.S1940_6
