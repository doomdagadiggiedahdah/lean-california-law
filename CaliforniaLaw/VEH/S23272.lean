/-!
# Vehicle Code § 23272

Status: **passed**

## The law

Stats. 1982, Ch. 681, Sec. 85. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** When any vehicle or object on any vehicular crossing, upon which towing service is maintained, is stopped for any reason and is obstructing or may obstruct traffic, the vehicle or object shall be towed by the towing service either to the nearest property of the Department of Transportation designated for the parking or storing of vehicles, or to a suitable parking location on a public street or highway and thereupon left in the custody of the owner or operator of the vehicle or object, or his agent, or, if no owner, operator, or agent is present, or if an owner, operator, or agent so requests, to a public garage or off-street parking facility.

**P02** The department may prescribe the limits within which the towing service shall be operated.

**P03** Notwithstanding the foregoing provisions, the department may furnish and deliver fuel to vehicles, the supply of which is exhausted, or change tires, and may charge a reasonable sum for the services and materials furnished or, if the department deems it safe and advisable, and the owner or operator of the vehicle or object so requests, it may be towed from the vehicular crossing.
-/

/-!
## Choices made where the text is open

- The choice between department property and a street parking location is not fixed by the text. I follow the header's `chooseStreetParking` fact, and default to department property.
- If the owner or agent is present but did not request a garage, and street parking is chosen, I return street parking. The text allows either choice.
- "May obstruct traffic" is taken as already decided in the `obstructingOrMayObstruct` fact.
- P03 lets the department tow on request instead of giving fuel or tire service. It is a department power and is not modelled.
- No owner, operator, or agent present: P01 lists the garage as an alternative "if no owner ... is present", but does not clearly say towing to the nearest department property is no longer allowed, so whether the destination must be the garage is open.
-/

/-!
## Points a checker marked as unclear or missing

- P01 lists the garage/off-street facility as a third alternative available 'if no owner, operator, or agent is present, or if [one] so requests'. On my reading that makes the garage an added option, not a mandatory one: with nobody present, the nearest DOT property is still permitted. The code instead forces publicGarage whenever no one is present. Because the function returns a single destination and the garage is a permitted destination in exactly those cases, no Bool expression can show a result the words forbid.
- P03 (department fuel and tire services, and tow-away at the owner's request when the department deems it safe) and P02 (operating limits) are not modelled.
-/

namespace CaliforniaLaw.VEH.S23272

/-- Where the towing service must take a vehicle or object (VEH 23272). -/
inductive Destination where
  /-- Nearest Department of Transportation property designated for parking or storing vehicles (P01). -/
  | nearestDeptProperty
  /-- A suitable parking location on a public street or highway, left in custody of owner, operator or agent (P01). -/
  | publicStreetParking
  /-- A public garage or off-street parking facility (P01). -/
  | publicGarage
  /-- Not required to be towed under this section's duty (e.g. no towing service, not obstructing). -/
  | noDuty
  deriving DecidableEq, Repr

/-- Facts about one stopped vehicle or object on a crossing (VEH 23272). -/
structure Case where
  /-- The vehicle or object is on a vehicular crossing upon which towing service is maintained (P01). -/
  onCrossingWithTowService : Bool := false
  /-- It is stopped for any reason and is obstructing or may obstruct traffic (P01). -/
  obstructingOrMayObstruct : Bool := false
  /-- The owner, operator, or agent is present (P01). -/
  ownerOrAgentPresent : Bool := false
  /-- The owner, operator, or agent requests a public garage or off-street parking facility (P01). -/
  requestsGarage : Bool := false
  /-- The towing is to a suitable street or highway parking location instead of department property (P01 allows either; true means that choice was used and an owner, operator, or agent is present to take custody). -/
  chooseStreetParking : Bool := false
  deriving DecidableEq, Repr

/-- Where the towing service must tow the vehicle or object (P01): garage/off-street facility if no owner, operator or agent is present or one so requests; else street parking if chosen; else nearest department property; noDuty if not on such a crossing or not obstructing.
Does NOT cover fuel or tire services, tow-away on request (P03), or the department's limits (P02). -/
-- Law (P01): "the vehicle or object shall be towed by the towing service either to the nearest property of the
-- Department of Transportation ..., or to a suitable parking location on a public street or highway and thereupon
-- left in the custody of the owner or operator ..., or, if no owner, operator, or agent is present, or if an owner,
-- operator, or agent so requests, to a public garage or off-street parking facility."
-- Reading: the last "or" clause overrides the first two choices.
def towDestination (c : Case) : Destination :=
  if !(c.onCrossingWithTowService && c.obstructingOrMayObstruct) then Destination.noDuty
  else if !c.ownerOrAgentPresent || c.requestsGarage then Destination.publicGarage
  else if c.chooseStreetParking then Destination.publicStreetParking
  else Destination.nearestDeptProperty

#guard towDestination {} = Destination.noDuty
#guard towDestination { onCrossingWithTowService := true } = Destination.noDuty
#guard towDestination { obstructingOrMayObstruct := true } = Destination.noDuty
#guard towDestination { onCrossingWithTowService := true, obstructingOrMayObstruct := true } = Destination.publicGarage
#guard towDestination { onCrossingWithTowService := true, obstructingOrMayObstruct := true, ownerOrAgentPresent := true } = Destination.nearestDeptProperty
#guard towDestination { onCrossingWithTowService := true, obstructingOrMayObstruct := true, ownerOrAgentPresent := true, chooseStreetParking := true } = Destination.publicStreetParking
#guard towDestination { onCrossingWithTowService := true, obstructingOrMayObstruct := true, ownerOrAgentPresent := true, requestsGarage := true, chooseStreetParking := true } = Destination.publicGarage
#guard towDestination { onCrossingWithTowService := true, obstructingOrMayObstruct := true, requestsGarage := true } = Destination.publicGarage
#guard towDestination { onCrossingWithTowService := true, obstructingOrMayObstruct := true, chooseStreetParking := true } = Destination.publicGarage

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not on tow-service crossing (P01): only crossings with towing service
#guard (towDestination {onCrossingWithTowService := false, obstructingOrMayObstruct := true, ownerOrAgentPresent := true} == Destination.noDuty)

-- crossing, not obstructing (P01): must be obstructing or may obstruct
#guard (towDestination {onCrossingWithTowService := true, obstructingOrMayObstruct := false, ownerOrAgentPresent := true} == Destination.noDuty)

-- crossing, not obstructing, nobody present (P01): condition not met
#guard (towDestination {onCrossingWithTowService := true, obstructingOrMayObstruct := false, ownerOrAgentPresent := false} == Destination.noDuty)

-- nothing applies (P01): neither condition
#guard (towDestination {} == Destination.noDuty)

-- owner present requests garage (P01): if an owner so requests, to a public garage
#guard (towDestination {onCrossingWithTowService := true, obstructingOrMayObstruct := true, ownerOrAgentPresent := true, requestsGarage := true} == Destination.publicGarage)

-- owner requests garage, street would be chosen (P01): request controls
#guard (towDestination {onCrossingWithTowService := true, obstructingOrMayObstruct := true, ownerOrAgentPresent := true, requestsGarage := true, chooseStreetParking := true} == Destination.publicGarage)

-- owner present, street parking (P01): street location left in owner's custody
#guard (towDestination {onCrossingWithTowService := true, obstructingOrMayObstruct := true, ownerOrAgentPresent := true, chooseStreetParking := true} == Destination.publicStreetParking)

-- owner present, department property (P01): nearest department property
#guard (towDestination {onCrossingWithTowService := true, obstructingOrMayObstruct := true, ownerOrAgentPresent := true} == Destination.nearestDeptProperty)

-- not on crossing, request (P01): section's duty does not apply
#guard (towDestination {onCrossingWithTowService := false, obstructingOrMayObstruct := true, ownerOrAgentPresent := true, requestsGarage := true} == Destination.noDuty)

-- not obstructing, request (P01): not obstructing
#guard (towDestination {onCrossingWithTowService := true, obstructingOrMayObstruct := false, ownerOrAgentPresent := true, requestsGarage := true} == Destination.noDuty)

-- not obstructing, street chosen (P01): not obstructing
#guard (towDestination {onCrossingWithTowService := true, obstructingOrMayObstruct := false, ownerOrAgentPresent := true, chooseStreetParking := true} == Destination.noDuty)

-- not on crossing, not obstructing (P01): neither condition
#guard (towDestination {onCrossingWithTowService := false, obstructingOrMayObstruct := false, ownerOrAgentPresent := true, chooseStreetParking := true} == Destination.noDuty)

end CaliforniaLaw.VEH.S23272
