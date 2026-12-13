/-!
# Vehicle Code § 22520.6

Status: **passed**

## The law

Stats. 1983, Ch. 275, Sec. 3. In force from 1983-07-15.

**P01** (a) No person shall engage in any activity within a highway roadside rest area or vista point prohibited by rules and regulations adopted pursuant to Section 225 of the Streets and Highways Code.

**P02** (b) A violation of this section is an infraction.

**P03** A second or subsequent conviction of a violation of this section is a misdemeanor.
-/

/-!
## Choices made where the text is open

- "Second or subsequent conviction" is read as a prior conviction of this same section, as in the header; whether a conviction for the same conduct in the same proceeding counts is not decided.
- The text does not say whether a violation of the Streets and Highways Code rules is itself established by the facts; this is taken as the input engagedInProhibitedActivity.
-/

/-!
## Points a checker marked as unclear or missing

- the rest area/vista point location and the S&H Code 225 rules are collapsed into one boolean, engagedInProhibitedActivity. That is acceptable but leaves the location test to whoever sets the fact.
-/

namespace CaliforniaLaw.VEH.S22520_6

/-- Facts about conduct in a highway roadside rest area or vista point (VEH 22520.6). -/
structure Case where
  /-- P01: the person engaged in an activity within a highway roadside rest area or vista point that is prohibited by rules adopted under Streets and Highways Code section 225. -/
  engagedInProhibitedActivity : Bool := false
  /-- P03: the person has a prior conviction of a violation of this section (so this conviction is a second or subsequent one). -/
  hasPriorConvictionOfThisSection : Bool := false
  deriving DecidableEq, Repr

/-- Grade of the offense. -/
inductive Grade where
  /-- No violation of this section. -/
  | none
  /-- An infraction. -/
  | infraction
  /-- A misdemeanor. -/
  | misdemeanor
  deriving DecidableEq, Repr

/-- The grade of a violation of this section on conviction: none if no prohibited activity; infraction for a first violation; misdemeanor for a second or subsequent conviction. Does NOT cover the penalty amount. -/
/- "(a) No person shall engage in any activity ... prohibited by rules ... (b) A violation of
this section is an infraction. A second or subsequent conviction of a violation of this
section is a misdemeanor." -/
def offenseGrade (c : Case) : Grade :=
  if !c.engagedInProhibitedActivity then Grade.none
  else if c.hasPriorConvictionOfThisSection then Grade.misdemeanor
  else Grade.infraction

#guard offenseGrade {} == Grade.none
#guard offenseGrade { hasPriorConvictionOfThisSection := true } == Grade.none
#guard offenseGrade { engagedInProhibitedActivity := true } == Grade.infraction
#guard offenseGrade { engagedInProhibitedActivity := true, hasPriorConvictionOfThisSection := true } == Grade.misdemeanor
#guard offenseGrade { engagedInProhibitedActivity := true, hasPriorConvictionOfThisSection := false } != Grade.misdemeanor
#guard offenseGrade { engagedInProhibitedActivity := false, hasPriorConvictionOfThisSection := false } != Grade.infraction
#guard offenseGrade { engagedInProhibitedActivity := true } != Grade.none
#guard offenseGrade { engagedInProhibitedActivity := true, hasPriorConvictionOfThisSection := true } != Grade.infraction

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no prohibited activity (P01): no violation
#guard (offenseGrade {} == Grade.none)

-- first violation (P01 P02): violation is an infraction
#guard (offenseGrade {engagedInProhibitedActivity := true} == Grade.infraction)

-- second conviction (P01 P03): second or subsequent conviction is a misdemeanor
#guard (offenseGrade {engagedInProhibitedActivity := true, hasPriorConvictionOfThisSection := true} == Grade.misdemeanor)

-- prior but no activity (P01): no violation now
#guard (offenseGrade {hasPriorConvictionOfThisSection := true} == Grade.none)

-- first violation not misdemeanor (P02): first is only an infraction
#guard (!(offenseGrade {engagedInProhibitedActivity := true} == Grade.misdemeanor))

-- first violation not none (P01 P02): it is a violation
#guard (!(offenseGrade {engagedInProhibitedActivity := true} == Grade.none))

-- second not infraction (P03): raised to misdemeanor
#guard (!(offenseGrade {engagedInProhibitedActivity := true, hasPriorConvictionOfThisSection := true} == Grade.infraction))

-- second not none (P03): violation
#guard (!(offenseGrade {engagedInProhibitedActivity := true, hasPriorConvictionOfThisSection := true} == Grade.none))

-- no activity not infraction (P01): no violation
#guard (!(offenseGrade {} == Grade.infraction))

-- prior, no activity, not misdemeanor (P01 P03): prior alone is not a violation
#guard (!(offenseGrade {hasPriorConvictionOfThisSection := true} == Grade.misdemeanor))

-- decide form first (P02): first violation infraction
#guard (decide (offenseGrade {engagedInProhibitedActivity := true, hasPriorConvictionOfThisSection := false} = Grade.infraction))

-- decide form second (P03): subsequent misdemeanor
#guard (decide (offenseGrade {engagedInProhibitedActivity := true, hasPriorConvictionOfThisSection := true} = Grade.misdemeanor))

end CaliforniaLaw.VEH.S22520_6
