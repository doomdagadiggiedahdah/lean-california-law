/-!
# Civil Code § 1950

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** One who hires part of a room for a dwelling is entitled to the whole of the room, notwithstanding any agreement to the contrary; and if a landlord lets a room as a dwelling for more than one family, the person to whom he first lets any part of it is entitled to the possession of the whole room for the term agreed upon, and every tenant in the building, under the same landlord, is relieved from all obligation to pay rent to him while such double letting of any room continues.
-/

/-!
## Choices made where the text is open

- The text says "every tenant in the building" is relieved of rent while the double letting continues. I read this literally, so it includes the first tenant, who is entitled to the whole room. Please confirm.
- "More than one family" and "while such double letting continues" are taken as given facts (roomLetToMoreThanOneFamily). How the double letting ends is not modelled.
- The text says "the person to whom he first lets any part of it" with no condition that the person hired it as a dwelling. I require hiredPartOfRoomAsDwelling for entitlement, as the header says.
-/

/-!
## Points a checker marked as unclear or missing

- relievedOfRent keys on roomLetToMoreThanOneFamily, documented as 'the room' (the Case is framed around a tenant of part of a room). P01 relieves every tenant in the building under the same landlord while double letting of ANY room continues. The code is right only if the caller sets this flag to true for a tenant whose own unit is a different room from the double-let one. The definition of relievedOfRent does not otherwise depend on the tenant's own room, so the code itself does not answer wrongly.
- P01 says first that anyone who hires part of a room is entitled to the whole room, and then gives the whole room only to the first lessee when the room is double let. The code applies the first-lessee rule while double letting continues. That is a fair way to fit the two clauses together.
-/

namespace CaliforniaLaw.CIV.S1950

/-- Facts about a tenant of part of a room (CIV 1950). -/
structure Case where
  /-- P01: this tenant hired part of a room for a dwelling. -/
  hiredPartOfRoomAsDwelling : Bool := false
  /-- P01: the landlord has let the room as a dwelling to more than one family, and that double letting continues. -/
  roomLetToMoreThanOneFamily : Bool := false
  /-- P01: this tenant was the first to whom the landlord let any part of the room. -/
  firstToHirePartOfRoom : Bool := false
  /-- P01: this person is a tenant in the building under the same landlord who made the double letting. -/
  tenantInBuildingUnderSameLandlord : Bool := false
  deriving DecidableEq, Repr

/-- 1 if this tenant is entitled to possession of the whole room for the agreed term: hired part of the room as a dwelling and (the room is not double let, or this tenant was first to hire part of it); else 0. Any agreement to the contrary is ignored. -/
/- "One who hires part of a room for a dwelling is entitled to the whole of the room, notwithstanding any agreement to the contrary; and if a landlord lets a room as a dwelling for more than one family, the person to whom he first lets any part of it is entitled to the possession of the whole room for the term agreed upon" -/
def entitledToWholeRoom (c : Case) : Nat :=
  if c.hiredPartOfRoomAsDwelling && (!c.roomLetToMoreThanOneFamily || c.firstToHirePartOfRoom) then 1 else 0

/-- 1 if this tenant is relieved of all obligation to pay rent to the landlord: the room is let to more than one family (double letting continues) and the person is a tenant in the building under that landlord; else 0. -/
/- "every tenant in the building, under the same landlord, is relieved from all obligation to pay rent to him while such double letting of any room continues." -/
def relievedOfRent (c : Case) : Nat :=
  if c.roomLetToMoreThanOneFamily && c.tenantInBuildingUnderSameLandlord then 1 else 0

-- Tests
#guard entitledToWholeRoom {} == 0
#guard entitledToWholeRoom { hiredPartOfRoomAsDwelling := true } == 1
#guard entitledToWholeRoom { hiredPartOfRoomAsDwelling := true, roomLetToMoreThanOneFamily := true } == 0
#guard entitledToWholeRoom { hiredPartOfRoomAsDwelling := true, roomLetToMoreThanOneFamily := true, firstToHirePartOfRoom := true } == 1
#guard entitledToWholeRoom { roomLetToMoreThanOneFamily := true, firstToHirePartOfRoom := true } == 0
#guard relievedOfRent {} == 0
#guard relievedOfRent { tenantInBuildingUnderSameLandlord := true } == 0
#guard relievedOfRent { roomLetToMoreThanOneFamily := true } == 0
#guard relievedOfRent { roomLetToMoreThanOneFamily := true, tenantInBuildingUnderSameLandlord := true } == 1
#guard relievedOfRent { roomLetToMoreThanOneFamily := true, tenantInBuildingUnderSameLandlord := true, firstToHirePartOfRoom := true } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- part of room, no double letting (P01): one who hires part of a room for a dwelling is entitled to the whole room
#guard (entitledToWholeRoom {hiredPartOfRoomAsDwelling := true} == 1)

-- did not hire part of room (P01): entitlement only for one who hires part of a room as a dwelling
#guard (entitledToWholeRoom {hiredPartOfRoomAsDwelling := false} == 0)

-- double let, first tenant (P01): the person to whom he first lets any part is entitled to the whole room
#guard (entitledToWholeRoom {hiredPartOfRoomAsDwelling := true, roomLetToMoreThanOneFamily := true, firstToHirePartOfRoom := true} == 1)

-- double let, later tenant (P01): only the first is entitled when double let
#guard (entitledToWholeRoom {hiredPartOfRoomAsDwelling := true, roomLetToMoreThanOneFamily := true, firstToHirePartOfRoom := false} == 0)

-- double let, first flag but not hired as dwelling (P01): must have hired part of the room for a dwelling
#guard (entitledToWholeRoom {hiredPartOfRoomAsDwelling := false, roomLetToMoreThanOneFamily := true, firstToHirePartOfRoom := true, tenantInBuildingUnderSameLandlord := true} == 0)

-- tenant in building during double letting (P01): every tenant in the building under same landlord relieved of rent
#guard (relievedOfRent {roomLetToMoreThanOneFamily := true, tenantInBuildingUnderSameLandlord := true} == 1)

-- no double letting (P01): relief only while double letting continues
#guard (relievedOfRent {hiredPartOfRoomAsDwelling := true, roomLetToMoreThanOneFamily := false, tenantInBuildingUnderSameLandlord := true} == 0)

-- double letting, not tenant of that landlord in building (P01): relief is for tenants in the building under the same landlord
#guard (relievedOfRent {roomLetToMoreThanOneFamily := true, tenantInBuildingUnderSameLandlord := false} == 0)

-- first tenant of double-let room is relieved too (P01): every tenant includes the first; both rights apply
#guard (entitledToWholeRoom {hiredPartOfRoomAsDwelling := true, roomLetToMoreThanOneFamily := true, firstToHirePartOfRoom := true, tenantInBuildingUnderSameLandlord := true} == 1 && relievedOfRent {hiredPartOfRoomAsDwelling := true, roomLetToMoreThanOneFamily := true, firstToHirePartOfRoom := true, tenantInBuildingUnderSameLandlord := true} == 1)

-- second tenant of double-let room (P01): not entitled to the whole room, but relieved of rent
#guard (entitledToWholeRoom {hiredPartOfRoomAsDwelling := true, roomLetToMoreThanOneFamily := true, firstToHirePartOfRoom := false, tenantInBuildingUnderSameLandlord := true} == 0 && relievedOfRent {hiredPartOfRoomAsDwelling := true, roomLetToMoreThanOneFamily := true, firstToHirePartOfRoom := false, tenantInBuildingUnderSameLandlord := true} == 1)

-- tenant elsewhere in building (P01): every tenant in the building is relieved even if not in that room
#guard (entitledToWholeRoom {roomLetToMoreThanOneFamily := true, tenantInBuildingUnderSameLandlord := true} == 0 && relievedOfRent {roomLetToMoreThanOneFamily := true, tenantInBuildingUnderSameLandlord := true} == 1)

-- nothing true (P01): no conditions met
#guard (entitledToWholeRoom {} == 0 && relievedOfRent {} == 0)

end CaliforniaLaw.CIV.S1950
