/-!
# Vehicle Code § 21454

Status: **passed**

## The law

Stats. 1981, Ch. 413, Sec. 7. In force from between 1981-01-01 and 1983-01-01 (exact day not in files).

**P01** When lane use control signals are placed over individual lanes, those signals shall indicate and apply to drivers of vehicles as follows:

**P02** (a) Green indication: A driver may travel in any lane over which a green signal is shown.

**P03** (b) Steady yellow indication:

**P04** A driver is thereby warned that a lane control change is being made.

**P05** (c) Steady red indication:

**P06** A driver shall not enter or travel in any lane over which a red signal is shown.

**P07** (d) Flashing yellow indication:

**P08** A driver may use the lane only for the purpose of making a left turn to or from the highway.
-/

/-!
## Choices made where the text is open

- Steady yellow only warns; the section does not say whether entering is allowed, so it is left as notAddressed.
- Flashing yellow "may use the lane only for" a left turn is read as prohibiting any other use of the lane.
-/

/-!
## Points a checker marked as unclear or missing

- Steady yellow (P04) is only a warning, and the code returns notAddressed. That is a fair reading.
- There is no fact for whether the signal is placed over an individual lane (P01). The case assumes it is.
-/

namespace CaliforniaLaw.VEH.S21454

/-- Indication shown by an overhead lane use control signal (P01). -/
inductive Indication where
  /-- Green (P02). -/
  | green
  /-- Steady yellow (P03, P04). -/
  | steadyYellow
  /-- Steady red (P05, P06). -/
  | steadyRed
  /-- Flashing yellow (P07, P08). -/
  | flashingYellow
  deriving DecidableEq, Repr

/-- Answer about what a driver may do. -/
inductive Permission where
  /-- The driver may. -/
  | allowed
  /-- The driver may not. -/
  | prohibited
  /-- The section does not say. -/
  | notAddressed
  deriving DecidableEq, Repr

/-- A driver facing a lane use control signal placed over an individual lane. -/
structure Case where
  /-- Indication shown over the lane (P01). -/
  indication : Indication := Indication.green
  /-- True if the driver uses the lane only to make a left turn to or from the highway (P08). -/
  leftTurnToOrFromHighwayOnly : Bool := false
  deriving DecidableEq, Repr

/-- Whether the driver may enter or travel in the lane: green allowed (P02); steady red prohibited (P06); flashing yellow allowed only for a left turn to or from the highway, otherwise prohibited (P08); steady yellow notAddressed (P04 is only a warning). -/
-- "(a) Green indication: A driver may travel in any lane over which a green signal is shown."
-- "(b) Steady yellow indication: A driver is thereby warned that a lane control change is being made."
-- "(c) Steady red indication: A driver shall not enter or travel in any lane over which a red signal is shown."
-- "(d) Flashing yellow indication: A driver may use the lane only for the purpose of making a left
-- turn to or from the highway."
def laneUse (c : Case) : Permission :=
  match c.indication with
  | Indication.green => Permission.allowed
  | Indication.steadyYellow => Permission.notAddressed
  | Indication.steadyRed => Permission.prohibited
  | Indication.flashingYellow =>
      if c.leftTurnToOrFromHighwayOnly then Permission.allowed else Permission.prohibited

#guard laneUse { indication := .green } = Permission.allowed
#guard laneUse { indication := .steadyYellow } = Permission.notAddressed
#guard laneUse { indication := .steadyRed } = Permission.prohibited
#guard laneUse { indication := .flashingYellow } = Permission.prohibited
#guard laneUse { indication := .flashingYellow, leftTurnToOrFromHighwayOnly := true } = Permission.allowed
#guard laneUse { indication := .steadyRed, leftTurnToOrFromHighwayOnly := true } = Permission.prohibited
#guard laneUse { indication := .green, leftTurnToOrFromHighwayOnly := true } = Permission.allowed
#guard laneUse { indication := .steadyYellow, leftTurnToOrFromHighwayOnly := true } = Permission.notAddressed

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- green (P02): may travel in green lane
#guard (laneUse {indication := Indication.green} == Permission.allowed)

-- green with left turn flag (P02): green allows any travel
#guard (laneUse {indication := Indication.green, leftTurnToOrFromHighwayOnly := true} == Permission.allowed)

-- default is green (P02): default green
#guard (laneUse {} == Permission.allowed)

-- steady red (P06): shall not enter or travel
#guard (laneUse {indication := Indication.steadyRed} == Permission.prohibited)

-- steady red even for left turn (P06): red has no left-turn exception
#guard (laneUse {indication := Indication.steadyRed, leftTurnToOrFromHighwayOnly := true} == Permission.prohibited)

-- flashing yellow left turn (P08): only for left turn
#guard (laneUse {indication := Indication.flashingYellow, leftTurnToOrFromHighwayOnly := true} == Permission.allowed)

-- flashing yellow through travel (P08): only for left turn
#guard (laneUse {indication := Indication.flashingYellow, leftTurnToOrFromHighwayOnly := false} == Permission.prohibited)

-- steady yellow (P04): only a warning
#guard (laneUse {indication := Indication.steadyYellow} == Permission.notAddressed)

-- steady yellow with left turn (P04): only a warning
#guard (laneUse {indication := Indication.steadyYellow, leftTurnToOrFromHighwayOnly := true} == Permission.notAddressed)

-- red via decide (P06): red prohibits
#guard (decide (laneUse {indication := Indication.steadyRed} = Permission.prohibited))

-- flashing yellow not allowed for through (P08): only for left turn
#guard (laneUse {indication := Indication.flashingYellow} != Permission.allowed)

-- steady yellow not prohibited (P04): warning only
#guard (laneUse {indication := Indication.steadyYellow} != Permission.prohibited)

end CaliforniaLaw.VEH.S21454
