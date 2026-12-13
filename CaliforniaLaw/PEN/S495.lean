/-!
# Penal Code § 495

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** The provisions of this Chapter apply where the thing taken is any fixture or part of the realty, and is severed at the time of the taking, in the same manner as if the thing had been severed by another person at some previous time.
-/

/-!
## Choices made where the text is open

- "Is severed at the time of the taking" could mean severed by the taker in the act of taking, or already severed. I took the header's single fact as given and required both facts.
-/

/-!
## Points a checker marked as unclear or missing

- chapterApplies is false for things not severed at the time of taking. This section is not the source of the chapter's application to ordinary personal property, so false here means only 'not by this section'. The doc string says it covers only this section's extension.
-/

namespace CaliforniaLaw.PEN.S495

/-- Facts about a thing taken. -/
structure Case where
  /-- The thing taken is a fixture or part of the realty (P01). -/
  isFixtureOrPartOfRealty : Bool := false
  /-- The thing is severed from the realty at the time of the taking (P01). -/
  severedAtTimeOfTaking : Bool := false
  deriving DecidableEq, Repr

/-- True if the Chapter's provisions apply to the taking as if the thing had been severed earlier by another person (P01). Does NOT say whether any offense was committed. -/
/- "The provisions of this Chapter apply where the thing taken is any fixture or part of
   the realty, and is severed at the time of the taking, in the same manner as if the thing
   had been severed by another person at some previous time."
   Plainest reading: both conditions must hold. -/
def chapterApplies (c : Case) : Bool :=
  c.isFixtureOrPartOfRealty && c.severedAtTimeOfTaking

#guard chapterApplies { isFixtureOrPartOfRealty := true, severedAtTimeOfTaking := true } == true
#guard chapterApplies { isFixtureOrPartOfRealty := true, severedAtTimeOfTaking := false } == false
#guard chapterApplies { isFixtureOrPartOfRealty := false, severedAtTimeOfTaking := true } == false
#guard chapterApplies { } == false
#guard chapterApplies { isFixtureOrPartOfRealty := true } == false
#guard chapterApplies { severedAtTimeOfTaking := true } == false
#guard chapterApplies { isFixtureOrPartOfRealty := false, severedAtTimeOfTaking := false } == false
#guard (chapterApplies { isFixtureOrPartOfRealty := true, severedAtTimeOfTaking := true } && true) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fixture severed at taking (P01): both conditions of P01
#guard (chapterApplies {isFixtureOrPartOfRealty := true, severedAtTimeOfTaking := true} == true)

-- fixture severed at taking (decide) (P01): same, fields in other order
#guard (decide (chapterApplies {severedAtTimeOfTaking := true, isFixtureOrPartOfRealty := true} = true))

-- fixture severed at taking (bare) (P01): same
#guard (chapterApplies {isFixtureOrPartOfRealty := true, severedAtTimeOfTaking := true})

-- fixture not severed (P01): must be severed at time of taking
#guard (chapterApplies {isFixtureOrPartOfRealty := true, severedAtTimeOfTaking := false} == false)

-- fixture not severed (negated) (P01): same
#guard (!chapterApplies {isFixtureOrPartOfRealty := true})

-- fixture not severed (decide) (P01): same
#guard (decide (chapterApplies {isFixtureOrPartOfRealty := true, severedAtTimeOfTaking := false} = false))

-- not fixture, severed (P01): must be a fixture or part of realty
#guard (chapterApplies {isFixtureOrPartOfRealty := false, severedAtTimeOfTaking := true} == false)

-- not fixture, severed (negated) (P01): same
#guard (!chapterApplies {severedAtTimeOfTaking := true})

-- not fixture, severed (decide) (P01): same
#guard (decide (chapterApplies {isFixtureOrPartOfRealty := false, severedAtTimeOfTaking := true} = false))

-- neither (P01): neither condition
#guard (chapterApplies {isFixtureOrPartOfRealty := false, severedAtTimeOfTaking := false} == false)

-- neither (defaults) (P01): same
#guard (chapterApplies {} == false)

-- only true case differs (P01): severance changes the result
#guard (chapterApplies {isFixtureOrPartOfRealty := true, severedAtTimeOfTaking := true} != chapterApplies {isFixtureOrPartOfRealty := true, severedAtTimeOfTaking := false})

end CaliforniaLaw.PEN.S495
