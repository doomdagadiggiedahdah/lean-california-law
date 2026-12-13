/-!
# Vehicle Code § 21757

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** The driver of a vehicle shall not overtake and pass upon the left, nor shall any driver of a vehicle drive upon the left side of, any interurban electric or street car proceeding in the same direction whether the street car is actually in motion or temporarily at rest, except:

**P02** (a) When so directed by a police or traffic officer.

**P03** (b) When upon a one-way street.

**P04** (c) When upon a street where the tracks are so located as to prevent compliance with this section.
-/

/-!
## Choices made where the text is open

- P01: "interurban electric or street car" could mean interurban electric cars or street cars; I treat both as covered by the one yes/no field.
- P01: whether the prohibition covers a rail car proceeding in the opposite direction is not stated; only the same direction is covered, as in the header.
-/

namespace CaliforniaLaw.VEH.S21757

/-- Facts about a driver near an interurban electric car or street car. -/
structure Case where
  /-- P01: the driver overtakes and passes on the left of, or drives on the left side of, the car. -/
  passesOrDrivesOnLeft : Bool := false
  /-- P01: the other vehicle is an interurban electric car or street car. -/
  otherIsInterurbanOrStreetCar : Bool := true
  /-- P01: the rail car is proceeding in the same direction as the driver. (Whether it is in motion or temporarily at rest does not matter.) -/
  sameDirection : Bool := true
  /-- P02: the driver was directed to do so by a police or traffic officer. -/
  directedByOfficer : Bool := false
  /-- P03: the driver is on a one-way street. -/
  oneWayStreet : Bool := false
  /-- P04: the driver is on a street where the tracks are located so as to prevent compliance with this section. -/
  tracksPreventCompliance : Bool := false
  deriving DecidableEq, Repr

/-- True if the driver's passing or driving on the left of the rail car is prohibited by this section (no exception applies). Does NOT cover penalties or other Vehicle Code rules. -/
-- P01: "The driver of a vehicle shall not overtake and pass upon the left, nor shall any driver of a vehicle drive upon the left side of, any interurban electric or street car proceeding in the same direction whether the street car is actually in motion or temporarily at rest, except:"
-- P02: "(a) When so directed by a police or traffic officer."
-- P03: "(b) When upon a one-way street."
-- P04: "(c) When upon a street where the tracks are so located as to prevent compliance with this section."
-- Each exception stands alone (any one lifts the prohibition).
def isProhibited (c : Case) : Bool :=
  c.passesOrDrivesOnLeft && c.otherIsInterurbanOrStreetCar && c.sameDirection
    && !(c.directedByOfficer || c.oneWayStreet || c.tracksPreventCompliance)

#guard isProhibited {} == false
#guard isProhibited { passesOrDrivesOnLeft := true } == true
#guard isProhibited { passesOrDrivesOnLeft := true, directedByOfficer := true } == false
#guard isProhibited { passesOrDrivesOnLeft := true, oneWayStreet := true } == false
#guard isProhibited { passesOrDrivesOnLeft := true, tracksPreventCompliance := true } == false
#guard isProhibited { passesOrDrivesOnLeft := true, otherIsInterurbanOrStreetCar := false } == false
#guard isProhibited { passesOrDrivesOnLeft := true, sameDirection := false } == false
#guard isProhibited { passesOrDrivesOnLeft := true, directedByOfficer := true, oneWayStreet := true, tracksPreventCompliance := true } == false
#guard isProhibited { sameDirection := true, otherIsInterurbanOrStreetCar := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- passing street car on left same direction (P01): basic prohibition, no exception
#guard (isProhibited {passesOrDrivesOnLeft := true} == true)

-- not passing on left (P01): no passing or driving on the left
#guard (isProhibited {} == false)

-- rail car going opposite direction (P01): prohibition only for car proceeding in the same direction
#guard (isProhibited {passesOrDrivesOnLeft := true, sameDirection := false} == false)

-- not a street car or interurban (P01): only interurban electric or street cars
#guard (isProhibited {passesOrDrivesOnLeft := true, otherIsInterurbanOrStreetCar := false} == false)

-- directed by officer (P01 P02): exception (a)
#guard (isProhibited {passesOrDrivesOnLeft := true, directedByOfficer := true} == false)

-- one-way street (P01 P03): exception (b)
#guard (isProhibited {passesOrDrivesOnLeft := true, oneWayStreet := true} == false)

-- tracks prevent compliance (P01 P04): exception (c)
#guard (isProhibited {passesOrDrivesOnLeft := true, tracksPreventCompliance := true} == false)

-- all exceptions together (P01 P02 P03 P04): any exception suffices
#guard (isProhibited {passesOrDrivesOnLeft := true, directedByOfficer := true, oneWayStreet := true, tracksPreventCompliance := true} == false)

-- officer and one-way (P01 P02 P03): exceptions apply
#guard (isProhibited {passesOrDrivesOnLeft := true, directedByOfficer := true, oneWayStreet := true} == false)

-- exception but not passing (P01 P02): no conduct to prohibit
#guard (isProhibited {directedByOfficer := true} == false)

-- opposite direction and not rail car (P01): outside prohibition
#guard (isProhibited {passesOrDrivesOnLeft := true, sameDirection := false, otherIsInterurbanOrStreetCar := false} == false)

-- passing street car at rest same direction (P01): applies whether car is in motion or temporarily at rest
#guard (isProhibited {passesOrDrivesOnLeft := true, sameDirection := true, otherIsInterurbanOrStreetCar := true} == true)

end CaliforniaLaw.VEH.S21757
