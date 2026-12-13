/-!
# Labor Code § 1392

Status: **passed**

## The law

Stats. 1994, Ch. 1175, Sec. 25 (AB 1900, 1993-94 session). In force from 1995-01-01.

**P01** Every person who has a minor under his or her control, as a ward or an apprentice, and who, except in household occupations, requires the minor to work more than eight hours in any one day, is guilty of a misdemeanor.
-/

/-!
## Choices made where the text is open

- Does "except in household occupations" attach only to the requirement to work (as modelled), or to the whole offence including the ward/apprentice relationship? Same result on the given facts.
- "Any one day" is modelled as the longest single day; confirm that a day means a calendar day and not a 24-hour period.
-/

/-!
## Points a checker marked as unclear or missing

- The code applies 'except in household occupations' to the required work, as a single Bool. A day that mixes household and non-household work cannot be expressed.
-/

namespace CaliforniaLaw.LAB.S1392

/-- One person and one minor under that person's control (P01). -/
structure Case where
  /-- True if the minor is under the person's control as a ward or an apprentice (P01). -/
  minorIsWardOrApprentice : Bool := false
  /-- True if the work is in a household occupation (P01). -/
  householdOccupation : Bool := false
  /-- True if the person requires the minor to work (P01). -/
  requiresMinorToWork : Bool := false
  /-- Minutes the person requires the minor to work in the longest single day (P01). Eight hours = 480 minutes. -/
  requiredMinutesInOneDay : Nat := 0
  deriving DecidableEq, Repr

/-- 1 if the person is guilty of a misdemeanor under this section, 0 if not. Does NOT cover punishment or other violations of minor-employment law. -/
-- "Every person who has a minor under his or her control, as a ward or an apprentice, and who,
-- except in household occupations, requires the minor to work more than eight hours in any one day,
-- is guilty of a misdemeanor."
-- The "except in household occupations" is read as attaching to the requirement to work.
def guiltyOfMisdemeanor (c : Case) : Nat :=
  if c.minorIsWardOrApprentice && !c.householdOccupation && c.requiresMinorToWork
      && decide (c.requiredMinutesInOneDay > 480) then 1 else 0

#guard guiltyOfMisdemeanor { minorIsWardOrApprentice := true, requiresMinorToWork := true, requiredMinutesInOneDay := 481 } == 1
#guard guiltyOfMisdemeanor { minorIsWardOrApprentice := true, requiresMinorToWork := true, requiredMinutesInOneDay := 480 } == 0
#guard guiltyOfMisdemeanor { minorIsWardOrApprentice := true, requiresMinorToWork := true, requiredMinutesInOneDay := 479 } == 0
#guard guiltyOfMisdemeanor { minorIsWardOrApprentice := true, requiresMinorToWork := true, requiredMinutesInOneDay := 600, householdOccupation := true } == 0
#guard guiltyOfMisdemeanor { minorIsWardOrApprentice := false, requiresMinorToWork := true, requiredMinutesInOneDay := 600 } == 0
#guard guiltyOfMisdemeanor { minorIsWardOrApprentice := true, requiresMinorToWork := false, requiredMinutesInOneDay := 600 } == 0
#guard guiltyOfMisdemeanor { minorIsWardOrApprentice := true, requiresMinorToWork := true, requiredMinutesInOneDay := 0 } == 0
#guard guiltyOfMisdemeanor { minorIsWardOrApprentice := true, requiresMinorToWork := true, requiredMinutesInOneDay := 720 } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly 8 hours (P01): more than eight hours needed
#guard (guiltyOfMisdemeanor {minorIsWardOrApprentice := true, requiresMinorToWork := true, requiredMinutesInOneDay := 480} == 0)

-- 8 hours 1 minute (P01): over eight hours
#guard (guiltyOfMisdemeanor {minorIsWardOrApprentice := true, requiresMinorToWork := true, requiredMinutesInOneDay := 481} == 1)

-- 7 hours 59 minutes (P01): under eight hours
#guard (guiltyOfMisdemeanor {minorIsWardOrApprentice := true, requiresMinorToWork := true, requiredMinutesInOneDay := 479} == 0)

-- 16 hours (P01): over eight hours
#guard (guiltyOfMisdemeanor {minorIsWardOrApprentice := true, requiresMinorToWork := true, requiredMinutesInOneDay := 960} == 1)

-- household occupation 10 hours (P01): household occupations excepted
#guard (guiltyOfMisdemeanor {minorIsWardOrApprentice := true, householdOccupation := true, requiresMinorToWork := true, requiredMinutesInOneDay := 600} == 0)

-- household occupation exactly 481 (P01): household occupations excepted
#guard (guiltyOfMisdemeanor {minorIsWardOrApprentice := true, householdOccupation := true, requiresMinorToWork := true, requiredMinutesInOneDay := 481} == 0)

-- not ward or apprentice (P01): must be ward or apprentice
#guard (guiltyOfMisdemeanor {minorIsWardOrApprentice := false, requiresMinorToWork := true, requiredMinutesInOneDay := 600} == 0)

-- not required to work (P01): person must require the work
#guard (guiltyOfMisdemeanor {minorIsWardOrApprentice := true, requiresMinorToWork := false, requiredMinutesInOneDay := 600} == 0)

-- not required, 481 (P01): person must require the work
#guard (guiltyOfMisdemeanor {minorIsWardOrApprentice := true, requiresMinorToWork := false, requiredMinutesInOneDay := 481} == 0)

-- defaults (P01): no elements
#guard (guiltyOfMisdemeanor {} == 0)

-- required zero minutes (P01): not over eight hours
#guard (guiltyOfMisdemeanor {minorIsWardOrApprentice := true, requiresMinorToWork := true, requiredMinutesInOneDay := 0} == 0)

-- 24 hours (P01): over eight hours
#guard (guiltyOfMisdemeanor {minorIsWardOrApprentice := true, requiresMinorToWork := true, requiredMinutesInOneDay := 1440} == 1)

end CaliforniaLaw.LAB.S1392
