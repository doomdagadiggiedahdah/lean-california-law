/-!
# Vehicle Code § 21294

Status: **passed**

## The law

Stats. 2016, Ch. 86, Sec. 302 (SB 1171, 2015-16 session). In force from 2017-01-01.

**P01** (a) An electrically motorized board shall only operate upon a highway designated with a speed limit of 35 miles per hour or less, unless the electrically motorized board is operated entirely within a designated Class II or Class IV bikeway.

**P02** (b) A person shall not operate an electrically motorized board upon a highway, bikeway, or any other public bicycle path, sidewalk, or trail, at a speed in excess of 15 miles per hour.

**P03** (c) Notwithstanding subdivision (b), a person shall not operate an electrically motorized board at a speed greater than is reasonable or prudent having due regard for weather, visibility, pedestrian and vehicular traffic, and the surface and width of the highway, bikeway, public
bicycle path, sidewalk, or trail, and in no event at a speed that endangers the safety of any person or property.
-/

/-!
## Choices made where the text is open

- P03(c): "and in no event at a speed that endangers the safety" is read as a separate ground, so unreasonable speed OR endangering speed is a violation (not both required). Confirm.
- P01(a): "35 miles per hour or less" is read as limit <= 35 allowed; exactly 35 is not a violation.
- P01(a): when onHighway is false, subdivision (a) is taken not to apply.
- P03: "reasonable or prudent" is a court-style judgment; the flag is taken as given.
- Speed rules when `onHighway := false`: the case has no field saying whether the board was on a bikeway, path, sidewalk or trail, or on some other place the section does not reach, so those situations are left out.
-/

/-!
## Points a checker marked as unclear or missing

- there is no fact for whether the board is on a highway, bikeway, public bicycle path, sidewalk or trail for P02. The 15 mph cap is applied wherever speedMph is given, and the field's documentation scopes it to those places.
-/

namespace CaliforniaLaw.VEH.S21294

/-- An operation of an electrically motorized board (P01-P03). -/
structure Case where
  /-- True if operating upon a highway (P01). -/
  onHighway : Bool := true
  /-- Posted speed limit of the highway in miles per hour (P01). -/
  highwaySpeedLimitMph : Nat := 25
  /-- True if the board is operated entirely within a designated Class II or Class IV bikeway (P01). -/
  entirelyInClassIIOrIVBikeway : Bool := false
  /-- Operating speed in miles per hour, on a highway, bikeway, public bicycle path, sidewalk or trail (P02). -/
  speedMph : Nat := 0
  /-- True if the speed is greater than reasonable or prudent having due regard for weather,
visibility, traffic, and surface and width of the way (P03). A court-style yes/no. -/
  speedUnreasonableOrImprudent : Bool := false
  /-- True if the speed endangers the safety of any person or property (P03). -/
  endangersSafety : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the operation violates subdivision (a) (highway with limit over 35 mph and not entirely
in a Class II/IV bikeway), else 0. -/
/- P01: "An electrically motorized board shall only operate upon a highway designated with a speed limit of
   35 miles per hour or less, unless the electrically motorized board is operated entirely within a designated
   Class II or Class IV bikeway." -/
def violatesRoadRestriction (c : Case) : Nat :=
  if c.onHighway && decide (c.highwaySpeedLimitMph > 35) && !c.entirelyInClassIIOrIVBikeway then 1 else 0

/-- 1 if the operation violates subdivision (b) or (c) (speed over 15 mph, or unreasonable,
imprudent or endangering speed), else 0. Does NOT cover penalties. -/
/- P02 (b): "A person shall not operate an electrically motorized board upon a highway, bikeway, or any other
   public bicycle path, sidewalk, or trail, at a speed in excess of 15 miles per hour."
   P03 (c): "Notwithstanding subdivision (b), a person shall not operate ... at a speed greater than is reasonable
   or prudent ..., and in no event at a speed that endangers the safety of any person or property."
   (reading: each is a separate ground.) -/
def violatesSpeedRule (c : Case) : Nat :=
  if decide (c.speedMph > 15) || c.speedUnreasonableOrImprudent || c.endangersSafety then 1 else 0

#guard violatesRoadRestriction {} = 0
#guard violatesRoadRestriction { highwaySpeedLimitMph := 35 } = 0
#guard violatesRoadRestriction { highwaySpeedLimitMph := 36 } = 1
#guard violatesRoadRestriction { highwaySpeedLimitMph := 45, entirelyInClassIIOrIVBikeway := true } = 0
#guard violatesRoadRestriction { onHighway := false, highwaySpeedLimitMph := 45 } = 0
#guard violatesSpeedRule {} = 0
#guard violatesSpeedRule { speedMph := 15 } = 0
#guard violatesSpeedRule { speedMph := 16 } = 1
#guard violatesSpeedRule { speedMph := 5, speedUnreasonableOrImprudent := true } = 1
#guard violatesSpeedRule { speedMph := 5, endangersSafety := true } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- limit 35 exactly (P01): 35 mph or less allowed
#guard (violatesRoadRestriction {highwaySpeedLimitMph := 35} == 0)

-- limit 34 (P01): under 35
#guard (violatesRoadRestriction {highwaySpeedLimitMph := 34} == 0)

-- limit 36 (P01): over 35, not in bikeway
#guard (violatesRoadRestriction {highwaySpeedLimitMph := 36} == 1)

-- limit 36 in Class II/IV bikeway (P01): bikeway exception
#guard (violatesRoadRestriction {highwaySpeedLimitMph := 36, entirelyInClassIIOrIVBikeway := true} == 0)

-- limit 55 in bikeway (P01): bikeway exception
#guard (violatesRoadRestriction {highwaySpeedLimitMph := 55, entirelyInClassIIOrIVBikeway := true} == 0)

-- limit 55 not in bikeway (P01): over 35
#guard (violatesRoadRestriction {highwaySpeedLimitMph := 55} == 1)

-- limit 35 in bikeway (P01): within limit anyway
#guard (violatesRoadRestriction {highwaySpeedLimitMph := 35, entirelyInClassIIOrIVBikeway := true} == 0)

-- default (P01): 25 mph highway
#guard (violatesRoadRestriction {} == 0)

-- not on highway, high limit (P01): (a) restricts operation upon a highway only
#guard (violatesRoadRestriction {onHighway := false, highwaySpeedLimitMph := 50} == 0)

-- speed 15 (P02): not in excess of 15
#guard (violatesSpeedRule {speedMph := 15} == 0)

-- speed 14 (P02): under 15
#guard (violatesSpeedRule {speedMph := 14} == 0)

-- speed 16 (P02): in excess of 15
#guard (violatesSpeedRule {speedMph := 16} == 1)

-- slow but unreasonable (P03): notwithstanding (b), unreasonable speed barred
#guard (violatesSpeedRule {speedMph := 10, speedUnreasonableOrImprudent := true} == 1)

-- slow but endangering (P03): in no event endangering speed
#guard (violatesSpeedRule {speedMph := 10, endangersSafety := true} == 1)

-- 15 and unreasonable (P02 P03): (c) applies even at lawful 15
#guard (violatesSpeedRule {speedMph := 15, speedUnreasonableOrImprudent := true} == 1)

-- default speed (P02 P03): 0 mph, reasonable
#guard (violatesSpeedRule {} == 0)

-- fast on 50 mph road: road rule (P01): over 35 limit
#guard (violatesRoadRestriction {highwaySpeedLimitMph := 50, speedMph := 20} == 1)

-- fast on 50 mph road: speed rule (P02): over 15
#guard (violatesSpeedRule {highwaySpeedLimitMph := 50, speedMph := 20} == 1)

-- bikeway on 50 mph road at 16: road (P01): bikeway exception
#guard (violatesRoadRestriction {highwaySpeedLimitMph := 50, entirelyInClassIIOrIVBikeway := true, speedMph := 16} == 0)

-- bikeway on 50 mph road at 16: speed (P02): 15 mph cap applies on bikeways too
#guard (violatesSpeedRule {highwaySpeedLimitMph := 50, entirelyInClassIIOrIVBikeway := true, speedMph := 16} == 1)

end CaliforniaLaw.VEH.S21294
