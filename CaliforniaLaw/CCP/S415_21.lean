/-!
# Code of Civil Procedure § 415.21

Status: **passed**

## The law

Stats. 2019, Ch. 12, Sec. 1 (AB 622, 2019-20 session). In force from 2020-01-01.

**P01** (a) Notwithstanding any other law, any person shall be granted access to a gated community or a covered multifamily dwelling for a reasonable period of time for the sole purpose of performing lawful service of process or service of a subpoena upon displaying a current driver’s license or other identification, and one of the following:

**P02** (1) A badge or other confirmation that the individual is acting in the individual’s capacity as a representative of a county sheriff or marshal, or as an investigator employed by an office of the Attorney General, a county counsel, a city attorney, a district attorney, or a public defender.

**P03** (2) Evidence of current registration as a process server pursuant to Chapter 16
(commencing with Section 22350) of Division 8 of the Business and Professions Code or of licensure as a private investigator pursuant to Chapter 11.3 (commencing with Section 7512) of Division 3 of the Business and Professions Code.

**P04** (b) This section shall only apply to a gated community or a covered multifamily dwelling that is staffed at the time service of process is attempted by a guard or other security personnel assigned to control access to the community or dwelling.

**P05** (c) For purposes of this section, “covered multifamily dwelling” means either of the following:

**P06** (1) An apartment building, including a timeshare apartment building not considered a place of public accommodation or transient lodging, with three or more dwelling units.

**P07** (2) A
condominium, including a timeshare condominium not considered a place of public accommodation or transient lodging, with four or more dwelling units.
-/

/-!
## Choices made where the text is open

- The timeshare wording "not considered a place of public accommodation or transient lodging" could attach only to the timeshare, or to the whole building. I read it as excluding only timeshare buildings that are public accommodation or transient lodging, using the header's single flag.
- "A reasonable period of time" is left to a court. The rule only answers whether access must be granted.
- Header gap: no fact says whether the identification is "current" separately from being displayed. I used displaysCurrentId for both. Likewise there is no separate fact for whether the credential is itself current, apart from the credential type.
- Header gap: no fact for whether the service is "lawful". I took solePurposeIsService to cover that.
- Gated community where the timeshare public-accommodation flag is true: the timeshare exclusion in P06-P07 is only stated for apartment buildings and condominiums, and "gated community" is undefined, so left out.
- A timeshare that is public accommodation or transient lodging is not expressly excluded by P06/P07 (they only say "including" timeshares that are not); the cases above follow the header's reading that such timeshares are excluded.
-/

/-!
## Points a checker marked as unclear or missing

- P06-P07 - the 'including a timeshare ... not considered a place of public accommodation' clause is an inclusion. The code treats timeshares that ARE public accommodation or transient lodging as excluded. That is a fair reading.
- P03 - 'current' modifies process-server registration. Whether PI licensure must be current, and whether a credential has expired, are not represented. The enum assumes the credential is valid.
- P01 - the 'reasonable period of time' of access is not modeled.
-/

namespace CaliforniaLaw.CCP.S415_21

/-- What identification credential the person shows besides ID (P02, P03). -/
inductive Credential where
  /-- Badge or confirmation of acting as representative of a county sheriff or marshal (P02). -/
  | sheriffOrMarshalRep
  /-- Badge or confirmation of acting as investigator employed by the Attorney General, a county counsel, a city attorney, a district attorney or a public defender (P02). -/
  | publicOfficeInvestigator
  /-- Evidence of current registration as a process server (P03). -/
  | processServerRegistration
  /-- Evidence of current licensure as a private investigator (P03). -/
  | privateInvestigatorLicense
  /-- None of the above. -/
  | none
deriving DecidableEq, Repr

/-- The kind of place (P04 to P07). -/
inductive Place where
  | gatedCommunity
  | apartmentBuilding
  | condominium
  | other
deriving DecidableEq, Repr

/-- A person asking for access to a place to serve process (CCP 415.21). -/
structure Case where
  /-- Kind of place (P01, P06, P07). -/
  place : Place := .other
  /-- Number of dwelling units in the apartment building or condominium (P06, P07). -/
  dwellingUnits : Nat := 0
  /-- The apartment building or condominium is a timeshare considered a place of public accommodation or transient lodging (P06, P07). -/
  timeshareIsPublicAccommodationOrTransient : Bool := false
  /-- A guard or other security personnel assigned to control access staffs the place when service is attempted (P04). -/
  staffedBySecurity : Bool := false
  /-- The sole purpose of the entry is lawful service of process or of a subpoena (P01). -/
  solePurposeIsService : Bool := false
  /-- The person displays a current driver's license or other identification (P01). -/
  displaysCurrentId : Bool := false
  /-- The credential displayed (P02, P03). -/
  credential : Credential := .none
deriving DecidableEq, Repr

/-- 1 if the person must be granted access for a reasonable period of time: the place is a gated community or a covered multifamily dwelling (apartment building with 3 or more units, or condominium with 4 or more units, excluding timeshares that are public accommodation or transient lodging), it is staffed by security, the sole purpose is service, current ID is shown and a listed credential is shown; else 0. Does NOT define how long a reasonable period is. -/
-- "(a) ... any person shall be granted access to a gated community or a covered multifamily
-- dwelling for a reasonable period of time for the sole purpose of performing lawful service of
-- process or service of a subpoena upon displaying a current driver's license or other
-- identification, and one of the following: (1) A badge or other confirmation ... sheriff or
-- marshal ... investigator employed by ... (2) Evidence of current registration as a process
-- server ... or of licensure as a private investigator."
-- "(b) ... only apply to a gated community or a covered multifamily dwelling that is staffed ..."
-- "(c) ... (1) An apartment building, including a timeshare apartment building not considered a
-- place of public accommodation or transient lodging, with three or more dwelling units.
-- (2) A condominium, including a timeshare condominium not considered ..., with four or more dwelling units."
-- Reading: the timeshare flag excludes a building from coverage; it is not relevant to gated communities.
def mustGrantAccess (c : Case) : Nat :=
  let coveredPlace : Bool :=
    match c.place with
    | Place.gatedCommunity => true
    | Place.apartmentBuilding =>
        decide (3 ≤ c.dwellingUnits) && !c.timeshareIsPublicAccommodationOrTransient
    | Place.condominium =>
        decide (4 ≤ c.dwellingUnits) && !c.timeshareIsPublicAccommodationOrTransient
    | Place.other => false
  let credentialOk : Bool :=
    match c.credential with
    | Credential.sheriffOrMarshalRep => true
    | Credential.publicOfficeInvestigator => true
    | Credential.processServerRegistration => true
    | Credential.privateInvestigatorLicense => true
    | Credential.none => false
  if coveredPlace && c.staffedBySecurity && c.solePurposeIsService && c.displaysCurrentId
      && credentialOk then 1 else 0

#guard mustGrantAccess { place := .gatedCommunity, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := .processServerRegistration } == 1
#guard mustGrantAccess { place := .apartmentBuilding, dwellingUnits := 3, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := .sheriffOrMarshalRep } == 1
#guard mustGrantAccess { place := .apartmentBuilding, dwellingUnits := 2, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := .sheriffOrMarshalRep } == 0
#guard mustGrantAccess { place := .condominium, dwellingUnits := 4, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := .publicOfficeInvestigator } == 1
#guard mustGrantAccess { place := .condominium, dwellingUnits := 3, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := .publicOfficeInvestigator } == 0
#guard mustGrantAccess { place := .apartmentBuilding, dwellingUnits := 10, timeshareIsPublicAccommodationOrTransient := true, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := .privateInvestigatorLicense } == 0
#guard mustGrantAccess { place := .gatedCommunity, staffedBySecurity := false, solePurposeIsService := true, displaysCurrentId := true, credential := .processServerRegistration } == 0
#guard mustGrantAccess { place := .gatedCommunity, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := false, credential := .processServerRegistration } == 0
#guard mustGrantAccess { place := .gatedCommunity, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := .none } == 0
#guard mustGrantAccess { place := .gatedCommunity, staffedBySecurity := true, solePurposeIsService := false, displaysCurrentId := true, credential := .privateInvestigatorLicense } == 0
#guard mustGrantAccess { place := .other, dwellingUnits := 50, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := .privateInvestigatorLicense } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- apartment 3 units, all met (P01 P03 P04 P06): apartment building with three or more units is covered; exactly at limit
#guard (mustGrantAccess {place := Place.apartmentBuilding, dwellingUnits := 3, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := Credential.processServerRegistration} == 1)

-- apartment 2 units (P06): one under three units
#guard (mustGrantAccess {place := Place.apartmentBuilding, dwellingUnits := 2, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := Credential.processServerRegistration} == 0)

-- apartment 4 units (P06): one over three units
#guard (mustGrantAccess {place := Place.apartmentBuilding, dwellingUnits := 4, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := Credential.processServerRegistration} == 1)

-- condo 4 units (P07): condominium with four or more units; exactly at limit
#guard (mustGrantAccess {place := Place.condominium, dwellingUnits := 4, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := Credential.privateInvestigatorLicense} == 1)

-- condo 3 units (P07): one under four units for condominium (apartment threshold of 3 does not apply)
#guard (mustGrantAccess {place := Place.condominium, dwellingUnits := 3, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := Credential.privateInvestigatorLicense} == 0)

-- condo 5 units (P07): one over four units
#guard (mustGrantAccess {place := Place.condominium, dwellingUnits := 5, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := Credential.sheriffOrMarshalRep} == 1)

-- gated community (P01 P02 P04): gated community has no unit-count requirement
#guard (mustGrantAccess {place := Place.gatedCommunity, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := Credential.sheriffOrMarshalRep} == 1)

-- other place (P01 P05): not a gated community or covered multifamily dwelling
#guard (mustGrantAccess {place := Place.other, dwellingUnits := 50, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := Credential.sheriffOrMarshalRep} == 0)

-- gated not staffed (P04): section only applies when staffed by guard at time of attempt
#guard (mustGrantAccess {place := Place.gatedCommunity, staffedBySecurity := false, solePurposeIsService := true, displaysCurrentId := true, credential := Credential.sheriffOrMarshalRep} == 0)

-- apartment 3 not staffed (P04 P06): unit threshold met but not staffed
#guard (mustGrantAccess {place := Place.apartmentBuilding, dwellingUnits := 3, staffedBySecurity := false, solePurposeIsService := true, displaysCurrentId := true, credential := Credential.processServerRegistration} == 0)

-- not sole purpose (P01): access only for sole purpose of service
#guard (mustGrantAccess {place := Place.gatedCommunity, staffedBySecurity := true, solePurposeIsService := false, displaysCurrentId := true, credential := Credential.processServerRegistration} == 0)

-- no ID (P01): must display current driver's license or other identification
#guard (mustGrantAccess {place := Place.gatedCommunity, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := false, credential := Credential.processServerRegistration} == 0)

-- no credential (P01): one of the listed items is also required
#guard (mustGrantAccess {place := Place.gatedCommunity, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := Credential.none} == 0)

-- public office investigator (P02): investigator employed by AG, county counsel, city attorney, DA or PD
#guard (mustGrantAccess {place := Place.gatedCommunity, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := Credential.publicOfficeInvestigator} == 1)

-- PI license (P03): licensure as private investigator
#guard (mustGrantAccess {place := Place.gatedCommunity, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := Credential.privateInvestigatorLicense} == 1)

-- apartment timeshare public accommodation (P06): only timeshares not considered public accommodation or transient lodging are included
#guard (mustGrantAccess {place := Place.apartmentBuilding, dwellingUnits := 10, timeshareIsPublicAccommodationOrTransient := true, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := Credential.processServerRegistration} == 0)

-- condo timeshare transient lodging (P07): timeshare condo that is transient lodging excluded
#guard (mustGrantAccess {place := Place.condominium, dwellingUnits := 10, timeshareIsPublicAccommodationOrTransient := true, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := Credential.processServerRegistration} == 0)

-- condo 4 not timeshare-public (P07): covered condo at limit
#guard (mustGrantAccess {place := Place.condominium, dwellingUnits := 4, timeshareIsPublicAccommodationOrTransient := false, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := Credential.publicOfficeInvestigator} == 1)

-- apartment 0 units (P06): under three units
#guard (mustGrantAccess {place := Place.apartmentBuilding, dwellingUnits := 0, staffedBySecurity := true, solePurposeIsService := true, displaysCurrentId := true, credential := Credential.processServerRegistration} == 0)

-- nothing (P01): no conditions met
#guard (mustGrantAccess {} == 0)

end CaliforniaLaw.CCP.S415_21
