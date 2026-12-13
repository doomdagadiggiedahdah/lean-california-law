/-!
# Vehicle Code § 22111

Status: **passed**

## The law

Stats. 1976, Ch. 751. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** All required signals given by hand and arm shall be given from the left side of a vehicle in the following manner:

**P02** (a) Left turn—hand and arm extended horizontally beyond the side of the vehicle.

**P03** (b) Right turn—hand and arm extended upward beyond the side of the vehicle, except that a bicyclist may extend the right hand and arm horizontally to the right side of the bicycle.

**P04** (c) Stop or sudden decrease of speed signal—hand and arm extended downward beyond the side of the
vehicle.
-/

/-!
## Choices made where the text is open

- A bicyclist's right-turn horizontal signal to the right side is read as an additional permitted option, not a replacement for the left-side upward signal. Please confirm.
- A bicyclist's right-side exception is applied only to right turns, not to left turns or stops.
-/

/-!
## Points a checker marked as unclear or missing

- the Case has no field for whether the arm extends 'beyond the side of the vehicle', and none for whether the signal was 'required' (P01). The code assumes both.
-/

namespace CaliforniaLaw.VEH.S22111

/-- The turn or stop being signalled (P02-P04). -/
inductive Maneuver where
  /-- Left turn (P02). -/
  | leftTurn
  /-- Right turn (P03). -/
  | rightTurn
  /-- Stop or sudden decrease of speed (P04). -/
  | stopOrSlow
  deriving DecidableEq, Repr

/-- Position of the hand and arm. -/
inductive ArmPosition where
  /-- Extended horizontally beyond the side of the vehicle. -/
  | horizontal
  /-- Extended upward beyond the side of the vehicle. -/
  | upward
  /-- Extended downward beyond the side of the vehicle. -/
  | downward
  deriving DecidableEq, Repr

/-- Which side of the vehicle the hand and arm are put out. -/
inductive Side where
  | left
  | right
  deriving DecidableEq, Repr

/-- One hand-and-arm signal that a driver gave (VEH 22111). -/
structure Case where
  /-- What the driver is signalling. -/
  maneuver : Maneuver := Maneuver.leftTurn
  /-- The driver is a bicyclist (P03). -/
  isBicyclist : Bool := false
  /-- Side of the vehicle (or bicycle) from which the signal was given (P01, P03). -/
  side : Side := Side.left
  /-- Position of the hand and arm used (P02-P04). -/
  arm : ArmPosition := ArmPosition.horizontal
  deriving DecidableEq, Repr

/-- 1 if the signal given is a permitted way, under this section, of giving the required hand-and-arm
signal for that maneuver, else 0. Does NOT cover when a signal is required or signal lights. -/
/- P01: "All required signals given by hand and arm shall be given from the left side of a vehicle"
   P02: "Left turn—hand and arm extended horizontally beyond the side of the vehicle."
   P03: "Right turn—hand and arm extended upward beyond the side of the vehicle, except that a
   bicyclist may extend the right hand and arm horizontally to the right side of the bicycle."
   P04: "Stop or sudden decrease of speed signal—hand and arm extended downward beyond the side
   of the vehicle."
   Reading: the bicyclist exception is an extra permitted way for a right turn; the left-side upward
   signal stays permitted for bicyclists. -/
def signalIsPermitted (c : Case) : Nat :=
  match c.maneuver with
  | Maneuver.leftTurn =>
      if c.side = Side.left ∧ c.arm = ArmPosition.horizontal then 1 else 0
  | Maneuver.rightTurn =>
      if (c.side = Side.left ∧ c.arm = ArmPosition.upward) ∨
         (c.isBicyclist = true ∧ c.side = Side.right ∧ c.arm = ArmPosition.horizontal)
      then 1 else 0
  | Maneuver.stopOrSlow =>
      if c.side = Side.left ∧ c.arm = ArmPosition.downward then 1 else 0

#guard signalIsPermitted { maneuver := Maneuver.leftTurn, side := Side.left, arm := ArmPosition.horizontal } = 1
#guard signalIsPermitted { maneuver := Maneuver.leftTurn, side := Side.left, arm := ArmPosition.upward } = 0
#guard signalIsPermitted { maneuver := Maneuver.leftTurn, side := Side.right, arm := ArmPosition.horizontal } = 0
#guard signalIsPermitted { maneuver := Maneuver.rightTurn, side := Side.left, arm := ArmPosition.upward } = 1
#guard signalIsPermitted { maneuver := Maneuver.rightTurn, side := Side.left, arm := ArmPosition.horizontal } = 0
#guard signalIsPermitted { maneuver := Maneuver.rightTurn, isBicyclist := true, side := Side.right, arm := ArmPosition.horizontal } = 1
#guard signalIsPermitted { maneuver := Maneuver.rightTurn, isBicyclist := false, side := Side.right, arm := ArmPosition.horizontal } = 0
#guard signalIsPermitted { maneuver := Maneuver.rightTurn, isBicyclist := true, side := Side.left, arm := ArmPosition.upward } = 1
#guard signalIsPermitted { maneuver := Maneuver.stopOrSlow, side := Side.left, arm := ArmPosition.downward } = 1
#guard signalIsPermitted { maneuver := Maneuver.stopOrSlow, isBicyclist := true, side := Side.right, arm := ArmPosition.downward } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- left turn horizontal left side (P01 P02): left turn: horizontal from left side
#guard (signalIsPermitted {maneuver := Maneuver.leftTurn, side := Side.left, arm := ArmPosition.horizontal} == 1)

-- left turn upward (P02): upward is right turn
#guard (signalIsPermitted {maneuver := Maneuver.leftTurn, side := Side.left, arm := ArmPosition.upward} == 0)

-- left turn from right side (P01): must be from left side
#guard (signalIsPermitted {maneuver := Maneuver.leftTurn, side := Side.right, arm := ArmPosition.horizontal} == 0)

-- bicyclist left turn from right side (P01 P03): bicyclist exception only for right turns
#guard (signalIsPermitted {maneuver := Maneuver.leftTurn, isBicyclist := true, side := Side.right, arm := ArmPosition.horizontal} == 0)

-- right turn upward left side (P03): right turn: upward from left
#guard (signalIsPermitted {maneuver := Maneuver.rightTurn, side := Side.left, arm := ArmPosition.upward} == 1)

-- right turn horizontal right side by driver (P03): only a bicyclist may use the right-hand horizontal signal
#guard (signalIsPermitted {maneuver := Maneuver.rightTurn, isBicyclist := false, side := Side.right, arm := ArmPosition.horizontal} == 0)

-- right turn horizontal right side by bicyclist (P03): bicyclist may extend right arm horizontally to the right
#guard (signalIsPermitted {maneuver := Maneuver.rightTurn, isBicyclist := true, side := Side.right, arm := ArmPosition.horizontal} == 1)

-- bicyclist right turn upward left side (P03): standard signal still available
#guard (signalIsPermitted {maneuver := Maneuver.rightTurn, isBicyclist := true, side := Side.left, arm := ArmPosition.upward} == 1)

-- bicyclist right turn upward right side (P03): right-side option is horizontal only
#guard (signalIsPermitted {maneuver := Maneuver.rightTurn, isBicyclist := true, side := Side.right, arm := ArmPosition.upward} == 0)

-- bicyclist right turn horizontal left side (P02 P03): horizontal from left is the left turn signal
#guard (signalIsPermitted {maneuver := Maneuver.rightTurn, isBicyclist := true, side := Side.left, arm := ArmPosition.horizontal} == 0)

-- stop downward left side (P04): stop: downward from left
#guard (signalIsPermitted {maneuver := Maneuver.stopOrSlow, side := Side.left, arm := ArmPosition.downward} == 1)

-- stop downward right side (P01 P04): must be from left side
#guard (signalIsPermitted {maneuver := Maneuver.stopOrSlow, side := Side.right, arm := ArmPosition.downward} == 0)

-- stop horizontal (P04): stop requires downward
#guard (signalIsPermitted {maneuver := Maneuver.stopOrSlow, side := Side.left, arm := ArmPosition.horizontal} == 0)

-- bicyclist stop downward left (P04): same rule for bicyclists
#guard (signalIsPermitted {maneuver := Maneuver.stopOrSlow, isBicyclist := true, side := Side.left, arm := ArmPosition.downward} == 1)

end CaliforniaLaw.VEH.S22111
