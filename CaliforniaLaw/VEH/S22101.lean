/-!
# Vehicle Code § 22101

Status: **passed**

## The law

Stats. 2019, Ch. 221, Sec. 1 (AB 1266, 2019-20 session). In force from 2020-01-01.

**P01** (a) The Department of Transportation or local authorities, in respect to highways under their respective jurisdictions, may cause official traffic control devices to be placed or erected within or adjacent to intersections to regulate or prohibit turning movements at such intersections.

**P02** (b) When turning movements are required at an intersection, notice of that requirement shall be given by erection of a sign, unless an additional clearly marked traffic lane is provided for the approach to the turning movement, in which event notice as applicable to that additional traffic lane shall be given by
an official traffic control device.

**P03** (c) When right- or left-hand turns are prohibited at an intersection, notice of that prohibition shall be given by erection of a sign.

**P04** (d) When an official traffic control device is placed as required in subdivisions (b) or (c), it is unlawful for
a driver of a vehicle to disobey the directions of the official traffic control device.

**P05** (e) (1) A person operating a bicycle may travel straight through
a right- or left-hand turn only lane when an official traffic control device indicates that the movement is permitted.

**P06** (2) The Department of Transportation shall develop standards for lane striping, pavement markings, and appropriate regulatory signs to implement this subdivision.
-/

/-!
## Choices made where the text is open

- P02: when an additional clearly marked lane is provided, I require the official traffic control device for notice; a sign alone does not count. Is a sign also enough there?
- P04 says "placed as required in (b) or (c)". I read this as: notice was given in the form P02 or P03 requires. A driver is not guilty if the wrong kind of device was used.
- P05: the bicycle exception only removes unlawfulness when all three flags (bicycle, straight in turn-only lane, device permits) are set. I do not check that the lane really is a turn-only lane beyond the wentStraightInTurnOnlyLane flag.
- P04: the header's rule = none means no regulation, so nothing is unlawful.
- Header gap: no field for when the device was placed relative to the driver's act or whether the device was legible; driverDisobeyed is taken to mean a driver who was bound by a valid device.
- Turn required with an additional marked lane but no device for that lane, while a sign is erected: whether the sign is sufficient notice.
-/

/-!
## Points a checker marked as unclear or missing

- Where an additional marked lane exists, the code does not accept an erected sign as the required notice (it needs deviceForAdditionalLane). The section's text does not say whether a sign counts as an 'official traffic control device'. P02 contrasts the two, so the code's choice is a fair reading.
- For the additional-lane case, P02 says the device notice applies 'to that additional traffic lane'. No field says whether the driver was in that lane or in another lane, where a sign would be the required notice.
-/

namespace CaliforniaLaw.VEH.S22101

/-- What turn rule applies at the intersection. -/
inductive TurnRule where
  /-- No turn regulation. -/
  | none
  /-- Turning movements are required (P02). -/
  | turnRequired
  /-- Right or left turns are prohibited (P03). -/
  | turnProhibited
  deriving DecidableEq, Repr

/-- A driver at an intersection with turn control (VEH 22101). -/
structure Case where
  /-- P01-P03: the kind of turn regulation intended at the intersection. -/
  rule : TurnRule := .none
  /-- P02, P03: a sign has been erected giving notice. -/
  signErected : Bool := false
  /-- P02: an additional clearly marked traffic lane is provided for the approach to the turning movement. -/
  additionalMarkedLaneProvided : Bool := false
  /-- P02: an official traffic control device gives notice for that additional lane. -/
  deviceForAdditionalLane : Bool := false
  /-- P04: the driver disobeyed the directions of the device. -/
  driverDisobeyed : Bool := false
  /-- P05: the vehicle is a bicycle. -/
  isBicycle : Bool := false
  /-- P05: the bicycle traveled straight through a right- or left-turn-only lane. -/
  wentStraightInTurnOnlyLane : Bool := false
  /-- P05: an official traffic control device indicates that movement is permitted. -/
  deviceIndicatesStraightPermitted : Bool := false
  deriving DecidableEq, Repr

/-- True if the driver's act is unlawful under P04 (notice given as required by P02/P03, device disobeyed, and not the bicycle exception of P05). Does not cover penalties. -/
-- P02: "When turning movements are required at an intersection, notice of that requirement shall be given by erection of a sign, unless an additional clearly marked traffic lane is provided for the approach to the turning movement, in which event notice as applicable to that additional traffic lane shall be given by an official traffic control device."
-- P03: "When right- or left-hand turns are prohibited at an intersection, notice of that prohibition shall be given by erection of a sign."
-- P04: "When an official traffic control device is placed as required in subdivisions (b) or (c), it is unlawful for a driver of a vehicle to disobey the directions of the official traffic control device."
-- P05: "A person operating a bicycle may travel straight through a right- or left-hand turn only lane when an official traffic control device indicates that the movement is permitted."
-- Plain reading: with an additional marked lane, a device (not a sign) is the required notice.
def isUnlawful (c : Case) : Bool :=
  let noticeGiven : Bool := match c.rule with
    | TurnRule.none => false
    | TurnRule.turnRequired =>
        if c.additionalMarkedLaneProvided then c.deviceForAdditionalLane else c.signErected
    | TurnRule.turnProhibited => c.signErected
  let bikeException := c.isBicycle && c.wentStraightInTurnOnlyLane && c.deviceIndicatesStraightPermitted
  noticeGiven && c.driverDisobeyed && !bikeException

#guard isUnlawful { rule := TurnRule.turnProhibited, signErected := true, driverDisobeyed := true } = true
#guard isUnlawful { rule := TurnRule.turnProhibited, driverDisobeyed := true } = false
#guard isUnlawful { rule := TurnRule.turnProhibited, signErected := true } = false
#guard isUnlawful { rule := TurnRule.turnRequired, signErected := true, driverDisobeyed := true } = true
#guard isUnlawful { rule := TurnRule.turnRequired, driverDisobeyed := true } = false
#guard isUnlawful { rule := TurnRule.turnRequired, signErected := true, additionalMarkedLaneProvided := true, driverDisobeyed := true } = false
#guard isUnlawful { rule := TurnRule.turnRequired, additionalMarkedLaneProvided := true, deviceForAdditionalLane := true, driverDisobeyed := true } = true
#guard isUnlawful { signErected := true, driverDisobeyed := true } = false
#guard isUnlawful { rule := TurnRule.turnRequired, signErected := true, driverDisobeyed := true, isBicycle := true, wentStraightInTurnOnlyLane := true, deviceIndicatesStraightPermitted := true } = false
#guard isUnlawful { rule := TurnRule.turnRequired, signErected := true, driverDisobeyed := true, isBicycle := true, wentStraightInTurnOnlyLane := true } = true
#guard isUnlawful { rule := TurnRule.turnRequired, signErected := true, driverDisobeyed := true, wentStraightInTurnOnlyLane := true, deviceIndicatesStraightPermitted := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- turn required, sign, disobeyed (P02 P04): notice by sign, disobeyed
#guard (isUnlawful {rule := .turnRequired, signErected := true, driverDisobeyed := true} == true)

-- turn required, sign, obeyed (P04): not disobeyed
#guard (isUnlawful {rule := .turnRequired, signErected := true, driverDisobeyed := false} == false)

-- turn required, no sign, no lane (P02 P04): no required notice
#guard (isUnlawful {rule := .turnRequired, signErected := false, driverDisobeyed := true} == false)

-- turn required, extra lane with device (P02 P04): device notice for additional lane
#guard (isUnlawful {rule := .turnRequired, signErected := false, additionalMarkedLaneProvided := true, deviceForAdditionalLane := true, driverDisobeyed := true} == true)

-- turn required, extra lane, no device, no sign (P02): no required notice
#guard (isUnlawful {rule := .turnRequired, signErected := false, additionalMarkedLaneProvided := true, deviceForAdditionalLane := false, driverDisobeyed := true} == false)

-- turn prohibited, sign, disobeyed (P03 P04): sign notice, disobeyed
#guard (isUnlawful {rule := .turnProhibited, signErected := true, driverDisobeyed := true} == true)

-- turn prohibited, no sign (P03): sign required
#guard (isUnlawful {rule := .turnProhibited, signErected := false, driverDisobeyed := true} == false)

-- turn prohibited, lane device but no sign (P03): prohibition notice must be by sign
#guard (isUnlawful {rule := .turnProhibited, signErected := false, additionalMarkedLaneProvided := true, deviceForAdditionalLane := true, driverDisobeyed := true} == false)

-- turn prohibited, sign, obeyed (P04): obeyed
#guard (isUnlawful {rule := .turnProhibited, signErected := true, driverDisobeyed := false} == false)

-- no rule (P04): not placed as required by (b) or (c)
#guard (isUnlawful {rule := .none, signErected := true, driverDisobeyed := true} == false)

-- bicycle straight, permitted by device (P05): bicycle exception
#guard (isUnlawful {rule := .turnRequired, signErected := true, driverDisobeyed := true, isBicycle := true, wentStraightInTurnOnlyLane := true, deviceIndicatesStraightPermitted := true} == false)

-- bicycle straight, no permitting device (P05): exception needs device
#guard (isUnlawful {rule := .turnRequired, signErected := true, driverDisobeyed := true, isBicycle := true, wentStraightInTurnOnlyLane := true, deviceIndicatesStraightPermitted := false} == true)

-- car straight, device permits bikes (P05): exception only for bicycles
#guard (isUnlawful {rule := .turnRequired, signErected := true, driverDisobeyed := true, isBicycle := false, wentStraightInTurnOnlyLane := true, deviceIndicatesStraightPermitted := true} == true)

-- bicycle disobeyed other way (P05): did not go straight through turn lane
#guard (isUnlawful {rule := .turnProhibited, signErected := true, driverDisobeyed := true, isBicycle := true, wentStraightInTurnOnlyLane := false, deviceIndicatesStraightPermitted := true} == true)

end CaliforniaLaw.VEH.S22101
