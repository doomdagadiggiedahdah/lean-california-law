/-!
# Labor Code § 1050

Status: **passed**

## The law

Stats. 1981, Ch. 513, Sec. 1. In force from between 1981-01-01 and 1983-01-01 (exact day not in files).

**P01** Any person, or agent or officer thereof, who, after having discharged an employee from the service of such person or after an employee has voluntarily left such service, by any misrepresentation prevents or attempts to prevent the former employee from obtaining employment, is guilty of a misdemeanor.
-/

/-!
## Points a checker marked as unclear or missing

- the timing requirement ('after' the separation) is folded into the misrepresentation field's meaning rather than being a separate fact.
-/

namespace CaliforniaLaw.LAB.S1050

/-- How the employment relationship ended (P01). -/
inductive EndOfService where
  /-- The person discharged the employee. -/
  | discharged
  /-- The employee voluntarily left the service. -/
  | leftVoluntarily
  /-- Neither: still employed or ended otherwise. -/
  | neither
  deriving DecidableEq, Repr

/-- One act toward a former employee (LAB 1050). -/
structure Case where
  /-- P01: the actor is the former employer person, or that person's agent or officer. -/
  actorIsEmployerOrAgentOrOfficer : Bool := false
  /-- P01: how the service ended. -/
  endOfService : EndOfService := EndOfService.neither
  /-- P01: the actor made a misrepresentation (after the service ended). -/
  madeMisrepresentation : Bool := false
  /-- P01: by that misrepresentation the actor prevented the former employee from obtaining employment. -/
  prevented : Bool := false
  /-- P01: by that misrepresentation the actor attempted (without necessarily succeeding) to prevent it. -/
  attempted : Bool := false
  deriving DecidableEq, Repr

/-- Answer (1 = guilty of a misdemeanor under P01, 0 = not). Does NOT cover punishment or civil liability. -/
-- "Any person, or agent or officer thereof, who, after having discharged an employee from the service
-- of such person or after an employee has voluntarily left such service, by any misrepresentation
-- prevents or attempts to prevent the former employee from obtaining employment, is guilty of a
-- misdemeanor."
-- Needs: actor AND (discharged OR left voluntarily) AND misrepresentation AND (prevented OR attempted).
def isMisdemeanor (c : Case) : Nat :=
  if c.actorIsEmployerOrAgentOrOfficer &&
     (c.endOfService == EndOfService.discharged || c.endOfService == EndOfService.leftVoluntarily) &&
     c.madeMisrepresentation && (c.prevented || c.attempted) then 1 else 0

#guard isMisdemeanor {} == 0
#guard isMisdemeanor { actorIsEmployerOrAgentOrOfficer := true, endOfService := EndOfService.discharged, madeMisrepresentation := true, prevented := true } == 1
#guard isMisdemeanor { actorIsEmployerOrAgentOrOfficer := true, endOfService := EndOfService.leftVoluntarily, madeMisrepresentation := true, attempted := true } == 1
#guard isMisdemeanor { actorIsEmployerOrAgentOrOfficer := true, endOfService := EndOfService.discharged, madeMisrepresentation := true, prevented := true, attempted := true } == 1
#guard isMisdemeanor { actorIsEmployerOrAgentOrOfficer := true, endOfService := EndOfService.neither, madeMisrepresentation := true, prevented := true } == 0
#guard isMisdemeanor { endOfService := EndOfService.discharged, madeMisrepresentation := true, prevented := true } == 0
#guard isMisdemeanor { actorIsEmployerOrAgentOrOfficer := true, endOfService := EndOfService.discharged, prevented := true } == 0
#guard isMisdemeanor { actorIsEmployerOrAgentOrOfficer := true, endOfService := EndOfService.discharged, madeMisrepresentation := true } == 0
#guard isMisdemeanor { actorIsEmployerOrAgentOrOfficer := true, endOfService := EndOfService.leftVoluntarily, prevented := true, attempted := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- discharged, misrepresentation prevented job (P01): prevents former employee from obtaining employment
#guard (isMisdemeanor {actorIsEmployerOrAgentOrOfficer := true, endOfService := EndOfService.discharged, madeMisrepresentation := true, prevented := true} == 1)

-- left voluntarily, attempt (P01): attempts to prevent; voluntary leaving covered
#guard (isMisdemeanor {actorIsEmployerOrAgentOrOfficer := true, endOfService := EndOfService.leftVoluntarily, madeMisrepresentation := true, attempted := true} == 1)

-- discharged, attempt only (P01): attempt suffices
#guard (isMisdemeanor {actorIsEmployerOrAgentOrOfficer := true, endOfService := EndOfService.discharged, madeMisrepresentation := true, attempted := true} == 1)

-- left voluntarily, prevented (P01): prevention after voluntary leaving
#guard (isMisdemeanor {actorIsEmployerOrAgentOrOfficer := true, endOfService := EndOfService.leftVoluntarily, madeMisrepresentation := true, prevented := true} == 1)

-- prevented and attempted (P01): either suffices
#guard (isMisdemeanor {actorIsEmployerOrAgentOrOfficer := true, endOfService := EndOfService.discharged, madeMisrepresentation := true, prevented := true, attempted := true} == 1)

-- service not ended (P01): needs discharge or voluntary leaving
#guard (isMisdemeanor {actorIsEmployerOrAgentOrOfficer := true, endOfService := EndOfService.neither, madeMisrepresentation := true, prevented := true} == 0)

-- service not ended, attempt (P01): needs discharge or voluntary leaving
#guard (isMisdemeanor {actorIsEmployerOrAgentOrOfficer := true, endOfService := EndOfService.neither, madeMisrepresentation := true, attempted := true} == 0)

-- actor not employer or agent (P01): must be the person or its agent or officer
#guard (isMisdemeanor {endOfService := EndOfService.discharged, madeMisrepresentation := true, prevented := true} == 0)

-- no misrepresentation, prevented (P01): must be by misrepresentation
#guard (isMisdemeanor {actorIsEmployerOrAgentOrOfficer := true, endOfService := EndOfService.discharged, prevented := true} == 0)

-- no misrepresentation, attempted (P01): must be by misrepresentation
#guard (isMisdemeanor {actorIsEmployerOrAgentOrOfficer := true, endOfService := EndOfService.leftVoluntarily, attempted := true} == 0)

-- misrepresentation, no prevention or attempt (P01): must prevent or attempt to prevent
#guard (isMisdemeanor {actorIsEmployerOrAgentOrOfficer := true, endOfService := EndOfService.discharged, madeMisrepresentation := true} == 0)

-- nothing (P01): no element met
#guard (isMisdemeanor {} == 0)

end CaliforniaLaw.LAB.S1050
