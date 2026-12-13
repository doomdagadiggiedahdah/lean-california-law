/-!
# Civil Code § 1670.9

Status: **passed**

## The law

Stats. 2021, Ch. 615, Sec. 42 (AB 474, 2021-22 session). In force from 2023-01-01.

**P01** (a) A city, county, city and county, or local law enforcement agency that does not, as of January 1, 2018, have a contract with the federal government or any federal agency or a private corporation to house or detain noncitizens for purposes of civil immigration custody, shall not, on and after January 1, 2018, enter into a contract with the federal government or any federal agency or a private corporation, to house or detain in a locked detention facility noncitizens for purposes of civil immigration custody.

**P02** (b) A city, county, city and county, or local law enforcement agency that, as of January 1, 2018, has an existing contract with the federal government or any federal agency
or a private corporation to detain noncitizens for purposes of civil immigration
custody, shall not, on and after January 1, 2018, renew or modify that contract in a manner that would expand the maximum number of contract beds that may be utilized to house or detain in a locked detention facility noncitizens for purposes of civil immigration custody.

**P03** (c) Any facility that detains a noncitizen pursuant to a contract with a city, county, city and county, or a local law enforcement agency is subject to the California Public Records Act (Division 10 (commencing with Section 7920.000) of Title 1 of the Government Code).

**P04** (d) A city, county, city and county, or public agency shall not, on and after January 1, 2018, approve or sign a deed, instrument, or other document related to a conveyance of land or issue a permit for the building or reuse of existing
buildings by any private corporation, contractor, or vendor to house or detain noncitizens for purposes of civil immigration proceedings unless the city, county, city and county, or public agency has done both of the following:

**P05** (1) Provided notice to the public of the proposed conveyance or permitting action at least 180 days before execution of the conveyance or permit.

**P06** (2) Solicited and heard public comments on the proposed conveyance or permit action in at least two separate meetings open to the public.
-/

/-!
## Choices made where the text is open

- P02 first says "to detain noncitizens" and later "locked detention facility"; the rule requires the locked-facility flag for the bed-expansion ban (plainest reading of the prohibited act).
- A body that had a contract as of 2018-01-01 and enters a different new contract: P01 covers only bodies with no contract, P02 only renewal/modification, so the rule allows it. A person should confirm.
- P04 "related to a conveyance of land or ... permit" is taken as the header's conveyanceOrPermit action; the "private corporation, contractor, or vendor" and civil-immigration purpose flags are both required for the restriction.
- "At least 180 days" is read as 180 or more; "at least two separate meetings" as 2 or more.
- Dates: any date in 2018 or later counts as "on and after January 1, 2018"; earlier dates are not restricted.
- P03: the rule uses only facilityDetainsUnderLocalContract; the header lacks nothing else but the Public Records Act's own exemptions are outside this section.
- P01 and P02 do not restrict otherPublicAgency (named only in P04), as the header notes.
- Header gap: P04 does not say whether a contract with the body must be for civil immigration; the flag civilImmigrationPurpose is used.
- A renewal or modification by a body with no contract as of 2018-01-01 (P02 refers to "that contract"): whether allowed is not settled.
- A renewal expanding beds where the contract is not for a locked detention facility: P02's "locked detention facility" wording makes the result uncertain.
- Whether a local law enforcement agency counts as a "public agency" under P04 for conveyances/permits.
- A new contract (P01) by a body that already had a contract as of 2018-01-01: P01 does not bar it on its words, but whether P02 limits it is unclear.
-/

/-!
## Points a checker marked as unclear or missing

- P04 covers 'city, county, city and county, or public agency'. The code applies P04 to every actor, including a local law enforcement agency, which is a fair reading of 'public agency'.
-/

namespace CaliforniaLaw.CIV.S1670_9

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of public body acting (P01, P02, P04). -/
inductive Actor where
  /-- A city. -/
  | city
  /-- A county. -/
  | county
  /-- A city and county. -/
  | cityAndCounty
  /-- A local law enforcement agency. -/
  | localLawEnforcement
  /-- Some other public agency (covered only by P04). -/
  | otherPublicAgency
  deriving DecidableEq, Repr

/-- The action being taken (P01, P02, P04). -/
inductive Action where
  /-- Entering a new contract to house or detain people (P01). -/
  | newContract
  /-- Renewing or modifying an existing contract (P02). -/
  | renewOrModifyContract
  /-- Approving or signing a land-conveyance document, or issuing a building/reuse permit, for a private corporation, contractor or vendor (P04). -/
  | conveyanceOrPermit
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- One situation. -/
structure Case where
  /-- Who acts (P01-P04). -/
  actor : Actor := Actor.city
  /-- What is being done. -/
  action : Action := Action.other
  /-- Date of the action (P01, P02, P04: rules apply on and after 2018-01-01). -/
  actionDate : Date := {}
  /-- As of 2018-01-01 the body had a contract with the federal government, a federal agency or a private corporation to house or detain noncitizens for civil immigration custody (P01, P02). -/
  hadContractAsOf2018 : Bool := false
  /-- The counterparty is the federal government, a federal agency, or a private corporation (P01, P02). -/
  counterpartyFederalOrPrivate : Bool := false
  /-- The contract is to house or detain in a locked detention facility (P01, P02). -/
  lockedDetentionFacility : Bool := false
  /-- The purpose is civil immigration custody or proceedings for noncitizens (P01, P02, P04). -/
  civilImmigrationPurpose : Bool := false
  /-- The renewal/modification would expand the maximum number of contract beds (P02). -/
  expandsMaxBeds : Bool := false
  /-- For a conveyance/permit: the recipient is a private corporation, contractor, or vendor (P04). -/
  recipientIsPrivate : Bool := false
  /-- Days of public notice given before the conveyance or permit is executed (P05). -/
  noticeDaysBeforeExecution : Nat := 0
  /-- Number of separate public meetings, open to the public, at which public comment was solicited and heard (P06). -/
  publicCommentMeetings : Nat := 0
  /-- A facility detains a noncitizen under a contract with a city, county, city and county, or local law enforcement agency (P03). -/
  facilityDetainsUnderLocalContract : Bool := false
  deriving DecidableEq, Repr

/-- Helper: actor is a city, county, city and county, or local law enforcement agency (P01, P02). -/
def isLocalActor (a : Actor) : Bool :=
  match a with
  | Actor.city => true
  | Actor.county => true
  | Actor.cityAndCounty => true
  | Actor.localLawEnforcement => true
  | Actor.otherPublicAgency => false

/-- Helper: "on and after January 1, 2018" (year 2018 or later). -/
def onOrAfter2018 (d : Date) : Bool :=
  decide (d.year ≥ 2018)

/-- True if the action is allowed under P01, P02 and P04 (not prohibited). Does NOT cover other law. For actions of kind `other`, true. -/
-- P01: "A city, county, city and county, or local law enforcement agency that does not, as of
-- January 1, 2018, have a contract ... shall not, on and after January 1, 2018, enter into a
-- contract with the federal government or any federal agency or a private corporation, to house
-- or detain in a locked detention facility noncitizens for purposes of civil immigration custody."
-- P02: "... that, as of January 1, 2018, has an existing contract ... shall not, on and after
-- January 1, 2018, renew or modify that contract in a manner that would expand the maximum number
-- of contract beds ... in a locked detention facility ..."
-- P04: "A city, county, city and county, or public agency shall not, on and after January 1, 2018,
-- approve or sign a deed ... or issue a permit ... by any private corporation, contractor, or
-- vendor to house or detain noncitizens for purposes of civil immigration proceedings unless ...
-- done both of the following: (1) notice ... at least 180 days before execution ...;
-- (2) Solicited and heard public comments ... in at least two separate meetings open to the public."
-- "unless" attaches to the whole P04 ban; "both" means notice AND meetings.
def actionAllowed (c : Case) : Bool :=
  match c.action with
  | Action.newContract =>
      !(isLocalActor c.actor && onOrAfter2018 c.actionDate && !c.hadContractAsOf2018 &&
        c.counterpartyFederalOrPrivate && c.lockedDetentionFacility && c.civilImmigrationPurpose)
  | Action.renewOrModifyContract =>
      !(isLocalActor c.actor && onOrAfter2018 c.actionDate && c.hadContractAsOf2018 &&
        c.counterpartyFederalOrPrivate && c.lockedDetentionFacility && c.civilImmigrationPurpose &&
        c.expandsMaxBeds)
  | Action.conveyanceOrPermit =>
      !(onOrAfter2018 c.actionDate && c.recipientIsPrivate && c.civilImmigrationPurpose) ||
      (decide (c.noticeDaysBeforeExecution ≥ 180) && decide (c.publicCommentMeetings ≥ 2))
  | Action.other => true

/-- True if the facility is subject to the California Public Records Act under P03. -/
-- "Any facility that detains a noncitizen pursuant to a contract with a city, county, city and
-- county, or a local law enforcement agency is subject to the California Public Records Act"
def subjectToPublicRecordsAct (c : Case) : Bool :=
  c.facilityDetainsUnderLocalContract

#guard actionAllowed { action := Action.newContract, actionDate := { year := 2018 }, counterpartyFederalOrPrivate := true, lockedDetentionFacility := true, civilImmigrationPurpose := true } = false
#guard actionAllowed { action := Action.newContract, actionDate := { year := 2017, month := 12, day := 31 }, counterpartyFederalOrPrivate := true, lockedDetentionFacility := true, civilImmigrationPurpose := true } = true
#guard actionAllowed { action := Action.newContract, actionDate := { year := 2019 }, hadContractAsOf2018 := true, counterpartyFederalOrPrivate := true, lockedDetentionFacility := true, civilImmigrationPurpose := true } = true
#guard actionAllowed { action := Action.newContract, actor := Actor.otherPublicAgency, actionDate := { year := 2019 }, counterpartyFederalOrPrivate := true, lockedDetentionFacility := true, civilImmigrationPurpose := true } = true
#guard actionAllowed { action := Action.renewOrModifyContract, actionDate := { year := 2019 }, hadContractAsOf2018 := true, counterpartyFederalOrPrivate := true, lockedDetentionFacility := true, civilImmigrationPurpose := true, expandsMaxBeds := true } = false
#guard actionAllowed { action := Action.renewOrModifyContract, actionDate := { year := 2019 }, hadContractAsOf2018 := true, counterpartyFederalOrPrivate := true, lockedDetentionFacility := true, civilImmigrationPurpose := true, expandsMaxBeds := false } = true
#guard actionAllowed { action := Action.conveyanceOrPermit, actionDate := { year := 2019 }, recipientIsPrivate := true, civilImmigrationPurpose := true, noticeDaysBeforeExecution := 180, publicCommentMeetings := 2 } = true
#guard actionAllowed { action := Action.conveyanceOrPermit, actionDate := { year := 2019 }, recipientIsPrivate := true, civilImmigrationPurpose := true, noticeDaysBeforeExecution := 179, publicCommentMeetings := 2 } = false
#guard actionAllowed { action := Action.conveyanceOrPermit, actionDate := { year := 2019 }, recipientIsPrivate := true, civilImmigrationPurpose := true, noticeDaysBeforeExecution := 180, publicCommentMeetings := 1 } = false
#guard actionAllowed { action := Action.conveyanceOrPermit, actor := Actor.otherPublicAgency, actionDate := { year := 2019 }, recipientIsPrivate := true, civilImmigrationPurpose := true } = false
#guard actionAllowed { action := Action.conveyanceOrPermit, actionDate := { year := 2019 }, recipientIsPrivate := true, civilImmigrationPurpose := false } = true
#guard actionAllowed { action := Action.other } = true
#guard subjectToPublicRecordsAct { facilityDetainsUnderLocalContract := true } = true
#guard subjectToPublicRecordsAct {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- new contract on 2018-01-01 (P01): on and after Jan 1 2018, no prior contract
#guard (actionAllowed {actor := Actor.city, action := Action.newContract, actionDate := {year := 2018, month := 1, day := 1}, counterpartyFederalOrPrivate := true, lockedDetentionFacility := true, civilImmigrationPurpose := true} == false)

-- new contract on 2017-12-31 (P01): before the date
#guard (actionAllowed {actor := Actor.city, action := Action.newContract, actionDate := {year := 2017, month := 12, day := 31}, counterpartyFederalOrPrivate := true, lockedDetentionFacility := true, civilImmigrationPurpose := true} == true)

-- new contract 2018-01-02 (P01): after the date
#guard (actionAllowed {actor := Actor.county, action := Action.newContract, actionDate := {year := 2018, month := 1, day := 2}, counterpartyFederalOrPrivate := true, lockedDetentionFacility := true, civilImmigrationPurpose := true} == false)

-- new contract, not locked (P01): P01 covers locked detention facility only
#guard (actionAllowed {actor := Actor.county, action := Action.newContract, actionDate := {year := 2020, month := 6, day := 1}, counterpartyFederalOrPrivate := true, lockedDetentionFacility := false, civilImmigrationPurpose := true} == true)

-- new contract, counterparty not federal/private (P01): counterparty must be federal or private corporation
#guard (actionAllowed {actor := Actor.localLawEnforcement, action := Action.newContract, actionDate := {year := 2020, month := 6, day := 1}, counterpartyFederalOrPrivate := false, lockedDetentionFacility := true, civilImmigrationPurpose := true} == true)

-- new contract, not civil immigration (P01): purpose must be civil immigration custody
#guard (actionAllowed {actor := Actor.cityAndCounty, action := Action.newContract, actionDate := {year := 2020, month := 6, day := 1}, counterpartyFederalOrPrivate := true, lockedDetentionFacility := true, civilImmigrationPurpose := false} == true)

-- new contract, local LE prohibited (P01): local law enforcement agency covered
#guard (actionAllowed {actor := Actor.localLawEnforcement, action := Action.newContract, actionDate := {year := 2020, month := 6, day := 1}, counterpartyFederalOrPrivate := true, lockedDetentionFacility := true, civilImmigrationPurpose := true} == false)

-- new contract, other public agency (P01): P01 lists only city, county, city and county, local law enforcement
#guard (actionAllowed {actor := Actor.otherPublicAgency, action := Action.newContract, actionDate := {year := 2020, month := 6, day := 1}, counterpartyFederalOrPrivate := true, lockedDetentionFacility := true, civilImmigrationPurpose := true} == true)

-- renew expanding beds 2020 (P02): cannot expand max beds
#guard (actionAllowed {actor := Actor.cityAndCounty, action := Action.renewOrModifyContract, actionDate := {year := 2020, month := 3, day := 1}, hadContractAsOf2018 := true, counterpartyFederalOrPrivate := true, lockedDetentionFacility := true, civilImmigrationPurpose := true, expandsMaxBeds := true} == false)

-- renew not expanding (P02): only expansion barred
#guard (actionAllowed {actor := Actor.cityAndCounty, action := Action.renewOrModifyContract, actionDate := {year := 2020, month := 3, day := 1}, hadContractAsOf2018 := true, counterpartyFederalOrPrivate := true, lockedDetentionFacility := true, civilImmigrationPurpose := true, expandsMaxBeds := false} == true)

-- renew expanding 2017-12-31 (P02): before the date
#guard (actionAllowed {actor := Actor.county, action := Action.renewOrModifyContract, actionDate := {year := 2017, month := 12, day := 31}, hadContractAsOf2018 := true, counterpartyFederalOrPrivate := true, lockedDetentionFacility := true, civilImmigrationPurpose := true, expandsMaxBeds := true} == true)

-- renew expanding 2018-01-01 (P02): on the date
#guard (actionAllowed {actor := Actor.county, action := Action.renewOrModifyContract, actionDate := {year := 2018, month := 1, day := 1}, hadContractAsOf2018 := true, counterpartyFederalOrPrivate := true, lockedDetentionFacility := true, civilImmigrationPurpose := true, expandsMaxBeds := true} == false)

-- conveyance 180 days 2 meetings (P04 P05 P06): at least 180 days and at least two meetings
#guard (actionAllowed {actor := Actor.city, action := Action.conveyanceOrPermit, actionDate := {year := 2019, month := 5, day := 1}, civilImmigrationPurpose := true, recipientIsPrivate := true, noticeDaysBeforeExecution := 180, publicCommentMeetings := 2} == true)

-- conveyance 179 days (P05): under 180 days
#guard (actionAllowed {actor := Actor.city, action := Action.conveyanceOrPermit, actionDate := {year := 2019, month := 5, day := 1}, civilImmigrationPurpose := true, recipientIsPrivate := true, noticeDaysBeforeExecution := 179, publicCommentMeetings := 2} == false)

-- conveyance 181 days 3 meetings (P05 P06): both exceeded
#guard (actionAllowed {actor := Actor.county, action := Action.conveyanceOrPermit, actionDate := {year := 2019, month := 5, day := 1}, civilImmigrationPurpose := true, recipientIsPrivate := true, noticeDaysBeforeExecution := 181, publicCommentMeetings := 3} == true)

-- conveyance 1 meeting (P06): fewer than two meetings
#guard (actionAllowed {actor := Actor.city, action := Action.conveyanceOrPermit, actionDate := {year := 2019, month := 5, day := 1}, civilImmigrationPurpose := true, recipientIsPrivate := true, noticeDaysBeforeExecution := 180, publicCommentMeetings := 1} == false)

-- conveyance enough notice no meetings (P05 P06): both required
#guard (actionAllowed {actor := Actor.county, action := Action.conveyanceOrPermit, actionDate := {year := 2019, month := 5, day := 1}, civilImmigrationPurpose := true, recipientIsPrivate := true, noticeDaysBeforeExecution := 200, publicCommentMeetings := 0} == false)

-- conveyance other public agency no steps (P04): public agency covered by P04
#guard (actionAllowed {actor := Actor.otherPublicAgency, action := Action.conveyanceOrPermit, actionDate := {year := 2019, month := 5, day := 1}, civilImmigrationPurpose := true, recipientIsPrivate := true} == false)

-- conveyance before 2018 (P04): applies on and after Jan 1 2018
#guard (actionAllowed {actor := Actor.city, action := Action.conveyanceOrPermit, actionDate := {year := 2017, month := 12, day := 31}, civilImmigrationPurpose := true, recipientIsPrivate := true} == true)

-- conveyance not immigration (P04): only for detaining noncitizens for civil immigration
#guard (actionAllowed {actor := Actor.city, action := Action.conveyanceOrPermit, actionDate := {year := 2019, month := 5, day := 1}, civilImmigrationPurpose := false, recipientIsPrivate := true} == true)

-- other action (P01): not regulated
#guard (actionAllowed {actor := Actor.city, action := Action.other, actionDate := {year := 2020, month := 1, day := 1}, civilImmigrationPurpose := true, counterpartyFederalOrPrivate := true, lockedDetentionFacility := true} == true)

-- PRA applies (P03): facility under local contract
#guard (subjectToPublicRecordsAct {facilityDetainsUnderLocalContract := true} == true)

-- PRA not applies (P03): no local contract
#guard (subjectToPublicRecordsAct {facilityDetainsUnderLocalContract := false} == false)

end CaliforniaLaw.CIV.S1670_9
