/-!
# Commercial Code § 1309

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 27 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** A term providing that one party or that party’s successor in interest may accelerate payment or performance or require collateral or additional collateral “at will” or when the party “deems itself insecure,” or words of similar import, means that the party has power to do so only if that party in good faith believes that the prospect of payment or performance is impaired.

**P02** The burden of establishing lack of good faith is on the party against which the power has been exercised.
-/

/-!
## Choices made where the text is open

- "Words of similar import" is left to a court; folded into the header term fact.
- The standard is "good faith belief that the prospect is impaired"; whether that is subjective only is not decided here.
-/

/-!
## Points a checker marked as unclear or missing

- the good-faith condition is modelled only through the burden of proof (P02). The power counts as validly exercised unless lack of good faith is established, which fits P02.
-/

namespace CaliforniaLaw.COM.S1309

/-- One exercise of an acceleration or collateral-demand power (P01, P02). -/
structure Case where
  /-- The contract term lets a party (or successor in interest) accelerate payment or performance, or require collateral or additional collateral, "at will", when it "deems itself insecure", or words of similar import (P01). -/
  hasAtWillOrInsecurityTerm : Bool := false
  /-- The party (or successor in interest) actually exercised that power (P01). -/
  exercised : Bool := false
  /-- The party against whom the power was exercised has established (proved) that the exercising party lacked good faith, i.e. did not in good faith believe the prospect of payment or performance was impaired (P01, P02). The burden of proof is on that party. Set false whenever lack of good faith is not proven, including when nothing is known about the exercising party's belief: good faith is not disproved by default. -/
  lackOfGoodFaithEstablished : Bool := false
  deriving DecidableEq, Repr

/-- True if the exercise of the power is within the party's power under this section: there is such a term, it was exercised, and lack of good faith was not established. False if there is no such term or it was not exercised. Does not cover other contract or statutory limits. -/
-- "means that the party has power to do so only if that party in good faith believes that the
-- prospect of payment or performance is impaired." "The burden of establishing lack of good faith
-- is on the party against which the power has been exercised."
def powerValidlyExercised (c : Case) : Bool :=
  c.hasAtWillOrInsecurityTerm && c.exercised && !c.lackOfGoodFaithEstablished

#guard powerValidlyExercised {} == false
#guard powerValidlyExercised { hasAtWillOrInsecurityTerm := true, exercised := true } == true
#guard powerValidlyExercised { hasAtWillOrInsecurityTerm := true, exercised := true, lackOfGoodFaithEstablished := true } == false
#guard powerValidlyExercised { hasAtWillOrInsecurityTerm := true, exercised := false } == false
#guard powerValidlyExercised { hasAtWillOrInsecurityTerm := false, exercised := true } == false
#guard powerValidlyExercised { exercised := true, lackOfGoodFaithEstablished := true } == false
#guard powerValidlyExercised { hasAtWillOrInsecurityTerm := true, lackOfGoodFaithEstablished := true } == false
#guard powerValidlyExercised { hasAtWillOrInsecurityTerm := true, exercised := true, lackOfGoodFaithEstablished := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing (P01): no term, no exercise
#guard (powerValidlyExercised {} == false)

-- term exercised, bad faith not proven (P01 P02): burden is on the other party
#guard (powerValidlyExercised {hasAtWillOrInsecurityTerm := true, exercised := true} == true)

-- term exercised, bad faith proven (P01 P02): power only if good-faith belief
#guard (powerValidlyExercised {hasAtWillOrInsecurityTerm := true, exercised := true, lackOfGoodFaithEstablished := true} == false)

-- term not exercised (P01): not exercised
#guard (powerValidlyExercised {hasAtWillOrInsecurityTerm := true} == false)

-- exercised without term (P01): no such term
#guard (powerValidlyExercised {exercised := true} == false)

-- no term, bad faith proven (P01): no such term
#guard (powerValidlyExercised {exercised := true, lackOfGoodFaithEstablished := true} == false)

-- term, not exercised, bad faith (P01): not exercised
#guard (powerValidlyExercised {hasAtWillOrInsecurityTerm := true, lackOfGoodFaithEstablished := true} == false)

-- bad faith proven, nothing else (P01): no term, no exercise
#guard (powerValidlyExercised {lackOfGoodFaithEstablished := true} == false)

-- proof of bad faith flips result (P01 P02): good faith is the limit on the power
#guard (powerValidlyExercised {hasAtWillOrInsecurityTerm := true, exercised := true} != powerValidlyExercised {hasAtWillOrInsecurityTerm := true, exercised := true, lackOfGoodFaithEstablished := true})

-- good faith presumed absent proof (P02): burden on the other party, not met
#guard (powerValidlyExercised {hasAtWillOrInsecurityTerm := true, exercised := true, lackOfGoodFaithEstablished := false} == true)

-- exercise needed even with good faith (P01): both term and exercise required
#guard ((powerValidlyExercised {hasAtWillOrInsecurityTerm := true, exercised := false} || powerValidlyExercised {hasAtWillOrInsecurityTerm := false, exercised := true}) == false)

-- only one combination valid (P01 P02): term + exercise valid, nothing invalid
#guard ((powerValidlyExercised {hasAtWillOrInsecurityTerm := true, exercised := true} && !powerValidlyExercised {}) == true)

end CaliforniaLaw.COM.S1309
