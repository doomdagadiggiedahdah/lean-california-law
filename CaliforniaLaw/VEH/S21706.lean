/-!
# Vehicle Code § 21706

Status: **passed**

## The law

Stats. 1972, Ch. 46. In force from between 1972-01-01 and 1974-01-01 (exact day not in files).

**P01** No motor vehicle, except an authorized emergency vehicle, shall follow within 300 feet of any authorized emergency vehicle being operated under the provisions of Section 21055.

**P02** This section shall not apply to a police or traffic officer when serving as an escort within the purview of Section 21057.
-/

/-!
## Choices made where the text is open

- "Within 300 feet" was read as 300 feet or less (exactly 300 counts). Confirm.
- What counts as "follow" (a distance-only test was used, no time or intent element) is left to a court.
- The escort exemption (P02) was read as covering only the officer's own vehicle, as the header models it.
-/

/-!
## Points a checker marked as unclear or missing

- P01 — 'within 300 feet' is coded to include exactly 300 feet. This is fair.
- P01 — distance is a whole number of feet, so a distance such as 300.5 feet cannot be expressed.
-/

namespace CaliforniaLaw.VEH.S21706

/-- Facts about one vehicle following another. -/
structure Case where
  /-- The following vehicle is a motor vehicle (P01). -/
  followerIsMotorVehicle : Bool := true
  /-- The following vehicle is an authorized emergency vehicle (P01). -/
  followerIsAuthorizedEmergency : Bool := false
  /-- The followed vehicle is an authorized emergency vehicle being operated under Section 21055 (P01). -/
  followedIsEmergencyUnder21055 : Bool := false
  /-- Distance behind the emergency vehicle, in feet (P01). -/
  distanceFeet : Nat := 0
  /-- The follower is a police or traffic officer serving as an escort within the purview of Section 21057 (P02). -/
  followerIsOfficerEscortUnder21057 : Bool := false
  deriving DecidableEq, Repr

/-- Whether the following violates the section: a motor vehicle that is not an authorized emergency vehicle follows within 300 feet of an emergency vehicle operated under Section 21055, and is not an officer escorting under Section 21057. Not covered: penalties. -/
/- P01: "No motor vehicle, except an authorized emergency vehicle, shall follow within 300 feet of any authorized emergency vehicle being operated under the provisions of Section 21055."
   P02: "This section shall not apply to a police or traffic officer when serving as an escort within the purview of Section 21057."
   Reading: "within 300 feet" includes exactly 300 feet. -/
def violatesSection (c : Case) : Bool :=
  c.followerIsMotorVehicle && !c.followerIsAuthorizedEmergency
    && c.followedIsEmergencyUnder21055 && decide (c.distanceFeet ≤ 300)
    && !c.followerIsOfficerEscortUnder21057

#guard violatesSection { followedIsEmergencyUnder21055 := true, distanceFeet := 300 } = true
#guard violatesSection { followedIsEmergencyUnder21055 := true, distanceFeet := 301 } = false
#guard violatesSection { followedIsEmergencyUnder21055 := true, distanceFeet := 299 } = true
#guard violatesSection { followedIsEmergencyUnder21055 := true, distanceFeet := 0 } = true
#guard violatesSection { followedIsEmergencyUnder21055 := true, distanceFeet := 100, followerIsAuthorizedEmergency := true } = false
#guard violatesSection { followedIsEmergencyUnder21055 := true, distanceFeet := 100, followerIsOfficerEscortUnder21057 := true } = false
#guard violatesSection { followedIsEmergencyUnder21055 := false, distanceFeet := 100 } = false
#guard violatesSection { followerIsMotorVehicle := false, followedIsEmergencyUnder21055 := true, distanceFeet := 100 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- car 100 ft behind emergency vehicle (P01): motor vehicle within 300 feet of emergency vehicle under 21055
#guard (violatesSection {followedIsEmergencyUnder21055 := true, distanceFeet := 100} == true)

-- exactly 300 ft (P01): 300 feet is within 300 feet
#guard (violatesSection {followedIsEmergencyUnder21055 := true, distanceFeet := 300} == true)

-- 299 ft (P01): under 300 feet
#guard (violatesSection {followedIsEmergencyUnder21055 := true, distanceFeet := 299} == true)

-- 301 ft (P01): beyond 300 feet
#guard (violatesSection {followedIsEmergencyUnder21055 := true, distanceFeet := 301} == false)

-- 1000 ft (P01): far beyond 300 feet
#guard (violatesSection {followedIsEmergencyUnder21055 := true, distanceFeet := 1000} == false)

-- 0 ft (P01): right behind is within 300 feet
#guard (violatesSection {followedIsEmergencyUnder21055 := true, distanceFeet := 0} == true)

-- follower is emergency vehicle (P01): authorized emergency vehicles are excepted
#guard (violatesSection {followerIsAuthorizedEmergency := true, followedIsEmergencyUnder21055 := true, distanceFeet := 100} == false)

-- followed vehicle not under 21055 (P01): rule applies only to emergency vehicle operated under 21055
#guard (violatesSection {followedIsEmergencyUnder21055 := false, distanceFeet := 100} == false)

-- follower not a motor vehicle (P01): rule applies to motor vehicles
#guard (violatesSection {followerIsMotorVehicle := false, followedIsEmergencyUnder21055 := true, distanceFeet := 100} == false)

-- officer escort (P01 P02): section does not apply to officer escort under 21057
#guard (violatesSection {followedIsEmergencyUnder21055 := true, distanceFeet := 100, followerIsOfficerEscortUnder21057 := true} == false)

-- officer escort at 301 ft (P01 P02): both outside distance and excepted
#guard (violatesSection {followedIsEmergencyUnder21055 := true, distanceFeet := 301, followerIsOfficerEscortUnder21057 := true} == false)

-- emergency follower and escort at 300 ft (P01 P02): both exceptions apply
#guard (violatesSection {followerIsAuthorizedEmergency := true, followedIsEmergencyUnder21055 := true, distanceFeet := 300, followerIsOfficerEscortUnder21057 := true} == false)

end CaliforniaLaw.VEH.S21706
