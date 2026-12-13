/-!
# Civil Code § 1947.6

Status: **passed**

## The law

Stats. 2019, Ch. 855, Sec. 1 (SB 638, 2019-20 session). In force from 2020-01-01.

**P01** (a) For any lease executed, extended, or renewed on and after July 1, 2015, a lessor of a dwelling shall approve a written request of a lessee to install an electric vehicle charging station at a parking space allotted for the lessee that meets the requirements of this section and complies with the lessor’s procedural approval process for modification to the property.

**P02** (b) This section does not apply to residential rental properties where:

**P03** (1) Electric vehicle charging stations already exist for lessees in a ratio that is equal to or greater than 10 percent of the designated parking spaces.

**P04** (2) Parking is not provided as part of the lease agreement.

**P05** (3) There are fewer than five parking spaces.

**P06** (4) The dwelling is subject to a residential rent control ordinance.

**P07** This paragraph shall not apply to a lease executed, extended, or renewed on and after January 1, 2019.

**P08** (5) The dwelling is subject to both a residential rent control ordinance and an ordinance, adopted on or before January 1, 2018, that requires the lessor to approve a lessee’s written request to install an electric vehicle charging station at a parking space allotted to the lessee.

**P09** (c) For purposes of this section, “electric vehicle
charging station” or “charging station” means any level of electric vehicle supply equipment station that is designed and built in compliance with Article 625 of the California Electrical Code, as it reads on the effective date of this section, and delivers electricity from a source outside an electric vehicle into a plug-in electric vehicle.

**P10** (d) A lessor shall not be obligated to provide an additional parking space to a lessee in order to accommodate an electric vehicle charging station.

**P11** (e) If the electric vehicle charging station has the effect of providing the lessee with a reserved parking space, the lessor may charge a monthly rental amount for that parking space.

**P12** (f) An electric vehicle charging station and all
modifications and improvements to the property shall comply with federal, state, and local law, and all applicable zoning requirements, land use requirements, and covenants, conditions, and restrictions.

**P13** (g) A lessee’s written request to make a modification to the property in order to install and use an electric vehicle charging station shall include, but is not limited to, the lessee’s consent to enter into a written agreement that includes, but is not limited to, the following:

**P14** (1) Compliance with the lessor’s requirements for the installation, use, maintenance, and removal of the charging station and installation, use, and maintenance of the infrastructure for the charging station.

**P15** (2) Compliance with the lessor’s
requirements for the lessee to provide a complete financial analysis and scope of work regarding the installation of the charging station and its infrastructure.

**P16** (3) A written description of how, when, and where the modifications and improvements to the property are proposed to be made consistent with those items specified in the “Permitting Checklist” of the “Zero-Emission Vehicles in California:

**P17** Community Readiness Guidebook” published by the Office of Planning and Research.

**P18** (4) Obligation of the lessee to pay the lessor all costs associated with the lessor’s installation of the charging station and its infrastructure prior to any modification or improvement being made to the leased property.

**P19** The costs associated with modifications and improvements shall include, but are not
limited to, the cost of permits, supervision, construction, and, solely if required by the contractor, consistent with its past performance of work for the lessor, performance bonds.

**P20** (5) Obligation of the lessee to pay as part of rent for the costs associated with the electrical usage of the charging station, and cost for damage, maintenance, repair, removal, and replacement of the charging station, and modifications or improvements made to the property associated with the charging station.

**P21** (h) The lessee and each successor lessee shall obtain personal liability coverage, as described in Section 108 of the Insurance Code,
in an amount not to exceed 10 times the annual rent changed for the dwelling, covering property damage and personal injury proximately caused by the installation or operation of the electric vehicle charging station.

**P22** The policy shall be maintained in full force and effect from the time of installation of the electric vehicle charging station until the electric vehicle charging station is removed or the lessee forfeits possession of the dwelling to the lessor.

**P23** (i) Notwithstanding subdivision (h), no insurance shall be required of a lessee installing an electric vehicle charging station if both of the following are satisfied:

**P24** (1) The electric vehicle charging station has been certified by a Nationally Recognized Testing Laboratory that is approved
by the Occupational Safety and Health Administration of the United States Department of Labor.

**P25** (2) The electric vehicle charging station and any associated alterations to the dwelling’s electrical system are performed by a licensed electrician.
-/

/-!
## Choices made where the text is open

- P11 rent for a reserved space: I allow it whenever the station gives a reserved space, whether or not the lessor must approve (e.g. even if the property is exempt). Should it depend on the section applying?
- P03: if there are zero designated spaces I do not treat the ratio exemption as met (P05, fewer than five spaces, covers that case). Is that right?
- P08 exemption: I do not apply the P07 January 1, 2019 cut-off to it, because P07 sits under paragraph (4) only. Should the cut-off also apply to (5)?
- P08: if an ordinance exists but its adoption date is unknown (none), I do not treat the property as exempt.
- P13: "includes, but is not limited to" the consent terms. I treat the header's single flag (consent to the agreement terms) as a condition of the approval duty. Is a request that lacks it one the lessor may refuse?
- P09: "as it reads on the effective date of this section" (Article 625) is taken as already decided in stationMeetsDefinition.
- P21: "annual rent changed" is read as "charged". P21 sets only a ceiling; the section does not say who decides the actual amount.
- Header facts may be missing: whether a lease was "executed, extended, or renewed" on several dates (only the latest date is given); whether the station can be accommodated without an additional space is combined into one flag.
- Ratio test in (b)(1) when there are zero designated parking spaces: 0 stations is "equal to" 10% of zero, but the section did not plausibly mean this.
- Whether a station that fails the P09 definition (Article 625 compliance) makes the lessor's duty fall away, or simply falls outside the section.
- Rent control with ordinanceRequiresApproval true but no adoption date recorded (ordinanceAdoptionDate none).
- Whether insurance cap / reserved-space rent depends on the lessor being obliged to approve (e.g. exempt property where lessor approves voluntarily).
- "10 times the annual rent changed" (likely "charged"): a cap only, not the amount required.
-/

/-!
## Points a checker marked as unclear or missing

- P03 with zero designated spaces (ratio undefined) is treated as not exempt under P03; P05 will normally exempt such a property anyway.
- mayChargeReservedSpaceRent ignores whether the section applies at all (e.g. exempt property). P11 is a permission inside a section that 'does not apply' to exempt properties; the code reads it standalone.
- insuranceCapCents returns none whenever lessorMustApprove is false (e.g. unwritten request), although P21 is phrased as a lessee duty on installation, not on the lessor's obligation. Documented scope choice.
- 'dwelling' / residential rental property is not a field; assumed.
-/

namespace CaliforniaLaw.CIV.S1947_6

/-- A calendar date. -/
structure Date where
  /-- Four-digit year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- A lessee's request to install an electric vehicle charging station (CIV 1947.6). -/
structure Case where
  /-- Date the lease was executed, extended, or renewed (the most recent such event). P01, P07 -/
  leaseDate : Date := {}
  /-- The lessee's request is in writing. P01 -/
  requestIsWritten : Bool := false
  /-- The request is for a parking space allotted for the lessee. P01 -/
  spaceAllottedToLessee : Bool := false
  /-- The request complies with the lessor's procedural approval process for property modifications. P01 -/
  followsLessorProcess : Bool := false
  /-- The request includes the lessee's consent to the written agreement terms of subdivision (g) (P13-P20). -/
  requestIncludesRequiredConsent : Bool := false
  /-- The proposed station is designed and built in compliance with Article 625 of the California Electrical Code and delivers electricity into a plug-in electric vehicle (the definition in P09). -/
  stationMeetsDefinition : Bool := false
  /-- The station and all modifications comply with federal, state, local law, zoning, land use, and CC&Rs. P12 -/
  stationCompliesWithLaw : Bool := false
  /-- The station could only be provided by the lessor giving the lessee an additional parking space. P10 -/
  needsAdditionalParkingSpace : Bool := false
  /-- Number of existing charging stations available for lessees. P03 -/
  existingStations : Nat := 0
  /-- Number of designated parking spaces at the property. P03 -/
  designatedSpaces : Nat := 0
  /-- Parking is provided as part of the lease agreement. P04 -/
  parkingProvided : Bool := true
  /-- Total number of parking spaces at the property. P05 -/
  totalParkingSpaces : Nat := 0
  /-- The dwelling is subject to a residential rent control ordinance. P06, P08 -/
  rentControlled : Bool := false
  /-- There is an ordinance requiring the lessor to approve a lessee's written request to install a charging station at an allotted space. P08 -/
  ordinanceRequiresApproval : Bool := false
  /-- Date that ordinance was adopted, if any. P08 -/
  ordinanceAdoptionDate : Option Date := none
  /-- The station has the effect of giving the lessee a reserved parking space. P11 -/
  stationGivesReservedSpace : Bool := false
  /-- Annual rent for the dwelling, in cents. P21 -/
  annualRentCents : Nat := 0
  /-- Station certified by an OSHA-approved Nationally Recognized Testing Laboratory. P24 -/
  certifiedByNRTL : Bool := false
  /-- The station and associated alterations to the dwelling's electrical system are performed by a licensed electrician. P25 -/
  doneByLicensedElectrician : Bool := false
  deriving DecidableEq, Repr

/-- Encode a date as a number that orders chronologically. -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/- P01: "For any lease executed, extended, or renewed on and after July 1, 2015" -/
def leaseInScope (c : Case) : Bool := decide (20150701 ≤ dateKey c.leaseDate)

/- P03: "Electric vehicle charging stations already exist for lessees in a ratio that is equal to or
greater than 10 percent of the designated parking spaces." (zero designated spaces: no ratio, not
exempt under this paragraph; P05 covers small lots) -/
def exemptRatio (c : Case) : Bool :=
  decide (0 < c.designatedSpaces) && decide (c.designatedSpaces ≤ 10 * c.existingStations)

/- P06/P07: "The dwelling is subject to a residential rent control ordinance. This paragraph shall
not apply to a lease executed, extended, or renewed on and after January 1, 2019." -/
def exemptRentControl (c : Case) : Bool :=
  c.rentControlled && decide (dateKey c.leaseDate < 20190101)

/- P08: "subject to both a residential rent control ordinance and an ordinance, adopted on or before
January 1, 2018, that requires the lessor to approve" (the 2019 cut-off in P07 is attached to
paragraph (4) only, so it is not applied here) -/
def exemptOrdinance (c : Case) : Bool :=
  c.rentControlled && c.ordinanceRequiresApproval &&
  (match c.ordinanceAdoptionDate with
   | Option.none => false
   | Option.some d => decide (dateKey d ≤ 20180101))

/-- Must the lessor approve the request? true = section obliges approval; false = not obliged under this section (exempt or request not meeting requirements). Does not cover insurance or cost terms. -/
/- P01: "a lessor of a dwelling shall approve a written request of a lessee to install an electric
vehicle charging station at a parking space allotted for the lessee that meets the requirements of
this section and complies with the lessor's procedural approval process"
P02: "This section does not apply to residential rental properties where:" (P03 to P08)
P09: definition of charging station. P10: "shall not be obligated to provide an additional parking
space". P12: "shall comply with federal, state, and local law". P13: the request "shall include ...
the lessee's consent to enter into a written agreement". -/
def lessorMustApprove (c : Case) : Bool :=
  leaseInScope c &&
  c.requestIsWritten &&
  c.spaceAllottedToLessee &&
  c.followsLessorProcess &&
  c.requestIncludesRequiredConsent &&
  c.stationMeetsDefinition &&
  c.stationCompliesWithLaw &&
  !c.needsAdditionalParkingSpace &&
  !exemptRatio c &&
  c.parkingProvided &&
  !decide (c.totalParkingSpaces < 5) &&
  !exemptRentControl c &&
  !exemptOrdinance c

/-- Maximum liability coverage (cents) the lessee may be required to carry: `some cap` (10 times annual rent) if insurance may be required, `none` if no insurance may be required (exempt under P23-P25) or no approval obligation exists. Does not say the coverage must equal the cap. -/
/- P21: "personal liability coverage ... in an amount not to exceed 10 times the annual rent"
P23: "Notwithstanding subdivision (h), no insurance shall be required of a lessee ... if both of the
following are satisfied: (1) certified by a Nationally Recognized Testing Laboratory ... (2) ...
performed by a licensed electrician." -/
def insuranceCapCents (c : Case) : Option Nat :=
  if lessorMustApprove c && !(c.certifiedByNRTL && c.doneByLicensedElectrician) then
    Option.some (10 * c.annualRentCents)
  else
    Option.none

/-- May the lessor charge a monthly rental amount for the parking space because of the station? true = allowed under P11. -/
/- P11: "If the electric vehicle charging station has the effect of providing the lessee with a
reserved parking space, the lessor may charge a monthly rental amount for that parking space."
Not tied to lessorMustApprove (see the open points above). -/
def mayChargeReservedSpaceRent (c : Case) : Bool := c.stationGivesReservedSpace

/-- A request that meets every requirement, for the tests. -/
def sampleCase : Case :=
  { leaseDate := { year := 2016, month := 1, day := 1 },
    requestIsWritten := true,
    spaceAllottedToLessee := true,
    followsLessorProcess := true,
    requestIncludesRequiredConsent := true,
    stationMeetsDefinition := true,
    stationCompliesWithLaw := true,
    designatedSpaces := 10,
    totalParkingSpaces := 10,
    annualRentCents := 100000 }

#guard lessorMustApprove sampleCase == true
#guard lessorMustApprove { sampleCase with leaseDate := { year := 2015, month := 6, day := 30 } } == false
#guard lessorMustApprove { sampleCase with leaseDate := { year := 2015, month := 7, day := 1 } } == true
#guard lessorMustApprove { sampleCase with totalParkingSpaces := 4 } == false
#guard lessorMustApprove { sampleCase with totalParkingSpaces := 5 } == true
#guard lessorMustApprove { sampleCase with existingStations := 1 } == false
#guard lessorMustApprove { sampleCase with designatedSpaces := 11, existingStations := 1 } == true
#guard lessorMustApprove { sampleCase with parkingProvided := false } == false
#guard lessorMustApprove { sampleCase with requestIsWritten := false } == false
#guard lessorMustApprove { sampleCase with needsAdditionalParkingSpace := true } == false
#guard lessorMustApprove { sampleCase with rentControlled := true, leaseDate := { year := 2018, month := 12, day := 31 } } == false
#guard lessorMustApprove { sampleCase with rentControlled := true, leaseDate := { year := 2019, month := 1, day := 1 } } == true
#guard lessorMustApprove { sampleCase with rentControlled := true, ordinanceRequiresApproval := true, ordinanceAdoptionDate := some { year := 2018, month := 1, day := 1 }, leaseDate := { year := 2019, month := 6, day := 1 } } == false
#guard lessorMustApprove { sampleCase with rentControlled := true, ordinanceRequiresApproval := true, ordinanceAdoptionDate := some { year := 2018, month := 1, day := 2 }, leaseDate := { year := 2019, month := 6, day := 1 } } == true
#guard insuranceCapCents sampleCase == some 1000000
#guard insuranceCapCents { sampleCase with certifiedByNRTL := true } == some 1000000
#guard insuranceCapCents { sampleCase with certifiedByNRTL := true, doneByLicensedElectrician := true } == none
#guard insuranceCapCents { sampleCase with requestIsWritten := false } == none
#guard mayChargeReservedSpaceRent { stationGivesReservedSpace := true } == true
#guard mayChargeReservedSpaceRent {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- complete request, 2020 lease, no exemption (P01): lease after July 1 2015, written request for allotted space following process, no exemption
#guard (lessorMustApprove {leaseDate := {year := 2020, month := 1, day := 1}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, designatedSpaces := 20, totalParkingSpaces := 20} == true)

-- lease exactly July 1 2015 (P01): on and after July 1, 2015 includes that day
#guard (lessorMustApprove {leaseDate := {year := 2015, month := 7, day := 1}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, designatedSpaces := 20, totalParkingSpaces := 20} == true)

-- lease June 30 2015 (P01): lease before July 1, 2015 not covered by the duty
#guard (lessorMustApprove {leaseDate := {year := 2015, month := 6, day := 30}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, designatedSpaces := 20, totalParkingSpaces := 20} == false)

-- request not written (P01): duty is to approve a written request
#guard (lessorMustApprove {leaseDate := {year := 2020, month := 1, day := 1}, requestIsWritten := false, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, designatedSpaces := 20, totalParkingSpaces := 20} == false)

-- lessor process not followed (P01): request must comply with lessor's procedural approval process
#guard (lessorMustApprove {leaseDate := {year := 2020, month := 1, day := 1}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := false, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, designatedSpaces := 20, totalParkingSpaces := 20} == false)

-- no consent to written agreement (P01 P13): request shall include consent to the (g) agreement; it does not meet the section's requirements
#guard (lessorMustApprove {leaseDate := {year := 2020, month := 1, day := 1}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := false, stationMeetsDefinition := true, stationCompliesWithLaw := true, designatedSpaces := 20, totalParkingSpaces := 20} == false)

-- needs an additional parking space (P10): lessor not obligated to provide an additional space
#guard (lessorMustApprove {leaseDate := {year := 2020, month := 1, day := 1}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, needsAdditionalParkingSpace := true, designatedSpaces := 20, totalParkingSpaces := 20} == false)

-- existing stations exactly 10 percent (P02 P03): 2/20 = 10%, equal to 10 percent is exempt
#guard (lessorMustApprove {leaseDate := {year := 2020, month := 1, day := 1}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, existingStations := 2, designatedSpaces := 20, totalParkingSpaces := 20} == false)

-- existing stations 5 percent (P02 P03): 1/20 = 5% below 10 percent, not exempt
#guard (lessorMustApprove {leaseDate := {year := 2020, month := 1, day := 1}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, existingStations := 1, designatedSpaces := 20, totalParkingSpaces := 20} == true)

-- existing stations 15 percent (P02 P03): 3/20 = 15% above 10 percent, exempt
#guard (lessorMustApprove {leaseDate := {year := 2020, month := 1, day := 1}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, existingStations := 3, designatedSpaces := 20, totalParkingSpaces := 20} == false)

-- parking not provided (P02 P04): exempt when parking not part of lease
#guard (lessorMustApprove {leaseDate := {year := 2020, month := 1, day := 1}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, parkingProvided := false, designatedSpaces := 20, totalParkingSpaces := 20} == false)

-- four parking spaces (P02 P05): fewer than five spaces exempt
#guard (lessorMustApprove {leaseDate := {year := 2020, month := 1, day := 1}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, designatedSpaces := 4, totalParkingSpaces := 4} == false)

-- five parking spaces (P02 P05): five is not fewer than five
#guard (lessorMustApprove {leaseDate := {year := 2020, month := 1, day := 1}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, designatedSpaces := 5, totalParkingSpaces := 5} == true)

-- rent control, lease Dec 31 2018 (P06 P07): rent control exemption applies to leases before Jan 1 2019
#guard (lessorMustApprove {leaseDate := {year := 2018, month := 12, day := 31}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, designatedSpaces := 20, totalParkingSpaces := 20, rentControlled := true} == false)

-- rent control, lease Jan 1 2019 (P06 P07): paragraph (4) does not apply to leases on and after Jan 1 2019
#guard (lessorMustApprove {leaseDate := {year := 2019, month := 1, day := 1}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, designatedSpaces := 20, totalParkingSpaces := 20, rentControlled := true} == true)

-- rent control plus ordinance adopted Jan 1 2018, 2019 lease (P08): ordinance adopted on or before Jan 1 2018 plus rent control exempts, regardless of lease date
#guard (lessorMustApprove {leaseDate := {year := 2019, month := 1, day := 1}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, designatedSpaces := 20, totalParkingSpaces := 20, rentControlled := true, ordinanceRequiresApproval := true, ordinanceAdoptionDate := some {year := 2018, month := 1, day := 1}} == false)

-- rent control plus ordinance adopted Jan 2 2018, 2019 lease (P06 P07 P08): ordinance too late for (5), and (4) not applicable to 2019 lease
#guard (lessorMustApprove {leaseDate := {year := 2019, month := 1, day := 1}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, designatedSpaces := 20, totalParkingSpaces := 20, rentControlled := true, ordinanceRequiresApproval := true, ordinanceAdoptionDate := some {year := 2018, month := 1, day := 2}} == true)

-- ordinance but no rent control (P08): (5) requires both rent control and ordinance
#guard (lessorMustApprove {leaseDate := {year := 2020, month := 1, day := 1}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, designatedSpaces := 20, totalParkingSpaces := 20, ordinanceRequiresApproval := true, ordinanceAdoptionDate := some {year := 2017, month := 1, day := 1}} == true)

-- insurance cap 10x annual rent (P21): 10 x 2,400,000 = 24,000,000
#guard (insuranceCapCents {leaseDate := {year := 2020, month := 1, day := 1}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, designatedSpaces := 20, totalParkingSpaces := 20, annualRentCents := 2400000} == some 24000000)

-- no insurance: certified and licensed electrician (P23 P24 P25): both conditions of (i) met
#guard (insuranceCapCents {leaseDate := {year := 2020, month := 1, day := 1}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, designatedSpaces := 20, totalParkingSpaces := 20, annualRentCents := 2400000, certifiedByNRTL := true, doneByLicensedElectrician := true} == (none : Option Nat))

-- certified but no licensed electrician (P21 P23 P24 P25): (i) needs both; only one met
#guard (insuranceCapCents {leaseDate := {year := 2020, month := 1, day := 1}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, designatedSpaces := 20, totalParkingSpaces := 20, annualRentCents := 2400000, certifiedByNRTL := true} == some 24000000)

-- licensed electrician but not certified (P21 P23 P24 P25): only one condition; 10 x 1,000,000 = 10,000,000
#guard (insuranceCapCents {leaseDate := {year := 2020, month := 1, day := 1}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, designatedSpaces := 20, totalParkingSpaces := 20, annualRentCents := 1000000, doneByLicensedElectrician := true} == some 10000000)

-- reserved space rent allowed (P11): station gives a reserved space; lessor may charge monthly rent
#guard (mayChargeReservedSpaceRent {leaseDate := {year := 2020, month := 1, day := 1}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, designatedSpaces := 20, totalParkingSpaces := 20, stationGivesReservedSpace := true} == true)

-- no reserved space, no extra rent (P11): P11 only allows rent if station has effect of reserved space
#guard (mayChargeReservedSpaceRent {leaseDate := {year := 2020, month := 1, day := 1}, requestIsWritten := true, spaceAllottedToLessee := true, followsLessorProcess := true, requestIncludesRequiredConsent := true, stationMeetsDefinition := true, stationCompliesWithLaw := true, designatedSpaces := 20, totalParkingSpaces := 20, stationGivesReservedSpace := false} == false)

end CaliforniaLaw.CIV.S1947_6
