/-!
# Vehicle Code § 21656

Status: **passed**

## The law

Stats. 2015, Ch. 265, Sec. 1 (AB 208, 2015-16 session). In force from 2016-01-01.

**P01** On a two-lane highway where passing is unsafe because of traffic in the opposite direction or other conditions, any vehicle proceeding upon the highway at a speed less than the normal speed of traffic moving in the same direction at that time, behind which five or more vehicles are formed in line, shall turn off the roadway at the
nearest place designated as a turnout by signs erected by the authority having jurisdiction over the highway, or wherever sufficient area for a safe turnout exists, in order to permit the vehicles following it to proceed.
-/

/-!
## Choices made where the text is open

- The text says to turn off at the "nearest" signed turnout "or wherever sufficient area for a safe turnout exists". Plainest reading used: the duty exists if either a signed turnout or a safe area is available. Whether a far-away signed turnout counts when a nearer safe area exists is not decided.
-/

/-!
## Points a checker marked as unclear or missing

- the code also requires that a signed turnout or a safe turnout area exists, so it returns false with 5 vehicles and no turnout. The words put the duty on the four triggers and use the turnout clause to say WHERE to turn off ('at the nearest place ... or wherever sufficient area ... exists'). Requiring that such a place exists is a fair reading, since the duty cannot be performed without one.
- signedTurnoutAvailable means a signed turnout 'nearby'. The section says 'nearest', with no distance limit, so a signed turnout further ahead cannot be expressed. With the code's fields, such a case would wrongly read as no duty.
-/

namespace CaliforniaLaw.VEH.S21656

/-- Facts about a slow vehicle on a highway (VEH 21656). -/
structure Case where
  /-- The highway is a two-lane highway (P01). -/
  twoLaneHighway : Bool := true
  /-- Passing is unsafe because of opposing traffic or other conditions (P01). -/
  passingUnsafe : Bool := false
  /-- The vehicle's speed is less than the normal speed of traffic moving in the same direction at that time (P01). -/
  slowerThanNormalTraffic : Bool := false
  /-- Number of vehicles formed in line behind it (P01). -/
  vehiclesInLineBehind : Nat := 0
  /-- A turnout designated by signs erected by the authority having jurisdiction exists nearby (P01). -/
  signedTurnoutAvailable : Bool := false
  /-- Sufficient area for a safe turnout exists elsewhere (P01). -/
  safeTurnoutAreaExists : Bool := false
  deriving DecidableEq, Repr

/-- True iff the driver is required to turn off the roadway to let following vehicles pass: two-lane highway, passing unsafe, slower than normal traffic, five or more vehicles in line, and a signed turnout or a safe area exists (P01). Not about which turnout. -/
/- P01: "On a two-lane highway where passing is unsafe because of traffic in the opposite direction or
   other conditions, any vehicle proceeding upon the highway at a speed less than the normal speed of
   traffic moving in the same direction at that time, behind which five or more vehicles are formed
   in line, shall turn off the roadway at the nearest place designated as a turnout by signs erected
   by the authority having jurisdiction over the highway, or wherever sufficient area for a safe
   turnout exists, in order to permit the vehicles following it to proceed."
   Five or more means at least 5. The "or" is between the two kinds of turnout place. -/
def mustTurnOff (c : Case) : Bool :=
  c.twoLaneHighway && c.passingUnsafe && c.slowerThanNormalTraffic
    && decide (c.vehiclesInLineBehind ≥ 5)
    && (c.signedTurnoutAvailable || c.safeTurnoutAreaExists)

#guard mustTurnOff { passingUnsafe := true, slowerThanNormalTraffic := true, vehiclesInLineBehind := 5, signedTurnoutAvailable := true } == true
#guard mustTurnOff { passingUnsafe := true, slowerThanNormalTraffic := true, vehiclesInLineBehind := 4, signedTurnoutAvailable := true } == false
#guard mustTurnOff { passingUnsafe := true, slowerThanNormalTraffic := true, vehiclesInLineBehind := 6, safeTurnoutAreaExists := true } == true
#guard mustTurnOff { passingUnsafe := true, slowerThanNormalTraffic := true, vehiclesInLineBehind := 5 } == false
#guard mustTurnOff { passingUnsafe := false, slowerThanNormalTraffic := true, vehiclesInLineBehind := 5, signedTurnoutAvailable := true } == false
#guard mustTurnOff { passingUnsafe := true, slowerThanNormalTraffic := false, vehiclesInLineBehind := 5, signedTurnoutAvailable := true } == false
#guard mustTurnOff { twoLaneHighway := false, passingUnsafe := true, slowerThanNormalTraffic := true, vehiclesInLineBehind := 5, signedTurnoutAvailable := true } == false
#guard mustTurnOff { passingUnsafe := true, slowerThanNormalTraffic := true, vehiclesInLineBehind := 0, signedTurnoutAvailable := true, safeTurnoutAreaExists := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly five behind, signed turnout (P01): five or more vehicles; at the limit
#guard (mustTurnOff {passingUnsafe := true, slowerThanNormalTraffic := true, vehiclesInLineBehind := 5, signedTurnoutAvailable := true} == true)

-- four behind (P01): one under five
#guard (mustTurnOff {passingUnsafe := true, slowerThanNormalTraffic := true, vehiclesInLineBehind := 4, signedTurnoutAvailable := true} == false)

-- six behind (P01): one over five
#guard (mustTurnOff {passingUnsafe := true, slowerThanNormalTraffic := true, vehiclesInLineBehind := 6, signedTurnoutAvailable := true} == true)

-- zero behind (P01): no line formed
#guard (mustTurnOff {passingUnsafe := true, slowerThanNormalTraffic := true, vehiclesInLineBehind := 0, signedTurnoutAvailable := true, safeTurnoutAreaExists := true} == false)

-- safe area only, no signed turnout (P01): 'or wherever sufficient area for a safe turnout exists'
#guard (mustTurnOff {passingUnsafe := true, slowerThanNormalTraffic := true, vehiclesInLineBehind := 5, safeTurnoutAreaExists := true} == true)

-- both turnout types (P01): all conditions met
#guard (mustTurnOff {passingUnsafe := true, slowerThanNormalTraffic := true, vehiclesInLineBehind := 10, signedTurnoutAvailable := true, safeTurnoutAreaExists := true} == true)

-- no turnout of any kind (P01): nowhere to turn off
#guard (mustTurnOff {passingUnsafe := true, slowerThanNormalTraffic := true, vehiclesInLineBehind := 7} == false)

-- not a two-lane highway (P01): section applies on a two-lane highway
#guard (mustTurnOff {twoLaneHighway := false, passingUnsafe := true, slowerThanNormalTraffic := true, vehiclesInLineBehind := 5, signedTurnoutAvailable := true} == false)

-- passing is safe (P01): only where passing is unsafe
#guard (mustTurnOff {passingUnsafe := false, slowerThanNormalTraffic := true, vehiclesInLineBehind := 5, signedTurnoutAvailable := true} == false)

-- not slower than normal traffic (P01): only a vehicle slower than normal traffic
#guard (mustTurnOff {passingUnsafe := true, slowerThanNormalTraffic := false, vehiclesInLineBehind := 8, signedTurnoutAvailable := true} == false)

-- four behind with safe area (P01): below five even with turnout
#guard (mustTurnOff {passingUnsafe := true, slowerThanNormalTraffic := true, vehiclesInLineBehind := 4, safeTurnoutAreaExists := true} == false)

-- not two-lane and passing safe, many behind (P01): two conditions fail
#guard (mustTurnOff {twoLaneHighway := false, passingUnsafe := false, slowerThanNormalTraffic := true, vehiclesInLineBehind := 20, safeTurnoutAreaExists := true} == false)

-- defaults (P01): nothing met
#guard (mustTurnOff {} == false)

end CaliforniaLaw.VEH.S21656
