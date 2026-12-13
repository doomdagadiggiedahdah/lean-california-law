/-!
# Code of Civil Procedure § 405.32

Status: **passed**

## The law

Stats. 1992, Ch. 883, Sec. 2 (AB 3620, 1991-92 session). In force from 1993-01-01.

**P01** In proceedings under this chapter, the court shall order that the notice be expunged if the court finds that the claimant has not established by a preponderance of the evidence the probable validity of the real property claim.

**P02** The court shall not order an undertaking to be given as a condition of expunging the notice if the court finds the claimant has not established the probable validity of the real property claim.
-/

/-!
## Choices made where the text is open

- P02 does not say "in proceedings under this chapter"; I applied it whenever the court finds the claimant has not established probable validity, regardless of proceedingUnderChapter. Confirm.
- P01 says "not established by a preponderance"; P02 says "not established" without the standard. I treated them as the same finding.
- undertakingForbidden in a proceeding not under this chapter where the claimant did not establish probable validity: P02 does not repeat "in proceedings under this chapter".
-/

/-!
## Points a checker marked as unclear or missing

- undertakingForbidden ignores proceedingUnderChapter, because P02 does not repeat 'in proceedings under this chapter'. An expungement is in practice always under the chapter, so this does not change any real outcome.
-/

namespace CaliforniaLaw.CCP.S405_32

/-- Facts about a motion to expunge a lis pendens notice (P01, P02). -/
structure Case where
  /-- The proceeding is under this chapter (P01). -/
  proceedingUnderChapter : Bool := true
  /-- The court finds the claimant HAS established, by a preponderance of the evidence, the probable validity of the real property claim (P01, P02). -/
  claimantEstablishedProbableValidity : Bool := false
  deriving DecidableEq, Repr

/-- True if the court must order the notice expunged (P01). -/
-- "In proceedings under this chapter, the court shall order that the notice be expunged if the court
-- finds that the claimant has not established by a preponderance of the evidence the probable validity
-- of the real property claim."
def mustExpunge (c : Case) : Bool :=
  c.proceedingUnderChapter && !c.claimantEstablishedProbableValidity

/-- True if the court is forbidden from requiring an undertaking as a condition of expunging (P02). False means the section does not forbid it (not that it is required). -/
-- "The court shall not order an undertaking to be given as a condition of expunging the notice if the
-- court finds the claimant has not established the probable validity of the real property claim."
-- Plainest reading: P02 does not repeat the "under this chapter" limit, so only the finding matters.
def undertakingForbidden (c : Case) : Bool :=
  !c.claimantEstablishedProbableValidity

#guard mustExpunge {} = true
#guard mustExpunge { claimantEstablishedProbableValidity := true } = false
#guard mustExpunge { proceedingUnderChapter := false } = false
#guard mustExpunge { proceedingUnderChapter := false, claimantEstablishedProbableValidity := true } = false
#guard undertakingForbidden {} = true
#guard undertakingForbidden { claimantEstablishedProbableValidity := true } = false
#guard undertakingForbidden { proceedingUnderChapter := false } = true
#guard undertakingForbidden { proceedingUnderChapter := false, claimantEstablishedProbableValidity := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not established, must expunge (P01): claimant did not establish probable validity
#guard (mustExpunge {} == true)

-- explicit not established (P01): shall order expunged
#guard (mustExpunge {proceedingUnderChapter := true, claimantEstablishedProbableValidity := false} == true)

-- established, no mandatory expunge (P01): condition not met
#guard (mustExpunge {claimantEstablishedProbableValidity := true} == false)

-- not under chapter (P01): rule applies in proceedings under this chapter
#guard (mustExpunge {proceedingUnderChapter := false, claimantEstablishedProbableValidity := false} == false)

-- not under chapter, established (P01): neither condition
#guard (mustExpunge {proceedingUnderChapter := false, claimantEstablishedProbableValidity := true} == false)

-- undertaking forbidden when not established (P02): shall not order undertaking
#guard (undertakingForbidden {} == true)

-- undertaking forbidden explicit (P02): not established
#guard (undertakingForbidden {proceedingUnderChapter := true, claimantEstablishedProbableValidity := false} == true)

-- undertaking not forbidden when established (P02): P02 applies only if not established
#guard (undertakingForbidden {claimantEstablishedProbableValidity := true} == false)

-- established in chapter proceeding (P02): P02 not triggered
#guard (undertakingForbidden {proceedingUnderChapter := true, claimantEstablishedProbableValidity := true} == false)

-- both consequences together (P01 P02): expunge without undertaking
#guard ((mustExpunge {} && undertakingForbidden {}) == true)

-- neither when established (P01 P02): neither rule triggered
#guard ((mustExpunge {claimantEstablishedProbableValidity := true} || undertakingForbidden {claimantEstablishedProbableValidity := true}) == false)

-- not under chapter, established, undertaking (P02): established, so P02 not triggered
#guard (undertakingForbidden {proceedingUnderChapter := false, claimantEstablishedProbableValidity := true} == false)

end CaliforniaLaw.CCP.S405_32
