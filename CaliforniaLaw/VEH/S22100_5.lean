/-!
# Vehicle Code § 22100.5

Status: **passed**

## The law

Stats. 1984, Ch. 700, Sec. 2. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** No driver shall make a U-turn at an intersection controlled by official traffic signals except as provided in Section 21451, and then only from the far lefthand lane that is lawfully available to traffic moving in the direction of travel from which the turn is commenced.

**P02** No driver shall make a U-turn at an intersection controlled by official traffic control devices except from the far lefthand lane that is lawfully available to traffic moving in the direction of travel from which the turn is commenced.
-/

/-!
## Choices made where the text is open

- P01: does "and then only from the far lefthand lane" also limit a turn that Section 21451 provides for, or is a 21451 turn exempt from the lane limit? I assumed the lane limit applies (21451 turn needs the far left lane).
- The list of facts has one field for 21451, so a signal-controlled turn that 21451 provides for is treated as allowed only from the far left lane; Section 21451 itself is not in the files, so I could not check it.
- The in-force date is not exact (1984 to 1986); the rules ignore dates.
-/

/-!
## Points a checker marked as unclear or missing

- whether signals count as 'official traffic control devices' under P02. The code keeps them as separate flags. Either reading gives the same result, because P01 already requires the far left lane whenever signals are present.
- whether the far-left-lane limit in P01 binds a turn that 21451 provides for. 'and then only' reads plainly as yes, and the code takes that reading.
- Section 21451 is reduced to one Bool (section21451Provides). Whether 21451 actually provides for a given U-turn (for example, by signal phase or arrow) can't be checked from the files.
- 'lawfully available' lane and 'controlled by' (for example, partial control or signals not working) are taken as given Bool inputs. The facts can't express how they are decided.
-/

namespace CaliforniaLaw.VEH.S22100_5

/-- One driver's U-turn at one intersection. Source: VEH 22100.5 (P01, P02). -/
structure Case where
  /-- The U-turn is made at an intersection controlled by official traffic signals (P01). -/
  signalControlled : Bool := false
  /-- The U-turn is made at an intersection controlled by official traffic control devices (P02).
      Set true also when the intersection is signal-controlled and has such devices; the two
      conditions are recorded separately. -/
  deviceControlled : Bool := false
  /-- The turn is commenced from the far lefthand lane that is lawfully available to traffic
      moving in the direction of travel from which the turn is commenced (P01, P02). -/
  fromFarLeftLawfulLane : Bool := false
  /-- Section 21451 (a different section, not in the files) provides for this U-turn at the
      signal-controlled intersection. Left as one yes/no field (P01 exception). -/
  section21451Provides : Bool := false
  deriving DecidableEq, Repr

/-- Whether the driver's U-turn is allowed under this section: `true` means this section
    does not forbid it, `false` means this section forbids it. It does NOT cover other
    prohibitions (e.g. signs, business districts, other sections) or penalties. A turn at
    an intersection that has neither signals nor other official traffic control devices is
    not addressed by this section and gives `true`. -/

/- P01: "No driver shall make a U-turn at an intersection controlled by official traffic
    signals except as provided in Section 21451, and then only from the far lefthand lane that
    is lawfully available to traffic moving in the direction of travel from which the turn is
    commenced."
    Plainest reading: at a signal intersection the turn is allowed only if Section 21451
    provides for it AND it is made from the far left lawful lane ("and then only").
    (Unclear: the lane limit might not bind a 21451 turn; see the open points above.) -/
def signalOk (c : Case) : Bool :=
  !c.signalControlled || (c.section21451Provides && c.fromFarLeftLawfulLane)

/- P02: "No driver shall make a U-turn at an intersection controlled by official traffic
    control devices except from the far lefthand lane that is lawfully available to traffic
    moving in the direction of travel from which the turn is commenced." -/
def deviceOk (c : Case) : Bool :=
  !c.deviceControlled || c.fromFarLeftLawfulLane

def uTurnAllowed (c : Case) : Bool :=
  signalOk c && deviceOk c

-- No signals and no devices: not addressed, allowed.
#guard uTurnAllowed {} = true
-- Device only, far left lane: allowed.
#guard uTurnAllowed { deviceControlled := true, fromFarLeftLawfulLane := true } = true
-- Device only, not far left lane: forbidden.
#guard uTurnAllowed { deviceControlled := true } = false
-- Signal and device, 21451 provides, far left lane: allowed.
#guard uTurnAllowed { signalControlled := true, deviceControlled := true, section21451Provides := true, fromFarLeftLawfulLane := true } = true
-- Signal and device, 21451 provides, not far left: forbidden.
#guard uTurnAllowed { signalControlled := true, deviceControlled := true, section21451Provides := true } = false
-- Signal and device, far left lane but 21451 does not provide: forbidden.
#guard uTurnAllowed { signalControlled := true, deviceControlled := true, fromFarLeftLawfulLane := true } = false
-- Signal only, 21451 provides, far left lane: allowed.
#guard uTurnAllowed { signalControlled := true, section21451Provides := true, fromFarLeftLawfulLane := true } = true
-- Signal only, 21451 provides, not far left lane: forbidden.
#guard uTurnAllowed { signalControlled := true, section21451Provides := true } = false
-- Signal only, nothing else: forbidden.
#guard uTurnAllowed { signalControlled := true } = false
-- No control, far left lane irrelevant: allowed.
#guard uTurnAllowed { fromFarLeftLawfulLane := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no signals or devices, plain turn (P01 P02): neither P01 nor P02 applies; header says true
#guard (uTurnAllowed {} == true)

-- no signals or devices, from far left (P01 P02): neither piece applies
#guard (uTurnAllowed {fromFarLeftLawfulLane := true} == true)

-- no signals or devices, 21451 flag set (P01 P02): neither piece applies
#guard (uTurnAllowed {section21451Provides := true} == true)

-- no signals or devices, all other flags set (P01 P02): neither piece applies
#guard (uTurnAllowed {fromFarLeftLawfulLane := true, section21451Provides := true} == true)

-- devices only, from far left (P02): P02 exception: from the far lefthand lawful lane
#guard (uTurnAllowed {deviceControlled := true, fromFarLeftLawfulLane := true} == true)

-- devices only, not from far left (P02): P02 forbids U-turn except from far left lane
#guard (uTurnAllowed {deviceControlled := true} == false)

-- devices only, not far left, 21451 flag irrelevant (P02): P02 has no 21451 exception; only the lane exception
#guard (uTurnAllowed {deviceControlled := true, section21451Provides := true} == false)

-- devices only, far left and 21451 flag (P02): P02 lane exception met
#guard (uTurnAllowed {deviceControlled := true, fromFarLeftLawfulLane := true, section21451Provides := true} == true)

-- signals only, nothing else (P01): P01 forbids; no 21451 provision, not far left
#guard (uTurnAllowed {signalControlled := true} == false)

-- signals only, far left but no 21451 (P01): P01 exception needs Section 21451 to provide; lane alone is not enough
#guard (uTurnAllowed {signalControlled := true, fromFarLeftLawfulLane := true} == false)

-- signals only, 21451 but not far left (P01): P01: 'and then only from the far lefthand lane'
#guard (uTurnAllowed {signalControlled := true, section21451Provides := true} == false)

-- signals only, 21451 and far left (P01): both parts of P01 exception met
#guard (uTurnAllowed {signalControlled := true, fromFarLeftLawfulLane := true, section21451Provides := true} == true)

-- signals and devices, nothing else (P01 P02): both P01 and P02 forbid
#guard (uTurnAllowed {signalControlled := true, deviceControlled := true} == false)

-- signals and devices, far left, no 21451 (P01 P02): P02 satisfied but P01 still forbids without 21451
#guard (uTurnAllowed {signalControlled := true, deviceControlled := true, fromFarLeftLawfulLane := true} == false)

-- signals and devices, 21451, not far left (P01 P02): both P01 and P02 require far left lane
#guard (uTurnAllowed {signalControlled := true, deviceControlled := true, section21451Provides := true} == false)

-- signals and devices, 21451 and far left (P01 P02): P01 and P02 exceptions both met
#guard (uTurnAllowed {signalControlled := true, deviceControlled := true, fromFarLeftLawfulLane := true, section21451Provides := true} == true)

end CaliforniaLaw.VEH.S22100_5
