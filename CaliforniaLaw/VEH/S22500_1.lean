/-!
# Vehicle Code § 22500.1

Status: **passed**

## The law

Stats. 1984, Ch. 129, Sec. 1. In force from 1984-05-21.

**P01** In addition to Section 22500, no person shall stop, park, or leave standing any vehicle, whether attended or unattended, except when necessary to avoid conflict with other traffic or in compliance with the directions of a peace officer or official traffic control device along the edge of any highway, at any curb, or in any location in a publicly or privately owned or operated off-street parking facility, designated as a fire lane by the fire department or fire district with jurisdiction over the area in which the place is located.

**P02** The designation shall be indicated (1) by a sign posted immediately adjacent to,
and visible from, the designated place clearly stating in letters not less than one inch in height that the place is a fire lane, (2) by outlining or painting the place in red and, in contrasting color, marking the place with the words “FIRE LANE”, which are clearly visible from a vehicle, or (3) by a red curb or red paint on the edge of the roadway upon which is clearly marked the words “FIRE LANE”.
-/

/-!
## Choices made where the text is open

- Does "directions of a peace officer or official traffic control device" mean directions of either one, or directions of a peace officer, or compliance with a device? I treat any of them as an exception.
- Does the designation need to be indicated by one of the three methods in P02 even for off-street facilities? I assumed yes.
- Is "clearly visible" / "clearly marked" a judgment left to a court? The header gives yes/no facts, so I used them as given.
- Method (1) requires a sign both "immediately adjacent to" and "visible from" the place; the header combines them into one fact.
- Does the exception for traffic conflict ("necessary to avoid") need any other test? I took the header fact as given.
-/

/-!
## Points a checker marked as unclear or missing

- P02 ('the designation shall be indicated') is treated as a precondition for a violation; a fair reading.
- 'designated as a fire lane' is applied to all three place types (highway edge, curb, off-street facility); fair reading.
- signPosted bundles 'immediately adjacent to', 'visible from' and 'clearly stating it is a fire lane' into one flag.
-/

namespace CaliforniaLaw.VEH.S22500_1

/-- Where the vehicle is (P01). -/
inductive Place where
  /-- Along the edge of a highway (P01). -/
  | highwayEdge
  /-- At a curb (P01). -/
  | curb
  /-- In an off-street parking facility, public or private (P01). -/
  | offStreetFacility
  /-- Anywhere else. -/
  | other
  deriving DecidableEq, Repr

/-- A vehicle stopped, parked or left standing. -/
structure Case where
  /-- Location of the vehicle (P01). -/
  place : Place := Place.other
  /-- True if the fire department or fire district with jurisdiction designated the place a fire lane (P01). -/
  designatedByFireAuthority : Bool := false
  /-- True if a sign immediately adjacent to and visible from the place states it is a fire lane (P02 (1)). -/
  signPosted : Bool := false
  /-- Letter height of the sign in sixteenths of an inch (16 = one inch; the sign needs letters not less than one inch) (P02 (1)). -/
  signLetterHeightSixteenthsInch : Nat := 0
  /-- True if the place is outlined or painted red and marked in a contrasting color with "FIRE LANE" clearly visible from a vehicle (P02 (2)). -/
  outlinedRedWithFireLaneWords : Bool := false
  /-- True if a red curb or red paint on the roadway edge is clearly marked "FIRE LANE" (P02 (3)). -/
  redCurbMarkedFireLane : Bool := false
  /-- True if the vehicle stopped to avoid conflict with other traffic (P01). -/
  necessaryToAvoidTraffic : Bool := false
  /-- True if the vehicle stopped in compliance with a peace officer's directions (P01). -/
  peaceOfficerDirected : Bool := false
  /-- True if the vehicle stopped in compliance with an official traffic control device (P01). -/
  trafficControlDeviceCompliance : Bool := false
  deriving DecidableEq, Repr

-- P01: "...along the edge of any highway, at any curb, or in any location in a publicly or privately
-- owned or operated off-street parking facility, designated as a fire lane..."
def placeCovered (c : Case) : Bool :=
  match c.place with
  | Place.highwayEdge => true
  | Place.curb => true
  | Place.offStreetFacility => true
  | Place.other => false

-- P02: "The designation shall be indicated (1) by a sign ... in letters not less than one inch in
-- height ..., (2) by outlining or painting the place in red and, in contrasting color, marking the
-- place with the words "FIRE LANE" ..., or (3) by a red curb or red paint on the edge of the
-- roadway upon which is clearly marked the words "FIRE LANE"."
-- Reading: any one of the three methods is enough ("or"); sign letters of 16 sixteenths or more.
def markingValid (c : Case) : Bool :=
  (c.signPosted && decide (16 ≤ c.signLetterHeightSixteenthsInch))
    || c.outlinedRedWithFireLaneWords || c.redCurbMarkedFireLane

-- P01: "except when necessary to avoid conflict with other traffic or in compliance with the
-- directions of a peace officer or official traffic control device"
-- Reading: any one of the three header facts excuses the stopping.
def exceptionApplies (c : Case) : Bool :=
  c.necessaryToAvoidTraffic || c.peaceOfficerDirected || c.trafficControlDeviceCompliance

/-- True if stopping, parking or standing the vehicle (attended or not) violates this section: valid designation by a qualifying sign or marking, and no exception applies. Does NOT cover penalties or Section 22500. -/
-- "no person shall stop, park, or leave standing any vehicle, whether attended or unattended,
-- except when necessary ... designated as a fire lane by the fire department or fire district
-- with jurisdiction..."
def isViolation (c : Case) : Bool :=
  placeCovered c && c.designatedByFireAuthority && markingValid c && !exceptionApplies c

#guard isViolation { place := Place.curb, designatedByFireAuthority := true, outlinedRedWithFireLaneWords := true } = true
#guard isViolation { place := Place.highwayEdge, designatedByFireAuthority := true, redCurbMarkedFireLane := true } = true
#guard isViolation { place := Place.offStreetFacility, designatedByFireAuthority := true, signPosted := true, signLetterHeightSixteenthsInch := 16 } = true
#guard isViolation { place := Place.offStreetFacility, designatedByFireAuthority := true, signPosted := true, signLetterHeightSixteenthsInch := 15 } = false
#guard isViolation { place := Place.offStreetFacility, designatedByFireAuthority := true, signPosted := true, signLetterHeightSixteenthsInch := 17 } = true
#guard isViolation { place := Place.offStreetFacility, designatedByFireAuthority := true, signPosted := false, signLetterHeightSixteenthsInch := 32 } = false
#guard isViolation { place := Place.other, designatedByFireAuthority := true, redCurbMarkedFireLane := true } = false
#guard isViolation { place := Place.curb, designatedByFireAuthority := false, redCurbMarkedFireLane := true } = false
#guard isViolation { place := Place.curb, designatedByFireAuthority := true, redCurbMarkedFireLane := true, necessaryToAvoidTraffic := true } = false
#guard isViolation { place := Place.curb, designatedByFireAuthority := true, redCurbMarkedFireLane := true, peaceOfficerDirected := true } = false
#guard isViolation { place := Place.curb, designatedByFireAuthority := true, redCurbMarkedFireLane := true, trafficControlDeviceCompliance := true } = false
#guard isViolation { place := Place.curb, designatedByFireAuthority := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- curb, sign letters exactly one inch (P01 P02): letters not less than one inch: exactly at limit
#guard (isViolation {place := Place.curb, designatedByFireAuthority := true, signPosted := true, signLetterHeightSixteenthsInch := 16} == true)

-- curb, sign letters 15/16 inch (P01 P02): letters under one inch; no other marking
#guard (isViolation {place := Place.curb, designatedByFireAuthority := true, signPosted := true, signLetterHeightSixteenthsInch := 15} == false)

-- curb, sign letters 17/16 inch (P01 P02): over one inch
#guard (isViolation {place := Place.curb, designatedByFireAuthority := true, signPosted := true, signLetterHeightSixteenthsInch := 17} == true)

-- letter height given but no sign posted (P02): no sign, no other marking
#guard (isViolation {place := Place.curb, designatedByFireAuthority := true, signPosted := false, signLetterHeightSixteenthsInch := 32} == false)

-- sign with zero height letters (P02): letters under one inch
#guard (isViolation {place := Place.highwayEdge, designatedByFireAuthority := true, signPosted := true, signLetterHeightSixteenthsInch := 0} == false)

-- small sign but red outline marking (P02): method (2) suffices
#guard (isViolation {place := Place.curb, designatedByFireAuthority := true, signPosted := true, signLetterHeightSixteenthsInch := 15, outlinedRedWithFireLaneWords := true} == true)

-- highway edge, red curb marked (P01 P02): method (3)
#guard (isViolation {place := Place.highwayEdge, designatedByFireAuthority := true, redCurbMarkedFireLane := true} == true)

-- off-street facility, red outline (P01 P02): off-street facility covered; method (2)
#guard (isViolation {place := Place.offStreetFacility, designatedByFireAuthority := true, outlinedRedWithFireLaneWords := true} == true)

-- other place, all markings (P01): not a listed location
#guard (isViolation {place := Place.other, designatedByFireAuthority := true, signPosted := true, signLetterHeightSixteenthsInch := 16, outlinedRedWithFireLaneWords := true, redCurbMarkedFireLane := true} == false)

-- not designated by fire authority (P01): must be designated by fire department or district
#guard (isViolation {place := Place.curb, designatedByFireAuthority := false, signPosted := true, signLetterHeightSixteenthsInch := 16, redCurbMarkedFireLane := true} == false)

-- designated, no markings (P02): designation must be indicated
#guard (isViolation {place := Place.curb, designatedByFireAuthority := true} == false)

-- avoiding traffic conflict (P01): exception
#guard (isViolation {place := Place.curb, designatedByFireAuthority := true, redCurbMarkedFireLane := true, necessaryToAvoidTraffic := true} == false)

-- peace officer directed (P01): exception
#guard (isViolation {place := Place.curb, designatedByFireAuthority := true, redCurbMarkedFireLane := true, peaceOfficerDirected := true} == false)

-- traffic control device compliance (P01): exception
#guard (isViolation {place := Place.offStreetFacility, designatedByFireAuthority := true, signPosted := true, signLetterHeightSixteenthsInch := 20, trafficControlDeviceCompliance := true} == false)

end CaliforniaLaw.VEH.S22500_1
