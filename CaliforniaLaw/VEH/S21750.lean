/-!
# Vehicle Code § 21750

Status: **passed**

## The law

Stats. 2013, Ch. 331, Sec. 2 (AB 1371, 2013-14 session). In force from 2014-09-16.

**P01** (a) The driver of a vehicle overtaking another vehicle proceeding in the same direction shall pass to the left at a safe distance without interfering with the safe operation of the overtaken vehicle, subject to the limitations and exceptions set forth in this article.

**P02** (b) This section shall become operative on September 16, 2014.
-/

/-!
## Choices made where the text is open

- When a limitation or exception elsewhere in the article applies, it is read as removing any violation of this section (including the safe-distance duty). Whether the safe-distance and non-interference duties still apply when passing on the right is for a person to decide.
- "safe distance" and "interfering with the safe operation" are taken as plain yes/no facts supplied by the case.
- Conduct before 2014-09-16 is treated as not violating this version of the section.
- Whether the safe-distance and no-interference requirements still apply when an exception elsewhere in the article permits passing other than on the left (e.g. passing on the right while interfering).
-/

/-!
## Points a checker marked as unclear or missing

- the 'limitations and exceptions set forth in this article' are not in the section's text, so they are only a yes/no input.
-/

namespace CaliforniaLaw.VEH.S21750

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- One overtaking maneuver (VEH 21750). -/
structure Case where
  /-- Date of the maneuver; the section is operative from 2014-09-16 (P02). -/
  date : Date := {}
  /-- The driver is overtaking another vehicle (P01). -/
  isOvertaking : Bool := false
  /-- The overtaken vehicle proceeds in the same direction (P01). -/
  sameDirection : Bool := false
  /-- The driver passed to the left of the overtaken vehicle (P01). -/
  passedOnLeft : Bool := false
  /-- The driver passed at a safe distance (a judgment, one yes/no) (P01). -/
  safeDistance : Bool := false
  /-- The passing interfered with the safe operation of the overtaken vehicle (P01). -/
  interferedWithOvertaken : Bool := false
  /-- A limitation or exception elsewhere in the same article permits passing otherwise (e.g. on the right) (P01). -/
  exceptionApplies : Bool := false
  deriving DecidableEq, Repr

/- P02: "This section shall become operative on September 16, 2014." (helper) -/
def isOperative (d : Date) : Bool :=
  decide (d.year > 2014)
    || (d.year == 2014 && (decide (d.month > 9) || (d.month == 9 && decide (d.day ≥ 16))))

/-- Whether the driver violated the passing rule of this section. Does NOT cover penalties or the other rules of the article (P01, P02). -/
/- P01: "The driver of a vehicle overtaking another vehicle proceeding in the same direction shall pass to the left at a safe distance without interfering with the safe operation of the overtaken vehicle, subject to the limitations and exceptions set forth in this article."
   Reading: all three duties (left, safe distance, no interference) are joined by "and"; failing any is a violation. If an exception applies, no violation of this section. -/
def violatesPassingRule (c : Case) : Bool :=
  isOperative c.date && c.isOvertaking && c.sameDirection && !c.exceptionApplies
    && (!c.passedOnLeft || !c.safeDistance || c.interferedWithOvertaken)

#guard violatesPassingRule { date := { year := 2014, month := 9, day := 16 }, isOvertaking := true, sameDirection := true, passedOnLeft := false, safeDistance := true } = true
#guard violatesPassingRule { date := { year := 2014, month := 9, day := 15 }, isOvertaking := true, sameDirection := true, passedOnLeft := false, safeDistance := true } = false
#guard violatesPassingRule { date := { year := 2014, month := 10, day := 1 }, isOvertaking := true, sameDirection := true, passedOnLeft := true, safeDistance := true } = false
#guard violatesPassingRule { date := { year := 2015, month := 1, day := 1 }, isOvertaking := true, sameDirection := true, passedOnLeft := true, safeDistance := false } = true
#guard violatesPassingRule { date := { year := 2015, month := 1, day := 1 }, isOvertaking := true, sameDirection := true, passedOnLeft := true, safeDistance := true, interferedWithOvertaken := true } = true
#guard violatesPassingRule { date := { year := 2015, month := 1, day := 1 }, isOvertaking := true, sameDirection := true, passedOnLeft := false, safeDistance := true, exceptionApplies := true } = false
#guard violatesPassingRule { date := { year := 2015, month := 1, day := 1 }, isOvertaking := false, sameDirection := true } = false
#guard violatesPassingRule { date := { year := 2015, month := 1, day := 1 }, isOvertaking := true, sameDirection := false } = false
#guard violatesPassingRule { date := { year := 2013, month := 12, day := 31 }, isOvertaking := true, sameDirection := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- proper pass on left (P01): passed left, safe distance, no interference
#guard (violatesPassingRule {date := ⟨2020, 1, 1⟩, isOvertaking := true, sameDirection := true, passedOnLeft := true, safeDistance := true, interferedWithOvertaken := false} == false)

-- passed on right, no exception (P01): must pass to the left
#guard (violatesPassingRule {date := ⟨2020, 1, 1⟩, isOvertaking := true, sameDirection := true, passedOnLeft := false, safeDistance := true, interferedWithOvertaken := false} == true)

-- unsafe distance (P01): must pass at a safe distance
#guard (violatesPassingRule {date := ⟨2020, 1, 1⟩, isOvertaking := true, sameDirection := true, passedOnLeft := true, safeDistance := false, interferedWithOvertaken := false} == true)

-- interfered with overtaken vehicle (P01): must pass without interfering
#guard (violatesPassingRule {date := ⟨2020, 1, 1⟩, isOvertaking := true, sameDirection := true, passedOnLeft := true, safeDistance := true, interferedWithOvertaken := true} == true)

-- everything wrong (P01): all three requirements broken
#guard (violatesPassingRule {date := ⟨2020, 1, 1⟩, isOvertaking := true, sameDirection := true, passedOnLeft := false, safeDistance := false, interferedWithOvertaken := true} == true)

-- not overtaking (P01): rule applies only to a driver overtaking
#guard (violatesPassingRule {date := ⟨2020, 1, 1⟩, isOvertaking := false, sameDirection := true, passedOnLeft := false, safeDistance := false, interferedWithOvertaken := true} == false)

-- opposite direction (P01): rule applies only to vehicle proceeding in same direction
#guard (violatesPassingRule {date := ⟨2020, 1, 1⟩, isOvertaking := true, sameDirection := false, passedOnLeft := false, safeDistance := false, interferedWithOvertaken := true} == false)

-- exception permits passing on right (P01): subject to the limitations and exceptions in the article
#guard (violatesPassingRule {date := ⟨2020, 1, 1⟩, isOvertaking := true, sameDirection := true, passedOnLeft := false, safeDistance := true, interferedWithOvertaken := false, exceptionApplies := true} == false)

-- day before operative (P01 P02): operative September 16, 2014
#guard (violatesPassingRule {date := ⟨2014, 9, 15⟩, isOvertaking := true, sameDirection := true, passedOnLeft := false, safeDistance := true, interferedWithOvertaken := false} == false)

-- operative day (P01 P02): operative on September 16, 2014
#guard (violatesPassingRule {date := ⟨2014, 9, 16⟩, isOvertaking := true, sameDirection := true, passedOnLeft := false, safeDistance := true, interferedWithOvertaken := false} == true)

-- day after operative (P01 P02): after operative date
#guard (violatesPassingRule {date := ⟨2014, 9, 17⟩, isOvertaking := true, sameDirection := true, passedOnLeft := false, safeDistance := true, interferedWithOvertaken := false} == true)

-- earlier month, later day (P02): August 30, 2014 is before operative date
#guard (violatesPassingRule {date := ⟨2014, 8, 30⟩, isOvertaking := true, sameDirection := true, passedOnLeft := false, safeDistance := true, interferedWithOvertaken := false} == false)

-- later month, earlier day (P02): October 1, 2014 is after operative date
#guard (violatesPassingRule {date := ⟨2014, 10, 1⟩, isOvertaking := true, sameDirection := true, passedOnLeft := false, safeDistance := true, interferedWithOvertaken := false} == true)

-- previous year end (P02): before operative date
#guard (violatesPassingRule {date := ⟨2013, 12, 31⟩, isOvertaking := true, sameDirection := true, passedOnLeft := true, safeDistance := false, interferedWithOvertaken := false} == false)

-- next year start (P02): after operative date, unsafe distance
#guard (violatesPassingRule {date := ⟨2015, 1, 1⟩, isOvertaking := true, sameDirection := true, passedOnLeft := true, safeDistance := false, interferedWithOvertaken := false} == true)

end CaliforniaLaw.VEH.S21750
