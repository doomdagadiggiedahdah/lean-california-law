/-!
# Code of Civil Procedure § 405.38

Status: **passed**

## The law

Stats. 1992, Ch. 883, Sec. 2 (AB 3620, 1991-92 session). In force from 1993-01-01.

**P01** The court shall direct that the party prevailing on any motion under this chapter be awarded the reasonable attorney’s fees and costs of making or opposing the motion unless the court finds that the other party acted with substantial justification or that other circumstances make the imposition of attorney’s fees and costs unjust.
-/

namespace CaliforniaLaw.CCP.S405_38

/-- One motion under the chapter (CCP 405.38). -/
structure Case where
  /-- P01: the motion is one under this chapter. -/
  motionUnderChapter : Bool := false
  /-- P01: the party asking for fees prevailed on the motion (made or opposed). -/
  requesterPrevailed : Bool := false
  /-- P01: the court finds the other party acted with substantial justification. -/
  otherPartySubstantiallyJustified : Bool := false
  /-- P01: the court finds other circumstances make imposing fees and costs unjust. -/
  otherCircumstancesUnjust : Bool := false
  /-- P01: reasonable attorney's fees and costs of making or opposing the motion, in cents. -/
  reasonableFeesAndCostsCents : Nat := 0
  deriving DecidableEq, Repr

/-- Answer: cents the court must direct be awarded to the prevailing party under P01 (0 if none required). Does NOT cover awards the court makes on other grounds. -/
-- "The court shall direct that the party prevailing on any motion under this chapter be awarded the
-- reasonable attorney's fees and costs of making or opposing the motion unless the court finds that
-- the other party acted with substantial justification or that other circumstances make the
-- imposition of attorney's fees and costs unjust."
-- "unless ... A or B": the award is excused if EITHER finding is made, so both must be absent.
def mandatoryAwardCents (c : Case) : Nat :=
  if c.motionUnderChapter && c.requesterPrevailed &&
     !(c.otherPartySubstantiallyJustified || c.otherCircumstancesUnjust)
  then c.reasonableFeesAndCostsCents else 0

#guard mandatoryAwardCents {} == 0
#guard mandatoryAwardCents { motionUnderChapter := true, requesterPrevailed := true, reasonableFeesAndCostsCents := 5000 } == 5000
#guard mandatoryAwardCents { motionUnderChapter := true, requesterPrevailed := true } == 0
#guard mandatoryAwardCents { motionUnderChapter := true, requesterPrevailed := true, otherPartySubstantiallyJustified := true, reasonableFeesAndCostsCents := 5000 } == 0
#guard mandatoryAwardCents { motionUnderChapter := true, requesterPrevailed := true, otherCircumstancesUnjust := true, reasonableFeesAndCostsCents := 5000 } == 0
#guard mandatoryAwardCents { motionUnderChapter := true, requesterPrevailed := true, otherPartySubstantiallyJustified := true, otherCircumstancesUnjust := true, reasonableFeesAndCostsCents := 5000 } == 0
#guard mandatoryAwardCents { requesterPrevailed := true, reasonableFeesAndCostsCents := 5000 } == 0
#guard mandatoryAwardCents { motionUnderChapter := true, reasonableFeesAndCostsCents := 5000 } == 0
#guard mandatoryAwardCents { motionUnderChapter := true, requesterPrevailed := true, reasonableFeesAndCostsCents := 1 } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- prevailing party, no findings (P01): court shall direct award of reasonable fees and costs
#guard (mandatoryAwardCents {motionUnderChapter := true, requesterPrevailed := true, reasonableFeesAndCostsCents := 50000} == 50000)

-- other party substantially justified (P01): exception: substantial justification
#guard (mandatoryAwardCents {motionUnderChapter := true, requesterPrevailed := true, otherPartySubstantiallyJustified := true, reasonableFeesAndCostsCents := 50000} == 0)

-- other circumstances unjust (P01): exception: unjust
#guard (mandatoryAwardCents {motionUnderChapter := true, requesterPrevailed := true, otherCircumstancesUnjust := true, reasonableFeesAndCostsCents := 50000} == 0)

-- both exceptions (P01): either exception
#guard (mandatoryAwardCents {motionUnderChapter := true, requesterPrevailed := true, otherPartySubstantiallyJustified := true, otherCircumstancesUnjust := true, reasonableFeesAndCostsCents := 50000} == 0)

-- requester did not prevail (P01): only prevailing party
#guard (mandatoryAwardCents {motionUnderChapter := true, reasonableFeesAndCostsCents := 50000} == 0)

-- motion not under chapter (P01): only motions under this chapter
#guard (mandatoryAwardCents {requesterPrevailed := true, reasonableFeesAndCostsCents := 50000} == 0)

-- zero fees (P01): award equals reasonable fees
#guard (mandatoryAwardCents {motionUnderChapter := true, requesterPrevailed := true, reasonableFeesAndCostsCents := 0} == 0)

-- one cent (P01): award equals reasonable fees
#guard (mandatoryAwardCents {motionUnderChapter := true, requesterPrevailed := true, reasonableFeesAndCostsCents := 1} == 1)

-- odd amount (P01): award equals reasonable fees
#guard (mandatoryAwardCents {motionUnderChapter := true, requesterPrevailed := true, reasonableFeesAndCostsCents := 123456} == 123456)

-- nothing (P01): no element
#guard (mandatoryAwardCents {} == 0)

-- not prevailing, justified (P01): not prevailing
#guard (mandatoryAwardCents {motionUnderChapter := true, otherPartySubstantiallyJustified := true, reasonableFeesAndCostsCents := 50000} == 0)

-- not under chapter, unjust (P01): not covered
#guard (mandatoryAwardCents {requesterPrevailed := true, otherCircumstancesUnjust := true, reasonableFeesAndCostsCents := 50000} == 0)

end CaliforniaLaw.CCP.S405_38
