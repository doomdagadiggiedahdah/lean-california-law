/-!
# Vehicle Code § 21281

Status: **passed**

## The law

Stats. 2002, Ch. 979, Sec. 6 (SB 1918, 2001-02 session). In force from 2003-03-01.

**P01** Every electric personal assistive mobility device, or EPAMD, shall be equipped with the following safety mechanisms:

**P02** (a) Front, rear, and side reflectors.

**P03** (b) A system that enables the operator to bring the device to a controlled stop.

**P04** (c) If the EPAMD is operated between one-half hour after sunset and one-half hour before sunrise, a lamp emitting a white light that, while the EPAMD is in motion, illuminates the area in front of the operator and is visible from a distance of 300 feet in front of the EPAMD.

**P05** (d) A sound emitting device that can be activated from time to time by the operator, as appropriate, to alert nearby persons.
-/

/-!
## Choices made where the text is open

- "Front, rear, and side reflectors" is read as requiring all three kinds; the header has one combined flag.
- The night window is given as a fact (operatedAtNight); how it is computed from sunset and sunrise is not modelled.
- Whether "operated" at night means any time during the window or only while in motion is unclear; the header fact is taken as given.
-/

/-!
## Points a checker marked as unclear or missing

- P04 'between one-half hour after sunset and one-half hour before sunrise'. Whether the endpoints count is left to the input operatedAtNight. The code takes no position on it.
- P02 needs front, rear AND side reflectors, but they are one Bool (hasReflectors). Whoever enters the facts has to set it true only when all three are there. The logic is right if they do.
- P04's lamp needs three things: white light, lighting the area in front while moving, and visible from 300 feet. They are folded into one Bool (hasQualifyingLamp), so a lamp that misses one of them can't be shown separately.
-/

namespace CaliforniaLaw.VEH.S21281

/-- Facts about one electric personal assistive mobility device (EPAMD) (P01-P05). -/
structure Case where
  /-- Has front, rear and side reflectors (P02). -/
  hasReflectors : Bool := false
  /-- Has a system letting the operator bring it to a controlled stop (P03). -/
  hasControlledStop : Bool := false
  /-- Is operated between one-half hour after sunset and one-half hour before sunrise (P04). -/
  operatedAtNight : Bool := false
  /-- Has a white-light lamp that illuminates the area in front of the operator and is visible from 300 feet in front while in motion (P04). -/
  hasQualifyingLamp : Bool := false
  /-- Has a sound emitting device the operator can activate to alert nearby persons (P05). -/
  hasSoundDevice : Bool := false
  deriving DecidableEq, Repr

-- "Every ... EPAMD, shall be equipped with the following safety mechanisms: (a) Front, rear, and side
-- reflectors. (b) A system that enables the operator to bring the device to a controlled stop.
-- (c) If the EPAMD is operated between one-half hour after sunset and one-half hour before sunrise, a
-- lamp ... (d) A sound emitting device ..."
-- All of (a), (b), (d) are always required; (c) only when operated at night.
/-- True if the EPAMD has all safety mechanisms required for how it is operated (P01-P05).
Does NOT cover other equipment or penalties. -/
def fullyEquipped (c : Case) : Bool :=
  c.hasReflectors && c.hasControlledStop && c.hasSoundDevice &&
    (!c.operatedAtNight || c.hasQualifyingLamp)

#guard fullyEquipped { hasReflectors := true, hasControlledStop := true, hasSoundDevice := true } = true
#guard fullyEquipped { hasReflectors := true, hasControlledStop := true, hasSoundDevice := true, operatedAtNight := true } = false
#guard fullyEquipped { hasReflectors := true, hasControlledStop := true, hasSoundDevice := true, operatedAtNight := true, hasQualifyingLamp := true } = true
#guard fullyEquipped { hasControlledStop := true, hasSoundDevice := true } = false
#guard fullyEquipped { hasReflectors := true, hasSoundDevice := true } = false
#guard fullyEquipped { hasReflectors := true, hasControlledStop := true } = false
#guard fullyEquipped { hasReflectors := true, hasControlledStop := true, hasSoundDevice := true, hasQualifyingLamp := true } = true
#guard fullyEquipped {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all equipment, day (P01 P02 P03 P05): lamp only needed at night
#guard (fullyEquipped { hasReflectors := true, hasControlledStop := true, hasSoundDevice := true } == true)

-- all equipment, night with lamp (P01 P02 P03 P04 P05): all items
#guard (fullyEquipped { hasReflectors := true, hasControlledStop := true, hasSoundDevice := true, operatedAtNight := true, hasQualifyingLamp := true } == true)

-- night without lamp (P04): lamp required at night
#guard (fullyEquipped { hasReflectors := true, hasControlledStop := true, hasSoundDevice := true, operatedAtNight := true, hasQualifyingLamp := false } == false)

-- no reflectors (P02): (a)
#guard (fullyEquipped { hasReflectors := false, hasControlledStop := true, hasSoundDevice := true } == false)

-- no controlled stop (P03): (b)
#guard (fullyEquipped { hasReflectors := true, hasControlledStop := false, hasSoundDevice := true } == false)

-- no sound device (P05): (d)
#guard (fullyEquipped { hasReflectors := true, hasControlledStop := true, hasSoundDevice := false } == false)

-- day with lamp (P04): extra lamp fine
#guard (fullyEquipped { hasReflectors := true, hasControlledStop := true, hasSoundDevice := true, hasQualifyingLamp := true } == true)

-- night with lamp but no reflectors (P02 P04): (a)
#guard (fullyEquipped { hasReflectors := false, hasControlledStop := true, hasSoundDevice := true, operatedAtNight := true, hasQualifyingLamp := true } == false)

-- night with lamp but no sound device (P04 P05): (d)
#guard (fullyEquipped { hasReflectors := true, hasControlledStop := true, hasSoundDevice := false, operatedAtNight := true, hasQualifyingLamp := true } == false)

-- lamp only (P01): missing items
#guard (fullyEquipped { hasQualifyingLamp := true } == false)

-- nothing (P01): missing items
#guard (fullyEquipped ({} : Case) == false)

-- night, lamp, no stop (P03 P04): (b)
#guard (fullyEquipped { hasReflectors := true, hasControlledStop := false, hasSoundDevice := true, operatedAtNight := true, hasQualifyingLamp := true } == false)

end CaliforniaLaw.VEH.S21281
