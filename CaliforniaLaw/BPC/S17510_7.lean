/-!
# Business and Professions Code § 17510.7

Status: **passed**

## The law

Stats. 1982, Ch. 509, Sec. 2. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** Compliance with any city or county ordinance which provides for disclosure of information relating to solicitations or sales solicitations for charitable purposes substantially similar to and no less than the disclosure requirements of this article shall be deemed to satisfy the requirements of this article.

**P02** The provisions of this article are not intended to preempt any city or county ordinance.
-/

/-!
## Choices made where the text is open

- "substantially similar to and no less than" is read as requiring both conditions; a person should confirm (a "no less than" ordinance might be argued to suffice alone).
- Whether an ordinance is "substantially similar" or "no less than" is left to a court; the header takes these as yes/no facts.
- P02 (no preemption) is not modelled; confirm that is acceptable.
-/

/-!
## Points a checker marked as unclear or missing

- P01 covers ordinances on 'solicitations or sales solicitations' for charitable purposes. hasOrdinance merges these into one flag, which is a fair reading.
-/

namespace CaliforniaLaw.BPC.S17510_7

/-- Facts about a charitable solicitation and a local ordinance (BPC 17510.7). -/
structure Case where
  /-- A city or county ordinance on disclosure for charitable solicitations exists and applies (P01). -/
  hasOrdinance : Bool := false
  /-- The ordinance's disclosure requirements are substantially similar to this article's (P01). -/
  substantiallySimilar : Bool := false
  /-- The ordinance's disclosure requirements are no less than this article's (P01). -/
  noLessThanArticle : Bool := false
  /-- The solicitor complied with that ordinance (P01). -/
  compliedWithOrdinance : Bool := false
  deriving DecidableEq, Repr

/-- True if the article's disclosure requirements are deemed satisfied by compliance with the local ordinance (P01).
Does NOT cover whether the solicitor otherwise complied with the article directly, nor preemption (P02: no preemption). -/
-- "Compliance with any city or county ordinance which provides for disclosure of information
-- relating to solicitations or sales solicitations for charitable purposes substantially similar
-- to and no less than the disclosure requirements of this article shall be deemed to satisfy
-- the requirements of this article."
-- Plainest reading: "substantially similar to AND no less than" are both required.
def deemedSatisfied (c : Case) : Bool :=
  c.hasOrdinance && c.substantiallySimilar && c.noLessThanArticle && c.compliedWithOrdinance

#guard deemedSatisfied { hasOrdinance := true, substantiallySimilar := true, noLessThanArticle := true, compliedWithOrdinance := true } = true
#guard deemedSatisfied { hasOrdinance := true, substantiallySimilar := true, noLessThanArticle := true, compliedWithOrdinance := false } = false
#guard deemedSatisfied { hasOrdinance := true, substantiallySimilar := true, noLessThanArticle := false, compliedWithOrdinance := true } = false
#guard deemedSatisfied { hasOrdinance := true, substantiallySimilar := false, noLessThanArticle := true, compliedWithOrdinance := true } = false
#guard deemedSatisfied { hasOrdinance := false, substantiallySimilar := true, noLessThanArticle := true, compliedWithOrdinance := true } = false
#guard deemedSatisfied {} = false
#guard deemedSatisfied { compliedWithOrdinance := true } = false
#guard deemedSatisfied { hasOrdinance := true, noLessThanArticle := true, compliedWithOrdinance := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): compliance with a substantially similar, no-less ordinance is deemed to satisfy the article
#guard (deemedSatisfied {hasOrdinance := true, substantiallySimilar := true, noLessThanArticle := true, compliedWithOrdinance := true} == true)

-- no ordinance (P01): needs a city or county ordinance
#guard (deemedSatisfied {hasOrdinance := false, substantiallySimilar := true, noLessThanArticle := true, compliedWithOrdinance := true} == false)

-- not substantially similar (P01): ordinance must be substantially similar
#guard (deemedSatisfied {hasOrdinance := true, substantiallySimilar := false, noLessThanArticle := true, compliedWithOrdinance := true} == false)

-- less than article (P01): ordinance must be no less than the article
#guard (deemedSatisfied {hasOrdinance := true, substantiallySimilar := true, noLessThanArticle := false, compliedWithOrdinance := true} == false)

-- did not comply (P01): only compliance with the ordinance is deemed to satisfy
#guard (deemedSatisfied {hasOrdinance := true, substantiallySimilar := true, noLessThanArticle := true, compliedWithOrdinance := false} == false)

-- nothing (P01): no ordinance, no compliance
#guard (deemedSatisfied {} == false)

-- similar but neither no-less nor complied (P01): two conditions missing
#guard (deemedSatisfied {hasOrdinance := true, substantiallySimilar := true} == false)

-- complied, ordinance neither similar nor no less (P01): ordinance does not meet the standard
#guard (deemedSatisfied {hasOrdinance := true, compliedWithOrdinance := true} == false)

-- complied, only no less (P01): both similar and no less are required
#guard (deemedSatisfied {hasOrdinance := true, noLessThanArticle := true, compliedWithOrdinance := true} == false)

-- complied, only similar (P01): both similar and no less are required
#guard (deemedSatisfied {hasOrdinance := true, substantiallySimilar := true, compliedWithOrdinance := true} == false)

-- standards met but no ordinance and no compliance (P01): needs ordinance and compliance
#guard (deemedSatisfied {substantiallySimilar := true, noLessThanArticle := true} == false)

-- ordinance only (P01): existence of an ordinance alone does not satisfy
#guard (deemedSatisfied {hasOrdinance := true} == false)

end CaliforniaLaw.BPC.S17510_7
