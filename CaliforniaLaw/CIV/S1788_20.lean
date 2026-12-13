/-!
# Civil Code § 1788.20

Status: **passed**

## The law

Stats. 2024, Ch. 522, Sec. 13 (SB 1286, 2023-24 session). In force from 2025-01-01.

**P01** In connection with any request or application for covered credit, no person shall:

**P02** (a) Request or apply for that credit at a time when that person knows there is no reasonable probability of that person’s being able, or that person then lacks the intention, to pay the obligation created thereby in accordance with the terms and conditions of the credit extension.

**P03** (b) Knowingly submit false or inaccurate information or willfully conceal adverse information bearing upon that person’s credit worthiness, credit standing, or credit capacity.
-/

/-!
## Points a checker marked as unclear or missing

- Whether 'bearing upon ... credit worthiness' qualifies the false information as well as the concealed information; the code applies it to both, a fair reading.
- forCoveredCredit defaults to true; that is only a default and does not change any answer when set.
-/

namespace CaliforniaLaw.CIV.S1788_20

/-- Facts about a person making a request or application for credit. -/
structure Case where
  /-- The request or application is for covered credit (consumer credit or covered commercial credit as defined in Civ. Code 1788.2) (P01). -/
  forCoveredCredit : Bool := true
  /-- When requesting/applying, the person knew there was no reasonable probability of being able to pay the obligation per its terms (P02). -/
  knewNoReasonableProbabilityOfPaying : Bool := false
  /-- When requesting/applying, the person lacked the intention to pay the obligation per its terms (P02). -/
  lackedIntentionToPay : Bool := false
  /-- The person knowingly submitted false or inaccurate information bearing on their own credit worthiness, standing or capacity (P03). -/
  knowinglySubmittedFalseInfo : Bool := false
  /-- The person willfully concealed adverse information bearing on their own credit worthiness, standing or capacity (P03). -/
  willfullyConcealedAdverseInfo : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the person violated this section (P01-P03), else 0. Does NOT cover remedies or penalties. -/
-- "In connection with any request or application for covered credit, no person shall:
-- (a) Request or apply for that credit at a time when that person knows there is no reasonable
-- probability of that person's being able, or that person then lacks the intention, to pay ...
-- (b) Knowingly submit false or inaccurate information or willfully conceal adverse information ..."
-- "knows" attaches to the first limb of (a) only; lacking intention needs no knowledge.
def violatesSection (c : Case) : Nat :=
  if c.forCoveredCredit &&
      (c.knewNoReasonableProbabilityOfPaying || c.lackedIntentionToPay ||
        c.knowinglySubmittedFalseInfo || c.willfullyConcealedAdverseInfo)
  then 1 else 0

#guard violatesSection ({} : Case) = 0
#guard violatesSection ({ knewNoReasonableProbabilityOfPaying := true } : Case) = 1
#guard violatesSection ({ lackedIntentionToPay := true } : Case) = 1
#guard violatesSection ({ knowinglySubmittedFalseInfo := true } : Case) = 1
#guard violatesSection ({ willfullyConcealedAdverseInfo := true } : Case) = 1
#guard violatesSection ({ forCoveredCredit := false, lackedIntentionToPay := true } : Case) = 0
#guard violatesSection ({ forCoveredCredit := false, knowinglySubmittedFalseInfo := true, willfullyConcealedAdverseInfo := true } : Case) = 0
#guard violatesSection ({ knewNoReasonableProbabilityOfPaying := true, lackedIntentionToPay := true, knowinglySubmittedFalseInfo := true, willfullyConcealedAdverseInfo := true } : Case) = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing wrong (P01): no prohibited conduct
#guard (violatesSection {} == 0)

-- knew no reasonable probability of paying (P01 P02): P02 first branch
#guard (violatesSection {knewNoReasonableProbabilityOfPaying := true} == 1)

-- lacked intention to pay (P01 P02): P02 second branch
#guard (violatesSection {lackedIntentionToPay := true} == 1)

-- knowingly submitted false info (P01 P03): P03 first branch
#guard (violatesSection {knowinglySubmittedFalseInfo := true} == 1)

-- willfully concealed adverse info (P01 P03): P03 second branch
#guard (violatesSection {willfullyConcealedAdverseInfo := true} == 1)

-- not covered credit, false info (P01): section applies only to covered credit
#guard (violatesSection {forCoveredCredit := false, knowinglySubmittedFalseInfo := true} == 0)

-- not covered credit, lacked intention (P01): section applies only to covered credit
#guard (violatesSection {forCoveredCredit := false, lackedIntentionToPay := true} == 0)

-- not covered credit, everything (P01): section applies only to covered credit
#guard (violatesSection {forCoveredCredit := false, knewNoReasonableProbabilityOfPaying := true, lackedIntentionToPay := true, knowinglySubmittedFalseInfo := true, willfullyConcealedAdverseInfo := true} == 0)

-- all four at once (P02 P03): result is 1, not a count
#guard (violatesSection {knewNoReasonableProbabilityOfPaying := true, lackedIntentionToPay := true, knowinglySubmittedFalseInfo := true, willfullyConcealedAdverseInfo := true} == 1)

-- P02 and P03 together (P02 P03): either subdivision suffices
#guard (violatesSection {lackedIntentionToPay := true, willfullyConcealedAdverseInfo := true} == 1)

-- both P02 branches (P02): violation
#guard (violatesSection {knewNoReasonableProbabilityOfPaying := true, lackedIntentionToPay := true} == 1)

-- both P03 branches (P03): violation
#guard (violatesSection {knowinglySubmittedFalseInfo := true, willfullyConcealedAdverseInfo := true} == 1)

-- not covered credit, nothing wrong (P01): no violation
#guard (violatesSection {forCoveredCredit := false} == 0)

end CaliforniaLaw.CIV.S1788_20
