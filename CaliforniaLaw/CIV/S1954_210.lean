/-!
# Civil Code § 1954.210

Status: **passed**

## The law

Stats. 2016, Ch. 623, Sec. 2 (SB 7, 2015-16 session). In force from 2018-01-01.

**P01** (a) If a tenant notifies the landlord of, or the landlord otherwise becomes aware of, a leak, a drip, a water fixture that does not shut off property, including, but not limited to, a toilet, a problem with a water-saving device, or other problem with the water system that causes constant or abnormally high water usage, or a submeter reading indicates constant or abnormal high water usage, the landlord shall have the condition investigated, and, if warranted,
rectify the condition.

**P02** (b) A tenant shall not remove any water fixtures or water-saving devices that have been installed by the landlord.

**P03** (c) If the condition is rectified more than 21 days after the tenant provides notice to the landlord or the landlord otherwise becomes aware of a leak, a drip, a water fixture that does not shut off properly, including, but not limited to, a toilet, a problem with a water-saving device, or other problem with the water system that causes constant or abnormally high water usage, or a submeter reading indicates constant or abnormally high water usage, pursuant to subdivision (a), the tenant’s volumetric usage for any month or months that include the period between 21 days after the initial investigation and the repair shall be deemed to be fifteen dollars ($15) or actual usage, whichever is less.

**P04** At the landlord’s option, if submeter readings are
available to determine the usage at a point prior to investigation and a point following repair, usage shall be deemed to be fifty cents ($0.50) per day for those days between the two submeter readings or actual usage, whichever is less.

**P05** (d) If the condition remains unrectified for 180 days after investigation, no further volumetric usage charges may be imposed until the condition is repaired.

**P06** (e) If, in order to comply with subdivision (a), the landlord has provided notice pursuant to Section 1954, and the tenant has failed to provide access to the dwelling unit, then the charges shall not be determined pursuant to subdivisions (c) and (d).

**P07** (f) If the local water purveyor notifies the landlord of constant or abnormally high water usage at the property, the landlord shall investigate and, if possible, rectify the
cause of the high water usage.
-/

/-!
## Choices made where the text is open

- P03 measures 21 days "after the tenant provides notice" in the first clause but the deemed-usage period runs "21 days after the initial investigation"; the two clocks differ. I followed the header (21 days from notice to repair, covered months flagged per month).
- P05 "unrectified for 180 days" read as more than 180 days (per the header), not 180 or more.
- P05 bars only months starting after day 180; a month straddling day 180 is not barred. Whether partial months are prorated is for a person.
- Does the P04 per-day alternative require the 21-day condition of P03? I made it replace the P03 cap, so it applies only when P03 applies.
- P04 alternative: I let non-covered months and barred months keep their own limit and only replaced the capped covered months.
- P06 refers to "subdivisions (c) and (d)"; I made all months simply actual usage when access was denied, including the P04 alternative.
- Starting clocks: P03 counts landlord awareness "otherwise" as a start; the header's day count already merges these. A person should confirm the purveyor notice (P07) is not a start.
- Whether the P04 per-day alternative may be used when the P03 21-day condition is not met.
- How the P04 per-day alternative combines with months barred under P05, and whether readings "following repair" can exist when the condition is not yet repaired.
- Whether the per-day figure replaces only covered months or also overlaps months outside the covered period.
-/

/-!
## Points a checker marked as unclear or missing

- if the landlord never investigates, neither the (c) cap nor the (d) bar applies, because both are measured from 'the initial investigation' / 'after investigation'. This follows the text literally, but it rewards a landlord who never investigates.
- 'remains unrectified for 180 days' is read as more than 180. With consistent facts, though, a month that begins after day 180 while the condition is still unrectified implies more than 180 days, so the boundary does not change any result.
- under the P04 daily method the code replaces only the covered months. A non-covered month that falls between the two submeter readings is still charged its actual usage, on top of the deemed amount for the readings period. Nothing in the facts says which months fall inside the readings window, so this possible double count cannot be tested.
- the P01 and P07 duties to investigate and rectify, and the P02 tenant prohibition, are not modelled.
-/

namespace CaliforniaLaw.CIV.S1954_210

/-- One billing month for the tenant's volumetric usage during or around the condition. -/
structure BillingMonth where
  /-- P03: the actual volumetric usage charge for this month, in cents. -/
  actualUsageCents : Nat := 0
  /-- P03: this month includes at least one day of the period from 21 days after the initial investigation until the repair (or until the question date if not yet repaired). -/
  includesCoveredPeriod : Bool := false
  /-- P05: this month begins after the 180th day after the investigation while the condition was still unrectified. A month that only partly follows day 180 is treated as false. -/
  startsAfterDay180 : Bool := false
  deriving DecidableEq, Repr

/-- Facts about one leak / high-water-usage condition in one dwelling unit with a submeter (CIV 1954.210). -/
structure Case where
  /-- P03: the condition has been repaired (rectified) at the question date. -/
  repaired : Bool := false
  /-- P03: days from the earliest of the tenant's notice, the landlord otherwise becoming aware by its own means, or a submeter reading indicating the condition, to the repair (or to the question date if not repaired). A notice from the water purveyor (P07) is NOT counted as a starting point. -/
  daysNoticeToRepairOrNow : Nat := 0
  /-- P03, P05: whether the landlord has made its initial investigation. If false, the 21-day period and the 180-day bar are not measured and neither the cap nor the bar applies. -/
  investigated : Bool := false
  /-- P03, P05: days from the landlord's initial investigation to the repair (or to the question date if not repaired); 0 if not investigated. -/
  daysInvestigationToRepairOrNow : Nat := 0
  /-- P03, P05: the tenant's billing months for the condition, each with its own actual usage. -/
  months : List BillingMonth := []
  /-- P04: the landlord chooses the per-day alternative (landlord's option). -/
  landlordElectsDailyMethod : Bool := false
  /-- P04: submeter readings exist both at a point before the investigation and a point after the repair. -/
  readingsBeforeAndAfterAvailable : Bool := false
  /-- P04: days between those two submeter readings. -/
  daysBetweenReadings : Nat := 0
  /-- P04: actual usage charge for the days between those two readings, in cents. -/
  actualUsageBetweenReadingsCents : Nat := 0
  /-- P06: the landlord gave notice under Section 1954 to enter and the tenant failed to provide access to the unit. -/
  tenantDeniedAccessAfterNotice : Bool := false
  deriving DecidableEq, Repr

-- Helpers.
-- P05: "If the condition remains unrectified for 180 days after investigation, no further
--   volumetric usage charges may be imposed until the condition is repaired."
-- P06: "the charges shall not be determined pursuant to subdivisions (c) and (d)" when the
--   tenant denied access after Section 1954 notice. "For 180 days" read as more than 180
--   (the header's reading).
def barred180 (c : Case) : Bool :=
  c.investigated && decide (c.daysInvestigationToRepairOrNow > 180) && !c.tenantDeniedAccessAfterNotice

-- P03: "If the condition is rectified more than 21 days after the tenant provides notice ..."
--   Applies only after investigation, with more than 21 days, and no denial of access (P06).
def p03Applies (c : Case) : Bool :=
  c.investigated && decide (c.daysNoticeToRepairOrNow > 21) && !c.tenantDeniedAccessAfterNotice

-- P03: "deemed to be fifteen dollars ($15) or actual usage, whichever is less" (1500 cents).
def monthCharge (c : Case) (m : BillingMonth) : Nat :=
  if m.startsAfterDay180 && barred180 c then 0
  else if m.includesCoveredPeriod && p03Applies c then min 1500 m.actualUsageCents
  else m.actualUsageCents

def coveredNotBarred (c : Case) (m : BillingMonth) : Bool :=
  p03Applies c && m.includesCoveredPeriod && !(m.startsAfterDay180 && barred180 c)

def sumNat (l : List Nat) : Nat := l.foldl (fun a b => a + b) 0

/-- Maximum total volumetric usage charge, in cents, that may be imposed across all the listed months (P03-P06). Each month's own limit: a month starting after day 180 is 0 when the P05 bar applies; a month that includes the covered period is limited to min(1500, its actual usage) when the P03 rule applies; any other month is its actual usage. Alternative (P04): if the landlord elects and readings are available, the sum of the capped covered months that are not barred is replaced by min(50 cents times daysBetweenReadings, actualUsageBetweenReadingsCents). P03 applies only if repaired, investigated, and more than 21 days from notice to repair; or if not repaired, investigated and more than 21 days since notice. If the tenant denied access (P06) or there was no investigation, every month is simply its actual usage. Does NOT cover the landlord's duty to investigate or the tenant's duty not to remove fixtures. -/
-- P03: "the tenant's volumetric usage for any month or months that include the period
--   between 21 days after the initial investigation and the repair shall be deemed to be
--   fifteen dollars ($15) or actual usage, whichever is less."
-- P04: "At the landlord's option, if submeter readings are available ... usage shall be
--   deemed to be fifty cents ($0.50) per day for those days between the two submeter
--   readings or actual usage, whichever is less."
-- Choice: the alternative is a replacement for the (c) cap, so it only matters when (c) applies.
def maxUsageChargeCents (c : Case) : Nat :=
  if p03Applies c && c.landlordElectsDailyMethod && c.readingsBeforeAndAfterAvailable then
    sumNat ((c.months.filter (fun m => !coveredNotBarred c m)).map (monthCharge c))
      + min (50 * c.daysBetweenReadings) c.actualUsageBetweenReadingsCents
  else
    sumNat (c.months.map (monthCharge c))

/-- Whether the P05 bar applies: investigated, the condition remained unrectified more than 180 days after the investigation (daysInvestigationToRepairOrNow more than 180), and the tenant did not deny access after notice (P06). It affects only months with startsAfterDay180. -/
-- P05: "no further volumetric usage charges may be imposed until the condition is repaired."
def chargesBarredAfter180Days (c : Case) : Bool := barred180 c

-- Tests
def mk (n : Nat) (ms : List BillingMonth) : Case :=
  { investigated := true, repaired := true, daysNoticeToRepairOrNow := n, months := ms }

def cov (a : Nat) : BillingMonth := { actualUsageCents := a, includesCoveredPeriod := true }

#guard maxUsageChargeCents (mk 22 [cov 3000]) == 1500
#guard maxUsageChargeCents (mk 21 [cov 3000]) == 3000
#guard maxUsageChargeCents (mk 22 [cov 1500]) == 1500
#guard maxUsageChargeCents (mk 22 [cov 1499]) == 1499
#guard maxUsageChargeCents (mk 22 [cov 1501]) == 1500
#guard maxUsageChargeCents (mk 22 [cov 3000, { actualUsageCents := 700 }]) == 2200
#guard maxUsageChargeCents { mk 40 [cov 3000] with investigated := false } == 3000
#guard maxUsageChargeCents { mk 40 [cov 3000] with tenantDeniedAccessAfterNotice := true } == 3000
#guard maxUsageChargeCents { mk 22 [cov 3000, { actualUsageCents := 900, startsAfterDay180 := true }] with daysInvestigationToRepairOrNow := 181 } == 1500
#guard maxUsageChargeCents { mk 22 [{ actualUsageCents := 900, startsAfterDay180 := true }] with daysInvestigationToRepairOrNow := 180 } == 900
#guard maxUsageChargeCents { mk 22 [cov 3000] with landlordElectsDailyMethod := true, readingsBeforeAndAfterAvailable := true, daysBetweenReadings := 10, actualUsageBetweenReadingsCents := 2000 } == 500
#guard maxUsageChargeCents { mk 22 [cov 3000] with landlordElectsDailyMethod := true, readingsBeforeAndAfterAvailable := true, daysBetweenReadings := 50, actualUsageBetweenReadingsCents := 2000 } == 2000
#guard maxUsageChargeCents { mk 22 [cov 3000] with landlordElectsDailyMethod := true, daysBetweenReadings := 10 } == 1500
#guard chargesBarredAfter180Days { mk 22 [] with daysInvestigationToRepairOrNow := 181 } == true
#guard chargesBarredAfter180Days { mk 22 [] with daysInvestigationToRepairOrNow := 180 } == false
#guard chargesBarredAfter180Days { mk 22 [] with daysInvestigationToRepairOrNow := 181, tenantDeniedAccessAfterNotice := true } == false
#guard chargesBarredAfter180Days { mk 22 [] with daysInvestigationToRepairOrNow := 181, investigated := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no investigation, actual usage charged (P03): cap needs an initial investigation
#guard (maxUsageChargeCents {repaired := true, daysNoticeToRepairOrNow := 40, months := [{actualUsageCents := 3000, includesCoveredPeriod := true}]} == 3000)

-- repaired 30 days after notice, $30 usage (P03): $15 or actual, whichever less
#guard (maxUsageChargeCents {repaired := true, daysNoticeToRepairOrNow := 30, investigated := true, daysInvestigationToRepairOrNow := 25, months := [{actualUsageCents := 3000, includesCoveredPeriod := true}]} == 1500)

-- repaired exactly 21 days after notice (P03): not more than 21 days
#guard (maxUsageChargeCents {repaired := true, daysNoticeToRepairOrNow := 21, investigated := true, daysInvestigationToRepairOrNow := 21, months := [{actualUsageCents := 3000, includesCoveredPeriod := true}]} == 3000)

-- repaired 22 days after notice (P03): more than 21 days
#guard (maxUsageChargeCents {repaired := true, daysNoticeToRepairOrNow := 22, investigated := true, daysInvestigationToRepairOrNow := 22, months := [{actualUsageCents := 3000, includesCoveredPeriod := true}]} == 1500)

-- actual usage below $15 (P03): actual is less
#guard (maxUsageChargeCents {repaired := true, daysNoticeToRepairOrNow := 30, investigated := true, daysInvestigationToRepairOrNow := 25, months := [{actualUsageCents := 1000, includesCoveredPeriod := true}]} == 1000)

-- actual usage exactly $15 (P03): equal
#guard (maxUsageChargeCents {repaired := true, daysNoticeToRepairOrNow := 30, investigated := true, daysInvestigationToRepairOrNow := 25, months := [{actualUsageCents := 1500, includesCoveredPeriod := true}]} == 1500)

-- covered and uncovered month (P03): 1500 + 3000
#guard (maxUsageChargeCents {repaired := true, daysNoticeToRepairOrNow := 30, investigated := true, daysInvestigationToRepairOrNow := 25, months := [{actualUsageCents := 3000, includesCoveredPeriod := true}, {actualUsageCents := 3000, includesCoveredPeriod := false}]} == 4500)

-- tenant denied access (P03 P06): not determined under (c)
#guard (maxUsageChargeCents {repaired := true, daysNoticeToRepairOrNow := 30, investigated := true, daysInvestigationToRepairOrNow := 25, tenantDeniedAccessAfterNotice := true, months := [{actualUsageCents := 3000, includesCoveredPeriod := true}]} == 3000)

-- not yet repaired, 30 days (P03): capped at $15
#guard (maxUsageChargeCents {repaired := false, daysNoticeToRepairOrNow := 30, investigated := true, daysInvestigationToRepairOrNow := 25, months := [{actualUsageCents := 3000, includesCoveredPeriod := true}]} == 1500)

-- unrectified 181 days, month after day 180 barred (P03 P05): 0 + 1500
#guard (maxUsageChargeCents {repaired := false, daysNoticeToRepairOrNow := 200, investigated := true, daysInvestigationToRepairOrNow := 181, months := [{actualUsageCents := 2000, includesCoveredPeriod := true, startsAfterDay180 := true}, {actualUsageCents := 3000, includesCoveredPeriod := true}]} == 1500)

-- unrectified exactly 180 days (P03 P05): 1500 + 1500, no bar
#guard (maxUsageChargeCents {repaired := false, daysNoticeToRepairOrNow := 200, investigated := true, daysInvestigationToRepairOrNow := 180, months := [{actualUsageCents := 2000, includesCoveredPeriod := true}, {actualUsageCents := 3000, includesCoveredPeriod := true}]} == 3000)

-- bar with access denied (P05 P06): neither (c) nor (d) applies
#guard (maxUsageChargeCents {repaired := false, daysNoticeToRepairOrNow := 200, investigated := true, daysInvestigationToRepairOrNow := 181, tenantDeniedAccessAfterNotice := true, months := [{actualUsageCents := 2000, includesCoveredPeriod := true, startsAfterDay180 := true}, {actualUsageCents := 3000, includesCoveredPeriod := true}]} == 5000)

-- bar applies at 181 days (P05): more than 180 days unrectified
#guard (chargesBarredAfter180Days {investigated := true, daysInvestigationToRepairOrNow := 181} == true)

-- bar not at 180 days (P05): not more than 180
#guard (chargesBarredAfter180Days {investigated := true, daysInvestigationToRepairOrNow := 180} == false)

-- bar, access denied (P05 P06): (d) does not apply
#guard (chargesBarredAfter180Days {investigated := true, daysInvestigationToRepairOrNow := 181, tenantDeniedAccessAfterNotice := true} == false)

-- bar, no investigation (P05): no investigation
#guard (chargesBarredAfter180Days {} == false)

-- bar, repaired at day 200 (P05): remained unrectified for over 180 days before repair
#guard (chargesBarredAfter180Days {repaired := true, investigated := true, daysInvestigationToRepairOrNow := 200} == true)

-- daily method, $0.50 x 20 days cheaper (P03 P04): min(1000, 2000) + 500
#guard (maxUsageChargeCents {repaired := true, daysNoticeToRepairOrNow := 30, investigated := true, daysInvestigationToRepairOrNow := 25, landlordElectsDailyMethod := true, readingsBeforeAndAfterAvailable := true, daysBetweenReadings := 20, actualUsageBetweenReadingsCents := 2000, months := [{actualUsageCents := 3000, includesCoveredPeriod := true}, {actualUsageCents := 500, includesCoveredPeriod := false}]} == 1500)

-- daily method, actual cheaper (P03 P04): min(1000, 800) + 500
#guard (maxUsageChargeCents {repaired := true, daysNoticeToRepairOrNow := 30, investigated := true, daysInvestigationToRepairOrNow := 25, landlordElectsDailyMethod := true, readingsBeforeAndAfterAvailable := true, daysBetweenReadings := 20, actualUsageBetweenReadingsCents := 800, months := [{actualUsageCents := 3000, includesCoveredPeriod := true}, {actualUsageCents := 500, includesCoveredPeriod := false}]} == 1300)

-- elects daily but no readings (P03 P04): 1500 + 500
#guard (maxUsageChargeCents {repaired := true, daysNoticeToRepairOrNow := 30, investigated := true, daysInvestigationToRepairOrNow := 25, landlordElectsDailyMethod := true, readingsBeforeAndAfterAvailable := false, daysBetweenReadings := 20, actualUsageBetweenReadingsCents := 800, months := [{actualUsageCents := 3000, includesCoveredPeriod := true}, {actualUsageCents := 500, includesCoveredPeriod := false}]} == 2000)

-- readings but landlord does not elect (P03 P04): landlord's option
#guard (maxUsageChargeCents {repaired := true, daysNoticeToRepairOrNow := 30, investigated := true, daysInvestigationToRepairOrNow := 25, landlordElectsDailyMethod := false, readingsBeforeAndAfterAvailable := true, daysBetweenReadings := 20, actualUsageBetweenReadingsCents := 800, months := [{actualUsageCents := 3000, includesCoveredPeriod := true}, {actualUsageCents := 500, includesCoveredPeriod := false}]} == 2000)

-- no months (P03): nothing to charge
#guard (maxUsageChargeCents {repaired := true, daysNoticeToRepairOrNow := 30, investigated := true, daysInvestigationToRepairOrNow := 25} == 0)

end CaliforniaLaw.CIV.S1954_210
