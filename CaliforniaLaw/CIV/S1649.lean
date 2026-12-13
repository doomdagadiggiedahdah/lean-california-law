/-!
# Civil Code § 1649

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** If the terms of a promise are in any respect ambiguous or uncertain, it must be interpreted in the sense in which the promisor believed, at the time of making it, that the promisee understood it.
-/

/-!
## Choices made where the text is open

- P01: if the promise is ambiguous but the promisor's belief is not established, the section gives no fallback. I return none.
- P01: whether terms are "in any respect ambiguous or uncertain" is a court question. I use the header flag.
- P01: the promisor's belief is a fact the header supplies. The section does not say how it is proved.
-/

/-!
## Points a checker marked as unclear or missing

- there is a single 'ambiguous' flag for 'ambiguous or uncertain in any respect', and the promisor's belief is a single input string. The code cannot tell that belief apart from the promisor's own meaning or the promisee's actual understanding; it relies on the caller to supply the right fact.
-/

namespace CaliforniaLaw.CIV.S1649

/-- Facts about one promise. -/
structure Case where
  /-- The terms of the promise are in any respect ambiguous or uncertain (P01). -/
  ambiguous : Bool := false
  /-- The sense in which the promisor believed, at the time of making the promise, that the promisee understood it; none if not established (P01). -/
  promisorBelievedSense : Option String := none
  deriving DecidableEq, Repr

/-- The sense in which the promise must be interpreted (P01): the promisor's belief about the promisee's understanding when the promise was made. none if the promise is not ambiguous or that belief is not established. Does NOT cover other interpretation rules. -/
/- "If the terms of a promise are in any respect ambiguous or uncertain, it must be interpreted in the sense in which the promisor believed, at the time of making it, that the promisee understood it." -/
def interpretation (c : Case) : Option String :=
  if c.ambiguous then c.promisorBelievedSense else none

-- Tests
#guard interpretation { ambiguous := true, promisorBelievedSense := some "a" } == some "a"
#guard interpretation { ambiguous := true, promisorBelievedSense := some "" } == some ""
#guard interpretation { ambiguous := true, promisorBelievedSense := none } == none
#guard interpretation { ambiguous := true } == none
#guard interpretation { ambiguous := false, promisorBelievedSense := some "a" } == none
#guard interpretation { ambiguous := false, promisorBelievedSense := none } == none
#guard interpretation {} == none
#guard interpretation { promisorBelievedSense := some "b" } == none
#guard interpretation { ambiguous := true, promisorBelievedSense := some "b" } == some "b"

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ambiguous, belief known (P01): interpreted in promisor's believed sense
#guard (interpretation {ambiguous := true, promisorBelievedSense := some "weekly delivery"} == some "weekly delivery")

-- ambiguous, other belief (P01): promisor's belief controls
#guard (interpretation {ambiguous := true, promisorBelievedSense := some "payment in gold"} == some "payment in gold")

-- ambiguous, empty-string belief (P01): the established sense is returned as is
#guard (interpretation {ambiguous := true, promisorBelievedSense := some ""} == some "")

-- ambiguous, belief unknown (P01): belief not established
#guard (interpretation {ambiguous := true, promisorBelievedSense := none} == (none : Option String))

-- not ambiguous, belief known (P01): rule only for ambiguous terms
#guard (interpretation {ambiguous := false, promisorBelievedSense := some "weekly delivery"} == (none : Option String))

-- not ambiguous, other belief (P01): rule only for ambiguous terms
#guard (interpretation {ambiguous := false, promisorBelievedSense := some "payment in gold"} == (none : Option String))

-- not ambiguous, no belief (P01): neither condition
#guard (interpretation {ambiguous := false, promisorBelievedSense := none} == (none : Option String))

-- defaults (P01): not ambiguous
#guard (interpretation {} == (none : Option String))

-- ambiguous, belief is a number string (P01): promisor's belief
#guard (interpretation {ambiguous := true, promisorBelievedSense := some "100"} == some "100")

-- ambiguity flips result (P01): ambiguity required
#guard (interpretation {ambiguous := true, promisorBelievedSense := some "x"} != interpretation {ambiguous := false, promisorBelievedSense := some "x"})

-- ambiguous result is some (P01): must be interpreted
#guard ((interpretation {ambiguous := true, promisorBelievedSense := some "a"}).isSome)

-- only belief default given (P01): not ambiguous by default
#guard (interpretation {promisorBelievedSense := some "a"} == (none : Option String))

end CaliforniaLaw.CIV.S1649
