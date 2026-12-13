/-!
# Code of Civil Procedure § 488.305

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 50. In force from 1983-07-01.

**P01** At the time of levy pursuant to this article or promptly thereafter, the levying officer shall serve a copy of the writ of attachment and a notice of attachment on the defendant.
-/

/-!
## Choices made where the text is open

- "promptly thereafter" is not defined; the rule does not test timing, as the header says.
-/

/-!
## Points a checker marked as unclear or missing

- the model has no fact for timing (at the levy, promptly after, or late) or for which documents were served (writ copy and/or notice). So it cannot decide whether the duty was met. servedOnDefendant is unused and does not separate the two documents.
-/

namespace CaliforniaLaw.CCP.S488_305

/-- Facts about one levy under Code of Civil Procedure article of 488.305. -/
structure Case where
  /-- P01: a levy was made pursuant to this article. -/
  levyMadeUnderArticle : Bool := false
  /-- P01: the levying officer has served a copy of the writ of attachment and a notice of attachment on the defendant. -/
  servedOnDefendant : Bool := false
  deriving DecidableEq, Repr

/-- True if the levying officer is required to serve a copy of the writ of attachment and a notice of attachment on the defendant (at the time of levy or promptly after). Does NOT cover how service is made or whether it was timely. -/
/- "At the time of levy pursuant to this article or promptly thereafter, the levying officer shall
serve a copy of the writ of attachment and a notice of attachment on the defendant." -/
def mustServeDefendant (c : Case) : Bool :=
  c.levyMadeUnderArticle

-- Tests
#guard mustServeDefendant { levyMadeUnderArticle := true } = true
#guard mustServeDefendant { levyMadeUnderArticle := true, servedOnDefendant := true } = true
#guard mustServeDefendant { levyMadeUnderArticle := false } = false
#guard mustServeDefendant { levyMadeUnderArticle := false, servedOnDefendant := true } = false
#guard mustServeDefendant {} = false
#guard mustServeDefendant { servedOnDefendant := false, levyMadeUnderArticle := true } = true
#guard mustServeDefendant { servedOnDefendant := true } = false
#guard mustServeDefendant { levyMadeUnderArticle := true, servedOnDefendant := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- levy made, not yet served (P01): levy under this article triggers duty to serve
#guard (mustServeDefendant { levyMadeUnderArticle := true, servedOnDefendant := false } == true)

-- levy made, already served (P01): the duty arises from the levy; having complied does not erase it
#guard (mustServeDefendant { levyMadeUnderArticle := true, servedOnDefendant := true } == true)

-- no levy, not served (P01): no levy pursuant to this article
#guard (mustServeDefendant { levyMadeUnderArticle := false, servedOnDefendant := false } == false)

-- no levy, served anyway (P01): no levy pursuant to this article
#guard (mustServeDefendant { levyMadeUnderArticle := false, servedOnDefendant := true } == false)

-- levy only field set (P01): levy made
#guard (mustServeDefendant { levyMadeUnderArticle := true } == true)

-- served only field set (P01): no levy
#guard (mustServeDefendant { servedOnDefendant := true } == false)

-- levy, decide form (P01): levy made
#guard (decide (mustServeDefendant { levyMadeUnderArticle := true } = true))

-- no levy, decide form (P01): no levy
#guard (decide (mustServeDefendant { levyMadeUnderArticle := false } = false))

-- levy and served, negation form (P01): levy made
#guard (!(mustServeDefendant { levyMadeUnderArticle := true, servedOnDefendant := true } == false))

-- no levy served, negation form (P01): no levy
#guard (!(mustServeDefendant { levyMadeUnderArticle := false, servedOnDefendant := true }))

-- service status does not change duty (P01): duty depends on levy, not on whether service occurred
#guard (mustServeDefendant { levyMadeUnderArticle := true, servedOnDefendant := true } == mustServeDefendant { levyMadeUnderArticle := true, servedOnDefendant := false })

-- levy changes result (P01): levy is the trigger
#guard (mustServeDefendant { levyMadeUnderArticle := true } != mustServeDefendant { levyMadeUnderArticle := false })

end CaliforniaLaw.CCP.S488_305
