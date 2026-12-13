/-!
# Vehicle Code § 21754

Status: **passed**

## The law

Stats. 2010, Ch. 491, Sec. 39 (SB 1318, 2009-10 session). In force from 2011-01-01.

**P01** The driver of a vehicle may overtake and pass to the right of another vehicle only under the following conditions:

**P02** (a) When the vehicle overtaken is making or about to make a left turn.

**P03** (b) Upon a highway within a business or residence district with unobstructed pavement of sufficient width for two or
more lines of moving vehicles in the direction of travel.

**P04** (c) Upon any highway outside of a business or residence district with unobstructed pavement of sufficient width and clearly marked for two or more lines of moving traffic in the direction of travel.

**P05** (d) Upon a one-way street.

**P06** (e) Upon a highway divided into two roadways where traffic is restricted to one direction upon each of such roadways.

**P07** The provisions of this section shall not relieve the driver of a slow moving vehicle from the duty to drive as closely as practicable to the right hand edge of the roadway.
-/

/-!
## Choices made where the text is open

- P04: "sufficient width and clearly marked for two or more lines" - I read both width and marking as required outside a district. It could mean only the marking is needed.
- P03 and P04: "unobstructed pavement" is read as a requirement in both (b) and (c); (a), (d) and (e) need no unobstructed pavement.
-/

/-!
## Points a checker marked as unclear or missing

- P07 (the slow-moving vehicle's duty to keep right) is not modeled. It does not change whether passing on the right is allowed.
-/

namespace CaliforniaLaw.VEH.S21754

/-- Where the passing takes place (P03, P04). -/
inductive District where
  /-- Upon a highway within a business or residence district (P03). -/
  | businessOrResidence
  /-- Upon a highway outside a business or residence district (P04). -/
  | outside
  deriving DecidableEq, Repr

/-- A driver passing another vehicle on its right. -/
structure Case where
  /-- The vehicle overtaken is making or about to make a left turn (P02, (a)). -/
  overtakenTurningLeft : Bool := false
  /-- Whether the highway is in a business or residence district or outside one (P03, P04). -/
  district : District := District.businessOrResidence
  /-- The pavement is unobstructed (P03, P04). -/
  pavementUnobstructed : Bool := true
  /-- The pavement is wide enough for two or more lines of moving vehicles in the direction of travel (P03, P04). -/
  pavementWideEnoughForTwoLines : Bool := false
  /-- The pavement is clearly marked for two or more lines of moving traffic in the direction of travel (P04, (c)). Needed only outside a district. -/
  clearlyMarkedTwoOrMoreLines : Bool := false
  /-- The passing is on a one-way street (P05, (d)). -/
  oneWayStreet : Bool := false
  /-- The highway is divided into two roadways with traffic restricted to one direction on each roadway (P06, (e)). -/
  dividedTwoRoadwaysOneWayEach : Bool := false
  deriving DecidableEq, Repr

/-- True if the driver may overtake and pass on the right under this section's list of conditions (P01-P06). Does not cover whether the passing is safe, or the slow-moving driver's duty to keep right (P07), which this section leaves unchanged. -/
/- "The driver of a vehicle may overtake and pass to the right of another vehicle only under the following conditions:" - any one of (a) to (e) suffices.
   "(a) When the vehicle overtaken is making or about to make a left turn."
   "(b) Upon a highway within a business or residence district with unobstructed pavement of sufficient width for two or more lines of moving vehicles"
   "(c) Upon any highway outside of a business or residence district with unobstructed pavement of sufficient width and clearly marked for two or more lines of moving traffic"
   "(d) Upon a one-way street."
   "(e) Upon a highway divided into two roadways where traffic is restricted to one direction upon each of such roadways." -/
def mayPassOnRight (c : Case) : Bool :=
  let inDistrictOk : Bool :=
    match c.district with
    | District.businessOrResidence => c.pavementUnobstructed && c.pavementWideEnoughForTwoLines
    | District.outside => false
  let outsideOk : Bool :=
    match c.district with
    | District.outside => c.pavementUnobstructed && c.pavementWideEnoughForTwoLines && c.clearlyMarkedTwoOrMoreLines
    | District.businessOrResidence => false
  c.overtakenTurningLeft || inDistrictOk || outsideOk || c.oneWayStreet || c.dividedTwoRoadwaysOneWayEach

#guard mayPassOnRight ({} : Case) == false
#guard mayPassOnRight ({ overtakenTurningLeft := true } : Case) == true
#guard mayPassOnRight ({ pavementWideEnoughForTwoLines := true } : Case) == true
#guard mayPassOnRight ({ pavementWideEnoughForTwoLines := true, pavementUnobstructed := false } : Case) == false
#guard mayPassOnRight ({ district := District.outside, pavementWideEnoughForTwoLines := true } : Case) == false
#guard mayPassOnRight ({ district := District.outside, pavementWideEnoughForTwoLines := true, clearlyMarkedTwoOrMoreLines := true } : Case) == true
#guard mayPassOnRight ({ district := District.outside, pavementWideEnoughForTwoLines := true, clearlyMarkedTwoOrMoreLines := true, pavementUnobstructed := false } : Case) == false
#guard mayPassOnRight ({ district := District.outside, clearlyMarkedTwoOrMoreLines := true } : Case) == false
#guard mayPassOnRight ({ district := District.outside, oneWayStreet := true } : Case) == true
#guard mayPassOnRight ({ dividedTwoRoadwaysOneWayEach := true, pavementUnobstructed := false } : Case) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default, narrow pavement (P01 P03): no condition met
#guard (mayPassOnRight {} == false)

-- district, wide unobstructed (P03): (b)
#guard (mayPassOnRight {pavementWideEnoughForTwoLines := true} == true)

-- district, wide but obstructed (P03): needs unobstructed
#guard (mayPassOnRight {pavementWideEnoughForTwoLines := true, pavementUnobstructed := false} == false)

-- district, marked but not wide (P03): needs sufficient width
#guard (mayPassOnRight {clearlyMarkedTwoOrMoreLines := true} == false)

-- outside, wide, not marked (P04): outside needs clear marking
#guard (mayPassOnRight {district := District.outside, pavementWideEnoughForTwoLines := true} == false)

-- outside, wide and marked (P04): (c)
#guard (mayPassOnRight {district := District.outside, pavementWideEnoughForTwoLines := true, clearlyMarkedTwoOrMoreLines := true} == true)

-- outside, marked not wide (P04): needs width
#guard (mayPassOnRight {district := District.outside, clearlyMarkedTwoOrMoreLines := true} == false)

-- outside, wide marked obstructed (P04): needs unobstructed
#guard (mayPassOnRight {district := District.outside, pavementWideEnoughForTwoLines := true, clearlyMarkedTwoOrMoreLines := true, pavementUnobstructed := false} == false)

-- overtaken turning left (P02): (a)
#guard (mayPassOnRight {overtakenTurningLeft := true} == true)

-- turning left, outside, obstructed (P02): (a) alone suffices
#guard (mayPassOnRight {overtakenTurningLeft := true, district := District.outside, pavementUnobstructed := false} == true)

-- one-way street (P05): (d)
#guard (mayPassOnRight {oneWayStreet := true} == true)

-- one-way street outside (P05): (d) alone suffices
#guard (mayPassOnRight {oneWayStreet := true, district := District.outside} == true)

-- divided highway (P06): (e)
#guard (mayPassOnRight {dividedTwoRoadwaysOneWayEach := true, district := District.outside} == true)

-- outside, nothing (P01 P04): no condition met
#guard (mayPassOnRight {district := District.outside} == false)

end CaliforniaLaw.VEH.S21754
