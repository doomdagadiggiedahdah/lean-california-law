/-!
# Vehicle Code § 22508.2

Status: **passed**

## The law

Stats. 2024, Ch. 858, Sec. 2 (SB 532, 2023-24 session). In force from 2025-01-01.

**P01** (a) A local authority in the City and County of San Francisco, City of Long Beach, or City of Santa Monica may require payment by a mobile device in a parking payment zone only if it meets both of the following requirements:

**P02** (1) Installs signs no more than 100 feet from any space where payment is required that clearly states that payment is required and how payments may be made.

**P03** (2) Adopts by ordinance or resolution an
accessible and equitable parking cash payment plan that does not utilize parking meters or payment centers in parking payment zones.

**P04** The plan shall provide reasonably accessible alternative means for payment of parking fees using cash.

**P05** The plan shall assess the feasibility of potential strategies, including, but not limited to, accepting cash payment for parking from a mailed invoice requested through the mobile payment system.

**P06** The local authority shall consult and work collaboratively with relevant local stakeholder organizations that may include, but are not limited to, racial equity, privacy protection, and economic justice groups, in developing the accessible and equitable parking cash payment plan.

**P07** The plan shall be approved by the local authority.

**P08** (b) A local authority in the City and County of San
Francisco, City of Long Beach, or City of Santa Monica that adopts an accessible and equitable parking cash payment plan and implements at least one mobile device parking payment zone pursuant to this section shall, on or before January 1 of the fourth year in which the first mobile device parking payment zone has been implemented, submit to its governing body and the transportation committees of the Legislature, consistent with Section 9795 of the Government Code, an evaluation report of the
impact of all mobile device parking payment zones implemented by the local authority on equity, accessibility, and costs.

**P09** The report shall evaluate the effectiveness, impact on privacy, impact on equity, impact on traffic outcomes, cost to implement, change in citations issued, and generation of revenue.

**P10** (c) A civil fine for parking in a parking payment zone that requires payment by mobile device and lacks a parking meter shall be one-half of the civil fine for failing to pay for parking in a metered zone.

**P11** This
subdivision shall not apply to a person who paid for parking but stayed in the spot beyond the period
for which the person paid.

**P12** (d) A local authority in the City and County of San Francisco, City of Long Beach, or City of Santa Monica may operate a mobile device parking payment zone authorized by this section for five years following the date of creation for each city and county, or city, of the first mobile device parking payment zone, or until January 1, 2033,
whichever is sooner.

**P13** (e) This section shall remain in effect only until January 1, 2033, and as of that date is repealed.
-/

/-!
## Choices made where the text is open

- Subdivision (d) five-year limit: I read it as ending on the fifth anniversary of the first zone's creation date (as-of date must be strictly before it). A court or the city could count differently.
- Does the (d) operating limit also stop a local authority from requiring payment under (a)? I kept them separate, as the header does: mayRequireMobilePayment only checks the (a) requirements and the 2025-2033 window.
- "Fourth year in which the first zone has been implemented": I took the header's reading, creation year plus 3, with the creation year as year one. I also treat "creation date" and "implementation" as the same date.
- The report duty (b) is modelled as arising once a plan has been adopted and a zone exists; it does not check that the plan was approved or that the zone was lawful under (a).
- "Only if" in (a) is read as requiring every listed element (signs, ordinance/resolution, no meters or payment centers, cash alternative, feasibility assessment, stakeholder consultation, approval). The text says "shall" for consultation and feasibility, not clearly conditions on the authority; I treated them as conditions.
- The (c) fine rule: I apply it whenever the facts say the space is in a mobile-only zone without a meter, without checking that the city is one of the three or that the section is in force. The header has no fact for that.
- Header: it has no fact for whether the sign distance applies to "any" versus "every" space beyond the single Boolean provided; I rely on that Boolean.
- Operating on the exact fifth anniversary of the first zone's creation: "for five years following the date of creation" may or may not include that day.
- Operating period when `asOf` is before the first zone's creation date: not addressed.
- Civil fine under (c) for a city other than the three named, or after the 2033 repeal: (c) does not name cities, and whether the function should gate on city/date is not settled.
- Report duty when a plan was adopted by ordinance but is missing other plan elements (P04-P07): whether "adopts an accessible and equitable parking cash payment plan" requires a fully compliant plan is not settled.
- Report duty for a zone first created on or after January 1, 2033 (section repealed) or due year beyond repeal: not addressed.
-/

/-!
## Points a checker marked as unclear or missing

- P10 — when the metered-zone fine is an odd number of cents, civilFineCents rounds the half down (9001 gives 4500). The section does not say how to round.
- P08 — 'January 1 of the fourth year in which the first ... zone has been implemented' is coded as the creation year + 3, counting the creation year as year one. This is a fair reading; creation year + 4 is another.
- P12 — 'five years following the date of creation' is coded as ending on the fifth anniversary (asOf must be strictly earlier). This is fair.
- P12 — mayOperateZone does not check that asOf is on or after the first zone's creation date or the section's start date. It returns true for dates before any zone existed, but nothing turns on that.
-/

namespace CaliforniaLaw.VEH.S22508_2

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2026. -/
  year : Nat := 2026
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month, 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- The local authority's city. P01 -/
inductive City where
  /-- City and County of San Francisco. P01 -/
  | sanFrancisco
  /-- City of Long Beach. P01 -/
  | longBeach
  /-- City of Santa Monica. P01 -/
  | santaMonica
  /-- Any other local authority; this section does not authorize it. P01 -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one local authority's mobile-device parking payment zone. -/
structure Case where
  /-- Which local authority is involved. P01 -/
  city : City := .other
  /-- The date as of which the question is asked. P12, P13 -/
  asOf : Date := {}
  /-- Every sign is no more than 100 feet from every space where payment is required (signs are posted that close to all such spaces). P02 -/
  signsWithin100FeetOfEverySpace : Bool := false
  /-- The signs clearly state that payment is required and how payments may be made. P02 -/
  signsStatePaymentRequiredAndHow : Bool := false
  /-- A cash payment plan was adopted by ordinance or resolution. P03 -/
  planAdoptedByOrdinanceOrResolution : Bool := false
  /-- The plan does not use parking meters or payment centers in parking payment zones. P03 -/
  planAvoidsMetersAndPaymentCenters : Bool := false
  /-- The plan provides reasonably accessible alternative means of paying parking fees using cash. P04 -/
  planProvidesAccessibleCashAlternative : Bool := false
  /-- The plan assesses the feasibility of potential strategies, including accepting cash for a mailed invoice requested through the mobile payment system. P05 -/
  planAssessesFeasibilityOfStrategies : Bool := false
  /-- The local authority consulted and worked collaboratively with relevant local stakeholder organizations in developing the plan. P06 -/
  consultedStakeholders : Bool := false
  /-- The plan was approved by the local authority. P07 -/
  planApprovedByLocalAuthority : Bool := false
  /-- Date the first mobile device parking payment zone was created/implemented by this local authority; none if none exists. P08, P12 -/
  firstZoneCreationDate : Option Date := none
  /-- The parking space is in a zone that requires payment by mobile device and has no parking meter. P10 -/
  inMobileOnlyZoneWithoutMeter : Bool := false
  /-- The civil fine, in cents, for failing to pay for parking in a metered zone. P10 -/
  meteredZoneFailToPayFineCents : Nat := 0
  /-- The person paid for parking but stayed beyond the paid period (overstay). P11 -/
  paidButOverstayed : Bool := false
  deriving DecidableEq, Repr

/-- Helper: strictly earlier date. -/
def dateLt (a b : Date) : Bool :=
  decide (a.year < b.year) ||
  (a.year == b.year && (decide (a.month < b.month) || (a.month == b.month && decide (a.day < b.day))))

/-- Helper: earlier or same date. -/
def dateLe (a b : Date) : Bool := !dateLt b a

/-- Helper: first day this section is in effect. -/
def startDate : Date := { year := 2025, month := 1, day := 1 }

/-- Helper: repeal date, January 1, 2033. -/
def repealDate : Date := { year := 2033, month := 1, day := 1 }

/-- Helper: the city is one of the three named cities. -/
def isNamedCity (c : Case) : Bool :=
  match c.city with
  | .other => false
  | _ => true

/-- True if, as of `asOf`, the local authority may require payment by mobile device in a parking payment zone under subdivision (a): the city is one of the three named, this section is in effect (2025-01-01 up to but not including 2033-01-01), the sign requirement (P02) is met, and the plan requirement (P03-P07) is met. Does NOT cover the operating period limit of (d), the report duty of (b), or fines. -/
-- (a) "may require payment by a mobile device in a parking payment zone only if it meets both of the following requirements:
-- (1) Installs signs no more than 100 feet from any space ... that clearly states that payment is required and how payments may be made.
-- (2) Adopts by ordinance or resolution an accessible and equitable parking cash payment plan that does not utilize parking meters or payment centers ...
-- The plan shall provide reasonably accessible alternative means ... using cash. The plan shall assess the feasibility ...
-- The local authority shall consult and work collaboratively with relevant local stakeholder organizations ... The plan shall be approved by the local authority."
-- (e) "This section shall remain in effect only until January 1, 2033, and as of that date is repealed."
-- Reading: "only if" is treated as necessary and sufficient; all listed items are required.
def mayRequireMobilePayment (c : Case) : Bool :=
  isNamedCity c &&
  (dateLe startDate c.asOf && dateLt c.asOf repealDate) &&
  (c.signsWithin100FeetOfEverySpace && c.signsStatePaymentRequiredAndHow) &&
  (c.planAdoptedByOrdinanceOrResolution && c.planAvoidsMetersAndPaymentCenters &&
    c.planProvidesAccessibleCashAlternative && c.planAssessesFeasibilityOfStrategies &&
    c.consultedStakeholders && c.planApprovedByLocalAuthority)

/-- True if, as of `asOf`, the local authority may still operate its mobile device parking payment zone under subdivision (d): the city is one of the three named, a first zone creation date exists, `asOf` is before five years after that date, and before 2033-01-01. Does NOT cover the (a) requirements. -/
-- (d) "may operate a mobile device parking payment zone authorized by this section for five years following the date of
-- creation ... of the first mobile device parking payment zone, or until January 1, 2033, whichever is sooner."
-- Reading: the limit is reached on the fifth anniversary (asOf must be strictly before it).
def mayOperateZone (c : Case) : Bool :=
  isNamedCity c &&
  (match c.firstZoneCreationDate with
   | none => false
   | some d =>
     dateLt c.asOf { year := d.year + 5, month := d.month, day := d.day } &&
     dateLt c.asOf repealDate)

/-- The civil fine in cents for parking in a mobile-device-only zone without a meter under subdivision (c): one-half of `meteredZoneFailToPayFineCents` (rounded down). None if subdivision (c) does not set the fine: not in such a zone, or the person paid but overstayed (P11). Does NOT cover other penalties. -/
-- (c) "A civil fine for parking in a parking payment zone that requires payment by mobile device and lacks a parking meter
-- shall be one-half of the civil fine for failing to pay for parking in a metered zone. This subdivision shall not apply
-- to a person who paid for parking but stayed in the spot beyond the period for which the person paid."
def civilFineCents (c : Case) : Option Nat :=
  if c.inMobileOnlyZoneWithoutMeter && !c.paidButOverstayed then
    some (c.meteredZoneFailToPayFineCents / 2)
  else none

/-- The calendar year by whose January 1 the evaluation report under subdivision (b) must be submitted: the year of the first zone's creation date plus 3 (that year counts as the first year). None if the duty does not arise: not one of the three cities, no plan adopted, or no zone implemented. Does NOT say what the report must contain. -/
-- (b) "A local authority ... that adopts an accessible and equitable parking cash payment plan and implements at least one
-- mobile device parking payment zone ... shall, on or before January 1 of the fourth year in which the first mobile device
-- parking payment zone has been implemented, submit ... an evaluation report"
def reportDueYear (c : Case) : Option Nat :=
  if isNamedCity c && c.planAdoptedByOrdinanceOrResolution then
    match c.firstZoneCreationDate with
    | none => none
    | some d => some (d.year + 3)
  else none

-- Tests
def okCase : Case :=
  { city := .sanFrancisco
    asOf := { year := 2025, month := 6, day := 1 }
    signsWithin100FeetOfEverySpace := true
    signsStatePaymentRequiredAndHow := true
    planAdoptedByOrdinanceOrResolution := true
    planAvoidsMetersAndPaymentCenters := true
    planProvidesAccessibleCashAlternative := true
    planAssessesFeasibilityOfStrategies := true
    consultedStakeholders := true
    planApprovedByLocalAuthority := true
    firstZoneCreationDate := some { year := 2025, month := 3, day := 1 }
    inMobileOnlyZoneWithoutMeter := true
    meteredZoneFailToPayFineCents := 9001 }

#guard mayRequireMobilePayment okCase == true
#guard mayRequireMobilePayment { okCase with asOf := { year := 2024, month := 12, day := 31 } } == false
#guard mayRequireMobilePayment { okCase with asOf := { year := 2025, month := 1, day := 1 } } == true
#guard mayRequireMobilePayment { okCase with asOf := { year := 2032, month := 12, day := 31 } } == true
#guard mayRequireMobilePayment { okCase with asOf := { year := 2033, month := 1, day := 1 } } == false
#guard mayRequireMobilePayment { okCase with city := .other } == false
#guard mayRequireMobilePayment { okCase with consultedStakeholders := false } == false
#guard mayRequireMobilePayment { okCase with signsWithin100FeetOfEverySpace := false } == false
#guard mayOperateZone { okCase with asOf := { year := 2030, month := 2, day := 28 } } == true
#guard mayOperateZone { okCase with asOf := { year := 2030, month := 3, day := 1 } } == false
#guard mayOperateZone { okCase with firstZoneCreationDate := some { year := 2030, month := 1, day := 1 }, asOf := { year := 2032, month := 12, day := 31 } } == true
#guard mayOperateZone { okCase with firstZoneCreationDate := some { year := 2030, month := 1, day := 1 }, asOf := { year := 2033, month := 1, day := 1 } } == false
#guard mayOperateZone { okCase with firstZoneCreationDate := none } == false
#guard civilFineCents okCase == some 4500
#guard civilFineCents { okCase with paidButOverstayed := true } == none
#guard civilFineCents { okCase with inMobileOnlyZoneWithoutMeter := false } == none
#guard reportDueYear okCase == some 2028
#guard reportDueYear { okCase with planAdoptedByOrdinanceOrResolution := false } == none
#guard reportDueYear { okCase with firstZoneCreationDate := none } == none
#guard reportDueYear { okCase with city := .other } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- SF all requirements met 2026 (P01 P02 P03 P04 P05 P06 P07): named city, signs and plan met
#guard (mayRequireMobilePayment {city := .sanFrancisco, asOf := {year := 2026, month := 6, day := 1}, signsWithin100FeetOfEverySpace := true, signsStatePaymentRequiredAndHow := true, planAdoptedByOrdinanceOrResolution := true, planAvoidsMetersAndPaymentCenters := true, planProvidesAccessibleCashAlternative := true, planAssessesFeasibilityOfStrategies := true, consultedStakeholders := true, planApprovedByLocalAuthority := true} == true)

-- other city all met (P01): only three named cities
#guard (mayRequireMobilePayment {city := .other, asOf := {year := 2026, month := 6, day := 1}, signsWithin100FeetOfEverySpace := true, signsStatePaymentRequiredAndHow := true, planAdoptedByOrdinanceOrResolution := true, planAvoidsMetersAndPaymentCenters := true, planProvidesAccessibleCashAlternative := true, planAssessesFeasibilityOfStrategies := true, consultedStakeholders := true, planApprovedByLocalAuthority := true} == false)

-- Santa Monica on repeal date 2033-01-01 (P01 P13): repealed as of Jan 1 2033
#guard (mayRequireMobilePayment {city := .santaMonica, asOf := {year := 2033, month := 1, day := 1}, signsWithin100FeetOfEverySpace := true, signsStatePaymentRequiredAndHow := true, planAdoptedByOrdinanceOrResolution := true, planAvoidsMetersAndPaymentCenters := true, planProvidesAccessibleCashAlternative := true, planAssessesFeasibilityOfStrategies := true, consultedStakeholders := true, planApprovedByLocalAuthority := true} == false)

-- Santa Monica day before repeal (P01 P13): still in effect
#guard (mayRequireMobilePayment {city := .santaMonica, asOf := {year := 2032, month := 12, day := 31}, signsWithin100FeetOfEverySpace := true, signsStatePaymentRequiredAndHow := true, planAdoptedByOrdinanceOrResolution := true, planAvoidsMetersAndPaymentCenters := true, planProvidesAccessibleCashAlternative := true, planAssessesFeasibilityOfStrategies := true, consultedStakeholders := true, planApprovedByLocalAuthority := true} == true)

-- SF signs not within 100 feet (P02): signs must be no more than 100 feet away
#guard (mayRequireMobilePayment {city := .sanFrancisco, asOf := {year := 2026, month := 6, day := 1}, signsWithin100FeetOfEverySpace := false, signsStatePaymentRequiredAndHow := true, planAdoptedByOrdinanceOrResolution := true, planAvoidsMetersAndPaymentCenters := true, planProvidesAccessibleCashAlternative := true, planAssessesFeasibilityOfStrategies := true, consultedStakeholders := true, planApprovedByLocalAuthority := true} == false)

-- SF signs don't say how to pay (P02): signs must state requirement and how
#guard (mayRequireMobilePayment {city := .sanFrancisco, asOf := {year := 2026, month := 6, day := 1}, signsWithin100FeetOfEverySpace := true, signsStatePaymentRequiredAndHow := false, planAdoptedByOrdinanceOrResolution := true, planAvoidsMetersAndPaymentCenters := true, planProvidesAccessibleCashAlternative := true, planAssessesFeasibilityOfStrategies := true, consultedStakeholders := true, planApprovedByLocalAuthority := true} == false)

-- SF plan not adopted (P03): plan must be adopted by ordinance or resolution
#guard (mayRequireMobilePayment {city := .sanFrancisco, asOf := {year := 2026, month := 6, day := 1}, signsWithin100FeetOfEverySpace := true, signsStatePaymentRequiredAndHow := true, planAdoptedByOrdinanceOrResolution := false, planAvoidsMetersAndPaymentCenters := true, planProvidesAccessibleCashAlternative := true, planAssessesFeasibilityOfStrategies := true, consultedStakeholders := true, planApprovedByLocalAuthority := true} == false)

-- SF plan lacks cash alternative (P04): plan shall provide cash alternative
#guard (mayRequireMobilePayment {city := .sanFrancisco, asOf := {year := 2026, month := 6, day := 1}, signsWithin100FeetOfEverySpace := true, signsStatePaymentRequiredAndHow := true, planAdoptedByOrdinanceOrResolution := true, planAvoidsMetersAndPaymentCenters := true, planProvidesAccessibleCashAlternative := false, planAssessesFeasibilityOfStrategies := true, consultedStakeholders := true, planApprovedByLocalAuthority := true} == false)

-- SF no stakeholder consultation (P06): shall consult stakeholders
#guard (mayRequireMobilePayment {city := .sanFrancisco, asOf := {year := 2026, month := 6, day := 1}, signsWithin100FeetOfEverySpace := true, signsStatePaymentRequiredAndHow := true, planAdoptedByOrdinanceOrResolution := true, planAvoidsMetersAndPaymentCenters := true, planProvidesAccessibleCashAlternative := true, planAssessesFeasibilityOfStrategies := true, consultedStakeholders := false, planApprovedByLocalAuthority := true} == false)

-- operate: SF day before 5-year anniversary (P12): within five years of creation
#guard (mayOperateZone {city := .sanFrancisco, asOf := {year := 2031, month := 2, day := 28}, firstZoneCreationDate := some {year := 2026, month := 3, day := 1}} == true)

-- operate: SF day after 5-year anniversary (P12): five years have passed
#guard (mayOperateZone {city := .sanFrancisco, asOf := {year := 2031, month := 3, day := 2}, firstZoneCreationDate := some {year := 2026, month := 3, day := 1}} == false)

-- operate: 2033 cap reached first (P12): until Jan 1 2033 whichever sooner
#guard (mayOperateZone {city := .longBeach, asOf := {year := 2033, month := 1, day := 1}, firstZoneCreationDate := some {year := 2029, month := 6, day := 1}} == false)

-- operate: day before 2033 cap (P12): before both limits
#guard (mayOperateZone {city := .longBeach, asOf := {year := 2032, month := 12, day := 31}, firstZoneCreationDate := some {year := 2029, month := 6, day := 1}} == true)

-- operate: no zone (P12): no zone created
#guard (mayOperateZone {city := .sanFrancisco, asOf := {year := 2027, month := 1, day := 1}, firstZoneCreationDate := none} == false)

-- operate: other city (P12): only named cities
#guard (mayOperateZone {city := .other, asOf := {year := 2027, month := 1, day := 1}, firstZoneCreationDate := some {year := 2026, month := 3, day := 1}} == false)

-- fine half of metered fine (P10): one-half
#guard (civilFineCents {city := .sanFrancisco, asOf := {year := 2026, month := 6, day := 1}, inMobileOnlyZoneWithoutMeter := true, meteredZoneFailToPayFineCents := 10000} == some 5000)

-- fine odd cents rounds down (P10): half, rounded down per header
#guard (civilFineCents {city := .sanFrancisco, asOf := {year := 2026, month := 6, day := 1}, inMobileOnlyZoneWithoutMeter := true, meteredZoneFailToPayFineCents := 5001} == some 2500)

-- fine overstay excluded (P11): subdivision not applicable to overstay
#guard (civilFineCents {city := .sanFrancisco, asOf := {year := 2026, month := 6, day := 1}, inMobileOnlyZoneWithoutMeter := true, meteredZoneFailToPayFineCents := 10000, paidButOverstayed := true} == (none : Option Nat))

-- fine not in mobile-only zone (P10): only such zones
#guard (civilFineCents {city := .sanFrancisco, asOf := {year := 2026, month := 6, day := 1}, inMobileOnlyZoneWithoutMeter := false, meteredZoneFailToPayFineCents := 10000} == (none : Option Nat))

-- report due: SF first zone 2026 (P08): fourth year counting 2026 as first: 2029
#guard (reportDueYear {city := .sanFrancisco, planAdoptedByOrdinanceOrResolution := true, planAvoidsMetersAndPaymentCenters := true, planProvidesAccessibleCashAlternative := true, planAssessesFeasibilityOfStrategies := true, consultedStakeholders := true, planApprovedByLocalAuthority := true, firstZoneCreationDate := some {year := 2026, month := 3, day := 1}} == some 2029)

-- report due: Long Beach zone Dec 31 2025 (P08): 2025 is first year, fourth is 2028
#guard (reportDueYear {city := .longBeach, planAdoptedByOrdinanceOrResolution := true, planAvoidsMetersAndPaymentCenters := true, planProvidesAccessibleCashAlternative := true, planAssessesFeasibilityOfStrategies := true, consultedStakeholders := true, planApprovedByLocalAuthority := true, firstZoneCreationDate := some {year := 2025, month := 12, day := 31}} == some 2028)

-- report: no zone (P08): no zone implemented
#guard (reportDueYear {city := .sanFrancisco, planAdoptedByOrdinanceOrResolution := true, planAvoidsMetersAndPaymentCenters := true, planProvidesAccessibleCashAlternative := true, planAssessesFeasibilityOfStrategies := true, consultedStakeholders := true, planApprovedByLocalAuthority := true, firstZoneCreationDate := none} == (none : Option Nat))

-- report: no plan (P08): no plan adopted
#guard (reportDueYear {city := .santaMonica, firstZoneCreationDate := some {year := 2026, month := 3, day := 1}} == (none : Option Nat))

-- report: other city (P08): only named cities
#guard (reportDueYear {city := .other, planAdoptedByOrdinanceOrResolution := true, planAvoidsMetersAndPaymentCenters := true, planProvidesAccessibleCashAlternative := true, planAssessesFeasibilityOfStrategies := true, consultedStakeholders := true, planApprovedByLocalAuthority := true, firstZoneCreationDate := some {year := 2026, month := 3, day := 1}} == (none : Option Nat))

end CaliforniaLaw.VEH.S22508_2
