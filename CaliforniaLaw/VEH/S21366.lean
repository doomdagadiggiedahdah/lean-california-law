/-!
# Vehicle Code § 21366

Status: **passed**

## The law

Stats. 1963, Ch. 1574. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** At each signal-controlled intersection on streets and highways, there shall be a street name sign clearly visible to traffic approaching from all directions.

**P02** The cost of erecting and maintaining the street name signs may be paid out of funds derived from the Highway Users Tax Fund or the Motor Vehicle License Fee Fund.
-/

/-!
## Choices made where the text is open

- "Clearly visible" is not defined; it is left to a court and not modelled.
- P02 "may be paid" from either fund: I read "or" as inclusive (both funds together are also allowed).
- "All directions" is read as every direction from which traffic approaches (the header's count), not a fixed four.
- costPaymentPermitted when no sign is required (not signal-controlled or not on a street/highway): P02 refers to "the street name signs" of P01; whether it covers other signs is not stated.
- costPaymentPermitted when paid from both funds together: "or" may or may not allow combining.
-/

/-!
## Points a checker marked as unclear or missing

- costPaymentPermitted returns 0 when neither fund is used. P02 only grants a permission and does not forbid other funds. The docstring says other sources are not covered, so 0 means 'not covered by P02', not 'forbidden'.
-/

namespace CaliforniaLaw.VEH.S21366

/-- Facts about one intersection (VEH 21366). -/
structure Case where
  /-- The intersection is on a street or highway (P01). -/
  onStreetOrHighway : Bool := true
  /-- The intersection is controlled by a traffic signal (P01). -/
  signalControlled : Bool := false
  /-- Number of directions from which traffic approaches the intersection (P01). -/
  approachDirections : Nat := 4
  /-- The cost of the signs is to be paid from the Highway Users Tax Fund (P02). -/
  paidFromHighwayUsersTaxFund : Bool := false
  /-- The cost of the signs is to be paid from the Motor Vehicle License Fee Fund (P02). -/
  paidFromMotorVehicleLicenseFeeFund : Bool := false
  deriving DecidableEq, Repr

/-- Number of directions of approach from which a street name sign must be clearly visible
at this intersection (P01). 0 if no sign is required. Does NOT cover who pays or sign design. -/
-- P01: "At each signal-controlled intersection on streets and highways, there shall be a street name sign clearly visible to traffic approaching from all directions."
-- Reading: "all directions" = every direction of approach.
def directionsRequiredVisible (c : Case) : Nat :=
  if c.onStreetOrHighway && c.signalControlled then c.approachDirections else 0

/-- 1 if the cost of erecting and maintaining the required signs may lawfully be paid from the
funds named in P02 (either of the two funds), else 0. Does NOT cover other funding sources. -/
-- P02: "The cost of erecting and maintaining the street name signs may be paid out of funds derived from the Highway Users Tax Fund or the Motor Vehicle License Fee Fund."
-- Reading: "or" is inclusive; either fund suffices.
def costPaymentPermitted (c : Case) : Nat :=
  if c.paidFromHighwayUsersTaxFund || c.paidFromMotorVehicleLicenseFeeFund then 1 else 0

#guard directionsRequiredVisible { signalControlled := true } == 4
#guard directionsRequiredVisible { signalControlled := true, approachDirections := 3 } == 3
#guard directionsRequiredVisible { signalControlled := true, approachDirections := 0 } == 0
#guard directionsRequiredVisible { signalControlled := false } == 0
#guard directionsRequiredVisible { signalControlled := true, onStreetOrHighway := false } == 0
#guard directionsRequiredVisible { signalControlled := true, approachDirections := 5 } == 5
#guard costPaymentPermitted { paidFromHighwayUsersTaxFund := true } == 1
#guard costPaymentPermitted { paidFromMotorVehicleLicenseFeeFund := true } == 1
#guard costPaymentPermitted { paidFromHighwayUsersTaxFund := true, paidFromMotorVehicleLicenseFeeFund := true } == 1
#guard costPaymentPermitted {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- signal, four approaches (P01): visible from all directions
#guard (directionsRequiredVisible {signalControlled := true, approachDirections := 4} == 4)

-- signal, three approaches (P01): all directions = 3
#guard (directionsRequiredVisible {signalControlled := true, approachDirections := 3} == 3)

-- signal, five approaches (P01): all directions = 5
#guard (directionsRequiredVisible {signalControlled := true, approachDirections := 5} == 5)

-- signal, one approach (P01): all directions = 1
#guard (directionsRequiredVisible {signalControlled := true, approachDirections := 1} == 1)

-- signal, zero approaches (P01): no directions
#guard (directionsRequiredVisible {signalControlled := true, approachDirections := 0} == 0)

-- no signal (P01): only signal-controlled intersections
#guard (directionsRequiredVisible {signalControlled := false, approachDirections := 4} == 0)

-- signal but not on street or highway (P01): only on streets and highways
#guard (directionsRequiredVisible {onStreetOrHighway := false, signalControlled := true, approachDirections := 4} == 0)

-- neither (P01): no requirement
#guard (directionsRequiredVisible {onStreetOrHighway := false, signalControlled := false} == 0)

-- funding does not change directions (P01 P02): P01 independent of fund
#guard (directionsRequiredVisible {signalControlled := true, approachDirections := 4, paidFromHighwayUsersTaxFund := true} == 4)

-- paid from Highway Users Tax Fund (P02): named fund
#guard (costPaymentPermitted {signalControlled := true, paidFromHighwayUsersTaxFund := true} == 1)

-- paid from Motor Vehicle License Fee Fund (P02): named fund
#guard (costPaymentPermitted {signalControlled := true, paidFromMotorVehicleLicenseFeeFund := true} == 1)

-- paid from neither fund (P02): not from a named fund
#guard (costPaymentPermitted {signalControlled := true} == 0)

end CaliforniaLaw.VEH.S21366
