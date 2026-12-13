/-!
# Business and Professions Code § 17534.5

Status: **passed**

## The law

Stats. 1973, Ch. 393. In force from between 1973-01-01 and 1975-01-01 (exact day not in files).

**P01** Unless otherwise expressly provided, the remedies or penalties provided by this chapter are cumulative to each other and to the remedies or penalties available under all other laws of this state.
-/

/-!
## Choices made where the text is open

- "Unless otherwise expressly provided" is read as applying to the whole sentence, including cumulation with other California laws, not just within the chapter. Confirm.
- Does a remedy under federal or another state's law count as not cumulative? The header treats it as outside the rule, so the function returns false. A person should decide whether "false" should instead mean "this section is silent".
- Other remedy under federal or non-California law, no express exception: the section says nothing about such remedies, so whether this function should give false is not forced by the words.
- Remedy not from this chapter, no express exception: the section speaks only of this chapter's remedies; the result is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- The section says nothing about cumulation with federal or other-state remedies, or about remedies not provided by this chapter. The code returns false in those cases. Read as 'this section does not make them cumulative', that is fair, though false does not mean the law forbids combining them.
-/

namespace CaliforniaLaw.BPC.S17534_5

/-- Facts about remedies or penalties under Business and Professions Code chapter (BPC 17534.5). -/
structure Case where
  /-- The remedy or penalty in question is one provided by this chapter (P01). -/
  remedyIsFromThisChapter : Bool := true
  /-- The remedy is being combined with another remedy or penalty of this chapter, or one available under other laws of California (P01). False if the other remedy is under federal or non-California law. -/
  otherRemedyIsFromThisChapterOrCaliforniaLaw : Bool := true
  /-- The chapter or other law expressly provides that the remedies are not cumulative (P01 "Unless otherwise expressly provided"). -/
  expresslyProvidedOtherwise : Bool := false
  deriving DecidableEq, Repr

/-- True if the remedy or penalty is cumulative with the other remedy or penalty, so both may be pursued (P01). Does NOT say whether the remedies are otherwise available. -/
-- "Unless otherwise expressly provided, the remedies or penalties provided by this chapter
-- are cumulative to each other and to the remedies or penalties available under all other
-- laws of this state."
-- Plain reading: cumulative when the remedy is from this chapter, the other is from this
-- chapter or California law, and nothing expressly provides otherwise.
def remediesCumulative (c : Case) : Bool :=
  c.remedyIsFromThisChapter && c.otherRemedyIsFromThisChapterOrCaliforniaLaw && !c.expresslyProvidedOtherwise

#guard remediesCumulative {} = true
#guard remediesCumulative { expresslyProvidedOtherwise := true } = false
#guard remediesCumulative { remedyIsFromThisChapter := false } = false
#guard remediesCumulative { otherRemedyIsFromThisChapterOrCaliforniaLaw := false } = false
#guard remediesCumulative { remedyIsFromThisChapter := false, otherRemedyIsFromThisChapterOrCaliforniaLaw := false } = false
#guard remediesCumulative { expresslyProvidedOtherwise := false, remedyIsFromThisChapter := true } = true
#guard remediesCumulative { expresslyProvidedOtherwise := true, otherRemedyIsFromThisChapterOrCaliforniaLaw := false } = false
#guard remediesCumulative { remedyIsFromThisChapter := true, otherRemedyIsFromThisChapterOrCaliforniaLaw := true, expresslyProvidedOtherwise := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- chapter remedy with California remedy (P01): cumulative unless otherwise provided
#guard (remediesCumulative {remedyIsFromThisChapter := true, otherRemedyIsFromThisChapterOrCaliforniaLaw := true, expresslyProvidedOtherwise := false} == true)

-- defaults (P01): defaults are chapter remedy, CA law, no express exception
#guard (remediesCumulative {} == true)

-- expressly provided otherwise (P01): unless otherwise expressly provided
#guard (remediesCumulative {remedyIsFromThisChapter := true, otherRemedyIsFromThisChapterOrCaliforniaLaw := true, expresslyProvidedOtherwise := true} == false)

-- expressly otherwise, defaults (P01): express exception
#guard (remediesCumulative {expresslyProvidedOtherwise := true} == false)

-- expressly otherwise, non-CA other (P01): express exception
#guard (remediesCumulative {remedyIsFromThisChapter := true, otherRemedyIsFromThisChapterOrCaliforniaLaw := false, expresslyProvidedOtherwise := true} == false)

-- expressly otherwise, non-chapter remedy (P01): express exception
#guard (remediesCumulative {remedyIsFromThisChapter := false, otherRemedyIsFromThisChapterOrCaliforniaLaw := true, expresslyProvidedOtherwise := true} == false)

-- expressly otherwise, neither (P01): express exception
#guard (remediesCumulative {remedyIsFromThisChapter := false, otherRemedyIsFromThisChapterOrCaliforniaLaw := false, expresslyProvidedOtherwise := true} == false)

-- decide form, cumulative (P01): cumulative
#guard (decide (remediesCumulative {remedyIsFromThisChapter := true, otherRemedyIsFromThisChapterOrCaliforniaLaw := true} = true))

-- decide form, express exception (P01): express exception
#guard (decide (remediesCumulative {remedyIsFromThisChapter := true, otherRemedyIsFromThisChapterOrCaliforniaLaw := true, expresslyProvidedOtherwise := true} = false))

-- negated express exception (P01): express exception
#guard (!(remediesCumulative {expresslyProvidedOtherwise := true}))

-- only chapter flag set (P01): other defaults to CA law
#guard (remediesCumulative {remedyIsFromThisChapter := true} == true)

-- only other flag set (P01): chapter remedy by default
#guard (remediesCumulative {otherRemedyIsFromThisChapterOrCaliforniaLaw := true, expresslyProvidedOtherwise := false} == true)

end CaliforniaLaw.BPC.S17534_5
