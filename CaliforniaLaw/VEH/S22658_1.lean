/-!
# Vehicle Code § 22658.1

Status: **passed**

## The law

Stats. 2001, Ch. 854, Sec. 68 (SB 205, 2001-02 session). In force from 2002-01-01.

**P01** (a) Any towing company that, in removing a vehicle, cuts, removes, otherwise damages, or leaves open a fence without the prior approval of the property owner or the person in charge of the property shall then and there do either of the following:

**P02** (1) Locate and notify the owner or person in charge of the property of the damage or open condition of the fence, the name and address of the towing company, and the license, registration, or identification number of the vehicle being
removed.

**P03** (2) Leave in a conspicuous place on the property the name and address of the towing company, and the license, registration, or identification number of the vehicle being removed, and shall without unnecessary delay, notify the police department of the city in which the property is located, or if the property is located in unincorporated territory, either the sheriff or the local headquarters of the Department of the California Highway Patrol, of that information and the location of the damaged or opened fence.

**P04** (b) Any person failing to comply with all the requirements of this section is guilty of an infraction.
-/

/-!
## Choices made where the text is open

- Does "then and there" (immediacy) apply to the owner-notification option and to leaving the note, beyond the "without unnecessary delay" for the agency? The header has no timing flag for these, so the facts are taken as already "then and there".
- The text does not say what happens if the note is left but the wrong agency (e.g. city police for unincorporated property) is told; treated as non-compliance with option 2.
-/

/-!
## Points a checker marked as unclear or missing

- The 'then and there' timing of option 1 and of the note in option 2 is folded into the notifiedOwnerFully and leftConspicuousNote flags. Option 2's notice must also contain the fence location, and that requirement is folded into agencyNotified.
-/

namespace CaliforniaLaw.VEH.S22658_1

/-- Which agency, if any, the towing company notified (P03). -/
inductive Agency where
  /-- No agency notified. -/
  | none
  /-- Police department of the city where the property is located. -/
  | cityPolice
  /-- The sheriff. -/
  | sheriff
  /-- Local headquarters of the Department of the California Highway Patrol. -/
  | chp
  deriving DecidableEq, Repr

/-- One towing event involving a fence (Vehicle Code 22658.1). -/
structure Case where
  /-- The person is a towing company removing a vehicle (P01). -/
  isTowingCompanyRemovingVehicle : Bool := true
  /-- In removing the vehicle the company cut, removed, otherwise damaged, or left open a fence (P01). -/
  fenceCutDamagedOrLeftOpen : Bool := false
  /-- The company had prior approval of the property owner or person in charge for that (P01). -/
  hadPriorApproval : Bool := false
  /-- Option 1: then and there, the company located and notified the owner or person in charge of the property, telling them of the damage or open condition of the fence, the company's name and address, and the vehicle's license, registration or identification number (P02). -/
  notifiedOwnerFully : Bool := false
  /-- Option 2: then and there, the company left in a conspicuous place on the property a note with its name and address and the vehicle's license, registration or identification number (P03). -/
  leftConspicuousNote : Bool := false
  /-- The property is located in unincorporated territory (false means inside a city) (P03). -/
  propertyUnincorporated : Bool := false
  /-- The agency notified of the note's information and the location of the damaged or opened fence (P03). -/
  agencyNotified : Agency := Agency.none
  /-- The agency was notified without unnecessary delay (P03). -/
  notifiedWithoutUnnecessaryDelay : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the company is guilty of an infraction: it cut, damaged or left open a fence without prior approval and complied with neither option (owner notified fully; or note left AND the right agency promptly notified: city police if in a city, sheriff or CHP if unincorporated) (P01-P04); else 0. -/
-- P01: "Any towing company that, in removing a vehicle, cuts, removes, otherwise damages, or
-- leaves open a fence without the prior approval ... shall then and there do either of the following"
-- P02: "(1) Locate and notify the owner or person in charge ..."
-- P03: "(2) Leave in a conspicuous place ... and shall without unnecessary delay, notify the police
-- department of the city ..., or if ... unincorporated territory, either the sheriff or the local
-- headquarters of the Department of the California Highway Patrol"
-- P04: "Any person failing to comply with all the requirements of this section is guilty of an infraction."
-- Option 2 needs the note AND the right agency, promptly. Infraction when neither option is met.
def guiltyOfInfraction (c : Case) : Nat :=
  let agencyOk : Bool := (match c.agencyNotified with
    | Agency.cityPolice => !c.propertyUnincorporated
    | Agency.sheriff => c.propertyUnincorporated
    | Agency.chp => c.propertyUnincorporated
    | Agency.none => false)
  let option2 : Bool := c.leftConspicuousNote && agencyOk && c.notifiedWithoutUnnecessaryDelay
  if c.isTowingCompanyRemovingVehicle && c.fenceCutDamagedOrLeftOpen && !c.hadPriorApproval
      && !(c.notifiedOwnerFully || option2) then 1 else 0

#guard guiltyOfInfraction { fenceCutDamagedOrLeftOpen := true } = 1
#guard guiltyOfInfraction { fenceCutDamagedOrLeftOpen := true, hadPriorApproval := true } = 0
#guard guiltyOfInfraction { fenceCutDamagedOrLeftOpen := true, notifiedOwnerFully := true } = 0
#guard guiltyOfInfraction { fenceCutDamagedOrLeftOpen := true, leftConspicuousNote := true, agencyNotified := Agency.cityPolice, notifiedWithoutUnnecessaryDelay := true } = 0
#guard guiltyOfInfraction { fenceCutDamagedOrLeftOpen := true, leftConspicuousNote := true, agencyNotified := Agency.cityPolice, propertyUnincorporated := true, notifiedWithoutUnnecessaryDelay := true } = 1
#guard guiltyOfInfraction { fenceCutDamagedOrLeftOpen := true, leftConspicuousNote := true, agencyNotified := Agency.sheriff, propertyUnincorporated := true, notifiedWithoutUnnecessaryDelay := true } = 0
#guard guiltyOfInfraction { fenceCutDamagedOrLeftOpen := true, leftConspicuousNote := true, agencyNotified := Agency.chp, propertyUnincorporated := true, notifiedWithoutUnnecessaryDelay := true } = 0
#guard guiltyOfInfraction { fenceCutDamagedOrLeftOpen := true, leftConspicuousNote := true, agencyNotified := Agency.chp, notifiedWithoutUnnecessaryDelay := true } = 1
#guard guiltyOfInfraction { fenceCutDamagedOrLeftOpen := true, leftConspicuousNote := true, agencyNotified := Agency.cityPolice } = 1
#guard guiltyOfInfraction { fenceCutDamagedOrLeftOpen := true, leftConspicuousNote := true, notifiedWithoutUnnecessaryDelay := true } = 1
#guard guiltyOfInfraction {} = 0
#guard guiltyOfInfraction { isTowingCompanyRemovingVehicle := false, fenceCutDamagedOrLeftOpen := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fence cut, nothing done (P01 P04): neither option complied with
#guard (guiltyOfInfraction {fenceCutDamagedOrLeftOpen := true} == 1)

-- prior approval (P01): duty arises only without approval
#guard (guiltyOfInfraction {fenceCutDamagedOrLeftOpen := true, hadPriorApproval := true} == 0)

-- fence untouched (P01): no fence damage
#guard (guiltyOfInfraction {fenceCutDamagedOrLeftOpen := false} == 0)

-- owner notified fully (P02): option 1
#guard (guiltyOfInfraction {fenceCutDamagedOrLeftOpen := true, notifiedOwnerFully := true} == 0)

-- city: note and city police promptly (P03): option 2 in a city
#guard (guiltyOfInfraction {fenceCutDamagedOrLeftOpen := true, leftConspicuousNote := true, propertyUnincorporated := false, agencyNotified := Agency.cityPolice, notifiedWithoutUnnecessaryDelay := true} == 0)

-- city: note and sheriff (P03): city property requires city police
#guard (guiltyOfInfraction {fenceCutDamagedOrLeftOpen := true, leftConspicuousNote := true, propertyUnincorporated := false, agencyNotified := Agency.sheriff, notifiedWithoutUnnecessaryDelay := true} == 1)

-- unincorporated: sheriff (P03): sheriff allowed in unincorporated territory
#guard (guiltyOfInfraction {fenceCutDamagedOrLeftOpen := true, leftConspicuousNote := true, propertyUnincorporated := true, agencyNotified := Agency.sheriff, notifiedWithoutUnnecessaryDelay := true} == 0)

-- unincorporated: CHP (P03): CHP allowed in unincorporated territory
#guard (guiltyOfInfraction {fenceCutDamagedOrLeftOpen := true, leftConspicuousNote := true, propertyUnincorporated := true, agencyNotified := Agency.chp, notifiedWithoutUnnecessaryDelay := true} == 0)

-- unincorporated: city police (P03): wrong agency
#guard (guiltyOfInfraction {fenceCutDamagedOrLeftOpen := true, leftConspicuousNote := true, propertyUnincorporated := true, agencyNotified := Agency.cityPolice, notifiedWithoutUnnecessaryDelay := true} == 1)

-- city police with delay (P03): must notify without unnecessary delay
#guard (guiltyOfInfraction {fenceCutDamagedOrLeftOpen := true, leftConspicuousNote := true, propertyUnincorporated := false, agencyNotified := Agency.cityPolice, notifiedWithoutUnnecessaryDelay := false} == 1)

-- note but no agency (P03): option 2 requires agency notice
#guard (guiltyOfInfraction {fenceCutDamagedOrLeftOpen := true, leftConspicuousNote := true, agencyNotified := Agency.none} == 1)

-- agency but no note (P03): option 2 requires the note
#guard (guiltyOfInfraction {fenceCutDamagedOrLeftOpen := true, leftConspicuousNote := false, propertyUnincorporated := false, agencyNotified := Agency.cityPolice, notifiedWithoutUnnecessaryDelay := true} == 1)

-- not a towing company (P01): applies to towing companies removing vehicles
#guard (guiltyOfInfraction {isTowingCompanyRemovingVehicle := false, fenceCutDamagedOrLeftOpen := true} == 0)

end CaliforniaLaw.VEH.S22658_1
