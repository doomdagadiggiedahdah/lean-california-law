/-!
# Civil Code § 3281

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** Every person who suffers detriment from the unlawful act or omission of another, may recover from the person in fault a compensation therefor in money, which is called damages.
-/

/-!
## Choices made where the text is open

- "may recover" is read as a right that exists when all conditions hold, not a discretionary power of the court. Please confirm.
- "Unlawful" is undefined in the section; it is taken as given by the single yes/no fact in the header.
- "Person in fault" is taken to be the person who did the unlawful act or omission; the text does not say whether fault (e.g. intent or negligence) is a separate requirement.
- `actOrOmissionExists := false` while every other field is `true` (no act or omission, yet one that is "unlawful" and "caused" the detriment): the facts contradict each other, so the section's words do not settle the result for that single-field case. It is left out. The all-false case is kept because it fails on other elements too.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says recovery is 'from the person in fault', and the code's field defines that as the person who did the act or omission. The text links 'another' to 'the person in fault' but does not say they must be the same person. The code's reading is fair. If 'person in fault' could be someone other than the actor, that case can't be expressed: setting defendantIsPersonInFault=true would assert they are the actor.
- 'may recover' is modelled as a right that exists. P01 can also be read as permissive or discretionary. The code's choice is a fair reading.
- one Case holds one claimant, one act or omission and one defendant. Several acts, several actors, or a detriment only partly caused by the unlawful act can't be expressed. P01 doesn't say how such cases work, so it isn't shown that the answer changes.
- the amount of damages is out of scope. P01 only says compensation 'therefor' (for the detriment) in money. The model returns only whether recovery is possible.
-/

namespace CaliforniaLaw.CIV.S3281

/-- Facts about one claim under CIV:3281 (P01): one claimant, one alleged person in fault, one act or omission. -/
structure Case where
  /-- P01: the claimant is a person (a human or other legal person able to suffer detriment and sue). -/
  claimantIsPerson : Bool := true
  /-- P01: the claimant actually suffered detriment (loss, harm or injury of any kind). -/
  suffersDetriment : Bool := false
  /-- P01: there was an act or omission (a failure to act) by someone. -/
  actOrOmissionExists : Bool := true
  /-- P01: the act or omission was done by a person other than the claimant ("another"). -/
  byAnotherPerson : Bool := true
  /-- P01: the act or omission was unlawful. The section does not define "unlawful"; this single yes/no stands for whatever a court or other law decides on that point. -/
  actOrOmissionUnlawful : Bool := false
  /-- P01: the detriment was caused by (suffered "from") that act or omission. -/
  detrimentCausedByAct : Bool := false
  /-- P01: the person the claimant would recover from is the person in fault, i.e. the person who did that act or omission. -/
  defendantIsPersonInFault : Bool := true
  deriving DecidableEq, Repr

/-- Does P01 give the claimant a right to recover damages (compensation in money) from the defendant? `true` means the right exists; `false` means P01 does not give it. It does NOT cover the amount of damages, defenses, limitation periods, or any other section's rules. -/
-- P01: "Every person who suffers detriment from the unlawful act or omission of
-- another, may recover from the person in fault a compensation therefor in money,
-- which is called damages."
-- All conditions are joined by "and": person, detriment, act exists, by another,
-- unlawful, caused, and defendant is the person in fault.
-- Reading: "may recover" is taken as a right that exists (not a court's discretion).
def mayRecoverDamages (c : Case) : Bool :=
  c.claimantIsPerson && c.suffersDetriment && c.actOrOmissionExists &&
  c.byAnotherPerson && c.actOrOmissionUnlawful && c.detrimentCausedByAct &&
  c.defendantIsPersonInFault

-- Tests
#guard mayRecoverDamages { suffersDetriment := true, actOrOmissionUnlawful := true, detrimentCausedByAct := true } == true
#guard mayRecoverDamages {} == false
#guard mayRecoverDamages { actOrOmissionUnlawful := true, detrimentCausedByAct := true } == false
#guard mayRecoverDamages { suffersDetriment := true, detrimentCausedByAct := true } == false
#guard mayRecoverDamages { suffersDetriment := true, actOrOmissionUnlawful := true } == false
#guard mayRecoverDamages { suffersDetriment := true, actOrOmissionUnlawful := true, detrimentCausedByAct := true, byAnotherPerson := false } == false
#guard mayRecoverDamages { suffersDetriment := true, actOrOmissionUnlawful := true, detrimentCausedByAct := true, defendantIsPersonInFault := false } == false
#guard mayRecoverDamages { suffersDetriment := true, actOrOmissionUnlawful := true, detrimentCausedByAct := true, claimantIsPerson := false } == false
#guard mayRecoverDamages { suffersDetriment := true, actOrOmissionUnlawful := true, detrimentCausedByAct := true, actOrOmissionExists := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements met (P01): person suffers detriment from unlawful act of another, recovering from person in fault
#guard (mayRecoverDamages {claimantIsPerson := true, suffersDetriment := true, actOrOmissionExists := true, byAnotherPerson := true, actOrOmissionUnlawful := true, detrimentCausedByAct := true, defendantIsPersonInFault := true} == true)

-- defaults only (P01): by default no detriment, act not unlawful, no causation
#guard (mayRecoverDamages {} == false)

-- claimant not a person (P01): right is given to 'every person'
#guard (mayRecoverDamages {claimantIsPerson := false, suffersDetriment := true, actOrOmissionExists := true, byAnotherPerson := true, actOrOmissionUnlawful := true, detrimentCausedByAct := true, defendantIsPersonInFault := true} == false)

-- no detriment (P01): only one who 'suffers detriment' may recover
#guard (mayRecoverDamages {claimantIsPerson := true, suffersDetriment := false, actOrOmissionExists := true, byAnotherPerson := true, actOrOmissionUnlawful := true, detrimentCausedByAct := false, defendantIsPersonInFault := true} == false)

-- act lawful (P01): act or omission must be unlawful
#guard (mayRecoverDamages {claimantIsPerson := true, suffersDetriment := true, actOrOmissionExists := true, byAnotherPerson := true, actOrOmissionUnlawful := false, detrimentCausedByAct := true, defendantIsPersonInFault := true} == false)

-- detriment not caused by act (P01): detriment must be suffered 'from' the act or omission
#guard (mayRecoverDamages {claimantIsPerson := true, suffersDetriment := true, actOrOmissionExists := true, byAnotherPerson := true, actOrOmissionUnlawful := true, detrimentCausedByAct := false, defendantIsPersonInFault := true} == false)

-- act by claimant self (P01): act or omission must be 'of another'
#guard (mayRecoverDamages {claimantIsPerson := true, suffersDetriment := true, actOrOmissionExists := true, byAnotherPerson := false, actOrOmissionUnlawful := true, detrimentCausedByAct := true, defendantIsPersonInFault := true} == false)

-- defendant not in fault (P01): recovery is 'from the person in fault' only
#guard (mayRecoverDamages {claimantIsPerson := true, suffersDetriment := true, actOrOmissionExists := true, byAnotherPerson := true, actOrOmissionUnlawful := true, detrimentCausedByAct := true, defendantIsPersonInFault := false} == false)

-- lawful and not caused (P01): two elements missing
#guard (mayRecoverDamages {claimantIsPerson := true, suffersDetriment := true, actOrOmissionExists := true, byAnotherPerson := true, actOrOmissionUnlawful := false, detrimentCausedByAct := false, defendantIsPersonInFault := true} == false)

-- self-inflicted and wrong defendant (P01): not 'of another' and not 'person in fault'
#guard (mayRecoverDamages {claimantIsPerson := true, suffersDetriment := true, actOrOmissionExists := true, byAnotherPerson := false, actOrOmissionUnlawful := true, detrimentCausedByAct := true, defendantIsPersonInFault := false} == false)

-- not person and no detriment (P01): neither 'every person' nor 'suffers detriment' met
#guard (mayRecoverDamages {claimantIsPerson := false, suffersDetriment := false, actOrOmissionExists := true, byAnotherPerson := true, actOrOmissionUnlawful := true, detrimentCausedByAct := false, defendantIsPersonInFault := true} == false)

-- only lawfulness missing, defaults otherwise (P01): defaults leave act not unlawful
#guard (mayRecoverDamages {suffersDetriment := true, detrimentCausedByAct := true} == false)

-- all elements met using defaults (P01): defaults supply person, act exists, by another, defendant in fault
#guard (mayRecoverDamages {suffersDetriment := true, actOrOmissionUnlawful := true, detrimentCausedByAct := true} == true)

-- everything false (P01): no element of P01 met
#guard (mayRecoverDamages {claimantIsPerson := false, suffersDetriment := false, actOrOmissionExists := false, byAnotherPerson := false, actOrOmissionUnlawful := false, detrimentCausedByAct := false, defendantIsPersonInFault := false} == false)

end CaliforniaLaw.CIV.S3281
