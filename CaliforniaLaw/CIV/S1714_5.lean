/-!
# Civil Code § 1714.5

Status: **passed**

## The law

Stats. 2009, Ch. 27, Sec. 1 (SB 39, 2009-10 session). In force from 2009-08-06.

**P01** (a) There shall be no liability on the part of one, including the State of California, county, city and county, city or any other political subdivision of the State of California, who owns or maintains any building or premises which have been designated as a shelter from destructive operations or attacks by enemies of the United States by any disaster council or any public office, body, or officer of this state or of the United States, or which have been designated
or are used as mass care centers, first aid stations, temporary hospital annexes, or as other necessary facilities for mitigating the effects of a natural, manmade, or war-caused emergency, for any injuries arising out of the use thereof for such purposes sustained by any person while in or upon said building or premises as a result of the condition of said building or premises or as a result of any act or omission, or in any way arising from the designation of such premises as a shelter, or the designation or use thereof as a mass care center, first aid station, temporary hospital annex, or other necessary facility for emergency purposes, except a willful act, of such owner or occupant or his or her servants, agents or employees when such person has entered or gone upon or into said building or premises for the purpose of seeking refuge, treatment, care, or assistance therein during destructive operations or attacks by enemies of the United States or during tests ordered by lawful authority or during a
natural or manmade emergency.

**P02** (b) Notwithstanding any other provision of law, no disaster service worker who is performing disaster services during a state of war emergency, a state of emergency, or a local emergency, as such emergencies are defined in Section 8558 of the Government Code, shall be liable for civil damages on account of personal injury to or death of any person or damage to property resulting from any act or omission while performing disaster services anywhere within any jurisdiction covered by such emergency, except one that is willful.

**P03** (c) For purposes of this subdivision, a disaster service worker shall be performing disaster services when acting within the scope of the disaster service worker’s responsibilities under the authority of the governmental emergency organization.

**P04** (d) For purposes of
this subdivision, “governmental emergency organization” shall mean the emergency organization of any state, city, city and county, county, district, or other local governmental agency or public agency, which is authorized pursuant to the California Emergency Services Act (Chapter 7 (commencing with Section 8550) of Division 1 of Title 2 of the Government Code).

**P05** (e) Nothing in this section shall be construed to alter any existing legal duties or obligations.

**P06** The amendments to this section made by the act amending this section shall apply exclusively to any legal action filed on or after the effective date of the act.
-/

/-!
## Choices made where the text is open

- P06 says the amendments apply "exclusively" to actions filed on or after the effective date. For earlier filings the rules return false (no protection from this version); the older law is not in the section. Confirm this is wanted.
- The willful-act exception in (a) is read as covering willful acts of the owner, occupant, or their servants, agents or employees, and as removing the whole immunity.
- In (b) the exception "except one that is willful" is read as the worker's own willful act or omission.
- The (a) conditions (designation, seeking refuge, injury arising from emergency use) are all required together; the text lists several alternative causes ("condition", "act or omission", "designation"), all folded into one fact injuryArisesFromEmergencyUse.
- Header facts: no field for the effective date in other forms; 2009-08-06 is taken from the header.
- Whether "disaster service worker" status and Gov. Code 8558 emergencies are met are facts supplied by the caller; the section text does not define them.
- Actions filed before 2009-08-06 (e.g. 2009-08-05): P06 says only that the amendments do not apply; the section does not say what the prior law provided, so whether immunity exists for such filings cannot be determined from the words.
-/

/-!
## Points a checker marked as unclear or missing

- P06 says the amendments apply only to actions filed on or after the act's effective date (taken as 2009-08-06). For earlier filings the code returns false for both immunities. The section text does not say which parts were amended or what the earlier law provided, so 'this version gives no protection' is a fair reading. It does not show that no immunity exists under prior law.
- premisesDesignatedOrUsedForEmergency merges two conditions: a shelter designation, which must come from a disaster council or public office, and a designation or use as a mass care center or similar facility. The caller must apply the designating-authority condition before setting the field.
- the section does not give the immunity that applied under the pre-2009 version, so it cannot be modelled for actions filed before 2009-08-06.
-/

namespace CaliforniaLaw.CIV.S1714_5

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2009
  /-- Month 1-12. -/
  month : Nat := 8
  /-- Day of month. -/
  day : Nat := 6
  deriving DecidableEq, Repr

/-- Facts about an injury claim. -/
structure Case where
  /-- Date the legal action was filed. The amendments apply only to actions filed on or after 2009-08-06 (P06). -/
  filingDate : Date := {}
  /-- Defendant owns or maintains the building or premises (including state or a local government) (P01). -/
  defendantOwnsOrMaintainsPremises : Bool := false
  /-- Premises designated as a shelter from enemy attacks by a disaster council or public office/body/officer, or designated or used as a mass care center, first aid station, temporary hospital annex, or other necessary emergency facility (P01). -/
  premisesDesignatedOrUsedForEmergency : Bool := false
  /-- The injured person was in or on the premises seeking refuge, treatment, care, or assistance during attacks, ordered tests, or a natural or manmade emergency (P01). -/
  injuredSeekingRefuge : Bool := false
  /-- The injury arose from the use of the premises for such purposes, its condition, an act or omission, or the designation (P01). -/
  injuryArisesFromEmergencyUse : Bool := false
  /-- The owner/occupant or their servants, agents or employees committed a willful act (P01). -/
  ownerSideWillfulAct : Bool := false
  /-- Defendant is a disaster service worker (P02). -/
  isDisasterServiceWorker : Bool := false
  /-- A state of war emergency, state of emergency, or local emergency (Gov. Code 8558) existed, and the act was within the covered jurisdiction (P02). -/
  emergencyDeclaredAndInJurisdiction : Bool := false
  /-- The worker acted within the scope of their responsibilities under the authority of a governmental emergency organization authorized under the California Emergency Services Act (P03, P04). -/
  actingWithinScopeUnderEmergencyOrganization : Bool := false
  /-- The worker's act or omission was willful (P02). -/
  workerWillfulAct : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the action was filed on or after 2009-08-06, the date from which the amendments apply. -/
-- "The amendments to this section ... shall apply exclusively to any legal action filed on or after
-- the effective date of the act." Effective date taken as 2009-08-06 per the header.
-- For earlier filings this version gives no protection (earlier law is not in the section).
def filedOnOrAfterEffective (c : Case) : Bool :=
  c.filingDate.year > 2009 ||
    (c.filingDate.year == 2009 &&
      (c.filingDate.month > 8 || (c.filingDate.month == 8 && c.filingDate.day >= 6)))

/-- True if subdivision (a) bars liability of the owner/maintainer for the injury. Does NOT cover liability from other law or willful-act proof beyond the given field. -/
-- "There shall be no liability on the part of one ... who owns or maintains any building or premises
-- which have been designated as a shelter ... or ... as mass care centers, first aid stations, ...
-- for any injuries arising out of the use thereof for such purposes ... except a willful act, of such
-- owner or occupant or his or her servants, agents or employees when such person has entered ... for
-- the purpose of seeking refuge, treatment, care, or assistance therein ..."
-- The "except a willful act" attaches to the liability bar as a whole.
def premisesOwnerImmune (c : Case) : Bool :=
  filedOnOrAfterEffective c && c.defendantOwnsOrMaintainsPremises &&
    c.premisesDesignatedOrUsedForEmergency && c.injuredSeekingRefuge &&
    c.injuryArisesFromEmergencyUse && !c.ownerSideWillfulAct

/-- True if subdivision (b) bars civil damages liability of the disaster service worker. Does NOT cover other legal duties (P05) or public entity liability. -/
-- "no disaster service worker who is performing disaster services during a state of war emergency, a
-- state of emergency, or a local emergency ... shall be liable for civil damages ... except one that is willful."
-- (c) "performing disaster services when acting within the scope of the disaster service worker's
-- responsibilities under the authority of the governmental emergency organization."
def disasterWorkerImmune (c : Case) : Bool :=
  filedOnOrAfterEffective c && c.isDisasterServiceWorker &&
    c.emergencyDeclaredAndInJurisdiction &&
    c.actingWithinScopeUnderEmergencyOrganization && !c.workerWillfulAct

def fullPremises : Case :=
  { defendantOwnsOrMaintainsPremises := true, premisesDesignatedOrUsedForEmergency := true,
    injuredSeekingRefuge := true, injuryArisesFromEmergencyUse := true }

def fullWorker : Case :=
  { isDisasterServiceWorker := true, emergencyDeclaredAndInJurisdiction := true,
    actingWithinScopeUnderEmergencyOrganization := true }

#guard premisesOwnerImmune fullPremises = true
#guard premisesOwnerImmune { fullPremises with ownerSideWillfulAct := true } = false
#guard premisesOwnerImmune { fullPremises with injuredSeekingRefuge := false } = false
#guard premisesOwnerImmune { fullPremises with filingDate := { year := 2009, month := 8, day := 5 } } = false
#guard premisesOwnerImmune { fullPremises with filingDate := { year := 2009, month := 8, day := 6 } } = true
#guard premisesOwnerImmune { fullPremises with filingDate := { year := 2009, month := 9, day := 1 } } = true
#guard premisesOwnerImmune { fullPremises with filingDate := { year := 2008, month := 12, day := 31 } } = false
#guard disasterWorkerImmune fullWorker = true
#guard disasterWorkerImmune { fullWorker with workerWillfulAct := true } = false
#guard disasterWorkerImmune { fullWorker with actingWithinScopeUnderEmergencyOrganization := false } = false
#guard disasterWorkerImmune { fullWorker with emergencyDeclaredAndInJurisdiction := false } = false
#guard disasterWorkerImmune { fullWorker with filingDate := { year := 2009, month := 8, day := 5 } } = false
#guard disasterWorkerImmune { fullWorker with filingDate := { year := 2010, month := 1, day := 1 } } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- owner immune, filed on effective date (P01 P06): all elements of (a) met, filed on effective date
#guard (premisesOwnerImmune {filingDate := {year := 2009, month := 8, day := 6}, defendantOwnsOrMaintainsPremises := true, premisesDesignatedOrUsedForEmergency := true, injuredSeekingRefuge := true, injuryArisesFromEmergencyUse := true} == true)

-- owner immune, filed day after (P01 P06): filed after effective date
#guard (premisesOwnerImmune {filingDate := {year := 2009, month := 8, day := 7}, defendantOwnsOrMaintainsPremises := true, premisesDesignatedOrUsedForEmergency := true, injuredSeekingRefuge := true, injuryArisesFromEmergencyUse := true} == true)

-- owner immune, filed 2020 (P01 P06): later filing
#guard (premisesOwnerImmune {filingDate := {year := 2020, month := 1, day := 1}, defendantOwnsOrMaintainsPremises := true, premisesDesignatedOrUsedForEmergency := true, injuredSeekingRefuge := true, injuryArisesFromEmergencyUse := true} == true)

-- owner willful act (P01): except a willful act
#guard (premisesOwnerImmune {defendantOwnsOrMaintainsPremises := true, premisesDesignatedOrUsedForEmergency := true, injuredSeekingRefuge := true, injuryArisesFromEmergencyUse := true, ownerSideWillfulAct := true} == false)

-- premises not designated (P01): premises must be designated or used for emergency
#guard (premisesOwnerImmune {defendantOwnsOrMaintainsPremises := true, injuredSeekingRefuge := true, injuryArisesFromEmergencyUse := true} == false)

-- injured not seeking refuge (P01): person must have entered seeking refuge, care, etc.
#guard (premisesOwnerImmune {defendantOwnsOrMaintainsPremises := true, premisesDesignatedOrUsedForEmergency := true, injuryArisesFromEmergencyUse := true} == false)

-- injury not from emergency use (P01): injury must arise from use/condition/act/designation
#guard (premisesOwnerImmune {defendantOwnsOrMaintainsPremises := true, premisesDesignatedOrUsedForEmergency := true, injuredSeekingRefuge := true} == false)

-- defendant not owner (P01): immunity is for one who owns or maintains
#guard (premisesOwnerImmune {premisesDesignatedOrUsedForEmergency := true, injuredSeekingRefuge := true, injuryArisesFromEmergencyUse := true} == false)

-- worker willful does not affect owner (P01 P02): only owner-side willful act defeats (a)
#guard (premisesOwnerImmune {defendantOwnsOrMaintainsPremises := true, premisesDesignatedOrUsedForEmergency := true, injuredSeekingRefuge := true, injuryArisesFromEmergencyUse := true, workerWillfulAct := true} == true)

-- worker immune, on effective date (P02 P03 P06): all elements of (b) met
#guard (disasterWorkerImmune {filingDate := {year := 2009, month := 8, day := 6}, isDisasterServiceWorker := true, emergencyDeclaredAndInJurisdiction := true, actingWithinScopeUnderEmergencyOrganization := true} == true)

-- worker immune, filed day after (P02 P06): filed after effective date
#guard (disasterWorkerImmune {filingDate := {year := 2009, month := 8, day := 7}, isDisasterServiceWorker := true, emergencyDeclaredAndInJurisdiction := true, actingWithinScopeUnderEmergencyOrganization := true} == true)

-- worker willful (P02): except one that is willful
#guard (disasterWorkerImmune {isDisasterServiceWorker := true, emergencyDeclaredAndInJurisdiction := true, actingWithinScopeUnderEmergencyOrganization := true, workerWillfulAct := true} == false)

-- no emergency (P02): must be during an emergency within covered jurisdiction
#guard (disasterWorkerImmune {isDisasterServiceWorker := true, actingWithinScopeUnderEmergencyOrganization := true} == false)

-- outside scope (P02 P03): not performing disaster services unless within scope under governmental emergency organization
#guard (disasterWorkerImmune {isDisasterServiceWorker := true, emergencyDeclaredAndInJurisdiction := true} == false)

-- not a disaster worker (P02): must be disaster service worker
#guard (disasterWorkerImmune {emergencyDeclaredAndInJurisdiction := true, actingWithinScopeUnderEmergencyOrganization := true} == false)

-- owner willful does not affect worker (P01 P02): only worker's own willful act defeats (b)
#guard (disasterWorkerImmune {isDisasterServiceWorker := true, emergencyDeclaredAndInJurisdiction := true, actingWithinScopeUnderEmergencyOrganization := true, ownerSideWillfulAct := true} == true)

-- both immunities at once (P01 P02): both subdivisions independently satisfied
#guard (premisesOwnerImmune {defendantOwnsOrMaintainsPremises := true, premisesDesignatedOrUsedForEmergency := true, injuredSeekingRefuge := true, injuryArisesFromEmergencyUse := true, isDisasterServiceWorker := true, emergencyDeclaredAndInJurisdiction := true, actingWithinScopeUnderEmergencyOrganization := true} && disasterWorkerImmune {defendantOwnsOrMaintainsPremises := true, premisesDesignatedOrUsedForEmergency := true, injuredSeekingRefuge := true, injuryArisesFromEmergencyUse := true, isDisasterServiceWorker := true, emergencyDeclaredAndInJurisdiction := true, actingWithinScopeUnderEmergencyOrganization := true})

end CaliforniaLaw.CIV.S1714_5
