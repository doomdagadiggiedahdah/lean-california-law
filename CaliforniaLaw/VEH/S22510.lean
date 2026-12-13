/-!
# Vehicle Code § 22510

Status: **passed**

## The law

Stats. 1990, Ch. 692, Sec. 3 (AB 3398, 1989-90 session). In force from 1991-01-01.

**P01** (a) Local authorities may, by ordinance or resolution, prohibit or restrict the parking or standing of vehicles on designated streets or highways within their jurisdiction, or portions thereof, for the purpose of snow removal.

**P02** The ordinance or resolution shall not be effective until the street or highway, or portion thereof, has been sign-posted in accordance with the uniform standards and specifications of the Department of Transportation, or until the local authorities have caused to be posted in a conspicuous place at each entrance to the street or highway, a notice not less than 17 inches by 22 inches in size, with lettering not less
than one inch in height, setting forth the days parking is prohibited.

**P03** The signs shall, at a minimum, be placed on each affected street or highway, at the boundary of the local authority, and at the beginning and end of each highway or highway segment included in that area.

**P04** No person shall stop, park, or leave standing any vehicle, whether attended or unattended, within the area marked by signs, except when necessary to avoid conflict with other traffic or in compliance with the directions of a traffic or peace officer.

**P05** (b) No ordinance or resolution authorized by subdivision (a) which affects a state highway shall be effective until it is submitted to, and approved by, the Department of Transportation.

**P06** (c) The Department of Transportation, with respect to state highways, may restrict the parking or standing of vehicles for purposes of snow removal.

**P07** The restrictions shall not be
effective until the highway, or portion thereof, has been posted with signs in accordance with the uniform standards and specifications of the department.

**P08** No person shall stop, park, or leave standing any vehicle, whether attended or unattended, within the area marked by parking restriction signs, except when necessary to avoid conflict with other traffic or in compliance with the directions of a traffic or peace officer.
-/

/-!
## Choices made where the text is open

- P03 (signs at boundary, beginning and end): applied only to the sign option, not to the alternative notice in P02. The text does not say; the "or" in P02 could also be read the other way.
- P02 "or until the local authorities have caused to be posted ... a notice": it is unclear whether the notice alternative also needs the Department's approval for state highways; modelled that P05 approval applies to every local restriction on a state highway.
- Notice size: 17 by 22 inches is read as shorter side at least 17 and longer side at least 22; a notice with the sides the other way round is treated the same.
- Department restrictions (P06/P07) are modelled as requiring isStateHighway and sign-posting to standards; the department's notice option does not exist.
- A violation needs the restriction to be effective and the vehicle to be in the area; "within the area marked by signs" is taken from vehicleStoppedInArea.
- Whether the P03 sign placement (signsAtRequiredPlaces) is needed for the ordinance to take effect, and whether it applies when the entrance-notice alternative is used. All cases above set it to true.
- Whether a stop is a violation when the restriction took effect only through the entrance notice, with no standard signs: P04 speaks of the "area marked by signs".
- A restriction that is not for snow removal (forSnowRemoval false).
- Whether the department's restriction under (c) also has to meet P03 sign placement.
-/

/-!
## Points a checker marked as unclear or missing

- P03's minimum sign placement is treated as a condition of effectiveness, but only for the sign-posting option and not for the notice-at-each-entrance option. That is a fair reading of the 'or' in P02.
- P04 bans stopping 'within the area marked by signs'. When the ordinance took effect through the notice option only, the code still finds a violation if vehicleStoppedInArea is true.
- there is no fact for whether the designated street is within the local authority's jurisdiction (P01).
-/

namespace CaliforniaLaw.VEH.S22510

/-- Who imposes the snow-removal parking restriction (P01, P06). -/
inductive Imposer where
  /-- Local authority by ordinance or resolution, subdivision (a) (P01). -/
  | localAuthority
  /-- The Department of Transportation on a state highway, subdivision (c) (P06). -/
  | department
  deriving DecidableEq, Repr

/-- One snow-removal parking restriction and one vehicle (VEH 22510). Sizes in tenths of an inch. -/
structure Case where
  /-- Who imposed the restriction (P01, P06). -/
  imposer : Imposer := Imposer.localAuthority
  /-- The restriction is for the purpose of snow removal (P01, P06). -/
  forSnowRemoval : Bool := true
  /-- The street or highway affected is a state highway (P05). -/
  isStateHighway : Bool := false
  /-- The Department of Transportation approved the local ordinance/resolution (P05). -/
  departmentApproved : Bool := false
  /-- The street/highway is sign-posted per the Department of Transportation's uniform standards and specifications (P02, P07). -/
  signPostedToStandards : Bool := false
  /-- Instead, a notice was posted in a conspicuous place at each entrance to the street or highway (P02). -/
  noticeAtEachEntrance : Bool := false
  /-- Shorter side of that notice, in tenths of an inch (needs at least 170) (P02). -/
  noticeShorterSideTenths : Nat := 0
  /-- Longer side of that notice, in tenths of an inch (needs at least 220) (P02). -/
  noticeLongerSideTenths : Nat := 0
  /-- Lettering height of that notice in tenths of an inch (needs at least 10) (P02). -/
  noticeLetteringTenths : Nat := 0
  /-- The notice sets forth the days parking is prohibited (P02). -/
  noticeStatesDays : Bool := false
  /-- Signs are placed on each affected street, at the local authority boundary, and at the beginning and end of each highway segment (P03). -/
  signsAtRequiredPlaces : Bool := false
  /-- The vehicle was stopped, parked or left standing, attended or not, within the marked area (P04, P08). -/
  vehicleStoppedInArea : Bool := false
  /-- Stopping was necessary to avoid conflict with other traffic (P04, P08). -/
  necessaryToAvoidTraffic : Bool := false
  /-- The vehicle stopped in compliance with the directions of a traffic or peace officer (P04, P08). -/
  followedOfficerDirections : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the alternative notice meets P02 (at least 17 by 22 inches, lettering at least 1 inch, states the days, at each entrance). -/
def noticeOk (c : Case) : Bool :=
  c.noticeAtEachEntrance && decide (170 ≤ c.noticeShorterSideTenths) &&
    decide (220 ≤ c.noticeLongerSideTenths) && decide (10 ≤ c.noticeLetteringTenths) &&
    c.noticeStatesDays

/-- Whether the restriction has taken effect (signs or notice per the section; for a state highway, department approval or department's own restriction) (P02, P03, P05, P07). Does NOT cover penalties. -/
-- P01: local authorities may restrict parking or standing "for the purpose of snow removal".
-- P02: "shall not be effective until the street ... has been sign-posted in accordance with the
-- uniform standards ..., or until the local authorities have caused to be posted ... a notice not
-- less than 17 inches by 22 inches in size, with lettering not less than one inch in height,
-- setting forth the days parking is prohibited."
-- P03: signs "at a minimum, be placed on each affected street ..., at the boundary ..., and at the
-- beginning and end of each highway or highway segment" (applied to the sign option only).
-- P05: a local ordinance affecting a state highway "shall [not] be effective until ... approved by
-- the Department of Transportation."
-- P06/P07: the Department's own restriction "shall not be effective until the highway ... has been
-- posted with signs in accordance with the uniform standards".
def restrictionEffective (c : Case) : Bool :=
  c.forSnowRemoval &&
    (match c.imposer with
     | Imposer.localAuthority =>
        ((c.signPostedToStandards && c.signsAtRequiredPlaces) || noticeOk c) &&
          (!c.isStateHighway || c.departmentApproved)
     | Imposer.department => c.isStateHighway && c.signPostedToStandards)

/-- Whether the vehicle's stopping, parking or standing violates the section (P04, P08). Does NOT cover penalties. -/
-- P04/P08: "No person shall stop, park, or leave standing any vehicle, whether attended or
-- unattended, within the area marked by signs, except when necessary to avoid conflict with other
-- traffic or in compliance with the directions of a traffic or peace officer."
def violatesRestriction (c : Case) : Bool :=
  restrictionEffective c && c.vehicleStoppedInArea && !c.necessaryToAvoidTraffic &&
    !c.followedOfficerDirections

#guard (restrictionEffective {}) == false
#guard (restrictionEffective { signPostedToStandards := true, signsAtRequiredPlaces := true }) == true
#guard (restrictionEffective { signPostedToStandards := true, signsAtRequiredPlaces := false }) == false
#guard (restrictionEffective { noticeAtEachEntrance := true, noticeShorterSideTenths := 170, noticeLongerSideTenths := 220, noticeLetteringTenths := 10, noticeStatesDays := true }) == true
#guard (restrictionEffective { noticeAtEachEntrance := true, noticeShorterSideTenths := 169, noticeLongerSideTenths := 220, noticeLetteringTenths := 10, noticeStatesDays := true }) == false
#guard (restrictionEffective { noticeAtEachEntrance := true, noticeShorterSideTenths := 170, noticeLongerSideTenths := 219, noticeLetteringTenths := 10, noticeStatesDays := true }) == false
#guard (restrictionEffective { noticeAtEachEntrance := true, noticeShorterSideTenths := 170, noticeLongerSideTenths := 220, noticeLetteringTenths := 9, noticeStatesDays := true }) == false
#guard (restrictionEffective { noticeAtEachEntrance := true, noticeShorterSideTenths := 170, noticeLongerSideTenths := 220, noticeLetteringTenths := 10, noticeStatesDays := false }) == false
#guard (restrictionEffective { signPostedToStandards := true, signsAtRequiredPlaces := true, isStateHighway := true }) == false
#guard (restrictionEffective { signPostedToStandards := true, signsAtRequiredPlaces := true, isStateHighway := true, departmentApproved := true }) == true
#guard (restrictionEffective { imposer := Imposer.department, isStateHighway := true, signPostedToStandards := true }) == true
#guard (restrictionEffective { imposer := Imposer.department, isStateHighway := true, signPostedToStandards := false }) == false
#guard (restrictionEffective { signPostedToStandards := true, signsAtRequiredPlaces := true, forSnowRemoval := false }) == false
#guard (violatesRestriction { signPostedToStandards := true, signsAtRequiredPlaces := true, vehicleStoppedInArea := true }) == true
#guard (violatesRestriction { signPostedToStandards := true, signsAtRequiredPlaces := true, vehicleStoppedInArea := true, necessaryToAvoidTraffic := true }) == false
#guard (violatesRestriction { signPostedToStandards := true, signsAtRequiredPlaces := true, vehicleStoppedInArea := true, followedOfficerDirections := true }) == false
#guard (violatesRestriction { vehicleStoppedInArea := true }) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- local, signs to standards (P01 P02 P03): sign-posted per department standards, signs at required places, not a state highway
#guard (restrictionEffective {signPostedToStandards := true, signsAtRequiredPlaces := true} == true)

-- local, nothing posted (P02): neither standard signs nor an entrance notice; not effective
#guard (restrictionEffective {signsAtRequiredPlaces := true} == false)

-- local, notice exactly 17x22 with 1 inch letters (P02): notice not less than 17 by 22 inches, lettering not less than one inch, setting forth days
#guard (restrictionEffective {noticeAtEachEntrance := true, noticeShorterSideTenths := 170, noticeLongerSideTenths := 220, noticeLetteringTenths := 10, noticeStatesDays := true, signsAtRequiredPlaces := true} == true)

-- notice shorter side 16.9 inches (P02): less than 17 inches
#guard (restrictionEffective {noticeAtEachEntrance := true, noticeShorterSideTenths := 169, noticeLongerSideTenths := 220, noticeLetteringTenths := 10, noticeStatesDays := true, signsAtRequiredPlaces := true} == false)

-- notice longer side 21.9 inches (P02): less than 22 inches
#guard (restrictionEffective {noticeAtEachEntrance := true, noticeShorterSideTenths := 170, noticeLongerSideTenths := 219, noticeLetteringTenths := 10, noticeStatesDays := true, signsAtRequiredPlaces := true} == false)

-- notice lettering 0.9 inch (P02): lettering less than one inch
#guard (restrictionEffective {noticeAtEachEntrance := true, noticeShorterSideTenths := 170, noticeLongerSideTenths := 220, noticeLetteringTenths := 9, noticeStatesDays := true, signsAtRequiredPlaces := true} == false)

-- notice larger than minimum (P02): all sizes above minimums
#guard (restrictionEffective {noticeAtEachEntrance := true, noticeShorterSideTenths := 171, noticeLongerSideTenths := 221, noticeLetteringTenths := 11, noticeStatesDays := true, signsAtRequiredPlaces := true} == true)

-- notice omits the days (P02): notice must set forth the days parking is prohibited
#guard (restrictionEffective {noticeAtEachEntrance := true, noticeShorterSideTenths := 170, noticeLongerSideTenths := 220, noticeLetteringTenths := 10, noticeStatesDays := false, signsAtRequiredPlaces := true} == false)

-- local on state highway, not approved (P05): affects a state highway; not effective until approved by the department
#guard (restrictionEffective {isStateHighway := true, signPostedToStandards := true, signsAtRequiredPlaces := true} == false)

-- local on state highway, approved (P02 P05): approved and posted
#guard (restrictionEffective {isStateHighway := true, departmentApproved := true, signPostedToStandards := true, signsAtRequiredPlaces := true} == true)

-- department restriction, signs posted (P06 P07): department restriction posted with signs per its standards
#guard (restrictionEffective {imposer := Imposer.department, isStateHighway := true, signPostedToStandards := true, signsAtRequiredPlaces := true} == true)

-- department restriction, no signs (P07): not effective until posted with signs
#guard (restrictionEffective {imposer := Imposer.department, isStateHighway := true, signsAtRequiredPlaces := true} == false)

-- department restriction, notice only (P07): subdivision (c) allows only signs, not the entrance-notice alternative
#guard (restrictionEffective {imposer := Imposer.department, isStateHighway := true, noticeAtEachEntrance := true, noticeShorterSideTenths := 170, noticeLongerSideTenths := 220, noticeLetteringTenths := 10, noticeStatesDays := true, signsAtRequiredPlaces := true} == false)

-- parked in signed area (P04): stopped within marked area, no exception
#guard (violatesRestriction {signPostedToStandards := true, signsAtRequiredPlaces := true, vehicleStoppedInArea := true} == true)

-- stopped to avoid traffic (P04): exception: necessary to avoid conflict with traffic
#guard (violatesRestriction {signPostedToStandards := true, signsAtRequiredPlaces := true, vehicleStoppedInArea := true, necessaryToAvoidTraffic := true} == false)

-- stopped on officer direction (P04): exception: officer directions
#guard (violatesRestriction {signPostedToStandards := true, signsAtRequiredPlaces := true, vehicleStoppedInArea := true, followedOfficerDirections := true} == false)

-- not stopped in area (P04): no stopping
#guard (violatesRestriction {signPostedToStandards := true, signsAtRequiredPlaces := true} == false)

-- stopped where nothing posted (P02 P04): no signs, no effective restriction, no marked area
#guard (violatesRestriction {vehicleStoppedInArea := true} == false)

-- department area, parked (P06 P07 P08): within department-signed area, no exception
#guard (violatesRestriction {imposer := Imposer.department, isStateHighway := true, signPostedToStandards := true, signsAtRequiredPlaces := true, vehicleStoppedInArea := true} == true)

-- department area, officer direction (P08): officer-direction exception
#guard (violatesRestriction {imposer := Imposer.department, isStateHighway := true, signPostedToStandards := true, signsAtRequiredPlaces := true, vehicleStoppedInArea := true, followedOfficerDirections := true} == false)

-- local on state highway unapproved, parked (P04 P05): ordinance not effective without department approval
#guard (violatesRestriction {isStateHighway := true, signPostedToStandards := true, signsAtRequiredPlaces := true, vehicleStoppedInArea := true} == false)

end CaliforniaLaw.VEH.S22510
