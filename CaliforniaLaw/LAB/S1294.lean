/-!
# Labor Code § 1294

Status: **passed**

## The law

Stats. 1994, Ch. 1175, Sec. 8 (AB 1900, 1993-94 session). In force from 1995-01-01.

**P01** No minor under the age of 16 years shall be employed or permitted to work in any capacity:

**P02** (a) Upon any railroad, whether steam, electric, or hydraulic.

**P03** (b) Upon any vessel or boat engaged in navigation or commerce within the jurisdiction of this state.

**P04** (c) In, about, or in connection with any processes in which dangerous or poisonous acids are used, in the manufacture or packing of paints, colors, white or red lead, or in soldering.

**P05** (d) In occupations causing dust in injurious quantities, in the manufacture or use of dangerous or poisonous dyes, in the manufacture or preparation of compositions with dangerous or poisonous gases, or in the manufacture or use of compositions of lye in which the quantity thereof is injurious to health.

**P06** (e) On scaffolding, in heavy work in the building trades, in any tunnel or excavation, or in, about or in connection with any mine, coal breaker, coke oven or quarry.

**P07** (f) In assorting, manufacturing or packing tobacco.

**P08** (g) Operating any automobile, motorcar, or truck.

**P09** (h) In any occupation dangerous to the life or limb, or injurious to the health or morals of the minor.
-/

/-!
## Choices made where the text is open

- (c) lists "processes in which dangerous or poisonous acids are used, in the manufacture or packing of paints, colors, white or red lead, or in soldering". I read the three as separate alternatives (acids processes, paint/lead manufacture or packing, soldering). It could be read as acid processes only within paint/lead manufacture.
- (h) "dangerous to the life or limb, or injurious to the health or morals": read as any one of these suffices. Whether an occupation is dangerous or injurious is a question of fact for a decision-maker.
- "Under the age of 16" is read as ageYears < 16, so a 16-year-old is not covered.
- Under (d) and (e) the words "dangerous", "injurious quantities" and "heavy work" are left to the facts given in the case.
-/

/-!
## Points a checker marked as unclear or missing

- whether the P09 catch-all is met is a question of fact. The code takes it as two Booleans supplied by the user, which is a fair reading.
-/

namespace CaliforniaLaw.LAB.S1294

/-- One minor's work situation under LAB 1294 (all pieces P01-P09). -/
structure Case where
  /-- Age of the minor in whole years (P01). -/
  ageYears : Nat := 0
  /-- The minor is employed or permitted to work in the activity described by the other fields (P01). -/
  employedOrPermitted : Bool := false
  /-- Work upon any railroad, steam, electric, or hydraulic (P02). -/
  onRailroad : Bool := false
  /-- Work upon any vessel or boat engaged in navigation or commerce within the state's jurisdiction (P03). -/
  onVesselInNavigationOrCommerce : Bool := false
  /-- Work in, about, or in connection with processes using dangerous or poisonous acids (P04). -/
  dangerousAcidProcesses : Bool := false
  /-- Work in the manufacture or packing of paints, colors, white or red lead (P04). -/
  paintsColorsLeadManufactureOrPacking : Bool := false
  /-- Work in soldering (P04). -/
  soldering : Bool := false
  /-- Work in occupations causing dust in injurious quantities (P05). -/
  injuriousDustOccupation : Bool := false
  /-- Work in manufacture or use of dangerous or poisonous dyes (P05). -/
  dangerousDyes : Bool := false
  /-- Work in manufacture or preparation of compositions with dangerous or poisonous gases (P05). -/
  dangerousGasCompositions : Bool := false
  /-- Work in manufacture or use of lye compositions where the quantity is injurious to health (P05). -/
  injuriousLyeCompositions : Bool := false
  /-- Work on scaffolding (P06). -/
  onScaffolding : Bool := false
  /-- Work in heavy work in the building trades (P06). -/
  heavyBuildingTradesWork : Bool := false
  /-- Work in any tunnel or excavation (P06). -/
  inTunnelOrExcavation : Bool := false
  /-- Work in, about, or in connection with any mine, coal breaker, coke oven or quarry (P06). -/
  mineCoalBreakerCokeOvenOrQuarry : Bool := false
  /-- Work in assorting, manufacturing or packing tobacco (P07). -/
  tobaccoWork : Bool := false
  /-- Work operating any automobile, motorcar, or truck (P08). -/
  operatingMotorVehicle : Bool := false
  /-- The occupation is dangerous to the life or limb of the minor (P09). One yes/no; a question of fact for a decision-maker. -/
  dangerousToLifeOrLimb : Bool := false
  /-- The occupation is injurious to the health or morals of the minor (P09). One yes/no. -/
  injuriousToHealthOrMorals : Bool := false
  deriving DecidableEq, Repr

/-- True if the minor's work is forbidden by LAB 1294: the minor is under 16 and employed or permitted to work in any listed category (a)-(h). Does NOT cover other sections, penalties, or work permits. -/
/- "No minor under the age of 16 years shall be employed or permitted to work in any capacity: (a) Upon any railroad ...
   (b) Upon any vessel or boat ... (c) In, about, or in connection with any processes in which dangerous or poisonous acids are used,
   in the manufacture or packing of paints, colors, white or red lead, or in soldering. (d) ... dust ... dyes ... gases ... lye ...
   (e) On scaffolding, in heavy work in the building trades, in any tunnel or excavation, or ... mine, coal breaker, coke oven or quarry.
   (f) tobacco. (g) Operating any automobile, motorcar, or truck. (h) In any occupation dangerous to the life or limb, or injurious to the health or morals of the minor."
   Reading: the items within each category are alternatives ("or"); any one suffices. -/
def workProhibited (c : Case) : Bool :=
  c.ageYears < 16 && c.employedOrPermitted &&
  ( c.onRailroad
  || c.onVesselInNavigationOrCommerce
  || c.dangerousAcidProcesses || c.paintsColorsLeadManufactureOrPacking || c.soldering
  || c.injuriousDustOccupation || c.dangerousDyes || c.dangerousGasCompositions || c.injuriousLyeCompositions
  || c.onScaffolding || c.heavyBuildingTradesWork || c.inTunnelOrExcavation || c.mineCoalBreakerCokeOvenOrQuarry
  || c.tobaccoWork
  || c.operatingMotorVehicle
  || c.dangerousToLifeOrLimb || c.injuriousToHealthOrMorals )

#guard workProhibited { ageYears := 15, employedOrPermitted := true, onRailroad := true } = true
#guard workProhibited { ageYears := 16, employedOrPermitted := true, onRailroad := true } = false
#guard workProhibited { ageYears := 14, employedOrPermitted := true, onRailroad := true } = true
#guard workProhibited { ageYears := 15, employedOrPermitted := false, onRailroad := true } = false
#guard workProhibited { ageYears := 15, employedOrPermitted := true } = false
#guard workProhibited { ageYears := 15, employedOrPermitted := true, soldering := true } = true
#guard workProhibited { ageYears := 15, employedOrPermitted := true, operatingMotorVehicle := true } = true
#guard workProhibited { ageYears := 15, employedOrPermitted := true, injuriousToHealthOrMorals := true } = true
#guard workProhibited { ageYears := 0, employedOrPermitted := true, tobaccoWork := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 15 on railroad (P01 P02): under 16, railroad
#guard (workProhibited {ageYears := 15, employedOrPermitted := true, onRailroad := true} == true)

-- 16 on railroad (P01 P02): 16 is not under 16
#guard (workProhibited {ageYears := 16, employedOrPermitted := true, onRailroad := true} == false)

-- 17 driving truck (P01 P08): not under 16
#guard (workProhibited {ageYears := 17, employedOrPermitted := true, operatingMotorVehicle := true} == false)

-- 15 railroad not employed (P01): not employed or permitted
#guard (workProhibited {ageYears := 15, employedOrPermitted := false, onRailroad := true} == false)

-- 15 employed, no category (P01): no listed work
#guard (workProhibited {ageYears := 15, employedOrPermitted := true} == false)

-- vessel (P03): (b)
#guard (workProhibited {ageYears := 14, employedOrPermitted := true, onVesselInNavigationOrCommerce := true} == true)

-- acids (P04): (c)
#guard (workProhibited {ageYears := 14, employedOrPermitted := true, dangerousAcidProcesses := true} == true)

-- paints/lead (P04): (c)
#guard (workProhibited {ageYears := 14, employedOrPermitted := true, paintsColorsLeadManufactureOrPacking := true} == true)

-- soldering (P04): (c)
#guard (workProhibited {ageYears := 14, employedOrPermitted := true, soldering := true} == true)

-- dust (P05): (d)
#guard (workProhibited {ageYears := 14, employedOrPermitted := true, injuriousDustOccupation := true} == true)

-- dyes (P05): (d)
#guard (workProhibited {ageYears := 14, employedOrPermitted := true, dangerousDyes := true} == true)

-- gases (P05): (d)
#guard (workProhibited {ageYears := 14, employedOrPermitted := true, dangerousGasCompositions := true} == true)

-- lye (P05): (d)
#guard (workProhibited {ageYears := 14, employedOrPermitted := true, injuriousLyeCompositions := true} == true)

-- scaffolding (P06): (e)
#guard (workProhibited {ageYears := 13, employedOrPermitted := true, onScaffolding := true} == true)

-- heavy building work (P06): (e)
#guard (workProhibited {ageYears := 13, employedOrPermitted := true, heavyBuildingTradesWork := true} == true)

-- tunnel (P06): (e)
#guard (workProhibited {ageYears := 13, employedOrPermitted := true, inTunnelOrExcavation := true} == true)

-- mine (P06): (e)
#guard (workProhibited {ageYears := 13, employedOrPermitted := true, mineCoalBreakerCokeOvenOrQuarry := true} == true)

-- tobacco (P07): (f)
#guard (workProhibited {ageYears := 15, employedOrPermitted := true, tobaccoWork := true} == true)

-- 15 driving truck (P08): (g)
#guard (workProhibited {ageYears := 15, employedOrPermitted := true, operatingMotorVehicle := true} == true)

-- dangerous to life (P09): (h)
#guard (workProhibited {ageYears := 15, employedOrPermitted := true, dangerousToLifeOrLimb := true} == true)

-- injurious to morals (P09): (h)
#guard (workProhibited {ageYears := 15, employedOrPermitted := true, injuriousToHealthOrMorals := true} == true)

-- 16 with dangerous work (P01 P09): section covers only under 16
#guard (workProhibited {ageYears := 16, employedOrPermitted := true, dangerousToLifeOrLimb := true, injuriousToHealthOrMorals := true, soldering := true} == false)

end CaliforniaLaw.LAB.S1294
