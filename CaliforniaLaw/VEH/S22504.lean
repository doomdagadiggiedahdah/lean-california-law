/-!
# Vehicle Code § 22504

Status: **passed**

## The law

Stats. 2012, Ch. 769, Sec. 37 (AB 2679, 2011-12 session). In force from 2013-01-01.

**P01** (a) Upon any highway in unincorporated areas, a person shall not stop, park, or leave standing any vehicle, whether attended or unattended, upon the roadway when it is practicable to stop, park, or leave the vehicle off such portion of the highway, but in every event an unobstructed width of the highway opposite a standing vehicle shall be left for the free passage of other vehicles and a clear view of the
stopped vehicle shall be available from a distance of 200 feet in each direction upon the highway.

**P02** This section shall not apply upon a highway where the roadway is bounded by adjacent curbs.

**P03** (b) This section does not apply to the driver of any vehicle which is disabled in such a manner and to such extent that it is impossible to avoid stopping and temporarily leaving the disabled vehicle on the roadway.

**P04** (c) (1) A schoolbus stop shall not be designated where there is not a clear view of a proposed or existing schoolbus stop from a distance of 200 feet in each direction along a highway, or upon the main traveled portion of a highway where there is not a clear view of the stop from 500 feet in each direction along the highway and the speed limit is more than 25 miles per hour, unless approved by the Department of the California Highway Patrol upon the request of
the school district superintendent or the head or principal of a private school.

**P05** If the schoolbus stop is approved by the Department of the California Highway Patrol, the Department of Transportation, in respect to state highways, and local authorities, in respect to highways under their jurisdiction, shall place sufficient signs along the highway to give adequate notice to motorists that they are approaching such bus stops.

**P06** (2) A school bus stop shall not be designated on any divided or multiple-lane highway where pupils must cross the highway to board or after exiting the bus, unless traffic is controlled by a traffic officer or official traffic control signal.

**P07** For purposes of this section, a multiple-lane highway is defined as any highway having two or more lanes of travel in each direction.
-/

/-!
## Choices made where the text is open

- In (a), "but in every event" the width and 200-foot view must be kept. I read this as an extra way to violate even when parking on the roadway is not practicable to avoid. A person should confirm.
- The 200-foot view and the width duty apply to a vehicle on the roadway. I did not treat a vehicle off the roadway as violating them.
- "Unless approved by the CHP" in (c)(1) could cover the 200-foot test, the 500-foot test, or both. I applied it to both, as the header says. I did not apply it to (c)(2).
- "Where pupils must cross the highway to board or after exiting": I used one fact. "Divided" alone, without multiple lanes, is treated as enough.
- "The speed limit is more than 25 mph" could attach to both branches of (c)(1). I attached it to the 500-foot branch only.
- "A clear view ... in each direction": the header gives one distance (the shorter side). I used it for both directions.
- A vehicle parked off the roadway with no unobstructed width or under 200 ft view: whether the "in every event" width/view requirement still applies to a vehicle not on the roadway.
-/

/-!
## Points a checker marked as unclear or missing

- The code applies the CHP-approval exception in P04 to both the 200-foot branch and the 500-foot branch. That is a fair reading of where 'unless' attaches.
- The code attaches the 'speed limit more than 25 mph' condition only to the 500-foot main-traveled-portion branch. That is a fair reading.
- In parkingViolation, the 'in every event' width and 200-foot view duties apply only when the vehicle is on the roadway. That is a fair reading.
- audit 1 case 0: Without the curbs exception, a 199-foot view with no CHP approval breaks P04's 200-foot rule, so the designation would be prohibited (claim false). Taken literally, though, 'This section' covers the whole section, including the schoolbus rules in (c), so nothing is prohibited on a curbed roadway (claim true). But the sentence sits inside subdivision (a), which deals with parking, so a careful reader could also limit it to the parking rule; both readings are defensible from these words.
-/

namespace CaliforniaLaw.VEH.S22504

/-- Facts for parking on a highway (P01-P03) and for designating a schoolbus stop (P04-P07). -/
structure Case where
  /-- The highway is in an unincorporated area (P01). -/
  unincorporated : Bool := false
  /-- The vehicle is stopped, parked or left standing upon the roadway (not off it) (P01). -/
  onRoadway : Bool := false
  /-- It is practicable to stop, park or leave the vehicle off the roadway (P01). -/
  practicableOffRoadway : Bool := false
  /-- An unobstructed width of highway opposite the vehicle is left for free passage of other vehicles (P01). -/
  unobstructedWidthLeft : Bool := false
  /-- Distance in feet from which a clear view of the stopped vehicle is available, the shorter of the two directions along the highway (P01). -/
  vehicleViewFeet : Nat := 0
  /-- The roadway is bounded by adjacent curbs (P02). -/
  roadwayBoundedByCurbs : Bool := false
  /-- The vehicle is disabled so that it is impossible to avoid stopping and temporarily leaving it on the roadway (P03). -/
  disabledUnavoidable : Bool := false
  /-- Distance in feet from which a clear view of the proposed or existing schoolbus stop is available, the shorter of the two directions along the highway (P04). -/
  busStopViewFeet : Nat := 0
  /-- The schoolbus stop is upon the main traveled portion of a highway (P04). -/
  busStopOnMainTraveledPortion : Bool := false
  /-- Speed limit at the stop, in miles per hour (P04). -/
  speedLimitMph : Nat := 0
  /-- The Department of the California Highway Patrol approved the stop, on request of the superintendent or school head (P04). -/
  chpApproved : Bool := false
  /-- The highway is divided (P06). -/
  highwayDivided : Bool := false
  /-- Number of lanes of travel in each direction; two or more makes it a multiple-lane highway (P06, P07). -/
  lanesEachDirection : Nat := 1
  /-- Pupils must cross the highway to board or after exiting the bus (P06). -/
  pupilsMustCross : Bool := false
  /-- Traffic is controlled by a traffic officer or official traffic control signal (P06). -/
  trafficControlled : Bool := false
  deriving DecidableEq, Repr

/-- True when the stopping, parking or standing described violates P01 (subject to P02, P03).
Does not cover other parking laws or penalties. -/
/- "(a) Upon any highway in unincorporated areas, a person shall not stop, park, or leave
   standing any vehicle, whether attended or unattended, upon the roadway when it is
   practicable to stop, park, or leave the vehicle off such portion of the highway, but in
   every event an unobstructed width of the highway opposite a standing vehicle shall be
   left for the free passage of other vehicles and a clear view of the stopped vehicle
   shall be available from a distance of 200 feet in each direction upon the highway.
   This section shall not apply upon a highway where the roadway is bounded by adjacent
   curbs. (b) This section does not apply to the driver of any vehicle which is disabled
   in such a manner and to such extent that it is impossible to avoid stopping ..."
   Reading chosen: on the roadway in an unincorporated area, a violation if it is
   practicable to be off the roadway, OR (in every event) the width is not left, OR the
   view is under 200 feet. Curbs and unavoidable disablement remove the violation. -/
def parkingViolation (c : Case) : Bool :=
  c.unincorporated && c.onRoadway && !c.roadwayBoundedByCurbs && !c.disabledUnavoidable
    && (c.practicableOffRoadway || !c.unobstructedWidthLeft || decide (c.vehicleViewFeet < 200))

/- "For purposes of this section, a multiple-lane highway is defined as any highway having
   two or more lanes of travel in each direction." -/
def isMultipleLane (c : Case) : Bool :=
  decide (2 ≤ c.lanesEachDirection)

/-- True when designating the schoolbus stop described is prohibited by P04 or P06 (including when CHP approval
exempts the P04 view requirements). Does not cover signage duties (P05). -/
/- "(c)(1) A schoolbus stop shall not be designated where there is not a clear view of a
   proposed or existing schoolbus stop from a distance of 200 feet in each direction along a
   highway, or upon the main traveled portion of a highway where there is not a clear view
   of the stop from 500 feet in each direction along the highway and the speed limit is more
   than 25 miles per hour, unless approved by the Department of the California Highway
   Patrol ..."
   "(2) A school bus stop shall not be designated on any divided or multiple-lane highway
   where pupils must cross the highway to board or after exiting the bus, unless traffic is
   controlled by a traffic officer or official traffic control signal."
   Reading chosen: the speed-limit condition belongs to the 500-foot branch only. CHP
   approval excuses only (1). "Divided or multiple-lane" means either one suffices. -/
def busStopDesignationProhibited (c : Case) : Bool :=
  let shortView := decide (c.busStopViewFeet < 200)
    || (c.busStopOnMainTraveledPortion && decide (c.busStopViewFeet < 500)
        && decide (25 < c.speedLimitMph))
  let p04 := shortView && !c.chpApproved
  let p06 := (c.highwayDivided || isMultipleLane c) && c.pupilsMustCross
    && !c.trafficControlled
  p04 || p06

#guard parkingViolation { unincorporated := true, onRoadway := true, practicableOffRoadway := true, unobstructedWidthLeft := true, vehicleViewFeet := 300 } == true
#guard parkingViolation { unincorporated := true, onRoadway := true, practicableOffRoadway := false, unobstructedWidthLeft := true, vehicleViewFeet := 200 } == false
#guard parkingViolation { unincorporated := true, onRoadway := true, practicableOffRoadway := false, unobstructedWidthLeft := true, vehicleViewFeet := 199 } == true
#guard parkingViolation { unincorporated := true, onRoadway := true, practicableOffRoadway := false, unobstructedWidthLeft := false, vehicleViewFeet := 300 } == true
#guard parkingViolation { unincorporated := false, onRoadway := true, practicableOffRoadway := true, vehicleViewFeet := 0 } == false
#guard parkingViolation { unincorporated := true, onRoadway := false, practicableOffRoadway := true } == false
#guard parkingViolation { unincorporated := true, onRoadway := true, practicableOffRoadway := true, roadwayBoundedByCurbs := true } == false
#guard parkingViolation { unincorporated := true, onRoadway := true, practicableOffRoadway := true, disabledUnavoidable := true } == false
#guard busStopDesignationProhibited { busStopViewFeet := 200 } == false
#guard busStopDesignationProhibited { busStopViewFeet := 199 } == true
#guard busStopDesignationProhibited { busStopViewFeet := 199, chpApproved := true } == false
#guard busStopDesignationProhibited { busStopViewFeet := 400, busStopOnMainTraveledPortion := true, speedLimitMph := 26 } == true
#guard busStopDesignationProhibited { busStopViewFeet := 400, busStopOnMainTraveledPortion := true, speedLimitMph := 25 } == false
#guard busStopDesignationProhibited { busStopViewFeet := 500, busStopOnMainTraveledPortion := true, speedLimitMph := 45 } == false
#guard busStopDesignationProhibited { busStopViewFeet := 400, busStopOnMainTraveledPortion := false, speedLimitMph := 45 } == false
#guard busStopDesignationProhibited { busStopViewFeet := 600, lanesEachDirection := 2, pupilsMustCross := true } == true
#guard busStopDesignationProhibited { busStopViewFeet := 600, lanesEachDirection := 1, pupilsMustCross := true } == false
#guard busStopDesignationProhibited { busStopViewFeet := 600, highwayDivided := true, pupilsMustCross := true } == true
#guard busStopDesignationProhibited { busStopViewFeet := 600, lanesEachDirection := 2, pupilsMustCross := true, trafficControlled := true } == false
#guard busStopDesignationProhibited { busStopViewFeet := 600, lanesEachDirection := 2, pupilsMustCross := true, chpApproved := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- on roadway, not practicable off, width left, view 200 (P01): not practicable off, width left, view exactly 200 ft
#guard (parkingViolation {unincorporated := true, onRoadway := true, practicableOffRoadway := false, unobstructedWidthLeft := true, vehicleViewFeet := 200} == false)

-- view 199 ft (P01): clear view required from 200 ft in every event
#guard (parkingViolation {unincorporated := true, onRoadway := true, practicableOffRoadway := false, unobstructedWidthLeft := true, vehicleViewFeet := 199} == true)

-- view 201 ft (P01): view over 200 ft is enough
#guard (parkingViolation {unincorporated := true, onRoadway := true, practicableOffRoadway := false, unobstructedWidthLeft := true, vehicleViewFeet := 201} == false)

-- no unobstructed width (P01): unobstructed width required in every event
#guard (parkingViolation {unincorporated := true, onRoadway := true, practicableOffRoadway := false, unobstructedWidthLeft := false, vehicleViewFeet := 500} == true)

-- practicable to park off roadway (P01): must not stop on roadway when practicable to stop off it
#guard (parkingViolation {unincorporated := true, onRoadway := true, practicableOffRoadway := true, unobstructedWidthLeft := true, vehicleViewFeet := 500} == true)

-- practicable off, incorporated area (P01): rule only applies in unincorporated areas
#guard (parkingViolation {unincorporated := false, onRoadway := true, practicableOffRoadway := true, unobstructedWidthLeft := true, vehicleViewFeet := 500} == false)

-- practicable off, curbs (P01 P02): section does not apply where roadway bounded by curbs
#guard (parkingViolation {unincorporated := true, onRoadway := true, practicableOffRoadway := true, unobstructedWidthLeft := true, vehicleViewFeet := 500, roadwayBoundedByCurbs := true} == false)

-- practicable off, disabled vehicle (P01 P03): disabled vehicle exception
#guard (parkingViolation {unincorporated := true, onRoadway := true, practicableOffRoadway := true, unobstructedWidthLeft := true, vehicleViewFeet := 500, disabledUnavoidable := true} == false)

-- disabled, no width, no view (P01 P03): section does not apply to disabled vehicle
#guard (parkingViolation {unincorporated := true, onRoadway := true, practicableOffRoadway := false, unobstructedWidthLeft := false, vehicleViewFeet := 0, disabledUnavoidable := true} == false)

-- curbs, view 199 (P01 P02): section does not apply with curbs
#guard (parkingViolation {unincorporated := true, onRoadway := true, practicableOffRoadway := false, unobstructedWidthLeft := true, vehicleViewFeet := 199, roadwayBoundedByCurbs := true} == false)

-- parked off roadway (P01): vehicle is off the roadway
#guard (parkingViolation {unincorporated := true, onRoadway := false, practicableOffRoadway := true, unobstructedWidthLeft := true, vehicleViewFeet := 500} == false)

-- bus stop view 199 (P04): needs clear view from 200 ft
#guard (busStopDesignationProhibited {busStopViewFeet := 199, speedLimitMph := 25} == true)

-- bus stop view 200 (P04): exactly 200 ft is a clear view from 200 ft
#guard (busStopDesignationProhibited {busStopViewFeet := 200, speedLimitMph := 25} == false)

-- bus stop view 201 (P04): not on main traveled portion, view over 200
#guard (busStopDesignationProhibited {busStopViewFeet := 201, speedLimitMph := 65} == false)

-- main traveled, view 499, 26 mph (P04): under 500 ft and speed over 25
#guard (busStopDesignationProhibited {busStopViewFeet := 499, busStopOnMainTraveledPortion := true, speedLimitMph := 26} == true)

-- main traveled, view 499, 25 mph (P04): speed not more than 25
#guard (busStopDesignationProhibited {busStopViewFeet := 499, busStopOnMainTraveledPortion := true, speedLimitMph := 25} == false)

-- main traveled, view 500, 26 mph (P04): clear view from 500 ft
#guard (busStopDesignationProhibited {busStopViewFeet := 500, busStopOnMainTraveledPortion := true, speedLimitMph := 26} == false)

-- not main traveled, view 499, 26 mph (P04): 500 ft rule only on main traveled portion; 200 ft met
#guard (busStopDesignationProhibited {busStopViewFeet := 499, busStopOnMainTraveledPortion := false, speedLimitMph := 26} == false)

-- main traveled 499 26 mph CHP approved (P04): CHP approval exempts
#guard (busStopDesignationProhibited {busStopViewFeet := 499, busStopOnMainTraveledPortion := true, speedLimitMph := 26, chpApproved := true} == false)

-- view 199 CHP approved (P04): CHP approval exempts
#guard (busStopDesignationProhibited {busStopViewFeet := 199, speedLimitMph := 25, chpApproved := true} == false)

-- divided, pupils cross, no control (P06): divided highway crossing without control
#guard (busStopDesignationProhibited {busStopViewFeet := 500, highwayDivided := true, pupilsMustCross := true, trafficControlled := false} == true)

-- divided, pupils cross, controlled (P06): traffic controlled
#guard (busStopDesignationProhibited {busStopViewFeet := 500, highwayDivided := true, pupilsMustCross := true, trafficControlled := true} == false)

-- two lanes each way, pupils cross (P06 P07): two lanes each direction is multiple-lane
#guard (busStopDesignationProhibited {busStopViewFeet := 500, lanesEachDirection := 2, pupilsMustCross := true} == true)

-- one lane each way, pupils cross, not divided (P06 P07): not multiple-lane nor divided
#guard (busStopDesignationProhibited {busStopViewFeet := 500, lanesEachDirection := 1, pupilsMustCross := true} == false)

-- divided, CHP approved, pupils cross (P04 P06): CHP approval only excuses P04
#guard (busStopDesignationProhibited {busStopViewFeet := 500, highwayDivided := true, pupilsMustCross := true, chpApproved := true} == true)

-- three lanes, pupils do not cross (P06): pupils need not cross
#guard (busStopDesignationProhibited {busStopViewFeet := 500, lanesEachDirection := 3, pupilsMustCross := false} == false)

end CaliforniaLaw.VEH.S22504
