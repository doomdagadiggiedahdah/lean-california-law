/-!
# Vehicle Code § 21113

Status: **passed**

## The law

Stats. 2016, Ch. 512, Sec. 2 (AB 1943, 2015-16 session). In force from 2017-01-01.

**P01** (a) (1) Except as provided in paragraph (2), a person shall not drive a vehicle or animal, or stop, park, or leave standing a vehicle or animal, whether attended or unattended, upon the driveways, paths, parking facilities, or the grounds of any of the following:

**P02** (A) A public school, state university, state college, or an educational institution exempted, in whole or in part, from taxation.

**P03** (B) A unit of the state park system.

**P04** (C) A county park.
(D) A municipal airport.

**P05** (E) A rapid transit district, transit development board, transit district, public transportation agency, county transportation commission created pursuant to Section 130050 of the Public Utilities Code, or a joint powers agency operating or managing a commuter rail system.

**P06** (F) Any property under the direct control of the legislative body of a municipality.

**P07** (G) A state, county, or hospital district institution or building.

**P08** (H) Any harbor improvement district or harbor district formed pursuant to Part 2 (commencing with Section 5800) or Part 3 (commencing with Section 6000) of Division 8 of the Harbors and Navigation Code.

**P09** (I) A district organized pursuant to Part 3 (commencing with Section 27000) of Division 16 of the Streets and Highways Code.

**P10** (J) State grounds served by the Department of the California Highway Patrol.

**P11** (K) Any property under the possession or control of a housing authority formed pursuant to Article 2 (commencing with Section 34240) of Chapter 1 of Part 2 of Division 24 of the Health and Safety Code.

**P12** (2) The activities described in paragraph (1) may be performed with the permission of, and upon and subject to any condition or regulation that may be imposed by, the legislative body of the municipality, or the governing board or officer of the public
school, state university, state college, county park, municipal airport, rapid transit district, transit development board, transit district, public transportation agency, county transportation commission, joint powers agency operating or managing a commuter rail system, or state, county, or hospital district institution or building, or educational institution, or harbor district, or a district organized pursuant to Part 3 (commencing with Section 27000) of Division 16 of the Streets and Highways Code, or housing authority, or the Director of Parks and Recreation regarding units of the state park system or the state agency with jurisdiction over the grounds served by the Department of the California Highway Patrol.

**P13** (b) A governing board, legislative body, or officer shall erect or place appropriate signs giving notice of any special
conditions or regulations that are imposed under this section and the governing board, legislative body, or officer shall also prepare and keep available at the principal administrative office of the governing board, legislative body, or officer, for examination by all interested persons, a written statement of all those special conditions and regulations adopted pursuant to this section.

**P14** (c) When a governing board, legislative body, or officer permits public traffic upon the driveways, paths, parking facilities, or grounds under their control then, except for those conditions imposed or regulations enacted by the governing board, legislative body, or officer applicable to the traffic, all the provisions of this code relating to traffic upon the highways shall be applicable to the traffic upon the driveways, paths, parking facilities, or
grounds.

**P15** (d) A public transportation agency that imposes any condition or regulation upon a person who parks or leaves standing a vehicle, pursuant to subdivision (a), is authorized to do either of the following:

**P16** (1) Enforce that condition or regulation in the manner provided in Article 3 (commencing with Section 40200) of Chapter 1 of Division 17 of this code.

**P17** The public transportation agency shall be considered the issuing agency for that purpose.

**P18** (2) Designate regularly employed and salaried employees, who are engaged in directing traffic or enforcing parking laws and regulations, for the purpose of removing any vehicle in the same manner as a city, county, or jurisdiction of a state agency pursuant to Chapter
10 (commencing with Section 22650) of Division 11 of this code.

**P19** (e) With respect to the permitted use of vehicles or animals on property under the direct control of the legislative body of a municipality, no change in the use of vehicles or animals on the property, that had been permitted on January 1, 1976, shall be effective unless and until the legislative body, at a meeting open to the general public, determines that the use of vehicles or animals on the property should be prohibited or regulated.

**P20** (f) A transit development board may adopt ordinances, rules, or regulations to restrict, or specify the conditions for, the use of bicycles, motorized bicycles, electric bicycles, skateboards, electrically motorized boards, and roller skates on property under the control of, or any
portion of property used by, the board.

**P21** (g) A public agency, including, but not limited to, the Regents of the University of California and the Trustees of the California State University, may adopt rules or regulations to restrict, or specify the conditions for, the use of bicycles, motorized bicycles, electric bicycles, skateboards, electrically motorized boards, and roller skates on public property under the jurisdiction of that agency.

**P22** (h) “Housing authority,” for the purposes of this section, means a housing authority located within a county with a population of over 6,000,000 people, and any other housing authority that complies with the requirements of this section.

**P23** (i) “Public transportation agency,” for purposes of
this section, means a public agency that provides public transportation as defined in paragraph (1) of subdivision (f) of Section 1 of Article XIX A of the California Constitution or a county transportation commission created pursuant to Section 130050 of the Public Utilities Code.
-/

/-!
## Choices made where the text is open

- P22: a housing authority counts if it is in a county of over 6,000,000 people "and any other housing authority that complies with the requirements of this section". That is circular: what requirements, and does it mean the signage and written-statement duties of (b)? I used the header fact housingAuthorityQualifies as given.
- P19 (1976 grandfathering): I read it as keeping a use permitted on January 1, 1976 lawful on municipal property until the legislative body decides otherwise at an open meeting. It overrides the (a)(1) ban even without current permission. Is that what it means?
- If permission is granted but the person breaks its conditions, I treat the act as prohibited, since permission is "upon and subject to" the conditions.
- The place list assumes that, for P05, P08 and P09, the header's grouped Place values cover all the entities named. Whether a given body falls within them is not modelled.
- Whether on municipal property a 1976-permitted use that the legislative body only "regulated" (not prohibited) at an open meeting, combined with permission conditions not complied with, is prohibited; such combinations left out.
-/

/-!
## Points a checker marked as unclear or missing

- P19 covers a legislative body determining a use should be 'prohibited or regulated'. The flag only says 'prohibited'. If the body chose to regulate, the code falls back to the general permission-and-conditions test, which is a reasonable way to handle it.
- For a municipal use permitted on 1976-01-01, the code treats the act as not prohibited even if complyingWithConditions is false. That fits P19's 'no change ... shall be effective'.
- Place.harborDistrict merges 'harbor improvement district' and 'harbor district' (P08). P12's list of bodies that can grant permission names only 'harbor district'. Under a literal reading, nobody listed in P12 can permit the activity on a harbor improvement district's grounds, yet the code honours permissionGranted for both. The facts cannot tell the two apart.
- Signage (P13), applying highway rules (P14), enforcement and towing (P15-P18) and bicycle rules (P20-P21) are not modelled.
-/

namespace CaliforniaLaw.VEH.S21113

/-- The kind of property where the activity takes place (P01-P11, P22). -/
inductive Place where
  /-- Public school, state university, state college, or tax-exempt educational institution (P02). -/
  | educational
  /-- Unit of the state park system (P03). -/
  | stateParkUnit
  /-- County park (P04). -/
  | countyPark
  /-- Municipal airport (P04). -/
  | municipalAirport
  /-- Rapid transit district, transit development board, transit district, public transportation agency, county transportation commission, or commuter rail joint powers agency (P05). -/
  | transitAgency
  /-- Property under the direct control of the legislative body of a municipality (P06). -/
  | municipalProperty
  /-- State, county, or hospital district institution or building (P07). -/
  | stateCountyHospitalInstitution
  /-- Harbor improvement district or harbor district (P08). -/
  | harborDistrict
  /-- District organized under Streets and Highways Code Division 16 Part 3 (P09). -/
  | streetsAndHighwaysDistrict
  /-- State grounds served by the California Highway Patrol (P10). -/
  | chpStateGrounds
  /-- Property under a housing authority (P11). -/
  | housingAuthority
  /-- Any other property (not listed). -/
  | other
  deriving DecidableEq, Repr

/-- One act of driving, stopping, parking or leaving standing a vehicle or animal (P01). -/
structure Case where
  /-- Kind of property the act occurs on (driveways, paths, parking facilities or grounds) (P01). -/
  place : Place := Place.other
  /-- The act is driving, or stopping, parking or leaving standing, a vehicle or animal, attended or not (P01). -/
  isCoveredAct : Bool := true
  /-- The proper controlling body (legislative body, governing board or officer, Director of Parks and Recreation, or responsible state agency) gave permission (P12). -/
  permissionGranted : Bool := false
  /-- The act complies with any conditions or regulations imposed with the permission (P12). -/
  complyingWithConditions : Bool := true
  /-- For housing authority property: the authority is in a county of over 6,000,000 people, or otherwise complies with the requirements of this section (P22). -/
  housingAuthorityQualifies : Bool := false
  /-- For municipal property: this use of vehicles or animals had been permitted on January 1, 1976 (P19). -/
  usePermittedOnJan1_1976 : Bool := false
  /-- For municipal property: the legislative body, at a meeting open to the general public, determined the use should be prohibited or regulated (P19). -/
  legislativeBodyDeterminedProhibitedAtOpenMeeting : Bool := false
  deriving DecidableEq, Repr

/-- Whether the place is one of the listed kinds in (a)(1)(A)-(K); a housing authority counts only if it qualifies (P22). -/
def listedPlace (c : Case) : Bool :=
  match c.place with
  | Place.other => false
  | Place.housingAuthority => c.housingAuthorityQualifies
  | _ => true

/-- True if the act is prohibited by subdivision (a): the place is a listed type (a housing authority only if it qualifies), the act is covered, and it is not done with permission within its conditions; on municipal property, a use permitted on January 1, 1976 stays permitted unless the legislative body decided otherwise at an open meeting (P01-P12, P19, P22). Does not cover signage, enforcement or towing. -/
/- (a)(1): "a person shall not drive a vehicle or animal, or stop, park, or leave standing a vehicle
   or animal, whether attended or unattended, upon the driveways, paths, parking facilities, or
   the grounds of any of the following: (A) A public school ... (K) Any property under the
   possession or control of a housing authority ..."
   (a)(2): "The activities described in paragraph (1) may be performed with the permission of, and
   upon and subject to any condition or regulation that may be imposed by, [the controlling body]".
   (e): "no change in the use of vehicles or animals on the property, that had been permitted on
   January 1, 1976, shall be effective unless and until the legislative body, at a meeting open to
   the general public, determines that the use ... should be prohibited or regulated."
   (h): "Housing authority ... means a housing authority located within a county with a population
   of over 6,000,000 people, and any other housing authority that complies with the requirements
   of this section." -/
def actIsProhibited (c : Case) : Bool :=
  c.isCoveredAct && listedPlace c
    && !(c.permissionGranted && c.complyingWithConditions)
    && !(c.place == Place.municipalProperty && c.usePermittedOnJan1_1976
          && !c.legislativeBodyDeterminedProhibitedAtOpenMeeting)

#guard actIsProhibited { place := Place.educational } == true
#guard actIsProhibited { place := Place.educational, permissionGranted := true } == false
#guard actIsProhibited { place := Place.educational, permissionGranted := true, complyingWithConditions := false } == true
#guard actIsProhibited { place := Place.other } == false
#guard actIsProhibited { place := Place.educational, isCoveredAct := false } == false
#guard actIsProhibited { place := Place.housingAuthority } == false
#guard actIsProhibited { place := Place.housingAuthority, housingAuthorityQualifies := true } == true
#guard actIsProhibited { place := Place.municipalProperty } == true
#guard actIsProhibited { place := Place.municipalProperty, usePermittedOnJan1_1976 := true } == false
#guard actIsProhibited { place := Place.municipalProperty, usePermittedOnJan1_1976 := true, legislativeBodyDeterminedProhibitedAtOpenMeeting := true } == true
#guard actIsProhibited { place := Place.countyPark, usePermittedOnJan1_1976 := true } == true
#guard actIsProhibited { place := Place.chpStateGrounds } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- school no permission (P01 P02): listed place, no permission
#guard (actIsProhibited {place := Place.educational} == true)

-- unlisted place (P01): not a listed place
#guard (actIsProhibited {place := Place.other} == false)

-- school with permission complying (P12): performed with permission subject to conditions
#guard (actIsProhibited {place := Place.educational, permissionGranted := true} == false)

-- school with permission not complying (P12): permission is subject to conditions
#guard (actIsProhibited {place := Place.educational, permissionGranted := true, complyingWithConditions := false} == true)

-- not a covered act (P01): not driving/stopping/parking
#guard (actIsProhibited {place := Place.educational, isCoveredAct := false} == false)

-- state park unit (P03): listed
#guard (actIsProhibited {place := Place.stateParkUnit} == true)

-- county park (P04): listed
#guard (actIsProhibited {place := Place.countyPark} == true)

-- municipal airport (P04): listed
#guard (actIsProhibited {place := Place.municipalAirport} == true)

-- transit agency (P05): listed
#guard (actIsProhibited {place := Place.transitAgency} == true)

-- hospital district building (P07): listed
#guard (actIsProhibited {place := Place.stateCountyHospitalInstitution} == true)

-- harbor district (P08): listed
#guard (actIsProhibited {place := Place.harborDistrict} == true)

-- streets and highways district (P09): listed
#guard (actIsProhibited {place := Place.streetsAndHighwaysDistrict} == true)

-- CHP state grounds (P10): listed
#guard (actIsProhibited {place := Place.chpStateGrounds} == true)

-- qualifying housing authority (P11 P22): listed and meets definition
#guard (actIsProhibited {place := Place.housingAuthority, housingAuthorityQualifies := true} == true)

-- non-qualifying housing authority (P11 P22): not a housing authority for this section
#guard (actIsProhibited {place := Place.housingAuthority, housingAuthorityQualifies := false} == false)

-- qualifying housing authority with permission (P12 P22): permitted by housing authority
#guard (actIsProhibited {place := Place.housingAuthority, housingAuthorityQualifies := true, permissionGranted := true} == false)

-- municipal property no 1976 use (P06 P19): listed; no prior permitted use
#guard (actIsProhibited {place := Place.municipalProperty} == true)

-- municipal property 1976 use not changed (P06 P19): change not effective until open-meeting determination
#guard (actIsProhibited {place := Place.municipalProperty, usePermittedOnJan1_1976 := true} == false)

-- municipal property 1976 use prohibited at open meeting (P06 P19): legislative body determined it should be prohibited
#guard (actIsProhibited {place := Place.municipalProperty, usePermittedOnJan1_1976 := true, legislativeBodyDeterminedProhibitedAtOpenMeeting := true} == true)

-- 1976 rule irrelevant to school (P02 P19): P19 only for municipal property
#guard (actIsProhibited {place := Place.educational, usePermittedOnJan1_1976 := true} == true)

-- municipal property with permission (P06 P12): permission of legislative body
#guard (actIsProhibited {place := Place.municipalProperty, permissionGranted := true} == false)

-- other place even without permission (P01): unlisted
#guard (actIsProhibited {place := Place.other, permissionGranted := false, complyingWithConditions := false} == false)

end CaliforniaLaw.VEH.S21113
