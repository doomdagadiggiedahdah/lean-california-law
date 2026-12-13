/-!
# Labor Code § 1293

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** No minor under the age of sixteen years shall be employed, or permitted, to work in any capacity in operating or assisting in operating any of the following machines:

**P02** (a) Circular or band saws; wood shapers; wood-jointers; planers; sandpaper or wood-polishing machinery; wood turning or boring machinery.

**P03** (b) Picker machines or machines used in picking wool, cotton, hair, or other material; carding machines; leather-burnishing machines; laundry machinery.

**P04** (c) Printing-presses of all kinds; boring or drill presses; stamping machines used in sheet-metal and tinware, in paper and leather manufacturing, or in washer and nut factories; metal or paper-cutting machines; paper-lace machines.

**P05** (d) Corner-staying machines in paper-box factories; corrugating rolls, such as are used in corrugated paper, roofing or washboard factories.

**P06** (e) Dough brakes or cracker machinery of any description.

**P07** (f) Wire or iron straightening or drawing machinery; rolling-mill machinery; power punches or shears; washing, grinding or mixing machinery; calendar rolls in paper and rubber manufacturing; steam-boilers; in proximity to any hazardous or unguarded belts, machinery or gearing.
-/

/-!
## Choices made where the text is open

- The last item in (f), "in proximity to any hazardous or unguarded belts, machinery or gearing", follows a list of machines under "operating or assisting in operating". Is it a separate ban on working near such hazards, or does it only qualify steam-boilers? I treat it as a standalone ban, as the header's separate fact suggests.
- Some machines carry qualifiers (stamping machines only in certain industries, corner-staying machines only in paper-box factories, calendar rolls only in paper and rubber manufacturing). The header has no industry fact, so I treat the machine category as already meeting its qualifier.
- Two-part items such as "picker machines or machines used in picking wool, cotton, hair, or other material" are taken as one category.
-/

/-!
## Points a checker marked as unclear or missing

- The 'in proximity to any hazardous or unguarded belts, machinery or gearing' item is not grammatically a machine operation. The code treats it as an independent prohibition, which is a fair reading.
-/

namespace CaliforniaLaw.LAB.S1293

/-- Machine categories listed in the section (P02-P07). -/
inductive Machine where
  /-- Circular or band saws (P02). -/
  | circularOrBandSaw
  /-- Wood shapers (P02). -/
  | woodShaper
  /-- Wood-jointers (P02). -/
  | woodJointer
  /-- Planers (P02). -/
  | planer
  /-- Sandpaper or wood-polishing machinery (P02). -/
  | sandpaperOrPolishing
  /-- Wood turning or boring machinery (P02). -/
  | woodTurningOrBoring
  /-- Picker machines or machines for picking wool, cotton, hair or other material (P03). -/
  | pickerMachine
  /-- Carding machines (P03). -/
  | cardingMachine
  /-- Leather-burnishing machines (P03). -/
  | leatherBurnishing
  /-- Laundry machinery (P03). -/
  | laundryMachinery
  /-- Printing-presses of all kinds (P04). -/
  | printingPress
  /-- Boring or drill presses (P04). -/
  | boringOrDrillPress
  /-- Stamping machines in sheet-metal/tinware, paper and leather manufacturing, or washer and nut factories (P04). -/
  | stampingMachine
  /-- Metal or paper-cutting machines (P04). -/
  | metalOrPaperCutting
  /-- Paper-lace machines (P04). -/
  | paperLace
  /-- Corner-staying machines in paper-box factories (P05). -/
  | cornerStaying
  /-- Corrugating rolls (corrugated paper, roofing, washboard factories) (P05). -/
  | corrugatingRolls
  /-- Dough brakes or cracker machinery of any description (P06). -/
  | doughOrCracker
  /-- Wire or iron straightening or drawing machinery (P07). -/
  | wireOrIronMachinery
  /-- Rolling-mill machinery (P07). -/
  | rollingMill
  /-- Power punches or shears (P07). -/
  | powerPunchOrShears
  /-- Washing, grinding or mixing machinery (P07). -/
  | washingGrindingMixing
  /-- Calendar rolls in paper and rubber manufacturing (P07). -/
  | calendarRolls
  /-- Steam-boilers (P07). -/
  | steamBoiler
  /-- Any machine not listed. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one minor's work. -/
structure Case where
  /-- Age of the minor in whole years (P01). -/
  ageYears : Nat := 0
  /-- The machine the minor works with (P02-P07). -/
  machine : Machine := Machine.other
  /-- True if the minor is employed or permitted to work in any capacity operating or assisting in operating that machine (P01). -/
  worksOperatingOrAssisting : Bool := false
  /-- True if the minor is employed or permitted to work in proximity to any hazardous or unguarded belts, machinery or gearing (P07, last item). -/
  workInProximityToHazardous : Bool := false
  deriving DecidableEq, Repr

-- Law (P02-P07): the listed machines. Every machine constructor except `other` is listed.
def isListedMachine (m : Machine) : Bool :=
  match m with
  | Machine.other => false
  | _ => true

/-- True if the section prohibits this work for the minor. Does NOT cover penalties or other laws. -/
-- Law (P01): "No minor under the age of sixteen years shall be employed, or permitted, to work in any capacity in
-- operating or assisting in operating any of the following machines: ..."
-- Law (P07, last item): "in proximity to any hazardous or unguarded belts, machinery or gearing."
-- Plainest reading: the proximity item is a separate alternative that prohibits on its own (see the open points above).
def isProhibited (c : Case) : Bool :=
  decide (c.ageYears < 16) &&
    ((isListedMachine c.machine && c.worksOperatingOrAssisting) || c.workInProximityToHazardous)

#guard isProhibited { ageYears := 15, machine := Machine.circularOrBandSaw, worksOperatingOrAssisting := true } = true
#guard isProhibited { ageYears := 16, machine := Machine.circularOrBandSaw, worksOperatingOrAssisting := true } = false
#guard isProhibited { ageYears := 17, machine := Machine.circularOrBandSaw, worksOperatingOrAssisting := true } = false
#guard isProhibited { ageYears := 15, machine := Machine.other, worksOperatingOrAssisting := true } = false
#guard isProhibited { ageYears := 15, machine := Machine.steamBoiler, worksOperatingOrAssisting := false } = false
#guard isProhibited { ageYears := 15, workInProximityToHazardous := true } = true
#guard isProhibited { ageYears := 16, workInProximityToHazardous := true } = false
#guard isProhibited { ageYears := 10, machine := Machine.doughOrCracker, worksOperatingOrAssisting := true } = true
#guard isProhibited { ageYears := 15, machine := Machine.printingPress, worksOperatingOrAssisting := true } = true
#guard isProhibited { ageYears := 15 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 15, circular saw (P01 P02): under sixteen operating listed machine
#guard (isProhibited {ageYears := 15, machine := Machine.circularOrBandSaw, worksOperatingOrAssisting := true} == true)

-- 16, circular saw (P01 P02): not under sixteen
#guard (isProhibited {ageYears := 16, machine := Machine.circularOrBandSaw, worksOperatingOrAssisting := true} == false)

-- 17, rolling mill (P01 P07): over sixteen
#guard (isProhibited {ageYears := 17, machine := Machine.rollingMill, worksOperatingOrAssisting := true} == false)

-- 14, printing press (P01 P04): listed machine
#guard (isProhibited {ageYears := 14, machine := Machine.printingPress, worksOperatingOrAssisting := true} == true)

-- 15, unlisted machine (P01): not a listed machine
#guard (isProhibited {ageYears := 15, machine := Machine.other, worksOperatingOrAssisting := true} == false)

-- 15, steam boiler, not operating (P01 P07): not operating or assisting
#guard (isProhibited {ageYears := 15, machine := Machine.steamBoiler, worksOperatingOrAssisting := false} == false)

-- 15, cracker machinery (P01 P06): listed (e)
#guard (isProhibited {ageYears := 15, machine := Machine.doughOrCracker, worksOperatingOrAssisting := true} == true)

-- 15, laundry machinery (P01 P03): listed (b)
#guard (isProhibited {ageYears := 15, machine := Machine.laundryMachinery, worksOperatingOrAssisting := true} == true)

-- 15, calendar rolls (P01 P07): listed (f)
#guard (isProhibited {ageYears := 15, machine := Machine.calendarRolls, worksOperatingOrAssisting := true} == true)

-- 15, corner-staying (P01 P05): listed (d)
#guard (isProhibited {ageYears := 15, machine := Machine.cornerStaying, worksOperatingOrAssisting := true} == true)

-- 15, wood shaper (P01 P02): listed (a)
#guard (isProhibited {ageYears := 15, machine := Machine.woodShaper, worksOperatingOrAssisting := true} == true)

-- 15, proximity to hazardous belts (P01 P07): (f) includes work in proximity to hazardous or unguarded belts
#guard (isProhibited {ageYears := 15, machine := Machine.other, workInProximityToHazardous := true} == true)

-- 16, proximity to hazardous belts (P01 P07): not under sixteen
#guard (isProhibited {ageYears := 16, machine := Machine.other, workInProximityToHazardous := true} == false)

-- 15, power shears (P01 P07): listed (f)
#guard (isProhibited {ageYears := 15, machine := Machine.powerPunchOrShears, worksOperatingOrAssisting := true} == true)

-- 16, picker machine (P01 P03): not under sixteen
#guard (isProhibited {ageYears := 16, machine := Machine.pickerMachine, worksOperatingOrAssisting := true} == false)

-- 15, nothing (P01): no listed work
#guard (isProhibited {ageYears := 15} == false)

end CaliforniaLaw.LAB.S1293
