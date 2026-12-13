/-!
# Vehicle Code § 22349

Status: **passed**

## The law

Stats. 1999, Ch. 724, Sec. 41 (AB 1650, 1999-00 session). In force from 2000-01-01.

**P01** (a) Except as provided in Section 22356, no person may drive a vehicle upon a highway at a speed greater than 65 miles per hour.

**P02** (b) Notwithstanding any other provision of law, no person may drive a vehicle upon a two-lane, undivided highway at a speed greater than 55 miles per hour unless that highway, or portion thereof, has been posted for a higher speed by the Department of Transportation or appropriate local agency upon the basis of an engineering and traffic survey.

**P03** For purposes of this subdivision, the following apply:

**P04** (1) A two-lane, undivided highway is a highway with not more than one through lane of travel in each direction.

**P05** (2) Passing lanes may not be considered when determining the number of through lanes.

**P06** (c) It is the intent of the Legislature that there be reasonable signing on affected two-lane, undivided highways described in subdivision (b) in continuing the 55 miles-per-hour speed limit, including placing signs at county boundaries to the extent possible, and at other appropriate locations.
-/

/-!
## Choices made where the text is open

- P02: when a two-lane undivided highway is posted higher than 55 by DOT/local agency on a survey, I made the limit fall back to subdivision (a) (65, or no limit under this section if Section 22356 applies). The text does not say the posted number itself becomes the limit here. Please confirm.
- P02: "posted for a higher speed" is read as: posting present, made by DOT or local agency, based on a survey, and limitMph strictly greater than 55. A posting of exactly 55 does not lift the 55 limit.
- P04/P05: lane count is read as through lanes minus passing lanes, at most 1 in each direction. If the passing lanes count exceeds the through lanes (bad data), the result is 0 lanes, which still counts as two-lane.
- P01: if the vehicle is not on a highway, I return no limit. The header says so, but the text of (b) is also limited to highways.
- The list of facts: no missing facts found.
- A direction with zero through lanes (e.g. a one-lane one-way highway): P04 says "not more than one through lane in each direction", which 0 satisfies by count, but whether such a road is a "two-lane" highway is open to doubt.
- More passing lanes than total lanes listed (passingLanes > throughLanes): the input itself makes no sense, so the section gives no answer.
- A higher posting that is above 65 (e.g. 70) on a two-lane highway: it lifts the 55 limit, but whether this section then gives 65 or yields to the posted figure is outside what (a) and (b) say by themselves (the header points to 65, but I left it out to be safe).
-/

/-!
## Points a checker marked as unclear or missing

- speed is recorded in whole tenths of a mph. A speed such as 65.04 mph is 'greater than 65' under P01 but cannot be represented separately from 65.0, so the code would treat it as no violation. This only matters at sub-tenth precision.
-/

namespace CaliforniaLaw.VEH.S22349

/-- A posted speed limit sign on the stretch of highway where the vehicle is driven (P02). -/
structure Posting where
  /-- The posted limit, in miles per hour (P02). -/
  limitMph : Nat := 0
  /-- True if the posting was made by the Department of Transportation or an appropriate local agency (P02). -/
  postedByDotOrLocalAgency : Bool := false
  /-- True if the posting was made on the basis of an engineering and traffic survey (P02). -/
  basedOnEngineeringAndTrafficSurvey : Bool := false
  deriving DecidableEq, Repr

/-- One occasion of driving. All cases are assumed to be driving on or after 2000-01-01,
    the date this text came into force; earlier driving is not covered. -/
structure Case where
  /-- True if the vehicle is being driven upon a highway (P01, P02). -/
  onHighway : Bool := true
  /-- Speed of the vehicle in tenths of a mile per hour (e.g. 654 means 65.4 mph), the exact
      measured speed (P01, P02). The section forbids any speed greater than the limit, so
      65.4 mph exceeds 65. -/
  speedTenthsMph : Nat := 0
  /-- True if Section 22356 (another section, not given here) provides an exception that applies
      to this driving. A single yes/no fact decided outside this section. Per P01 it
      excepts only subdivision (a); it does not affect (b) (P02: "notwithstanding any other
      provision of law"). -/
  section22356Applies : Bool := false
  /-- Number of through lanes in direction 1 at this spot, counting passing lanes too (P04, P05). -/
  throughLanesDir1 : Nat := 1
  /-- Of the lanes counted in `throughLanesDir1`, how many are passing lanes (P05). -/
  passingLanesDir1 : Nat := 0
  /-- Number of through lanes in the opposite direction at this spot, counting passing lanes too (P04, P05). -/
  throughLanesDir2 : Nat := 1
  /-- Of the lanes counted in `throughLanesDir2`, how many are passing lanes (P05). -/
  passingLanesDir2 : Nat := 0
  /-- The posting covering this highway or portion of it, if any; none if not posted (P02). -/
  posting : Option Posting := none
  deriving DecidableEq, Repr

/-- Maximum speed in whole miles per hour that this section allows for this driving.
    Under P04 a "two-lane, undivided highway" is defined only by lane count: not more than one
    through lane in each direction, not counting passing lanes (P05); any physical median is
    irrelevant. Subdivision (b) gives 55 on such a highway unless posted higher by DOT/local agency
    on an engineering and traffic survey (then the 55 limit does not apply); (b) applies even when
    Section 22356 applies. Otherwise (a) gives 65, except `none` when Section 22356 applies
    (the exception to (a) only) or the vehicle is not on a highway: this section then gives no limit.
    Does NOT cover posted limits lower than these, other sections, or the signing intent in (c),
    which creates no limit. -/
-- P04: "A two-lane, undivided highway is a highway with not more than one through lane of
--   travel in each direction."
-- P05: "Passing lanes may not be considered when determining the number of through lanes."
-- P02: "(b) Notwithstanding any other provision of law, no person may drive a vehicle upon a
--   two-lane, undivided highway at a speed greater than 55 miles per hour unless that highway,
--   or portion thereof, has been posted for a higher speed by the Department of Transportation
--   or appropriate local agency upon the basis of an engineering and traffic survey."
-- P01: "(a) Except as provided in Section 22356, no person may drive a vehicle upon a highway
--   at a speed greater than 65 miles per hour."
-- Plainest reading (see the open points above): a valid higher posting only lifts (b); then (a) applies.
def maxSpeedMph (c : Case) : Option Nat :=
  let twoLane : Bool :=
    (c.throughLanesDir1 - c.passingLanesDir1 ≤ 1) &&
    (c.throughLanesDir2 - c.passingLanesDir2 ≤ 1)
  let postedHigher : Bool :=
    match c.posting with
    | none => false
    | some p => p.postedByDotOrLocalAgency && p.basedOnEngineeringAndTrafficSurvey && 55 < p.limitMph
  if c.onHighway = false then none
  else if twoLane && !postedHigher then some 55
  else if c.section22356Applies then none
  else some 65

/-- True if the driving violates subdivision (a) or (b): the speed in `speedTenthsMph` is strictly
    greater than the maximum from `maxSpeedMph` (times 10). False when no limit applies under this
    section. Does NOT cover penalties, other sections, or whether signing under (c) was adequate. -/
-- P01/P02: "no person may drive ... at a speed greater than" the limit (strictly greater).
def violatesLimit (c : Case) : Bool :=
  match maxSpeedMph c with
  | none => false
  | some m => decide (m * 10 < c.speedTenthsMph)

-- Tests
-- two-lane default (1 lane each way): 55 limit
#guard maxSpeedMph {} = some 55
#guard violatesLimit { speedTenthsMph := 550 } = false
#guard violatesLimit { speedTenthsMph := 551 } = true
#guard violatesLimit { speedTenthsMph := 549 } = false
-- multi-lane: 65 limit
#guard violatesLimit { throughLanesDir1 := 2, speedTenthsMph := 650 } = false
#guard violatesLimit { throughLanesDir1 := 2, speedTenthsMph := 651 } = true
-- passing lane not counted: still two-lane
#guard maxSpeedMph { throughLanesDir1 := 2, passingLanesDir1 := 1 } = some 55
-- 22356 excepts (a) only, not (b)
#guard maxSpeedMph { throughLanesDir1 := 2, section22356Applies := true } = none
#guard maxSpeedMph { section22356Applies := true } = some 55
-- posting higher, valid: falls to (a)
#guard maxSpeedMph { posting := some { limitMph := 65, postedByDotOrLocalAgency := true, basedOnEngineeringAndTrafficSurvey := true } } = some 65
-- posting without survey does not lift 55
#guard maxSpeedMph { posting := some { limitMph := 65, postedByDotOrLocalAgency := true } } = some 55
-- not on a highway
#guard violatesLimit { onHighway := false, speedTenthsMph := 900 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default two-lane, no posting (P02 P04): one through lane each way, not posted higher: 55
#guard (maxSpeedMph {} == some 55)

-- multi-lane highway 65 (P01 P04): two through lanes each way is not two-lane undivided; (a) gives 65
#guard (maxSpeedMph {throughLanesDir1 := 2, throughLanesDir2 := 2} == some 65)

-- two lanes one direction only (P01 P04): more than one through lane in one direction: not two-lane undivided
#guard (maxSpeedMph {throughLanesDir1 := 2, throughLanesDir2 := 1} == some 65)

-- two lanes in other direction only (P01 P04): more than one through lane in direction 2: not two-lane undivided
#guard (maxSpeedMph {throughLanesDir1 := 1, throughLanesDir2 := 2} == some 65)

-- passing lane not counted dir1 (P02 P04 P05): 2 lanes minus 1 passing lane = 1 through lane each way: two-lane undivided
#guard (maxSpeedMph {throughLanesDir1 := 2, passingLanesDir1 := 1} == some 55)

-- passing lane but still two through lanes (P01 P04 P05): 3 minus 1 passing = 2 through lanes: not two-lane undivided
#guard (maxSpeedMph {throughLanesDir1 := 3, passingLanesDir1 := 1} == some 65)

-- posted 65 by DOT on survey (P01 P02): posted higher than 55 by DOT on survey: 55 rule lifted, (a) gives 65
#guard (maxSpeedMph {posting := some {limitMph := 65, postedByDotOrLocalAgency := true, basedOnEngineeringAndTrafficSurvey := true}} == some 65)

-- posted 56 by DOT on survey (P01 P02): 56 is higher than 55: (b) does not apply, (a) gives 65 per header
#guard (maxSpeedMph {posting := some {limitMph := 56, postedByDotOrLocalAgency := true, basedOnEngineeringAndTrafficSurvey := true}} == some 65)

-- posted exactly 55 on survey (P02): 55 is not a higher speed; 55 limit remains
#guard (maxSpeedMph {posting := some {limitMph := 55, postedByDotOrLocalAgency := true, basedOnEngineeringAndTrafficSurvey := true}} == some 55)

-- posted 65 without survey (P02): posting must be on basis of engineering and traffic survey
#guard (maxSpeedMph {posting := some {limitMph := 65, postedByDotOrLocalAgency := true, basedOnEngineeringAndTrafficSurvey := false}} == some 55)

-- posted 65 not by DOT/agency (P02): posting must be by DOT or appropriate local agency
#guard (maxSpeedMph {posting := some {limitMph := 65, postedByDotOrLocalAgency := false, basedOnEngineeringAndTrafficSurvey := true}} == some 55)

-- 22356 on multi-lane: no limit (P01): (a) is subject to Section 22356 exception
#guard (maxSpeedMph {throughLanesDir1 := 2, throughLanesDir2 := 2, section22356Applies := true} == (none : Option Nat))

-- 22356 on two-lane: still 55 (P01 P02): (b) applies notwithstanding any other provision of law
#guard (maxSpeedMph {section22356Applies := true} == some 55)

-- 22356 on two-lane posted higher: no limit (P01 P02): (b) lifted by posting; (a) excepted by 22356
#guard (maxSpeedMph {section22356Applies := true, posting := some {limitMph := 65, postedByDotOrLocalAgency := true, basedOnEngineeringAndTrafficSurvey := true}} == (none : Option Nat))

-- not on highway (P01 P02): both subdivisions apply only upon a highway
#guard (maxSpeedMph {onHighway := false} == (none : Option Nat))

-- 55.1 on two-lane violates (P02): 551 > 550
#guard (violatesLimit {speedTenthsMph := 551} == true)

-- 55.0 on two-lane ok (P02): not greater than 55
#guard (violatesLimit {speedTenthsMph := 550} == false)

-- 54.9 on two-lane ok (P02): below 55
#guard (violatesLimit {speedTenthsMph := 549} == false)

-- 65.1 on multi-lane violates (P01): 651 > 650
#guard (violatesLimit {throughLanesDir1 := 2, throughLanesDir2 := 2, speedTenthsMph := 651} == true)

-- 65.0 on multi-lane ok (P01): not greater than 65
#guard (violatesLimit {throughLanesDir1 := 2, throughLanesDir2 := 2, speedTenthsMph := 650} == false)

-- 64.9 on multi-lane ok (P01): below 65
#guard (violatesLimit {throughLanesDir1 := 2, throughLanesDir2 := 2, speedTenthsMph := 649} == false)

-- 60 on posted-higher two-lane ok (P01 P02): 55 limit lifted; 60 under 65
#guard (violatesLimit {speedTenthsMph := 600, posting := some {limitMph := 65, postedByDotOrLocalAgency := true, basedOnEngineeringAndTrafficSurvey := true}} == false)

-- 60 with 22356 on two-lane violates (P01 P02): (b) still applies; 600 > 550
#guard (violatesLimit {speedTenthsMph := 600, section22356Applies := true} == true)

-- fast with 22356 on multi-lane no violation (P01): no limit under this section
#guard (violatesLimit {throughLanesDir1 := 2, throughLanesDir2 := 2, section22356Applies := true, speedTenthsMph := 800} == false)

end CaliforniaLaw.VEH.S22349
