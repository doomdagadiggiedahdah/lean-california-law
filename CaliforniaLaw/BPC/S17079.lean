/-!
# Business and Professions Code § 17079

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** The court may, in its discretion, include in any injunction against a violation of this chapter such other restraint as it may deem expedient in order to deter the defendant from, and insure against, his committing a future violation of this chapter.
-/

/-!
## Choices made where the text is open

- What counts as "such other restraint" and whether a given restraint is in fact expedient or reasonably related to deterring future violations is for the court; a person must decide any limits (e.g. whether it must be proportionate).
-/

/-!
## Points a checker marked as unclear or missing

- The content of the restraint is not modelled.
-/

namespace CaliforniaLaw.BPC.S17079

/-- Facts about an injunction proceeding (P01). -/
structure Case where
  /-- The court is issuing an injunction against a violation of this chapter (P01). -/
  injunctionAgainstViolationOfChapter : Bool := false
  /-- The court, in its discretion, deems the further restraint expedient to deter and insure against a future violation by the defendant (P01). This is the court's own judgment. -/
  courtDeemsRestraintExpedient : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the court may include in the injunction such other restraint (P01), 0 otherwise. Says only that it may, not that it must, and not what the restraint is. -/
-- "The court may, in its discretion, include in any injunction against a violation of this chapter
-- such other restraint as it may deem expedient in order to deter the defendant from, and insure
-- against, his committing a future violation of this chapter."
def courtMayAddRestraint (c : Case) : Nat :=
  if c.injunctionAgainstViolationOfChapter && c.courtDeemsRestraintExpedient then 1 else 0

#guard courtMayAddRestraint {} == 0
#guard courtMayAddRestraint { injunctionAgainstViolationOfChapter := true } == 0
#guard courtMayAddRestraint { courtDeemsRestraintExpedient := true } == 0
#guard courtMayAddRestraint { injunctionAgainstViolationOfChapter := true, courtDeemsRestraintExpedient := true } == 1
#guard courtMayAddRestraint { injunctionAgainstViolationOfChapter := false, courtDeemsRestraintExpedient := true } == 0
#guard courtMayAddRestraint { injunctionAgainstViolationOfChapter := true, courtDeemsRestraintExpedient := false } == 0
#guard courtMayAddRestraint { injunctionAgainstViolationOfChapter := false, courtDeemsRestraintExpedient := false } == 0
#guard courtMayAddRestraint { injunctionAgainstViolationOfChapter := true, courtDeemsRestraintExpedient := true } != 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- injunction and court deems restraint expedient (P01): both conditions of P01 met
#guard (courtMayAddRestraint {injunctionAgainstViolationOfChapter := true, courtDeemsRestraintExpedient := true} == 1)

-- injunction but not deemed expedient (P01): only such restraint as the court deems expedient
#guard (courtMayAddRestraint {injunctionAgainstViolationOfChapter := true, courtDeemsRestraintExpedient := false} == 0)

-- expedient but no injunction against chapter violation (P01): power is to include in an injunction against a violation of this chapter
#guard (courtMayAddRestraint {injunctionAgainstViolationOfChapter := false, courtDeemsRestraintExpedient := true} == 0)

-- neither (P01): no injunction, no finding
#guard (courtMayAddRestraint {injunctionAgainstViolationOfChapter := false, courtDeemsRestraintExpedient := false} == 0)

-- defaults (P01): no injunction
#guard (courtMayAddRestraint {} == 0)

-- both true, not 0 (P01): court may add restraint
#guard (courtMayAddRestraint {injunctionAgainstViolationOfChapter := true, courtDeemsRestraintExpedient := true} != 0)

-- both true via decide (P01): court may add restraint
#guard (decide (courtMayAddRestraint {injunctionAgainstViolationOfChapter := true, courtDeemsRestraintExpedient := true} = 1))

-- only injunction field set (P01): court has not deemed restraint expedient
#guard (courtMayAddRestraint {injunctionAgainstViolationOfChapter := true} == 0)

-- only expedient field set (P01): no injunction against violation of the chapter
#guard (courtMayAddRestraint {courtDeemsRestraintExpedient := true} == 0)

-- injunction without expedient, not 1 (P01): restraint limited to what the court deems expedient
#guard (courtMayAddRestraint {injunctionAgainstViolationOfChapter := true, courtDeemsRestraintExpedient := false} != 1)

-- expedient without injunction via decide (P01): no injunction to include it in
#guard (decide (courtMayAddRestraint {injunctionAgainstViolationOfChapter := false, courtDeemsRestraintExpedient := true} = 0))

-- result at most 1 (P01): result is 1 or 0
#guard (decide (courtMayAddRestraint {injunctionAgainstViolationOfChapter := true, courtDeemsRestraintExpedient := true} ≤ 1))

end CaliforniaLaw.BPC.S17079
