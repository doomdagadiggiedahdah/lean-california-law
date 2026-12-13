/-!
# Civil Code § 1712

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** One who obtains a thing without the consent of its owner, or by a consent afterwards rescinded, or by an unlawful exaction which the owner could not at the time prudently refuse, must restore it to the person from whom it was thus obtained, unless he has acquired a title thereto superior to that of such other person, or unless the transaction was corrupt and unlawful on both sides.
-/

/-!
## Choices made where the text is open

- "Unless he has acquired a title thereto superior to that of such other person": the text does not say whether title gained through the wrongful act itself counts. I use the header fact as given.
- "Corrupt and unlawful on both sides" is treated as one yes/no fact that defeats the duty in all three ways of obtaining.
- "Consent afterwards rescinded" and "could not prudently refuse" are court-decided; I use the header facts.
-/

/-!
## Points a checker marked as unclear or missing

- the duty runs to 'the person from whom it was thus obtained', who may not be the owner. The model does not say who receives the restored thing.
-/

namespace CaliforniaLaw.CIV.S1712

/-- Facts about one thing obtained from an owner (P01). -/
structure Case where
  /-- The thing was obtained without the owner's consent (P01). -/
  noConsent : Bool := false
  /-- The owner did consent, but the consent was afterwards rescinded (P01). -/
  consentLaterRescinded : Bool := false
  /-- The thing was obtained by an unlawful exaction (P01). -/
  unlawfulExaction : Bool := false
  /-- The owner could not at the time prudently refuse the exaction (P01). Only matters if `unlawfulExaction`. -/
  ownerCouldNotPrudentlyRefuse : Bool := false
  /-- The person holding the thing has acquired a title to it superior to that of the person from whom it was obtained (P01). -/
  holderHasSuperiorTitle : Bool := false
  /-- The transaction was corrupt and unlawful on both sides (P01). -/
  corruptAndUnlawfulBothSides : Bool := false
  deriving DecidableEq, Repr

-- P01 "One who obtains a thing without the consent of its owner, or by a consent afterwards rescinded, or by an
-- unlawful exaction which the owner could not at the time prudently refuse"
def obtainedWrongly (c : Case) : Bool :=
  c.noConsent || c.consentLaterRescinded || (c.unlawfulExaction && c.ownerCouldNotPrudentlyRefuse)

/-- Whether the person who obtained the thing must restore it to the person from whom it was obtained: 1 = must restore, 0 = no such duty under P01. Does NOT cover when restoration must be made (demand/timing) or any damages. -/
-- P01 "... must restore it to the person from whom it was thus obtained, unless he has acquired a title thereto
-- superior to that of such other person, or unless the transaction was corrupt and unlawful on both sides."
-- Both "unless" limbs defeat the duty for all three ways of obtaining.
def mustRestore (c : Case) : Nat :=
  if obtainedWrongly c && !c.holderHasSuperiorTitle && !c.corruptAndUnlawfulBothSides
  then 1 else 0

#guard mustRestore {} == 0
#guard mustRestore { noConsent := true } == 1
#guard mustRestore { consentLaterRescinded := true } == 1
#guard mustRestore { unlawfulExaction := true } == 0
#guard mustRestore { unlawfulExaction := true, ownerCouldNotPrudentlyRefuse := true } == 1
#guard mustRestore { ownerCouldNotPrudentlyRefuse := true } == 0
#guard mustRestore { noConsent := true, holderHasSuperiorTitle := true } == 0
#guard mustRestore { noConsent := true, corruptAndUnlawfulBothSides := true } == 0
#guard mustRestore { consentLaterRescinded := true, holderHasSuperiorTitle := true } == 0
#guard mustRestore { unlawfulExaction := true, ownerCouldNotPrudentlyRefuse := true, corruptAndUnlawfulBothSides := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no consent (P01): obtained without consent
#guard (mustRestore {noConsent := true} == 1)

-- consent rescinded (P01): consent afterwards rescinded
#guard (mustRestore {consentLaterRescinded := true} == 1)

-- unlawful exaction, could not refuse (P01): unlawful exaction owner could not prudently refuse
#guard (mustRestore {unlawfulExaction := true, ownerCouldNotPrudentlyRefuse := true} == 1)

-- unlawful exaction, could refuse (P01): exaction alone not enough
#guard (mustRestore {unlawfulExaction := true} == 0)

-- could not refuse but no exaction (P01): needs an unlawful exaction
#guard (mustRestore {ownerCouldNotPrudentlyRefuse := true} == 0)

-- nothing (P01): consensual transfer
#guard (mustRestore {} == 0)

-- no consent, superior title (P01): superior title exception
#guard (mustRestore {noConsent := true, holderHasSuperiorTitle := true} == 0)

-- no consent, corrupt both sides (P01): corrupt-both-sides exception
#guard (mustRestore {noConsent := true, corruptAndUnlawfulBothSides := true} == 0)

-- rescinded, superior title (P01): superior title
#guard (mustRestore {consentLaterRescinded := true, holderHasSuperiorTitle := true} == 0)

-- exaction, corrupt both sides (P01): corrupt both sides
#guard (mustRestore {unlawfulExaction := true, ownerCouldNotPrudentlyRefuse := true, corruptAndUnlawfulBothSides := true} == 0)

-- exaction, superior title (P01): superior title
#guard (mustRestore {unlawfulExaction := true, ownerCouldNotPrudentlyRefuse := true, holderHasSuperiorTitle := true} == 0)

-- both exceptions (P01): either exception defeats
#guard (mustRestore {noConsent := true, holderHasSuperiorTitle := true, corruptAndUnlawfulBothSides := true} == 0)

-- all grounds, no exception (P01): grounds present
#guard (mustRestore {noConsent := true, consentLaterRescinded := true, unlawfulExaction := true, ownerCouldNotPrudentlyRefuse := true} == 1)

-- exceptions without ground (P01): no ground
#guard (mustRestore {holderHasSuperiorTitle := true, corruptAndUnlawfulBothSides := true} == 0)

end CaliforniaLaw.CIV.S1712
