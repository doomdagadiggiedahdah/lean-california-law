/-!
# Vehicle Code § 21456.1

Status: **passed**

## The law

Stats. 1993, Ch. 272, Sec. 39 (AB 301, 1993-94 session). In force from 1993-08-02.

**P01** Whenever an official traffic control signal exhibiting an approved “Walking Person” symbol, an approved “Upraised Hand” symbol, or the words “WALK” or “WAIT” or “DON'T WALK” is shown concurrently with official traffic control signals exhibiting the words “GO” or “CAUTION” or “STOP” or exhibiting different colored lights successively, one at a time or with arrows, a pedestrian facing those traffic control signals shall obey the “Walking Person,” “Upraised Hand,” “WALK” or “WAIT” or “DON'T WALK” control signal as provided in Section 21456.
-/

/-!
## Choices made where the text is open

- The text says the pedestrian obeys the signal "as provided in Section 21456"; that section is not given, so what the pedestrian must actually do is not modelled.
- "Facing those traffic control signals" is read as a single yes/no fact (facingSignals); a person should confirm that it is enough.
-/

namespace CaliforniaLaw.VEH.S21456_1

/-- Pedestrian control signal shown (P01). -/
inductive PedSignal where
  /-- "Walking Person" symbol. -/
  | walkingPerson
  /-- "Upraised Hand" symbol. -/
  | uprisedHand
  /-- Word "WALK". -/
  | walk
  /-- Word "WAIT". -/
  | wait
  /-- Words "DON'T WALK". -/
  | dontWalk
  /-- None of these. -/
  | none
  deriving DecidableEq, Repr

/-- A pedestrian at a crossing. -/
structure Case where
  /-- Approved pedestrian signal shown (P01). -/
  pedSignal : PedSignal := PedSignal.none
  /-- True if the pedestrian signal is shown concurrently with official traffic signals reading GO/CAUTION/STOP or showing colored lights successively, singly or with arrows (P01). -/
  shownWithVehicleSignals : Bool := false
  /-- True if the pedestrian is facing those traffic control signals (P01). -/
  facingSignals : Bool := false
  deriving DecidableEq, Repr

/-- True if the pedestrian must obey the pedestrian signal as provided in Section 21456. Does NOT say what Section 21456 requires. -/
-- "Whenever an official traffic control signal exhibiting an approved "Walking Person" symbol, an
-- approved "Upraised Hand" symbol, or the words "WALK" or "WAIT" or "DON'T WALK" is shown
-- concurrently with official traffic control signals exhibiting the words "GO" or "CAUTION" or
-- "STOP" or exhibiting different colored lights successively, one at a time or with arrows, a
-- pedestrian facing those traffic control signals shall obey the ... control signal as provided in
-- Section 21456."
def mustObeyPedSignal (c : Case) : Bool :=
  (c.pedSignal != PedSignal.none) && c.shownWithVehicleSignals && c.facingSignals

#guard mustObeyPedSignal { pedSignal := PedSignal.walk, shownWithVehicleSignals := true, facingSignals := true } == true
#guard mustObeyPedSignal { pedSignal := PedSignal.walkingPerson, shownWithVehicleSignals := true, facingSignals := true } == true
#guard mustObeyPedSignal { pedSignal := PedSignal.uprisedHand, shownWithVehicleSignals := true, facingSignals := true } == true
#guard mustObeyPedSignal { pedSignal := PedSignal.wait, shownWithVehicleSignals := true, facingSignals := true } == true
#guard mustObeyPedSignal { pedSignal := PedSignal.dontWalk, shownWithVehicleSignals := true, facingSignals := true } == true
#guard mustObeyPedSignal { pedSignal := PedSignal.none, shownWithVehicleSignals := true, facingSignals := true } == false
#guard mustObeyPedSignal { pedSignal := PedSignal.walk, shownWithVehicleSignals := false, facingSignals := true } == false
#guard mustObeyPedSignal { pedSignal := PedSignal.walk, shownWithVehicleSignals := true, facingSignals := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- walking person, concurrent, facing (P01): all elements
#guard (mustObeyPedSignal {pedSignal := PedSignal.walkingPerson, shownWithVehicleSignals := true, facingSignals := true} == true)

-- upraised hand (P01): listed symbol
#guard (mustObeyPedSignal {pedSignal := PedSignal.uprisedHand, shownWithVehicleSignals := true, facingSignals := true} == true)

-- WALK (P01): listed words
#guard (mustObeyPedSignal {pedSignal := PedSignal.walk, shownWithVehicleSignals := true, facingSignals := true} == true)

-- WAIT (P01): listed words
#guard (mustObeyPedSignal {pedSignal := PedSignal.wait, shownWithVehicleSignals := true, facingSignals := true} == true)

-- DON'T WALK (P01): listed words
#guard (mustObeyPedSignal {pedSignal := PedSignal.dontWalk, shownWithVehicleSignals := true, facingSignals := true} == true)

-- no pedestrian signal (P01): no listed signal
#guard (mustObeyPedSignal {pedSignal := PedSignal.none, shownWithVehicleSignals := true, facingSignals := true} == false)

-- not concurrent (P01): must be shown concurrently
#guard (mustObeyPedSignal {pedSignal := PedSignal.walk, shownWithVehicleSignals := false, facingSignals := true} == false)

-- not facing (P01): pedestrian facing those signals
#guard (mustObeyPedSignal {pedSignal := PedSignal.walk, shownWithVehicleSignals := true, facingSignals := false} == false)

-- upraised hand not facing (P01): not facing
#guard (mustObeyPedSignal {pedSignal := PedSignal.uprisedHand, shownWithVehicleSignals := true, facingSignals := false} == false)

-- dont walk not concurrent (P01): not concurrent
#guard (mustObeyPedSignal {pedSignal := PedSignal.dontWalk, facingSignals := true} == false)

-- defaults (P01): nothing shown
#guard (mustObeyPedSignal {} == false)

-- walking person neither (P01): not concurrent nor facing
#guard (mustObeyPedSignal {pedSignal := PedSignal.walkingPerson} == false)

end CaliforniaLaw.VEH.S21456_1
