/-!
# Vehicle Code § 21456.3

Status: **passed**

## The law

Stats. 2005, Ch. 126, Sec. 4 (AB 56, 2005-06 session). In force from 2005-07-25.

**P01** (a) An operator of a bicycle facing a green bicycle signal shall proceed straight through or turn right or left or make a U-turn unless a sign prohibits a U-turn.

**P02** An operator of a bicycle, including one turning, shall yield the right-of-way to other traffic and to pedestrians lawfully within the intersection or an adjacent crosswalk.

**P03** (b) An operator of a bicycle facing a steady yellow bicycle signal is, by that signal, warned that the related green movement is ending or that a red indication will be shown immediately thereafter.

**P04** (c) Except as provided in subdivision (d), an operator of a bicycle facing a steady red bicycle signal shall stop at a marked limit line, but if none, before entering the crosswalk on the near side of the intersection, or, if none, then before entering the intersection, and shall remain stopped until an indication to proceed is shown.

**P05** (d) Except when a sign is in place prohibiting a turn, an operator of a bicycle, after stopping as required by subdivision (c), facing a steady red bicycle signal, may turn right, or turn left from a one-way street onto a one-way street.

**P06** An operator of a bicycle making a turn shall yield the right-of-way to pedestrians lawfully within an adjacent crosswalk and to traffic lawfully using the intersection.

**P07** (e) A bicycle signal may be used only at those locations that meet geometric standards or traffic volume standards, or both, as adopted by the Department of Transportation.
-/

/-!
## Choices made where the text is open

- Is a U-turn on a steady red allowed? P05 only mentions right turns and left turns from one-way to one-way. I treated a U-turn on red as not permitted.
- Does the P05 "sign prohibiting a turn" exception apply to both the right and left turn? I assumed yes.
- Does the P02 yield duty apply to a bicycle going straight on green, or only to turning ones? I assumed all green movements must yield ("including one turning").
- Under red, I made the yield duty depend only on the movement being a right or left turn, not on whether the turn was lawful.
- On yellow, I returned true for every movement (including a U-turn where a sign prohibits it), as the header says.
- Green signal with a sign prohibiting turns (not U-turns): P01 mentions only U-turn signs.
- Yellow signal with a U-turn or turn prohibition sign.
- mustYield on red for a movement not permitted (straight, U-turn).
-/

/-!
## Points a checker marked as unclear or missing

- whether P02's yield duty extends beyond the green-signal context of (a); the code confines it to green, which is a fair reading.
-/

namespace CaliforniaLaw.VEH.S21456_3

/-- Color of a bicycle signal (VEH 21456.3). -/
inductive Signal where
  /-- Steady green bicycle signal (P01). -/
  | green
  /-- Steady yellow bicycle signal (P03). -/
  | yellow
  /-- Steady red bicycle signal (P04). -/
  | red
  deriving DecidableEq, Repr

/-- Movement the bicycle operator makes (VEH 21456.3). -/
inductive Movement where
  /-- Proceed straight through. -/
  | straight
  /-- Turn right. -/
  | right
  /-- Turn left. -/
  | left
  /-- Make a U-turn. -/
  | uTurn
  deriving DecidableEq, Repr

/-- Facts about a bicycle operator at a bicycle signal (VEH 21456.3). -/
structure Case where
  /-- Signal facing the operator (P01, P03, P04). -/
  signal : Signal := Signal.green
  /-- Movement the operator wishes to make (P01, P05). -/
  movement : Movement := Movement.straight
  /-- A sign prohibits a U-turn at this location (P01). -/
  signProhibitsUTurn : Bool := false
  /-- A sign prohibits a turn at this location (P05). -/
  signProhibitsTurn : Bool := false
  /-- Under a red signal, the operator has stopped at the marked limit line, else before the near-side crosswalk, else before the intersection (P04, P05). -/
  hasStoppedAsRequired : Bool := false
  /-- For a left turn: the operator is on a one-way street turning onto a one-way street (P05). -/
  oneWayToOneWay : Bool := false
  deriving DecidableEq, Repr

/-- A right or left turn (not a U-turn). -/
def isTurn (m : Movement) : Bool := m == Movement.right || m == Movement.left

/- P01 "An operator of a bicycle facing a green bicycle signal shall proceed straight through or turn
right or left or make a U-turn unless a sign prohibits a U-turn."
P03 yellow only warns, so nothing is forbidden (header: answer true).
P04 "facing a steady red bicycle signal shall stop ... and shall remain stopped until an indication to
proceed is shown." P05 "Except when a sign is in place prohibiting a turn, an operator of a bicycle,
after stopping as required by subdivision (c), facing a steady red bicycle signal, may turn right, or
turn left from a one-way street onto a one-way street." Reading: the sign exception covers both turns;
a U-turn or straight movement on red is not permitted. -/
/-- True when the operator may make the movement now under this section. Yellow only warns (P03), so the answer there is true. It does NOT cover other traffic laws. -/
def movementPermitted (c : Case) : Bool :=
  match c.signal with
  | Signal.green =>
    if c.movement == Movement.uTurn then !c.signProhibitsUTurn else true
  | Signal.yellow => true
  | Signal.red =>
    match c.movement with
    | Movement.right => c.hasStoppedAsRequired && !c.signProhibitsTurn
    | Movement.left => c.hasStoppedAsRequired && !c.signProhibitsTurn && c.oneWayToOneWay
    | _ => false

/- P02 "An operator of a bicycle, including one turning, shall yield the right-of-way to other traffic
and to pedestrians lawfully within the intersection or an adjacent crosswalk." (green: every movement)
P06 "An operator of a bicycle making a turn shall yield ..." (red turn). Yellow: no duty here. -/
/-- True when the operator must yield the right-of-way to other traffic and to pedestrians lawfully in the intersection or adjacent crosswalk while making the movement (P02, P06). Yellow imposes no yield duty under this section. -/
def mustYield (c : Case) : Bool :=
  match c.signal with
  | Signal.green => true
  | Signal.yellow => false
  | Signal.red => isTurn c.movement

-- Tests
#guard movementPermitted {} == true
#guard movementPermitted { movement := Movement.uTurn } == true
#guard movementPermitted { movement := Movement.uTurn, signProhibitsUTurn := true } == false
#guard movementPermitted { movement := Movement.left, signProhibitsUTurn := true } == true
#guard movementPermitted { signal := Signal.yellow, movement := Movement.uTurn } == true
#guard movementPermitted { signal := Signal.red, movement := Movement.right, hasStoppedAsRequired := true } == true
#guard movementPermitted { signal := Signal.red, movement := Movement.right } == false
#guard movementPermitted { signal := Signal.red, movement := Movement.right, hasStoppedAsRequired := true, signProhibitsTurn := true } == false
#guard movementPermitted { signal := Signal.red, movement := Movement.left, hasStoppedAsRequired := true, oneWayToOneWay := true } == true
#guard movementPermitted { signal := Signal.red, movement := Movement.left, hasStoppedAsRequired := true } == false
#guard movementPermitted { signal := Signal.red, movement := Movement.straight, hasStoppedAsRequired := true } == false
#guard movementPermitted { signal := Signal.red, movement := Movement.uTurn, hasStoppedAsRequired := true } == false
#guard mustYield {} == true
#guard mustYield { signal := Signal.yellow } == false
#guard mustYield { signal := Signal.red, movement := Movement.right, hasStoppedAsRequired := true } == true
#guard mustYield { signal := Signal.red, movement := Movement.straight } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- green straight (P01): green: proceed straight through
#guard (movementPermitted {signal := Signal.green, movement := Movement.straight} == true)

-- green right (P01): green: turn right
#guard (movementPermitted {signal := Signal.green, movement := Movement.right} == true)

-- green left (P01): green: turn left
#guard (movementPermitted {signal := Signal.green, movement := Movement.left} == true)

-- green U-turn, no sign (P01): U-turn allowed unless sign prohibits
#guard (movementPermitted {signal := Signal.green, movement := Movement.uTurn} == true)

-- green U-turn, sign prohibits (P01): sign prohibits U-turn
#guard (movementPermitted {signal := Signal.green, movement := Movement.uTurn, signProhibitsUTurn := true} == false)

-- yellow left (P03): yellow only warns
#guard (movementPermitted {signal := Signal.yellow, movement := Movement.left} == true)

-- red straight after stopping (P04): remain stopped until indication to proceed
#guard (movementPermitted {signal := Signal.red, movement := Movement.straight, hasStoppedAsRequired := true} == false)

-- red right after stopping (P05): may turn right after stopping
#guard (movementPermitted {signal := Signal.red, movement := Movement.right, hasStoppedAsRequired := true} == true)

-- red right without stopping (P04 P05): must stop first
#guard (movementPermitted {signal := Signal.red, movement := Movement.right, hasStoppedAsRequired := false} == false)

-- red right, sign prohibits turn (P05): except when a sign prohibits a turn
#guard (movementPermitted {signal := Signal.red, movement := Movement.right, hasStoppedAsRequired := true, signProhibitsTurn := true} == false)

-- red left one-way to one-way, stopped (P05): left from one-way onto one-way allowed
#guard (movementPermitted {signal := Signal.red, movement := Movement.left, hasStoppedAsRequired := true, oneWayToOneWay := true} == true)

-- red left not one-way to one-way (P04 P05): left on red only one-way to one-way
#guard (movementPermitted {signal := Signal.red, movement := Movement.left, hasStoppedAsRequired := true, oneWayToOneWay := false} == false)

-- red left one-way, not stopped (P05): must stop first
#guard (movementPermitted {signal := Signal.red, movement := Movement.left, hasStoppedAsRequired := false, oneWayToOneWay := true} == false)

-- red left one-way, sign prohibits turn (P05): turn prohibited by sign
#guard (movementPermitted {signal := Signal.red, movement := Movement.left, hasStoppedAsRequired := true, oneWayToOneWay := true, signProhibitsTurn := true} == false)

-- red U-turn after stopping (P04 P05): red permits only right or one-way left turns
#guard (movementPermitted {signal := Signal.red, movement := Movement.uTurn, hasStoppedAsRequired := true} == false)

-- yield: green straight (P02): operator on green shall yield
#guard (mustYield {signal := Signal.green, movement := Movement.straight} == true)

-- yield: green left (P02): including one turning
#guard (mustYield {signal := Signal.green, movement := Movement.left} == true)

-- yield: yellow (P03): no yield duty for yellow under this section
#guard (mustYield {signal := Signal.yellow, movement := Movement.straight} == false)

-- yield: red right turn (P06): operator making a turn on red shall yield
#guard (mustYield {signal := Signal.red, movement := Movement.right, hasStoppedAsRequired := true} == true)

-- yield: red one-way left turn (P06): turning operator yields
#guard (mustYield {signal := Signal.red, movement := Movement.left, hasStoppedAsRequired := true, oneWayToOneWay := true} == true)

end CaliforniaLaw.VEH.S21456_3
