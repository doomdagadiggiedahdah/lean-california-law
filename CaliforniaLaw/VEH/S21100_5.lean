/-!
# Vehicle Code § 21100.5

Status: **passed**

## The law

Stats. 1974, Ch. 286. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** Notwithstanding any other provisions of law, local authorities of any city which is on a natural island with an area in excess of 20,000 acres and which is within a county having a population in excess of 4,000,000, may, if they determine such rules and regulations to be necessary in view of the special problem existing thereon with respect to the size and nature of the streets of the city and with respect to the characteristics and nature of the city itself, adopt rules and regulations by ordinance or resolution on the following matters:

**P02** (a) Regulating the size of vehicles used on streets under their jurisdiction.

**P03** (b) Regulating the number of vehicles permitted on streets under their jurisdiction.

**P04** (c) Prohibiting the operation, on streets under their jurisdiction, of designated classes of vehicles.

**P05** (d) Establishing noise limits, which are different from those prescribed by this code, for vehicles operated on streets under their jurisdiction and prohibiting the operation of vehicles which exceed such limits.

**P06** (e) Establishing a maximum speed limit lower than that which the local authority otherwise permitted by this code to establish.

**P07** This section shall not apply to vehicles of utilities which are under the jurisdiction of the Public Utilities Commission while engaged in maintenance and construction type service work.
-/

/-!
## Choices made where the text is open

- P01: "with an area in excess of 20,000 acres" could describe the island or the city; I followed the header and used the island.
- P01 "determine such rules to be necessary in view of the special problem": whether the determination is reviewable by a court is left open. I only check that a determination was made.
- P06: "lower than that which the local authority otherwise permitted by this code to establish" needs a comparison with another rule; the header has no field, so any lowerMaxSpeed matter passes.
- P05: noise limits "different from those prescribed by this code" is likewise not checked beyond the matter label.
- P07 exempts PUC utility vehicles doing maintenance and construction work; I read it as removing the city's power over those vehicles only.
- Header gap: no field says whether the rule is limited to one of (a) to (e) precisely, other than the Matter label.
- A lower maximum speed limit (P06) where the rule is not limited to streets under the city's jurisdiction: unlike (a)-(d), paragraph (e) does not mention streets under their jurisdiction.
-/

/-!
## Points a checker marked as unclear or missing

- P07 ('this section shall not apply to' PUC utility vehicles doing maintenance/construction work) is modeled as the rule not applying to that vehicle, which fits the per-vehicle framing of mayAdopt.
- Matter.lowerMaxSpeed and Matter.noiseLimits do not check that the speed limit is actually lower than the authority could otherwise set, or that the noise limits actually differ from the code's; those conditions are folded into the choice of matter.
-/

namespace CaliforniaLaw.VEH.S21100_5

/-- The matter the local rule would regulate (VEH 21100.5 P02-P06). -/
inductive Matter where
  /-- Size of vehicles used on streets (P02). -/
  | vehicleSize
  /-- Number of vehicles permitted on streets (P03). -/
  | vehicleNumber
  /-- Prohibiting operation of designated classes of vehicles (P04). -/
  | prohibitClassOfVehicle
  /-- Noise limits different from the code's, and prohibiting vehicles that exceed them (P05). -/
  | noiseLimits
  /-- A maximum speed limit lower than the local authority could otherwise establish under the code (P06). -/
  | lowerMaxSpeed
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a city's proposed rule. -/
structure Case where
  /-- P01: the city is on a natural island. -/
  cityOnNaturalIsland : Bool := false
  /-- P01: area of the natural island in acres. -/
  islandAcres : Nat := 0
  /-- P01: population of the county containing the city, in persons. -/
  countyPopulation : Nat := 0
  /-- P01: the local authorities determine the rule necessary in view of the special problem about the size and nature of the streets and the characteristics and nature of the city. -/
  determinedNecessary : Bool := false
  /-- P01: the rule is adopted by ordinance or resolution. -/
  byOrdinanceOrResolution : Bool := false
  /-- P02-P06: the matter regulated. -/
  matter : Matter := Matter.other
  /-- P02-P06: the rule applies to streets under the city's jurisdiction. -/
  streetsUnderCityJurisdiction : Bool := false
  /-- P07: the vehicle is a utility vehicle under the Public Utilities Commission's jurisdiction while engaged in maintenance and construction type service work. -/
  vehicleIsPucUtilityOnMaintenanceWork : Bool := false
  deriving DecidableEq, Repr

/-- Whether the city may apply this rule to the vehicle under this section (true = yes). Requires an island over 20,000 acres, county population over 4,000,000, a determination of necessity, ordinance or resolution, a listed matter on streets under its jurisdiction, and the vehicle not a P07 utility vehicle. Does NOT cover whether other law allows the rule. -/
-- P01: "Notwithstanding any other provisions of law, local authorities of any city which is on a natural island
-- with an area in excess of 20,000 acres and which is within a county having a population in excess of
-- 4,000,000, may, if they determine such rules and regulations to be necessary ..., adopt rules and
-- regulations by ordinance or resolution on the following matters:" (a) to (e) listed matters on streets
-- under their jurisdiction.
-- P07: "This section shall not apply to vehicles of utilities which are under the jurisdiction of the Public
-- Utilities Commission while engaged in maintenance and construction type service work."
def mayAdopt (c : Case) : Bool :=
  c.cityOnNaturalIsland && c.islandAcres > 20000 && c.countyPopulation > 4000000
    && c.determinedNecessary && c.byOrdinanceOrResolution
    && (c.matter != Matter.other) && c.streetsUnderCityJurisdiction
    && !c.vehicleIsPucUtilityOnMaintenanceWork

def ok : Case :=
  { cityOnNaturalIsland := true, islandAcres := 20001, countyPopulation := 4000001,
    determinedNecessary := true, byOrdinanceOrResolution := true, matter := Matter.vehicleSize,
    streetsUnderCityJurisdiction := true }

#guard mayAdopt ok = true
#guard mayAdopt {} = false
#guard mayAdopt { ok with islandAcres := 20000 } = false
#guard mayAdopt { ok with islandAcres := 20001 } = true
#guard mayAdopt { ok with countyPopulation := 4000000 } = false
#guard mayAdopt { ok with countyPopulation := 4000001 } = true
#guard mayAdopt { ok with matter := Matter.other } = false
#guard mayAdopt { ok with matter := Matter.lowerMaxSpeed } = true
#guard mayAdopt { ok with matter := Matter.noiseLimits } = true
#guard mayAdopt { ok with vehicleIsPucUtilityOnMaintenanceWork := true } = false
#guard mayAdopt { ok with cityOnNaturalIsland := false } = false
#guard mayAdopt { ok with determinedNecessary := false } = false
#guard mayAdopt { ok with byOrdinanceOrResolution := false } = false
#guard mayAdopt { ok with streetsUnderCityJurisdiction := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met, vehicle size (P01 P02): just over both limits
#guard (mayAdopt {cityOnNaturalIsland := true, islandAcres := 20001, countyPopulation := 4000001, determinedNecessary := true, byOrdinanceOrResolution := true, matter := Matter.vehicleSize, streetsUnderCityJurisdiction := true} == true)

-- island exactly 20,000 acres (P01): must be in excess of 20,000
#guard (mayAdopt {cityOnNaturalIsland := true, islandAcres := 20000, countyPopulation := 4000001, determinedNecessary := true, byOrdinanceOrResolution := true, matter := Matter.vehicleSize, streetsUnderCityJurisdiction := true} == false)

-- island 19,999 acres (P01): under 20,000
#guard (mayAdopt {cityOnNaturalIsland := true, islandAcres := 19999, countyPopulation := 4000001, determinedNecessary := true, byOrdinanceOrResolution := true, matter := Matter.vehicleSize, streetsUnderCityJurisdiction := true} == false)

-- county exactly 4,000,000 (P01): must be in excess of 4,000,000
#guard (mayAdopt {cityOnNaturalIsland := true, islandAcres := 20001, countyPopulation := 4000000, determinedNecessary := true, byOrdinanceOrResolution := true, matter := Matter.vehicleSize, streetsUnderCityJurisdiction := true} == false)

-- county 3,999,999 (P01): under 4,000,000
#guard (mayAdopt {cityOnNaturalIsland := true, islandAcres := 20001, countyPopulation := 3999999, determinedNecessary := true, byOrdinanceOrResolution := true, matter := Matter.vehicleSize, streetsUnderCityJurisdiction := true} == false)

-- both limits exactly met (P01): neither exceeds
#guard (mayAdopt {cityOnNaturalIsland := true, islandAcres := 20000, countyPopulation := 4000000, determinedNecessary := true, byOrdinanceOrResolution := true, matter := Matter.vehicleSize, streetsUnderCityJurisdiction := true} == false)

-- not on a natural island (P01): natural island required
#guard (mayAdopt {cityOnNaturalIsland := false, islandAcres := 30000, countyPopulation := 9000000, determinedNecessary := true, byOrdinanceOrResolution := true, matter := Matter.vehicleSize, streetsUnderCityJurisdiction := true} == false)

-- no determination of necessity (P01): if they determine necessary
#guard (mayAdopt {cityOnNaturalIsland := true, islandAcres := 30000, countyPopulation := 9000000, determinedNecessary := false, byOrdinanceOrResolution := true, matter := Matter.vehicleSize, streetsUnderCityJurisdiction := true} == false)

-- not by ordinance or resolution (P01): by ordinance or resolution
#guard (mayAdopt {cityOnNaturalIsland := true, islandAcres := 30000, countyPopulation := 9000000, determinedNecessary := true, byOrdinanceOrResolution := false, matter := Matter.vehicleSize, streetsUnderCityJurisdiction := true} == false)

-- vehicle number (P03): listed matter (b)
#guard (mayAdopt {cityOnNaturalIsland := true, islandAcres := 30000, countyPopulation := 9000000, determinedNecessary := true, byOrdinanceOrResolution := true, matter := Matter.vehicleNumber, streetsUnderCityJurisdiction := true} == true)

-- prohibit class of vehicle (P04): listed matter (c)
#guard (mayAdopt {cityOnNaturalIsland := true, islandAcres := 30000, countyPopulation := 9000000, determinedNecessary := true, byOrdinanceOrResolution := true, matter := Matter.prohibitClassOfVehicle, streetsUnderCityJurisdiction := true} == true)

-- noise limits (P05): listed matter (d)
#guard (mayAdopt {cityOnNaturalIsland := true, islandAcres := 30000, countyPopulation := 9000000, determinedNecessary := true, byOrdinanceOrResolution := true, matter := Matter.noiseLimits, streetsUnderCityJurisdiction := true} == true)

-- lower max speed (P06): listed matter (e)
#guard (mayAdopt {cityOnNaturalIsland := true, islandAcres := 30000, countyPopulation := 9000000, determinedNecessary := true, byOrdinanceOrResolution := true, matter := Matter.lowerMaxSpeed, streetsUnderCityJurisdiction := true} == true)

-- unlisted matter (P01-P06): only listed matters
#guard (mayAdopt {cityOnNaturalIsland := true, islandAcres := 30000, countyPopulation := 9000000, determinedNecessary := true, byOrdinanceOrResolution := true, matter := Matter.other, streetsUnderCityJurisdiction := true} == false)

-- size rule off city streets (P02): streets under their jurisdiction
#guard (mayAdopt {cityOnNaturalIsland := true, islandAcres := 30000, countyPopulation := 9000000, determinedNecessary := true, byOrdinanceOrResolution := true, matter := Matter.vehicleSize, streetsUnderCityJurisdiction := false} == false)

-- noise rule off city streets (P05): streets under their jurisdiction
#guard (mayAdopt {cityOnNaturalIsland := true, islandAcres := 30000, countyPopulation := 9000000, determinedNecessary := true, byOrdinanceOrResolution := true, matter := Matter.noiseLimits, streetsUnderCityJurisdiction := false} == false)

-- PUC utility on maintenance work (P07): section shall not apply to such vehicles
#guard (mayAdopt {cityOnNaturalIsland := true, islandAcres := 30000, countyPopulation := 9000000, determinedNecessary := true, byOrdinanceOrResolution := true, matter := Matter.vehicleSize, streetsUnderCityJurisdiction := true, vehicleIsPucUtilityOnMaintenanceWork := true} == false)

-- PUC utility, speed rule (P06 P07): utility exclusion
#guard (mayAdopt {cityOnNaturalIsland := true, islandAcres := 30000, countyPopulation := 9000000, determinedNecessary := true, byOrdinanceOrResolution := true, matter := Matter.lowerMaxSpeed, streetsUnderCityJurisdiction := true, vehicleIsPucUtilityOnMaintenanceWork := true} == false)

-- defaults (P01): no qualifying city
#guard (mayAdopt {} == false)

end CaliforniaLaw.VEH.S21100_5
