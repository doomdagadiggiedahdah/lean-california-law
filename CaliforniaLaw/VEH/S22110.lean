/-!
# Vehicle Code § 22110

Status: **passed**

## The law

Stats. 1999, Ch. 1008, Sec. 12 (SB 533, 1999-00 session). In force from 2000-01-01.

**P01** (a) The signals required by this chapter shall be given by signal lamp, unless a vehicle is not required to be and is not equipped with turn signals.

**P02** Drivers of vehicles not required to be and not equipped with turn signals shall give a hand and arm signal when required by this chapter.

**P03** (b) In the event the signal lamps become inoperable while driving, hand and arm signals shall be used in the manner required in this chapter.
-/

/-!
## Choices made where the text is open

- A vehicle required to have turn signals but not equipped with them: I read P01 so that lamps are still required (the exception needs both "not required" and "not equipped"). Whether such a driver may use hand signals is for a person to decide.
- A vehicle not required to have turn signals but equipped with them: I require the lamp signal.
- "Become inoperable while driving": I treat lamps already broken before driving the same way (hand and arm); the text only speaks of failure while driving.
- "In the manner required in this chapter" refers to hand-and-arm signal forms in other sections, which are not modelled.
- A vehicle required to have turn signals but not equipped with them, with lampsInoperable also set: whether P03 ("signal lamps become inoperable") applies to lamps that were never fitted is not settled.
-/

/-!
## Points a checker marked as unclear or missing

- lampsInoperable is taken to mean the lamps became inoperable while driving (P03), and it overrides the lamp requirement for any vehicle; consistent with the text.
-/

namespace CaliforniaLaw.VEH.S22110

/-- Method of giving a required signal (VEH 22110). -/
inductive SignalMethod where
  | notRequired
  | signalLamp
  | handAndArm
  deriving DecidableEq, Repr

/-- Facts about a driver required to signal (VEH 22110). -/
structure Case where
  /-- A signal is required of the driver by this chapter (P01, P02). -/
  signalRequired : Bool := true
  /-- The vehicle is required to be equipped with turn signals (P01). -/
  requiredToHaveTurnSignals : Bool := true
  /-- The vehicle is in fact equipped with turn signals (P01). -/
  equippedWithTurnSignals : Bool := true
  /-- The signal lamps became inoperable while driving (P03). -/
  lampsInoperable : Bool := false
  deriving DecidableEq, Repr

/-- How the signal must be given: none if not required; signal lamp if the vehicle is or must be equipped and the lamps work; hand and arm if the vehicle is neither required nor equipped, or the lamps are inoperable (P01-P03). -/
-- P01: "The signals required by this chapter shall be given by signal lamp, unless a vehicle is not
-- required to be and is not equipped with turn signals."
-- P02: "Drivers of vehicles not required to be and not equipped with turn signals shall give a hand
-- and arm signal when required by this chapter."
-- P03: "In the event the signal lamps become inoperable while driving, hand and arm signals shall
-- be used in the manner required in this chapter."
-- The "unless" excepts only when BOTH "not required" and "not equipped" hold.
def signalMethod (c : Case) : SignalMethod :=
  if !c.signalRequired then SignalMethod.notRequired
  else if c.lampsInoperable then SignalMethod.handAndArm
  else if !c.requiredToHaveTurnSignals && !c.equippedWithTurnSignals then SignalMethod.handAndArm
  else SignalMethod.signalLamp

#guard signalMethod {} = SignalMethod.signalLamp
#guard signalMethod { signalRequired := false } = SignalMethod.notRequired
#guard signalMethod { signalRequired := false, lampsInoperable := true } = SignalMethod.notRequired
#guard signalMethod { requiredToHaveTurnSignals := false, equippedWithTurnSignals := false } = SignalMethod.handAndArm
#guard signalMethod { requiredToHaveTurnSignals := false, equippedWithTurnSignals := true } = SignalMethod.signalLamp
#guard signalMethod { requiredToHaveTurnSignals := true, equippedWithTurnSignals := false } = SignalMethod.signalLamp
#guard signalMethod { lampsInoperable := true } = SignalMethod.handAndArm
#guard signalMethod { requiredToHaveTurnSignals := false, equippedWithTurnSignals := true, lampsInoperable := true } = SignalMethod.handAndArm
#guard signalMethod { requiredToHaveTurnSignals := false, equippedWithTurnSignals := false, lampsInoperable := true } = SignalMethod.handAndArm

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- normal equipped vehicle (P01): signal lamp
#guard (signalMethod {} == SignalMethod.signalLamp)

-- signal not required (P01): no signal required
#guard (signalMethod {signalRequired := false} == SignalMethod.notRequired)

-- not required and not equipped (P01 P02): P02 hand and arm
#guard (signalMethod {requiredToHaveTurnSignals := false, equippedWithTurnSignals := false} == SignalMethod.handAndArm)

-- not required but equipped (P01): exception needs both not required and not equipped
#guard (signalMethod {requiredToHaveTurnSignals := false, equippedWithTurnSignals := true} == SignalMethod.signalLamp)

-- required but not equipped (P01): exception needs both; lamp required
#guard (signalMethod {requiredToHaveTurnSignals := true, equippedWithTurnSignals := false} == SignalMethod.signalLamp)

-- lamps inoperable (P03): P03
#guard (signalMethod {lampsInoperable := true} == SignalMethod.handAndArm)

-- not required but equipped, lamps inoperable (P01 P03): P03
#guard (signalMethod {requiredToHaveTurnSignals := false, equippedWithTurnSignals := true, lampsInoperable := true} == SignalMethod.handAndArm)

-- not required, not equipped, flagged inoperable (P02 P03): hand and arm either way
#guard (signalMethod {requiredToHaveTurnSignals := false, equippedWithTurnSignals := false, lampsInoperable := true} == SignalMethod.handAndArm)

-- no signal required, not equipped (P02): only when required by chapter
#guard (signalMethod {signalRequired := false, requiredToHaveTurnSignals := false, equippedWithTurnSignals := false} == SignalMethod.notRequired)

-- no signal required, lamps inoperable (P03): no signal needed
#guard (signalMethod {signalRequired := false, lampsInoperable := true} == SignalMethod.notRequired)

-- explicit working lamps (P01): signal lamp
#guard (signalMethod {signalRequired := true, requiredToHaveTurnSignals := true, equippedWithTurnSignals := true, lampsInoperable := false} == SignalMethod.signalLamp)

-- not required but equipped, no signal needed (P01): no signal needed
#guard (signalMethod {signalRequired := false, requiredToHaveTurnSignals := false, equippedWithTurnSignals := true} == SignalMethod.notRequired)

end CaliforniaLaw.VEH.S22110
