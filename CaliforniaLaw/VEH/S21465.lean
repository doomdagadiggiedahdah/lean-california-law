/-!
# Vehicle Code § 21465

Status: **passed**

## The law

Stats. 1967, Ch. 486. In force from between 1967-01-01 and 1969-01-01 (exact day not in files).

**P01** No person shall place, maintain, or display upon, or in view of, any highway any unofficial sign, signal, device, or marking, or any sign, signal, device, or marking which purports to be or is an imitation of, or resembles, an official traffic control device or which attempts to direct the movement of traffic or which hides from view any official traffic control device.
-/

/-!
## Choices made where the text is open

- Do the clauses "imitates an official device", "attempts to direct traffic" and "hides an official device" apply to official devices too? Read literally they do (so an official stop sign that directs traffic would violate). I used the literal reading; a person should decide whether official devices are exempt.
- Does "place, maintain, or display" need all three, or any one? I used any one (the header has a single flag).
- An official sign that also directs traffic, hides another official device, or resembles an official device: read literally "any sign ... which attempts to direct the movement of traffic" covers official signs too, but that would bar every official traffic sign.
-/

/-!
## Points a checker marked as unclear or missing

- The code reads the imitation / directs-traffic / hides-official alternatives literally, so they apply to any sign, official ones included. An official sign that 'attempts to direct the movement of traffic' therefore violates. That matches the literal words, though a narrower reading for official devices is arguable.
-/

namespace CaliforniaLaw.VEH.S21465

/-- Facts about a sign, signal, device or marking. -/
structure Case where
  /-- Person placed, maintained, or displayed it (P01). -/
  placedMaintainedOrDisplayed : Bool := true
  /-- It is upon, or in view of, a highway (P01). -/
  onOrInViewOfHighway : Bool := true
  /-- It is an official sign/signal/device/marking (P01: "unofficial" is prohibited). -/
  isOfficial : Bool := false
  /-- It purports to be, imitates, or resembles an official traffic control device (P01). -/
  imitatesOfficial : Bool := false
  /-- It attempts to direct the movement of traffic (P01). -/
  directsTraffic : Bool := false
  /-- It hides from view an official traffic control device (P01). -/
  hidesOfficial : Bool := false
  deriving DecidableEq, Repr

/-- True if the conduct violates this section. Does NOT cover penalties or other laws. -/
-- "No person shall place, maintain, or display upon, or in view of, any highway any unofficial sign, signal, device, or marking, or any sign, signal, device, or marking which purports to be or is an imitation of, or resembles, an official traffic control device or which attempts to direct the movement of traffic or which hides from view any official traffic control device."
-- Plainest (literal) reading: the four descriptions are alternatives, each applying to "any sign" even if official.
def violates (c : Case) : Bool :=
  c.placedMaintainedOrDisplayed && c.onOrInViewOfHighway &&
    (!c.isOfficial || c.imitatesOfficial || c.directsTraffic || c.hidesOfficial)

#guard violates {} == true
#guard violates { isOfficial := true } == false
#guard violates { isOfficial := true, imitatesOfficial := true } == true
#guard violates { isOfficial := true, directsTraffic := true } == true
#guard violates { isOfficial := true, hidesOfficial := true } == true
#guard violates { placedMaintainedOrDisplayed := false } == false
#guard violates { onOrInViewOfHighway := false } == false
#guard violates { onOrInViewOfHighway := false, directsTraffic := true } == false
#guard violates { imitatesOfficial := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- unofficial sign on highway (P01): unofficial sign displayed on highway
#guard (violates {} == true)

-- not placed by person (P01): no placing, maintaining or displaying
#guard (violates {placedMaintainedOrDisplayed := false} == false)

-- not on or in view of highway (P01): must be upon or in view of highway
#guard (violates {onOrInViewOfHighway := false} == false)

-- official sign with nothing else (P01): only unofficial signs barred as such
#guard (violates {isOfficial := true} == false)

-- neither placed nor near highway (P01): neither element
#guard (violates {placedMaintainedOrDisplayed := false, onOrInViewOfHighway := false} == false)

-- unofficial imitation (P01): imitation of official device
#guard (violates {imitatesOfficial := true} == true)

-- unofficial directs traffic (P01): attempts to direct traffic
#guard (violates {directsTraffic := true} == true)

-- unofficial hides official device (P01): hides official device
#guard (violates {hidesOfficial := true} == true)

-- imitation not placed by person (P01): no placing, maintaining or displaying
#guard (violates {placedMaintainedOrDisplayed := false, imitatesOfficial := true} == false)

-- hiding sign away from highway (P01): not upon or in view of highway
#guard (violates {onOrInViewOfHighway := false, hidesOfficial := true} == false)

-- traffic-directing sign away from highway (P01): not upon or in view of highway
#guard (violates {onOrInViewOfHighway := false, directsTraffic := true} == false)

-- official not placed (P01): official and not placed
#guard (violates {isOfficial := true, placedMaintainedOrDisplayed := false} == false)

-- official away from highway (P01): official and not on highway
#guard (violates {isOfficial := true, onOrInViewOfHighway := false} == false)

end CaliforniaLaw.VEH.S21465
