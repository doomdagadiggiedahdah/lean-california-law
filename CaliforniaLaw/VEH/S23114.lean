/-!
# Vehicle Code § 23114

Status: **passed with doubts**

## The law

Stats. 2008, Ch. 250, Sec. 1 (AB 2714, 2007-08 session). In force from 2009-01-01.

**P01** (a) Except as provided in Subpart I (commencing with Section 393.100) of Title 49 of the Code of Federal Regulations related to hay and straw, a vehicle shall not be driven or moved on any highway unless the vehicle is so constructed, covered, or loaded as to prevent any of its contents or load other than clear water or feathers from live birds from dropping, sifting, leaking, blowing, spilling, or otherwise escaping from the vehicle.

**P02** (b) (1) Aggregate material shall only be carried in the cargo area of a vehicle.

**P03** The cargo area shall not contain any holes, cracks, or openings through which that material may escape, regardless of the degree to which the vehicle is loaded, except as provided in paragraph (2).

**P04** (2) Every vehicle used to transport aggregate materials, regardless of the degree to which the vehicle is loaded, shall be equipped with all of the following:

**P05** (A) Properly functioning seals on any openings used to empty the load, including, but not limited to, bottom dump release gates and tailgates.

**P06** (B) Splash flaps behind every tire, or set of tires, regardless of the position on the truck, truck tractor, or trailer.

**P07** (C) Center flaps at a location to the rear of each bottom dump release gate as to trucks or trailers equipped with bottom dump release gates.

**P08** The center flap may be positioned directly behind the bottom dump release gate and in front of the rear axle of the vehicle, or it may be positioned to the rear of the rear axle in line with the splash flaps required behind the tires.

**P09** The width of the center flap may extend not more than one inch from one sidewall to the opposite sidewall of the inside tires and shall extend to within five inches of the pavement surface, and may be not less than 24 inches from the bottom edge to the top edge of that center flap.

**P10** (D) Fenders starting at the splash flap with the leading edge of the fenders extending forward at least six inches beyond the center of the axle that cover the tops of tires not already covered by the truck, truck tractor, or trailer body.

**P11** (E) Complete enclosures on all vertical sides of the cargo area, including, but not limited to, tailgates.

**P12** (F) Shed boards designed to prevent aggregate materials from being deposited on the vehicle body during top loading.

**P13** (c) Vehicles comprised of full rigid enclosures are exempt only from subparagraphs (C) and (F) of paragraph (2) of subdivision (b).

**P14** (d) For purposes of this section, “aggregate material” means rock fragments, pebbles, sand, dirt, gravel, cobbles, crushed base, asphalt, and other similar materials.

**P15** (e) (1) In addition to subdivisions (a) and (b), a vehicle may not transport any aggregate material upon a highway unless the material is covered.

**P16** (2) Vehicles transporting loads composed entirely of asphalt material are exempt only from the provisions of this section requiring that loads be covered.

**P17** (3) Vehicles transporting loads composed entirely of petroleum coke material are not required to cover their loads if they are loaded using safety procedures, specialized equipment, and a chemical surfactant designed to prevent materials from blowing, spilling, or otherwise escaping from the vehicle.

**P18** (4) Vehicles transporting loads of aggregate materials are not required to cover their loads if the load, where it contacts the sides, front, and back of the cargo container area, remains six inches from the upper edge of the container area, and if the load does not extend, at its peak, above any part of the upper edge of the cargo container area.

**P19** (f) A person who provides a location for vehicles to be loaded with an aggregate material or other material shall provide a location for vehicle operators to comply with this section before entering a highway.

**P20** (1) A person is exempt from the requirements of this subdivision if the location that he or she provides for vehicles to be loaded with the materials described in this subdivision has 100 yards or less between the scale houses where the trucks carrying aggregate material are weighed and the point of egress to a public road.

**P21** (2) A driver of a vehicle loaded with aggregate material leaving locations exempted from the requirements of this subdivision is authorized to operate on public roads only until that driver is able to safely cover the load at a site near the location’s point of egress to the public road.

**P22** Except as provided under paragraph (4) of subdivision (e), an uncovered vehicle described in this paragraph may not operate more than 200 yards from the point of egress to the public road.
-/

/-!
## Doubts

- The (b)(2) equipment rules apply to every vehicle 'used to transport aggregate materials, regardless of the degree to which the vehicle is loaded'. The facts only know the current loadKind. An aggregate truck running empty must be entered as notAggregate, so the (b) equipment duties never apply to it. For example: An empty bottom-dump gravel truck returns from a job on the highway with no splash flaps or center flaps. Under the section the (b)(2) requirements apply to it regardless of load, but with loadKind = notAggregate the facts find it compliant.
- vehicleComplies leaves out (f), but (f)(2) changes its answer. A driver leaving an exempt location (scale house 100 yards or less from egress) is authorized to run uncovered on public roads until able to safely cover near the egress, within 200 yards. vehicleComplies instead applies the (e)(1) cover rule without that allowance. There is also no field for whether the driver has yet been able to safely cover the load near the egress. For example: A gravel truck leaves a small pit whose scale house is 60 yards from the road. The load is uncovered and heaped, and the truck is 150 yards out, heading to the nearby covering site. The section authorizes this, but vehicleComplies returns false.
-/

/-!
## Choices made where the text is open

- P03: "except as provided in paragraph (2)" is unclear. Plainest reading: sealed openings used to empty the load are allowed, and the flag cargoAreaHasHolesOrOpenings means unsealed or other leaks. Holes flag therefore counts as a violation.
- P09: "may extend not more than one inch", "may be not less than 24 inches" are permissive wording; read as requirements (width limit, height at least 24, bottom within 5 inches of pavement).
- P13: full rigid enclosure is exempt only from (C) and (F), so complete enclosures (E) are still required of it, as written.
- P13: the equipment rules are applied when the vehicle is used to transport aggregate or is carrying it now; empty vehicles still count (P04).
- P15-P18: whether the cover rule needs the vehicle on a highway is read from "upon a highway"; the exemptions are read as alternatives, any one removes the duty.
- P17: petroleum coke is treated as covered by (e) only through the exemption; whether it counts as aggregate at all is not decided.
- P21/P22: the 200-yard limit is read as 200 yards or fewer being allowed; the (e)(4) carve-out is already the load-clearance exemption.
- P19: the duty covers "aggregate material or other material"; the header only has one flag for it.
- P08: where the center flap sits (front of or behind the rear axle) is not modelled.
- Fender requirement (P10) where all tire tops are already covered by the body: whether the 6-inch forward extent still applies.
- Openings used to empty the load (P03 "except as provided in paragraph (2)") counted as holes when sealed: depends on how the holes field is set.
-/

/-!
## Points a checker marked as unclear or missing

- P09 phrases the center flap size limits with 'may' ('may extend not more than one inch', 'may be not less than 24 inches'). The code reads them as requirements. That is a fair reading.
- P01 'Except as provided in Subpart I ... related to hay and straw' is modeled as a full exemption from (a) for hay and straw under the federal rules. What the federal rules actually require is outside this section.
- P20 refers to 'the scale houses'. The code denies the exemption when a location has no scale house. That is a fair reading.
- P10 requires fenders only for tire tops 'not already covered by the ... body'. If the body covers every tire, no fender is needed. The code still requires fenderForwardInches >= 6, and no field can say that the body covers all tires.
- P21 applies only while the driver is not yet 'able to safely cover the load at a site near the location's point of egress'. The single reachedSafeCoveringSite field approximates this.
-/

namespace CaliforniaLaw.VEH.S23114

/-- Facts about one vehicle (and the place it was loaded) under VEH 23114. -/
structure Case where
  /-- The vehicle is being driven or moved on a highway (P01). -/
  onHighway : Bool := true
  /-- Hay or straw load governed by Subpart I of 49 CFR 393.100 ff., which displaces subdivision (a) (P01). -/
  hayOrStrawUnderFederalRules : Bool := false
  /-- Some contents or load OTHER than clear water or feathers from live birds is dropping, sifting, leaking, blowing, spilling or escaping, or the vehicle is not so constructed, covered or loaded as to prevent that. If only clear water or live-bird feathers escape, this is false (P01). -/
  nonExemptContentsEscapeOrNotPrevented : Bool := false
  /-- The vehicle is one used to transport aggregate materials, whether or not it is loaded right now (P04: "regardless of the degree to which the vehicle is loaded"). Aggregate = rock fragments, pebbles, sand, dirt, gravel, cobbles, crushed base, asphalt and similar materials (P14). -/
  usedToTransportAggregate : Bool := false
  /-- The vehicle is carrying aggregate material right now on the highway (P15). -/
  carryingAggregateNow : Bool := false
  /-- Aggregate is carried somewhere other than the cargo area (P02). -/
  aggregateCarriedOutsideCargoArea : Bool := false
  /-- The cargo area has holes, cracks or openings through which material may escape (P03). -/
  cargoAreaHasHolesOrOpenings : Bool := false
  /-- All openings used to empty the load (bottom dump release gates, tailgates, etc.) have properly functioning seals (P05). -/
  sealsFunctioning : Bool := false
  /-- Splash flaps are behind every tire or set of tires on the truck, truck tractor and trailer (P06). -/
  splashFlapsEverywhere : Bool := false
  /-- The vehicle is a truck or trailer equipped with bottom dump release gates (P07). -/
  hasBottomDumpGates : Bool := false
  /-- A center flap is installed to the rear of each bottom dump release gate, positioned behind the gate (in front of or behind the rear axle) (P07, P08). -/
  centerFlapInstalledAtGate : Bool := false
  /-- Height of the center flap from bottom edge to top edge, in inches; at least 24 is required (P09). -/
  centerFlapHeightInches : Nat := 0
  /-- Distance in inches from the center flap's bottom edge to the pavement; it must extend to within 5 inches (P09). -/
  centerFlapBottomAbovePavementInches : Nat := 0
  /-- The center flap's width does not exceed one inch beyond the sidewall-to-sidewall span of the inside tires (P09). -/
  centerFlapWidthWithinLimit : Bool := true
  /-- Fenders cover the tops of all tires not already covered by the body, starting at the splash flap (P10). -/
  fendersCoverTires : Bool := false
  /-- Inches the fenders' leading edge extends forward beyond the center of the axle; at least 6 required (P10). -/
  fenderForwardInches : Nat := 0
  /-- Complete enclosures on all vertical sides of the cargo area, including tailgates (P11). -/
  cargoAreaFullyEnclosed : Bool := false
  /-- Shed boards designed to prevent aggregate falling on the vehicle body during top loading are installed (P12). -/
  shedBoardsInstalled : Bool := false
  /-- The vehicle is made up of full rigid enclosures; exempts it only from center flaps (C) and shed boards (F) (P13). -/
  fullRigidEnclosure : Bool := false
  /-- The load of aggregate is covered (P15). -/
  loadCovered : Bool := false
  /-- The load is composed entirely of asphalt material; exempt from the cover requirement only (P16). -/
  loadEntirelyAsphalt : Bool := false
  /-- The load is composed entirely of petroleum coke (P17). -/
  loadEntirelyPetroleumCoke : Bool := false
  /-- The petroleum coke load was loaded using safety procedures, specialized equipment and a chemical surfactant designed to prevent escape (P17). -/
  petcokeSafetyMeasuresUsed : Bool := false
  /-- Smallest distance in inches, where the load contacts the sides, front and back of the cargo container area, between the load and the upper edge of the container; 6 or more satisfies P18. -/
  loadClearanceBelowEdgeInches : Nat := 0
  /-- The load extends at its peak above any part of the upper edge of the cargo container area (P18). -/
  loadAboveContainerEdge : Bool := false
  /-- The vehicle left a loading location that is exempt under P20 (it has a scale house and 100 yards or less between the scale house(s) and the point of egress to a public road) (P20, P21). -/
  leftExemptLoadingLocation : Bool := false
  /-- The driver has reached a site near the point of egress where the load can safely be covered (P21). -/
  reachedSafeCoveringSite : Bool := false
  /-- Yards the vehicle is from the point of egress to the public road (P22). -/
  yardsFromEgress : Nat := 0
  /-- This is about the person who provides a location for loading vehicles with aggregate or other material: they provide a location where operators can comply with this section before entering a highway (P19). -/
  providesComplyingLocation : Bool := true
  /-- The loading location has scale houses where aggregate trucks are weighed. False means the P20 exemption cannot apply (P20). -/
  locationHasScaleHouse : Bool := false
  /-- Yards between the scale houses and the point of egress to a public road (P20); meaningful only if locationHasScaleHouse. -/
  scaleHouseToEgressYards : Nat := 0
  deriving DecidableEq, Repr

/-- 1 if subdivision (a) (P01) is violated: vehicle on highway, not hay/straw under the federal rules, and non-exempt contents escape or are not prevented from escaping; 0 otherwise. -/
-- "(a) Except as provided in Subpart I ... related to hay and straw, a vehicle shall not be
-- driven or moved on any highway unless the vehicle is so constructed, covered, or loaded as
-- to prevent any of its contents or load other than clear water or feathers from live birds
-- from dropping, sifting, leaking, blowing, spilling, or otherwise escaping from the vehicle."
def escapeRuleViolated (c : Case) : Nat :=
  if c.onHighway && !c.hayOrStrawUnderFederalRules && c.nonExemptContentsEscapeOrNotPrevented
  then 1 else 0

-- Helper: the center flap is missing or does not meet the size limits.
-- "(C) Center flaps at a location to the rear of each bottom dump release gate ... shall
-- extend to within five inches of the pavement surface, and may be not less than 24 inches
-- from the bottom edge to the top edge ..."; the width "may extend not more than one inch".
-- The permissive "may" is read as a requirement (see the open points above).
def centerFlapBad (c : Case) : Bool :=
  !c.centerFlapInstalledAtGate || decide (c.centerFlapHeightInches < 24) ||
  decide (c.centerFlapBottomAbovePavementInches > 5) || !c.centerFlapWidthWithinLimit

/-- 1 if the aggregate construction/equipment rules of (b), with exemptions in (c), are violated (aggregate carried outside the cargo area, holes, or missing seals, splash flaps, center flaps (bottom dump gates only), fenders, enclosures, shed boards, or center flap too short/too high above pavement/too wide), for a vehicle used to transport aggregate whether loaded or empty; 0 otherwise. Does not cover covering of loads. -/
-- "(b)(1) Aggregate material shall only be carried in the cargo area of a vehicle. The cargo
-- area shall not contain any holes, cracks, or openings through which that material may
-- escape ..."
-- "(2) Every vehicle used to transport aggregate materials, regardless of the degree to which
-- the vehicle is loaded, shall be equipped with all of the following: (A) Properly functioning
-- seals ... (B) Splash flaps behind every tire ... (C) Center flaps ... as to trucks or trailers
-- equipped with bottom dump release gates. (D) Fenders ... at least six inches beyond the
-- center of the axle ... (E) Complete enclosures on all vertical sides of the cargo area ...
-- (F) Shed boards ..."
-- "(c) Vehicles comprised of full rigid enclosures are exempt only from subparagraphs (C) and
-- (F) of paragraph (2) of subdivision (b)."
-- The "all of the following" is read as and: any one missing item is a violation.
def aggregateEquipmentViolated (c : Case) : Nat :=
  if (c.usedToTransportAggregate || c.carryingAggregateNow) &&
     (c.aggregateCarriedOutsideCargoArea || c.cargoAreaHasHolesOrOpenings ||
      !c.sealsFunctioning || !c.splashFlapsEverywhere ||
      (c.hasBottomDumpGates && !c.fullRigidEnclosure && centerFlapBad c) ||
      !c.fendersCoverTires || decide (c.fenderForwardInches < 6) ||
      !c.cargoAreaFullyEnclosed ||
      (!c.fullRigidEnclosure && !c.shedBoardsInstalled))
  then 1 else 0

/-- 1 if the cover rule of (e) is violated: a vehicle carrying aggregate on a highway with the load not covered and no exemption (entirely asphalt; entirely petroleum coke with safety measures; load 6 inches below edge and not above it; or uncovered operation allowed by (f)(2) when leaving an exempt location, within 200 yards of egress and before reaching a safe covering site); 0 otherwise. -/
-- "(e)(1) ... a vehicle may not transport any aggregate material upon a highway unless the
-- material is covered. (2) Vehicles transporting loads composed entirely of asphalt material
-- are exempt only from the provisions of this section requiring that loads be covered. (3)
-- Vehicles transporting loads composed entirely of petroleum coke material are not required to
-- cover their loads if they are loaded using safety procedures, specialized equipment, and a
-- chemical surfactant ... (4) ... not required to cover their loads if the load, where it
-- contacts the sides, front, and back of the cargo container area, remains six inches from the
-- upper edge ..., and if the load does not extend, at its peak, above any part of the upper
-- edge ..."
-- "(f)(2) ... authorized to operate on public roads only until that driver is able to safely
-- cover the load ... an uncovered vehicle described in this paragraph may not operate more than
-- 200 yards from the point of egress to the public road."
def coverRuleViolated (c : Case) : Nat :=
  if c.onHighway && c.carryingAggregateNow && !c.loadCovered &&
     !c.loadEntirelyAsphalt &&
     !(c.loadEntirelyPetroleumCoke && c.petcokeSafetyMeasuresUsed) &&
     !(decide (c.loadClearanceBelowEdgeInches ≥ 6) && !c.loadAboveContainerEdge) &&
     !(c.leftExemptLoadingLocation && !c.reachedSafeCoveringSite &&
       decide (c.yardsFromEgress ≤ 200))
  then 1 else 0

/-- 1 if the person providing the loading location violates (f)(1): provides no complying location and is not exempt (a scale house exists and is 100 yards or less from egress); 0 otherwise. -/
-- "(f) A person who provides a location for vehicles to be loaded with an aggregate material
-- or other material shall provide a location for vehicle operators to comply with this section
-- before entering a highway. (1) A person is exempt ... if the location ... has 100 yards or
-- less between the scale houses ... and the point of egress to a public road."
def locationDutyViolated (c : Case) : Nat :=
  if !c.providesComplyingLocation &&
     !(c.locationHasScaleHouse && decide (c.scaleHouseToEgressYards ≤ 100))
  then 1 else 0

def goodVeh : Case :=
  { usedToTransportAggregate := true, sealsFunctioning := true, splashFlapsEverywhere := true,
    fendersCoverTires := true, fenderForwardInches := 6, cargoAreaFullyEnclosed := true,
    shedBoardsInstalled := true }

def goodGateVeh : Case :=
  { goodVeh with hasBottomDumpGates := true, centerFlapInstalledAtGate := true,
                 centerFlapHeightInches := 24, centerFlapBottomAbovePavementInches := 5 }

#guard escapeRuleViolated { nonExemptContentsEscapeOrNotPrevented := true } = 1
#guard escapeRuleViolated { nonExemptContentsEscapeOrNotPrevented := true, onHighway := false } = 0
#guard escapeRuleViolated { nonExemptContentsEscapeOrNotPrevented := true, hayOrStrawUnderFederalRules := true } = 0
#guard escapeRuleViolated { } = 0
#guard aggregateEquipmentViolated goodVeh = 0
#guard aggregateEquipmentViolated { goodVeh with fenderForwardInches := 5 } = 1
#guard aggregateEquipmentViolated { goodVeh with sealsFunctioning := false } = 1
#guard aggregateEquipmentViolated { goodVeh with shedBoardsInstalled := false } = 1
#guard aggregateEquipmentViolated { goodVeh with shedBoardsInstalled := false, fullRigidEnclosure := true } = 0
#guard aggregateEquipmentViolated { goodVeh with cargoAreaFullyEnclosed := false, fullRigidEnclosure := true } = 1
#guard aggregateEquipmentViolated { goodVeh with usedToTransportAggregate := false, sealsFunctioning := false } = 0
#guard aggregateEquipmentViolated goodGateVeh = 0
#guard aggregateEquipmentViolated { goodGateVeh with centerFlapHeightInches := 23 } = 1
#guard aggregateEquipmentViolated { goodGateVeh with centerFlapBottomAbovePavementInches := 6 } = 1
#guard aggregateEquipmentViolated { goodGateVeh with centerFlapWidthWithinLimit := false } = 1
#guard aggregateEquipmentViolated { goodGateVeh with centerFlapInstalledAtGate := false, fullRigidEnclosure := true } = 0
#guard aggregateEquipmentViolated { goodVeh with cargoAreaHasHolesOrOpenings := true } = 1
#guard coverRuleViolated { carryingAggregateNow := true } = 1
#guard coverRuleViolated { carryingAggregateNow := true, loadCovered := true } = 0
#guard coverRuleViolated { carryingAggregateNow := true, loadEntirelyAsphalt := true } = 0
#guard coverRuleViolated { carryingAggregateNow := true, loadEntirelyPetroleumCoke := true } = 1
#guard coverRuleViolated { carryingAggregateNow := true, loadEntirelyPetroleumCoke := true, petcokeSafetyMeasuresUsed := true } = 0
#guard coverRuleViolated { carryingAggregateNow := true, loadClearanceBelowEdgeInches := 6 } = 0
#guard coverRuleViolated { carryingAggregateNow := true, loadClearanceBelowEdgeInches := 5 } = 1
#guard coverRuleViolated { carryingAggregateNow := true, loadClearanceBelowEdgeInches := 6, loadAboveContainerEdge := true } = 1
#guard coverRuleViolated { carryingAggregateNow := true, leftExemptLoadingLocation := true, yardsFromEgress := 200 } = 0
#guard coverRuleViolated { carryingAggregateNow := true, leftExemptLoadingLocation := true, yardsFromEgress := 201 } = 1
#guard coverRuleViolated { carryingAggregateNow := true, leftExemptLoadingLocation := true, reachedSafeCoveringSite := true } = 1
#guard locationDutyViolated { } = 0
#guard locationDutyViolated { providesComplyingLocation := false } = 1
#guard locationDutyViolated { providesComplyingLocation := false, locationHasScaleHouse := true, scaleHouseToEgressYards := 100 } = 0
#guard locationDutyViolated { providesComplyingLocation := false, locationHasScaleHouse := true, scaleHouseToEgressYards := 101 } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- load escaping on highway (P01): contents escaping on highway
#guard (escapeRuleViolated {nonExemptContentsEscapeOrNotPrevented := true} == 1)

-- hay under federal rules (P01): except as provided in federal hay and straw rules
#guard (escapeRuleViolated {hayOrStrawUnderFederalRules := true, nonExemptContentsEscapeOrNotPrevented := true} == 0)

-- off highway (P01): rule applies to driving on a highway
#guard (escapeRuleViolated {onHighway := false, nonExemptContentsEscapeOrNotPrevented := true} == 0)

-- fully equipped, no bottom dump (P04 P05 P06 P10 P11 P12): all equipment present; fender exactly 6 inches
#guard (aggregateEquipmentViolated {usedToTransportAggregate := true, sealsFunctioning := true, splashFlapsEverywhere := true, fendersCoverTires := true, fenderForwardInches := 6, cargoAreaFullyEnclosed := true, shedBoardsInstalled := true} == 0)

-- bottom dump, flap 24 in, 5 in above pavement (P07 P09): flap at both limits
#guard (aggregateEquipmentViolated {usedToTransportAggregate := true, sealsFunctioning := true, splashFlapsEverywhere := true, fendersCoverTires := true, fenderForwardInches := 6, cargoAreaFullyEnclosed := true, shedBoardsInstalled := true, hasBottomDumpGates := true, centerFlapInstalledAtGate := true, centerFlapHeightInches := 24, centerFlapBottomAbovePavementInches := 5} == 0)

-- bottom dump, flap 23 in tall (P09): not less than 24 inches
#guard (aggregateEquipmentViolated {usedToTransportAggregate := true, sealsFunctioning := true, splashFlapsEverywhere := true, fendersCoverTires := true, fenderForwardInches := 6, cargoAreaFullyEnclosed := true, shedBoardsInstalled := true, hasBottomDumpGates := true, centerFlapInstalledAtGate := true, centerFlapHeightInches := 23, centerFlapBottomAbovePavementInches := 5} == 1)

-- bottom dump, flap 6 in above pavement (P09): must extend to within five inches of pavement
#guard (aggregateEquipmentViolated {usedToTransportAggregate := true, sealsFunctioning := true, splashFlapsEverywhere := true, fendersCoverTires := true, fenderForwardInches := 6, cargoAreaFullyEnclosed := true, shedBoardsInstalled := true, hasBottomDumpGates := true, centerFlapInstalledAtGate := true, centerFlapHeightInches := 24, centerFlapBottomAbovePavementInches := 6} == 1)

-- fender 5 inches forward (P10): at least six inches beyond axle center
#guard (aggregateEquipmentViolated {usedToTransportAggregate := true, sealsFunctioning := true, splashFlapsEverywhere := true, fendersCoverTires := true, fenderForwardInches := 5, cargoAreaFullyEnclosed := true, shedBoardsInstalled := true} == 1)

-- full rigid enclosure, no center flap no shed boards (P13): exempt from (C) and (F)
#guard (aggregateEquipmentViolated {usedToTransportAggregate := true, sealsFunctioning := true, splashFlapsEverywhere := true, fendersCoverTires := true, fenderForwardInches := 6, cargoAreaFullyEnclosed := true, shedBoardsInstalled := false, hasBottomDumpGates := true, fullRigidEnclosure := true} == 0)

-- full rigid enclosure, bad seals (P05 P13): exempt only from (C) and (F), not seals
#guard (aggregateEquipmentViolated {usedToTransportAggregate := true, sealsFunctioning := false, splashFlapsEverywhere := true, fendersCoverTires := true, fenderForwardInches := 6, cargoAreaFullyEnclosed := true, fullRigidEnclosure := true} == 1)

-- holes in cargo area (P03): cargo area shall not contain holes
#guard (aggregateEquipmentViolated {usedToTransportAggregate := true, sealsFunctioning := true, splashFlapsEverywhere := true, fendersCoverTires := true, fenderForwardInches := 6, cargoAreaFullyEnclosed := true, shedBoardsInstalled := true, cargoAreaHasHolesOrOpenings := true} == 1)

-- uncovered aggregate, no exemption (P15): aggregate must be covered
#guard (coverRuleViolated {carryingAggregateNow := true} == 1)

-- entirely asphalt uncovered (P16): asphalt exempt from cover
#guard (coverRuleViolated {carryingAggregateNow := true, loadEntirelyAsphalt := true} == 0)

-- petroleum coke with safety measures (P17): petcoke with surfactant etc. need not be covered
#guard (coverRuleViolated {carryingAggregateNow := true, loadEntirelyPetroleumCoke := true, petcokeSafetyMeasuresUsed := true} == 0)

-- petroleum coke without safety measures (P17): exemption requires the safety measures
#guard (coverRuleViolated {carryingAggregateNow := true, loadEntirelyPetroleumCoke := true, petcokeSafetyMeasuresUsed := false} == 1)

-- clearance exactly 6 inches (P18): remains six inches from edge
#guard (coverRuleViolated {carryingAggregateNow := true, loadClearanceBelowEdgeInches := 6} == 0)

-- clearance 5 inches (P18): less than six inches
#guard (coverRuleViolated {carryingAggregateNow := true, loadClearanceBelowEdgeInches := 5} == 1)

-- clearance 6 but peak above edge (P18): both conditions required
#guard (coverRuleViolated {carryingAggregateNow := true, loadClearanceBelowEdgeInches := 6, loadAboveContainerEdge := true} == 1)

-- exempt location, 200 yards (P21 P22): may not operate more than 200 yards; 200 is allowed
#guard (coverRuleViolated {carryingAggregateNow := true, leftExemptLoadingLocation := true, yardsFromEgress := 200} == 0)

-- exempt location, 201 yards (P22): more than 200 yards
#guard (coverRuleViolated {carryingAggregateNow := true, leftExemptLoadingLocation := true, yardsFromEgress := 201} == 1)

-- location provides complying site (P19): duty met
#guard (locationDutyViolated {providesComplyingLocation := true} == 0)

-- no complying site, no scale house (P19 P20): not exempt
#guard (locationDutyViolated {providesComplyingLocation := false, locationHasScaleHouse := false} == 1)

-- scale house 100 yards (P20): 100 yards or less exempt
#guard (locationDutyViolated {providesComplyingLocation := false, locationHasScaleHouse := true, scaleHouseToEgressYards := 100} == 0)

-- scale house 101 yards (P20): over 100 yards not exempt
#guard (locationDutyViolated {providesComplyingLocation := false, locationHasScaleHouse := true, scaleHouseToEgressYards := 101} == 1)

end CaliforniaLaw.VEH.S23114
