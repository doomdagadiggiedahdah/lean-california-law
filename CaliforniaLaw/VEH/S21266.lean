/-!
# Vehicle Code § 21266

Status: **passed**

## The law

Stats. 1999, Ch. 140, Sec. 6 (SB 186, 1999-00 session). In force from 2000-01-01.

**P01** (a) Notwithstanding Section 21260, local authorities, by ordinance or resolution, may restrict or prohibit the use of low-speed vehicles.

**P02** (b) Notwithstanding Section 21260, a local law enforcement agency with primary traffic enforcement responsibilities or the Department of the California Highway Patrol may prohibit the operation of a low-speed vehicle on any roadway under that agency’s or department’s jurisdiction when the agency or the department deems the prohibition to be in the best interest of public safety.

**P03** Any such prohibition shall become effective when appropriate signs giving notice thereof are erected upon the roadway.
-/

/-!
## Choices made where the text is open

- P03: "Any such prohibition" is read as the agency or CHP prohibitions in (b) only, not local ordinances under (a). Is that right?
- P02: "deems ... in the best interest of public safety" is taken as the agency's own yes/no judgment. Can a court review it?
- P02: the header has no field for whether the local agency "has primary traffic enforcement responsibilities". I assume anyone with actor = localEnforcementAgency does.
- P01: restriction by ordinance is taken to need only an ordinance or resolution. The text sets no other condition, and P03's sign rule is not applied to it.
- Whether "Any such prohibition" in P03 also covers local-authority ordinances under (a); agencyProhibitionEffective for a local authority is left out.
-/

/-!
## Points a checker marked as unclear or missing

- P03 'Any such prohibition' is applied only to (b) prohibitions by an agency or the CHP. It appears in subdivision (b), so the reading is fair. Local ordinances under (a) get no signage condition.
- The code does not model whether an ordinance or resolution under (a) is effective.
-/

namespace CaliforniaLaw.VEH.S21266

/-- Who is acting to restrict or prohibit low-speed vehicles. -/
inductive Actor where
  /-- Local authorities acting by ordinance or resolution (P01). -/
  | localAuthority
  /-- A local law enforcement agency with primary traffic enforcement responsibilities (P02). -/
  | localEnforcementAgency
  /-- The Department of the California Highway Patrol (P02). -/
  | chp
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one restriction or prohibition on low-speed vehicles. -/
structure Case where
  /-- Who is acting (P01, P02). -/
  actor : Actor := Actor.other
  /-- Local authority acted by ordinance or resolution (P01). -/
  byOrdinanceOrResolution : Bool := false
  /-- The roadway is under the jurisdiction of the acting agency or department (P02). -/
  roadwayWithinJurisdiction : Bool := false
  /-- The agency or department deems the prohibition in the best interest of public safety (P02). -/
  deemedInPublicSafetyInterest : Bool := false
  /-- Appropriate signs giving notice have been erected on the roadway (P03). -/
  signsErected : Bool := false
  deriving DecidableEq, Repr

/-- True when the actor has authority under this section to restrict or prohibit low-speed vehicle use as described (P01, P02).
Does NOT cover whether the prohibition is yet effective. -/
/- (a) "local authorities, by ordinance or resolution, may restrict or prohibit the use of low-speed vehicles."
   (b) "a local law enforcement agency ... or the Department of the California Highway Patrol may prohibit the operation
   of a low-speed vehicle on any roadway under that agency's or department's jurisdiction when the agency or the
   department deems the prohibition to be in the best interest of public safety." -/
def hasAuthority (c : Case) : Bool :=
  match c.actor with
  | Actor.localAuthority => c.byOrdinanceOrResolution
  | Actor.localEnforcementAgency => c.roadwayWithinJurisdiction && c.deemedInPublicSafetyInterest
  | Actor.chp => c.roadwayWithinJurisdiction && c.deemedInPublicSafetyInterest
  | Actor.other => false

/-- True when an agency or CHP prohibition on a roadway is effective (P02, P03): authorized and signs erected.
Does NOT cover local ordinances or resolutions. -/
/- "Any such prohibition shall become effective when appropriate signs giving notice thereof are erected upon the roadway."
   "Such" is read as the (b) prohibitions only. -/
def agencyProhibitionEffective (c : Case) : Bool :=
  (match c.actor with
   | Actor.localEnforcementAgency => true
   | Actor.chp => true
   | _ => false)
  && hasAuthority c && c.signsErected

#guard hasAuthority {} == false
#guard hasAuthority { actor := Actor.localAuthority } == false
#guard hasAuthority { actor := Actor.localAuthority, byOrdinanceOrResolution := true } == true
#guard hasAuthority { actor := Actor.localEnforcementAgency, roadwayWithinJurisdiction := true, deemedInPublicSafetyInterest := true } == true
#guard hasAuthority { actor := Actor.localEnforcementAgency, roadwayWithinJurisdiction := true } == false
#guard hasAuthority { actor := Actor.chp, deemedInPublicSafetyInterest := true } == false
#guard hasAuthority { actor := Actor.chp, roadwayWithinJurisdiction := true, deemedInPublicSafetyInterest := true } == true
#guard hasAuthority { actor := Actor.other, byOrdinanceOrResolution := true, roadwayWithinJurisdiction := true, deemedInPublicSafetyInterest := true } == false
#guard agencyProhibitionEffective { actor := Actor.chp, roadwayWithinJurisdiction := true, deemedInPublicSafetyInterest := true } == false
#guard agencyProhibitionEffective { actor := Actor.chp, roadwayWithinJurisdiction := true, deemedInPublicSafetyInterest := true, signsErected := true } == true
#guard agencyProhibitionEffective { actor := Actor.chp, signsErected := true } == false
#guard agencyProhibitionEffective { actor := Actor.localAuthority, byOrdinanceOrResolution := true, signsErected := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- local authority by ordinance (P01): (a) by ordinance or resolution
#guard (hasAuthority {actor := Actor.localAuthority, byOrdinanceOrResolution := true} == true)

-- local authority without ordinance (P01): must act by ordinance or resolution
#guard (hasAuthority {actor := Actor.localAuthority, byOrdinanceOrResolution := false} == false)

-- local authority without ordinance but safety and jurisdiction (P01 P02): (b) does not cover local authorities
#guard (hasAuthority {actor := Actor.localAuthority, byOrdinanceOrResolution := false, roadwayWithinJurisdiction := true, deemedInPublicSafetyInterest := true} == false)

-- enforcement agency, jurisdiction, safety (P02): (b) satisfied
#guard (hasAuthority {actor := Actor.localEnforcementAgency, roadwayWithinJurisdiction := true, deemedInPublicSafetyInterest := true} == true)

-- enforcement agency outside jurisdiction (P02): roadway must be within its jurisdiction
#guard (hasAuthority {actor := Actor.localEnforcementAgency, roadwayWithinJurisdiction := false, deemedInPublicSafetyInterest := true} == false)

-- enforcement agency, no safety finding (P02): must deem it in best interest of safety
#guard (hasAuthority {actor := Actor.localEnforcementAgency, roadwayWithinJurisdiction := true, deemedInPublicSafetyInterest := false} == false)

-- CHP, jurisdiction, safety (P02): CHP is named in (b)
#guard (hasAuthority {actor := Actor.chp, roadwayWithinJurisdiction := true, deemedInPublicSafetyInterest := true} == true)

-- CHP outside jurisdiction (P02): jurisdiction needed
#guard (hasAuthority {actor := Actor.chp, roadwayWithinJurisdiction := false, deemedInPublicSafetyInterest := true} == false)

-- other actor with everything (P01 P02): not a listed actor
#guard (hasAuthority {actor := Actor.other, byOrdinanceOrResolution := true, roadwayWithinJurisdiction := true, deemedInPublicSafetyInterest := true, signsErected := true} == false)

-- agency prohibition with signs (P02 P03): authorized and signs erected
#guard (agencyProhibitionEffective {actor := Actor.localEnforcementAgency, roadwayWithinJurisdiction := true, deemedInPublicSafetyInterest := true, signsErected := true} == true)

-- agency prohibition without signs (P02 P03): effective only when signs erected
#guard (agencyProhibitionEffective {actor := Actor.localEnforcementAgency, roadwayWithinJurisdiction := true, deemedInPublicSafetyInterest := true, signsErected := false} == false)

-- CHP prohibition with signs (P02 P03): authorized and signs
#guard (agencyProhibitionEffective {actor := Actor.chp, roadwayWithinJurisdiction := true, deemedInPublicSafetyInterest := true, signsErected := true} == true)

-- CHP without signs (P02 P03): no signs
#guard (agencyProhibitionEffective {actor := Actor.chp, roadwayWithinJurisdiction := true, deemedInPublicSafetyInterest := true} == false)

-- agency signs but no safety finding (P02 P03): not authorized
#guard (agencyProhibitionEffective {actor := Actor.localEnforcementAgency, roadwayWithinJurisdiction := true, deemedInPublicSafetyInterest := false, signsErected := true} == false)

-- agency signs outside jurisdiction (P02 P03): not authorized
#guard (agencyProhibitionEffective {actor := Actor.chp, roadwayWithinJurisdiction := false, deemedInPublicSafetyInterest := true, signsErected := true} == false)

-- other actor with signs (P02 P03): not authorized
#guard (agencyProhibitionEffective {actor := Actor.other, roadwayWithinJurisdiction := true, deemedInPublicSafetyInterest := true, signsErected := true} == false)

end CaliforniaLaw.VEH.S21266
