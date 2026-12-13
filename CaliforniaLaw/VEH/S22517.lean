/-!
# Vehicle Code § 22517

Status: **passed**

## The law

Stats. 1963, Ch. 162. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** No person shall open the door of a vehicle on the side available to moving traffic unless it is reasonably safe to do so and can be done without interfering with the movement of such traffic, nor shall any person leave a door open on the side of a vehicle available to moving traffic for a period of time longer than necessary to load or unload passengers.
-/

/-!
## Choices made where the text is open

- "Longer than necessary to load or unload passengers": if nobody is loading or unloading, the needed time is 0 in the header, so any time open counts as a violation. Is that intended?
- Opening a door is judged only on safety and interference. Does opening for longer than needed also apply to the act of opening, or only to leaving open? The rule applies the time limit only to leaving open.
- "Unless it is reasonably safe to do so and can be done without interfering": the rule treats the opening as a violation if it is not safe OR it interferes. Is that the right reading of "and"?
- Whether minutesLeftOpen exceeding the needed time counts when leftDoorOpen is false (the field says the person did not leave it open, but the minutes say otherwise).
- Whether leaving a door open with zero passengers to load or unload (needed time 0) for any time at all is a violation.
-/

/-!
## Points a checker marked as unclear or missing

- Time is counted in whole minutes, so overstaying the necessary time by less than a minute cannot be expressed. Otherwise 'longer than necessary' as strict > matches the words.
- When no passengers are loaded or unloaded, the necessary time defaults to 0, so any time left open violates. That is a fair reading.
-/

namespace CaliforniaLaw.VEH.S22517

/-- One occasion of a person opening or leaving open a vehicle door. (P01) -/
structure Case where
  /-- The door is on the side of the vehicle available to moving traffic. (P01) -/
  doorOnTrafficSide : Bool := false
  /-- The person opened the door on this occasion. (P01) -/
  openedDoor : Bool := false
  /-- It was reasonably safe to open the door. (P01) -/
  reasonablySafeToOpen : Bool := true
  /-- Opening the door interfered with the movement of moving traffic. (P01) -/
  interferedWithTraffic : Bool := false
  /-- The person left the door open (as opposed to only opening it). (P01) -/
  leftDoorOpen : Bool := false
  /-- Minutes the door stayed open on the traffic side. (P01) -/
  minutesLeftOpen : Nat := 0
  /-- Minutes reasonably necessary to load or unload passengers. (P01) -/
  minutesNeededToLoadUnload : Nat := 0
  deriving DecidableEq, Repr

/-- True if the person violated the section by opening the door unsafely or interfering with traffic, or by leaving it open on the traffic side longer than necessary to load or unload passengers. Does NOT cover penalties or civil liability. -/
/- "No person shall open the door of a vehicle on the side available to moving traffic unless it is
   reasonably safe to do so and can be done without interfering with the movement of such traffic, nor
   shall any person leave a door open on the side of a vehicle available to moving traffic for a
   period of time longer than necessary to load or unload passengers."
   "unless (safe AND no interference)" is violated when it is not safe OR it interferes.
   Leaving open: violated only when the time is strictly longer than the time needed. -/
def violatesSection (c : Case) : Bool :=
  c.doorOnTrafficSide &&
    ((c.openedDoor && (!c.reasonablySafeToOpen || c.interferedWithTraffic)) ||
     (c.leftDoorOpen && decide (c.minutesLeftOpen > c.minutesNeededToLoadUnload)))

#guard violatesSection {} = false
#guard violatesSection { doorOnTrafficSide := true, openedDoor := true } = false
#guard violatesSection { doorOnTrafficSide := true, openedDoor := true, reasonablySafeToOpen := false } = true
#guard violatesSection { doorOnTrafficSide := true, openedDoor := true, interferedWithTraffic := true } = true
#guard violatesSection { openedDoor := true, reasonablySafeToOpen := false } = false
#guard violatesSection { doorOnTrafficSide := true, leftDoorOpen := true, minutesLeftOpen := 3, minutesNeededToLoadUnload := 3 } = false
#guard violatesSection { doorOnTrafficSide := true, leftDoorOpen := true, minutesLeftOpen := 4, minutesNeededToLoadUnload := 3 } = true
#guard violatesSection { doorOnTrafficSide := true, leftDoorOpen := true, minutesLeftOpen := 2, minutesNeededToLoadUnload := 3 } = false
#guard violatesSection { doorOnTrafficSide := true, leftDoorOpen := true, minutesLeftOpen := 1 } = true
#guard violatesSection { doorOnTrafficSide := false, leftDoorOpen := true, minutesLeftOpen := 10 } = false
#guard violatesSection { doorOnTrafficSide := true, minutesLeftOpen := 10 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing happened (P01): no door opened or left open
#guard (violatesSection {} == false)

-- safe opening on traffic side (P01): reasonably safe and no interference
#guard (violatesSection {doorOnTrafficSide := true, openedDoor := true} == false)

-- unsafe opening on traffic side (P01): opened when not reasonably safe
#guard (violatesSection {doorOnTrafficSide := true, openedDoor := true, reasonablySafeToOpen := false} == true)

-- safe but interfering opening (P01): must be both safe and without interfering
#guard (violatesSection {doorOnTrafficSide := true, openedDoor := true, interferedWithTraffic := true} == true)

-- unsafe and interfering (P01): both conditions failed
#guard (violatesSection {doorOnTrafficSide := true, openedDoor := true, reasonablySafeToOpen := false, interferedWithTraffic := true} == true)

-- unsafe opening away from traffic (P01): rule only covers the side available to moving traffic
#guard (violatesSection {doorOnTrafficSide := false, openedDoor := true, reasonablySafeToOpen := false, interferedWithTraffic := true} == false)

-- unsafe but door not opened (P01): no opening and no leaving open
#guard (violatesSection {doorOnTrafficSide := true, openedDoor := false, reasonablySafeToOpen := false} == false)

-- left open exactly as long as needed (P01): not longer than necessary
#guard (violatesSection {doorOnTrafficSide := true, leftDoorOpen := true, minutesLeftOpen := 5, minutesNeededToLoadUnload := 5} == false)

-- left open one minute too long (P01): longer than necessary to load or unload
#guard (violatesSection {doorOnTrafficSide := true, leftDoorOpen := true, minutesLeftOpen := 6, minutesNeededToLoadUnload := 5} == true)

-- left open one minute less than needed (P01): within necessary time
#guard (violatesSection {doorOnTrafficSide := true, leftDoorOpen := true, minutesLeftOpen := 4, minutesNeededToLoadUnload := 5} == false)

-- left open long away from traffic (P01): not the traffic side
#guard (violatesSection {doorOnTrafficSide := false, leftDoorOpen := true, minutesLeftOpen := 30, minutesNeededToLoadUnload := 5} == false)

-- safe opening then left open too long (P01): second prohibition violated even though opening was safe
#guard (violatesSection {doorOnTrafficSide := true, openedDoor := true, leftDoorOpen := true, minutesLeftOpen := 10, minutesNeededToLoadUnload := 2} == true)

-- unsafe opening, left open briefly (P01): first prohibition violated
#guard (violatesSection {doorOnTrafficSide := true, openedDoor := true, reasonablySafeToOpen := false, leftDoorOpen := true, minutesLeftOpen := 1, minutesNeededToLoadUnload := 2} == true)

-- safe opening, left open within time (P01): neither prohibition violated
#guard (violatesSection {doorOnTrafficSide := true, openedDoor := true, leftDoorOpen := true, minutesLeftOpen := 2, minutesNeededToLoadUnload := 2} == false)

end CaliforniaLaw.VEH.S22517
