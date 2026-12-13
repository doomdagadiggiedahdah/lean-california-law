/-!
# Vehicle Code § 22526

Status: **passed**

## The law

Stats. 2010, Ch. 216, Sec. 11 (AB 2144, 2009-10 session). In force from 2011-01-01.

**P01** (a) Notwithstanding any official traffic control signal indication to proceed, a driver of a vehicle shall not enter an intersection or marked crosswalk unless there is sufficient space on the other side of the intersection or marked crosswalk to accommodate the vehicle driven without obstructing the through passage of vehicles from either side.

**P02** (b) A driver of a vehicle which is making a turn at an intersection who is facing a steady circular yellow or yellow arrow signal shall not enter the intersection or marked crosswalk unless there is sufficient space on the other side of the intersection or marked crosswalk to accommodate the vehicle driven without obstructing the through passage of vehicles from either side.

**P03** (c) A driver of a vehicle shall not enter a railroad or rail transit crossing, notwithstanding any official traffic control device or signal indication to proceed, unless there is sufficient undercarriage clearance to cross the intersection without obstructing the through passage of a railway vehicle, including, but not limited to, a train, trolley, or city transit vehicle.

**P04** (d) A driver of a vehicle shall not enter a railroad or rail transit crossing, notwithstanding any official traffic control
device or signal indication to proceed, unless there is sufficient space on the other side of the railroad or rail transit crossing to accommodate the vehicle driven and any railway vehicle, including, but not limited to, a train, trolley, or city transit vehicle.

**P05** (e) A local authority may post appropriate signs at the entrance to intersections indicating the prohibition in subdivisions (a), (b), and (c).

**P06** (f) A violation of this section is not a violation of a law relating to the safe operation of vehicles and is the following:

**P07** (1) A stopping violation when a notice to appear has been issued by a peace officer described in Section 830.1, 830.2, or 830.33 of the Penal Code.

**P08** (2) A parking violation when a notice of parking violation is issued by a person,
other than a peace officer described in paragraph (1), who is authorized to enforce parking statutes and regulations.

**P09** (g) This section shall be known and may be cited as the Anti-Gridlock Act of 1987.
-/

/-!
## Choices made where the text is open

- Subdivision (a) says "notwithstanding any signal to proceed" and (b) separately covers a turning driver on yellow. I read (a) as applying under every signal, which makes (b) redundant. Or does (a) only apply under a proceed signal, with (b) the only yellow rule?
- Subdivision (a) covers "intersection or marked crosswalk"; the header does not say whether a crosswalk is marked. I treat the place as already qualifying.
- If a violation has no qualifying notice, violationClass returns 0 (the header's rule), though a violation still exists.
- Which class applies if both kinds of notice are issued is not decided; the header has one notice value only.
- Whether `spaceBeyondIntersection` false matters at a rail crossing ((c) refers to crossing "the intersection").
-/

/-!
## Points a checker marked as unclear or missing

- violationClass returns 0 both for 'no violation' and for 'violation but no qualifying notice'. This is documented, and P06-P08 give a classification only when one of the two notices is issued.
- P01 applies whatever the signal, so P02 adds no case the code could get wrong. The code treats the intersection rule as independent of the signal, which matches the words.
- P05 (optional local signs, covering (a)-(c) but not (d)) and P09 (short title) are not modeled. Neither changes whether entry is prohibited.
-/

namespace CaliforniaLaw.VEH.S22526

/-- Kind of place the driver is entering (P01-P04). -/
inductive Place where
  /-- An intersection or marked crosswalk (P01, P02). -/
  | intersectionOrCrosswalk
  /-- A railroad or rail transit crossing (P03, P04). -/
  | railCrossing
  deriving DecidableEq, Repr

/-- Signal the driver faces (P01, P02). -/
inductive Signal where
  /-- An official signal indication to proceed. -/
  | proceed
  /-- Steady circular yellow or yellow arrow. -/
  | yellow
  /-- Any other or no signal. -/
  | other
  deriving DecidableEq, Repr

/-- Who issued a notice for the violation (P06-P08). -/
inductive Notice where
  /-- No notice issued. -/
  | none
  /-- Notice to appear issued by a peace officer described in Penal Code 830.1, 830.2 or 830.33 (P07). -/
  | noticeToAppearByPeaceOfficer
  /-- Notice of parking violation issued by a non-peace-officer authorized to enforce parking rules (P08). -/
  | parkingNoticeByAuthorizedPerson
  deriving DecidableEq, Repr

/-- One driver entering one place (Veh. Code 22526). -/
structure Case where
  /-- What the driver enters (P01-P04). -/
  place : Place := Place.intersectionOrCrosswalk
  /-- Signal the driver faces (P01, P02). -/
  signal : Signal := Signal.proceed
  /-- The driver is making a turn at an intersection (P02). -/
  isTurning : Bool := false
  /-- Sufficient space on the far side of the intersection or crosswalk for the vehicle, without obstructing through passage of vehicles from either side (P01, P02). -/
  spaceBeyondIntersection : Bool := true
  /-- Sufficient undercarriage clearance to cross a rail crossing without obstructing a railway vehicle (P03). -/
  undercarriageClearance : Bool := true
  /-- Sufficient space beyond a rail crossing for the vehicle and any railway vehicle (P04). -/
  spaceBeyondRailCrossing : Bool := true
  /-- Which notice, if any, was issued (P06-P08). -/
  notice : Notice := Notice.none
  deriving DecidableEq, Repr

/-- True if entering is prohibited by subdivisions (a)-(d): at an intersection or crosswalk, no sufficient space beyond (regardless of a proceed signal, or a yellow turn); at a rail crossing, insufficient undercarriage clearance or insufficient space beyond. Does not cover other traffic laws. -/
-- (a) "Notwithstanding any official traffic control signal indication to proceed, a driver of a vehicle shall
-- not enter an intersection or marked crosswalk unless there is sufficient space on the other side ..."
-- (b) "A driver ... making a turn at an intersection who is facing a steady circular yellow or yellow arrow
-- signal shall not enter the intersection or marked crosswalk unless there is sufficient space ..."
-- (c) "... shall not enter a railroad or rail transit crossing ... unless there is sufficient undercarriage clearance ..."
-- (d) "... unless there is sufficient space on the other side of the railroad or rail transit crossing ..."
-- Reading chosen: (a) applies whatever the signal, so (b) adds nothing; at a rail crossing either shortfall prohibits entry.
def entryProhibited (c : Case) : Bool :=
  match c.place with
  | Place.intersectionOrCrosswalk => !c.spaceBeyondIntersection
  | Place.railCrossing => !c.undercarriageClearance || !c.spaceBeyondRailCrossing

/-- Classification of a violation of this section (subdivision (f)). 0 = no violation of this section (entry not prohibited) or no qualifying notice issued, 1 = a stopping violation (notice to appear by a listed peace officer), 2 = a parking violation (parking notice by authorized non-peace-officer). In no case is it a violation of a law relating to safe operation of vehicles. Does not give any fine. -/
-- (f) "A violation of this section is not a violation of a law relating to the safe operation of vehicles and is
-- the following: (1) A stopping violation when a notice to appear has been issued by a peace officer described in
-- Section 830.1, 830.2, or 830.33 ... (2) A parking violation when a notice of parking violation is issued by a
-- person, other than a peace officer described in paragraph (1), who is authorized to enforce parking statutes."
def violationClass (c : Case) : Nat :=
  if entryProhibited c then
    match c.notice with
    | Notice.none => 0
    | Notice.noticeToAppearByPeaceOfficer => 1
    | Notice.parkingNoticeByAuthorizedPerson => 2
  else
    0

#guard entryProhibited {} = false
#guard entryProhibited { spaceBeyondIntersection := false } = true
#guard entryProhibited { spaceBeyondIntersection := false, signal := Signal.yellow, isTurning := true } = true
#guard entryProhibited { spaceBeyondIntersection := false, signal := Signal.other } = true
#guard entryProhibited { place := Place.railCrossing } = false
#guard entryProhibited { place := Place.railCrossing, undercarriageClearance := false } = true
#guard entryProhibited { place := Place.railCrossing, spaceBeyondRailCrossing := false } = true
#guard entryProhibited { place := Place.railCrossing, spaceBeyondIntersection := false } = false
#guard violationClass { spaceBeyondIntersection := false, notice := Notice.noticeToAppearByPeaceOfficer } = 1
#guard violationClass { spaceBeyondIntersection := false, notice := Notice.parkingNoticeByAuthorizedPerson } = 2
#guard violationClass { spaceBeyondIntersection := false, notice := Notice.none } = 0
#guard violationClass { notice := Notice.noticeToAppearByPeaceOfficer } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- green, no space beyond (P01): notwithstanding proceed signal
#guard (entryProhibited { place := Place.intersectionOrCrosswalk, signal := Signal.proceed, spaceBeyondIntersection := false } == true)

-- green, space beyond (P01): sufficient space
#guard (entryProhibited { place := Place.intersectionOrCrosswalk, signal := Signal.proceed, spaceBeyondIntersection := true } == false)

-- yellow turning, no space (P02): subdivision (b)
#guard (entryProhibited { place := Place.intersectionOrCrosswalk, signal := Signal.yellow, isTurning := true, spaceBeyondIntersection := false } == true)

-- yellow turning, space (P02): sufficient space
#guard (entryProhibited { place := Place.intersectionOrCrosswalk, signal := Signal.yellow, isTurning := true, spaceBeyondIntersection := true } == false)

-- other signal, no space (P01): (a) bars entry without space regardless of signal
#guard (entryProhibited { place := Place.intersectionOrCrosswalk, signal := Signal.other, spaceBeyondIntersection := false } == true)

-- intersection, poor clearance irrelevant (P01 P03): rail rules only for rail crossings
#guard (entryProhibited { place := Place.intersectionOrCrosswalk, spaceBeyondIntersection := true, undercarriageClearance := false, spaceBeyondRailCrossing := false } == false)

-- rail, all good (P03 P04): clearance and space ok
#guard (entryProhibited { place := Place.railCrossing, undercarriageClearance := true, spaceBeyondRailCrossing := true } == false)

-- rail, no clearance (P03): subdivision (c)
#guard (entryProhibited { place := Place.railCrossing, undercarriageClearance := false, spaceBeyondRailCrossing := true } == true)

-- rail, no space beyond (P04): subdivision (d)
#guard (entryProhibited { place := Place.railCrossing, undercarriageClearance := true, spaceBeyondRailCrossing := false } == true)

-- rail, both fail, proceed signal (P03 P04): notwithstanding signal
#guard (entryProhibited { place := Place.railCrossing, signal := Signal.proceed, undercarriageClearance := false, spaceBeyondRailCrossing := false } == true)

-- stopping violation (P06 P07): notice to appear by listed peace officer
#guard (violationClass { place := Place.intersectionOrCrosswalk, spaceBeyondIntersection := false, notice := Notice.noticeToAppearByPeaceOfficer } == 1)

-- parking violation (P06 P08): parking notice by authorized non-peace-officer
#guard (violationClass { place := Place.intersectionOrCrosswalk, spaceBeyondIntersection := false, notice := Notice.parkingNoticeByAuthorizedPerson } == 2)

-- violation, no notice (P06): no qualifying notice
#guard (violationClass { place := Place.intersectionOrCrosswalk, spaceBeyondIntersection := false, notice := Notice.none } == 0)

-- no violation but notice issued (P06): no violation of this section
#guard (violationClass { place := Place.intersectionOrCrosswalk, spaceBeyondIntersection := true, notice := Notice.noticeToAppearByPeaceOfficer } == 0)

-- rail violation, stopping (P03 P07): violation with notice to appear
#guard (violationClass { place := Place.railCrossing, undercarriageClearance := false, notice := Notice.noticeToAppearByPeaceOfficer } == 1)

-- rail violation, parking (P04 P08): violation with parking notice
#guard (violationClass { place := Place.railCrossing, spaceBeyondRailCrossing := false, notice := Notice.parkingNoticeByAuthorizedPerson } == 2)

end CaliforniaLaw.VEH.S22526
