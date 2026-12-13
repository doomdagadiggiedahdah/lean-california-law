/-!
# Civil Code § 1577

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** Mistake of fact is a mistake, not caused by the neglect of a legal duty on the part of the person making the mistake, and consisting in:
1.

**P02** An unconscious ignorance or forgetfulness of a fact past or present, material to the contract; or,
2.

**P03** Belief in the present existence of a thing material to the contract, which does not exist, or in the past existence of such a thing, which has not existed.
-/

/-!
## Choices made where the text is open

- The "not caused by neglect of a legal duty" condition is read as applying to both kinds of mistake, not only the first. Confirm.
- Whether a legal duty existed, and whether it was neglected, is a court question. It is taken as a yes/no input.
-/

/-!
## Points a checker marked as unclear or missing

- the facts cannot express ignorance that is conscious, or a fact that is not material. These have to be encoded by setting the relevant field to false.
-/

namespace CaliforniaLaw.CIV.S1577

/-- Facts about a mistake relating to a contract (P01-P03). -/
structure Case where
  /-- The mistake was caused by the mistaken person's neglect of a legal duty (P01). -/
  causedByNeglectOfLegalDuty : Bool := false
  /-- The person was unconsciously ignorant of, or forgot, a fact past or present that is material to the contract (P02). -/
  unconsciousIgnoranceOrForgetfulness : Bool := false
  /-- The person believed a thing material to the contract exists now, but it does not exist (P03). -/
  believedPresentExistenceOfNonexistent : Bool := false
  /-- The person believed a thing material to the contract existed in the past, but it never existed (P03). -/
  believedPastExistenceOfNonexistent : Bool := false
  deriving DecidableEq, Repr

/-- True when the situation is a "mistake of fact" as defined (P01-P03). Does NOT cover remedies such as rescission. -/
/- P01: "Mistake of fact is a mistake, not caused by the neglect of a legal duty on the part of the person making the
   mistake, and consisting in:"
   P02: "An unconscious ignorance or forgetfulness of a fact past or present, material to the contract; or,"
   P03: "Belief in the present existence of a thing material to the contract, which does not exist, or in the past
   existence of such a thing, which has not existed."
   Reading: the no-neglect condition applies to both kinds; the kinds are alternatives. -/
def isMistakeOfFact (c : Case) : Bool :=
  !c.causedByNeglectOfLegalDuty
    && (c.unconsciousIgnoranceOrForgetfulness || c.believedPresentExistenceOfNonexistent || c.believedPastExistenceOfNonexistent)

#guard isMistakeOfFact {} == false
#guard isMistakeOfFact { unconsciousIgnoranceOrForgetfulness := true } == true
#guard isMistakeOfFact { believedPresentExistenceOfNonexistent := true } == true
#guard isMistakeOfFact { believedPastExistenceOfNonexistent := true } == true
#guard isMistakeOfFact { unconsciousIgnoranceOrForgetfulness := true, causedByNeglectOfLegalDuty := true } == false
#guard isMistakeOfFact { believedPresentExistenceOfNonexistent := true, causedByNeglectOfLegalDuty := true } == false
#guard isMistakeOfFact { believedPastExistenceOfNonexistent := true, causedByNeglectOfLegalDuty := true } == false
#guard isMistakeOfFact { causedByNeglectOfLegalDuty := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- forgetfulness, no neglect (P01 P02): first kind
#guard (isMistakeOfFact { unconsciousIgnoranceOrForgetfulness := true } == true)

-- belief in present existence (P01 P03): second kind, present
#guard (isMistakeOfFact { believedPresentExistenceOfNonexistent := true } == true)

-- belief in past existence (P01 P03): second kind, past
#guard (isMistakeOfFact { believedPastExistenceOfNonexistent := true } == true)

-- nothing (P01): no kind
#guard (isMistakeOfFact {} == false)

-- forgetfulness caused by neglect (P01 P02): not caused by neglect of a legal duty
#guard (isMistakeOfFact { causedByNeglectOfLegalDuty := true, unconsciousIgnoranceOrForgetfulness := true } == false)

-- present belief caused by neglect (P01 P03): neglect excludes
#guard (isMistakeOfFact { causedByNeglectOfLegalDuty := true, believedPresentExistenceOfNonexistent := true } == false)

-- past belief caused by neglect (P01 P03): neglect excludes
#guard (isMistakeOfFact { causedByNeglectOfLegalDuty := true, believedPastExistenceOfNonexistent := true } == false)

-- neglect only (P01): no kind
#guard (isMistakeOfFact { causedByNeglectOfLegalDuty := true } == false)

-- all kinds, no neglect (P02 P03): any kind
#guard (isMistakeOfFact { unconsciousIgnoranceOrForgetfulness := true, believedPresentExistenceOfNonexistent := true, believedPastExistenceOfNonexistent := true } == true)

-- all kinds with neglect (P01 P02 P03): neglect excludes
#guard (isMistakeOfFact { causedByNeglectOfLegalDuty := true, unconsciousIgnoranceOrForgetfulness := true, believedPresentExistenceOfNonexistent := true, believedPastExistenceOfNonexistent := true } == false)

-- both beliefs, no neglect (P03): second kind
#guard (isMistakeOfFact { believedPresentExistenceOfNonexistent := true, believedPastExistenceOfNonexistent := true } == true)

-- forgetfulness and past belief (P02 P03): either kind
#guard (decide (isMistakeOfFact { unconsciousIgnoranceOrForgetfulness := true, believedPastExistenceOfNonexistent := true } = true))

end CaliforniaLaw.CIV.S1577
