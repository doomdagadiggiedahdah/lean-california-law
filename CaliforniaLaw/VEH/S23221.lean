/-!
# Vehicle Code § 23221

Status: **passed**

## The law

Stats. 2017, Ch. 232, Sec. 2 (SB 65, 2017-18 session). In force from 2018-01-01.

**P01** (a) A driver shall not drink any alcoholic beverage or smoke or ingest marijuana or any marijuana product while driving a motor vehicle upon a highway.

**P02** (b) A passenger shall not drink any alcoholic beverage or smoke or ingest marijuana or any marijuana product while in a motor vehicle being driven upon a highway.

**P03** (c) A violation of this section shall be punished as an infraction.
-/

/-!
## Choices made where the text is open

- "while driving" (driver) and "being driven" (passenger) are worded differently; I treated both as the single header fact `vehicleDrivenOnHighway`. Do they mean the same (for example a parked vehicle with the engine running)?
- Does "upon a highway" cover places such as private roads or parking lots? The header gives a single yes/no.
-/

namespace CaliforniaLaw.VEH.S23221

/-- The person's role in the vehicle (P01, P02). -/
inductive Role where
  /-- The driver (P01). -/
  | driver
  /-- A passenger (P02). -/
  | passenger
  deriving DecidableEq, Repr

/-- One occasion of consumption (P01-P02). -/
structure Case where
  /-- Whether the person was the driver or a passenger. -/
  role : Role := Role.driver
  /-- True if the person drank an alcoholic beverage (P01, P02). -/
  drankAlcohol : Bool := false
  /-- True if the person smoked or ingested marijuana or a marijuana product (P01, P02). -/
  usedMarijuana : Bool := false
  /-- True if the motor vehicle was being driven (moving under drive) upon a highway at that time (P01, P02). -/
  vehicleDrivenOnHighway : Bool := false
  deriving DecidableEq, Repr

/-- True if the person violated this section (an infraction under P03). Does not cover any fine amount. -/
-- (a) "A driver shall not drink any alcoholic beverage or smoke or ingest marijuana or any
-- marijuana product while driving a motor vehicle upon a highway."
-- (b) "A passenger shall not drink any alcoholic beverage or smoke or ingest marijuana or any
-- marijuana product while in a motor vehicle being driven upon a highway."
-- (c) "A violation of this section shall be punished as an infraction."
def isInfraction (c : Case) : Bool :=
  match c.role with
  | Role.driver => (c.drankAlcohol || c.usedMarijuana) && c.vehicleDrivenOnHighway
  | Role.passenger => (c.drankAlcohol || c.usedMarijuana) && c.vehicleDrivenOnHighway

#guard isInfraction { role := Role.driver, drankAlcohol := true, vehicleDrivenOnHighway := true } == true
#guard isInfraction { role := Role.driver, usedMarijuana := true, vehicleDrivenOnHighway := true } == true
#guard isInfraction { role := Role.driver, drankAlcohol := true, vehicleDrivenOnHighway := false } == false
#guard isInfraction { role := Role.driver, vehicleDrivenOnHighway := true } == false
#guard isInfraction { role := Role.passenger, drankAlcohol := true, vehicleDrivenOnHighway := true } == true
#guard isInfraction { role := Role.passenger, usedMarijuana := true, vehicleDrivenOnHighway := true } == true
#guard isInfraction { role := Role.passenger, usedMarijuana := true, vehicleDrivenOnHighway := false } == false
#guard isInfraction { role := Role.passenger, vehicleDrivenOnHighway := true } == false
#guard isInfraction { role := Role.driver, drankAlcohol := true, usedMarijuana := true, vehicleDrivenOnHighway := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- driver drinks on highway (P01 P03): driver drinking while driving on a highway
#guard (isInfraction { role := Role.driver, drankAlcohol := true, vehicleDrivenOnHighway := true } == true)

-- driver uses marijuana on highway (P01 P03): driver smoking/ingesting marijuana while driving on a highway
#guard (isInfraction { role := Role.driver, usedMarijuana := true, vehicleDrivenOnHighway := true } == true)

-- driver both on highway (P01 P03): either act suffices
#guard (isInfraction { role := Role.driver, drankAlcohol := true, usedMarijuana := true, vehicleDrivenOnHighway := true } == true)

-- driver drinks, not on highway (P01): only while driving upon a highway
#guard (isInfraction { role := Role.driver, drankAlcohol := true, vehicleDrivenOnHighway := false } == false)

-- driver marijuana, not on highway (P01): only while driving upon a highway
#guard (isInfraction { role := Role.driver, usedMarijuana := true, vehicleDrivenOnHighway := false } == false)

-- driver consumes nothing on highway (P01): no drinking or marijuana
#guard (isInfraction { role := Role.driver, vehicleDrivenOnHighway := true } == false)

-- passenger drinks on highway (P02 P03): passenger drinking in vehicle driven on highway
#guard (isInfraction { role := Role.passenger, drankAlcohol := true, vehicleDrivenOnHighway := true } == true)

-- passenger marijuana on highway (P02 P03): passenger using marijuana in vehicle driven on highway
#guard (isInfraction { role := Role.passenger, usedMarijuana := true, vehicleDrivenOnHighway := true } == true)

-- passenger both on highway (P02 P03): either act suffices
#guard (isInfraction { role := Role.passenger, drankAlcohol := true, usedMarijuana := true, vehicleDrivenOnHighway := true } == true)

-- passenger drinks, not on highway (P02): vehicle must be driven upon a highway
#guard (isInfraction { role := Role.passenger, drankAlcohol := true, vehicleDrivenOnHighway := false } == false)

-- passenger both, not on highway (P02): vehicle must be driven upon a highway
#guard (isInfraction { role := Role.passenger, drankAlcohol := true, usedMarijuana := true, vehicleDrivenOnHighway := false } == false)

-- passenger nothing on highway (P02): no drinking or marijuana
#guard (isInfraction { role := Role.passenger, vehicleDrivenOnHighway := true } == false)

-- all defaults (P01): nothing consumed, not on highway
#guard (isInfraction {} == false)

end CaliforniaLaw.VEH.S23221
