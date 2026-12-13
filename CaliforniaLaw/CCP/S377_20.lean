/-!
# Code of Civil Procedure § 377.20

Status: **passed**

## The law

Stats. 1992, Ch. 178, Sec. 20 (SB 1496, 1991-92 session). In force from 1993-01-01.

**P01** (a) Except as otherwise provided by statute, a cause of action for or against a person is not lost by reason of the person’s death, but survives subject to the applicable limitations period.

**P02** (b) This section applies even though a loss or damage occurs simultaneously with or after the death of a person who would have been liable if the person’s death had not preceded or occurred simultaneously with the loss or damage.
-/

/-!
## Choices made where the text is open

- Does the P02 clause (loss at or after death) override a statute that provides otherwise under P01? Plainest reading used: the statute exception still wins.
- If no person has died, the function still returns survival unless a statute or the limitations period blocks it. Is that the intended meaning?
- The person has not died, no statute provides otherwise, and the limitations period has not run: the section only speaks of survival after death, so whether `causeSurvives` should be true (nothing lost) or false (nothing to survive) is not settled by the words.
- The person has not died but a statute provides otherwise (within limitations): such a statute concerns loss on death, so its effect without a death is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- withinLimitations = false makes causeSurvives false. Strictly, P01 says the cause survives 'subject to' the limitations period: it survives but may be time-barred. The function's doc defines its output as 'survives and may still be pursued', so folding the limitations bar in is a fair choice for that output.
-/

namespace CaliforniaLaw.CCP.S377_20

/-- A cause of action involving a person who has died (CCP 377.20). -/
structure Case where
  /-- The person (claimant or would-be defendant) has died (P01). -/
  personDied : Bool := false
  /-- Another statute provides the cause of action is lost or does not survive (P01 "except as otherwise provided by statute"). -/
  statuteProvidesOtherwise : Bool := false
  /-- The loss or damage occurred simultaneously with or after the death (P02). -/
  lossAtOrAfterDeath : Bool := false
  /-- The applicable limitations period has not run (P01). -/
  withinLimitations : Bool := true
  deriving DecidableEq, Repr

/-- Whether the cause of action survives the person's death and may still be pursued. Does NOT cover the length of the limitations period or who may be substituted as party. -/
-- P01: "Except as otherwise provided by statute, a cause of action for or against a person is not lost
-- by reason of the person's death, but survives subject to the applicable limitations period."
-- P02: "This section applies even though a loss or damage occurs simultaneously with or after the death..."
-- So lossAtOrAfterDeath changes nothing. The statute exception defeats survival; the limitations period bounds it.
def causeSurvives (c : Case) : Bool :=
  !c.statuteProvidesOtherwise && c.withinLimitations

#guard causeSurvives {} = true
#guard causeSurvives { personDied := true } = true
#guard causeSurvives { personDied := true, statuteProvidesOtherwise := true } = false
#guard causeSurvives { personDied := true, lossAtOrAfterDeath := true } = true
#guard causeSurvives { personDied := true, withinLimitations := false } = false
#guard causeSurvives { lossAtOrAfterDeath := true, statuteProvidesOtherwise := true } = false
#guard causeSurvives { personDied := true, lossAtOrAfterDeath := true, withinLimitations := false } = false
#guard causeSurvives { statuteProvidesOtherwise := true, withinLimitations := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- death, no contrary statute, within limitations (P01): not lost by reason of death; survives
#guard (causeSurvives {personDied := true, statuteProvidesOtherwise := false, lossAtOrAfterDeath := false, withinLimitations := true} == true)

-- death, statute provides otherwise (P01): except as otherwise provided by statute
#guard (causeSurvives {personDied := true, statuteProvidesOtherwise := true, lossAtOrAfterDeath := false, withinLimitations := true} == false)

-- death, limitations period run (P01): survives subject to the applicable limitations period
#guard (causeSurvives {personDied := true, statuteProvidesOtherwise := false, lossAtOrAfterDeath := false, withinLimitations := false} == false)

-- death, statute otherwise and limitations run (P01): both bars apply
#guard (causeSurvives {personDied := true, statuteProvidesOtherwise := true, lossAtOrAfterDeath := false, withinLimitations := false} == false)

-- loss at or after death, otherwise fine (P01 P02): section applies even though loss occurs simultaneously with or after death
#guard (causeSurvives {personDied := true, statuteProvidesOtherwise := false, lossAtOrAfterDeath := true, withinLimitations := true} == true)

-- loss after death, statute otherwise (P01 P02): P02 extends the section but the statutory exception still applies
#guard (causeSurvives {personDied := true, statuteProvidesOtherwise := true, lossAtOrAfterDeath := true, withinLimitations := true} == false)

-- loss after death, limitations run (P01 P02): still subject to limitations period
#guard (causeSurvives {personDied := true, statuteProvidesOtherwise := false, lossAtOrAfterDeath := true, withinLimitations := false} == false)

-- loss after death, statute otherwise, limitations run (P01 P02): both bars apply
#guard (causeSurvives {personDied := true, statuteProvidesOtherwise := true, lossAtOrAfterDeath := true, withinLimitations := false} == false)

-- loss timing does not change result (P02): section applies regardless of loss timing
#guard (causeSurvives {personDied := true, lossAtOrAfterDeath := true} == causeSurvives {personDied := true, lossAtOrAfterDeath := false})

-- no death, limitations run (P01): a cause whose limitations period has run cannot still be pursued
#guard (causeSurvives {personDied := false, withinLimitations := false} == false)

-- no death, limitations run, statute otherwise (P01): limitations period has run
#guard (causeSurvives {personDied := false, statuteProvidesOtherwise := true, withinLimitations := false} == false)

-- no death, loss later flag, limitations run (P01): limitations period has run
#guard (causeSurvives {personDied := false, lossAtOrAfterDeath := true, withinLimitations := false} == false)

end CaliforniaLaw.CCP.S377_20
