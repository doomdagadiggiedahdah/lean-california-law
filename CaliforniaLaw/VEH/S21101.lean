/-!
# Vehicle Code § 21101

Status: **passed**

## The law

Stats. 2022, Ch. 28, Sec. 154 (SB 1380, 2021-22 session). In force from 2023-01-01.

**P01** Local authorities, for those highways under their jurisdiction, may adopt rules and regulations by ordinance or resolution, except as provided in subdivision (f), on the following matters:

**P02** (a) Closing any highway to vehicular traffic when, in the opinion of the legislative body having jurisdiction, the highway is either of the following:

**P03** (1) No longer needed for vehicular traffic.

**P04** (2) The closure is in the interests of public safety and all of the following conditions and requirements are met:

**P05** (A) The street proposed
for closure is located in a county with a population of 6,000,000 or more.

**P06** (B) The street has an unsafe volume of traffic and a significant incidence of crime.

**P07** (C) The affected local authority conducts a public hearing on the proposed street closure.

**P08** (D) Notice of the hearing is provided to residents and owners of property adjacent to the street proposed for closure.

**P09** (E) The local authority makes a finding that closure of the street likely would result in a reduced rate of crime.

**P10** (b) Designating any highway as a through highway and requiring that all vehicles observe official traffic control
devices before entering or crossing the highway or designating any intersection as a stop intersection and requiring all vehicles to stop at one or more entrances to the intersection.

**P11** (c) Prohibiting the use of particular highways by certain vehicles, except as otherwise provided by the Public Utilities Commission pursuant to Article 2 (commencing with Section 1031) of Chapter 5 of Part 1 of Division 1 of the Public Utilities Code.

**P12** (d) Closing particular streets during regular school hours for the purpose of conducting automobile driver training programs in the secondary schools and colleges of this state.

**P13** (e) Temporarily closing a portion of any street for celebrations, parades, local special events, and other purposes when,
in the opinion of local authorities having jurisdiction or a public officer or employee that the local authority designates by resolution, the closing is necessary for the safety and protection of persons who are to use that portion of the street during the temporary closing.

**P14** (f) Implementing a slow streets program.

**P15** For purposes of this section, a “slow streets program” may include closures to vehicular traffic or through vehicular traffic of neighborhood local streets with connections to citywide bicycle networks, destinations, such as a business district, that are within walking distance, or green space.

**P16** A local authority may implement a slow streets program by adopting an ordinance that provides for the closing of streets to vehicular traffic or limiting access and speed on a street using roadway design features, including, but not limited
to, islands, curbs, or traffic barriers.

**P17** A local authority may implement a slow streets program if it meets all of the following requirements:

**P18** (1) Conducts an outreach and engagement process that includes notification to residents and owners of property abutting any street being considered for inclusion in the slow streets program.

**P19** (2) Determines that the closure or traffic restriction leaves a sufficient portion of the streets in the surrounding area for other public uses, including vehicular, pedestrian, and bicycle traffic.

**P20** (3) Provides advance notice of the closure or traffic restriction to residents and owners of property abutting the street.

**P21** (4) Clearly
designates the street closure or traffic restriction with signage in compliance with the California Manual on Uniform Traffic Control Devices.

**P22** (5) Determines that the closure or traffic restriction is necessary for the safety and protection of persons who are to use that portion of the street during the closure or traffic restriction.

**P23** (6) Maintains a publically available internet website with information about its slow streets program, a list of streets that are included in the program or are being evaluated for inclusion in the program, and instructions for participating in the public engagement process.

**P24** (g) Prohibiting entry to, or exit from, or both, from any street by means of islands, curbs, traffic barriers, or other roadway
design features to implement the circulation element of a general plan adopted pursuant to Article 6 (commencing with Section 65350) of Chapter 3 of Division 1 of Title 7 of the Government Code.

**P25** The rules and regulations authorized by this subdivision shall be consistent with the responsibility of local government to provide for the health and safety of its citizens.
-/

/-!
## Choices made where the text is open

- P01 says "by ordinance or resolution, except as provided in subdivision (f)". For slow streets I required an ordinance (P16) and not the generic ordinance-or-resolution fact; unclear whether the exception also removes resolutions or other requirements. Confirm.
- Slow streets still requires the highway to be under the authority's jurisdiction (P01 lead-in). Confirm.
- P25 says rules "authorized by this subdivision" must be consistent with local government's health and safety responsibility; it sits after (g), so it is unclear whether it governs only (g) or all of the section. Not modelled.
- P03 and (e) rest on the "opinion" of the legislative body or designated officer; whether an opinion is reasonable is left to a court. I take the Boolean fact as given.
- The (e) temporary closure: the header has no fact that the closure is in fact temporary or that the officer was designated by resolution; only opinionNecessaryForSafety is used. Possibly missing from the header.
- (d) driver training: the header has one combined fact; whether the school is secondary or college is not separately checked.
- Slow streets: whether adoption by ordinance (P16) or by ordinance/resolution (P01, which says "except as provided in subdivision (f)") is required, given P17 lets an authority implement a program if it meets the six listed requirements.
- (a)(2): whether the legislative body must also hold the opinion that closure is in the interests of public safety; there is no field for it.
- Temporary event or driver training closures not adopted by ordinance or resolution (e.g. a closing by a designated officer under (e)).
-/

/-!
## Points a checker marked as unclear or missing

- for slow streets, the ordinance-or-resolution flag is not required and the slow-streets ordinance flag is used instead, consistent with P01 'except as provided in subdivision (f)' and P16.
- (a)(2) also requires that the closure be 'in the interests of public safety' in the legislative body's opinion; no separate fact exists for this, and the listed conditions are treated as sufficient.
-/

namespace CaliforniaLaw.VEH.S21101

/-- Basis claimed for closing a highway to vehicular traffic. -/
inductive Basis where
  /-- Highway no longer needed for vehicular traffic, in the legislative body's opinion (a)(1). -/
  | noLongerNeeded
  /-- Closure in the interests of public safety (a)(2). -/
  | publicSafetyCrime
  /-- Temporary closing for celebrations, parades, special events (e). -/
  | temporaryEvent
  /-- Closing during regular school hours for driver training (d). -/
  | driverTraining
  /-- Slow streets program (f). -/
  | slowStreets
  deriving DecidableEq, Repr

/-- Facts about a local authority's proposed street closure (VEH 21101). -/
structure Case where
  /-- Basis of closure. -/
  basis : Basis := Basis.noLongerNeeded
  /-- The local authority acts by ordinance or resolution (P01). -/
  byOrdinanceOrResolution : Bool := false
  /-- The highway is under the local authority's jurisdiction (P01). -/
  underJurisdiction : Bool := false
  /-- Legislative body is of the opinion the highway is no longer needed (P03). -/
  opinionNoLongerNeeded : Bool := false
  /-- County population (P05). -/
  countyPopulation : Nat := 0
  /-- Street has unsafe traffic volume (P06). -/
  unsafeTrafficVolume : Bool := false
  /-- Street has a significant incidence of crime (P06). -/
  significantCrime : Bool := false
  /-- Public hearing held (P07). -/
  publicHearingHeld : Bool := false
  /-- Notice of hearing given to adjacent residents and owners (P08). -/
  hearingNoticeGiven : Bool := false
  /-- Finding that closure likely reduces crime (P09). -/
  findingReducedCrime : Bool := false
  /-- Closure is temporary, and the authority or designated officer opined it is necessary for safety and protection of users (e, P13). -/
  opinionNecessaryForSafety : Bool := false
  /-- Closure is during regular school hours only, for secondary school or college driver training (d). -/
  duringSchoolHoursForTraining : Bool := false
  /-- Adopted by ordinance (slow streets, P16). -/
  slowStreetsOrdinance : Bool := false
  /-- Outreach and engagement including notice to abutting residents and owners (P18). -/
  outreachDone : Bool := false
  /-- Determined sufficient remaining streets for other public uses (P19). -/
  sufficientOtherStreets : Bool := false
  /-- Advance notice given to abutting residents and owners (P20). -/
  advanceNoticeGiven : Bool := false
  /-- Signage complies with the California MUTCD (P21). -/
  signageCompliant : Bool := false
  /-- Determined necessary for safety and protection of users (P22). -/
  determinedNecessaryForSafety : Bool := false
  /-- Maintains the required public website (P23). -/
  websiteMaintained : Bool := false
  deriving DecidableEq, Repr

/- (a)(2): "The closure is in the interests of public safety and all of the following conditions and requirements are met:
   (A) ... county with a population of 6,000,000 or more. (B) The street has an unsafe volume of traffic and a significant incidence of crime.
   (C) ... public hearing ... (D) Notice of the hearing ... (E) ... finding that closure of the street likely would result in a reduced rate of crime." -/
def publicSafetyMet (c : Case) : Bool :=
  decide (c.countyPopulation ≥ 6000000) && c.unsafeTrafficVolume && c.significantCrime
    && c.publicHearingHeld && c.hearingNoticeGiven && c.findingReducedCrime

/- (f) "A local authority may implement a slow streets program if it meets all of the following requirements: (1) ... outreach ... (2) ... sufficient portion
   of the streets ... (3) ... advance notice ... (4) ... signage ... (5) ... necessary for the safety ... (6) ... website".
   "may implement a slow streets program by adopting an ordinance". -/
def slowStreetsMet (c : Case) : Bool :=
  c.slowStreetsOrdinance && c.outreachDone && c.sufficientOtherStreets && c.advanceNoticeGiven
    && c.signageCompliant && c.determinedNecessaryForSafety && c.websiteMaintained

/- (a)(1) no longer needed (in legislative body's opinion); (a)(2) public safety conditions; (e) temporary closing, opinion of necessity for safety;
   (d) "Closing particular streets during regular school hours for the purpose of conducting automobile driver training programs". -/
def basisMet (c : Case) : Bool :=
  match c.basis with
  | Basis.noLongerNeeded => c.opinionNoLongerNeeded
  | Basis.publicSafetyCrime => publicSafetyMet c
  | Basis.temporaryEvent => c.opinionNecessaryForSafety
  | Basis.driverTraining => c.duringSchoolHoursForTraining
  | Basis.slowStreets => slowStreetsMet c

/- P01: "Local authorities, for those highways under their jurisdiction, may adopt rules and regulations by ordinance or resolution, except as provided in subdivision (f)".
   Reading: slow streets goes by the (f) route (ordinance required, in slowStreetsMet) so the ordinance-or-resolution fact is not separately required there. -/
/-- Whether the local authority may close the street to vehicular traffic on the stated basis. Does NOT cover subdivisions (b), (c), (g). -/
def closureAuthorized (c : Case) : Bool :=
  c.underJurisdiction &&
    (match c.basis with
     | Basis.slowStreets => basisMet c
     | _ => c.byOrdinanceOrResolution && basisMet c)

def ok : Case := { byOrdinanceOrResolution := true, underJurisdiction := true }

#guard closureAuthorized { ok with basis := Basis.noLongerNeeded, opinionNoLongerNeeded := true } = true
#guard closureAuthorized { ok with basis := Basis.noLongerNeeded } = false
#guard closureAuthorized { ok with basis := Basis.noLongerNeeded, opinionNoLongerNeeded := true, underJurisdiction := false } = false
#guard closureAuthorized { ok with basis := Basis.noLongerNeeded, opinionNoLongerNeeded := true, byOrdinanceOrResolution := false } = false
#guard closureAuthorized { ok with basis := Basis.publicSafetyCrime, countyPopulation := 6000000, unsafeTrafficVolume := true, significantCrime := true, publicHearingHeld := true, hearingNoticeGiven := true, findingReducedCrime := true } = true
#guard closureAuthorized { ok with basis := Basis.publicSafetyCrime, countyPopulation := 5999999, unsafeTrafficVolume := true, significantCrime := true, publicHearingHeld := true, hearingNoticeGiven := true, findingReducedCrime := true } = false
#guard closureAuthorized { ok with basis := Basis.publicSafetyCrime, countyPopulation := 6000001, unsafeTrafficVolume := true, significantCrime := false, publicHearingHeld := true, hearingNoticeGiven := true, findingReducedCrime := true } = false
#guard closureAuthorized { ok with basis := Basis.publicSafetyCrime, countyPopulation := 6000000, unsafeTrafficVolume := true, significantCrime := true, publicHearingHeld := true, hearingNoticeGiven := false, findingReducedCrime := true } = false
#guard closureAuthorized { ok with basis := Basis.temporaryEvent, opinionNecessaryForSafety := true } = true
#guard closureAuthorized { ok with basis := Basis.temporaryEvent } = false
#guard closureAuthorized { ok with basis := Basis.driverTraining, duringSchoolHoursForTraining := true } = true
#guard closureAuthorized { ok with basis := Basis.slowStreets, slowStreetsOrdinance := true, outreachDone := true, sufficientOtherStreets := true, advanceNoticeGiven := true, signageCompliant := true, determinedNecessaryForSafety := true, websiteMaintained := true } = true
#guard closureAuthorized { ok with basis := Basis.slowStreets, slowStreetsOrdinance := true, outreachDone := true, sufficientOtherStreets := true, advanceNoticeGiven := true, signageCompliant := true, determinedNecessaryForSafety := true, websiteMaintained := false } = false
#guard closureAuthorized { ok with basis := Basis.slowStreets, slowStreetsOrdinance := false, outreachDone := true, sufficientOtherStreets := true, advanceNoticeGiven := true, signageCompliant := true, determinedNecessaryForSafety := true, websiteMaintained := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no longer needed (P01 P02 P03): (a)(1)
#guard (closureAuthorized {basis := Basis.noLongerNeeded, byOrdinanceOrResolution := true, underJurisdiction := true, opinionNoLongerNeeded := true} == true)

-- no longer needed, no opinion (P02 P03): opinion required
#guard (closureAuthorized {basis := Basis.noLongerNeeded, byOrdinanceOrResolution := true, underJurisdiction := true, opinionNoLongerNeeded := false} == false)

-- no longer needed, not jurisdiction (P01): only highways under their jurisdiction
#guard (closureAuthorized {basis := Basis.noLongerNeeded, byOrdinanceOrResolution := true, underJurisdiction := false, opinionNoLongerNeeded := true} == false)

-- no longer needed, no ordinance (P01): by ordinance or resolution
#guard (closureAuthorized {basis := Basis.noLongerNeeded, byOrdinanceOrResolution := false, underJurisdiction := true, opinionNoLongerNeeded := true} == false)

-- safety, pop exactly 6,000,000 (P04 P05 P06 P07 P08 P09): 6,000,000 or more
#guard (closureAuthorized {basis := Basis.publicSafetyCrime, byOrdinanceOrResolution := true, underJurisdiction := true, countyPopulation := 6000000, unsafeTrafficVolume := true, significantCrime := true, publicHearingHeld := true, hearingNoticeGiven := true, findingReducedCrime := true} == true)

-- safety, pop 5,999,999 (P05): under 6,000,000
#guard (closureAuthorized {basis := Basis.publicSafetyCrime, byOrdinanceOrResolution := true, underJurisdiction := true, countyPopulation := 5999999, unsafeTrafficVolume := true, significantCrime := true, publicHearingHeld := true, hearingNoticeGiven := true, findingReducedCrime := true} == false)

-- safety, pop 6,000,001 (P05): over 6,000,000
#guard (closureAuthorized {basis := Basis.publicSafetyCrime, byOrdinanceOrResolution := true, underJurisdiction := true, countyPopulation := 6000001, unsafeTrafficVolume := true, significantCrime := true, publicHearingHeld := true, hearingNoticeGiven := true, findingReducedCrime := true} == true)

-- safety, no crime (P06): both traffic and crime needed
#guard (closureAuthorized {basis := Basis.publicSafetyCrime, byOrdinanceOrResolution := true, underJurisdiction := true, countyPopulation := 6000000, unsafeTrafficVolume := true, significantCrime := false, publicHearingHeld := true, hearingNoticeGiven := true, findingReducedCrime := true} == false)

-- safety, no unsafe traffic (P06): both traffic and crime needed
#guard (closureAuthorized {basis := Basis.publicSafetyCrime, byOrdinanceOrResolution := true, underJurisdiction := true, countyPopulation := 6000000, unsafeTrafficVolume := false, significantCrime := true, publicHearingHeld := true, hearingNoticeGiven := true, findingReducedCrime := true} == false)

-- safety, no hearing (P07): hearing required
#guard (closureAuthorized {basis := Basis.publicSafetyCrime, byOrdinanceOrResolution := true, underJurisdiction := true, countyPopulation := 6000000, unsafeTrafficVolume := true, significantCrime := true, publicHearingHeld := false, hearingNoticeGiven := true, findingReducedCrime := true} == false)

-- safety, no notice (P08): notice required
#guard (closureAuthorized {basis := Basis.publicSafetyCrime, byOrdinanceOrResolution := true, underJurisdiction := true, countyPopulation := 6000000, unsafeTrafficVolume := true, significantCrime := true, publicHearingHeld := true, hearingNoticeGiven := false, findingReducedCrime := true} == false)

-- safety, no finding (P09): finding required
#guard (closureAuthorized {basis := Basis.publicSafetyCrime, byOrdinanceOrResolution := true, underJurisdiction := true, countyPopulation := 6000000, unsafeTrafficVolume := true, significantCrime := true, publicHearingHeld := true, hearingNoticeGiven := true, findingReducedCrime := false} == false)

-- noLongerNeeded basis with crime facts only (P02 P03 P04): stated basis not met
#guard (closureAuthorized {basis := Basis.noLongerNeeded, byOrdinanceOrResolution := true, underJurisdiction := true, opinionNoLongerNeeded := false, countyPopulation := 7000000, unsafeTrafficVolume := true, significantCrime := true, publicHearingHeld := true, hearingNoticeGiven := true, findingReducedCrime := true} == false)

-- temporary event (P13): (e)
#guard (closureAuthorized {basis := Basis.temporaryEvent, byOrdinanceOrResolution := true, underJurisdiction := true, opinionNecessaryForSafety := true} == true)

-- temporary event, no safety opinion (P13): opinion of necessity required
#guard (closureAuthorized {basis := Basis.temporaryEvent, byOrdinanceOrResolution := true, underJurisdiction := true, opinionNecessaryForSafety := false} == false)

-- driver training (P12): (d)
#guard (closureAuthorized {basis := Basis.driverTraining, byOrdinanceOrResolution := true, underJurisdiction := true, duringSchoolHoursForTraining := true} == true)

-- driver training, outside hours (P12): regular school hours only
#guard (closureAuthorized {basis := Basis.driverTraining, byOrdinanceOrResolution := true, underJurisdiction := true, duringSchoolHoursForTraining := false} == false)

-- slow streets, all met (P14 P16 P17 P18 P19 P20 P21 P22 P23): (f) all requirements
#guard (closureAuthorized {basis := Basis.slowStreets, byOrdinanceOrResolution := true, underJurisdiction := true, slowStreetsOrdinance := true, outreachDone := true, sufficientOtherStreets := true, advanceNoticeGiven := true, signageCompliant := true, determinedNecessaryForSafety := true, websiteMaintained := true} == true)

-- slow streets, no website (P23): all requirements
#guard (closureAuthorized {basis := Basis.slowStreets, byOrdinanceOrResolution := true, underJurisdiction := true, slowStreetsOrdinance := true, outreachDone := true, sufficientOtherStreets := true, advanceNoticeGiven := true, signageCompliant := true, determinedNecessaryForSafety := true, websiteMaintained := false} == false)

-- slow streets, no outreach (P18): all requirements
#guard (closureAuthorized {basis := Basis.slowStreets, byOrdinanceOrResolution := true, underJurisdiction := true, slowStreetsOrdinance := true, outreachDone := false, sufficientOtherStreets := true, advanceNoticeGiven := true, signageCompliant := true, determinedNecessaryForSafety := true, websiteMaintained := true} == false)

-- slow streets, signage not compliant (P21): all requirements
#guard (closureAuthorized {basis := Basis.slowStreets, byOrdinanceOrResolution := true, underJurisdiction := true, slowStreetsOrdinance := true, outreachDone := true, sufficientOtherStreets := true, advanceNoticeGiven := true, signageCompliant := false, determinedNecessaryForSafety := true, websiteMaintained := true} == false)

end CaliforniaLaw.VEH.S21101
