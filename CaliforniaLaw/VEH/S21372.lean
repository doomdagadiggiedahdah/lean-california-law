/-!
# Vehicle Code § 21372

Status: **passed**

## The law

Stats. 1974, Ch. 545. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** The Department of Transportation and local authorities shall, with respect to highways under their respective jurisdictions, establish and promulgate warrants to be used as guidelines for the placement of traffic control devices near schools for the purpose of protecting students going to and from school.

**P02** Such devices may include flashing signals.

**P03** Such warrants shall be based upon, but need not be limited to, the following items: pedestrian volumes, vehicle volumes, width of the roadway, physical terrain, speed of vehicle traffic, horizontal and vertical alignment of the roadway, the distance to existing traffic control devices, proximity to the school, and the degree of
urban or rural environment of the area.
-/

/-!
## Points a checker marked as unclear or missing

- P03's nine mandatory bases for the warrants (pedestrian volumes ... urban/rural environment) are not modeled, so the model cannot check whether a set of warrants is adequate.
- P02 (devices may include flashing signals) is only mentioned in a docstring; it has no effect on any output.
-/

namespace CaliforniaLaw.VEH.S21372

/-- Who is asking. -/
inductive Authority where
  /-- The Department of Transportation (P01). -/
  | department
  /-- A local authority (P01). -/
  | localAuthority
  /-- Any other body. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one authority and one highway near a school. -/
structure Case where
  /-- The kind of authority (P01). -/
  authority : Authority := Authority.other
  /-- The highway is under that authority's jurisdiction (P01). -/
  highwayUnderJurisdiction : Bool := false
  deriving DecidableEq, Repr

/-- Whether the authority must establish and promulgate warrants as guidelines for placing traffic control devices (which may include flashing signals) near schools on that highway (P01, P02). Does NOT cover whether any particular device is placed or what the warrants' contents are. -/
-- "The Department of Transportation and local authorities shall, with respect to highways under
-- their respective jurisdictions, establish and promulgate warrants..."
def mustEstablishWarrants (c : Case) : Bool :=
  match c.authority with
  | Authority.department => c.highwayUnderJurisdiction
  | Authority.localAuthority => c.highwayUnderJurisdiction
  | Authority.other => false

#guard mustEstablishWarrants { authority := Authority.department, highwayUnderJurisdiction := true } == true
#guard mustEstablishWarrants { authority := Authority.localAuthority, highwayUnderJurisdiction := true } == true
#guard mustEstablishWarrants { authority := Authority.department, highwayUnderJurisdiction := false } == false
#guard mustEstablishWarrants { authority := Authority.localAuthority, highwayUnderJurisdiction := false } == false
#guard mustEstablishWarrants { authority := Authority.other, highwayUnderJurisdiction := true } == false
#guard mustEstablishWarrants { authority := Authority.other, highwayUnderJurisdiction := false } == false
#guard mustEstablishWarrants {} == false
#guard mustEstablishWarrants { highwayUnderJurisdiction := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Department, own highway (P01): Department shall establish warrants for highways under its jurisdiction
#guard (mustEstablishWarrants {authority := Authority.department, highwayUnderJurisdiction := true} == true)

-- Department, not its highway (P01): only with respect to highways under their respective jurisdictions
#guard (mustEstablishWarrants {authority := Authority.department, highwayUnderJurisdiction := false} == false)

-- Local authority, own highway (P01): local authorities shall establish warrants
#guard (mustEstablishWarrants {authority := Authority.localAuthority, highwayUnderJurisdiction := true} == true)

-- Local authority, not its highway (P01): respective jurisdiction required
#guard (mustEstablishWarrants {authority := Authority.localAuthority, highwayUnderJurisdiction := false} == false)

-- Other body, under its jurisdiction (P01): duty is on Department and local authorities only
#guard (mustEstablishWarrants {authority := Authority.other, highwayUnderJurisdiction := true} == false)

-- Other body, not jurisdiction (P01): neither condition met
#guard (mustEstablishWarrants {authority := Authority.other, highwayUnderJurisdiction := false} == false)

-- defaults (P01): default is other body, no jurisdiction
#guard (mustEstablishWarrants {} == false)

-- only jurisdiction set (P01): default authority is other
#guard (mustEstablishWarrants {highwayUnderJurisdiction := true} == false)

-- Department and local alike (P01): both bear the same duty
#guard (mustEstablishWarrants {authority := Authority.department, highwayUnderJurisdiction := true} == mustEstablishWarrants {authority := Authority.localAuthority, highwayUnderJurisdiction := true})

-- Department via decide (P01 P02): duty applies; devices may include flashing signals
#guard (decide (mustEstablishWarrants {authority := Authority.department, highwayUnderJurisdiction := true} = true))

-- Local authority only authority set (P01): default no jurisdiction
#guard (mustEstablishWarrants {authority := Authority.localAuthority} == false)

-- Department only authority set (P01): default no jurisdiction
#guard (mustEstablishWarrants {authority := Authority.department} == false)

end CaliforniaLaw.VEH.S21372
