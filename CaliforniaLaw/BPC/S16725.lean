/-!
# Business and Professions Code § 16725

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** It is not unlawful to enter into agreements or form associations or combinations, the purpose and effect of which is to promote, encourage or increase competition in any trade or industry, or which are in furtherance of trade.
-/

/-!
## Choices made where the text is open

- P01 "the purpose and effect of which is to promote ... competition ..., or which are in furtherance of trade": does "or" make furtherance of trade a separate safe harbour on its own, or does it only describe the competition-promoting agreements? I read it as a separate alternative, as the header says. This makes almost any commercial agreement not unlawful, which a court may reject.
- "Purpose and effect" is read as both required.
- "In furtherance of trade" is not defined and is left to a court.
-/

/-!
## Points a checker marked as unclear or missing

- The code reads 'purpose and effect' as requiring both, with 'in furtherance of trade' as a separate alternative. This matches the grammar of the text.
-/

namespace CaliforniaLaw.BPC.S16725

/-- What the section says about an agreement or association. -/
inductive Verdict where
  /-- The section says it is not unlawful. -/
  | notUnlawful
  /-- The section does not say it is not unlawful; other law decides. -/
  | notCovered
  deriving DecidableEq, Repr

/-- Facts about an agreement, association or combination (BPC 16725). -/
structure Case where
  /-- P01: it is an agreement, association or combination. -/
  isAgreementOrAssociation : Bool := false
  /-- P01: its purpose is to promote, encourage or increase competition in a trade or industry. -/
  purposePromotesCompetition : Bool := false
  /-- P01: its effect is to promote, encourage or increase competition in a trade or industry. -/
  effectPromotesCompetition : Bool := false
  /-- P01: it is in furtherance of trade. -/
  inFurtheranceOfTrade : Bool := false
  deriving DecidableEq, Repr

/-- Whether the section declares the agreement not unlawful: true when it is an agreement or association and either both its purpose and effect promote competition, or it is in furtherance of trade. Does NOT say anything is unlawful otherwise. -/
-- P01: "It is not unlawful to enter into agreements or form associations or combinations, the purpose and
-- effect of which is to promote, encourage or increase competition in any trade or industry, or which are in
-- furtherance of trade."
-- "purpose and effect" needs both; "or" then offers furtherance of trade as an alternative.
def verdict (c : Case) : Verdict :=
  if c.isAgreementOrAssociation &&
      ((c.purposePromotesCompetition && c.effectPromotesCompetition) || c.inFurtheranceOfTrade) then
    Verdict.notUnlawful
  else Verdict.notCovered

#guard verdict {} = Verdict.notCovered
#guard verdict { isAgreementOrAssociation := true } = Verdict.notCovered
#guard verdict { isAgreementOrAssociation := true, purposePromotesCompetition := true } = Verdict.notCovered
#guard verdict { isAgreementOrAssociation := true, effectPromotesCompetition := true } = Verdict.notCovered
#guard verdict { isAgreementOrAssociation := true, purposePromotesCompetition := true, effectPromotesCompetition := true } = Verdict.notUnlawful
#guard verdict { isAgreementOrAssociation := true, inFurtheranceOfTrade := true } = Verdict.notUnlawful
#guard verdict { inFurtheranceOfTrade := true } = Verdict.notCovered
#guard verdict { purposePromotesCompetition := true, effectPromotesCompetition := true } = Verdict.notCovered
#guard verdict { isAgreementOrAssociation := true, purposePromotesCompetition := true, effectPromotesCompetition := true, inFurtheranceOfTrade := true } = Verdict.notUnlawful

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- purpose and effect promote competition (P01): purpose and effect promote competition
#guard (verdict {isAgreementOrAssociation := true, purposePromotesCompetition := true, effectPromotesCompetition := true} == Verdict.notUnlawful)

-- purpose only (P01): purpose and effect both required
#guard (verdict {isAgreementOrAssociation := true, purposePromotesCompetition := true, effectPromotesCompetition := false} == Verdict.notCovered)

-- effect only (P01): purpose and effect both required
#guard (verdict {isAgreementOrAssociation := true, purposePromotesCompetition := false, effectPromotesCompetition := true} == Verdict.notCovered)

-- in furtherance of trade only (P01): or which are in furtherance of trade
#guard (verdict {isAgreementOrAssociation := true, inFurtheranceOfTrade := true} == Verdict.notUnlawful)

-- purpose only plus furtherance (P01): furtherance branch suffices
#guard (verdict {isAgreementOrAssociation := true, purposePromotesCompetition := true, inFurtheranceOfTrade := true} == Verdict.notUnlawful)

-- effect only plus furtherance (P01): furtherance branch suffices
#guard (verdict {isAgreementOrAssociation := true, effectPromotesCompetition := true, inFurtheranceOfTrade := true} == Verdict.notUnlawful)

-- everything true (P01): both branches
#guard (verdict {isAgreementOrAssociation := true, purposePromotesCompetition := true, effectPromotesCompetition := true, inFurtheranceOfTrade := true} == Verdict.notUnlawful)

-- agreement, nothing else (P01): no qualifying purpose or furtherance
#guard (verdict {isAgreementOrAssociation := true} == Verdict.notCovered)

-- not an agreement, all else true (P01): section covers agreements, associations, combinations
#guard (verdict {isAgreementOrAssociation := false, purposePromotesCompetition := true, effectPromotesCompetition := true, inFurtheranceOfTrade := true} == Verdict.notCovered)

-- not an agreement, furtherance (P01): not an agreement
#guard (verdict {isAgreementOrAssociation := false, inFurtheranceOfTrade := true} == Verdict.notCovered)

-- not an agreement, purpose and effect (P01): not an agreement
#guard (verdict {isAgreementOrAssociation := false, purposePromotesCompetition := true, effectPromotesCompetition := true} == Verdict.notCovered)

-- defaults (P01): nothing shown
#guard (verdict {} == Verdict.notCovered)

end CaliforniaLaw.BPC.S16725
