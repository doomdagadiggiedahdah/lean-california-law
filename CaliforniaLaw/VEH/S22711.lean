/-!
# Vehicle Code § 22711

Status: **passed**

## The law

Stats. 1991, Ch. 1157, Sec. 2 (AB 2157, 1991-92 session). In force from 1992-01-01.

**P01** Notwithstanding any other provision of law, the California Highway Patrol, any city, county, or city and county which has an abandoned vehicle abatement program, and any service authority established under Section 22710, upon satisfying all applicable reporting requirements provided in this chapter, may, with the consent of the Director of Corrections, transport any abandoned vehicle to, and dispose of any abandoned vehicle at, any institution under the jurisdiction of the director which has a program established pursuant to Section 2813.5 of the Penal Code.
-/

/-!
## Choices made where the text is open

- P01: I read "which has an abandoned vehicle abatement program" as attaching only to cities, counties and city-and-counties, not to the CHP or service authorities. Confirm.
- P01: "all applicable reporting requirements" is a single yes/no field; which requirements apply is left to the caller.
-/

/-!
## Points a checker marked as unclear or missing

- 'under the director's jurisdiction' and 'has a 2813.5 program' are combined in one field. That is acceptable because both are required.
- there is no field saying the vehicle is abandoned. The section covers only abandoned vehicles.
-/

namespace CaliforniaLaw.VEH.S22711

/-- Which agency wants to dispose of an abandoned vehicle (P01). -/
inductive Agency where
  /-- California Highway Patrol. -/
  | chp
  /-- A city, county, or city and county. -/
  | localGovernment
  /-- A service authority established under Section 22710. -/
  | serviceAuthority
  /-- Any other body. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about disposing of an abandoned vehicle at a state institution (Veh. Code 22711). -/
structure Case where
  /-- The agency acting (P01). -/
  agency : Agency := Agency.other
  /-- For a city/county: it has an abandoned vehicle abatement program (P01). -/
  hasAbatementProgram : Bool := false
  /-- The agency has satisfied all applicable reporting requirements in this chapter (P01). -/
  reportingSatisfied : Bool := false
  /-- The Director of Corrections consented (P01). -/
  directorConsent : Bool := false
  /-- The institution is under the director's jurisdiction and has a program established under Penal Code 2813.5 (P01). -/
  institutionHasProgram : Bool := false
  deriving DecidableEq, Repr

/-- Whether the agency may transport the abandoned vehicle to, and dispose of it at, the institution under this section. Does NOT cover other disposal methods. -/
/- "the California Highway Patrol, any city, county, or city and county which has an abandoned vehicle
abatement program, and any service authority established under Section 22710, upon satisfying all
applicable reporting requirements provided in this chapter, may, with the consent of the Director of
Corrections, transport any abandoned vehicle to, and dispose of any abandoned vehicle at, any
institution under the jurisdiction of the director which has a program established pursuant to Section
2813.5 of the Penal Code." The abatement-program condition attaches to cities and counties only. -/
def mayDisposeAtInstitution (c : Case) : Bool :=
  let eligible :=
    match c.agency with
    | Agency.chp => true
    | Agency.localGovernment => c.hasAbatementProgram
    | Agency.serviceAuthority => true
    | Agency.other => false
  eligible && c.reportingSatisfied && c.directorConsent && c.institutionHasProgram

#guard mayDisposeAtInstitution { agency := Agency.chp, reportingSatisfied := true, directorConsent := true, institutionHasProgram := true } = true
#guard mayDisposeAtInstitution { agency := Agency.chp, directorConsent := true, institutionHasProgram := true } = false
#guard mayDisposeAtInstitution { agency := Agency.chp, reportingSatisfied := true, institutionHasProgram := true } = false
#guard mayDisposeAtInstitution { agency := Agency.chp, reportingSatisfied := true, directorConsent := true } = false
#guard mayDisposeAtInstitution { agency := Agency.localGovernment, hasAbatementProgram := true, reportingSatisfied := true, directorConsent := true, institutionHasProgram := true } = true
#guard mayDisposeAtInstitution { agency := Agency.localGovernment, reportingSatisfied := true, directorConsent := true, institutionHasProgram := true } = false
#guard mayDisposeAtInstitution { agency := Agency.serviceAuthority, reportingSatisfied := true, directorConsent := true, institutionHasProgram := true } = true
#guard mayDisposeAtInstitution { agency := Agency.other, hasAbatementProgram := true, reportingSatisfied := true, directorConsent := true, institutionHasProgram := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- CHP, all conditions (P01): CHP needs no abatement program
#guard (mayDisposeAtInstitution {agency := Agency.chp, reportingSatisfied := true, directorConsent := true, institutionHasProgram := true} == true)

-- CHP, with abatement flag (P01): all met
#guard (mayDisposeAtInstitution {agency := Agency.chp, hasAbatementProgram := true, reportingSatisfied := true, directorConsent := true, institutionHasProgram := true} == true)

-- city with abatement program (P01): city/county with program
#guard (mayDisposeAtInstitution {agency := Agency.localGovernment, hasAbatementProgram := true, reportingSatisfied := true, directorConsent := true, institutionHasProgram := true} == true)

-- city without abatement program (P01): only cities/counties which have a program
#guard (mayDisposeAtInstitution {agency := Agency.localGovernment, hasAbatementProgram := false, reportingSatisfied := true, directorConsent := true, institutionHasProgram := true} == false)

-- service authority (P01): service authority under 22710
#guard (mayDisposeAtInstitution {agency := Agency.serviceAuthority, reportingSatisfied := true, directorConsent := true, institutionHasProgram := true} == true)

-- other agency (P01): not a listed agency
#guard (mayDisposeAtInstitution {agency := Agency.other, hasAbatementProgram := true, reportingSatisfied := true, directorConsent := true, institutionHasProgram := true} == false)

-- CHP, reporting not satisfied (P01): reporting required
#guard (mayDisposeAtInstitution {agency := Agency.chp, reportingSatisfied := false, directorConsent := true, institutionHasProgram := true} == false)

-- CHP, no consent (P01): director consent required
#guard (mayDisposeAtInstitution {agency := Agency.chp, reportingSatisfied := true, directorConsent := false, institutionHasProgram := true} == false)

-- CHP, institution lacks program (P01): institution must have 2813.5 program
#guard (mayDisposeAtInstitution {agency := Agency.chp, reportingSatisfied := true, directorConsent := true, institutionHasProgram := false} == false)

-- city with program, no consent (P01): consent required
#guard (mayDisposeAtInstitution {agency := Agency.localGovernment, hasAbatementProgram := true, reportingSatisfied := true, directorConsent := false, institutionHasProgram := true} == false)

-- service authority, reporting not satisfied (P01): reporting required
#guard (mayDisposeAtInstitution {agency := Agency.serviceAuthority, reportingSatisfied := false, directorConsent := true, institutionHasProgram := true} == false)

-- city with program, institution lacks program (P01): institution program required
#guard (mayDisposeAtInstitution {agency := Agency.localGovernment, hasAbatementProgram := true, reportingSatisfied := true, directorConsent := true, institutionHasProgram := false} == false)

end CaliforniaLaw.VEH.S22711
