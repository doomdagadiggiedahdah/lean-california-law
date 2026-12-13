/-!
# Civil Code § 1942.4

Status: **passed**

## The law

Stats. 2003, Ch. 109, Sec. 1 (AB 647, 2003-04 session). In force from 2004-01-01.

**P01** (a) A landlord of a dwelling may not demand rent, collect rent, issue a notice of a rent increase, or issue a three-day notice to pay rent or quit pursuant to subdivision (2) of Section 1161 of the Code of Civil Procedure, if all of the following conditions exist prior to the landlord’s demand or notice:

**P02** (1) The dwelling substantially lacks any of the affirmative standard characteristics listed in Section 1941.1 or violates Section 17920.10 of the Health and Safety Code,
or is deemed and declared substandard as set forth in Section 17920.3 of the Health and Safety Code because conditions listed in that section exist to an extent that endangers the life, limb, health, property, safety, or welfare of the public or the occupants of the dwelling.

**P03** (2) A public officer or employee who is responsible for the enforcement of any housing law, after inspecting the premises, has notified the landlord or the landlord’s agent in writing of his or her obligations to abate the nuisance or repair the substandard conditions.

**P04** (3) The conditions have existed and have not been abated 35 days beyond the date of service of the notice specified in paragraph (2) and the delay is without good cause.

**P05** For purposes of this subdivision, service shall be complete at the time of deposit in the United States mail.

**P06** (4) The conditions were not caused by an act or omission of the tenant or lessee in violation of Section 1929 or 1941.2.

**P07** (b) (1) A landlord who violates this section is liable to the tenant or lessee for the actual damages sustained by the tenant or lessee and special damages of not less than one hundred dollars ($100) and not more than five thousand dollars ($5,000).

**P08** (2) The prevailing party shall be entitled to recovery of reasonable attorney’s fees and costs of the suit in an amount fixed by the court.

**P09** (c) Any court that awards damages under this section may also order the landlord to abate any nuisance at the rental dwelling and to repair any substandard conditions of the rental dwelling, as defined in Section 1941.1, which significantly or materially affect the health or safety of the occupants of
the rental dwelling and are uncorrected.

**P10** If the court orders repairs or corrections, or both, the court’s jurisdiction continues over the matter for the purpose of ensuring compliance.

**P11** (d) The tenant or lessee shall be under no obligation to undertake any other remedy prior to exercising his or her rights under this section.

**P12** (e) Any action under this section may be maintained in small claims court if the claim does not exceed the jurisdictional limit of that court.

**P13** (f) The remedy provided by this section may be utilized in addition to any other remedy provided by this chapter, the rental agreement, lease, or other applicable statutory or common law.

**P14** Nothing in this section shall require any landlord to comply with this section if he or she pursues his or her rights pursuant to Chapter 12.75 (commencing with Section
7060) of Division 7 of Title 1 of the Government Code.
-/

/-!
## Choices made where the text is open

- P04: "35 days beyond the date of service" is read as strictly more than 35 days (36 or more), as the header says.
- P01: landlordBarred does not require that a demand was actually made (the bar is a standing status); special damages require both the bar and a demand. Please confirm.
- P14: the Government Code 7060 exception is read as lifting the bar entirely.
- P07: "special damages not less than $100 and not more than $5,000" - the amount within the range is for the court; only the bounds are modelled. Actual damages are not part of either function.
- P02/P04: "and the delay is without good cause" is read as a separate required condition in addition to the conditions not being abated.
- landlordBarred when the landlord has not yet demanded rent or issued a notice: the landlord could be "barred" in advance, or the bar could apply only to an actual demand or notice.
-/

/-!
## Points a checker marked as unclear or missing

- P04 'have not been abated 35 days beyond the date of service'. The code requires daysSinceNoticeMailed > 35, so day 35 is not barred and day 36 is. Reading 'beyond' as strictly after day 35 is fair.
- actualDamagesCents is a field but no function uses it. This is not wrong, only incomplete coverage of P07.
-/

namespace CaliforniaLaw.CIV.S1942_4

/-- Facts about one dwelling, landlord demand and tenant. -/
structure Case where
  /-- The landlord demands or collects rent, issues a rent increase notice, or issues a three-day pay-or-quit notice (P01). -/
  landlordDemandsOrNotices : Bool := false
  /-- The dwelling substantially lacks an affirmative standard characteristic in Civil Code 1941.1, or violates Health and Safety Code 17920.10, or is substandard under HSC 17920.3 to an extent endangering life, limb, health, property, safety or welfare (P02). -/
  substandardCondition : Bool := false
  /-- A public officer or employee responsible for housing-law enforcement, after inspecting, notified the landlord or agent in writing of obligation to abate or repair (P03). -/
  inspectorWrittenNotice : Bool := false
  /-- Whole days from deposit of that notice in the U.S. mail (service is complete then) to the landlord's demand or notice (P04, P05). -/
  daysSinceNoticeMailed : Nat := 0
  /-- The conditions still had not been abated at the time of the demand (P04). -/
  conditionsNotAbated : Bool := false
  /-- The delay in abating was without good cause (P04). -/
  delayWithoutGoodCause : Bool := false
  /-- The conditions were caused by the tenant's act or omission in violation of Civil Code 1929 or 1941.2 (P06). -/
  causedByTenantViolation : Bool := false
  /-- The landlord is pursuing rights under Government Code Title 1 Division 7 Chapter 12.75 (commencing 7060) (P14). -/
  landlordPursuingGovCode7060 : Bool := false
  /-- Tenant's actual damages, in cents (P07). -/
  actualDamagesCents : Nat := 0
  deriving DecidableEq, Repr

/-- True if the landlord is barred from demanding or collecting rent, raising rent, or issuing a three-day notice under this section. Notice must be more than 35 days old (beyond 35 days) (P04). Does NOT cover remedies. -/
/- P01: "may not demand rent ... if all of the following conditions exist prior to the landlord's demand or notice"
   P02-P04, P06: substandard; written notice by officer; "35 days beyond the date of service" and "without good cause"; not caused by tenant.
   P05: "service shall be complete at the time of deposit in the United States mail" (days counted from mailing).
   P14: "Nothing in this section shall require any landlord to comply with this section if he or she pursues his or her rights pursuant to Chapter 12.75".
   Choice: the bar is a standing status, so it does not depend on whether a demand has actually been made; the demand field is used for liability below. -/
def landlordBarred (c : Case) : Bool :=
  c.substandardCondition && c.inspectorWrittenNotice
    && decide (c.daysSinceNoticeMailed > 35)
    && c.conditionsNotAbated && c.delayWithoutGoodCause
    && !c.causedByTenantViolation
    && !c.landlordPursuingGovCode7060

/-- Minimum special damages in cents the landlord is liable for if in violation ($100 = 10000), else 0 (P07). Does NOT include actual damages or fees. -/
/- P07: "A landlord who violates this section is liable ... special damages of not less than one hundred dollars ($100)". Violation = barred and demand made. -/
def specialDamagesMinCents (c : Case) : Nat :=
  if landlordBarred c && c.landlordDemandsOrNotices then 10000 else 0

/-- Maximum special damages in cents the landlord is liable for if in violation ($5,000 = 500000), else 0 (P07). Does NOT include actual damages or fees. -/
/- P07: "... and not more than five thousand dollars ($5,000)". -/
def specialDamagesMaxCents (c : Case) : Nat :=
  if landlordBarred c && c.landlordDemandsOrNotices then 500000 else 0

def base1942 : Case :=
  { landlordDemandsOrNotices := true, substandardCondition := true,
    inspectorWrittenNotice := true, daysSinceNoticeMailed := 36,
    conditionsNotAbated := true, delayWithoutGoodCause := true }

#guard landlordBarred base1942 == true
#guard landlordBarred { base1942 with daysSinceNoticeMailed := 35 } == false
#guard landlordBarred { base1942 with daysSinceNoticeMailed := 34 } == false
#guard landlordBarred { base1942 with daysSinceNoticeMailed := 36 } == true
#guard landlordBarred { base1942 with causedByTenantViolation := true } == false
#guard landlordBarred { base1942 with landlordPursuingGovCode7060 := true } == false
#guard landlordBarred { base1942 with delayWithoutGoodCause := false } == false
#guard landlordBarred { base1942 with inspectorWrittenNotice := false } == false
#guard specialDamagesMinCents base1942 == 10000
#guard specialDamagesMaxCents base1942 == 500000
#guard specialDamagesMinCents { base1942 with daysSinceNoticeMailed := 35 } == 0
#guard specialDamagesMaxCents { base1942 with landlordDemandsOrNotices := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions, 36 days (P01 P02 P03 P04 P05 P06): more than 35 days after mailing
#guard (landlordBarred {landlordDemandsOrNotices := true, substandardCondition := true, inspectorWrittenNotice := true, daysSinceNoticeMailed := 36, conditionsNotAbated := true, delayWithoutGoodCause := true} == true)

-- exactly 35 days (P04 P05): must be beyond 35 days
#guard (landlordBarred {landlordDemandsOrNotices := true, substandardCondition := true, inspectorWrittenNotice := true, daysSinceNoticeMailed := 35, conditionsNotAbated := true, delayWithoutGoodCause := true} == false)

-- 34 days (P04): under 35 days
#guard (landlordBarred {landlordDemandsOrNotices := true, substandardCondition := true, inspectorWrittenNotice := true, daysSinceNoticeMailed := 34, conditionsNotAbated := true, delayWithoutGoodCause := true} == false)

-- no substandard condition (P02): condition (1) required
#guard (landlordBarred {landlordDemandsOrNotices := true, substandardCondition := false, inspectorWrittenNotice := true, daysSinceNoticeMailed := 60, conditionsNotAbated := true, delayWithoutGoodCause := true} == false)

-- no inspector notice (P03): condition (2) required
#guard (landlordBarred {landlordDemandsOrNotices := true, substandardCondition := true, inspectorWrittenNotice := false, daysSinceNoticeMailed := 60, conditionsNotAbated := true, delayWithoutGoodCause := true} == false)

-- conditions abated (P04): must not have been abated
#guard (landlordBarred {landlordDemandsOrNotices := true, substandardCondition := true, inspectorWrittenNotice := true, daysSinceNoticeMailed := 60, conditionsNotAbated := false, delayWithoutGoodCause := true} == false)

-- delay with good cause (P04): delay must be without good cause
#guard (landlordBarred {landlordDemandsOrNotices := true, substandardCondition := true, inspectorWrittenNotice := true, daysSinceNoticeMailed := 60, conditionsNotAbated := true, delayWithoutGoodCause := false} == false)

-- tenant caused (P06): condition (4) fails
#guard (landlordBarred {landlordDemandsOrNotices := true, substandardCondition := true, inspectorWrittenNotice := true, daysSinceNoticeMailed := 60, conditionsNotAbated := true, delayWithoutGoodCause := true, causedByTenantViolation := true} == false)

-- landlord pursuing Gov Code 7060 (P14): not required to comply
#guard (landlordBarred {landlordDemandsOrNotices := true, substandardCondition := true, inspectorWrittenNotice := true, daysSinceNoticeMailed := 60, conditionsNotAbated := true, delayWithoutGoodCause := true, landlordPursuingGovCode7060 := true} == false)

-- special min when violating (P07): not less than $100
#guard (specialDamagesMinCents {landlordDemandsOrNotices := true, substandardCondition := true, inspectorWrittenNotice := true, daysSinceNoticeMailed := 36, conditionsNotAbated := true, delayWithoutGoodCause := true, actualDamagesCents := 250000} == 10000)

-- special max when violating (P07): not more than $5,000
#guard (specialDamagesMaxCents {landlordDemandsOrNotices := true, substandardCondition := true, inspectorWrittenNotice := true, daysSinceNoticeMailed := 36, conditionsNotAbated := true, delayWithoutGoodCause := true, actualDamagesCents := 250000} == 500000)

-- special min at 35 days (P04 P07): no violation
#guard (specialDamagesMinCents {landlordDemandsOrNotices := true, substandardCondition := true, inspectorWrittenNotice := true, daysSinceNoticeMailed := 35, conditionsNotAbated := true, delayWithoutGoodCause := true} == 0)

-- special max at 35 days (P04 P07): no violation
#guard (specialDamagesMaxCents {landlordDemandsOrNotices := true, substandardCondition := true, inspectorWrittenNotice := true, daysSinceNoticeMailed := 35, conditionsNotAbated := true, delayWithoutGoodCause := true} == 0)

-- special min, no demand (P01 P07): no demand or notice, so no violation
#guard (specialDamagesMinCents {landlordDemandsOrNotices := false, substandardCondition := true, inspectorWrittenNotice := true, daysSinceNoticeMailed := 60, conditionsNotAbated := true, delayWithoutGoodCause := true} == 0)

-- special max, no demand (P01 P07): no violation
#guard (specialDamagesMaxCents {landlordDemandsOrNotices := false, substandardCondition := true, inspectorWrittenNotice := true, daysSinceNoticeMailed := 60, conditionsNotAbated := true, delayWithoutGoodCause := true} == 0)

-- special max, tenant caused (P06 P07): no violation
#guard (specialDamagesMaxCents {landlordDemandsOrNotices := true, substandardCondition := true, inspectorWrittenNotice := true, daysSinceNoticeMailed := 60, conditionsNotAbated := true, delayWithoutGoodCause := true, causedByTenantViolation := true} == 0)

-- special min, Gov Code 7060 (P14 P07): not required to comply, so no violation
#guard (specialDamagesMinCents {landlordDemandsOrNotices := true, substandardCondition := true, inspectorWrittenNotice := true, daysSinceNoticeMailed := 60, conditionsNotAbated := true, delayWithoutGoodCause := true, landlordPursuingGovCode7060 := true} == 0)

-- special min, zero actual damages (P07): special damages minimum does not depend on actual damages
#guard (specialDamagesMinCents {landlordDemandsOrNotices := true, substandardCondition := true, inspectorWrittenNotice := true, daysSinceNoticeMailed := 100, conditionsNotAbated := true, delayWithoutGoodCause := true, actualDamagesCents := 0} == 10000)

end CaliforniaLaw.CIV.S1942_4
