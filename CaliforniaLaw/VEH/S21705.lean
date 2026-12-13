/-!
# Vehicle Code § 21705

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Motor vehicles being driven outside of a business or residence district in a caravan or motorcade, whether or not towing other vehicles, shall be so operated as to allow sufficient space and in no event less than 100 feet between each vehicle or combination of vehicles so as to enable any other vehicle to overtake or pass.
-/

/-!
## Choices made where the text is open

- "Sufficient space ... to enable any other vehicle to overtake or pass" is a judgment; I take it as the input gapAllowsOvertaking and require it in addition to the 100 foot minimum. Is that the intended reading, or can 100 feet alone be enough?
-/

namespace CaliforniaLaw.VEH.S21705

/-- A motor vehicle in a caravan or motorcade. -/
structure Case where
  /-- The vehicle is driven in a caravan or motorcade, whether or not towing (P01). -/
  inCaravanOrMotorcade : Bool := true
  /-- The location is outside a business or residence district (P01). -/
  outsideBusinessOrResidenceDistrict : Bool := true
  /-- Space in feet between this vehicle (or combination) and the next one, in the caravan (P01). -/
  gapFeet : Nat := 0
  /-- The space is enough to let another vehicle overtake or pass (P01). -/
  gapAllowsOvertaking : Bool := true
  deriving DecidableEq, Repr

/-- Minimum required space in feet between vehicles: 100 when the rule applies (caravan or motorcade outside a business or residence district), otherwise 0. -/
-- "Motor vehicles being driven outside of a business or residence district in a caravan
-- or motorcade ... shall be so operated as to allow sufficient space and in no event less
-- than 100 feet between each vehicle or combination of vehicles ..."
def requiredGapFeet (c : Case) : Nat :=
  if c.inCaravanOrMotorcade && c.outsideBusinessOrResidenceDistrict then 100 else 0

/-- True if the driver complies: the rule does not apply, or the space is at least 100 feet and enough to allow overtaking. -/
-- Reading: both "sufficient space ... to enable any other vehicle to overtake or pass"
-- and "in no event less than 100 feet" must hold.
def complies (c : Case) : Bool :=
  if c.inCaravanOrMotorcade && c.outsideBusinessOrResidenceDistrict then
    Nat.ble 100 c.gapFeet && c.gapAllowsOvertaking
  else true

#guard requiredGapFeet {} == 100
#guard requiredGapFeet { inCaravanOrMotorcade := false } == 0
#guard requiredGapFeet { outsideBusinessOrResidenceDistrict := false } == 0
#guard complies { gapFeet := 100 }
#guard !complies { gapFeet := 99 }
#guard complies { gapFeet := 101 }
#guard !complies { gapFeet := 0 }
#guard !complies { gapFeet := 500, gapAllowsOvertaking := false }
#guard complies { gapFeet := 0, inCaravanOrMotorcade := false }
#guard complies { gapFeet := 0, outsideBusinessOrResidenceDistrict := false }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- required gap applies (P01): caravan outside district
#guard (requiredGapFeet {} == 100)

-- required gap not caravan (P01): rule only for caravans
#guard (requiredGapFeet {inCaravanOrMotorcade := false} == 0)

-- required gap inside district (P01): rule only outside districts
#guard (requiredGapFeet {outsideBusinessOrResidenceDistrict := false} == 0)

-- required gap neither (P01): rule does not apply
#guard (requiredGapFeet {inCaravanOrMotorcade := false, outsideBusinessOrResidenceDistrict := false} == 0)

-- exactly 100 (P01): not less than 100
#guard (complies {gapFeet := 100} == true)

-- 99 feet (P01): less than 100
#guard (complies {gapFeet := 99} == false)

-- 101 feet (P01): over 100
#guard (complies {gapFeet := 101} == true)

-- 0 feet (P01): less than 100
#guard (complies {gapFeet := 0} == false)

-- 100 feet but no room to pass (P01): must also be sufficient to pass
#guard (complies {gapFeet := 100, gapAllowsOvertaking := false} == false)

-- 500 feet but no room to pass (P01): must be sufficient space
#guard (complies {gapFeet := 500, gapAllowsOvertaking := false} == false)

-- 99 feet, sufficient anyway (P01): in no event less than 100
#guard (complies {gapFeet := 99, gapAllowsOvertaking := true} == false)

-- not caravan, small gap (P01): rule does not apply
#guard (complies {inCaravanOrMotorcade := false, gapFeet := 10, gapAllowsOvertaking := false} == true)

-- inside district, small gap (P01): rule does not apply in district
#guard (complies {outsideBusinessOrResidenceDistrict := false, gapFeet := 50} == true)

end CaliforniaLaw.VEH.S21705
