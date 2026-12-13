/-!
# Vehicle Code § 22348

Status: **passed**

## The law

Stats. 2004, Ch. 300, Sec. 1 (AB 2237, 2003-04 session). In force from 2005-01-01.

**P01** (a) Notwithstanding subdivision (b) of Section 22351, a person shall not drive a vehicle upon a highway with a speed limit established pursuant to Section 22349 or 22356 at a speed greater than that speed limit.

**P02** (b) A person who drives a vehicle upon a highway at a speed greater than 100 miles per hour is guilty of an infraction punishable, as follows:

**P03** (1) Upon a first conviction of a violation of this subdivision, by a fine of not to exceed five hundred dollars ($500).

**P04** The court may also suspend the privilege of the person to operate a motor vehicle for a period not to exceed 30 days pursuant to Section 13200.5.

**P05** (2) Upon a conviction under this subdivision of an offense that occurred within three years of a prior offense resulting in a conviction of an offense under this subdivision, by a fine of not to exceed seven hundred fifty dollars ($750).

**P06** The person’s privilege to operate a motor vehicle shall be suspended by the Department of Motor Vehicles pursuant to subdivision (a) of Section 13355.

**P07** (3) Upon a conviction under this subdivision of an offense that occurred within five years of two or more prior offenses resulting in convictions of offenses under this subdivision, by a fine of not to exceed one thousand dollars ($1,000).

**P08** The person’s privilege to operate a motor vehicle shall be suspended by the Department of Motor Vehicles pursuant to subdivision (b) of Section 13355.

**P09** (c) A vehicle subject to Section 22406 shall be driven in a lane designated pursuant to Section 21655, or if a lane has not been so designated, in the right-hand lane for traffic or as close as practicable to the right-hand edge or curb.

**P10** When overtaking and passing another vehicle proceeding in the same direction, the driver shall use either the designated lane, the lane to the immediate left of the right-hand lane, or the right-hand lane for traffic as permitted under this code.

**P11** If, however, specific lane or lanes have not been designated on a divided highway having four or more clearly marked lanes for traffic in one direction, a vehicle may also be driven in the lane to the immediate left of the right-hand lane, unless otherwise prohibited under this code.

**P12** This subdivision does not apply to a driver who is preparing for a left- or right-hand turn or who is in the process of entering into or exiting from a highway or to a driver who is required necessarily to drive in a lane other than the right-hand lane to continue on his or her intended route.
-/

/-!
## Choices made where the text is open

- P05/P07: "within three/five years of a prior offense" is read as the current offense date being on or before the anniversary of each prior offense date (as in the header). For P07 each of the two priors must itself be within five years. Please confirm.
- P03/P04: "first conviction" is read as the fallback tier (no qualifying prior within 3 or 5 years), as the header says. Older priors outside the windows do not stop the 30-day court suspension. Please confirm.
- P06/P08: DMV suspension under 13355(a) is tied to the P05 tier (75000) and under 13355(b) to the P07 tier (100000). A first-tier conviction has none. Please confirm.
- P10: when overtaking, the left-of-right lane is allowed (code 2) even if another provision prohibits it. The text says "as permitted under this code", which could mean a prohibition still applies. Plainest reading used.
- P11: "specific lane or lanes have not been designated" is read as laneDesignated21655 = false. Also P11 is applied only to vehicles subject to 22406, since it modifies subdivision (c).
- P10: when overtaking, "the designated lane" is allowed even if no lane is designated. Header code 2 does not distinguish.
- P01: subdivision (a) is not modelled because the header has no function for it. It would need a function returning whether the speed exceeds the limit.
- P02: maxFineCents also requires onHighway = true, because the text says "upon a highway". The header comment mentions only speed and conviction. Please confirm.
- Header: no field says whether the conviction is final or on appeal, or whether the prior conviction date matters. None added.
- Exactly on the 3- or 5-year anniversary of a prior offense (e.g. prior 2007-06-15, current 2010-06-15): the section does not say whether "within three/five years" includes the anniversary day.
- Two convicted priors both within three years: both P05 ($750, 13355(a)) and P07 ($1,000, 13355(b)) fit literally; the section does not say which one governs.
- Convicted priors exist but all fall outside the 3- and 5-year windows (or only one falls within 5 years and none within 3): this is not literally a "first conviction" under P03, yet neither P05 nor P07 applies, so the maximum fine and whether P04's 30-day court suspension is available are not stated.
- Overtaking on a highway where another provision prohibits the lane immediately left of the right-hand lane: P10 says "as permitted under this code", so whether that lane is still allowed is unclear.
- A prior offense dated after the current offense: "prior offense" and "within N years of" don't clearly say whether it counts.
-/

/-!
## Points a checker marked as unclear or missing

- P03/P04 cover only a 'first conviction'. A conviction whose earlier (b) convictions all fall outside the 3- and 5-year windows is not a first conviction, and no paragraph covers it expressly. The code puts it in the $500 tier and also gives the court the 30-day suspension power (P04). That is a reasonable fallback, but the text is silent.
- P05 and P07 overlap when there are two or more priors within 3 years. The code gives P07 precedence ($1,000 and 13355(b)). This is the natural reading.
- 'Within three/five years' — the code includes the anniversary day, and it counts a prior offense dated the same day as the current offense. For a prior on Feb 29, the anniversary in a non-leap year is taken as Feb 28 (Mar 1 is excluded). These are fair readings of the boundary.
- P10 says the overtaking driver may use the lane to the immediate left of the right-hand lane. The code allows this even when leftOfRightLaneProhibited is true. The phrase 'as permitted under this code' could qualify every option or only the right-hand lane. The code follows the second reading.
- Dates are not validated (e.g. month 13, Feb 30). Ordering is lexicographic, so invalid dates give answers that are meaningless but not contrary to the text.
- P01 (subdivision (a)) is not modeled by any function. Case has limitSetUnder22349Or22356 and speedLimitMph, but no definition uses them, so the Lean code gives no answer on whether (a) was violated (speed > limit on a highway whose limit was set under 22349/22356, with the 22351(b) defense excluded). Not a counterexample because no Lean answer exists to contradict, but the formalization of the section is incomplete.
- Speed is in whole tenths of a mph. A measured speed such as 100.04 mph is 'greater than 100' (P02) but cannot be entered without rounding to 1000, which the code treats as not over 100. Only matters for sub-tenth precision.
-/

namespace CaliforniaLaw.VEH.S22348

/-- A calendar date (Gregorian). -/
structure Date where
  /-- Four-digit year, e.g. 2024. -/
  year : Nat
  /-- Month number, 1 to 12. -/
  month : Nat
  /-- Day of month, 1 to 31. -/
  day : Nat
  deriving DecidableEq, Repr

/-- One earlier offense of driving over 100 mph under subdivision (b) (P02, P05, P07). -/
structure PriorOffense where
  /-- Date on which that earlier offense was committed (not the date of conviction). -/
  offenseDate : Date
  /-- True if that earlier offense resulted in a conviction of an offense under subdivision (b)
      (driving greater than 100 mph). False if there was no conviction (acquitted, dismissed, charges not
      pursued) or the conviction was for some other offense. -/
  convictedUnderB : Bool := false
  deriving DecidableEq, Repr

/-- The facts about one driver and one occasion of driving (P01 to P12). -/
structure Case where
  /-- Speed at which the person drove the vehicle, in TENTHS of a mile per hour, as measured
      (e.g. 100.5 mph is 1005; 100.0 mph is 1000). "Greater than 100 mph" means more than 1000
      here. Do not round the measured speed before entering it (P01, P02). -/
  speedTenthsMph : Nat := 0
  /-- True if the person drove the vehicle upon a highway (P01, P02). -/
  onHighway : Bool := true
  /-- True if the highway's speed limit was established pursuant to Section 22349 or 22356 (P01).
      Whether it was so established is taken as a given fact. -/
  limitSetUnder22349Or22356 : Bool := false
  /-- The posted speed limit of that highway in whole miles per hour (P01). Only meaningful when
      `limitSetUnder22349Or22356` is true. Compare with `speedTenthsMph` after multiplying by 10. -/
  speedLimitMph : Nat := 0
  /-- True if the person was convicted of the current offense under subdivision (b)
      (driving greater than 100 mph) (P03, P05, P07). The penalties apply only on conviction. -/
  convictedUnderB : Bool := false
  /-- Date on which the current offense was committed (P05, P07). -/
  offenseDate : Date := { year := 2005, month := 1, day := 1 }
  /-- All earlier offenses of the person under subdivision (b), each with its own offense date and
      whether it resulted in conviction (P05, P07). Empty if none. -/
  priors : List PriorOffense := []
  /-- True if the vehicle is subject to Section 22406 (a lane-restricted vehicle; decided by that
      section) (P09). -/
  subjectTo22406 : Bool := false
  /-- True if a lane has been designated for the vehicle pursuant to Section 21655 (P09). -/
  laneDesignated21655 : Bool := false
  /-- True if the driver is on a divided highway with four or more clearly marked lanes for traffic in
      one direction (P11). -/
  dividedHighwayFourPlusLanes : Bool := false
  /-- True if the driver is overtaking and passing another vehicle proceeding in the same direction
      (P10). -/
  overtaking : Bool := false
  /-- True if the driver is preparing for a left- or right-hand turn (P12). -/
  preparingToTurn : Bool := false
  /-- True if the driver is in the process of entering or exiting a highway (P12). -/
  enteringOrExitingHighway : Bool := false
  /-- True if the driver is necessarily required to drive in a lane other than the right-hand lane to
      continue on the intended route (P12). -/
  mustLeaveRightLaneForRoute : Bool := false
  /-- True if some other provision of the code prohibits driving in the lane to the immediate left of
      the right-hand lane (P11). -/
  leftOfRightLaneProhibited : Bool := false
  deriving DecidableEq, Repr

/-- Maximum fine in cents that the court may impose under subdivision (b) for the current conviction:
    $500 (50000) for a first conviction, $750 (75000) if the offense occurred within three years of a
    prior offense that resulted in a conviction under (b), $1,000 (100000) if within five years of two
    or more such prior offenses. Reading used: only priors with `convictedUnderB = true` count;
    "within N years" means the prior offense date is on or before the current offense date and no
    later than the same month and day N years after it (the anniversary day is included). The
    $500 tier is the fallback whenever neither the 3-year nor the 5-year condition is met, so a
    conviction whose only priors fall outside the windows (or that have no conviction) still gets
    $500. The 5-year/two-priors tier takes precedence over the 3-year tier. Returns 0 if the person was not convicted under (b) or did not drive
    over 100 mph. Does NOT cover fines for subdivision (a) violations, penalty assessments, or fees. -/
-- P02: "A person who drives a vehicle upon a highway at a speed greater than 100 miles per hour
--   is guilty of an infraction"  (highway and speed > 1000 tenths, plus conviction, required)
-- P03: "Upon a first conviction of a violation of this subdivision, by a fine of not to exceed
--   five hundred dollars ($500)."  (fallback tier 50000)
-- P05: "Upon a conviction under this subdivision of an offense that occurred within three years of
--   a prior offense resulting in a conviction of an offense under this subdivision, by a fine of
--   not to exceed seven hundred fifty dollars ($750)."  (75000)
-- P07: "Upon a conviction under this subdivision of an offense that occurred within five years of
--   two or more prior offenses resulting in convictions ... not to exceed ... ($1,000)."  (100000)
-- Plainest reading: each of the two priors must be within five years; highest tier wins.
def maxFineCents (c : Case) : Nat :=
  let le : Date → Date → Bool := fun a b =>
    decide (a.year < b.year) ||
      (decide (a.year = b.year) &&
        (decide (a.month < b.month) ||
          (decide (a.month = b.month) && decide (a.day ≤ b.day))))
  let within : Nat → PriorOffense → Bool := fun n p =>
    p.convictedUnderB && le p.offenseDate c.offenseDate &&
      le c.offenseDate
        ({ year := p.offenseDate.year + n, month := p.offenseDate.month, day := p.offenseDate.day } : Date)
  let n3 := (c.priors.filter (within 3)).length
  let n5 := (c.priors.filter (within 5)).length
  if c.convictedUnderB && c.onHighway && decide (c.speedTenthsMph > 1000) then
    if n5 ≥ 2 then 100000 else if n3 ≥ 1 then 75000 else 50000
  else 0

/-- Helper: penalty tier of the current conviction: 0 none, 1 first ($500), 2 three-year ($750),
    3 five-year ($1,000). Derived from `maxFineCents`. -/
def fineTier (c : Case) : Nat :=
  if maxFineCents c == 100000 then 3
  else if maxFineCents c == 75000 then 2
  else if maxFineCents c == 50000 then 1
  else 0

/-- Maximum number of days for which the court may suspend the person's driving privilege under
    P04 (Section 13200.5), applicable to a first conviction under (b): 30. Reading used: "first
    conviction" means the $500 fallback tier of `maxFineCents` (neither the 3-year nor the 5-year
    condition is met), even if older priors exist outside the windows. Returns 0 if no such court
    power applies (no conviction under (b), or the 3-year or 5-year tier applies). Does NOT cover the mandatory DMV suspension (see `dmvSuspensionSubdivision`). -/
-- P04: "The court may also suspend the privilege of the person to operate a motor vehicle for a
--   period not to exceed 30 days pursuant to Section 13200.5."  (attaches to paragraph (1) only)
def maxCourtSuspensionDays (c : Case) : Nat :=
  if fineTier c == 1 then 30 else 0

/-- Which subdivision of Section 13355 the DMV must suspend the person's driving privilege under for
    the current conviction: 1 means subdivision (a) (P06), 2 means subdivision (b) (P08), 0 means no
    DMV suspension is required by this section. Does NOT say how long the suspension lasts. -/
-- P06: "The person's privilege to operate a motor vehicle shall be suspended by the Department of
--   Motor Vehicles pursuant to subdivision (a) of Section 13355."  (paragraph (2) tier)
-- P08: "... pursuant to subdivision (b) of Section 13355."  (paragraph (3) tier)
def dmvSuspensionSubdivision (c : Case) : Nat :=
  if fineTier c == 2 then 1
  else if fineTier c == 3 then 2
  else 0

/-- Which lanes subdivision (c) allows the driver to use. Codes:
    0 = subdivision (c) does not restrict the driver (vehicle not subject to 22406, or the P12
        exemption applies: preparing for a turn, entering/exiting the highway, or necessarily
        required to use another lane for the route);
    1 = restricted to the designated lane, or if none designated the right-hand lane (or as close
        as practicable to the right-hand edge or curb) only;
    2 = restricted, but the lane immediately left of the right-hand lane is also allowed: either
        the driver is overtaking and passing (P10), or no lane is designated, the highway is
        divided with four or more marked lanes in the direction, and that lane is not prohibited
        (P11). Lanes further left are still not allowed.
    Does NOT say whether the driver actually complied. -/
-- P09: "A vehicle subject to Section 22406 shall be driven in a lane designated pursuant to
--   Section 21655, or if a lane has not been so designated, in the right-hand lane for traffic or
--   as close as practicable to the right-hand edge or curb."
-- P10: "When overtaking and passing another vehicle proceeding in the same direction, the driver
--   shall use either the designated lane, the lane to the immediate left of the right-hand lane,
--   or the right-hand lane" (plainest reading: allowed even if prohibited elsewhere; see questions)
-- P11: "If, however, specific lane or lanes have not been designated on a divided highway having
--   four or more clearly marked lanes for traffic in one direction, a vehicle may also be driven
--   in the lane to the immediate left of the right-hand lane, unless otherwise prohibited"
-- P12: "This subdivision does not apply to a driver who is preparing for a left- or right-hand
--   turn or who is in the process of entering into or exiting from a highway or to a driver who
--   is required necessarily to drive in a lane other than the right-hand lane ..."
def laneRestriction (c : Case) : Nat :=
  if !c.subjectTo22406 then 0
  else if c.preparingToTurn || c.enteringOrExitingHighway || c.mustLeaveRightLaneForRoute then 0
  else if c.overtaking then 2
  else if !c.laneDesignated21655 && c.dividedHighwayFourPlusLanes && !c.leftOfRightLaneProhibited then 2
  else 1

-- Tests (current offense date defaults to 2005-01-01)
#guard maxFineCents ({ convictedUnderB := true, speedTenthsMph := 1000 } : Case) == 0
#guard maxFineCents ({ convictedUnderB := true, speedTenthsMph := 1001 } : Case) == 50000
#guard maxFineCents ({ convictedUnderB := false, speedTenthsMph := 1001 } : Case) == 0
def mkPrior (y m d : Nat) (b : Bool) : PriorOffense :=
  PriorOffense.mk (Date.mk y m d) b

def mkCase (ps : List PriorOffense) : Case :=
  { convictedUnderB := true, speedTenthsMph := 1001, priors := ps }

-- prior exactly three years before: anniversary day included
#guard maxFineCents (mkCase [mkPrior 2002 1 1 true]) == 75000
-- prior one day over three years: falls back to $500
#guard maxFineCents (mkCase [mkPrior 2001 12 31 true]) == 50000
-- two priors within five years (one exactly five years back)
#guard maxFineCents (mkCase [mkPrior 2000 1 1 true, mkPrior 2001 12 31 true]) == 100000
-- one prior just over five years: only one counts in the five-year window
#guard maxFineCents (mkCase [mkPrior 1999 12 31 true, mkPrior 2002 1 1 true]) == 75000
-- prior without conviction does not count
#guard maxFineCents (mkCase [mkPrior 2004 6 1 false]) == 50000
-- court suspension and DMV suspension
#guard maxCourtSuspensionDays (mkCase []) == 30
#guard maxCourtSuspensionDays (mkCase [mkPrior 2002 1 1 true]) == 0
#guard dmvSuspensionSubdivision (mkCase [mkPrior 2002 1 1 true]) == 1
#guard dmvSuspensionSubdivision ({ convictedUnderB := true, speedTenthsMph := 1001 } : Case) == 0
-- lanes
#guard laneRestriction ({ subjectTo22406 := true } : Case) == 1
#guard laneRestriction ({ subjectTo22406 := false } : Case) == 0
#guard laneRestriction ({ subjectTo22406 := true, overtaking := true } : Case) == 2
#guard laneRestriction ({ subjectTo22406 := true, preparingToTurn := true } : Case) == 0
#guard laneRestriction ({ subjectTo22406 := true, dividedHighwayFourPlusLanes := true } : Case) == 2
#guard laneRestriction ({ subjectTo22406 := true, dividedHighwayFourPlusLanes := true, laneDesignated21655 := true } : Case) == 1
#guard laneRestriction ({ subjectTo22406 := true, dividedHighwayFourPlusLanes := true, leftOfRightLaneProhibited := true } : Case) == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 100.1 mph, convicted, no priors (P02 P03): over 100 mph, first conviction: up to $500
#guard (maxFineCents {speedTenthsMph := 1001, convictedUnderB := true, offenseDate := ⟨2010, 6, 15⟩} == 50000)

-- exactly 100.0 mph, convicted (P02): 100 is not greater than 100 mph
#guard (maxFineCents {speedTenthsMph := 1000, convictedUnderB := true, offenseDate := ⟨2010, 6, 15⟩} == 0)

-- 100.1 mph, not convicted (P02 P03): fine is imposed only upon conviction
#guard (maxFineCents {speedTenthsMph := 1001, convictedUnderB := false, offenseDate := ⟨2010, 6, 15⟩} == 0)

-- one convicted prior one day inside 3 years (P05): within three years of a prior offense resulting in conviction: $750
#guard (maxFineCents {speedTenthsMph := 1001, convictedUnderB := true, offenseDate := ⟨2010, 6, 15⟩, priors := [{offenseDate := ⟨2007, 6, 16⟩, convictedUnderB := true}]} == 75000)

-- one convicted prior one day outside 3 years (P03 P05): more than three years after the prior, so the $750 tier does not apply
#guard (maxFineCents {speedTenthsMph := 1001, convictedUnderB := true, offenseDate := ⟨2010, 6, 15⟩, priors := [{offenseDate := ⟨2007, 6, 14⟩, convictedUnderB := true}]} != 75000)

-- prior 2 years earlier without conviction (P03 P05): a prior that did not result in a conviction does not count; this is a first conviction
#guard (maxFineCents {speedTenthsMph := 1001, convictedUnderB := true, offenseDate := ⟨2010, 6, 15⟩, priors := [{offenseDate := ⟨2008, 6, 15⟩, convictedUnderB := false}]} == 50000)

-- convicted prior 2y + unconvicted prior 4y (P05 P07): only one prior resulted in conviction, so the two-prior tier does not apply; the 3-year tier does
#guard (maxFineCents {speedTenthsMph := 1001, convictedUnderB := true, offenseDate := ⟨2010, 6, 15⟩, priors := [{offenseDate := ⟨2008, 6, 15⟩, convictedUnderB := true}, {offenseDate := ⟨2006, 6, 15⟩, convictedUnderB := false}]} == 75000)

-- two convicted priors at 4 years and one day inside 5 years (P07): within five years of two prior convictions (neither within three years): $1,000
#guard (maxFineCents {speedTenthsMph := 1001, convictedUnderB := true, offenseDate := ⟨2010, 6, 15⟩, priors := [{offenseDate := ⟨2006, 6, 15⟩, convictedUnderB := true}, {offenseDate := ⟨2005, 6, 16⟩, convictedUnderB := true}]} == 100000)

-- convicted priors at 2 years and one day outside 5 years (P05 P07): only one prior within five years, so not the $1,000 tier; that one is within three years: $750
#guard (maxFineCents {speedTenthsMph := 1001, convictedUnderB := true, offenseDate := ⟨2010, 6, 15⟩, priors := [{offenseDate := ⟨2008, 6, 15⟩, convictedUnderB := true}, {offenseDate := ⟨2005, 6, 14⟩, convictedUnderB := true}]} == 75000)

-- court suspension, first conviction (P03 P04): first conviction: court may suspend up to 30 days
#guard (maxCourtSuspensionDays {speedTenthsMph := 1001, convictedUnderB := true, offenseDate := ⟨2010, 6, 15⟩} == 30)

-- court suspension, not convicted (P04): power arises only upon a first conviction
#guard (maxCourtSuspensionDays {speedTenthsMph := 1001, convictedUnderB := false, offenseDate := ⟨2010, 6, 15⟩} == 0)

-- court suspension, 3-year tier (P04 P05): P04 belongs to paragraph (1), first conviction only
#guard (maxCourtSuspensionDays {speedTenthsMph := 1001, convictedUnderB := true, offenseDate := ⟨2010, 6, 15⟩, priors := [{offenseDate := ⟨2008, 6, 15⟩, convictedUnderB := true}]} == 0)

-- DMV, 3-year tier (P05 P06): second conviction within 3 years: DMV suspends under 13355(a)
#guard (dmvSuspensionSubdivision {speedTenthsMph := 1001, convictedUnderB := true, offenseDate := ⟨2010, 6, 15⟩, priors := [{offenseDate := ⟨2008, 6, 15⟩, convictedUnderB := true}]} == 1)

-- DMV, 5-year two-prior tier (P07 P08): within five years of two prior convictions: DMV suspends under 13355(b)
#guard (dmvSuspensionSubdivision {speedTenthsMph := 1001, convictedUnderB := true, offenseDate := ⟨2010, 6, 15⟩, priors := [{offenseDate := ⟨2006, 6, 15⟩, convictedUnderB := true}, {offenseDate := ⟨2005, 12, 15⟩, convictedUnderB := true}]} == 2)

-- DMV, first conviction (P03 P06): no mandatory DMV suspension for a first conviction
#guard (dmvSuspensionSubdivision {speedTenthsMph := 1001, convictedUnderB := true, offenseDate := ⟨2010, 6, 15⟩} == 0)

-- lane: vehicle not subject to 22406 (P09): subdivision (c) covers only vehicles subject to 22406
#guard (laneRestriction {subjectTo22406 := false, dividedHighwayFourPlusLanes := true} == 0)

-- lane: subject, plain case (P09): designated lane or right-hand lane only
#guard (laneRestriction {subjectTo22406 := true} == 1)

-- lane: subject, overtaking (P10): when passing, lane immediately left of right-hand lane is allowed
#guard (laneRestriction {subjectTo22406 := true, overtaking := true} == 2)

-- lane: overtaking with designated lane (P10): P10 lets the passing driver use the designated lane or the lane to the immediate left of the right-hand lane
#guard (laneRestriction {subjectTo22406 := true, overtaking := true, laneDesignated21655 := true} == 2)

-- lane: divided 4+ lanes, none designated (P11): may also use the lane immediately left of the right-hand lane
#guard (laneRestriction {subjectTo22406 := true, dividedHighwayFourPlusLanes := true} == 2)

-- lane: divided 4+ lanes but lane designated (P09 P11): P11 applies only if lanes have not been designated
#guard (laneRestriction {subjectTo22406 := true, dividedHighwayFourPlusLanes := true, laneDesignated21655 := true} == 1)

-- lane: divided 4+ lanes, that lane prohibited (P11): unless otherwise prohibited under this code
#guard (laneRestriction {subjectTo22406 := true, dividedHighwayFourPlusLanes := true, leftOfRightLaneProhibited := true} == 1)

-- lane: preparing to turn while overtaking (P10 P12): subdivision does not apply to a driver preparing for a turn
#guard (laneRestriction {subjectTo22406 := true, preparingToTurn := true, overtaking := true} == 0)

-- lane: entering/exiting, or route requires other lane (P12): both are P12 exemptions
#guard (laneRestriction {subjectTo22406 := true, enteringOrExitingHighway := true} == 0 && laneRestriction {subjectTo22406 := true, mustLeaveRightLaneForRoute := true} == 0)

end CaliforniaLaw.VEH.S22348
