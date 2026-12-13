/-!
# Business and Professions Code § 16762

Status: **passed**

## The law

Stats. 2025, Ch. 426, Sec. 3 (SB 763, 2025-26 session). In force from 2026-01-01.

**P01** Unless otherwise expressly provided, the remedies or penalties provided by this chapter are cumulative to each other and to the remedies or penalties available under other state law.
-/

/-!
## Choices made where the text is open

- If the remedy in question is not under this chapter, I return false because the section only speaks of remedies "provided by this chapter". Say if a remedy outside the chapter should be treated differently.
- If the other remedy is neither under this chapter nor under other state law (for example federal), I return false; the section is silent on that case.
-/

/-!
## Points a checker marked as unclear or missing

- expresslyProvidedOtherwise is a single flag; the section's 'unless otherwise expressly provided' could also be satisfied by an express provision elsewhere. The flag can carry that.
-/

namespace CaliforniaLaw.BPC.S16762

/-- Facts about a remedy or penalty and whether this chapter says otherwise (P01). -/
structure Case where
  /-- P01: the remedy or penalty in question is provided by this chapter (Chapter of the Business and Professions Code containing this section). -/
  remedyIsUnderThisChapter : Bool := true
  /-- P01: the other remedy or penalty being compared with it is provided by this chapter. -/
  otherRemedyIsUnderThisChapter : Bool := false
  /-- P01: the other remedy or penalty being compared with it is available under other California state law. -/
  otherRemedyIsUnderOtherStateLaw : Bool := false
  /-- P01: this chapter expressly provides that the remedies are NOT cumulative for this remedy (the "unless otherwise expressly provided" exception). -/
  expresslyProvidedOtherwise : Bool := false
  deriving DecidableEq, Repr

/-- True if the chapter's remedy or penalty is cumulative with the other remedy or penalty named in the case (P01). Covers only remedies under this chapter and other California state law; does NOT cover federal law, or whether any remedy is actually available or its amount. -/
-- "Unless otherwise expressly provided, the remedies or penalties provided by this chapter are cumulative to
-- each other and to the remedies or penalties available under other state law."
-- Reading: the remedy must be under this chapter, the other must be under this chapter or other state law,
-- and the chapter must not expressly say otherwise.
def remediesCumulative (c : Case) : Bool :=
  c.remedyIsUnderThisChapter && (c.otherRemedyIsUnderThisChapter || c.otherRemedyIsUnderOtherStateLaw)
    && !c.expresslyProvidedOtherwise

#guard remediesCumulative ({ otherRemedyIsUnderThisChapter := true } : Case) == true
#guard remediesCumulative ({ otherRemedyIsUnderOtherStateLaw := true } : Case) == true
#guard remediesCumulative ({ otherRemedyIsUnderThisChapter := true, otherRemedyIsUnderOtherStateLaw := true } : Case) == true
#guard remediesCumulative ({} : Case) == false
#guard remediesCumulative ({ otherRemedyIsUnderThisChapter := true, expresslyProvidedOtherwise := true } : Case) == false
#guard remediesCumulative ({ otherRemedyIsUnderOtherStateLaw := true, expresslyProvidedOtherwise := true } : Case) == false
#guard remediesCumulative ({ remedyIsUnderThisChapter := false, otherRemedyIsUnderOtherStateLaw := true } : Case) == false
#guard remediesCumulative ({ remedyIsUnderThisChapter := false, otherRemedyIsUnderThisChapter := true } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- two chapter remedies (P01): cumulative to each other
#guard (remediesCumulative {otherRemedyIsUnderThisChapter := true} == true)

-- chapter and other state law (P01): cumulative to other state law remedies
#guard (remediesCumulative {otherRemedyIsUnderOtherStateLaw := true} == true)

-- other in both (P01): either suffices
#guard (remediesCumulative {otherRemedyIsUnderThisChapter := true, otherRemedyIsUnderOtherStateLaw := true} == true)

-- chapter, expressly otherwise (P01): unless otherwise expressly provided
#guard (remediesCumulative {otherRemedyIsUnderThisChapter := true, expresslyProvidedOtherwise := true} == false)

-- state law, expressly otherwise (P01): exception
#guard (remediesCumulative {otherRemedyIsUnderOtherStateLaw := true, expresslyProvidedOtherwise := true} == false)

-- both, expressly otherwise (P01): exception
#guard (remediesCumulative {otherRemedyIsUnderThisChapter := true, otherRemedyIsUnderOtherStateLaw := true, expresslyProvidedOtherwise := true} == false)

-- remedy not under chapter, other state law (P01): section speaks only of remedies provided by this chapter
#guard (remediesCumulative {remedyIsUnderThisChapter := false, otherRemedyIsUnderOtherStateLaw := true} == false)

-- remedy not under chapter, other under chapter (P01): section speaks only of remedies provided by this chapter
#guard (remediesCumulative {remedyIsUnderThisChapter := false, otherRemedyIsUnderThisChapter := true} == false)

-- other neither chapter nor state law (P01): only chapter and other state law covered
#guard (remediesCumulative ({} : Case) == false)

-- other neither, expressly otherwise (P01): not covered and excepted
#guard (remediesCumulative {expresslyProvidedOtherwise := true} == false)

-- nothing under chapter or state law (P01): section does not reach it
#guard (remediesCumulative {remedyIsUnderThisChapter := false} == false)

-- remedy not under chapter, both, expressly (P01): not a chapter remedy and excepted
#guard (remediesCumulative {remedyIsUnderThisChapter := false, otherRemedyIsUnderThisChapter := true, otherRemedyIsUnderOtherStateLaw := true, expresslyProvidedOtherwise := true} == false)

end CaliforniaLaw.BPC.S16762
