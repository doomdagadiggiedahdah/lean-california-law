/-!
# Vehicle Code § 23115

Status: **passed**

## The law

Stats. 2001, Ch. 279, Sec. 1 (SB 624, 2001-02 session). In force from 2002-01-01.

**P01** (a) No vehicle transporting garbage, swill, used cans or bottles, wastepapers, waste cardboard, ashes, refuse, trash, or rubbish, or any noisome, nauseous, or offensive matter, or anything being transported for disposal or recycling shall be driven or moved upon any highway unless the load is totally covered in a manner that will prevent the load or any part of the load from spilling or falling from the vehicle.

**P02** (b) Subdivision (a) does not prohibit a rubbish vehicle from being without cover while in the process of acquiring its load if no law, administrative regulation, or local ordinance requires that it be covered in those circumstances.

**P03** (c) Vehicles transporting wastepaper, waste cardboard, or used cans or bottles, are in compliance with subdivision (a) if appropriate binders including, but not limited to, bands, wires, straps, or netting are used to prevent the load, or any part of the load, from spilling or falling from the vehicle.

**P04** (d) This section does not apply to any vehicle engaged in transporting wet waste fruit or vegetable matter, or waste products to or from a food processing establishment.
-/

/-!
## Choices made where the text is open

- P03: "appropriate binders" is a judgment call; the header gives one yes/no (bindersPreventSpill) and I treat it as settled. Binders are taken to satisfy (a) only when the load is solely paper, cardboard, cans or bottles.
- P02: "rubbish vehicle" is not defined in the section; taken from the header fact.
- P04: "waste products to or from a food processing establishment" could be read as only qualifying "wet waste fruit or vegetable matter"; I read it as an independent category.
-/

/-!
## Points a checker marked as unclear or missing

- P03 is modeled as applying only when the load consists solely of wastepaper, cardboard, cans or bottles; for a mixed load (e.g. those plus garbage) the text does not say whether binders suffice. The code's stricter reading is fair.
- P04's two distinct categories (wet waste fruit/vegetable matter; waste products to/from a food processing establishment) are merged into one Boolean; no answer changes as both exclude.
-/

namespace CaliforniaLaw.VEH.S23115

/-- Facts about one vehicle trip. -/
structure Case where
  /-- Vehicle is transporting garbage, swill, used cans or bottles, wastepaper, waste cardboard, ashes, refuse, trash, rubbish, noisome/nauseous/offensive matter, or anything being transported for disposal or recycling (P01). -/
  carriesWaste : Bool := false
  /-- Vehicle is being driven or moved upon a highway (P01). -/
  onHighway : Bool := true
  /-- The load is totally covered in a manner preventing any part from spilling or falling (P01). -/
  loadTotallyCovered : Bool := false
  /-- Vehicle is a rubbish vehicle that is uncovered while in the process of acquiring its load (P02). -/
  rubbishVehicleAcquiringLoad : Bool := false
  /-- A law, administrative regulation, or local ordinance requires cover in that acquiring-load situation (P02). -/
  otherLawRequiresCoverWhileAcquiring : Bool := false
  /-- Load is only wastepaper, waste cardboard, or used cans or bottles (P03). -/
  loadOnlyPaperCardboardCansBottles : Bool := false
  /-- Appropriate binders (bands, wires, straps, netting, etc.) are used so no part of the load can spill or fall (P03). -/
  bindersPreventSpill : Bool := false
  /-- Vehicle is transporting wet waste fruit or vegetable matter, or waste products to or from a food processing establishment (P04). -/
  foodProcessingWasteTransport : Bool := false
  deriving DecidableEq, Repr

/-- Whether subdivision (a) of this section is violated on this trip (true = violation). Does not cover penalties or other laws. -/
-- "No vehicle transporting [waste] ... shall be driven or moved upon any highway unless the load is
-- totally covered ..." (P01); (b) rubbish vehicle acquiring load, if no other law requires cover (P02);
-- (c) binders suffice for wastepaper, cardboard, cans or bottles (P03);
-- (d) "does not apply to any vehicle engaged in transporting wet waste fruit or vegetable matter,
-- or waste products to or from a food processing establishment" (P04).
def violatesCoverRule (c : Case) : Bool :=
  let acquiringExempt := c.rubbishVehicleAcquiringLoad && !c.otherLawRequiresCoverWhileAcquiring
  let bindersExempt := c.loadOnlyPaperCardboardCansBottles && c.bindersPreventSpill
  c.carriesWaste && c.onHighway && !c.loadTotallyCovered && !acquiringExempt
    && !bindersExempt && !c.foodProcessingWasteTransport

#guard violatesCoverRule { carriesWaste := true } = true
#guard violatesCoverRule { carriesWaste := true, loadTotallyCovered := true } = false
#guard violatesCoverRule {} = false
#guard violatesCoverRule { carriesWaste := true, onHighway := false } = false
#guard violatesCoverRule { carriesWaste := true, rubbishVehicleAcquiringLoad := true } = false
#guard violatesCoverRule { carriesWaste := true, rubbishVehicleAcquiringLoad := true, otherLawRequiresCoverWhileAcquiring := true } = true
#guard violatesCoverRule { carriesWaste := true, loadOnlyPaperCardboardCansBottles := true, bindersPreventSpill := true } = false
#guard violatesCoverRule { carriesWaste := true, loadOnlyPaperCardboardCansBottles := true } = true
#guard violatesCoverRule { carriesWaste := true, bindersPreventSpill := true } = true
#guard violatesCoverRule { carriesWaste := true, foodProcessingWasteTransport := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no waste carried (P01): rule applies only to vehicles transporting listed matter
#guard (violatesCoverRule {} == false)

-- waste uncovered on highway (P01): load not totally covered
#guard (violatesCoverRule {carriesWaste := true} == true)

-- waste totally covered (P01): load covered
#guard (violatesCoverRule {carriesWaste := true, loadTotallyCovered := true} == false)

-- waste uncovered off highway (P01): rule applies to driving or moving upon a highway
#guard (violatesCoverRule {carriesWaste := true, onHighway := false} == false)

-- rubbish vehicle acquiring load, no other law (P01 P02): (b) permits being without cover while acquiring load
#guard (violatesCoverRule {carriesWaste := true, rubbishVehicleAcquiringLoad := true} == false)

-- rubbish vehicle acquiring load, ordinance requires cover (P01 P02): (b) does not apply where another law requires cover
#guard (violatesCoverRule {carriesWaste := true, rubbishVehicleAcquiringLoad := true, otherLawRequiresCoverWhileAcquiring := true} == true)

-- other law flag but not acquiring load (P01 P02): uncovered and not acquiring load
#guard (violatesCoverRule {carriesWaste := true, otherLawRequiresCoverWhileAcquiring := true} == true)

-- paper/cans load with binders (P01 P03): binders satisfy (a) for these loads
#guard (violatesCoverRule {carriesWaste := true, loadOnlyPaperCardboardCansBottles := true, bindersPreventSpill := true} == false)

-- paper/cans load without binders (P01 P03): neither covered nor bound
#guard (violatesCoverRule {carriesWaste := true, loadOnlyPaperCardboardCansBottles := true} == true)

-- binders on other waste (P01 P03): binder alternative only for wastepaper, cardboard, cans or bottles
#guard (violatesCoverRule {carriesWaste := true, bindersPreventSpill := true} == true)

-- food processing waste uncovered (P01 P04): section does not apply under (d)
#guard (violatesCoverRule {carriesWaste := true, foodProcessingWasteTransport := true} == false)

-- food processing waste, acquiring with ordinance (P02 P04): (d) excludes the whole section
#guard (violatesCoverRule {carriesWaste := true, foodProcessingWasteTransport := true, rubbishVehicleAcquiringLoad := true, otherLawRequiresCoverWhileAcquiring := true} == false)

-- acquiring with ordinance but covered (P01 P02): load totally covered
#guard (violatesCoverRule {carriesWaste := true, loadTotallyCovered := true, rubbishVehicleAcquiringLoad := true, otherLawRequiresCoverWhileAcquiring := true} == false)

-- paper load with binders and cover (P01 P03): compliant either way
#guard (violatesCoverRule {carriesWaste := true, loadTotallyCovered := true, loadOnlyPaperCardboardCansBottles := true, bindersPreventSpill := true} == false)

-- paper load binders, off highway (P01): not on a highway
#guard (violatesCoverRule {carriesWaste := true, onHighway := false, loadOnlyPaperCardboardCansBottles := true} == false)

-- no waste, binders flags only (P01): no listed matter transported
#guard (violatesCoverRule {loadOnlyPaperCardboardCansBottles := false, bindersPreventSpill := false, onHighway := true} == false)

end CaliforniaLaw.VEH.S23115
