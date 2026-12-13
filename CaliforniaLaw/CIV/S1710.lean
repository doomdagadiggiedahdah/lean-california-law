/-!
# Civil Code § 1710

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** A deceit, within the meaning of the last section, is either:
1.

**P02** The suggestion, as a fact, of that which is not true, by one who does not believe it to be true;
2.

**P03** The assertion, as a fact, of that which is not true, by one who has no reasonable ground for believing it to be true;
3.

**P04** The suppression of a fact, by one who is bound to disclose it, or who gives information of other facts which are likely to mislead for want of communication of that fact; or,
4.

**P05** A promise, made without any intention of performing it.
-/

/-!
## Choices made where the text is open

- Kind 3: "by one who is bound to disclose it, or who gives information of other facts which are likely to mislead": I read this as a suppressed fact plus either the duty to disclose or misleading partial information. The "or" could instead mean misleading partial information alone is a deceit even without a suppressed fact; I require suppression.
- Kind 2 and 4: a person who made no assertion or promise is not a deceiver; the "not true" fact is taken from the input and not decided by the rule.
- Kind 1 turns on the suggester's actual belief, kind 2 on whether there was reasonable ground; I treat them as separate and use the header fields as given.
-/

namespace CaliforniaLaw.CIV.S1710

/-- What a person said, withheld or promised, tested for deceit under CIV 1710. Each group of fields is one of the four kinds; any one is enough. -/
structure Case where
  /-- Kind 1: the person suggested, as a fact, something that is not true (P02). -/
  suggestedUntrueFact : Bool := false
  /-- Kind 1: the person believed the suggested thing to be true (P02). -/
  suggesterBelievedTrue : Bool := false
  /-- Kind 2: the person asserted, as a fact, something that is not true (P03). -/
  assertedUntrueFact : Bool := false
  /-- Kind 2: the person had reasonable ground for believing the assertion true (P03). -/
  assertionHadReasonableGround : Bool := false
  /-- Kind 3: the person suppressed a fact (P04). -/
  suppressedFact : Bool := false
  /-- Kind 3: the person was bound to disclose the suppressed fact (duty decided elsewhere; one yes/no) (P04). -/
  boundToDisclose : Bool := false
  /-- Kind 3: the person gave information of other facts likely to mislead for want of communication of the suppressed fact (P04). -/
  gaveMisleadingPartialInformation : Bool := false
  /-- Kind 4: the person made a promise (P05). -/
  madePromise : Bool := false
  /-- Kind 4: the person intended to perform the promise when making it (P05). -/
  intendedToPerform : Bool := true
  deriving DecidableEq, Repr

/-- Whether the conduct is a deceit under any of the four kinds (true = deceit). Does NOT cover liability, damages or reliance under the preceding section. -/
/- "A deceit, within the meaning of the last section, is either: 1. The suggestion, as a fact, of that which is not true, by one who does not believe it to be true; 2. The assertion, as a fact, of that which is not true, by one who has no reasonable ground for believing it to be true; 3. The suppression of a fact, by one who is bound to disclose it, or who gives information of other facts which are likely to mislead for want of communication of that fact; or, 4. A promise, made without any intention of performing it." -/
def isDeceit (c : Case) : Bool :=
  (c.suggestedUntrueFact && !c.suggesterBelievedTrue)
    || (c.assertedUntrueFact && !c.assertionHadReasonableGround)
    || (c.suppressedFact && (c.boundToDisclose || c.gaveMisleadingPartialInformation))
    || (c.madePromise && !c.intendedToPerform)

-- Tests
#guard isDeceit {} == false
#guard isDeceit { suggestedUntrueFact := true } == true
#guard isDeceit { suggestedUntrueFact := true, suggesterBelievedTrue := true } == false
#guard isDeceit { assertedUntrueFact := true } == true
#guard isDeceit { assertedUntrueFact := true, assertionHadReasonableGround := true } == false
#guard isDeceit { suppressedFact := true } == false
#guard isDeceit { suppressedFact := true, boundToDisclose := true } == true
#guard isDeceit { suppressedFact := true, gaveMisleadingPartialInformation := true } == true
#guard isDeceit { boundToDisclose := true, gaveMisleadingPartialInformation := true } == false
#guard isDeceit { madePromise := true } == false
#guard isDeceit { madePromise := true, intendedToPerform := false } == true
#guard isDeceit { madePromise := false, intendedToPerform := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing (P01): no kind met
#guard (isDeceit {} == false)

-- untrue suggestion not believed (P02): kind 1
#guard (isDeceit { suggestedUntrueFact := true, suggesterBelievedTrue := false } == true)

-- untrue suggestion believed (P02): honest belief
#guard (isDeceit { suggestedUntrueFact := true, suggesterBelievedTrue := true } == false)

-- assertion without reasonable ground (P03): kind 2
#guard (isDeceit { assertedUntrueFact := true, assertionHadReasonableGround := false } == true)

-- assertion with reasonable ground (P03): reasonable ground
#guard (isDeceit { assertedUntrueFact := true, assertionHadReasonableGround := true } == false)

-- assertion believed but no ground (P03): kind 2 does not need disbelief
#guard (isDeceit { assertedUntrueFact := true, assertionHadReasonableGround := false, suggesterBelievedTrue := true } == true)

-- suppression with duty (P04): kind 3 first branch
#guard (isDeceit { suppressedFact := true, boundToDisclose := true } == true)

-- suppression with misleading half-truth (P04): kind 3 second branch
#guard (isDeceit { suppressedFact := true, gaveMisleadingPartialInformation := true } == true)

-- suppression without duty or half-truth (P04): neither branch
#guard (isDeceit { suppressedFact := true } == false)

-- duty but nothing suppressed (P04): no suppression
#guard (isDeceit { boundToDisclose := true } == false)

-- promise without intent (P05): kind 4
#guard (isDeceit { madePromise := true, intendedToPerform := false } == true)

-- promise with intent (P05): intended to perform
#guard (isDeceit { madePromise := true, intendedToPerform := true } == false)

-- no promise (P05): no promise made
#guard (isDeceit { madePromise := false, intendedToPerform := false } == false)

-- one kind fails one meets (P01 P02 P05): any one kind is enough
#guard (isDeceit { suggestedUntrueFact := true, suggesterBelievedTrue := true, madePromise := true, intendedToPerform := false } == true)

end CaliforniaLaw.CIV.S1710
