/-!
# Vehicle Code § 21700

Status: **passed**

## The law

Stats. 1965, Ch. 1500. In force from between 1965-01-01 and 1967-01-01 (exact day not in files).

**P01** No person shall drive a vehicle when it is so loaded, or when there are in the front seat such number of persons as to obstruct the view of the driver to the front or sides of the vehicle or as to interfere with the driver’s control over the driving mechanism of the vehicle.
-/

/-!
## Choices made where the text is open

- "so loaded ... as to obstruct the view ... or interfere with control" could read as the load only obstructing view, with control interference applying only to front-seat persons. I used the plainest reading: both effects apply to both causes (as the header facts allow).
-/

/-!
## Points a checker marked as unclear or missing

- P01's 'so loaded, or when there are in the front seat such number of persons as to obstruct...' could be read with the 'as to' effect clause attaching only to the persons branch, which would make 'so loaded' stand alone. The code applies the view/control effect test to both causes, which is the natural and fair reading.
-/

namespace CaliforniaLaw.VEH.S21700

/-- Facts about one person driving a vehicle (VEH 21700). -/
structure Case where
  /-- P01: the person is driving the vehicle. -/
  isDriving : Bool := false
  /-- P01: the vehicle's load obstructs the driver's view to the front or sides. -/
  loadObstructsView : Bool := false
  /-- P01: the vehicle's load interferes with the driver's control over the driving mechanism. -/
  loadInterferesWithControl : Bool := false
  /-- P01: the persons in the front seat obstruct the driver's view to the front or sides. -/
  frontSeatPersonsObstructView : Bool := false
  /-- P01: the persons in the front seat interfere with the driver's control over the driving mechanism. -/
  frontSeatPersonsInterfereWithControl : Bool := false
  deriving DecidableEq, Repr

/-- P01: true if the driver is violating the section. Does NOT cover penalties. -/
-- "No person shall drive a vehicle when it is so loaded, or when there are in the front
-- seat such number of persons as to obstruct the view of the driver to the front or sides
-- of the vehicle or as to interfere with the driver's control over the driving mechanism"
-- Plain reading: either cause (load or front-seat persons) with either effect (view or control).
def violates (c : Case) : Bool :=
  c.isDriving &&
    (c.loadObstructsView || c.loadInterferesWithControl ||
     c.frontSeatPersonsObstructView || c.frontSeatPersonsInterfereWithControl)

#guard violates {} = false
#guard violates { isDriving := true } = false
#guard violates { isDriving := true, loadObstructsView := true } = true
#guard violates { isDriving := true, loadInterferesWithControl := true } = true
#guard violates { isDriving := true, frontSeatPersonsObstructView := true } = true
#guard violates { isDriving := true, frontSeatPersonsInterfereWithControl := true } = true
#guard violates { isDriving := false, loadObstructsView := true } = false
#guard violates { isDriving := false, frontSeatPersonsInterfereWithControl := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default not driving (P01): not driving
#guard (violates {} == false)

-- driving nothing wrong (P01): no obstruction or interference
#guard (violates {isDriving := true} == false)

-- load obstructs view (P01): so loaded as to obstruct view
#guard (violates {isDriving := true, loadObstructsView := true} == true)

-- load interferes with control (P01): so loaded as to interfere
#guard (violates {isDriving := true, loadInterferesWithControl := true} == true)

-- front seat persons obstruct (P01): persons in front seat obstruct view
#guard (violates {isDriving := true, frontSeatPersonsObstructView := true} == true)

-- front seat persons interfere (P01): persons interfere with control
#guard (violates {isDriving := true, frontSeatPersonsInterfereWithControl := true} == true)

-- not driving, load obstructs (P01): must drive
#guard (violates {loadObstructsView := true} == false)

-- not driving, everything (P01): must drive
#guard (violates {loadObstructsView := true, loadInterferesWithControl := true, frontSeatPersonsObstructView := true, frontSeatPersonsInterfereWithControl := true} == false)

-- driving, everything (P01): all conditions
#guard (violates {isDriving := true, loadObstructsView := true, loadInterferesWithControl := true, frontSeatPersonsObstructView := true, frontSeatPersonsInterfereWithControl := true} == true)

-- not driving, front seat obstruct (P01): must drive
#guard (violates {frontSeatPersonsObstructView := true} == false)

-- load obstructs and persons interfere (P01): either suffices
#guard (violates {isDriving := true, loadObstructsView := true, frontSeatPersonsInterfereWithControl := true} == true)

-- not driving, persons interfere (P01): must drive
#guard (violates {isDriving := false, frontSeatPersonsInterfereWithControl := true} == false)

end CaliforniaLaw.VEH.S21700
