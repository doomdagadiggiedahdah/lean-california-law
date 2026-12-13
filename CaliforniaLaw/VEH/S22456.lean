/-!
# Vehicle Code § 22456

Status: **passed**

## The law

Stats. 2000, Ch. 344, Sec. 1 (SB 2185, 1999-00 session). In force from 2001-01-01.

**P01** (a) This section shall be known and may be cited as the Destiny Nicole Stout Memorial Act.

**P02** (b) The Legislature finds and declares that motor vehicles engaged in vending ice cream and similar food items in residential neighborhoods can increase the danger to children, and it is necessary that these vehicles are clearly seen and noticed by motorists and pedestrians to protect public safety.

**P03** (c) As used in this section, the term “ice cream truck” means a motor vehicle engaged in the curbside vending or sale of frozen or refrigerated desserts, confections, or novelties commonly known as ice cream, or prepackaged candies, prepackaged snack foods, or soft drinks, primarily intended for the sale to children under 12 years of age.

**P04** (d) Any ice cream truck shall be equipped at all times, while engaged in vending in a residential area, with signs mounted on both the front and the rear and clearly legible from a distance of 100 feet under daylight conditions, incorporating the words “WARNING” and “CHILDREN CROSSING.” Each sign shall be at least 12 inches high by 48 inches wide, with letters of a dark color and at least four inches in height, a one-inch wide solid border, and a sharply contrasting background.

**P05** (e) A person may not vend from an ice cream truck that is stopped, parked, or standing on any public street, alley, or highway under any of the following conditions:

**P06** (1) On a street, alley, or highway with a posted speed limit greater than 25 miles per hour.

**P07** (2) If the street, alley, or highway is within 100 feet of an intersection with an opposing highway that has a posted speed limit greater than 25 miles per hour.

**P08** (3) If the vendor does not have an unobstructed view for 200 feet in both directions along the highway and of any traffic on the highway.
-/

/-!
## Choices made where the text is open

- P04: "a one-inch wide solid border" is read as at least one inch; the text could mean exactly one inch. Confirm.
- P04: "clearly legible from a distance of 100 feet" is read as legible at 100 feet or more (legibleFeet >= 100).
- P04: signsCompliant only checks the equipment; the rule that the signs are required at all times while vending in a residential area is not part of the signature, so it is not enforced anywhere.
- P07: "within 100 feet of an intersection" is read as 100 feet or less (exactly 100 counts). Confirm.
- P08: "unobstructed view for 200 feet in both directions" is read as 200 feet or more each way; exactly 200 is enough.
- P05: the prohibition on vending applies on any public street, whether or not residential; it is not tied to the residential area in (d).
- P03: whether a truck is "primarily intended for sale to children under 12" is left to the isIceCreamTruck fact and may need a court or agency to decide.
- P07/P08: the "opposing highway" and "the highway" in (e)(3) are assumed to be the facts in the header; no fact says whether an intersection is actually on the truck's street.
- Whether a solid border wider than one inch (e.g. 2 inches) satisfies "a one-inch wide solid border".
- Whether signsCompliant depends on the truck being an ice cream truck vending in a residential area (the duty applies only then; the function may or may not report true/false outside it).
- Whether vendingProhibited applies when the vehicle is not an ice cream truck.
-/

/-!
## Points a checker marked as unclear or missing

- 'a one-inch wide solid border' is read as at least one inch; it could be read as exactly one inch.
- signsCompliant does not check whether the sign requirement applies (ice cream truck vending in a residential area); it only tests the equipment.
- a street with no posted speed limit cannot be represented; postedSpeedMph defaults to 25.
-/

namespace CaliforniaLaw.VEH.S22456

/-- One warning sign mounted on an ice cream truck (P04). -/
structure Sign where
  /-- Sign includes the word "WARNING" (P04). -/
  hasWarning : Bool := false
  /-- Sign includes the words "CHILDREN CROSSING" (P04). -/
  hasChildrenCrossing : Bool := false
  /-- Distance in feet from which it is clearly legible in daylight (P04: needs 100). -/
  legibleFeet : Nat := 0
  /-- Sign height in inches (P04: at least 12). -/
  heightInches : Nat := 0
  /-- Sign width in inches (P04: at least 48). -/
  widthInches : Nat := 0
  /-- Letters are a dark color (P04). -/
  darkLetters : Bool := false
  /-- Letter height in inches (P04: at least 4). -/
  letterHeightInches : Nat := 0
  /-- Width of the solid border in inches (P04: one inch wide; 0 if no solid border). -/
  borderWidthInches : Nat := 0
  /-- Background sharply contrasts with the letters (P04). -/
  contrastingBackground : Bool := false
  deriving DecidableEq, Repr

/-- An intersection with an opposing highway near the truck (P07). -/
structure Intersection where
  /-- Distance in feet from the truck to the intersection (P07). -/
  distanceFeet : Nat := 0
  /-- Posted speed limit in mph of the opposing highway (P07). -/
  opposingSpeedMph : Nat := 0
  deriving DecidableEq, Repr

/-- Facts about one ice cream truck at one time (P03-P08). -/
structure Case where
  /-- Motor vehicle engaged in curbside vending of ice cream, frozen/refrigerated desserts, candies, snack foods or soft drinks, primarily intended for sale to children under 12: i.e. it is an "ice cream truck" (P03). -/
  isIceCreamTruck : Bool := false
  /-- Truck is engaged in vending in a residential area (P04). -/
  vendingInResidentialArea : Bool := false
  /-- Sign mounted on the front, if any (P04). -/
  frontSign : Option Sign := none
  /-- Sign mounted on the rear, if any (P04). -/
  rearSign : Option Sign := none
  /-- Truck is stopped, parked, or standing on a public street, alley, or highway (P05). -/
  stoppedOnPublicStreet : Bool := false
  /-- Posted speed limit in mph of the street where the truck is (P06). -/
  postedSpeedMph : Nat := 25
  /-- Intersections with opposing highways within or near the truck's location (P07); list all known, any distance. -/
  intersections : List Intersection := []
  /-- Unobstructed view in feet in one direction along the highway (P08). -/
  viewFeetForward : Nat := 200
  /-- Unobstructed view in feet in the other direction along the highway (P08). -/
  viewFeetBackward : Nat := 200
  /-- The vendor can see any traffic on the highway (P08). -/
  viewOfTrafficUnobstructed : Bool := true
  deriving DecidableEq, Repr

/- Helper for (d): "signs ... clearly legible from a distance of 100 feet under daylight conditions, incorporating the words 'WARNING' and 'CHILDREN CROSSING.' Each sign shall be at least 12 inches high by 48 inches wide, with letters of a dark color and at least four inches in height, a one-inch wide solid border, and a sharply contrasting background."
   Border "one-inch wide" is read as at least one inch (listed in the open points above). -/
def signOk (s : Sign) : Bool :=
  s.hasWarning && s.hasChildrenCrossing
    && decide (s.legibleFeet ≥ 100)
    && decide (s.heightInches ≥ 12) && decide (s.widthInches ≥ 48)
    && s.darkLetters && decide (s.letterHeightInches ≥ 4)
    && decide (s.borderWidthInches ≥ 1) && s.contrastingBackground

/-- Helper: an optional sign is present and compliant. -/
def optSignOk (o : Option Sign) : Bool :=
  match o with
  | some s => signOk s
  | none => false

/-- True if the truck is equipped with the required front and rear warning signs meeting all size, wording and legibility requirements (P04). Does not cover where vending occurs. -/
/- (d) "Any ice cream truck shall be equipped at all times, while engaged in vending in a residential area, with signs mounted on both the front and the rear ..."
   Both the front and the rear sign must be present and compliant. This function only says whether the equipment is right; it does not say when it is required. -/
def signsCompliant (c : Case) : Bool :=
  optSignOk c.frontSign && optSignOk c.rearSign

/-- Helper: some intersection is within 100 feet and its opposing highway has a posted limit over 25 mph (P07). -/
def nearFastIntersection (c : Case) : Bool :=
  c.intersections.any (fun i => decide (i.distanceFeet ≤ 100) && decide (i.opposingSpeedMph > 25))

/-- True if vending from the truck at its current stopped location is prohibited under P05-P08 (speed limit, nearby intersection, sight distance). Does not cover signs. -/
/- (e) "A person may not vend from an ice cream truck that is stopped, parked, or standing on any public street, alley, or highway under any of the following conditions: (1) ... posted speed limit greater than 25 miles per hour. (2) If the street ... is within 100 feet of an intersection with an opposing highway that has a posted speed limit greater than 25 miles per hour. (3) If the vendor does not have an unobstructed view for 200 feet in both directions along the highway and of any traffic on the highway."
   Any one condition is enough. For (3) the view must be at least 200 feet each way and traffic must be visible; otherwise vending is prohibited. -/
def vendingProhibited (c : Case) : Bool :=
  c.isIceCreamTruck && c.stoppedOnPublicStreet
    && (decide (c.postedSpeedMph > 25)
        || nearFastIntersection c
        || !(decide (c.viewFeetForward ≥ 200) && decide (c.viewFeetBackward ≥ 200)
             && c.viewOfTrafficUnobstructed))

/-- Helper for tests: a fully compliant sign. -/
def goodSign : Sign :=
  { hasWarning := true, hasChildrenCrossing := true, legibleFeet := 100,
    heightInches := 12, widthInches := 48, darkLetters := true,
    letterHeightInches := 4, borderWidthInches := 1, contrastingBackground := true }

/-- Helper for tests: a stopped ice cream truck with no problems. -/
def stopped : Case := { isIceCreamTruck := true, stoppedOnPublicStreet := true }

#guard signsCompliant { frontSign := some goodSign, rearSign := some goodSign } == true
#guard signsCompliant { frontSign := some goodSign } == false
#guard signsCompliant { rearSign := some goodSign } == false
#guard signsCompliant { frontSign := some goodSign, rearSign := some { goodSign with legibleFeet := 99 } } == false
#guard signsCompliant { frontSign := some { goodSign with heightInches := 11 }, rearSign := some goodSign } == false
#guard signsCompliant { frontSign := some goodSign, rearSign := some { goodSign with widthInches := 47 } } == false
#guard signsCompliant { frontSign := some goodSign, rearSign := some { goodSign with letterHeightInches := 3 } } == false
#guard signsCompliant { frontSign := some goodSign, rearSign := some { goodSign with borderWidthInches := 0 } } == false
#guard vendingProhibited stopped == false
#guard vendingProhibited { stopped with postedSpeedMph := 26 } == true
#guard vendingProhibited { stopped with postedSpeedMph := 25 } == false
#guard vendingProhibited { stopped with intersections := [{ distanceFeet := 100, opposingSpeedMph := 26 }] } == true
#guard vendingProhibited { stopped with intersections := [{ distanceFeet := 101, opposingSpeedMph := 26 }] } == false
#guard vendingProhibited { stopped with intersections := [{ distanceFeet := 100, opposingSpeedMph := 25 }] } == false
#guard vendingProhibited { stopped with viewFeetForward := 199 } == true
#guard vendingProhibited { stopped with viewFeetBackward := 199 } == true
#guard vendingProhibited { stopped with viewOfTrafficUnobstructed := false } == true
#guard vendingProhibited { stopped with isIceCreamTruck := false, postedSpeedMph := 40 } == false
#guard vendingProhibited { stopped with stoppedOnPublicStreet := false, postedSpeedMph := 40 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- both signs at minimums (P04): every requirement met exactly at its limit
#guard (signsCompliant {isIceCreamTruck := true, vendingInResidentialArea := true, frontSign := some ({hasWarning := true, hasChildrenCrossing := true, legibleFeet := 100, heightInches := 12, widthInches := 48, darkLetters := true, letterHeightInches := 4, borderWidthInches := 1, contrastingBackground := true} : Sign), rearSign := some ({hasWarning := true, hasChildrenCrossing := true, legibleFeet := 100, heightInches := 12, widthInches := 48, darkLetters := true, letterHeightInches := 4, borderWidthInches := 1, contrastingBackground := true} : Sign)} == true)

-- both signs above minimums (P04): at least 12 by 48, letters at least four inches, legible at 100 feet
#guard (signsCompliant {isIceCreamTruck := true, vendingInResidentialArea := true, frontSign := some ({hasWarning := true, hasChildrenCrossing := true, legibleFeet := 150, heightInches := 13, widthInches := 49, darkLetters := true, letterHeightInches := 5, borderWidthInches := 1, contrastingBackground := true} : Sign), rearSign := some ({hasWarning := true, hasChildrenCrossing := true, legibleFeet := 150, heightInches := 13, widthInches := 49, darkLetters := true, letterHeightInches := 5, borderWidthInches := 1, contrastingBackground := true} : Sign)} == true)

-- no front sign (P04): signs required on both front and rear
#guard (signsCompliant {isIceCreamTruck := true, vendingInResidentialArea := true, frontSign := none, rearSign := some ({hasWarning := true, hasChildrenCrossing := true, legibleFeet := 100, heightInches := 12, widthInches := 48, darkLetters := true, letterHeightInches := 4, borderWidthInches := 1, contrastingBackground := true} : Sign)} == false)

-- no rear sign (P04): signs required on both front and rear
#guard (signsCompliant {isIceCreamTruck := true, vendingInResidentialArea := true, frontSign := some ({hasWarning := true, hasChildrenCrossing := true, legibleFeet := 100, heightInches := 12, widthInches := 48, darkLetters := true, letterHeightInches := 4, borderWidthInches := 1, contrastingBackground := true} : Sign), rearSign := none} == false)

-- rear legible only 99 feet (P04): must be legible from 100 feet
#guard (signsCompliant {isIceCreamTruck := true, vendingInResidentialArea := true, frontSign := some ({hasWarning := true, hasChildrenCrossing := true, legibleFeet := 100, heightInches := 12, widthInches := 48, darkLetters := true, letterHeightInches := 4, borderWidthInches := 1, contrastingBackground := true} : Sign), rearSign := some ({hasWarning := true, hasChildrenCrossing := true, legibleFeet := 99, heightInches := 12, widthInches := 48, darkLetters := true, letterHeightInches := 4, borderWidthInches := 1, contrastingBackground := true} : Sign)} == false)

-- front height 11 inches (P04): at least 12 inches high
#guard (signsCompliant {isIceCreamTruck := true, vendingInResidentialArea := true, frontSign := some ({hasWarning := true, hasChildrenCrossing := true, legibleFeet := 100, heightInches := 11, widthInches := 48, darkLetters := true, letterHeightInches := 4, borderWidthInches := 1, contrastingBackground := true} : Sign), rearSign := some ({hasWarning := true, hasChildrenCrossing := true, legibleFeet := 100, heightInches := 12, widthInches := 48, darkLetters := true, letterHeightInches := 4, borderWidthInches := 1, contrastingBackground := true} : Sign)} == false)

-- front width 47 inches (P04): at least 48 inches wide
#guard (signsCompliant {isIceCreamTruck := true, vendingInResidentialArea := true, frontSign := some ({hasWarning := true, hasChildrenCrossing := true, legibleFeet := 100, heightInches := 12, widthInches := 47, darkLetters := true, letterHeightInches := 4, borderWidthInches := 1, contrastingBackground := true} : Sign), rearSign := some ({hasWarning := true, hasChildrenCrossing := true, legibleFeet := 100, heightInches := 12, widthInches := 48, darkLetters := true, letterHeightInches := 4, borderWidthInches := 1, contrastingBackground := true} : Sign)} == false)

-- rear letters 3 inches (P04): letters at least four inches
#guard (signsCompliant {isIceCreamTruck := true, vendingInResidentialArea := true, frontSign := some ({hasWarning := true, hasChildrenCrossing := true, legibleFeet := 100, heightInches := 12, widthInches := 48, darkLetters := true, letterHeightInches := 4, borderWidthInches := 1, contrastingBackground := true} : Sign), rearSign := some ({hasWarning := true, hasChildrenCrossing := true, legibleFeet := 100, heightInches := 12, widthInches := 48, darkLetters := true, letterHeightInches := 3, borderWidthInches := 1, contrastingBackground := true} : Sign)} == false)

-- rear no border (P04): one-inch solid border required
#guard (signsCompliant {isIceCreamTruck := true, vendingInResidentialArea := true, frontSign := some ({hasWarning := true, hasChildrenCrossing := true, legibleFeet := 100, heightInches := 12, widthInches := 48, darkLetters := true, letterHeightInches := 4, borderWidthInches := 1, contrastingBackground := true} : Sign), rearSign := some ({hasWarning := true, hasChildrenCrossing := true, legibleFeet := 100, heightInches := 12, widthInches := 48, darkLetters := true, letterHeightInches := 4, borderWidthInches := 0, contrastingBackground := true} : Sign)} == false)

-- front missing WARNING (P04): must incorporate WARNING
#guard (signsCompliant {isIceCreamTruck := true, vendingInResidentialArea := true, frontSign := some ({hasWarning := false, hasChildrenCrossing := true, legibleFeet := 100, heightInches := 12, widthInches := 48, darkLetters := true, letterHeightInches := 4, borderWidthInches := 1, contrastingBackground := true} : Sign), rearSign := some ({hasWarning := true, hasChildrenCrossing := true, legibleFeet := 100, heightInches := 12, widthInches := 48, darkLetters := true, letterHeightInches := 4, borderWidthInches := 1, contrastingBackground := true} : Sign)} == false)

-- rear missing CHILDREN CROSSING (P04): must incorporate CHILDREN CROSSING
#guard (signsCompliant {isIceCreamTruck := true, vendingInResidentialArea := true, frontSign := some ({hasWarning := true, hasChildrenCrossing := true, legibleFeet := 100, heightInches := 12, widthInches := 48, darkLetters := true, letterHeightInches := 4, borderWidthInches := 1, contrastingBackground := true} : Sign), rearSign := some ({hasWarning := true, hasChildrenCrossing := false, legibleFeet := 100, heightInches := 12, widthInches := 48, darkLetters := true, letterHeightInches := 4, borderWidthInches := 1, contrastingBackground := true} : Sign)} == false)

-- front light letters (P04): letters of a dark color
#guard (signsCompliant {isIceCreamTruck := true, vendingInResidentialArea := true, frontSign := some ({hasWarning := true, hasChildrenCrossing := true, legibleFeet := 100, heightInches := 12, widthInches := 48, darkLetters := false, letterHeightInches := 4, borderWidthInches := 1, contrastingBackground := true} : Sign), rearSign := some ({hasWarning := true, hasChildrenCrossing := true, legibleFeet := 100, heightInches := 12, widthInches := 48, darkLetters := true, letterHeightInches := 4, borderWidthInches := 1, contrastingBackground := true} : Sign)} == false)

-- rear no contrasting background (P04): sharply contrasting background
#guard (signsCompliant {isIceCreamTruck := true, vendingInResidentialArea := true, frontSign := some ({hasWarning := true, hasChildrenCrossing := true, legibleFeet := 100, heightInches := 12, widthInches := 48, darkLetters := true, letterHeightInches := 4, borderWidthInches := 1, contrastingBackground := true} : Sign), rearSign := some ({hasWarning := true, hasChildrenCrossing := true, legibleFeet := 100, heightInches := 12, widthInches := 48, darkLetters := true, letterHeightInches := 4, borderWidthInches := 1, contrastingBackground := false} : Sign)} == false)

-- stopped on 25 mph street, clear view (P05 P06): 25 is not greater than 25
#guard (vendingProhibited {isIceCreamTruck := true, stoppedOnPublicStreet := true, postedSpeedMph := 25} == false)

-- stopped on 26 mph street (P05 P06): greater than 25 mph
#guard (vendingProhibited {isIceCreamTruck := true, stoppedOnPublicStreet := true, postedSpeedMph := 26} == true)

-- moving on 35 mph street (P05): prohibition is for trucks stopped, parked or standing
#guard (vendingProhibited {isIceCreamTruck := true, stoppedOnPublicStreet := false, postedSpeedMph := 35} == false)

-- intersection exactly 100 ft, 30 mph (P07): within 100 feet of intersection with highway over 25 mph
#guard (vendingProhibited {isIceCreamTruck := true, stoppedOnPublicStreet := true, intersections := [({distanceFeet := 100, opposingSpeedMph := 30} : Intersection)]} == true)

-- intersection 101 ft, 30 mph (P07): beyond 100 feet
#guard (vendingProhibited {isIceCreamTruck := true, stoppedOnPublicStreet := true, intersections := [({distanceFeet := 101, opposingSpeedMph := 30} : Intersection)]} == false)

-- intersection 50 ft, 25 mph (P07): opposing limit not greater than 25
#guard (vendingProhibited {isIceCreamTruck := true, stoppedOnPublicStreet := true, intersections := [({distanceFeet := 50, opposingSpeedMph := 25} : Intersection)]} == false)

-- two intersections, one qualifies (P07): 99 ft from a 26 mph highway
#guard (vendingProhibited {isIceCreamTruck := true, stoppedOnPublicStreet := true, intersections := [({distanceFeet := 50, opposingSpeedMph := 25} : Intersection), ({distanceFeet := 99, opposingSpeedMph := 26} : Intersection)]} == true)

-- two intersections, none qualifies (P07): fast one too far, near one too slow
#guard (vendingProhibited {isIceCreamTruck := true, stoppedOnPublicStreet := true, intersections := [({distanceFeet := 300, opposingSpeedMph := 45} : Intersection), ({distanceFeet := 20, opposingSpeedMph := 20} : Intersection)]} == false)

-- view 199 feet one way (P08): needs 200 feet in both directions
#guard (vendingProhibited {isIceCreamTruck := true, stoppedOnPublicStreet := true, viewFeetForward := 199} == true)

-- view 199 feet other way (P08): needs 200 feet in both directions
#guard (vendingProhibited {isIceCreamTruck := true, stoppedOnPublicStreet := true, viewFeetBackward := 199} == true)

-- traffic view obstructed (P08): must have unobstructed view of any traffic
#guard (vendingProhibited {isIceCreamTruck := true, stoppedOnPublicStreet := true, viewFeetForward := 300, viewFeetBackward := 300, viewOfTrafficUnobstructed := false} == true)

end CaliforniaLaw.VEH.S22456
