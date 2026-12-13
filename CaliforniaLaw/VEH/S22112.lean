/-!
# Vehicle Code § 22112

Status: **passed**

## The law

Stats. 2012, Ch. 769, Sec. 35 (AB 2679, 2011-12 session). In force from 2013-01-01.

**P01** (a) On approach to a schoolbus stop where pupils are loading or unloading from a schoolbus, the schoolbus driver shall activate an approved amber warning light system, if the schoolbus is so equipped, beginning 200 feet before the schoolbus stop.

**P02** The schoolbus driver shall deactivate the amber warning light system after reaching the schoolbus stop.

**P03** The schoolbus driver shall operate the flashing red light
signal system and stop signal arm, as required on the schoolbus, at all times when the schoolbus is stopped for the purpose of loading or unloading pupils.

**P04** The flashing red light signal system, amber warning lights system, and stop signal arm shall not be operated at any place where traffic is controlled by a traffic officer or at any location identified in subdivision (e) of this section.

**P05** The schoolbus flashing red light signal system, amber warning lights system, and stop signal arm shall not be operated at any other time.

**P06** (b) The schoolbus driver shall stop to load or unload pupils only at a schoolbus stop designated for pupils by the school district superintendent or the head or principal of a private school, or authorized by any of those individuals for school activity trips.

**P07** (c) When a schoolbus is stopped on a highway or private road for the purpose of loading or unloading
pupils, at a location where traffic is not controlled by a traffic officer, the driver shall, before opening the door, ensure that the flashing red light signal system and stop signal arm are activated, and that it is safe to enter or exit the schoolbus.

**P08** (d) When a schoolbus is stopped on a highway or private road for the purpose of loading or unloading pupils, at a location where traffic is not controlled by a traffic officer or official traffic control signal, the schoolbus driver shall do all of the following:

**P09** (1) Escort all pupils in prekindergarten, kindergarten, or any of grades 1 to 8, inclusive, who need to cross the highway or private road upon which the schoolbus is stopped.

**P10** The driver shall use an approved hand-held “STOP” sign while escorting all pupils.

**P11** (2) Require all pupils who need to cross the
highway or private road upon which the schoolbus is stopped to walk in front of the bus as they cross.

**P12** (3) Ensure that all pupils who need to cross the highway or private road upon which the schoolbus is stopped have crossed safely, and that all other pupils and pedestrians are a safe distance from the schoolbus before setting the schoolbus in motion.

**P13** (e) Except at a location where pupils are loading or unloading from a schoolbus and must cross a highway or private road upon which the schoolbus is stopped, the schoolbus driver may not activate the amber warning light system, the flashing red light signal system and stop signal arm at any of the following locations:

**P14** (1) Schoolbus loading zones on or adjacent to school grounds or during an activity trip, if the schoolbus is lawfully stopped or parked.

**P15** (2) Where the schoolbus is disabled due to mechanical breakdown.

**P16** The driver of a relief bus that arrives at the scene to transport pupils from the disabled schoolbus shall not activate the amber warning light system, the flashing red light system, and stop signal arm.

**P17** (3) Where a pupil requires physical assistance from the driver or authorized attendant to board or leave the schoolbus and providing the assistance extends the length of time the schoolbus is stopped beyond the time required to load or unload a pupil that does not require physical assistance.

**P18** (4) Where the roadway surface on which the bus is stopped is partially or completely covered by snow or ice and requiring traffic to stop would pose a safety hazard as determined by the schoolbus motor carrier.

**P19** (5) On a state highway with a posted speed limit of 55 miles per hour or higher where the schoolbus is completely off the main traveled portion of the highway.

**P20** (6) Any location determined by a school district or a private school, with the approval of the Department of the California Highway Patrol, to present a traffic or safety hazard.

**P21** (f) Notwithstanding subdivisions (a) to (d), inclusive, the Department of the California Highway Patrol may require the activation of an approved flashing amber warning light system, if the schoolbus is so equipped, or the flashing red light signal system and stop signal arm, as required on the schoolbus, at any location where the department determines that the activation is necessary for the safety of school pupils loading or unloading from a schoolbus.
-/

/-!
## Choices made where the text is open

- Does a CHP requirement under (f) override the ban at officer-controlled places in P04? I assumed yes ("notwithstanding (a) to (d)"), since P04 is in (a).
- Does the CHP requirement apply to the amber system only during the 200-foot approach? I assumed yes.
- Amber window: I read "beginning 200 feet before" as on at exactly 200 feet, and off once the stop is reached (0 feet).
- Does the (e) exception for pupils who must cross lift all six listed locations, including the relief bus in (e)(2)? I assumed yes.
- P13 lists "amber, red and stop arm" together; I treated the ban as applying to each system separately.
- Header gap: no field for whether the stop is a designated stop (P06), for door-opening safety (P07), or for the walk-in-front and safe-crossing duties (P11, P12). These are not modelled.
- Header gap: is the 55 mph limit a "posted limit" only, and does the header's single boolean for (e)(5) cover "state highway"? Taken as given.
- CHP requires activation (P21) at a location listed in subdivision (e): (f) overrides only subdivisions (a) to (d), not (e).
- CHP requirement and the amber system: (f) lets CHP require "the amber ... or the flashing red" system, so which one is required is not fixed.
- Amber rule for a bus not equipped with an amber system.
- Bus stopped to load or unload not on a highway or private road (onHighwayOrPrivateRoad false), for the escort duty and red system.
-/

/-!
## Points a checker marked as unclear or missing

- P21 says 'Notwithstanding subdivisions (a) to (d)', not (e). The code lets a CHP requirement override (e) locations too; 'at any location' makes this a fair reading.
- P16 (relief bus shall not activate) is phrased as a flat prohibition, but it sits inside (e)(2), so the code applies the (e) 'must cross' exception to it as well. Fair reading.
- P21 says 'Notwithstanding subdivisions (a) to (d)' and does not name (e). The code lets a CHP requirement override both the (a) traffic-officer ban and the (e) location ban. Lifting the (e) ban is a fair reading of 'may require activation ... at any location', but the text does not say so directly.
- P16 (relief bus) is merged with P15 into one flag, so the P13 crossing exception also applies to the relief bus. That is a fair reading, since P16 sits under item (2) of (e).
- P06 (stops only at designated or authorized stops), P07 (door-opening precondition), P10 (STOP sign), P11 (walk in front) and P12 (check before moving) are not modelled as outputs. The modelled outputs (red system, amber, escort) do not depend on them.
- P18, P19 and P20 are each collapsed into one Bool, so the facts cannot express the parts separately (snow/ice without a carrier hazard finding; a 55 mph limit but not fully off the road; a school finding without CHP approval). The answers are correct as long as the caller sets each flag only when all its parts hold.
-/

namespace CaliforniaLaw.VEH.S22112

/-- Pupil level (P09). -/
inductive PupilLevel where
  /-- Prekindergarten. -/
  | preK
  /-- Kindergarten. -/
  | kindergarten
  /-- Grades 1 to 8 inclusive. -/
  | grade1to8
  /-- Grade 9 or higher. -/
  | higher
  deriving DecidableEq, Repr

/-- What the driver must do with the lights. -/
inductive LightRule where
  /-- Must operate the system. -/
  | mustOperate
  /-- Must not operate the system. -/
  | mustNotOperate
  deriving DecidableEq, Repr

/-- One schoolbus at one place (VEH 22112). -/
structure Case where
  /-- The bus is stopped for the purpose of loading or unloading pupils (P03). -/
  stoppedToLoadOrUnload : Bool := false
  /-- The bus is stopped on a highway or private road (P07, P08). -/
  onHighwayOrPrivateRoad : Bool := true
  /-- Traffic at the location is controlled by a traffic officer (P04, P07). -/
  trafficOfficerControl : Bool := false
  /-- Traffic at the location is controlled by an official traffic control signal (P08). -/
  officialSignalControl : Bool := false
  /-- Pupils loading or unloading must cross the highway or private road on which the bus is stopped (P13). -/
  pupilsMustCross : Bool := false
  /-- Location is a schoolbus loading zone on or adjacent to school grounds or during an activity trip,
  bus lawfully stopped or parked (P14). -/
  atLoadingZone : Bool := false
  /-- Bus is disabled by mechanical breakdown, or this is the relief bus at the scene (P15, P16). -/
  disabledOrReliefBus : Bool := false
  /-- A pupil needs physical assistance and giving it extends the stop beyond normal time (P17). -/
  physicalAssistanceExtendsStop : Bool := false
  /-- Road surface is partly or completely covered by snow or ice and requiring traffic to stop would
  pose a safety hazard as determined by the schoolbus motor carrier (P18). -/
  snowOrIceHazard : Bool := false
  /-- On a state highway with posted limit of 55 mph or higher and the bus is completely off the main
  traveled portion (P19). -/
  fastStateHighwayOffRoad : Bool := false
  /-- A school district or private school, with California Highway Patrol approval, has determined the
  location presents a traffic or safety hazard (P20). -/
  designatedHazardLocation : Bool := false
  /-- The California Highway Patrol requires activation at this location for pupil safety (P21). -/
  chpRequiresActivation : Bool := false
  /-- Bus is equipped with an amber warning light system (P01). -/
  hasAmberSystem : Bool := true
  /-- Bus is approaching a stop where pupils are loading or unloading (P01). -/
  approachingStop : Bool := false
  /-- Distance in feet before reaching the bus stop (P01); 0 if the bus has reached the stop. -/
  feetBeforeStop : Nat := 0
  /-- Level of a pupil who needs to cross the road (P09). -/
  pupilLevel : PupilLevel := PupilLevel.higher
  deriving DecidableEq, Repr

/- Helper. P14-P20, the locations "identified in subdivision (e)":
   loading zone; disabled bus or relief bus; physical assistance extending the stop; snow or ice
   hazard; state highway 55 mph+ and bus off the main traveled portion; designated hazard location. -/
def eLocation (c : Case) : Bool :=
  c.atLoadingZone || c.disabledOrReliefBus || c.physicalAssistanceExtendsStop
    || c.snowOrIceHazard || c.fastStateHighwayOffRoad || c.designatedHazardLocation

/- Helper. P04: "shall not be operated at any place where traffic is controlled by a traffic officer
   or at any location identified in subdivision (e)". P13: "Except at a location where pupils are
   loading or unloading from a schoolbus and must cross a highway or private road ..., the schoolbus
   driver may not activate [the systems] at any of the following locations". So the (e) ban does not
   apply where pupils must cross (plainest reading; see the open points above). The officer ban always applies.
   P21: the CHP may require activation "notwithstanding" (a) to (d); modelled as lifting the bans. -/
def lightsBanned (c : Case) : Bool :=
  !c.chpRequiresActivation && (c.trafficOfficerControl || (!c.pupilsMustCross && eLocation c))

/-- Whether the driver must operate or must not operate the flashing red light signal system and stop
signal arm in this situation. Does NOT cover the amber lights, door opening or escort duties. -/
/- P03: "The schoolbus driver shall operate the flashing red light signal system and stop signal arm
   ... at all times when the schoolbus is stopped for the purpose of loading or unloading pupils."
   P04: not operated at traffic-officer or (e) locations. P05: "shall not be operated at any other
   time." P21: CHP may require activation at a location. -/
def redSystemRule (c : Case) : LightRule :=
  if c.stoppedToLoadOrUnload && !lightsBanned c then LightRule.mustOperate
  else LightRule.mustNotOperate

/-- Whether the amber warning light system must be on (`mustOperate`) or off (`mustNotOperate`) at this
point of the approach. Does NOT cover the red system. -/
/- P01: "On approach to a schoolbus stop where pupils are loading or unloading ..., the schoolbus
   driver shall activate an approved amber warning light system, if the schoolbus is so equipped,
   beginning 200 feet before the schoolbus stop." P02: "shall deactivate ... after reaching the
   schoolbus stop." Exactly 200 feet counts as "beginning 200 feet before". P05: not operated at any
   other time (so more than 200 feet away or at the stop: off). -/
def amberRule (c : Case) : LightRule :=
  if c.approachingStop && c.hasAmberSystem && decide (0 < c.feetBeforeStop)
      && decide (c.feetBeforeStop ≤ 200) && !lightsBanned c then LightRule.mustOperate
  else LightRule.mustNotOperate

/-- 1 if the driver must escort this pupil across the road using an approved hand-held STOP sign
(subdivision (d)(1)), else 0. -/
/- P08: "stopped on a highway or private road for the purpose of loading or unloading pupils, at a
   location where traffic is not controlled by a traffic officer or official traffic control signal"
   P09: "Escort all pupils in prekindergarten, kindergarten, or any of grades 1 to 8, inclusive, who
   need to cross the highway or private road". P10: "use an approved hand-held STOP sign". -/
def mustEscortPupil (c : Case) : Nat :=
  if c.stoppedToLoadOrUnload && c.onHighwayOrPrivateRoad && !c.trafficOfficerControl
      && !c.officialSignalControl && c.pupilsMustCross
      && (c.pupilLevel != PupilLevel.higher) then 1
  else 0

#guard redSystemRule ({ stoppedToLoadOrUnload := true } : Case) = LightRule.mustOperate
#guard redSystemRule ({} : Case) = LightRule.mustNotOperate
#guard redSystemRule ({ stoppedToLoadOrUnload := true, trafficOfficerControl := true } : Case) = LightRule.mustNotOperate
#guard redSystemRule ({ stoppedToLoadOrUnload := true, atLoadingZone := true } : Case) = LightRule.mustNotOperate
#guard redSystemRule ({ stoppedToLoadOrUnload := true, atLoadingZone := true, pupilsMustCross := true } : Case) = LightRule.mustOperate
#guard redSystemRule ({ stoppedToLoadOrUnload := true, snowOrIceHazard := true, chpRequiresActivation := true } : Case) = LightRule.mustOperate
#guard amberRule ({ approachingStop := true, feetBeforeStop := 200 } : Case) = LightRule.mustOperate
#guard amberRule ({ approachingStop := true, feetBeforeStop := 201 } : Case) = LightRule.mustNotOperate
#guard amberRule ({ approachingStop := true, feetBeforeStop := 1 } : Case) = LightRule.mustOperate
#guard amberRule ({ approachingStop := true, feetBeforeStop := 0 } : Case) = LightRule.mustNotOperate
#guard amberRule ({ approachingStop := true, feetBeforeStop := 100, hasAmberSystem := false } : Case) = LightRule.mustNotOperate
#guard amberRule ({ approachingStop := true, feetBeforeStop := 100, trafficOfficerControl := true } : Case) = LightRule.mustNotOperate
#guard mustEscortPupil ({ stoppedToLoadOrUnload := true, pupilsMustCross := true, pupilLevel := PupilLevel.grade1to8 } : Case) = 1
#guard mustEscortPupil ({ stoppedToLoadOrUnload := true, pupilsMustCross := true, pupilLevel := PupilLevel.preK } : Case) = 1
#guard mustEscortPupil ({ stoppedToLoadOrUnload := true, pupilsMustCross := true, pupilLevel := PupilLevel.higher } : Case) = 0
#guard mustEscortPupil ({ stoppedToLoadOrUnload := true, pupilsMustCross := true, officialSignalControl := true, pupilLevel := PupilLevel.kindergarten } : Case) = 0
#guard mustEscortPupil ({ stoppedToLoadOrUnload := true, pupilsMustCross := false, pupilLevel := PupilLevel.kindergarten } : Case) = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- red: stopped to load, ordinary location (P03): must operate red lights and stop arm when stopped to load or unload
#guard (redSystemRule {stoppedToLoadOrUnload := true} == LightRule.mustOperate)

-- red: not stopped to load (P05): shall not be operated at any other time
#guard (redSystemRule {} == LightRule.mustNotOperate)

-- red: traffic officer controls (P04): not operated where traffic controlled by a traffic officer
#guard (redSystemRule {stoppedToLoadOrUnload := true, trafficOfficerControl := true} == LightRule.mustNotOperate)

-- red: official signal only (P03 P04): P04 bars only traffic-officer locations; signal control does not bar red system
#guard (redSystemRule {stoppedToLoadOrUnload := true, officialSignalControl := true} == LightRule.mustOperate)

-- red: loading zone, no crossing (P13 P14): may not activate at school loading zone
#guard (redSystemRule {stoppedToLoadOrUnload := true, atLoadingZone := true} == LightRule.mustNotOperate)

-- red: loading zone, pupils must cross (P13 P14 P03): (e) excepts locations where pupils must cross
#guard (redSystemRule {stoppedToLoadOrUnload := true, atLoadingZone := true, pupilsMustCross := true} == LightRule.mustOperate)

-- red: disabled bus (P15 P16): may not activate where disabled or relief bus
#guard (redSystemRule {stoppedToLoadOrUnload := true, disabledOrReliefBus := true} == LightRule.mustNotOperate)

-- red: physical assistance (P17): listed location (3)
#guard (redSystemRule {stoppedToLoadOrUnload := true, physicalAssistanceExtendsStop := true} == LightRule.mustNotOperate)

-- red: snow or ice hazard (P18): listed location (4)
#guard (redSystemRule {stoppedToLoadOrUnload := true, snowOrIceHazard := true} == LightRule.mustNotOperate)

-- red: fast state highway, off road (P19): listed location (5)
#guard (redSystemRule {stoppedToLoadOrUnload := true, fastStateHighwayOffRoad := true} == LightRule.mustNotOperate)

-- red: designated hazard location (P20): listed location (6)
#guard (redSystemRule {stoppedToLoadOrUnload := true, designatedHazardLocation := true} == LightRule.mustNotOperate)

-- red: CHP requires, traffic officer present (P21 P04): (f) applies notwithstanding (a) to (d)
#guard (redSystemRule {stoppedToLoadOrUnload := true, trafficOfficerControl := true, chpRequiresActivation := true} == LightRule.mustOperate)

-- amber: exactly 200 feet before stop (P01): activate beginning 200 feet before the stop
#guard (amberRule {approachingStop := true, feetBeforeStop := 200} == LightRule.mustOperate)

-- amber: 199 feet before (P01): within 200 feet on approach
#guard (amberRule {approachingStop := true, feetBeforeStop := 199} == LightRule.mustOperate)

-- amber: 201 feet before (P01 P05): not yet 200 feet; not at any other time
#guard (amberRule {approachingStop := true, feetBeforeStop := 201} == LightRule.mustNotOperate)

-- amber: reached the stop (P02): deactivate after reaching the stop
#guard (amberRule {approachingStop := true, feetBeforeStop := 0} == LightRule.mustNotOperate)

-- amber: traffic officer at stop (P04): not operated where officer controls traffic
#guard (amberRule {approachingStop := true, feetBeforeStop := 150, trafficOfficerControl := true} == LightRule.mustNotOperate)

-- amber: approaching loading zone, no crossing (P13 P14): may not activate amber at loading zone
#guard (amberRule {approachingStop := true, feetBeforeStop := 150, atLoadingZone := true} == LightRule.mustNotOperate)

-- escort: grades 1-8 crossing (P08 P09 P10): escort grades 1 to 8 pupils who must cross
#guard (mustEscortPupil {stoppedToLoadOrUnload := true, pupilsMustCross := true, pupilLevel := PupilLevel.grade1to8} == 1)

-- escort: prekindergarten crossing (P09): prekindergarten included
#guard (mustEscortPupil {stoppedToLoadOrUnload := true, pupilsMustCross := true, pupilLevel := PupilLevel.preK} == 1)

-- escort: grade 9 or higher (P09): only prekindergarten to grade 8
#guard (mustEscortPupil {stoppedToLoadOrUnload := true, pupilsMustCross := true, pupilLevel := PupilLevel.higher} == 0)

-- escort: traffic officer (P08): (d) applies only where not controlled by officer
#guard (mustEscortPupil {stoppedToLoadOrUnload := true, pupilsMustCross := true, pupilLevel := PupilLevel.grade1to8, trafficOfficerControl := true} == 0)

-- escort: official traffic signal (P08): (d) applies only where not controlled by signal
#guard (mustEscortPupil {stoppedToLoadOrUnload := true, pupilsMustCross := true, pupilLevel := PupilLevel.kindergarten, officialSignalControl := true} == 0)

-- escort: no crossing needed (P09): only pupils who need to cross
#guard (mustEscortPupil {stoppedToLoadOrUnload := true, pupilsMustCross := false, pupilLevel := PupilLevel.grade1to8} == 0)

-- audit 1 case 0 (whole section): The CHP's power in (f) is tied to pupils who are loading or unloading. In this case the bus is not stopped to load or unload, so 'shall not be operated at any other time' still controls. The other side would point to 'Notwithstanding subdivisions (a) to (d)'. But that phrase only lifts limits on activation that serves loading or unloading. It does not require red lights when no pupils are getting on or off.
#guard (redSystemRule { chpRequiresActivation := true } == LightRule.mustNotOperate)

end CaliforniaLaw.VEH.S22112
