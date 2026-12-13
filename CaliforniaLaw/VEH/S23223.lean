/-!
# Vehicle Code § 23223

Status: **passed**

## The law

Stats. 2019, Ch. 497, Sec. 275 (AB 991, 2019-20 session). In force from 2020-01-01.

**P01** (a) A driver shall not have in the driver’s possession, while in a motor vehicle upon a highway or on lands, as described in subdivision (c) of Section 23220, any bottle, can, or other receptacle, containing any alcoholic beverage that has been opened, or a seal broken, or the contents of which have been partially removed.

**P02** (b) A passenger shall not have in the passenger’s possession, while in a motor vehicle upon a highway or on lands, as described in subdivision (c) of Section 23220, any bottle, can, or other receptacle containing any alcoholic beverage that has been opened or a seal broken, or the contents of which have been partially removed.
-/

/-!
## Points a checker marked as unclear or missing

- a receptacle whose contents were fully removed may no longer be one 'containing any alcoholic beverage'; the code requires containsAlcoholicBeverage, which is a fair reading.
-/

namespace CaliforniaLaw.VEH.S23223

/-- The role of the person in the motor vehicle (P01, P02). -/
inductive Role where
  /-- The driver (P01). -/
  | driver
  /-- A passenger (P02). -/
  | passenger
  deriving DecidableEq, Repr

/-- Facts about one person with one container in a motor vehicle. -/
structure Case where
  /-- Whether the person is the driver or a passenger (P01, P02). -/
  role : Role := Role.driver
  /-- The person is in a motor vehicle (P01, P02). -/
  inMotorVehicle : Bool := true
  /-- The vehicle is upon a highway or on lands described in Section 23220(c) (P01, P02). Whether the place qualifies is one yes/no field, decided by Section 23220. -/
  onHighwayOrCovered23220cLands : Bool := true
  /-- The person has the bottle, can, or other receptacle in their possession (P01, P02). -/
  hasContainerInPossession : Bool := false
  /-- The container holds an alcoholic beverage (P01, P02). -/
  containsAlcoholicBeverage : Bool := false
  /-- The container has been opened (P01, P02). -/
  opened : Bool := false
  /-- The container's seal is broken (P01, P02). -/
  sealBroken : Bool := false
  /-- The contents have been partially removed (P01, P02). -/
  contentsPartiallyRemoved : Bool := false
  deriving DecidableEq, Repr

/-- True if the person's possession breaks the open-container rule for their role (P01 for a driver, P02 for a passenger). It does NOT cover penalties or other sections' exceptions. -/
/- (a) "A driver shall not have in the driver's possession, while in a motor vehicle upon a highway
   or on lands, as described in subdivision (c) of Section 23220, any bottle, can, or other
   receptacle, containing any alcoholic beverage that has been opened, or a seal broken, or the
   contents of which have been partially removed."
   (b) the same for "A passenger" and the "passenger's possession".
   The three container conditions are alternatives ("or"); any one suffices. The rule is the same
   for both roles, so each role is spelled out but with the same test. -/
def violatesOpenContainerRule (c : Case) : Bool :=
  let containerOk := c.hasContainerInPossession && c.containsAlcoholicBeverage &&
    (c.opened || c.sealBroken || c.contentsPartiallyRemoved)
  let placeOk := c.inMotorVehicle && c.onHighwayOrCovered23220cLands
  match c.role with
  | Role.driver => placeOk && containerOk
  | Role.passenger => placeOk && containerOk

#guard violatesOpenContainerRule { hasContainerInPossession := true, containsAlcoholicBeverage := true, opened := true } = true
#guard violatesOpenContainerRule { hasContainerInPossession := true, containsAlcoholicBeverage := true, sealBroken := true } = true
#guard violatesOpenContainerRule { hasContainerInPossession := true, containsAlcoholicBeverage := true, contentsPartiallyRemoved := true } = true
#guard violatesOpenContainerRule { hasContainerInPossession := true, containsAlcoholicBeverage := true } = false
#guard violatesOpenContainerRule { role := Role.passenger, hasContainerInPossession := true, containsAlcoholicBeverage := true, opened := true } = true
#guard violatesOpenContainerRule { role := Role.passenger, hasContainerInPossession := true, containsAlcoholicBeverage := true } = false
#guard violatesOpenContainerRule { hasContainerInPossession := false, containsAlcoholicBeverage := true, opened := true } = false
#guard violatesOpenContainerRule { hasContainerInPossession := true, containsAlcoholicBeverage := false, opened := true } = false
#guard violatesOpenContainerRule { inMotorVehicle := false, hasContainerInPossession := true, containsAlcoholicBeverage := true, opened := true } = false
#guard violatesOpenContainerRule { onHighwayOrCovered23220cLands := false, hasContainerInPossession := true, containsAlcoholicBeverage := true, opened := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- driver, opened alcohol (P01): opened container in driver's possession
#guard (violatesOpenContainerRule { role := Role.driver, hasContainerInPossession := true, containsAlcoholicBeverage := true, opened := true } == true)

-- driver, seal broken (P01): seal broken
#guard (violatesOpenContainerRule { role := Role.driver, hasContainerInPossession := true, containsAlcoholicBeverage := true, sealBroken := true } == true)

-- driver, partially removed (P01): contents partially removed
#guard (violatesOpenContainerRule { role := Role.driver, hasContainerInPossession := true, containsAlcoholicBeverage := true, contentsPartiallyRemoved := true } == true)

-- driver, sealed and full (P01): not opened, seal intact, nothing removed
#guard (violatesOpenContainerRule { role := Role.driver, hasContainerInPossession := true, containsAlcoholicBeverage := true } == false)

-- driver, opened non-alcoholic (P01): must contain alcoholic beverage
#guard (violatesOpenContainerRule { role := Role.driver, hasContainerInPossession := true, containsAlcoholicBeverage := false, opened := true } == false)

-- driver, not in possession (P01): possession required
#guard (violatesOpenContainerRule { role := Role.driver, hasContainerInPossession := false, containsAlcoholicBeverage := true, opened := true } == false)

-- driver, not on highway or covered lands (P01): place requirement
#guard (violatesOpenContainerRule { role := Role.driver, onHighwayOrCovered23220cLands := false, hasContainerInPossession := true, containsAlcoholicBeverage := true, opened := true } == false)

-- driver, not in motor vehicle (P01): must be in a motor vehicle
#guard (violatesOpenContainerRule { role := Role.driver, inMotorVehicle := false, hasContainerInPossession := true, containsAlcoholicBeverage := true, opened := true } == false)

-- passenger, opened alcohol (P02): passenger rule
#guard (violatesOpenContainerRule { role := Role.passenger, hasContainerInPossession := true, containsAlcoholicBeverage := true, opened := true } == true)

-- passenger, seal broken (P02): seal broken
#guard (violatesOpenContainerRule { role := Role.passenger, hasContainerInPossession := true, containsAlcoholicBeverage := true, sealBroken := true } == true)

-- passenger, partially removed (P02): contents partially removed
#guard (violatesOpenContainerRule { role := Role.passenger, hasContainerInPossession := true, containsAlcoholicBeverage := true, contentsPartiallyRemoved := true } == true)

-- passenger, sealed (P02): not open
#guard (violatesOpenContainerRule { role := Role.passenger, hasContainerInPossession := true, containsAlcoholicBeverage := true } == false)

-- passenger, not in possession (P02): possession required
#guard (violatesOpenContainerRule { role := Role.passenger, hasContainerInPossession := false, containsAlcoholicBeverage := true, opened := true } == false)

-- passenger, off highway (P02): place requirement
#guard (violatesOpenContainerRule { role := Role.passenger, onHighwayOrCovered23220cLands := false, hasContainerInPossession := true, containsAlcoholicBeverage := true, opened := true } == false)

-- passenger, all three open signs (P02): any one suffices
#guard (violatesOpenContainerRule { role := Role.passenger, hasContainerInPossession := true, containsAlcoholicBeverage := true, opened := true, sealBroken := true, contentsPartiallyRemoved := true } == true)

-- default facts (P01): no container
#guard (violatesOpenContainerRule {} == false)

end CaliforniaLaw.VEH.S23223
