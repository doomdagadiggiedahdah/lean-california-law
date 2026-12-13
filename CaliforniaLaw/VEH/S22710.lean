/-!
# Vehicle Code § 22710

Status: **passed**

## The law

Stats. 2007, Ch. 389, Sec. 2 (AB 468, 2007-08 session). In force from 2008-01-01.

**P01** (a) A service authority for the abatement of abandoned vehicles may be established, and a one dollar ($1) vehicle registration fee imposed, in a county if the board of supervisors of the county, by a two-thirds vote, and a majority of the cities having a majority of the incorporated population within the county have adopted resolutions providing for the establishment of the authority and imposition of the fee.

**P02** The membership of the authority shall be determined by concurrence of the board of supervisors and a majority vote of the majority of
the cities within the county having a majority of the incorporated population.

**P03** (b) The authority may contract and may undertake any act convenient or necessary to carry out a law relating to the authority.

**P04** The authority shall be staffed by existing personnel of the city, county, or county transportation commission.

**P05** (c) (1) Notwithstanding any other provision of law, a service authority may adopt an ordinance establishing procedures for the abatement, removal, and disposal, as a public nuisance, of an abandoned, wrecked, dismantled, or inoperative vehicle or part of the vehicle from private or public property; and for the recovery, pursuant to Section 25845 or 38773.5 of the Government Code, or assumption by the service authority, of costs associated with the enforcement of the ordinance.

**P06** Cost recovery shall only be undertaken by an entity that may be a county
or city or the department, pursuant to contract with the service authority as provided in this section.

**P07** (2) (A) The money received by an authority pursuant to Section 9250.7 and this section shall be used only for the abatement, removal, or the disposal as a public nuisance of any abandoned, wrecked, dismantled, or inoperative vehicle or part of the vehicle from private or public property.

**P08** The money received shall not be used to offset the costs of vehicles towed under authorities other than an ordinance adopted pursuant to paragraph (1) or when costs are recovered under Section 22850.5.

**P09** (B) The money received by a service authority pursuant to Section 9250.7 and this section that are unexpended in a fiscal year may be carried forward by the service authority for the abandoned vehicle abatement program in the following fiscal year as agreed upon by the
service authority and its member agencies.

**P10** (d) (1) An abandoned vehicle abatement program and plan of a service authority shall be implemented only with the approval of the county and a majority of the cities having a majority of the incorporated population.

**P11** (2) (A) The department shall provide guidelines for an abandoned vehicle abatement program.

**P12** An authority’s abandoned vehicle abatement plan and program shall be consistent with those guidelines, and shall provide for, but not be limited to, an estimate of the number of abandoned vehicles, a disposal and enforcement strategy including contractual agreements, and appropriate fiscal controls.

**P13** (B) The department’s guidelines provided pursuant to this paragraph shall include, but not be limited to, requiring each service
authority receiving funds from the Abandoned Vehicle Trust Fund to report to the Controller on an annual basis pursuant to subdivision (c) of Section 9250.7, in a manner prescribed by the department, and pursuant to an approved abandoned vehicle abatement program.

**P14** (C) A service authority may carry out an abandoned vehicle abatement from a public property after providing a notice as specified by the local ordinance adopted pursuant to Section 22660 of the jurisdiction in which the abandoned vehicle is located and that notice has expired.

**P15** (3) After a plan has been approved pursuant to paragraph (1), the service authority shall, not later than August 1 of the year in which the plan was approved, submit it to the department for review, and the department shall, not later than October 1 of that same year, either approve the plan as submitted or make recommendations for revision.

**P16** After
the plan has received the department’s approval as being consistent with the department’s guidelines, the service authority shall submit it to the Controller.

**P17** (4) Except as provided in subdivision (e), the Controller shall not make an allocation for a fiscal year, commencing on July 1 following the Controller’s determination to suspend a service authority when a service authority has failed to comply with the provisions set forth in Section 9250.7.

**P18** (5) A governmental agency shall not receive funds from a service authority for the abatement of abandoned vehicles pursuant to an approved abandoned vehicle abatement program unless the governmental agency has submitted an annual report to the service authority stating the manner in which the funds were expended, and the number of vehicles abated.

**P19** The governmental agency shall receive that percentage of the total funds collected by the
service authority that is equal to its share of the formula calculated pursuant to paragraph (6).

**P20** (6) Each service authority shall calculate a formula for apportioning funds to each governmental agency that receives funds from the service authority and submit that formula to the Controller with the annual report required pursuant to paragraph (2).

**P21** The formula shall apportion 50 percent of the funds received by the service authority to a governmental agency based on the percentage of vehicles abated by that governmental agency of the total number of abandoned vehicles abated by all member agencies, and 50 percent based on population and geographic area, as determined by the service authority.

**P22** When the formula is first submitted to the Controller, and each time the formula is revised thereafter, the service authority shall include a detailed explanation of how the service authority determined the apportionment between per capita abatements and
service area.

**P23** (7) Notwithstanding any other provision of this subdivision, the Controller may allocate to the service authority in the County of Humboldt the net amount of the abandoned vehicle abatement funds received from the fee imposed by that authority, as described in subdivision (b) of Section 9250.7, for calendar years 2000 and 2001.

**P24** (e) A plan that has been submitted to the Controller pursuant to subdivision (d) may be revised pursuant to the procedure prescribed in that subdivision, including compliance with any dates described therein for submission to the department and the Controller, respectively, in the year in which the revisions are proposed by the service authority.

**P25** Compliance with that procedure shall only be required if the revisions are substantial.

**P26** (f) For purposes of this section, “abandoned
vehicle abatement” means the removal of a vehicle from public or private property by towing or any other means after the vehicle has been marked as abandoned by an official of a governmental agency that is a member of the service authority.

**P27** (g) A service authority shall cease to exist on the date that all revenues received by the authority pursuant to this section and Section 9250.7 have been expended.

**P28** (h) In the event of a conflict with other provisions of law, this section shall govern the disbursement of money collected pursuant to this section and from the Abandoned Vehicle Trust Fund for the implementation of the abandoned vehicle abatement program.
-/

/-!
## Choices made where the text is open

- "Two-thirds vote" is read as in-favor votes at least two-thirds of all seats (not of members present); an empty board (0 seats) is treated as not satisfying it.
- "A majority of the cities having a majority of the incorporated population" is ambiguous (majority of all cities versus majority of the cities making up most of the population); it is one yes/no field per the header.
- Rounding in the 50/50 formula: the vehicle part (agency vehicles / all vehicles) is rounded down in basis points after weighting 50%, and the population part is also rounded down; the text only says what is rounded under the header, so exact rounding is a choice. When no vehicles were abated by anyone the vehicle part is treated as 0 rather than redistributing the 50%.
- P19 says the agency receives the formula percentage of total funds; whether the population/area shares of all agencies must sum to 100% is not checked.
- P20 refers to the annual report "required pursuant to paragraph (2)" while the report is in paragraph (2)(B)/(5); not modelled.
- P01's authority also needs to be established before apportioning funds; agencyShareBp does not check it.
- When total vehicles abated by all agencies is 0, the vehicle-based share is undefined.
- When halving the vehicle share or the population share gives a fraction, it is unclear whether rounding is applied before or after halving and adding.
- A board of supervisors with 0 seats: whether a two-thirds vote can be met.
- Whether "two-thirds vote" means two-thirds of all seats or of members present and voting (the header supplies total seats).
-/

/-!
## Points a checker marked as unclear or missing

- 'two-thirds vote' (P01) is read as two-thirds of all board seats, not two-thirds of those voting. That is a fair reading.
- When no member agency abated any vehicle, the code sets the vehicle-based 50% to 0, so that half of the funds goes to nobody. The section does not cover this case.
- 'by a two-thirds vote' is measured against all board seats rather than members present and voting; that is a fair reading.
- when no member agency abated any vehicles, the code gives the vehicle half a 0 share (so half the fund goes unapportioned). The text doesn't address a zero denominator.
- agencyShareBp rounds the vehicle share down before averaging, so it can be up to 1 basis point off the exact share; agencyFundsCents uses the exact share.
- the 'majority of the cities having a majority of the incorporated population' test (P01, P10) is one supplied boolean; city counts and populations are not computed.
- P10 plan approval, P15/P16 the department and Controller deadlines, P17 the suspension, P24/P25 revisions, P27 termination, and P07/P08 use-of-funds limits are not modeled.
-/

namespace CaliforniaLaw.VEH.S22710

/-- Facts about a county's abandoned vehicle abatement service authority (VEH 22710). -/
structure Case where
  /-- Number of board of supervisors members voting for the establishment resolution (P01). -/
  supervisorsInFavor : Nat := 0
  /-- Total number of seats on the board of supervisors (P01). -/
  supervisorsTotal : Nat := 0
  /-- A majority of the cities having a majority of the incorporated population in the county adopted resolutions for the authority and fee (P01). -/
  citiesMajorityWithMajorityPopulationAdopted : Bool := false
  /-- Total funds collected by the service authority to be apportioned, in cents (P19). -/
  totalFundsCents : Nat := 0
  /-- The governmental agency has submitted an annual report to the authority stating how funds were spent and the number of vehicles abated (P18). -/
  agencySubmittedAnnualReport : Bool := false
  /-- Vehicles abated by this agency (P21). -/
  agencyVehiclesAbated : Nat := 0
  /-- Vehicles abated by all member agencies together (P21). -/
  allAgenciesVehiclesAbated : Nat := 0
  /-- The agency's share by population and geographic area as determined by the authority, in basis points (10000 = 100%) (P21). -/
  agencyPopulationAreaShareBp : Nat := 0
  deriving DecidableEq, Repr

/-- Whether an authority may be established and the $1 registration fee imposed in the county (P01): the board voted by at least two-thirds and a majority of cities with a majority of incorporated population adopted resolutions. Does NOT cover membership. -/
-- P01: "if the board of supervisors of the county, by a two-thirds vote, and a majority of the cities having a majority of the incorporated population within the county have adopted resolutions"
-- Reading: two-thirds of all board seats (exactly two-thirds suffices); an empty board cannot vote.
def authorityMayBeEstablished (c : Case) : Bool :=
  decide (0 < c.supervisorsTotal)
  && decide (2 * c.supervisorsTotal ≤ 3 * c.supervisorsInFavor)
  && c.citiesMajorityWithMajorityPopulationAdopted

/-- Helper: the agency's share of vehicles abated in basis points, rounded down. -/
def vehicleShareBp (c : Case) : Nat :=
  if c.allAgenciesVehiclesAbated = 0 then 0
  else c.agencyVehiclesAbated * 10000 / c.allAgenciesVehiclesAbated

/-- The agency's share of the authority's funds, in basis points (10000 = 100%) (P19, P21): 50% weighted by its share of vehicles abated (rounded down) plus 50% weighted by its population and area share; 0 if the agency has not submitted its annual report (P18). Does NOT cover the dollar amount. -/
-- P21: "The formula shall apportion 50 percent of the funds ... based on the percentage of vehicles abated by that governmental agency of the total number ..., and 50 percent based on population and geographic area"
-- P18: "shall not receive funds ... unless the governmental agency has submitted an annual report"
-- Reading: (vehicle bp + population bp) / 2, rounded down once at the end.
def agencyShareBp (c : Case) : Nat :=
  if c.agencySubmittedAnnualReport then
    (vehicleShareBp c + c.agencyPopulationAreaShareBp) / 2
  else 0

/-- The agency's allocation in cents (P19): total funds times its share, rounded down; 0 if no annual report was submitted. -/
-- P19: "The governmental agency shall receive that percentage of the total funds collected by the service authority that is equal to its share of the formula"
-- Computed from the exact share (not the rounded basis points): share = A/all * 1/2 + pop/10000 * 1/2.
def agencyFundsCents (c : Case) : Nat :=
  if !c.agencySubmittedAnnualReport then 0
  else if c.allAgenciesVehiclesAbated = 0 then
    c.totalFundsCents * c.agencyPopulationAreaShareBp / 20000
  else
    c.totalFundsCents
      * (c.agencyVehiclesAbated * 10000
         + c.agencyPopulationAreaShareBp * c.allAgenciesVehiclesAbated)
      / (20000 * c.allAgenciesVehiclesAbated)

def shareCase : Case :=
  { agencySubmittedAnnualReport := true, agencyVehiclesAbated := 1
    allAgenciesVehiclesAbated := 4, agencyPopulationAreaShareBp := 1000
    totalFundsCents := 100000 }

#guard authorityMayBeEstablished { supervisorsInFavor := 2, supervisorsTotal := 3, citiesMajorityWithMajorityPopulationAdopted := true } == true
#guard authorityMayBeEstablished { supervisorsInFavor := 1, supervisorsTotal := 3, citiesMajorityWithMajorityPopulationAdopted := true } == false
#guard authorityMayBeEstablished { supervisorsInFavor := 6, supervisorsTotal := 9, citiesMajorityWithMajorityPopulationAdopted := true } == true
#guard authorityMayBeEstablished { supervisorsInFavor := 5, supervisorsTotal := 9, citiesMajorityWithMajorityPopulationAdopted := true } == false
#guard authorityMayBeEstablished { supervisorsInFavor := 3, supervisorsTotal := 3 } == false
#guard authorityMayBeEstablished { citiesMajorityWithMajorityPopulationAdopted := true } == false
#guard agencyFundsCents { totalFundsCents := 100000000, agencySubmittedAnnualReport := true, agencyVehiclesAbated := 1, allAgenciesVehiclesAbated := 3 } == 16666666
#guard agencyFundsCents { shareCase with allAgenciesVehiclesAbated := 0 } == 5000
#guard agencyShareBp shareCase == 1750
#guard agencyFundsCents shareCase == 17500
#guard agencyShareBp { shareCase with agencySubmittedAnnualReport := false } == 0
#guard agencyFundsCents { shareCase with agencySubmittedAnnualReport := false } == 0
#guard agencyShareBp { shareCase with allAgenciesVehiclesAbated := 0 } == 500
#guard agencyShareBp { shareCase with agencyVehiclesAbated := 3, allAgenciesVehiclesAbated := 3 } == 5500

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 4 of 5 with cities (P01): 80% is at least two-thirds, cities adopted
#guard (authorityMayBeEstablished {supervisorsInFavor := 4, supervisorsTotal := 5, citiesMajorityWithMajorityPopulationAdopted := true} == true)

-- 4 of 5 without cities (P01): cities also required
#guard (authorityMayBeEstablished {supervisorsInFavor := 4, supervisorsTotal := 5, citiesMajorityWithMajorityPopulationAdopted := false} == false)

-- 3 of 5 with cities (P01): 60% is under two-thirds
#guard (authorityMayBeEstablished {supervisorsInFavor := 3, supervisorsTotal := 5, citiesMajorityWithMajorityPopulationAdopted := true} == false)

-- exactly two-thirds 6 of 9 (P01): exactly two-thirds suffices
#guard (authorityMayBeEstablished {supervisorsInFavor := 6, supervisorsTotal := 9, citiesMajorityWithMajorityPopulationAdopted := true} == true)

-- 5 of 9 (P01): one under two-thirds
#guard (authorityMayBeEstablished {supervisorsInFavor := 5, supervisorsTotal := 9, citiesMajorityWithMajorityPopulationAdopted := true} == false)

-- 7 of 9 (P01): one over two-thirds
#guard (authorityMayBeEstablished {supervisorsInFavor := 7, supervisorsTotal := 9, citiesMajorityWithMajorityPopulationAdopted := true} == true)

-- 5 of 5 no cities (P01): unanimous board but cities missing
#guard (authorityMayBeEstablished {supervisorsInFavor := 5, supervisorsTotal := 5, citiesMajorityWithMajorityPopulationAdopted := false} == false)

-- share 25 of 100, pop 4000 (P18 P19 P21): half of 2500 plus half of 4000 = 1250 + 2000
#guard (agencyShareBp {agencySubmittedAnnualReport := true, agencyVehiclesAbated := 25, allAgenciesVehiclesAbated := 100, agencyPopulationAreaShareBp := 4000} == 3250)

-- share without report (P18): no annual report, no funds
#guard (agencyShareBp {agencySubmittedAnnualReport := false, agencyVehiclesAbated := 25, allAgenciesVehiclesAbated := 100, agencyPopulationAreaShareBp := 4000} == 0)

-- share 1 of 4, pop 2000 (P21): 1250 + 1000
#guard (agencyShareBp {agencySubmittedAnnualReport := true, agencyVehiclesAbated := 1, allAgenciesVehiclesAbated := 4, agencyPopulationAreaShareBp := 2000} == 2250)

-- share 0 vehicles, pop 3000 (P21): 0 + 1500
#guard (agencyShareBp {agencySubmittedAnnualReport := true, agencyVehiclesAbated := 0, allAgenciesVehiclesAbated := 10, agencyPopulationAreaShareBp := 3000} == 1500)

-- share all (P21): 5000 + 5000
#guard (agencyShareBp {agencySubmittedAnnualReport := true, agencyVehiclesAbated := 10, allAgenciesVehiclesAbated := 10, agencyPopulationAreaShareBp := 10000} == 10000)

-- share 1 of 8, pop 0 (P21): half of 1250
#guard (agencyShareBp {agencySubmittedAnnualReport := true, agencyVehiclesAbated := 1, allAgenciesVehiclesAbated := 8, agencyPopulationAreaShareBp := 0} == 625)

-- funds 100000 at 3250 (P19 P21): 100000 * 0.325
#guard (agencyFundsCents {totalFundsCents := 100000, agencySubmittedAnnualReport := true, agencyVehiclesAbated := 25, allAgenciesVehiclesAbated := 100, agencyPopulationAreaShareBp := 4000} == 32500)

-- funds rounded down (P19 P21): 1001 * 0.225 = 225.225, rounded down
#guard (agencyFundsCents {totalFundsCents := 1001, agencySubmittedAnnualReport := true, agencyVehiclesAbated := 1, allAgenciesVehiclesAbated := 4, agencyPopulationAreaShareBp := 2000} == 225)

-- funds half, odd total (P19 P21): share 5000; 166.5 rounded down
#guard (agencyFundsCents {totalFundsCents := 333, agencySubmittedAnnualReport := true, agencyVehiclesAbated := 5, allAgenciesVehiclesAbated := 10, agencyPopulationAreaShareBp := 5000} == 166)

-- funds full share (P19 P21): 100% share
#guard (agencyFundsCents {totalFundsCents := 999, agencySubmittedAnnualReport := true, agencyVehiclesAbated := 10, allAgenciesVehiclesAbated := 10, agencyPopulationAreaShareBp := 10000} == 999)

-- funds without report (P18): no annual report, no funds
#guard (agencyFundsCents {totalFundsCents := 100000, agencySubmittedAnnualReport := false, agencyVehiclesAbated := 10, allAgenciesVehiclesAbated := 10, agencyPopulationAreaShareBp := 10000} == 0)

-- audit 1 case 0 (whole section): The formula gives 50% weighted by 1/3 of abatements plus 0 for population/area, so the share is exactly 1/6, and 1/6 of 100,000,000 cents is about 16,666,666.67 cents. Nothing in the section rounds the percentage down to basis points first, so the allocation is at least 16,666,666 cents.
#guard (decide (16666666 ≤ agencyFundsCents { totalFundsCents := 100000000, agencySubmittedAnnualReport := true, agencyVehiclesAbated := 1, allAgenciesVehiclesAbated := 3 }))

end CaliforniaLaw.VEH.S22710
