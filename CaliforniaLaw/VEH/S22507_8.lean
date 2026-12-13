/-!
# Vehicle Code § 22507.8

Status: **passed**

## The law

Stats. 2009, Ch. 200, Sec. 12 (SB 734, 2009-10 session). In force from 2010-01-01.

**P01** (a) It is unlawful for any person to park or leave standing any vehicle in a stall or space designated for disabled persons and disabled veterans pursuant to Section 22511.7 or 22511.8 of this code or Section 14679 of the Government Code, unless the vehicle displays either a special identification license plate issued pursuant to Section 5007 or a distinguishing placard issued pursuant to Section 22511.55
or 22511.59.

**P02** (b) It is unlawful for any person to obstruct, block, or otherwise bar access to those parking stalls or spaces except as provided in subdivision (a).

**P03** (c) It is unlawful for any person to park or leave standing any vehicle, including a vehicle displaying a special identification license plate issued pursuant to Section 5007 or a distinguishing placard issued pursuant to Section 22511.55 or 22511.59, in either of the following places:

**P04** (1) On the lines marking the boundaries of a parking stall or space designated for disabled persons or disabled veterans.

**P05** (2) In any area of the pavement adjacent to a parking stall or space designated for disabled persons or disabled veterans that is marked by crosshatched lines and is thereby designated,
pursuant to any local ordinance, for the loading and unloading of vehicles parked in the stall or space.

**P06** (d) Subdivisions (a), (b), and (c) apply to all offstreet parking facilities owned or operated by the state, and to all offstreet parking facilities owned or operated by a local authority.

**P07** Subdivisions (a), (b), and (c) also apply to any privately owned and maintained offstreet parking facility.
-/

/-!
## Choices made where the text is open

- (d)/(e) "apply to all offstreet parking facilities ... also privately owned": I read (a)-(c) as applying everywhere (on-street too) with (d) only extending them to offstreet facilities, so the facility field does not change the result. If (d) is meant to limit the rules to offstreet facilities, this must change.
- (b) "obstruct, block, or otherwise bar access ... except as provided in subdivision (a)": I treated any obstructing act as unlawful regardless of place and regardless of displaying a plate or placard. The exception could instead mean a vehicle displaying a plate may block; please confirm.
- (a) treats a plate OR placard as enough; the header supplies one combined fact for this.
- (c) applies to vehicles with plates or placards too, as the text says "including".
- Facility.other (e.g. on-street): P06/P07 say the subdivisions "apply to" offstreet facilities but do not say they apply only there.
- Obstructing access while displaying a plate or placard: whether "except as provided in subdivision (a)" excuses a placard holder who obstructs rather than parks.
- Obstructing access from a place other than the stall (lines, crosshatched area, elsewhere): which place field counts for (b).
-/

/-!
## Points a checker marked as unclear or missing

- P06/P07 say (a)-(c) 'apply to' state, local and private offstreet facilities but do not say they apply only there. The code ignores `facility`, so on-street designated stalls are also covered. That is a fair reading of language that adds coverage rather than limiting it.
- P02 'except as provided in subdivision (a)' is read as covering only a vehicle lawfully parked in the stall under (a). The code models this as a separate act (parkOrStand), and treats every obstructAccess as unlawful whether or not a plate or placard is displayed. That is a fair reading.
-/

namespace CaliforniaLaw.VEH.S22507_8

/-- What the person did (P01, P02). -/
inductive Act where
  /-- Parked or left a vehicle standing. -/
  | parkOrStand
  /-- Obstructed, blocked or barred access to the stall or space without parking in it. -/
  | obstructAccess
  /-- Anything else. -/
  | none
  deriving DecidableEq, Repr

/-- Where the act took place (P01, P03-P05). -/
inductive Place where
  /-- Inside a stall or space designated for disabled persons and disabled veterans under Section 22511.7, 22511.8 or Government Code 14679 (P01). -/
  | designatedStall
  /-- On the lines marking the boundaries of such a stall or space (P04). -/
  | boundaryLines
  /-- In crosshatched pavement adjacent to such a stall, designated by local ordinance for loading and unloading (P05). -/
  | crosshatchedLoadingArea
  /-- Anywhere else. -/
  | elsewhere
  deriving DecidableEq, Repr

/-- Kind of facility (P06, P07). -/
inductive Facility where
  /-- Offstreet facility owned or operated by the state (P06). -/
  | stateOffstreet
  /-- Offstreet facility owned or operated by a local authority (P06). -/
  | localOffstreet
  /-- Privately owned and maintained offstreet facility (P07). -/
  | privateOffstreet
  /-- Any other place, e.g. on-street. -/
  | other
  deriving DecidableEq, Repr

structure Case where
  /-- The act (P01, P02). -/
  act : Act := Act.none
  /-- The place (P01, P03-P05). -/
  place : Place := Place.elsewhere
  /-- The facility (P06, P07). -/
  facility : Facility := Facility.other
  /-- The vehicle displays a special identification license plate issued under Section 5007 or a distinguishing placard issued under Section 22511.55 or 22511.59 (P01). -/
  displaysPlateOrPlacard : Bool := false
  deriving DecidableEq, Repr

/-- True if the act is unlawful under subdivisions (a), (b) or (c) of this section (P01-P07). Does not cover penalties or other parking rules. -/
/- (a) P01: "It is unlawful for any person to park or leave standing any vehicle in a stall or space designated for disabled persons ...
   unless the vehicle displays either a special identification license plate ... or a distinguishing placard"
   (b) P02: "It is unlawful for any person to obstruct, block, or otherwise bar access to those parking stalls or spaces except as provided in subdivision (a)."
   (c) P03-P05: "unlawful ... to park or leave standing any vehicle, including a vehicle displaying a special identification license plate ... or a distinguishing placard ...
   (1) On the lines marking the boundaries of a parking stall ... (2) In any area of the pavement adjacent ... marked by crosshatched lines"
   (d) P06-P07: the subdivisions apply to state, local and private offstreet facilities. Read as extending, not limiting (see the open points above). -/
def isUnlawful (c : Case) : Bool :=
  (c.act == Act.parkOrStand && c.place == Place.designatedStall && !c.displaysPlateOrPlacard) ||
  (c.act == Act.obstructAccess) ||
  (c.act == Act.parkOrStand &&
    (c.place == Place.boundaryLines || c.place == Place.crosshatchedLoadingArea))

#guard isUnlawful { act := Act.parkOrStand, place := Place.designatedStall } = true
#guard isUnlawful { act := Act.parkOrStand, place := Place.designatedStall, displaysPlateOrPlacard := true } = false
#guard isUnlawful { act := Act.parkOrStand, place := Place.boundaryLines, displaysPlateOrPlacard := true } = true
#guard isUnlawful { act := Act.parkOrStand, place := Place.crosshatchedLoadingArea, displaysPlateOrPlacard := true } = true
#guard isUnlawful { act := Act.parkOrStand, place := Place.crosshatchedLoadingArea } = true
#guard isUnlawful { act := Act.parkOrStand, place := Place.elsewhere } = false
#guard isUnlawful { act := Act.obstructAccess, place := Place.designatedStall } = true
#guard isUnlawful { act := Act.obstructAccess, place := Place.elsewhere, displaysPlateOrPlacard := true } = true
#guard isUnlawful { act := Act.none, place := Place.designatedStall } = false
#guard isUnlawful { act := Act.parkOrStand, place := Place.designatedStall, facility := Facility.privateOffstreet } = true
#guard isUnlawful { act := Act.parkOrStand, place := Place.designatedStall, facility := Facility.stateOffstreet, displaysPlateOrPlacard := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- state lot, stall, no placard (P01 P06): (a) parking in designated stall without plate or placard
#guard (isUnlawful {act := Act.parkOrStand, place := Place.designatedStall, facility := Facility.stateOffstreet, displaysPlateOrPlacard := false} == true)

-- state lot, stall, with placard (P01 P06): (a) exception: vehicle displays plate or placard
#guard (isUnlawful {act := Act.parkOrStand, place := Place.designatedStall, facility := Facility.stateOffstreet, displaysPlateOrPlacard := true} == false)

-- local lot, stall, no placard (P01 P06): (a) applies to local authority offstreet facilities
#guard (isUnlawful {act := Act.parkOrStand, place := Place.designatedStall, facility := Facility.localOffstreet, displaysPlateOrPlacard := false} == true)

-- local lot, stall, with placard (P01 P06): placard displayed
#guard (isUnlawful {act := Act.parkOrStand, place := Place.designatedStall, facility := Facility.localOffstreet, displaysPlateOrPlacard := true} == false)

-- private lot, stall, no placard (P01 P07): (a) also applies to private offstreet facilities
#guard (isUnlawful {act := Act.parkOrStand, place := Place.designatedStall, facility := Facility.privateOffstreet, displaysPlateOrPlacard := false} == true)

-- private lot, stall, with placard (P01 P07): placard displayed
#guard (isUnlawful {act := Act.parkOrStand, place := Place.designatedStall, facility := Facility.privateOffstreet, displaysPlateOrPlacard := true} == false)

-- boundary lines with placard (P03 P04 P06): (c)(1) applies even to vehicles with placard
#guard (isUnlawful {act := Act.parkOrStand, place := Place.boundaryLines, facility := Facility.stateOffstreet, displaysPlateOrPlacard := true} == true)

-- boundary lines no placard, private (P03 P04 P07): (c)(1)
#guard (isUnlawful {act := Act.parkOrStand, place := Place.boundaryLines, facility := Facility.privateOffstreet, displaysPlateOrPlacard := false} == true)

-- crosshatched area with placard, local (P03 P05 P06): (c)(2) applies even with placard
#guard (isUnlawful {act := Act.parkOrStand, place := Place.crosshatchedLoadingArea, facility := Facility.localOffstreet, displaysPlateOrPlacard := true} == true)

-- crosshatched area no placard, state (P03 P05 P06): (c)(2)
#guard (isUnlawful {act := Act.parkOrStand, place := Place.crosshatchedLoadingArea, facility := Facility.stateOffstreet, displaysPlateOrPlacard := false} == true)

-- crosshatched area with placard, private (P03 P05 P07): (c)(2) applies to private facilities too
#guard (isUnlawful {act := Act.parkOrStand, place := Place.crosshatchedLoadingArea, facility := Facility.privateOffstreet, displaysPlateOrPlacard := true} == true)

-- obstruct access to stall, state (P02 P06): (b) obstructing access
#guard (isUnlawful {act := Act.obstructAccess, place := Place.designatedStall, facility := Facility.stateOffstreet, displaysPlateOrPlacard := false} == true)

-- obstruct access to stall, private (P02 P07): (b) applies to private facilities
#guard (isUnlawful {act := Act.obstructAccess, place := Place.designatedStall, facility := Facility.privateOffstreet, displaysPlateOrPlacard := false} == true)

-- park elsewhere in state lot (P01 P03): not in a stall, on its lines, or in crosshatched area
#guard (isUnlawful {act := Act.parkOrStand, place := Place.elsewhere, facility := Facility.stateOffstreet, displaysPlateOrPlacard := false} == false)

-- no act at stall (P01 P02): neither parking/standing nor obstructing
#guard (isUnlawful {act := Act.none, place := Place.designatedStall, facility := Facility.stateOffstreet, displaysPlateOrPlacard := false} == false)

end CaliforniaLaw.VEH.S22507_8
