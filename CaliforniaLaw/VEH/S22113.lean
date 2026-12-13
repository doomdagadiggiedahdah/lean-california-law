/-!
# Vehicle Code § 22113

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** This chapter does not prevent local authorities, by ordinance, from prohibiting the making of any turning movement by any vehicle at any intersection or between any designated intersections.
-/

/-!
## Choices made where the text is open

- The section only says the chapter does not prevent a local ordinance. I treated it as: a turn is prohibited exactly when an ordinance exists, covers the turn, and the turn is at the covered location. Is that the intended use?
- The list of facts has no fact for whether the ordinance was validly adopted by a "local authority". I assumed `ordinanceEnacted` covers that.
-/

/-!
## Points a checker marked as unclear or missing

- P01 is a saving clause (the chapter does not prevent such ordinances). The code models it as: the turn is prohibited when a local ordinance exists, covers the turn, and covers the location. That is a fair way to put the clause into practice.
- the code takes no input on whether the measure was adopted by ordinance, rather than by resolution or order, or whether it was adopted by a local authority. ordinanceEnacted assumes both. A resolution would fall outside this section.
-/

namespace CaliforniaLaw.VEH.S22113

/-- Facts of a turning movement (VEH 22113). -/
structure Case where
  /-- A local authority has enacted an ordinance prohibiting turning movements (P01). -/
  ordinanceEnacted : Bool := false
  /-- The ordinance covers this vehicle's kind of turning movement (P01, "any turning movement by any vehicle"). -/
  ordinanceCoversTurn : Bool := false
  /-- The turn is made at the intersection, or between the designated intersections, named in the ordinance (P01). -/
  atCoveredLocation : Bool := false
  deriving DecidableEq, Repr

/-- Whether this chapter leaves the turning movement prohibited by the local ordinance (true = the ordinance may prohibit it, i.e. the turn is prohibited). Does not cover any penalty or other rules. -/
/- "This chapter does not prevent local authorities, by ordinance, from prohibiting the making of
   any turning movement by any vehicle at any intersection or between any designated intersections."
   Plainest reading: the turn is prohibited when an ordinance exists, covers the turn, and the
   turn is at the covered location. -/
def turnProhibited (c : Case) : Bool :=
  c.ordinanceEnacted && c.ordinanceCoversTurn && c.atCoveredLocation

#guard turnProhibited { ordinanceEnacted := true, ordinanceCoversTurn := true, atCoveredLocation := true } = true
#guard turnProhibited { ordinanceEnacted := false, ordinanceCoversTurn := true, atCoveredLocation := true } = false
#guard turnProhibited { ordinanceEnacted := true, ordinanceCoversTurn := false, atCoveredLocation := true } = false
#guard turnProhibited { ordinanceEnacted := true, ordinanceCoversTurn := true, atCoveredLocation := false } = false
#guard turnProhibited {} = false
#guard turnProhibited { ordinanceEnacted := true } = false
#guard turnProhibited { ordinanceCoversTurn := true, atCoveredLocation := true } = false
#guard turnProhibited { ordinanceEnacted := true, atCoveredLocation := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinance covers turn at location (P01): local authority may prohibit the turn by ordinance
#guard (turnProhibited {ordinanceEnacted := true, ordinanceCoversTurn := true, atCoveredLocation := true} == true)

-- no ordinance (P01): prohibition must be by ordinance
#guard (turnProhibited {ordinanceEnacted := false, ordinanceCoversTurn := true, atCoveredLocation := true} == false)

-- turn not covered (P01): ordinance does not prohibit this turning movement
#guard (turnProhibited {ordinanceEnacted := true, ordinanceCoversTurn := false, atCoveredLocation := true} == false)

-- wrong location (P01): not at the intersection or between the designated intersections
#guard (turnProhibited {ordinanceEnacted := true, ordinanceCoversTurn := true, atCoveredLocation := false} == false)

-- default (P01): no ordinance
#guard (turnProhibited {} == false)

-- ordinance only (P01): turn not covered and not at location
#guard (turnProhibited {ordinanceEnacted := true} == false)

-- no ordinance, not covered (P01): no ordinance
#guard (turnProhibited {ordinanceEnacted := false, ordinanceCoversTurn := false, atCoveredLocation := true} == false)

-- no ordinance, wrong location (P01): no ordinance
#guard (turnProhibited {ordinanceEnacted := false, ordinanceCoversTurn := true, atCoveredLocation := false} == false)

-- ordinance, not covered, wrong location (P01): nothing prohibited here
#guard (turnProhibited {ordinanceEnacted := true, ordinanceCoversTurn := false, atCoveredLocation := false} == false)

-- location only (P01): no ordinance
#guard (turnProhibited {atCoveredLocation := true} == false)

-- covered only (P01): no ordinance, no location
#guard (turnProhibited {ordinanceCoversTurn := true} == false)

-- all met (decide) (P01): chapter does not prevent the ordinance
#guard (decide (turnProhibited {ordinanceEnacted := true, ordinanceCoversTurn := true, atCoveredLocation := true} = true))

end CaliforniaLaw.VEH.S22113
