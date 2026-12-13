/-!
# Civil Code § 3333.3

Status: **passed**

## The law

Added November 5, 1996, by initiative Proposition 213, Sec. 3. Applicable, by Sec. 4 of Prop. 213, to actions in which the initial trial has not commenced prior to January 1, 1997. Note: Prop. 213 (The Personal Responsibility Act of 1996) also includes Section 3333.4.. In force from between 1996-11-05 and 1996-12-25 (exact day not in files).

**P01** In any action for damages based on negligence, a person may not recover any damages if the plaintiff’s injuries were in any way proximately caused by the plaintiff’s commission of any felony, or immediate flight therefrom, and the plaintiff has been duly convicted of that felony.
-/

/-!
## Choices made where the text is open

- "Duly convicted" may leave open whether a conviction that is on appeal, or a plea, counts; I take it as a given yes/no input.
- Whether the felony must be the one that caused the injuries is read as yes ("that felony").
-/

/-!
## Points a checker marked as unclear or missing

- The applicability condition (initial trial not commenced before 1997-01-01) comes from the header note in the section's text, not from P01. It defaults to true and only narrows the rule as that note describes.
- 'commission of any felony, or immediate flight therefrom' is merged into one Boolean. Because the two are alternatives, the merge does not change any answer. 'Convicted of that felony' depends on the field being read as the same felony.
-/

namespace CaliforniaLaw.CIV.S3333_3

/-- Facts about one plaintiff in a negligence action. -/
structure Case where
  /-- The action is for damages based on negligence. P01 -/
  actionBasedOnNegligence : Bool := false
  /-- The initial trial had not commenced before January 1, 1997 (the section's applicability). Prop. 213 Sec. 4 note -/
  initialTrialNotStartedBefore1997 : Bool := true
  /-- The plaintiff committed a felony, or was in immediate flight from one. P01 -/
  plaintiffCommittedFelonyOrFlight : Bool := false
  /-- The plaintiff's injuries were in any way proximately caused by that felony or flight. P01 -/
  injuriesProximatelyCausedByIt : Bool := false
  /-- The plaintiff has been duly convicted of that felony. P01 -/
  dulyConvictedOfFelony : Bool := false
  deriving DecidableEq, Repr

/-- True if the plaintiff is barred from recovering any damages in the action under this section. False means this section does not bar recovery (other defenses are not covered). -/
-- "In any action for damages based on negligence, a person may not recover any damages if
-- the plaintiff's injuries were in any way proximately caused by the plaintiff's commission
-- of any felony, or immediate flight therefrom, and the plaintiff has been duly convicted
-- of that felony."
-- Reading: all conditions must hold together (the "and" joins causation and conviction).
def isBarredFromDamages (c : Case) : Bool :=
  c.actionBasedOnNegligence && c.initialTrialNotStartedBefore1997 &&
    c.plaintiffCommittedFelonyOrFlight && c.injuriesProximatelyCausedByIt &&
    c.dulyConvictedOfFelony

/-- Test helper: a fully barred plaintiff. -/
def tBarred : Case :=
  { actionBasedOnNegligence := true, plaintiffCommittedFelonyOrFlight := true,
    injuriesProximatelyCausedByIt := true, dulyConvictedOfFelony := true }

#guard isBarredFromDamages tBarred
#guard !isBarredFromDamages {}
#guard !isBarredFromDamages { tBarred with actionBasedOnNegligence := false }
#guard !isBarredFromDamages { tBarred with initialTrialNotStartedBefore1997 := false }
#guard !isBarredFromDamages { tBarred with plaintiffCommittedFelonyOrFlight := false }
#guard !isBarredFromDamages { tBarred with injuriesProximatelyCausedByIt := false }
#guard !isBarredFromDamages { tBarred with dulyConvictedOfFelony := false }
#guard isBarredFromDamages { tBarred with initialTrialNotStartedBefore1997 := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements met (P01): negligence action, felony caused injuries, convicted
#guard (isBarredFromDamages {actionBasedOnNegligence := true, plaintiffCommittedFelonyOrFlight := true, injuriesProximatelyCausedByIt := true, dulyConvictedOfFelony := true} == true)

-- all elements met, trial flag explicit (P01): same, applicability explicit
#guard (isBarredFromDamages {actionBasedOnNegligence := true, initialTrialNotStartedBefore1997 := true, plaintiffCommittedFelonyOrFlight := true, injuriesProximatelyCausedByIt := true, dulyConvictedOfFelony := true} == true)

-- not a negligence action (P01): only actions based on negligence
#guard (isBarredFromDamages {actionBasedOnNegligence := false, plaintiffCommittedFelonyOrFlight := true, injuriesProximatelyCausedByIt := true, dulyConvictedOfFelony := true} == false)

-- not convicted (P01): must be duly convicted
#guard (isBarredFromDamages {actionBasedOnNegligence := true, plaintiffCommittedFelonyOrFlight := true, injuriesProximatelyCausedByIt := true, dulyConvictedOfFelony := false} == false)

-- felony did not cause injuries (P01): injuries must be proximately caused by felony
#guard (isBarredFromDamages {actionBasedOnNegligence := true, plaintiffCommittedFelonyOrFlight := true, injuriesProximatelyCausedByIt := false, dulyConvictedOfFelony := true} == false)

-- no felony (P01): no felony at all
#guard (isBarredFromDamages {actionBasedOnNegligence := true, plaintiffCommittedFelonyOrFlight := false, injuriesProximatelyCausedByIt := false, dulyConvictedOfFelony := false} == false)

-- trial started before 1997 (P01): section applies only where initial trial not commenced before 1997
#guard (isBarredFromDamages {actionBasedOnNegligence := true, initialTrialNotStartedBefore1997 := false, plaintiffCommittedFelonyOrFlight := true, injuriesProximatelyCausedByIt := true, dulyConvictedOfFelony := true} == false)

-- all defaults (P01): nothing established
#guard (isBarredFromDamages {} == false)

-- convicted but not negligence and not caused (P01): two elements missing
#guard (isBarredFromDamages {plaintiffCommittedFelonyOrFlight := true, dulyConvictedOfFelony := true} == false)

-- negligence, caused, but neither felony nor conviction flags (P01): no felony and no conviction
#guard (isBarredFromDamages {actionBasedOnNegligence := true, injuriesProximatelyCausedByIt := true} == false)

-- negligence and felony caused, no conviction, old trial (P01): not convicted and not applicable
#guard (isBarredFromDamages {actionBasedOnNegligence := true, initialTrialNotStartedBefore1997 := false, plaintiffCommittedFelonyOrFlight := true, injuriesProximatelyCausedByIt := true} == false)

-- only negligence (P01): no felony
#guard (isBarredFromDamages {actionBasedOnNegligence := true} == false)

end CaliforniaLaw.CIV.S3333_3
