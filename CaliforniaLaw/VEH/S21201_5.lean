/-!
# Vehicle Code § 21201.5

Status: **passed**

## The law

Stats. 1980, Ch. 399, Sec. 2. In force from 1980-07-11.

**P01** (a) No person shall sell, or offer for sale, a reflex reflector or reflectorized tire of a type required on a bicycle unless it meets requirements established by the department.

**P02** If there exists a federal Consumer Product Safety Commission regulation applicable to bicycle reflectors, the provisions of that regulation shall prevail over provisions of this code or requirements established by the department pursuant to this code relative to bicycle reflectors.

**P03** (b) No person shall sell, or offer for sale, a new bicycle that is not equipped with a red reflector on the rear, a white or yellow reflector on each pedal visible from the front and rear of the bicycle, a white or yellow reflector on each side forward of the center of the bicycle, and a white or red reflector on each side to the rear of the center of the bicycle, except that bicycles which are equipped with reflectorized tires on the front and rear need not be equipped with these side reflectors.

**P04** (c) Area reflectorizing material meeting the requirements of Section 25500 may be used on a bicycle.
-/

/-!
## Choices made where the text is open

- (c) says area reflectorizing material "may be used on a bicycle". It is unclear whether it can replace any of the required reflectors in (b); it is not modelled as a substitute.
- When a federal CPSC regulation exists, meeting it is treated as the only test for reflectors and tires; "prevail over" could instead mean only that the federal rule wins where the two conflict.
- The tire exception ("need not be equipped with these side reflectors") is read as requiring reflectorized tires on both front and rear, and as excusing both side-reflector sets.
- (b) lists reflectors with "and": a new bicycle needs all listed reflectors (subject to the exception).
- Header has no fact about a sale of a used bicycle or reflector items that are not of a type required on a bicycle; both go under item other or are the caller's job.
- Federal CPSC regulation exists and the reflector/tire meets the federal regulation but not the department requirements: "prevail" may mean only conflicting department rules yield.
- Federal CPSC regulation exists and the item meets department requirements but not the federal regulation.
- Whether the federal regulation "applicable to bicycle reflectors" also governs reflectorized tires.
-/

/-!
## Points a checker marked as unclear or missing

- P02 the CPSC regulation prevails over provisions 'relative to bicycle reflectors'; the model also applies the federal test to reflectorized tires, and when a regulation exists it does not consult department requirements at all (even if the federal rule does not address tires). Both points are fair readings.
- P02 could also displace the P03 new-bicycle equipment list ('provisions of this code ... relative to bicycle reflectors'); the model keeps P03 unchanged regardless of a CPSC regulation.
-/

namespace CaliforniaLaw.VEH.S21201_5

/-- What is being sold or offered for sale. -/
inductive Item where
  /-- A reflex reflector of a type required on a bicycle (P01). -/
  | reflector
  /-- A reflectorized tire of a type required on a bicycle (P01). -/
  | reflectorizedTire
  /-- A new bicycle (P03). -/
  | newBicycle
  /-- Anything else (e.g. a used bicycle); not covered by this section. -/
  | other
  deriving DecidableEq, Repr

/-- The sale situation. -/
structure Case where
  /-- What is sold or offered (P01, P03). -/
  item : Item := Item.other
  /-- True if the person sells or offers it for sale (P01, P03). -/
  isSaleOrOffer : Bool := true
  /-- For reflector/tire items: true if it meets the requirements established by the department (P01). -/
  meetsDepartmentRequirements : Bool := false
  /-- True if a federal Consumer Product Safety Commission regulation applicable to bicycle reflectors exists (P02). -/
  federalCPSCRegulationExists : Bool := false
  /-- True if the reflector/tire meets that federal regulation; only meaningful when one exists (P02). -/
  meetsFederalRegulation : Bool := false
  /-- New bicycle: has a red reflector on the rear (P03). -/
  hasRedRearReflector : Bool := false
  /-- New bicycle: each pedal has a white or yellow reflector visible from front and rear (P03). -/
  hasPedalReflectors : Bool := false
  /-- New bicycle: a white or yellow reflector on each side forward of the center (P03). -/
  hasFrontSideReflectors : Bool := false
  /-- New bicycle: a white or red reflector on each side to the rear of the center (P03). -/
  hasRearSideReflectors : Bool := false
  /-- New bicycle: has reflectorized tires on both front and rear, which excuses the side reflectors (P03). -/
  hasFrontAndRearReflectorizedTires : Bool := false
  deriving DecidableEq, Repr

/-- True if the sale or offer for sale is prohibited by P01 or P03 (reflector or tire not meeting requirements, with a federal CPSC regulation prevailing over department requirements when one exists per P02; or a new bicycle lacking the required reflectors). Does NOT cover penalties or use of area reflectorizing material (P04, which is permitted). -/
/- "(a) No person shall sell, or offer for sale, a reflex reflector or reflectorized tire of a type
required on a bicycle unless it meets requirements established by the department. If there exists a
federal Consumer Product Safety Commission regulation applicable to bicycle reflectors, the provisions
of that regulation shall prevail over provisions of this code or requirements established by the
department ..."
"(b) No person shall sell, or offer for sale, a new bicycle that is not equipped with a red reflector
on the rear, a white or yellow reflector on each pedal ..., a white or yellow reflector on each side
forward of the center of the bicycle, and a white or red reflector on each side to the rear of the
center of the bicycle, except that bicycles which are equipped with reflectorized tires on the front
and rear need not be equipped with these side reflectors."
Readings: when a federal regulation exists, meeting it is the test (department requirements no longer
decide); the tire exception excuses both the front-side and rear-side reflectors, not the red rear or
pedal reflectors. -/
def saleProhibited (c : Case) : Bool :=
  if !c.isSaleOrOffer then false
  else
    match c.item with
    | .reflector | .reflectorizedTire =>
        if c.federalCPSCRegulationExists then !c.meetsFederalRegulation
        else !c.meetsDepartmentRequirements
    | .newBicycle =>
        !(c.hasRedRearReflector && c.hasPedalReflectors &&
          (c.hasFrontAndRearReflectorizedTires || (c.hasFrontSideReflectors && c.hasRearSideReflectors)))
    | .other => false

#guard !saleProhibited {}
#guard saleProhibited { item := Item.reflector }
#guard !saleProhibited { item := Item.reflector, meetsDepartmentRequirements := true }
#guard saleProhibited { item := Item.reflectorizedTire, federalCPSCRegulationExists := true, meetsDepartmentRequirements := true }
#guard !saleProhibited { item := Item.reflector, federalCPSCRegulationExists := true, meetsFederalRegulation := true }
#guard !saleProhibited { item := Item.reflector, isSaleOrOffer := false }
#guard saleProhibited { item := Item.newBicycle }
#guard !saleProhibited { item := Item.newBicycle, hasRedRearReflector := true, hasPedalReflectors := true, hasFrontSideReflectors := true, hasRearSideReflectors := true }
#guard saleProhibited { item := Item.newBicycle, hasRedRearReflector := true, hasPedalReflectors := true, hasFrontSideReflectors := true }
#guard !saleProhibited { item := Item.newBicycle, hasRedRearReflector := true, hasPedalReflectors := true, hasFrontAndRearReflectorizedTires := true }
#guard saleProhibited { item := Item.newBicycle, hasPedalReflectors := true, hasFrontAndRearReflectorizedTires := true }
#guard saleProhibited { item := Item.newBicycle, hasRedRearReflector := true, hasFrontAndRearReflectorizedTires := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- reflector meets department rules (P01): meets requirements
#guard (saleProhibited {item := .reflector, meetsDepartmentRequirements := true} == false)

-- reflector fails department rules (P01): no sale unless it meets requirements
#guard (saleProhibited {item := .reflector, meetsDepartmentRequirements := false} == true)

-- tire fails department rules (P01): no sale unless it meets requirements
#guard (saleProhibited {item := .reflectorizedTire} == true)

-- tire meets department rules (P01): meets requirements
#guard (saleProhibited {item := .reflectorizedTire, meetsDepartmentRequirements := true} == false)

-- failing reflector not sold (P01): only sale or offer is prohibited
#guard (saleProhibited {item := .reflector, isSaleOrOffer := false} == false)

-- federal rule exists, reflector meets both (P01 P02): complies whichever governs
#guard (saleProhibited {item := .reflector, meetsDepartmentRequirements := true, federalCPSCRegulationExists := true, meetsFederalRegulation := true} == false)

-- federal rule exists, reflector fails both (P01 P02): fails whichever governs
#guard (saleProhibited {item := .reflector, federalCPSCRegulationExists := true} == true)

-- new bicycle fully equipped (P03): all required reflectors
#guard (saleProhibited {item := .newBicycle, hasRedRearReflector := true, hasPedalReflectors := true, hasFrontSideReflectors := true, hasRearSideReflectors := true} == false)

-- new bicycle no rear red reflector (P03): red rear reflector required
#guard (saleProhibited {item := .newBicycle, hasPedalReflectors := true, hasFrontSideReflectors := true, hasRearSideReflectors := true} == true)

-- new bicycle no pedal reflectors (P03): pedal reflectors required
#guard (saleProhibited {item := .newBicycle, hasRedRearReflector := true, hasFrontSideReflectors := true, hasRearSideReflectors := true} == true)

-- new bicycle missing front side reflectors, no tires (P03): side reflectors required without reflectorized tires
#guard (saleProhibited {item := .newBicycle, hasRedRearReflector := true, hasPedalReflectors := true, hasRearSideReflectors := true} == true)

-- new bicycle missing rear side reflectors, no tires (P03): side reflectors required without reflectorized tires
#guard (saleProhibited {item := .newBicycle, hasRedRearReflector := true, hasPedalReflectors := true, hasFrontSideReflectors := true} == true)

-- new bicycle no side reflectors but reflectorized tires (P03): tires excuse side reflectors
#guard (saleProhibited {item := .newBicycle, hasRedRearReflector := true, hasPedalReflectors := true, hasFrontAndRearReflectorizedTires := true} == false)

-- tires excuse one missing side set (P03): tires excuse side reflectors
#guard (saleProhibited {item := .newBicycle, hasRedRearReflector := true, hasPedalReflectors := true, hasFrontSideReflectors := true, hasFrontAndRearReflectorizedTires := true} == false)

-- tires do not excuse rear red reflector (P03): exception only for side reflectors
#guard (saleProhibited {item := .newBicycle, hasPedalReflectors := true, hasFrontAndRearReflectorizedTires := true} == true)

-- tires do not excuse pedal reflectors (P03): exception only for side reflectors
#guard (saleProhibited {item := .newBicycle, hasRedRearReflector := true, hasFrontAndRearReflectorizedTires := true} == true)

-- bare new bicycle not offered for sale (P03): only sale or offer prohibited
#guard (saleProhibited {item := .newBicycle, isSaleOrOffer := false} == false)

-- other item (P01 P03): not covered
#guard (saleProhibited {item := .other} == false)

end CaliforniaLaw.VEH.S21201_5
