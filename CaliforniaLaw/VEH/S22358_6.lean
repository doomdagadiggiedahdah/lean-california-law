/-!
# Vehicle Code § 22358.6

Status: **passed with doubts**

## The law

Stats. 2025, Ch. 287, Sec. 2 (AB 1014, 2025-26 session). In force from 2026-01-01.

**P01** (a) The Department of Transportation shall, in the next scheduled revision, revise and thereafter maintain the California Manual on Uniform Traffic Control Devices to require the Department of Transportation or a local authority to round speed limits to the nearest five miles per hour of the 85th percentile of the free-flowing traffic.

**P02** (b) In cases in which the speed limit needs to be rounded down to the nearest five miles per hour increment of the 85th-percentile speed, the Department of Transportation or a local authority may lower the speed limit by five miles per hour from the nearest
five-mile-per-hour increment of the 85th-percentile speed, in compliance with Sections 627 and 22358.5 and the California Manual on Uniform Traffic Control Devices, as it read on March 30, 2021, if the reasons for the lower speed limit are documented in an engineering and traffic survey.

**P03** The Department of Transportation or a local authority may also take into consideration Sections 22353, 22353.2, 22353.3, 22353.4, and 22353.5, if applicable.

**P04** (c) In cases in which the speed limit needs to be rounded up to the nearest five-mile-per-hour increment of the 85th-percentile speed, the Department of Transportation or a local authority may decide to instead round down the speed limit to the lower five-mile-per-hour increment.

**P05** If the speed limit is rounded down pursuant to this subdivision, the speed limit shall not be reduced
any further pursuant to subdivision (b).

**P06** (d) In addition to subdivisions (b) and (c), the Department of Transportation or a local authority may additionally lower the speed limit as provided in Section 22358.7.

**P07** (e) The total reduction in the speed limit pursuant to subdivisions (a) to (d), inclusive, shall not exceed 12.4 miles per hour from the 85th-percentile speed.

**P08** (f) Notwithstanding subdivisions (a) to (e), inclusive, the Department of Transportation or a local authority may retain the currently adopted speed limit as provided in
Section 22358.8 without further reduction, or restore the immediately prior adopted speed limit as provided in Section 22358.8 without further reduction.
-/

/-!
## Doubts

- Subdivision (b) allows the extra 5 mph reduction only if it is made in compliance with Sections 627 and 22358.5 and the California MUTCD as it read on March 30, 2021, AND the reasons are documented in an engineering and traffic survey. The facts carry only the documentation condition (surveyDocumentsLowerLimit). No field says whether the reduction complies with those sections and the 2021 manual, so the extra step is allowed whenever a survey documents reasons. For example: 85th percentile is 37 mph, which rounds down to 35. A survey documents reasons for 30 mph, but the reasons are conditions readily apparent to the driver, so the reduction does not comply with Section 22358.5. The section does not allow 30 mph through (b). The facts would give 30 as the lowest permitted limit.
-/

/-!
## Choices made where the text is open

- 12.4 mph cap: the section also says limits are rounded to multiples of 5 mph. I take the lowest allowed limit as the lowest multiple of 5 mph that is not more than 12.4 mph below the 85th-percentile speed. A court could read the cap differently when the two do not line up.
- (b) says "rounded down" cases. When the 85th-percentile speed is exactly on a five-mph increment, nothing is rounded; I followed the header and treated it as the "at or below" case, so (b) can apply.
- When the 85th-percentile speed is exactly halfway between two increments (for example 32.5 mph), "nearest" is not defined; I rely on the nearestIncrementIsAbove fact.
- If nearestIncrementIsAbove is true and the authority did not choose to round down, I gave no (b) reduction, because (b) speaks only of rounding down. The text is not explicit.
- The Section 22358.7 reduction is supplied in tenths and I did not require it to be a multiple of 5 mph; the result is rounded up to a multiple of 5 mph.
- Retaining or restoring a limit under (f) / Section 22358.8 is ignored by lowestPermittedLimit (the header says so); whether (f) can exceed the 12.4 mph cap is not modelled.
- Whether the limit must also satisfy Sections 627, 22358.5 and the California MUTCD "as it read on March 30, 2021", and the duty on Caltrans to revise the manual in (a), are not modelled.
- Round-up case where the authority did not choose to round down (choseRoundDownInsteadOfUp false): whether the "lowest permitted" is the upper increment (the choice as made) or the lower increment (the option available).
- 85th-percentile speeds exactly halfway between increments (e.g. 67.5 mph): the nearest increment is undefined.
- Section 22358.7 reductions that are not a multiple of 5 mph: how the result is brought to a five-mph increment.
- When the 22358.7 reduction would breach the 12.4 mph cap: whether the reduction is partially used (next multiple of 5 within the cap, as assumed in the answers) is the header's reading; whether 22358.7 itself permits partial use is not stated in this section.
-/

/-!
## Points a checker marked as unclear or missing

- when the 85th percentile is exactly a multiple of 5, the code still allows the (b) 5 mph reduction (45.0 with a survey gives 40). It is debatable whether that case 'needs to be rounded down'.
- the tie direction at x2.5/x7.5 is left to the input flag nearestIncrementIsAbove. The text does not settle ties.
- the size of a 22358.7 reduction, the 627/22358.5/MUTCD-2021 compliance conditions in (b), the optional 22353.x considerations (P03), and the retain/restore option under 22358.8 (P08) are all external. (f) is ignored by lowestPermittedLimit, even though it can yield a limit below the (a)-(e) floor.
- the model is inconsistent if nearestIncrementIsAbove is true while p85 is an exact multiple of 5. Then (c) lowers from the exact value.
-/

namespace CaliforniaLaw.VEH.S22358_6

/-- Facts about one speed-limit decision on a road segment (VEH 22358.6). All speeds are in tenths of a mile per hour, so 12.4 mph is 124. -/
structure Case where
  /-- The 85th-percentile speed of free-flowing traffic, in tenths of mph (P01). -/
  p85Tenths : Nat := 0
  /-- True if the nearest five-mph increment of the 85th-percentile speed is above the 85th-percentile speed, so rounding to it means rounding up (P04). False if it is at or below it (P02). -/
  nearestIncrementIsAbove : Bool := false
  /-- True if the reasons for a lower speed limit are documented in an engineering and traffic survey (P02). -/
  reasonsDocumentedInSurvey : Bool := false
  /-- True if the authority chose under subdivision (c) to round down instead of up to the lower five-mph increment (P04). When true, no further reduction under subdivision (b) is allowed (P05). -/
  choseRoundDownInsteadOfUp : Bool := false
  /-- True if the authority wants to use the additional lowering allowed by Section 22358.7 (P06). -/
  useSection22358_7 : Bool := false
  /-- The additional reduction, in tenths of mph, that Section 22358.7 would allow if used. It is looked up elsewhere; 0 if none (P06). -/
  section22358_7ReductionTenths : Nat := 0
  /-- The currently adopted speed limit in whole mph, if the authority retains it under Section 22358.8 (P08). None if not retained. -/
  retainedLimitMph : Option Nat := none
  /-- The immediately prior adopted speed limit in whole mph, if the authority restores it under Section 22358.8 (P08). None if not restored. -/
  restoredPriorLimitMph : Option Nat := none
  deriving DecidableEq, Repr

/-- The lowest speed limit, in whole mph, that the authority may adopt for this case under subdivisions (a) to (e): a multiple of five mph, reduced from the 85th-percentile speed by no more than 12.4 mph in total. If the section lets the authority retain or restore a limit under (f), that limit is not counted as a violation, but this function still gives the lowest limit under (a) to (e). It does NOT decide whether the Section 22358.7, 22358.8, 627 or 22358.5 conditions are met. -/
/- (a) round "to the nearest five miles per hour of the 85th percentile". (b) "In cases in which the speed
   limit needs to be rounded down ... the ... local authority may lower the speed limit by five miles per
   hour from the nearest five-mile-per-hour increment ... if the reasons ... are documented in an
   engineering and traffic survey." (c) "In cases in which the speed limit needs to be rounded up ... may
   decide to instead round down ... to the lower five-mile-per-hour increment. If the speed limit is rounded
   down pursuant to this subdivision, the speed limit shall not be reduced any further pursuant to
   subdivision (b)." (d) "may additionally lower the speed limit as provided in Section 22358.7." (e) "The
   total reduction ... shall not exceed 12.4 miles per hour from the 85th-percentile speed." (f) retaining or
   restoring a limit is outside this calculation and ignored here.
   Steps (tenths of mph): nearest increment N (from the flag; exactly on an increment stays put); (c) or (b)
   lowers by 50; (d) lowers by the stated reduction; then the result cannot be below p85 - 124, and since
   limits are multiples of 5 mph it is rounded up to the next multiple of 50 tenths; result in whole mph. -/
def lowestPermittedLimit (c : Case) : Nat :=
  let r := c.p85Tenths % 50
  let base := c.p85Tenths - r
  let nearest :=
    if r == 0 then c.p85Tenths
    else if c.nearestIncrementIsAbove then base + 50
    else base
  let afterBC :=
    if c.nearestIncrementIsAbove then
      (if c.choseRoundDownInsteadOfUp then nearest - 50 else nearest)
    else if c.reasonsDocumentedInSurvey then nearest - 50
    else nearest
  let afterD := if c.useSection22358_7 then afterBC - c.section22358_7ReductionTenths else afterBC
  let raw := max afterD (c.p85Tenths - 124)
  (raw + 49) / 50 * 5

-- plain rounding down (45.0 stays 45)
#guard lowestPermittedLimit { p85Tenths := 450 } == 45
-- rounded down from 47.0
#guard lowestPermittedLimit { p85Tenths := 470 } == 45
-- (b): documented, 5 mph lower
#guard lowestPermittedLimit { p85Tenths := 470, reasonsDocumentedInSurvey := true } == 40
#guard lowestPermittedLimit { p85Tenths := 450, reasonsDocumentedInSurvey := true } == 40
-- rounding up: 48.0 goes to 50
#guard lowestPermittedLimit { p85Tenths := 480, nearestIncrementIsAbove := true } == 50
-- (c): chose to round down
#guard lowestPermittedLimit { p85Tenths := 480, nearestIncrementIsAbove := true, choseRoundDownInsteadOfUp := true } == 45
-- (c) blocks (b)
#guard lowestPermittedLimit { p85Tenths := 480, nearestIncrementIsAbove := true, choseRoundDownInsteadOfUp := true, reasonsDocumentedInSurvey := true } == 45
-- (b) does not apply when rounding up without choosing to round down
#guard lowestPermittedLimit { p85Tenths := 480, nearestIncrementIsAbove := true, reasonsDocumentedInSurvey := true } == 50
-- (d): 22358.7 adds 5 mph
#guard lowestPermittedLimit { p85Tenths := 450, reasonsDocumentedInSurvey := true, useSection22358_7 := true, section22358_7ReductionTenths := 50 } == 35
-- 22358.7 not used: reduction ignored
#guard lowestPermittedLimit { p85Tenths := 450, section22358_7ReductionTenths := 50 } == 45
-- (e): cap binds. p85 35.0: 35 - 5 - 10 = 20 but floor is 22.6, so 25
#guard lowestPermittedLimit { p85Tenths := 350, reasonsDocumentedInSurvey := true, useSection22358_7 := true, section22358_7ReductionTenths := 100 } == 25
-- cap at exactly a multiple of five: p85 37.4 gives 25.0 floor
#guard lowestPermittedLimit { p85Tenths := 374, reasonsDocumentedInSurvey := true, useSection22358_7 := true, section22358_7ReductionTenths := 100 } == 25
-- one tenth higher p85 (37.5): floor 25.1, so 30
#guard lowestPermittedLimit { p85Tenths := 375, reasonsDocumentedInSurvey := true, useSection22358_7 := true, section22358_7ReductionTenths := 100 } == 30
#guard lowestPermittedLimit {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 67.3 rounds down, no survey (P01): nearest 5 mph is 65; no (b) lowering without documented reasons
#guard (lowestPermittedLimit ({p85Tenths := 673, nearestIncrementIsAbove := false} : Case) == 65)

-- 67.3 rounds down, survey documented (P02): may lower 5 mph from 65
#guard (lowestPermittedLimit ({p85Tenths := 673, nearestIncrementIsAbove := false, reasonsDocumentedInSurvey := true} : Case) == 60)

-- 67.3, survey, 22358.7 adds 5 mph (P02 P06 P07): 65-5-5=55; total reduction 12.3 <= 12.4
#guard (lowestPermittedLimit ({p85Tenths := 673, nearestIncrementIsAbove := false, reasonsDocumentedInSurvey := true, useSection22358_7 := true, section22358_7ReductionTenths := 50} : Case) == 55)

-- 67.4, survey, 22358.7 5 mph: exactly 12.4 (P07): 67.4-55=12.4, not exceeding the cap
#guard (lowestPermittedLimit ({p85Tenths := 674, nearestIncrementIsAbove := false, reasonsDocumentedInSurvey := true, useSection22358_7 := true, section22358_7ReductionTenths := 50} : Case) == 55)

-- 62.4, survey, 22358.7 5 mph: exactly 12.4 (P07): 60-5-5=50; 62.4-50=12.4
#guard (lowestPermittedLimit ({p85Tenths := 624, nearestIncrementIsAbove := false, reasonsDocumentedInSurvey := true, useSection22358_7 := true, section22358_7ReductionTenths := 50} : Case) == 50)

-- 62.3, survey, 22358.7 5 mph (P07): reduction 12.3
#guard (lowestPermittedLimit ({p85Tenths := 623, nearestIncrementIsAbove := false, reasonsDocumentedInSurvey := true, useSection22358_7 := true, section22358_7ReductionTenths := 50} : Case) == 50)

-- 67.3, 22358.7 10 mph capped (P06 P07): 50 would be 17.3 below; lowest multiple of 5 within 12.4 of 67.3 is 55
#guard (lowestPermittedLimit ({p85Tenths := 673, nearestIncrementIsAbove := false, reasonsDocumentedInSurvey := true, useSection22358_7 := true, section22358_7ReductionTenths := 100} : Case) == 55)

-- 65.0 exact, survey (P02): increment equals p85; lower 5
#guard (lowestPermittedLimit ({p85Tenths := 650, nearestIncrementIsAbove := false, reasonsDocumentedInSurvey := true} : Case) == 60)

-- 65.0 exact, no survey (P01): no reduction
#guard (lowestPermittedLimit ({p85Tenths := 650, nearestIncrementIsAbove := false} : Case) == 65)

-- 65.0, survey, 22358.7 10 mph capped (P07): 50 is 15 below; 55 is 10 below
#guard (lowestPermittedLimit ({p85Tenths := 650, nearestIncrementIsAbove := false, reasonsDocumentedInSurvey := true, useSection22358_7 := true, section22358_7ReductionTenths := 100} : Case) == 55)

-- 67.6 rounds up, chose round down, survey (P04 P05): 70 rounded down to 65; no further (b) reduction
#guard (lowestPermittedLimit ({p85Tenths := 676, nearestIncrementIsAbove := true, choseRoundDownInsteadOfUp := true, reasonsDocumentedInSurvey := true} : Case) == 65)

-- 67.6 round down plus 22358.7 5 mph (P04 P06): 65-5=60; reduction 7.6
#guard (lowestPermittedLimit ({p85Tenths := 676, nearestIncrementIsAbove := true, choseRoundDownInsteadOfUp := true, useSection22358_7 := true, section22358_7ReductionTenths := 50} : Case) == 60)

-- 67.6 round down plus 22358.7 10 mph over cap (P04 P06 P07): 55 is 12.6 below 67.6, over 12.4
#guard (lowestPermittedLimit ({p85Tenths := 676, nearestIncrementIsAbove := true, choseRoundDownInsteadOfUp := true, useSection22358_7 := true, section22358_7ReductionTenths := 100} : Case) == 60)

-- 77.6 round down plus 22358.7 5 mph (P04 P06): 80 -> 75 under (c), no (b), 22358.7 -> 70; reduction 7.6
#guard (lowestPermittedLimit ({p85Tenths := 776, nearestIncrementIsAbove := true, choseRoundDownInsteadOfUp := true, reasonsDocumentedInSurvey := true, useSection22358_7 := true, section22358_7ReductionTenths := 50} : Case) == 70)

-- 22358.7 amount given but not used (P06): authority not using 22358.7
#guard (lowestPermittedLimit ({p85Tenths := 673, nearestIncrementIsAbove := false, reasonsDocumentedInSurvey := true, useSection22358_7 := false, section22358_7ReductionTenths := 50} : Case) == 60)

-- 22358.7 used with zero reduction (P06): nothing extra
#guard (lowestPermittedLimit ({p85Tenths := 673, nearestIncrementIsAbove := false, reasonsDocumentedInSurvey := true, useSection22358_7 := true, section22358_7ReductionTenths := 0} : Case) == 60)

-- retained limit does not change result (P08): function gives lowest under (a)-(e) regardless of (f)
#guard (lowestPermittedLimit ({p85Tenths := 673, nearestIncrementIsAbove := false, reasonsDocumentedInSurvey := true, retainedLimitMph := (some 70 : Option Nat)} : Case) == 60)

-- restored prior limit does not change result (P08): function gives lowest under (a)-(e) regardless of (f)
#guard (lowestPermittedLimit ({p85Tenths := 673, nearestIncrementIsAbove := false, reasonsDocumentedInSurvey := true, restoredPriorLimitMph := (some 75 : Option Nat)} : Case) == 60)

end CaliforniaLaw.VEH.S22358_6
