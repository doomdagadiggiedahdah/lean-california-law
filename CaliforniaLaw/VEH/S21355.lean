/-!
# Vehicle Code § 21355

Status: **passed**

## The law

Stats. 1984, Ch. 700, Sec. 1. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** (a) Stop signs erected under Section 21350, 21351, 21352, or 21354 may be erected either at or near the entrance to an intersection.

**P02** The Department of Transportation and local authorities in their respective jurisdictions may erect stop signs at any location so as to control traffic within an intersection.

**P03** When a required stop is to apply at the entrance to an intersection from a one-way street with a roadway of 30 feet or more in width, stop signs shall be erected both on the left and the right sides of the one-way street at or near the entrance to
the intersection.

**P04** Notwithstanding any other provision of this code, stop signs shall not be erected at any entrance to an intersection controlled by official traffic control signals, nor at any railroad grade crossing which is controlled by automatic signals, gates, or other train-actuated control devices except where a stop sign may be necessary to control traffic on intersecting highways adjacent to the grade crossing or when a local authority determines, with the approval of the Public Utilities Commission pursuant to Section 21110, that a railroad grade crossing under its jurisdiction presents a danger warranting a stop sign in addition to a train-activated control device.

**P05** (b) Notwithstanding subdivision (a), local authorities, with respect to streets under their jurisdiction, are not required to conform lawfully established intersection configurations existing on January 1, 1985, to meet the
requirements of subdivision (a) until January 1, 1990.
-/

/-!
## Choices made where the text is open

- P04: do the "except" clauses (adjacent highways, PUC-approved danger) apply only to railroad grade crossings, or also to signal-controlled intersections? I applied them to grade crossings only.
- P04: does the ban reach a sign placed within a signal-controlled intersection (P02), or only signs at the entrance? I applied it to entrance signs only.
- P02: I required that signs within an intersection be erected by DOT or a local authority; signs at entrances are not limited by who erects them.
- P05: is the excuse over on 1990-01-01 itself (I treated 1990-01-01 as required)?
- P03: "the left and the right sides" is modelled as 2 sides; header has no fact for actual placement.
- Whether the P04 exceptions (adjacent highways, PUC-approved danger) also lift the ban at signal-controlled entrances, or only at grade crossings.
- Whether P04's ban applies to a sign placed within an intersection (P02) whose entrances are signal-controlled.
- A sign within the intersection erected by someone other than the Department of Transportation or a local authority.
- Whether P05 affects stopSignPermitted (e.g. pre-1990 existing configurations at signal-controlled entrances).
-/

/-!
## Points a checker marked as unclear or missing

- a sign placed within the intersection (P02) is never checked against the grade-crossing ban in P04. P04 bans signs 'at any railroad grade crossing' (not just at an entrance), 'notwithstanding any other provision'. The field railroadCrossingWithControlDevices describes the entrance, though, so it is unclear whether a within-intersection sign is at the crossing.
- the P04 exceptions are attached only to the grade-crossing limb, not to signal-controlled entrances; the sentence structure supports this.
-/

namespace CaliforniaLaw.VEH.S21355

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 1990
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Where a stop sign is placed (P01, P02). -/
inductive SignPlace where
  /-- At or near the entrance to an intersection (P01). -/
  | atOrNearEntrance
  /-- Within the intersection, to control traffic inside it (P02). -/
  | withinIntersection
  deriving DecidableEq, Repr

/-- Facts about stop signs at an intersection (VEH 21355). -/
structure Case where
  /-- Where the sign is placed (P01, P02). -/
  place : SignPlace := SignPlace.atOrNearEntrance
  /-- The sign is erected by the Department of Transportation or a local authority in its jurisdiction (P02). -/
  erectedByDotOrLocalAuthority : Bool := true
  /-- The entrance is controlled by official traffic control signals (P04). -/
  controlledBySignals : Bool := false
  /-- The entrance is a railroad grade crossing controlled by automatic signals, gates or other train-actuated devices (P04). -/
  railroadCrossingWithControlDevices : Bool := false
  /-- A stop sign is necessary to control traffic on intersecting highways adjacent to the grade crossing (P04). -/
  signNeededForAdjacentHighways : Bool := false
  /-- A local authority determined, with Public Utilities Commission approval under Section 21110, that the grade crossing presents a danger warranting a stop sign (P04). -/
  puCApprovedDangerDetermination : Bool := false
  /-- A required stop applies at the entrance to the intersection from a one-way street (P03). -/
  requiredStopFromOneWayStreet : Bool := false
  /-- Roadway width of that one-way street in feet (P03). -/
  roadwayWidthFeet : Nat := 0
  /-- The street is under a local authority's jurisdiction (P05). -/
  streetUnderLocalAuthority : Bool := false
  /-- The intersection configuration was lawfully established and existed on January 1, 1985 (P05). -/
  lawfulConfigurationExistedJan1985 : Bool := false
  /-- Date on which the question is asked (P05). -/
  asOf : Date := {}
  deriving DecidableEq, Repr

/-- Helper: a date as a comparable number. -/
def dateNum (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- Whether a stop sign may be erected at this place: 1 yes, 0 no. Under P04 no sign at an entrance controlled by signals or at a grade crossing with control devices, except the P04 exceptions. Does NOT cover whether the sign is warranted under Sections 21350-21354. -/
-- "Stop signs erected under Section 21350, ... may be erected either at or near the entrance to an intersection."
-- "The Department of Transportation and local authorities ... may erect stop signs at any location so as to control traffic within an intersection."
-- "Notwithstanding any other provision of this code, stop signs shall not be erected at any entrance to an intersection controlled by official traffic control signals, nor at any railroad grade crossing which is controlled by automatic signals, gates, or other train-actuated control devices except where a stop sign may be necessary ... or when a local authority determines, with the approval of the Public Utilities Commission ..."
-- Reading chosen: the "except" clauses attach only to the grade-crossing limb, not to signals.
-- Reading chosen: the P04 ban applies to signs at an entrance; a sign within the intersection
-- is governed by P02 and needs DOT or local authority.
def stopSignPermitted (c : Case) : Nat :=
  if c.place == SignPlace.withinIntersection then
    (if c.erectedByDotOrLocalAuthority then 1 else 0)
  else if c.controlledBySignals then 0
  else if c.railroadCrossingWithControlDevices
      && !(c.signNeededForAdjacentHighways || c.puCApprovedDangerDetermination) then 0
  else 1

/-- Number of sides (left and right) of a one-way street on which stop signs must be erected at or near the entrance: 2 if P03 applies (required stop from a one-way street with roadway 30 feet or more wide) and P05 does not excuse compliance; otherwise 0, meaning this section sets no required two-sided placement. P05 excuses a local authority's lawfully established configuration existing on January 1, 1985 until January 1, 1990. -/
-- "stop signs shall be erected both on the left and the right sides of the one-way street" (roadway 30 feet or more)
-- "local authorities ... are not required to conform lawfully established intersection configurations existing on January 1, 1985 ... until January 1, 1990."
-- Reading chosen: excused on any date before 1990-01-01; required from 1990-01-01.
def requiredSignSides (c : Case) : Nat :=
  let excused := c.streetUnderLocalAuthority && c.lawfulConfigurationExistedJan1985
    && decide (dateNum c.asOf < dateNum { year := 1990, month := 1, day := 1 })
  if c.requiredStopFromOneWayStreet && decide (30 ≤ c.roadwayWidthFeet) && !excused then 2 else 0

#guard stopSignPermitted {} = 1
#guard stopSignPermitted { controlledBySignals := true } = 0
#guard stopSignPermitted { railroadCrossingWithControlDevices := true } = 0
#guard stopSignPermitted { railroadCrossingWithControlDevices := true, signNeededForAdjacentHighways := true } = 1
#guard stopSignPermitted { railroadCrossingWithControlDevices := true, puCApprovedDangerDetermination := true } = 1
#guard stopSignPermitted { place := SignPlace.withinIntersection, erectedByDotOrLocalAuthority := false } = 0
#guard stopSignPermitted { place := SignPlace.withinIntersection } = 1
#guard requiredSignSides { requiredStopFromOneWayStreet := true, roadwayWidthFeet := 30 } = 2
#guard requiredSignSides { requiredStopFromOneWayStreet := true, roadwayWidthFeet := 29 } = 0
#guard requiredSignSides { requiredStopFromOneWayStreet := true, roadwayWidthFeet := 31 } = 2
#guard requiredSignSides { roadwayWidthFeet := 40 } = 0
#guard requiredSignSides { requiredStopFromOneWayStreet := true, roadwayWidthFeet := 30, streetUnderLocalAuthority := true, lawfulConfigurationExistedJan1985 := true, asOf := { year := 1989, month := 12, day := 31 } } = 0
#guard requiredSignSides { requiredStopFromOneWayStreet := true, roadwayWidthFeet := 30, streetUnderLocalAuthority := true, lawfulConfigurationExistedJan1985 := true, asOf := { year := 1990, month := 1, day := 1 } } = 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain entrance (P01): may be erected at or near entrance
#guard (stopSignPermitted {} == 1)

-- signal-controlled entrance (P04): not at entrance controlled by signals
#guard (stopSignPermitted {controlledBySignals := true} == 0)

-- controlled grade crossing (P04): not at controlled grade crossing
#guard (stopSignPermitted {railroadCrossingWithControlDevices := true} == 0)

-- grade crossing, adjacent highways (P04): exception
#guard (stopSignPermitted {railroadCrossingWithControlDevices := true, signNeededForAdjacentHighways := true} == 1)

-- grade crossing, PUC-approved danger (P04): exception
#guard (stopSignPermitted {railroadCrossingWithControlDevices := true, puCApprovedDangerDetermination := true} == 1)

-- grade crossing, both exceptions (P04): exception
#guard (stopSignPermitted {railroadCrossingWithControlDevices := true, signNeededForAdjacentHighways := true, puCApprovedDangerDetermination := true} == 1)

-- within intersection by DOT (P02): may erect at any location to control traffic within
#guard (stopSignPermitted {place := SignPlace.withinIntersection} == 1)

-- one-way 30 ft (P03): 30 feet or more
#guard (requiredSignSides {requiredStopFromOneWayStreet := true, roadwayWidthFeet := 30, asOf := {year := 1995}} == 2)

-- one-way 29 ft (P03): under 30
#guard (requiredSignSides {requiredStopFromOneWayStreet := true, roadwayWidthFeet := 29, asOf := {year := 1995}} == 0)

-- one-way 31 ft (P03): over 30
#guard (requiredSignSides {requiredStopFromOneWayStreet := true, roadwayWidthFeet := 31, asOf := {year := 1995}} == 2)

-- no required stop (P03): P03 applies only to required stop
#guard (requiredSignSides {requiredStopFromOneWayStreet := false, roadwayWidthFeet := 40, asOf := {year := 1995}} == 0)

-- excused Dec 31 1989 (P03 P05): not required until January 1, 1990
#guard (requiredSignSides {requiredStopFromOneWayStreet := true, roadwayWidthFeet := 40, streetUnderLocalAuthority := true, lawfulConfigurationExistedJan1985 := true, asOf := {year := 1989, month := 12, day := 31}} == 0)

-- not excused Jan 1 1990 (P03 P05): excuse ends January 1, 1990
#guard (requiredSignSides {requiredStopFromOneWayStreet := true, roadwayWidthFeet := 40, streetUnderLocalAuthority := true, lawfulConfigurationExistedJan1985 := true, asOf := {year := 1990, month := 1, day := 1}} == 2)

-- not excused Jan 2 1990 (P03 P05): after
#guard (requiredSignSides {requiredStopFromOneWayStreet := true, roadwayWidthFeet := 40, streetUnderLocalAuthority := true, lawfulConfigurationExistedJan1985 := true, asOf := {year := 1990, month := 1, day := 2}} == 2)

-- local but no 1985 configuration (P05): excuse needs existing configuration
#guard (requiredSignSides {requiredStopFromOneWayStreet := true, roadwayWidthFeet := 40, streetUnderLocalAuthority := true, lawfulConfigurationExistedJan1985 := false, asOf := {year := 1987, month := 6, day := 1}} == 2)

-- 1985 configuration, not local (P05): excuse only for local authorities
#guard (requiredSignSides {requiredStopFromOneWayStreet := true, roadwayWidthFeet := 40, streetUnderLocalAuthority := false, lawfulConfigurationExistedJan1985 := true, asOf := {year := 1987, month := 6, day := 1}} == 2)

-- excused period, narrow street (P03 P05): under 30 anyway
#guard (requiredSignSides {requiredStopFromOneWayStreet := true, roadwayWidthFeet := 20, streetUnderLocalAuthority := true, lawfulConfigurationExistedJan1985 := true, asOf := {year := 1988, month := 3, day := 1}} == 0)

-- audit 1 case 0 (whole section): P04 bars erecting a stop sign at a signal-controlled entrance, and none of the P04 exceptions applies. P05 only excuses a local authority from bringing an existing configuration into line before 1990; it does not authorize erecting a new sign there, so the answer is not 'permitted'.
#guard !(stopSignPermitted { controlledBySignals := true, streetUnderLocalAuthority := true, lawfulConfigurationExistedJan1985 := true, asOf := { year := 1988, month := 6, day := 1 } } == 1)

end CaliforniaLaw.VEH.S21355
