/-!
# Vehicle Code § 22518

Status: **passed**

## The law

Stats. 2012, Ch. 676, Sec. 3 (AB 2583, 2011-12 session). In force from 2013-01-01.

**P01** (a) Fringe and transportation corridor parking facilities constructed, maintained, or operated by the Department of Transportation pursuant to Section 146.5 of the Streets and Highways Code shall be used only by persons using a bicycle or public transit, or engaged in ridesharing, including, but not limited to, carpools or vanpools.

**P02** A person shall not park a vehicle 30 feet or more in length, engage in
loitering or camping, or engage in vending or any other commercial activity on any fringe or transportation corridor parking facility.

**P03** (b) This section does not apply to alternatively fueled infrastructure programs in park-and-ride lots owned and operated by the Department of Transportation.
-/

/-!
## Choices made where the text is open

- P01: "shall be used only by" is read as making any use other than bicycle, public transit or ridesharing a violation, even by someone who does not park. Is a mere visitor or pedestrian covered?
- P02: "30 feet or more in length" is applied to the parked vehicle only; loitering, camping and vending are prohibited without a vehicle being parked.
- P03: the exemption is read as covering all conduct that is part of the program, including conduct that would otherwise breach P01 or P02. The header gives a single flag for the lot being Caltrans owned and operated.
- Whether conduct under an alternatively fueled infrastructure program is exempt from the P02 prohibitions (e.g. parking a 30-foot vehicle, vending) as well as the P01 use rule.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says 'any fringe or transportation corridor parking facility'. The code applies it to non-Caltrans facilities too. In context it may be limited to the Caltrans facilities in P01, but the literal words support the code.
- vehicle length is whole inches rounded to the nearest inch. A vehicle of 359.6 inches (under 30 ft) is entered as 360 and counted as violating. A precise length cannot be expressed.
-/

namespace CaliforniaLaw.VEH.S22518

/-- How a person uses the facility. (P01) -/
inductive Use where
  /-- Uses a bicycle. -/
  | bicycle
  /-- Uses public transit. -/
  | publicTransit
  /-- Engaged in ridesharing, including carpools or vanpools. -/
  | ridesharing
  /-- None of the permitted uses. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a person's conduct at a parking facility. -/
structure Case where
  /-- The facility is a fringe or transportation corridor parking facility constructed, maintained, or operated by Caltrans under Streets and Highways Code 146.5 (P01). The use-only rule in P01 applies only to these. -/
  isCaltransFacility : Bool := true
  /-- The facility is a fringe or transportation corridor parking facility of any owner or operator (P02). The P02 prohibitions apply to any such facility, including Caltrans ones. True for every Caltrans facility. -/
  isFringeOrCorridorFacility : Bool := true
  /-- The conduct in question is part of an alternatively fueled infrastructure program in a park-and-ride lot owned and operated by Caltrans (for example EV charging). Conduct unrelated to the program is false (P03). -/
  conductIsPartOfAltFuelProgram : Bool := false
  /-- How the person uses the facility (P01). -/
  use : Use := Use.other
  /-- The person parked a vehicle at the facility (P02). -/
  parkedVehicle : Bool := false
  /-- Length of the parked vehicle in whole inches, rounded to the nearest inch; 30 feet is 360 inches (P02). -/
  vehicleLengthInches : Nat := 0
  /-- The person loitered or camped (P02). -/
  loiteredOrCamped : Bool := false
  /-- The person engaged in vending or other commercial activity (P02). -/
  commercialActivity : Bool := false
  deriving DecidableEq, Repr

/-- True if the person's conduct violates the section: on a Caltrans facility, use other than bicycle, public transit or ridesharing (P01); or on any fringe or transportation corridor parking facility, parking a vehicle 30 feet (360 inches) or more long, loitering, camping, or vending or other commercial activity (P02); except conduct that is part of an alternatively fueled infrastructure program at a Caltrans-owned-and-operated park-and-ride lot (P03). Does NOT cover penalties. -/
/- "shall be used only by persons using a bicycle or public transit, or engaged in ridesharing"
   "A person shall not park a vehicle 30 feet or more in length, engage in loitering or camping, or engage in vending or any other commercial activity on any fringe or transportation corridor parking facility."
   "This section does not apply to alternatively fueled infrastructure programs in park-and-ride lots owned and operated by the Department of Transportation."
   Reading: a person on a Caltrans facility with use = other violates P01 even if not parking. -/
def violates (c : Case) : Bool :=
  if c.conductIsPartOfAltFuelProgram then false
  else
    let p01 : Bool := c.isCaltransFacility && decide (c.use = Use.other)
    let p02 : Bool :=
      c.isFringeOrCorridorFacility &&
        ((c.parkedVehicle && decide (c.vehicleLengthInches >= 360)) || c.loiteredOrCamped || c.commercialActivity)
    p01 || p02

#guard violates {} = true
#guard violates { use := Use.bicycle } = false
#guard violates { use := Use.publicTransit } = false
#guard violates { use := Use.ridesharing } = false
#guard violates { use := Use.bicycle, parkedVehicle := true, vehicleLengthInches := 360 } = true
#guard violates { use := Use.bicycle, parkedVehicle := true, vehicleLengthInches := 359 } = false
#guard violates { use := Use.bicycle, parkedVehicle := false, vehicleLengthInches := 400 } = false
#guard violates { use := Use.bicycle, loiteredOrCamped := true } = true
#guard violates { use := Use.bicycle, commercialActivity := true } = true
#guard violates { isCaltransFacility := false, use := Use.other } = false
#guard violates { isCaltransFacility := false, use := Use.other, loiteredOrCamped := true } = true
#guard violates { isCaltransFacility := false, isFringeOrCorridorFacility := false, loiteredOrCamped := true } = false
#guard violates { conductIsPartOfAltFuelProgram := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- bicycle user (P01): permitted use
#guard (violates {use := Use.bicycle} == false)

-- public transit user (P01): permitted use
#guard (violates {use := Use.publicTransit} == false)

-- ridesharing user (P01): permitted use
#guard (violates {use := Use.ridesharing} == false)

-- other use on Caltrans facility (P01): used only by bicycle, transit or ridesharing
#guard (violates {} == true)

-- other use, non-Caltrans facility (P01): P01 use rule only for Caltrans facilities
#guard (violates {isCaltransFacility := false} == false)

-- bicycle user parks 360-inch vehicle (P02): 30 feet or more
#guard (violates {use := Use.bicycle, parkedVehicle := true, vehicleLengthInches := 360} == true)

-- bicycle user parks 359-inch vehicle (P02): under 30 feet
#guard (violates {use := Use.bicycle, parkedVehicle := true, vehicleLengthInches := 359} == false)

-- rideshare parks 361-inch vehicle (P02): over 30 feet
#guard (violates {use := Use.ridesharing, parkedVehicle := true, vehicleLengthInches := 361} == true)

-- non-Caltrans fringe, 360-inch vehicle (P02): P02 applies to any fringe facility
#guard (violates {isCaltransFacility := false, parkedVehicle := true, vehicleLengthInches := 360} == true)

-- non-Caltrans fringe, 359-inch vehicle (P02): under 30 feet, no use rule
#guard (violates {isCaltransFacility := false, parkedVehicle := true, vehicleLengthInches := 359} == false)

-- bicycle user loiters (P02): no loitering or camping
#guard (violates {use := Use.bicycle, loiteredOrCamped := true} == true)

-- ridesharing vendor (P02): no vending or commercial activity
#guard (violates {use := Use.ridesharing, commercialActivity := true} == true)

-- non-fringe lot loitering (P02): not a fringe or corridor facility
#guard (violates {isCaltransFacility := false, isFringeOrCorridorFacility := false, loiteredOrCamped := true} == false)

-- alternative fuel program use (P03): section does not apply
#guard (violates {conductIsPartOfAltFuelProgram := true} == false)

end CaliforniaLaw.VEH.S22518
