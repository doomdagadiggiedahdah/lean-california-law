/-!
# Vehicle Code § 23226

Status: **passed**

## The law

Stats. 2019, Ch. 497, Sec. 277 (AB 991, 2019-20 session). In force from 2020-01-01.

**P01** (a) It is unlawful for any driver to keep in the passenger compartment of a motor vehicle, when the vehicle is upon any highway or on lands, as described in subdivision (c) of Section 23220, any bottle, can, or other receptacle containing any alcoholic beverage that has been opened, or a seal broken, or the contents of which have been partially removed.

**P02** (b) It is unlawful for any passenger to keep in the passenger compartment of a motor vehicle, when the vehicle is upon any highway or on lands, as described in subdivision (c) of Section 23220, any bottle, can, or other receptacle containing any alcoholic beverage that has been opened or a seal broken, or the contents of which have been partially removed.

**P03** (c) This section does not apply to the living quarters of a housecar or camper.
-/

/-!
## Choices made where the text is open

- Subd. (a) says the receptacle must be in the "passenger compartment"; the text does not say whether a trunk or glove box counts. I rely on the inPassengerCompartment fact.
- Subd. (a) and (b) are worded slightly differently ("or a seal broken" without a comma in (b)); I read them as the same test.
- Whether a person who is not the driver or a passenger (for example an owner not in the vehicle) is covered is not addressed by this section; the Role type has only driver and passenger.
-/

namespace CaliforniaLaw.VEH.S23226

/-- Which role the person has in the vehicle. -/
inductive Role where
  /-- The driver (P01). -/
  | driver
  /-- A passenger (P02). -/
  | passenger
  deriving DecidableEq, Repr

/-- Facts about one person and one receptacle (VEH 23226). -/
structure Case where
  /-- P01-P02: the person's role. -/
  role : Role := Role.driver
  /-- P01-P02: the vehicle is a motor vehicle upon a highway or on lands described in Section 23220(c). -/
  onHighwayOrCovered : Bool := true
  /-- P01-P02: the receptacle (bottle, can, other) contains an alcoholic beverage. -/
  containsAlcohol : Bool := true
  /-- P01-P02: it has been opened, or its seal broken, or contents partially removed. -/
  openedOrPartiallyRemoved : Bool := false
  /-- P01-P02: the receptacle is kept in the passenger compartment. -/
  inPassengerCompartment : Bool := true
  /-- P03: the receptacle is in the living quarters of a housecar or camper. -/
  inHousecarOrCamperLivingQuarters : Bool := false
  deriving DecidableEq, Repr

/-- True if the person's keeping the receptacle is unlawful under this section. Does not cover penalties or possession by others. -/
-- (a) "It is unlawful for any driver to keep in the passenger compartment of a motor vehicle,
--     when the vehicle is upon any highway or on lands, ... any bottle, can, or other receptacle
--     containing any alcoholic beverage that has been opened, or a seal broken, or the contents
--     of which have been partially removed."
-- (b) the same for "any passenger".  Both roles therefore give the same result.
-- (c) "This section does not apply to the living quarters of a housecar or camper."
def unlawful (c : Case) : Bool :=
  (match c.role with
   | Role.driver => true
   | Role.passenger => true)
  && c.onHighwayOrCovered && c.containsAlcohol && c.openedOrPartiallyRemoved
  && c.inPassengerCompartment && !c.inHousecarOrCamperLivingQuarters

#guard unlawful { openedOrPartiallyRemoved := true } == true
#guard unlawful { role := Role.passenger, openedOrPartiallyRemoved := true } == true
#guard unlawful {} == false
#guard unlawful { role := Role.passenger } == false
#guard unlawful { openedOrPartiallyRemoved := true, onHighwayOrCovered := false } == false
#guard unlawful { openedOrPartiallyRemoved := true, containsAlcohol := false } == false
#guard unlawful { openedOrPartiallyRemoved := true, inPassengerCompartment := false } == false
#guard unlawful { openedOrPartiallyRemoved := true, inHousecarOrCamperLivingQuarters := true } == false
#guard unlawful { role := Role.passenger, openedOrPartiallyRemoved := true, inHousecarOrCamperLivingQuarters := true } == false
#guard unlawful { role := Role.passenger, openedOrPartiallyRemoved := true, onHighwayOrCovered := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- driver, opened container in passenger compartment (P01): (a)
#guard (unlawful {role := Role.driver, openedOrPartiallyRemoved := true} == true)

-- passenger, opened container in passenger compartment (P02): (b)
#guard (unlawful {role := Role.passenger, openedOrPartiallyRemoved := true} == true)

-- driver, sealed container (P01): not opened
#guard (unlawful {role := Role.driver, openedOrPartiallyRemoved := false} == false)

-- passenger, sealed container (P02): not opened
#guard (unlawful {role := Role.passenger, openedOrPartiallyRemoved := false} == false)

-- driver, not on highway or covered lands (P01): location condition
#guard (unlawful {role := Role.driver, openedOrPartiallyRemoved := true, onHighwayOrCovered := false} == false)

-- passenger, not on highway or covered lands (P02): location condition
#guard (unlawful {role := Role.passenger, openedOrPartiallyRemoved := true, onHighwayOrCovered := false} == false)

-- driver, no alcohol (P01): must contain alcoholic beverage
#guard (unlawful {role := Role.driver, openedOrPartiallyRemoved := true, containsAlcohol := false} == false)

-- driver, outside passenger compartment (P01): only passenger compartment
#guard (unlawful {role := Role.driver, openedOrPartiallyRemoved := true, inPassengerCompartment := false} == false)

-- passenger, outside passenger compartment (P02): only passenger compartment
#guard (unlawful {role := Role.passenger, openedOrPartiallyRemoved := true, inPassengerCompartment := false} == false)

-- driver, housecar living quarters (P01 P03): (c) exclusion
#guard (unlawful {role := Role.driver, openedOrPartiallyRemoved := true, inHousecarOrCamperLivingQuarters := true} == false)

-- passenger, camper living quarters (P02 P03): (c) exclusion
#guard (unlawful {role := Role.passenger, openedOrPartiallyRemoved := true, inHousecarOrCamperLivingQuarters := true} == false)

-- passenger, no alcohol (P02): must contain alcoholic beverage
#guard (unlawful {role := Role.passenger, openedOrPartiallyRemoved := true, containsAlcohol := false} == false)

end CaliforniaLaw.VEH.S23226
