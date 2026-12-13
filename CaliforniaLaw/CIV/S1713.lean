/-!
# Civil Code § 1713

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** The restoration required by the last section must be made without demand, except where a thing is obtained by mutual mistake, in which case the party obtaining the thing is not bound to return it until he has notice of the mistake.
-/

/-!
## Choices made where the text is open

- "Not bound to return it until he has notice of the mistake": I read notice as the moment the duty becomes due, with no demand needed after that. The text could also mean a demand is still needed after notice; I took the plainer reading.
- The duty under "the last section" (Civil Code 1712) is a given fact in the header; its content is not in this section.
-/

namespace CaliforniaLaw.CIV.S1713

/-- Facts about a duty to restore a thing (P01). -/
structure Case where
  /-- There is a duty to restore the thing under "the last section" (Civil Code 1712). Decided elsewhere; one yes/no (P01). -/
  dutyToRestoreUnderLastSection : Bool := false
  /-- The thing was obtained by mutual mistake (P01). -/
  obtainedByMutualMistake : Bool := false
  /-- The party who obtained the thing has notice of the mistake (P01). Only matters for mutual mistake. -/
  hasNoticeOfMistake : Bool := false
  deriving DecidableEq, Repr

/-- Whether the party who obtained the thing must restore it now, without waiting for any demand: 1 = restoration is currently due, 0 = not due (no duty, or mutual mistake without notice yet). Does NOT cover whether the duty itself exists (taken as a given fact). -/
/- "The restoration required by the last section must be made without demand, except where a
thing is obtained by mutual mistake, in which case the party obtaining the thing is not
bound to return it until he has notice of the mistake."
Reading: the "except" attaches to "without demand" only in the sense that for mutual mistake
the duty to return starts at notice; no demand is ever required. -/
def restorationDueNow (c : Case) : Nat :=
  if !c.dutyToRestoreUnderLastSection then 0
  else if c.obtainedByMutualMistake then (if c.hasNoticeOfMistake then 1 else 0)
  else 1

-- Tests
#guard restorationDueNow { dutyToRestoreUnderLastSection := true } = 1
#guard restorationDueNow { dutyToRestoreUnderLastSection := true, obtainedByMutualMistake := true } = 0
#guard restorationDueNow { dutyToRestoreUnderLastSection := true, obtainedByMutualMistake := true, hasNoticeOfMistake := true } = 1
#guard restorationDueNow { dutyToRestoreUnderLastSection := true, hasNoticeOfMistake := true } = 1
#guard restorationDueNow {} = 0
#guard restorationDueNow { obtainedByMutualMistake := true, hasNoticeOfMistake := true } = 0
#guard restorationDueNow { hasNoticeOfMistake := true } = 0
#guard restorationDueNow { dutyToRestoreUnderLastSection := false, obtainedByMutualMistake := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no duty (P01): no duty to restore
#guard (restorationDueNow {} == 0)

-- duty, no mistake (P01): restoration without demand
#guard (restorationDueNow { dutyToRestoreUnderLastSection := true } == 1)

-- duty, mutual mistake, no notice (P01): not bound to return until notice
#guard (restorationDueNow { dutyToRestoreUnderLastSection := true, obtainedByMutualMistake := true } == 0)

-- duty, mutual mistake, notice (P01): notice received; must return
#guard (restorationDueNow { dutyToRestoreUnderLastSection := true, obtainedByMutualMistake := true, hasNoticeOfMistake := true } == 1)

-- duty, no mistake, notice flag irrelevant (P01): no mutual mistake; due without demand
#guard (restorationDueNow { dutyToRestoreUnderLastSection := true, hasNoticeOfMistake := true } == 1)

-- no duty, mutual mistake, notice (P01): no underlying duty
#guard (restorationDueNow { obtainedByMutualMistake := true, hasNoticeOfMistake := true } == 0)

-- no duty, mutual mistake, no notice (P01): no underlying duty
#guard (restorationDueNow { obtainedByMutualMistake := true } == 0)

-- no duty, notice only (P01): no underlying duty
#guard (restorationDueNow { hasNoticeOfMistake := true } == 0)

-- notice changes result under mutual mistake (P01): 0 before notice, 1 after
#guard (restorationDueNow { dutyToRestoreUnderLastSection := true, obtainedByMutualMistake := true } != restorationDueNow { dutyToRestoreUnderLastSection := true, obtainedByMutualMistake := true, hasNoticeOfMistake := true })

-- notice does not change result without mistake (P01): both 1
#guard (restorationDueNow { dutyToRestoreUnderLastSection := true } == restorationDueNow { dutyToRestoreUnderLastSection := true, hasNoticeOfMistake := true })

-- mutual mistake delays relative to ordinary case (P01): 0 < 1
#guard (decide (restorationDueNow { dutyToRestoreUnderLastSection := true, obtainedByMutualMistake := true } < restorationDueNow { dutyToRestoreUnderLastSection := true }))

-- duty flag controls with mistake and notice (P01): 0 vs 1
#guard (restorationDueNow { obtainedByMutualMistake := true, hasNoticeOfMistake := true } != restorationDueNow { dutyToRestoreUnderLastSection := true, obtainedByMutualMistake := true, hasNoticeOfMistake := true })

end CaliforniaLaw.CIV.S1713
