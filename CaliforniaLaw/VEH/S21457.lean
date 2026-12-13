/-!
# Vehicle Code § 21457

Status: **passed**

## The law

Stats. 1981, Ch. 413, Sec. 10. In force from between 1981-01-01 and 1983-01-01 (exact day not in files).

**P01** Whenever an illuminated flashing red or yellow light is used in a traffic signal or with a traffic sign, it shall require obedience by drivers as follows:

**P02** (a) Flashing red (stop signal):

**P03** When a red lens is illuminated with rapid intermittent flashes, a driver shall stop at a clearly marked limit line, but if none, before entering the crosswalk on the near side of the intersection, or if none, then at the point nearest the intersecting roadway where the driver has a view of approaching traffic on the intersecting roadway before entering it, and the driver may proceed subject to the rules applicable after making a stop at a stop sign.

**P04** (b) Flashing yellow (caution signal):

**P05** When a yellow lens is illuminated with rapid intermittent flashes, a driver may proceed through the intersection or past the signal only with caution.
-/

/-!
## Choices made where the text is open

- P03 "and the driver may proceed subject to the rules applicable after making a stop at a stop sign": those rules are outside this section and not modelled.
- The order limit line, then crosswalk, then view point is read from "but if none ... or if none, then".
- "Only with caution" (P05) carries no measurable test; it is returned as a duty only.
-/

/-!
## Points a checker marked as unclear or missing

- 'clearly marked' is folded into hasLimitLine. A limit line that exists but is faded cannot be told apart from one that is clearly marked.
- the P01 condition 'used in a traffic signal or with a traffic sign' is not a field. It is assumed to hold.
-/

namespace CaliforniaLaw.VEH.S21457

/-- Color of a flashing light (VEH 21457). -/
inductive LightColor where
  /-- Red lens (P03). -/
  | red
  /-- Yellow lens (P05). -/
  | yellow
  /-- Any other color. -/
  | other
  deriving DecidableEq, Repr

/-- What a driver must do (VEH 21457). -/
inductive Duty where
  /-- This section imposes no duty (not a flashing red or yellow light). -/
  | noDuty
  /-- Stop at the clearly marked limit line, then proceed under stop-sign rules (P03). -/
  | stopAtLimitLine
  /-- Stop before entering the near-side crosswalk, then proceed under stop-sign rules (P03). -/
  | stopBeforeCrosswalk
  /-- Stop at the point nearest the intersecting roadway with a view of approaching traffic, then proceed under stop-sign rules (P03). -/
  | stopAtViewPoint
  /-- Proceed only with caution (P05). -/
  | proceedWithCaution
  deriving DecidableEq, Repr

/-- Facts about an illuminated light in a traffic signal or with a traffic sign (VEH 21457). -/
structure Case where
  /-- Illuminated lens color (P01). -/
  color : LightColor := LightColor.other
  /-- The lens is illuminated with rapid intermittent flashes (P03, P05). -/
  flashing : Bool := false
  /-- There is a clearly marked limit line (P03). -/
  hasLimitLine : Bool := false
  /-- There is a crosswalk on the near side of the intersection (P03). -/
  hasNearCrosswalk : Bool := false
  deriving DecidableEq, Repr

/-- The driver's duty under this section. It does NOT include the stop-sign rules that apply after stopping. -/
-- P03: "a driver shall stop at a clearly marked limit line, but if none, before entering the
-- crosswalk on the near side of the intersection, or if none, then at the point nearest the
-- intersecting roadway where the driver has a view of approaching traffic".
-- P05: "a driver may proceed through the intersection or past the signal only with caution."
-- Reading: the three stopping places are in order of priority (limit line, then crosswalk, then view point).
def driverDuty (c : Case) : Duty :=
  if !c.flashing then Duty.noDuty
  else match c.color with
    | LightColor.red =>
      if c.hasLimitLine then Duty.stopAtLimitLine
      else if c.hasNearCrosswalk then Duty.stopBeforeCrosswalk
      else Duty.stopAtViewPoint
    | LightColor.yellow => Duty.proceedWithCaution
    | LightColor.other => Duty.noDuty

#guard driverDuty { color := LightColor.red, flashing := true, hasLimitLine := true, hasNearCrosswalk := true } = Duty.stopAtLimitLine
#guard driverDuty { color := LightColor.red, flashing := true, hasLimitLine := true } = Duty.stopAtLimitLine
#guard driverDuty { color := LightColor.red, flashing := true, hasNearCrosswalk := true } = Duty.stopBeforeCrosswalk
#guard driverDuty { color := LightColor.red, flashing := true } = Duty.stopAtViewPoint
#guard driverDuty { color := LightColor.yellow, flashing := true } = Duty.proceedWithCaution
#guard driverDuty { color := LightColor.yellow, flashing := true, hasLimitLine := true } = Duty.proceedWithCaution
#guard driverDuty { color := LightColor.red, flashing := false, hasLimitLine := true } = Duty.noDuty
#guard driverDuty { color := LightColor.yellow, flashing := false } = Duty.noDuty
#guard driverDuty { color := LightColor.other, flashing := true } = Duty.noDuty

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- flashing red, limit line only (P01 P02 P03): stop at clearly marked limit line
#guard (driverDuty {color := LightColor.red, flashing := true, hasLimitLine := true} == Duty.stopAtLimitLine)

-- flashing red, limit line and crosswalk (P03): limit line comes first; crosswalk only if none
#guard (driverDuty {color := LightColor.red, flashing := true, hasLimitLine := true, hasNearCrosswalk := true} == Duty.stopAtLimitLine)

-- flashing red, crosswalk, no limit line (P03): if no limit line, before entering near crosswalk
#guard (driverDuty {color := LightColor.red, flashing := true, hasLimitLine := false, hasNearCrosswalk := true} == Duty.stopBeforeCrosswalk)

-- flashing red, neither line nor crosswalk (P03): if neither, at point nearest intersecting roadway with view
#guard (driverDuty {color := LightColor.red, flashing := true} == Duty.stopAtViewPoint)

-- flashing yellow, nothing marked (P04 P05): flashing yellow: proceed only with caution
#guard (driverDuty {color := LightColor.yellow, flashing := true} == Duty.proceedWithCaution)

-- flashing yellow with limit line (P05): limit line does not make yellow a stop
#guard (driverDuty {color := LightColor.yellow, flashing := true, hasLimitLine := true} == Duty.proceedWithCaution)

-- flashing yellow with limit line and crosswalk (P05): yellow is caution only
#guard (driverDuty {color := LightColor.yellow, flashing := true, hasLimitLine := true, hasNearCrosswalk := true} == Duty.proceedWithCaution)

-- flashing yellow with crosswalk (P05): yellow is caution only
#guard (driverDuty {color := LightColor.yellow, flashing := true, hasNearCrosswalk := true} == Duty.proceedWithCaution)

-- steady red, limit line (P01 P03): section covers only flashing lights
#guard (driverDuty {color := LightColor.red, flashing := false, hasLimitLine := true} == Duty.noDuty)

-- steady red, nothing (P01 P03): not flashing
#guard (driverDuty {color := LightColor.red} == Duty.noDuty)

-- steady yellow (P01 P05): not flashing
#guard (driverDuty {color := LightColor.yellow, flashing := false} == Duty.noDuty)

-- steady yellow with crosswalk (P01 P05): not flashing
#guard (driverDuty {color := LightColor.yellow, hasNearCrosswalk := true} == Duty.noDuty)

-- flashing other color (P01): only red or yellow covered
#guard (driverDuty {color := LightColor.other, flashing := true} == Duty.noDuty)

-- flashing other color with limit line (P01): only red or yellow covered
#guard (driverDuty {color := LightColor.other, flashing := true, hasLimitLine := true, hasNearCrosswalk := true} == Duty.noDuty)

-- all defaults (P01): other color, not flashing
#guard (driverDuty {} == Duty.noDuty)

-- flashing red, crosswalk, not a caution (P03): red requires a stop
#guard (driverDuty {color := LightColor.red, flashing := true, hasNearCrosswalk := true} != Duty.proceedWithCaution)

end CaliforniaLaw.VEH.S21457
