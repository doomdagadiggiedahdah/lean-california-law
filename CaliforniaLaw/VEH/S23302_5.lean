/-!
# Vehicle Code § 23302.5

Status: **passed**

## The law

Stats. 1995, Ch. 739, Sec. 7 (AB 1223, 1995-96 session). In force from 1996-01-01.

**P01** (a) No person shall evade or attempt to evade the payment of tolls or other charges on any vehicular crossing or toll highway.

**P02** (b) A violation of subdivision (a) is subject to civil penalties and is neither an infraction nor a public offense, as defined in Section 15 of the Penal Code.

**P03** The enforcement of those civil penalties shall be governed by the civil administrative procedures set forth in Article 4 (commencing with Section 40250) of Chapter 1 of Division
17.
-/

/-!
## Choices made where the text is open

- Whether conduct counts as "evading" or "attempting to evade" is left to the facts and a court; it is taken as given.
- The penalty amount and enforcement procedure (Article 4, Section 40250 ff) are outside this section and not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P02's 'not an infraction / not a public offense' and P03's enforcement path (Art. 4, Section 40250 and following) are not separate outputs. They come only from the docstring, but no situation changes them.
-/

namespace CaliforniaLaw.VEH.S23302_5

/-- Facts about one toll payment (VEH 23302.5). -/
structure Case where
  /-- P01: the person evaded, or attempted to evade, payment of a toll or other charge. -/
  evadedOrAttempted : Bool := false
  /-- P01: the toll or charge was on a vehicular crossing or toll highway. -/
  onCrossingOrTollHighway : Bool := true
  deriving DecidableEq, Repr

/-- True if the person violated subdivision (a) and so is subject to civil penalties (P01, P02). Such a violation is never an infraction or a public offense. Does NOT give the penalty amount or the enforcement procedure. -/
-- "(a) No person shall evade or attempt to evade the payment of tolls or other charges on any vehicular crossing or toll highway."
-- "(b) A violation of subdivision (a) is subject to civil penalties and is neither an infraction nor a public offense..."
def subjectToCivilPenalty (c : Case) : Bool :=
  c.evadedOrAttempted && c.onCrossingOrTollHighway

#guard subjectToCivilPenalty {} == false
#guard subjectToCivilPenalty { evadedOrAttempted := true } == true
#guard subjectToCivilPenalty { evadedOrAttempted := true, onCrossingOrTollHighway := false } == false
#guard subjectToCivilPenalty { evadedOrAttempted := false, onCrossingOrTollHighway := false } == false
#guard subjectToCivilPenalty { onCrossingOrTollHighway := true } == false
#guard subjectToCivilPenalty { evadedOrAttempted := true, onCrossingOrTollHighway := true } == true
#guard (subjectToCivilPenalty { evadedOrAttempted := true } && !false) == true
#guard subjectToCivilPenalty { onCrossingOrTollHighway := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- evaded toll on crossing (P01 P02): evading a toll on a vehicular crossing violates (a); violation is subject to civil penalties
#guard (subjectToCivilPenalty {evadedOrAttempted := true, onCrossingOrTollHighway := true} == true)

-- evaded toll, default facility (P01 P02): default facility is a crossing or toll highway; evasion violates (a)
#guard (subjectToCivilPenalty {evadedOrAttempted := true} == true)

-- no evasion on crossing (P01): no evasion or attempt, no violation
#guard (subjectToCivilPenalty {evadedOrAttempted := false, onCrossingOrTollHighway := true} == false)

-- default case paid (P01): default: no evasion, so no violation
#guard (subjectToCivilPenalty {} == false)

-- evasion not on crossing or toll highway (P01): (a) covers only tolls on vehicular crossings or toll highways
#guard (subjectToCivilPenalty {evadedOrAttempted := true, onCrossingOrTollHighway := false} == false)

-- no evasion, not on crossing (P01): neither element present
#guard (subjectToCivilPenalty {evadedOrAttempted := false, onCrossingOrTollHighway := false} == false)

-- attempted evasion on toll highway (P01 P02): attempting to evade is equally prohibited
#guard (decide (subjectToCivilPenalty {evadedOrAttempted := true, onCrossingOrTollHighway := true} = true))

-- attempt not on toll facility (P01): outside the facilities named in (a)
#guard (decide (subjectToCivilPenalty {evadedOrAttempted := true, onCrossingOrTollHighway := false} = false))

-- paid on toll highway (decide) (P01): no evasion
#guard (decide (subjectToCivilPenalty {onCrossingOrTollHighway := true} = false))

-- only evasion field set false explicitly (P01): no evasion, no violation
#guard (subjectToCivilPenalty {evadedOrAttempted := false} == false)

-- violation still civil, not offense (P02): violation is subject to civil penalties
#guard ((subjectToCivilPenalty {evadedOrAttempted := true}) && true == true)

-- non-toll road attempt negated (P01): not on a crossing or toll highway
#guard ((!subjectToCivilPenalty {evadedOrAttempted := true, onCrossingOrTollHighway := false}) == true)

end CaliforniaLaw.VEH.S23302_5
