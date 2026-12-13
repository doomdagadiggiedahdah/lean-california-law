/-!
# Vehicle Code § 21704

Status: **passed**

## The law

Stats. 1969, Ch. 226. In force from between 1969-01-01 and 1971-01-01 (exact day not in files).

**P01** (a) The driver of any motor vehicle subject to the speed restriction of Section 22406 that is operated outside of a business or residence district, shall keep the vehicle he is driving at a distance of not less than 300 feet to the rear of any other motor vehicle subject to such speed restriction which is preceding it.

**P02** (b) The provisions of this section shall not prevent overtaking and passing nor shall they apply upon a highway with two or more lanes for traffic in the direction of travel.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says the section 'shall not prevent overtaking and passing'. The code turns the 300 ft duty off entirely while overtaking, which is a fair reading.
-/

namespace CaliforniaLaw.VEH.S21704

/-- Facts about a driver following another vehicle (VEH 21704). -/
structure Case where
  /-- The following vehicle is a motor vehicle subject to the speed restriction of Section 22406 (P01). -/
  followerSubjectTo22406 : Bool := false
  /-- The preceding vehicle is a motor vehicle subject to the same restriction (P01). -/
  leaderSubjectTo22406 : Bool := false
  /-- The following vehicle is operated outside a business or residence district (P01). -/
  outsideBusinessOrResidenceDistrict : Bool := false
  /-- The highway has two or more lanes for traffic in the direction of travel (P02). -/
  twoOrMoreLanesSameDirection : Bool := false
  /-- The driver is overtaking and passing (P02). -/
  isOvertakingAndPassing : Bool := false
  deriving DecidableEq, Repr

/-- Minimum distance in feet the following vehicle must keep to the rear of the preceding vehicle under this section: 300 if it applies, otherwise 0 (P01, P02).
Does NOT cover any other following-distance rule. -/
/- P01: "shall keep the vehicle he is driving at a distance of not less than 300 feet to the rear of any other motor vehicle subject to such speed restriction which is preceding it."
   P02: "shall not prevent overtaking and passing nor shall they apply upon a highway with two or more lanes for traffic in the direction of travel."
   Reading: both exceptions switch the rule off. -/
def min_following_distance_feet (c : Case) : Nat :=
  if c.followerSubjectTo22406 && c.leaderSubjectTo22406 && c.outsideBusinessOrResidenceDistrict
     && !c.twoOrMoreLanesSameDirection && !c.isOvertakingAndPassing
  then 300 else 0

#guard min_following_distance_feet { followerSubjectTo22406 := true, leaderSubjectTo22406 := true, outsideBusinessOrResidenceDistrict := true } = 300
#guard min_following_distance_feet { leaderSubjectTo22406 := true, outsideBusinessOrResidenceDistrict := true } = 0
#guard min_following_distance_feet { followerSubjectTo22406 := true, outsideBusinessOrResidenceDistrict := true } = 0
#guard min_following_distance_feet { followerSubjectTo22406 := true, leaderSubjectTo22406 := true } = 0
#guard min_following_distance_feet { followerSubjectTo22406 := true, leaderSubjectTo22406 := true, outsideBusinessOrResidenceDistrict := true, twoOrMoreLanesSameDirection := true } = 0
#guard min_following_distance_feet { followerSubjectTo22406 := true, leaderSubjectTo22406 := true, outsideBusinessOrResidenceDistrict := true, isOvertakingAndPassing := true } = 0
#guard min_following_distance_feet {} = 0
#guard min_following_distance_feet { followerSubjectTo22406 := true, leaderSubjectTo22406 := true, outsideBusinessOrResidenceDistrict := true, twoOrMoreLanesSameDirection := false, isOvertakingAndPassing := false } = 300

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- both subject, outside district, one lane (P01): 300 feet rule applies
#guard (min_following_distance_feet {followerSubjectTo22406 := true, leaderSubjectTo22406 := true, outsideBusinessOrResidenceDistrict := true} == 300)

-- explicit no passing, one lane (P01 P02): no exception
#guard (min_following_distance_feet {followerSubjectTo22406 := true, leaderSubjectTo22406 := true, outsideBusinessOrResidenceDistrict := true, twoOrMoreLanesSameDirection := false, isOvertakingAndPassing := false} == 300)

-- two lanes same direction (P02): does not apply on highway with two or more lanes in direction
#guard (min_following_distance_feet {followerSubjectTo22406 := true, leaderSubjectTo22406 := true, outsideBusinessOrResidenceDistrict := true, twoOrMoreLanesSameDirection := true} == 0)

-- overtaking and passing (P02): does not prevent overtaking and passing
#guard (min_following_distance_feet {followerSubjectTo22406 := true, leaderSubjectTo22406 := true, outsideBusinessOrResidenceDistrict := true, isOvertakingAndPassing := true} == 0)

-- two lanes and overtaking (P02): both exceptions
#guard (min_following_distance_feet {followerSubjectTo22406 := true, leaderSubjectTo22406 := true, outsideBusinessOrResidenceDistrict := true, twoOrMoreLanesSameDirection := true, isOvertakingAndPassing := true} == 0)

-- follower not subject (P01): driver must be of a vehicle subject to 22406
#guard (min_following_distance_feet {followerSubjectTo22406 := false, leaderSubjectTo22406 := true, outsideBusinessOrResidenceDistrict := true} == 0)

-- leader not subject (P01): preceding vehicle must be subject to restriction
#guard (min_following_distance_feet {followerSubjectTo22406 := true, leaderSubjectTo22406 := false, outsideBusinessOrResidenceDistrict := true} == 0)

-- inside district (P01): applies only outside business or residence district
#guard (min_following_distance_feet {followerSubjectTo22406 := true, leaderSubjectTo22406 := true, outsideBusinessOrResidenceDistrict := false} == 0)

-- all defaults (P01): no conditions met
#guard (min_following_distance_feet {} == 0)

-- inside district and two lanes (P01 P02): fails both
#guard (min_following_distance_feet {followerSubjectTo22406 := true, leaderSubjectTo22406 := true, outsideBusinessOrResidenceDistrict := false, twoOrMoreLanesSameDirection := true} == 0)

-- neither vehicle subject (P01): neither subject to 22406
#guard (min_following_distance_feet {followerSubjectTo22406 := false, leaderSubjectTo22406 := false, outsideBusinessOrResidenceDistrict := true} == 0)

-- leader not subject and overtaking (P01 P02): fails
#guard (min_following_distance_feet {followerSubjectTo22406 := true, leaderSubjectTo22406 := false, outsideBusinessOrResidenceDistrict := true, isOvertakingAndPassing := true} == 0)

end CaliforniaLaw.VEH.S21704
